import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/state/app_state.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._appState) : super(AuthState.initial()) {
    on<AuthAppStarted>(_onAppStarted);
    on<AuthSplashCompleted>(_onSplashCompleted);
    on<AuthMobileNumberChanged>(_onMobileNumberChanged);
    on<AuthRequestOtp>(_onRequestOtp);
    on<AuthEditMobileRequested>(_onEditMobileRequested);
    on<AuthVerifyOtp>(_onVerifyOtp);
    on<AuthProfileSubmitted>(_onProfileSubmitted);
  }

  final AppState _appState;

  static const _prefsLoggedInKey = 'auth_logged_in';
  static const _prefsMobileKey = 'auth_mobile';
  static const _prefsFirstNameKey = 'auth_first_name';
  static const _prefsGenderKey = 'auth_gender';
  static const _prefsDobKey = 'auth_dob';
  static const _prefsAddressKey = 'auth_address';
  static const _prefsPhoneDisplayKey = 'auth_phone_display';

  Future<void> _onAppStarted(
    AuthAppStarted event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: () => null));

    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_prefsLoggedInKey) ?? false;

    if (isLoggedIn) {
      final mobile = _valueOrNull(prefs.getString(_prefsMobileKey)) ?? '';
      final profile = <String, String?>{
        'firstName': _valueOrNull(prefs.getString(_prefsFirstNameKey)),
        'gender': _valueOrNull(prefs.getString(_prefsGenderKey)),
        'dob': _valueOrNull(prefs.getString(_prefsDobKey)),
        'address': _valueOrNull(prefs.getString(_prefsAddressKey)),
      };
      final phoneDisplay = _valueOrNull(prefs.getString(_prefsPhoneDisplayKey));

      _appState.updateUserProfile(
        firstName: profile['firstName'],
        gender: profile['gender'],
        dob: profile['dob'],
        address: profile['address'],
        phone: phoneDisplay ?? (mobile.isNotEmpty ? '+91 $mobile' : null),
      );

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

    await Future.delayed(const Duration(seconds: 2));

    emit(state.copyWith(isLoading: false, status: AuthStatus.otpSent));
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
    if (event.otp.length != 4) {
      emit(state.copyWith(errorMessage: () => 'Please enter the 4-digit OTP.'));
      return;
    }

    emit(state.copyWith(isLoading: true, errorMessage: () => null));

    await Future.delayed(const Duration(seconds: 2));

    emit(state.copyWith(isLoading: false, status: AuthStatus.profileNeeded));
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
