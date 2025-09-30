import 'package:flutter/material.dart';

// Enum to manage the flow of the application after launch
enum AuthStatus {
  initializing, // Splash screen while app gets ready
  unauthenticated, // User needs to log in
  otpSent, // OTP screen
  profileNeeded, // Profile setup screen
  authenticated, // Home screen
}

class AppState with ChangeNotifier {
  AuthStatus _authStatus = AuthStatus.initializing;
  String? _mobileNumber;
  Map<String, String?> _userProfile = {
    'firstName': null,
    'gender': null,
    'dob': null,
    'address': null,
  };

  // Example dummy data for cart/orders for UI
  List<Map<String, dynamic>> _cartItems = [
    {
      'id': 1,
      'name': 'Don Quixote By Sarah Gorge',
      'price': 465,
      'mrp': 500,
      'quantity': 1,
      'rating': 4.7,
    },
    {
      'id': 2,
      'name': 'Don Quixote By Sarah Gorge',
      'price': 465,
      'mrp': 500,
      'quantity': 1,
      'rating': 4.7,
    },
  ];

  AuthStatus get authStatus => _authStatus;
  String? get mobileNumber => _mobileNumber;
  Map<String, String?> get userProfile => _userProfile;
  List<Map<String, dynamic>> get cartItems => _cartItems;

  void setMobileNumber(String number) {
    _mobileNumber = number;
    notifyListeners();
  }

  // --- Auth Flow Management ---

  void setAuthStatus(AuthStatus status) {
    _authStatus = status;
    notifyListeners();
  }

  void completeOtpVerification() {
    // In a real app, check for existing profile. For this flow, we assume profile is always needed after first OTP.
    _authStatus = AuthStatus.profileNeeded;
    notifyListeners();
  }

  void completeProfileSetup(Map<String, String?> profileData) {
    _userProfile = profileData;
    _authStatus = AuthStatus.authenticated;
    notifyListeners();
  }

  // --- Cart/Checkout/Order Management (Simplified) ---

  void updateCartQuantity(int id, int newQuantity) {
    int index = _cartItems.indexWhere((item) => item['id'] == id);
    if (index != -1) {
      _cartItems[index]['quantity'] = newQuantity;
      notifyListeners();
    }
  }

  void removeItemFromCart(int id) {
    _cartItems.removeWhere((item) => item['id'] == id);
    notifyListeners();
  }

  void placeOrder() {
    // Simulate order placement and clear cart
    //_cartStatus = 'placed'; // Temporary status for UI demo
    _cartItems = [];
    notifyListeners();
  }

  // Temporary state for order completion dialog
  String? _orderStatus;
  String? get orderStatus => _orderStatus;

  void setOrderStatus(String? status) {
    _orderStatus = status;
    notifyListeners();
  }
}
