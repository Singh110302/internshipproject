import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/auth_repository.dart';
import '../../data/models/user_model.dart';

class UserService extends ChangeNotifier {
  final AuthRepository repository;
  bool _isLoading = false;
  String? _error;
  User? _user;

  UserService({required this.repository});

  bool get isLoading => _isLoading;
  String? get error => _error;
  User? get user => _user;

  /// Load user profile from the server
  Future<void> loadProfile() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      
      _user = User.fromJson(await repository.getProfile(token: token));
    } catch (e) {
      _error = e.toString();
      _user = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update user profile
  /// Throws [ArgumentError] if validation fails
  Future<void> updateProfile({
    required String firstName,
    required String dateOfBirth,
    String? profilePic,
  }) async {
    // Validate input
    if (firstName.trim().isEmpty) {
      throw ArgumentError('First name cannot be empty');
    }

    // Validate date format (should be YYYY-MM-DD)
    try {
      DateTime.parse(dateOfBirth);
    } catch (_) {
      throw ArgumentError('Invalid date format. Use YYYY-MM-DD');
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token == null) {
        throw Exception('Not authenticated. Please log in.');
      }

      print('[UserService] Updating profile: firstName=$firstName, dateOfBirth=$dateOfBirth');
      
      _user = await repository.updateProfile(
        firstName: firstName.trim(),
        dateOfBirth: dateOfBirth,
        profilePic: profilePic?.trim(),
        token: token,
      );

      print('[UserService] Profile updated successfully');
    } catch (e) {
      _error = e.toString();
      print('[UserService] Profile update failed: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update complete user profile with all fields
  /// Throws [ArgumentError] if validation fails
  Future<void> updateFullProfile({
    required String role,
    required String name,
    required String email,
    required String phoneNumber,
    String? profilePic,
  }) async {
    // Validate input
    if (name.trim().isEmpty) {
      throw ArgumentError('Name cannot be empty');
    }
    if (email.trim().isEmpty) {
      throw ArgumentError('Email cannot be empty');
    }
    if (phoneNumber.trim().isEmpty) {
      throw ArgumentError('Phone number cannot be empty');
    }
    if (role.trim().isEmpty) {
      throw ArgumentError('Role cannot be empty');
    }

    // Basic email validation
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email.trim())) {
      throw ArgumentError('Invalid email format');
    }

    // Basic phone validation (should be numeric and reasonable length)
    final phoneRegex = RegExp(r'^\d{10}$');
    if (!phoneRegex.hasMatch(phoneNumber.trim())) {
      throw ArgumentError('Phone number must be 10 digits');
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token == null) {
        throw Exception('Not authenticated. Please log in.');
      }

      print('[UserService] Updating profile: name=$name, email=$email, phone=$phoneNumber');
      
      _user = await repository.updateFullProfile(
        role: role.trim(),
        name: name.trim(),
        email: email.trim(),
        phoneNumber: phoneNumber.trim(),
        profilePic: profilePic?.trim(),
        token: token,
      );

      print('[UserService] Profile updated successfully');
    } catch (e) {
      _error = e.toString();
      print('[UserService] Profile update failed: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Reset the service state
  void reset() {
    _isLoading = false;
    _error = null;
    _user = null;
    notifyListeners();
  }
}