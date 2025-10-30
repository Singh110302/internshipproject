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
  }) async {
    // Validate input
    if (firstName.trim().isEmpty) {
      throw ArgumentError('First name cannot be empty');
    }

    // Validate date format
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
      
      _user = await repository.updateProfile(
        firstName.trim(),
        dateOfBirth,
        token: token,
      );
    } catch (e) {
      _error = e.toString();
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