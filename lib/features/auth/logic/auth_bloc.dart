import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/state/app_state.dart';
import '../../../core/utils/profile_picture_helper.dart';
import '../data/auth_repository.dart';
import '../data/models/user_model.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._appState, this._authRepository) : super(AuthState.initial()) {
    on<AuthAppStarted>(_onAppStarted);
    on<AuthSplashCompleted>(_onSplashCompleted);
    on<AuthMobileNumberChanged>(_onMobileNumberChanged);
    on<AuthRequestOtp>(_onRequestOtp);
    on<AuthEditMobileRequested>(_onEditMobileRequested);
    on<AuthVerifyOtp>(_onVerifyOtp);
    on<AuthProfileSubmitted>(_onProfileSubmitted);
  }
  final AppState _appState;
  final AuthRepository _authRepository;

  static const _prefsLoggedInKey = 'auth_logged_in';
  static const _prefsMobileKey = 'auth_mobile';
  static const _prefsFirstNameKey = 'auth_first_name';
  static const _prefsGenderKey = 'auth_gender';
  static const _prefsDobKey = 'auth_dob';
  static const _prefsAddressKey = 'auth_address';
  static const _prefsPhoneDisplayKey = 'auth_phone_display';
  static const _prefsTokenKey = 'auth_token';

  Future<void> _onAppStarted(
    AuthAppStarted event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: () => null));

    // Clean up any invalid profile picture data (e.g., base64 URLs) at app startup
    try {
      await ProfilePictureHelper.cleanupInvalidData();
    } catch (e) {
      // Ignore cleanup errors, they're not critical
      print('Profile picture cleanup error: $e');
    }

    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_prefsLoggedInKey) ?? false;

    if (isLoggedIn) {
      final mobile = _valueOrNull(prefs.getString(_prefsMobileKey)) ?? '';
      final phoneDisplay = _valueOrNull(prefs.getString(_prefsPhoneDisplayKey));

      // Attempt to refresh profile from server if token available.
      final token = _valueOrNull(prefs.getString(_prefsTokenKey));
      Map<String, dynamic>? serverUser;
      if (token != null && token.isNotEmpty) {
        try {
          serverUser = await _authRepository.getProfile(token: token);
        } catch (e) {
          // If network/profile fetch fails, fall back to persisted profile.
          serverUser = null;
        }
      }

      final profile = <String, String?>{
        'firstName': serverUser != null
            ? (serverUser['firstName'] ?? serverUser['first_name'])?.toString()
            : _valueOrNull(prefs.getString(_prefsFirstNameKey)),
        'gender': serverUser != null ? serverUser['gender']?.toString() : _valueOrNull(prefs.getString(_prefsGenderKey)),
        'dob': serverUser != null
            ? (serverUser['dateofBirth'] ?? serverUser['dateOfBirth'] ?? serverUser['dob'])?.toString()
            : _valueOrNull(prefs.getString(_prefsDobKey)),
        'address': serverUser != null ? (serverUser['addresses'] != null ? serverUser['addresses'].toString() : null) : _valueOrNull(prefs.getString(_prefsAddressKey)),
      };

      // update global app state
      _appState.updateUserProfile(
        firstName: profile['firstName'],
        gender: profile['gender'],
        dob: profile['dob'],
        address: profile['address'],
        phone: phoneDisplay ?? (mobile.isNotEmpty ? '+91 $mobile' : null),
      );

      // Persist any values we obtained from server back to prefs so stored profile stays current
      if (serverUser != null) {
        await prefs.setString(_prefsFirstNameKey, profile['firstName'] ?? '');
        await prefs.setString(_prefsGenderKey, profile['gender'] ?? '');
        await prefs.setString(_prefsDobKey, profile['dob'] ?? '');
        await prefs.setString(_prefsAddressKey, profile['address'] ?? '');
      }

      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          isLoading: false,
          mobileNumber: mobile,
          profile: profile,
          errorMessage: () => null,
        ),
      );
    } else {
      _appState.resetUserProfile();
      emit(
        AuthState.initial().copyWith(
          status: AuthStatus.unauthenticated,
          isLoading: false,
          mobileNumber: '',
          errorMessage: () => null,
        ),
      );
    }
  }

  Future<void> _onSplashCompleted(
    AuthSplashCompleted event,
    Emitter<AuthState> emit,
  ) async {
    if (state.status == AuthStatus.authenticated) {
      return;
    }
    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        isLoading: false,
        errorMessage: () => null,
      ),
    );
  }

  void _onMobileNumberChanged(
    AuthMobileNumberChanged event,
    Emitter<AuthState> emit,
  ) {
    emit(
      state.copyWith(
        mobileNumber: event.mobileNumber,
        errorMessage: () => null,
      ),
    );
    print(state.mobileNumber);
  }

  Future<void> _onRequestOtp(
    AuthRequestOtp event,
    Emitter<AuthState> emit,
  ) async {
    if (state.mobileNumber.length != 10) {
      emit(
        state.copyWith(
          errorMessage: () => 'Please enter a valid 10-digit mobile number.',
        ),
      );
      return;
    }

    emit(state.copyWith(isLoading: true, errorMessage: () => null));

    try {
      final result = await _authRepository.requestOtp(state.mobileNumber);
      emit(state.copyWith(isLoading: false, status: AuthStatus.otpSent));
    } catch (e) {
      String errorMsg = e.toString();

      if (errorMsg.contains('E11000 duplicate key error') || errorMsg.contains('duplicate')) {
        errorMsg = 'Server error: This phone number might already be registered. Please contact support or try a different number.';
      } else if (errorMsg.contains('HTTP 500')) {
        errorMsg = 'Server error occurred. Please try again later.';
      } else if (errorMsg.contains('HTTP')) {
        // Extract just the message part if available
        final match = RegExp(r'HTTP \d+: (.+)').firstMatch(errorMsg);
        if (match != null && match.group(1) != null) {
          errorMsg = match.group(1)!;
        }
      }
      emit(state.copyWith(isLoading: false, errorMessage: () => errorMsg));
    }
  }

  void _onEditMobileRequested(
    AuthEditMobileRequested event,
    Emitter<AuthState> emit,
  ) {
    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        isLoading: false,
        errorMessage: () => null,
      ),
    );
  }

  Future<void> _onVerifyOtp(
    AuthVerifyOtp event,
    Emitter<AuthState> emit,
  ) async {
    // Accept numeric OTPs of variable length; validate parse.
    final otpParsed = int.tryParse(event.otp);
    if (otpParsed == null) {
      emit(state.copyWith(errorMessage: () => 'Please enter a valid numeric OTP.'));
      return;
    }

    emit(state.copyWith(isLoading: true, errorMessage: () => null));

    try {
      final resp = await _authRepository.verifyOtp(state.mobileNumber, otpParsed);

      final token = resp['token']?.toString();
      final userObj = resp['user'];
      
      // Handle both User object and Map
      Map<String, dynamic> user;
      if (userObj is User) {
        user = userObj.toJson();
      } else if (userObj is Map<String, dynamic>) {
        user = userObj;
      } else {
        user = {};
      }

      // Build profile map expected by the app
      final profile = <String, String?>{
        'firstName': (user['firstName'] ?? user['first_name'])?.toString(),
        'gender': (user['gender'])?.toString(),
        'dob': (user['dateofBirth'] ?? user['dateOfBirth'] ?? user['dob'])?.toString(),
        'address': null,
      };

      // Persist token and profile
      await _persistAuthenticatedState(profile: profile, mobileNumber: state.mobileNumber, token: token);

      // Update global app state profile display
      _appState.updateUserProfile(
        firstName: profile['firstName'],
        gender: profile['gender'],
        dob: profile['dob'],
        address: profile['address'],
        phone: state.mobileNumber.isNotEmpty ? '+91 ${state.mobileNumber}' : null,
      );

      final isNew = (user['isNew'] == true) || (user['is_new'] == true);

      if (isNew) {
        emit(state.copyWith(isLoading: false, status: AuthStatus.profileNeeded, profile: profile));
      } else {
        // User is authenticated, navigate to home
        emit(state.copyWith(isLoading: false, status: AuthStatus.authenticated, profile: profile));
      }
    } catch (e) {
      String errorMsg = e.toString();
      // Provide more user-friendly error messages for OTP verification
      if (errorMsg.contains('OTP not generated') || errorMsg.contains('OTP expired')) {
        errorMsg = 'OTP has expired or not been generated. Please request a new OTP.';
      } else if (errorMsg.contains('Invalid OTP') || errorMsg.contains('incorrect')) {
        errorMsg = 'Invalid OTP. Please check and try again.';
      } else if (errorMsg.contains('HTTP 400')) {
        errorMsg = 'Invalid request. Please try requesting a new OTP.';
      } else if (errorMsg.contains('HTTP 500')) {
        errorMsg = 'Server error occurred. Please try again later.';
      } else if (errorMsg.contains('HTTP')) {
        // Extract just the message part if available
        final match = RegExp(r'HTTP \d+: (.+)').firstMatch(errorMsg);
        if (match != null && match.group(1) != null) {
          errorMsg = match.group(1)!;
        }
      }
      emit(state.copyWith(isLoading: false, errorMessage: () => errorMsg));
    }
  }

  Future<void> _onProfileSubmitted(
    AuthProfileSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: () => null));

    await Future.delayed(const Duration(seconds: 2));

    final updatedProfile = Map<String, String?>.from(state.profile)
      ..['firstName'] = event.firstName
      ..['gender'] = event.gender
      ..['dob'] = event.dob
      ..['address'] = event.address;

    await _persistAuthenticatedState(
      profile: updatedProfile,
      mobileNumber: state.mobileNumber,
    );

    emit(
      state.copyWith(
        isLoading: false,
        status: AuthStatus.authenticated,
        profile: updatedProfile,
        errorMessage: () => null,
      ),
    );
  }

  Future<void> _persistAuthenticatedState({
    required Map<String, String?> profile,
    required String mobileNumber,
    String? token,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final formattedPhone = mobileNumber.isNotEmpty ? '+91 $mobileNumber' : '';

    await prefs.setBool(_prefsLoggedInKey, true);
    await prefs.setString(_prefsMobileKey, mobileNumber);
    await prefs.setString(_prefsFirstNameKey, profile['firstName'] ?? '');
    await prefs.setString(_prefsGenderKey, profile['gender'] ?? '');
    await prefs.setString(_prefsDobKey, profile['dob'] ?? '');
    await prefs.setString(_prefsAddressKey, profile['address'] ?? '');
    await prefs.setString(_prefsPhoneDisplayKey, formattedPhone);
    if (token != null) {
      await prefs.setString(_prefsTokenKey, token);
    }
  }

  Future<void> _clearPersistedSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsLoggedInKey);
    await prefs.remove(_prefsMobileKey);
    await prefs.remove(_prefsFirstNameKey);
    await prefs.remove(_prefsGenderKey);
    await prefs.remove(_prefsDobKey);
    await prefs.remove(_prefsAddressKey);
    await prefs.remove(_prefsPhoneDisplayKey);
    await prefs.remove(_prefsTokenKey);
  }

  Future<void> logOut() async {
    if (isClosed) {
      return;
    }

    emit(state.copyWith(isLoading: true, errorMessage: () => null));

    await _clearPersistedSession();
    _appState.resetUserProfile();

    if (isClosed) {
      return;
    }

    emit(
      AuthState.initial().copyWith(
        status: AuthStatus.unauthenticated,
        isLoading: false,
        mobileNumber: '',
        errorMessage: () => null,
      ),
    );
  }

  static String? _valueOrNull(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }
}
