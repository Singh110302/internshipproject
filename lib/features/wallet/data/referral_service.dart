import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

class ReferralService extends ChangeNotifier {
  String? _userReferralCode;
  bool _isLoading = false;
  String? _error;

  String? get userReferralCode => _userReferralCode;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Initialize the referral service and generate/load user's referral code
  Future<void> initialize() async {
    _setLoading(true);
    _clearError();

    try {
      // Try to load existing referral code from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      _userReferralCode = prefs.getString('user_referral_code');

      // If no existing code, generate a new one
      if (_userReferralCode == null || _userReferralCode!.isEmpty) {
        await _generateReferralCode();
      }
    } catch (e) {
      _setError('Failed to initialize referral service: $e');
      debugPrint('ReferralService initialization error: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Generate a new referral code for the current user
  Future<void> _generateReferralCode() async {
    try {
      // Generate a 8-character alphanumeric referral code
      const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
      final random = Random();
      
      // Create referral code with prefix 'PR' for PRONTOW
      final codeLength = 6;
      final generatedCode = 'PR${List.generate(codeLength, 
        (index) => chars[random.nextInt(chars.length)]).join()}';

      _userReferralCode = generatedCode;

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_referral_code', _userReferralCode!);

      notifyListeners();
      debugPrint('Generated new referral code: $_userReferralCode');
    } catch (e) {
      _setError('Failed to generate referral code: $e');
      debugPrint('Referral code generation error: $e');
    }
  }

  /// Get the referral message to share
  String getReferralMessage() {
    if (_userReferralCode == null) {
      return 'Join PRONTOW and get amazing deals on notebooks and gemstones! Download the app now.';
    }
    
    return '''🎉 Join PRONTOW with my referral code and get amazing benefits!

Use my referral code: $_userReferralCode

✨ What you get:
• 10 FREE game tokens on signup
• Exclusive deals on notebooks & gemstones
• Fast delivery & secure payments

Download PRONTOW now and start shopping!

#PRONTOW #Referral #ShoppingApp''';
  }

  /// Get the referral URL (if app has deep linking setup)
  String getReferralUrl() {
    if (_userReferralCode == null) {
      return 'https://prontow.com/app'; // Default app download link
    }
    
    return 'https://prontow.com/app?ref=$_userReferralCode';
  }

  /// Submit a referral (when someone uses this user's referral code)
  Future<bool> submitReferral(String referredUserId) async {
    _setLoading(true);
    _clearError();

    try {
      // This would typically make an API call to record the referral
      // For now, we'll simulate the success
      
      // Simulate API delay
      await Future.delayed(const Duration(seconds: 1));
      
      // In a real implementation, this would call:
      // final response = await http.post('/api/referrals', body: {...});
      
      debugPrint('Referral submitted for user: $referredUserId with code: $_userReferralCode');
      return true;
    } catch (e) {
      _setError('Failed to submit referral: $e');
      debugPrint('Referral submission error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Track referral action (analytics)
  Future<void> trackReferralShare() async {
    try {
      // This would typically send analytics event
      debugPrint('Referral share tracked for code: $_userReferralCode');
      
      // In a real implementation, this might call analytics service:
      // await AnalyticsService.track('referral_shared', {'code': _userReferralCode});
    } catch (e) {
      debugPrint('Failed to track referral share: $e');
    }
  }

  /// Get referral stats (how many people used this user's code)
  Future<Map<String, dynamic>> getReferralStats() async {
    try {
      // This would typically fetch from API
      // For demo purposes, return mock data
      return {
        'totalReferrals': 0,
        'successfulReferrals': 0,
        'tokensEarned': 0,
        'pendingReferrals': 0,
      };
    } catch (e) {
      debugPrint('Failed to get referral stats: $e');
      return {
        'totalReferrals': 0,
        'successfulReferrals': 0,
        'tokensEarned': 0,
        'pendingReferrals': 0,
      };
    }
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear all referral data (for logout, etc.)
  Future<void> clearReferralData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_referral_code');
      _userReferralCode = null;
      _clearError();
      notifyListeners();
      debugPrint('Referral data cleared');
    } catch (e) {
      debugPrint('Failed to clear referral data: $e');
    }
  }
}