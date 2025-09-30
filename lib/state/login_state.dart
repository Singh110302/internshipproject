import 'package:flutter/material.dart';

import 'app_state.dart';

class LoginState with ChangeNotifier {
  LoginState({required AppState appState}) : _appState = appState;

  final AppState _appState;
  String _mobileNumber = '';
  bool _isLoading = false;
  String? _errorMessage;

  String get mobileNumber => _mobileNumber;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Updates the mobile number as the user types
  void updateMobileNumber(String number) {
    _mobileNumber = number;
    // Don't call notifyListeners here unless you need real-time UI updates
    // on every keystroke, which isn't usually necessary for a simple field.
  }

  // Simulates the OTP fetching process
  Future<bool> requestOtp() async {
    // Clear any previous error message
    _errorMessage = null;

    if (_mobileNumber.length != 10) {
      _errorMessage = 'Please enter a valid 10-digit mobile number.';
      notifyListeners(); // Notify listeners of the error
      return false;
    }

    // Set loading state to true
    _isLoading = true;
    notifyListeners(); // Notify listeners to show a loading indicator

    try {
      // --- Simulated API Call ---
      await Future.delayed(const Duration(seconds: 2));

      _appState.setMobileNumber(_mobileNumber);
      _appState.setAuthStatus(AuthStatus.otpSent);
      return true;
    } catch (e) {
      // Simulate an error
      _errorMessage = 'Failed to request OTP. Please try again.';
      return false;
    } finally {
      // Set loading state back to false
      _isLoading = false;
      notifyListeners(); // Notify listeners to hide the loading indicator
    }
  }

  Future<bool> verifyOtp(String otp) async {
    _errorMessage = null;

    if (otp.length != 4) {
      _errorMessage = 'Please enter the 4-digit OTP.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 2));

      _appState.completeOtpVerification();
      return true;
    } catch (e) {
      _errorMessage = 'OTP verification failed. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
