import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/api_service.dart';

/// Coupon model to represent discount information
class Coupon {
  final String code;
  final String type; // 'percentage', 'fixed'
  final double value; // discount value
  final double? minOrderAmount; // minimum order amount required
  final double? maxDiscountAmount; // maximum discount cap
  final String description;
  final DateTime? expiryDate;
  final bool isActive;

  const Coupon({
    required this.code,
    required this.type,
    required this.value,
    this.minOrderAmount,
    this.maxDiscountAmount,
    required this.description,
    this.expiryDate,
    this.isActive = true,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      code: json['code'] as String,
      type: json['type'] as String,
      value: (json['value'] as num).toDouble(),
      minOrderAmount: json['minOrderAmount'] != null 
          ? (json['minOrderAmount'] as num).toDouble() 
          : null,
      maxDiscountAmount: json['maxDiscountAmount'] != null 
          ? (json['maxDiscountAmount'] as num).toDouble() 
          : null,
      description: json['description'] as String? ?? '',
      expiryDate: json['expiryDate'] != null 
          ? DateTime.parse(json['expiryDate'] as String) 
          : null,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'type': type,
      'value': value,
      if (minOrderAmount != null) 'minOrderAmount': minOrderAmount,
      if (maxDiscountAmount != null) 'maxDiscountAmount': maxDiscountAmount,
      'description': description,
      if (expiryDate != null) 'expiryDate': expiryDate!.toIso8601String(),
      'isActive': isActive,
    };
  }

  /// Calculate discount amount based on cart subtotal
  double calculateDiscount(double subtotal) {
    if (!isActive) return 0.0;
    
    // Check minimum order amount requirement
    if (minOrderAmount != null && subtotal < minOrderAmount!) {
      return 0.0;
    }

    double discountAmount = 0.0;
    
    if (type == 'percentage') {
      discountAmount = subtotal * (value / 100);
    } else if (type == 'fixed') {
      discountAmount = value;
    }

    // Apply maximum discount cap if specified
    if (maxDiscountAmount != null && discountAmount > maxDiscountAmount!) {
      discountAmount = maxDiscountAmount!;
    }

    // Ensure discount doesn't exceed cart subtotal
    return discountAmount > subtotal ? subtotal : discountAmount;
  }

  @override
  String toString() => 'Coupon(code: $code, type: $type, value: $value)';
}

/// Service for managing coupon operations
class CouponService extends ChangeNotifier {
  final ApiService apiService;
  
  bool _isLoading = false;
  String? _error;
  Coupon? _appliedCoupon;
  List<Coupon> _availableCoupons = [];

  CouponService({required this.apiService});

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  Coupon? get appliedCoupon => _appliedCoupon;
  List<Coupon> get availableCoupons => List.unmodifiable(_availableCoupons);
  bool get hasCouponApplied => _appliedCoupon != null;

  /// Apply a coupon code
  Future<void> applyCoupon(String code, {double? cartSubtotal}) async {
    if (code.trim().isEmpty) {
      throw ArgumentError('Coupon code cannot be empty');
    }

    _setLoading(true);
    _error = null;
    
    try {
      // Get auth token
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      
      final headers = <String, String>{};
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      print('[CouponService] Applying coupon: $code');
      
      // API call to validate and apply coupon
      final json = await apiService.post(
        '/api/coupons/apply',
        headers: headers,
        body: {
          'couponCode': code.toUpperCase().trim(),
          if (cartSubtotal != null) 'cartAmount': cartSubtotal,
        },
      );

      if (json == null) {
        throw Exception('Empty response from coupon endpoint');
      }

      final bool status = json['status'] == true;
      if (!status) {
        throw Exception(json['message']?.toString() ?? 'Invalid coupon code');
      }

      final couponData = json['data'];
      if (couponData is! Map<String, dynamic>) {
        throw Exception('Invalid coupon response format');
      }

      _appliedCoupon = Coupon.fromJson(couponData);
      
      print('[CouponService] Coupon applied successfully: ${_appliedCoupon!.code}');
      print('[CouponService] Discount: ${_appliedCoupon!.calculateDiscount(cartSubtotal ?? 0)}');
      
    } catch (e) {
      _error = e.toString();
      print('[CouponService] Error applying coupon: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Remove applied coupon
  Future<void> removeCoupon() async {
    _setLoading(true);
    
    try {
      // If we have an applied coupon, optionally call API to remove it
      if (_appliedCoupon != null) {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('auth_token');
        
        final headers = <String, String>{};
        if (token != null && token.isNotEmpty) {
          headers['Authorization'] = 'Bearer $token';
        }

        print('[CouponService] Removing coupon: ${_appliedCoupon!.code}');

        // Optional API call to remove coupon (depends on backend implementation)
        try {
          await apiService.post(
            '/api/coupons/remove',
            headers: headers,
            body: {'couponCode': _appliedCoupon!.code},
          );
        } catch (e) {
          // If API call fails, we still remove the coupon locally
          print('[CouponService] API removal failed, removing locally: $e');
        }
      }
      
      _appliedCoupon = null;
      _error = null;
      
      print('[CouponService] Coupon removed successfully');
      
    } catch (e) {
      _error = e.toString();
      print('[CouponService] Error removing coupon: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Load available coupons for the user
  Future<void> loadAvailableCoupons() async {
    _setLoading(true);
    _error = null;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      
      final headers = <String, String>{};
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final json = await apiService.get(
        '/api/coupons/available',
        headers: headers,
      );

      if (json == null) {
        throw Exception('Empty response from available coupons endpoint');
      }

      final bool status = json['status'] == true;
      if (!status) {
        throw Exception(json['message']?.toString() ?? 'Failed to load coupons');
      }

      final couponsData = json['data'];
      if (couponsData is List) {
        _availableCoupons = couponsData
            .cast<Map<String, dynamic>>()
            .map((json) => Coupon.fromJson(json))
            .toList();
      } else {
        _availableCoupons = [];
      }

      print('[CouponService] Loaded ${_availableCoupons.length} available coupons');
      
    } catch (e) {
      _error = e.toString();
      _availableCoupons = [];
      print('[CouponService] Error loading coupons: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Calculate discount for current applied coupon
  double calculateDiscount(double cartSubtotal) {
    if (_appliedCoupon == null) return 0.0;
    return _appliedCoupon!.calculateDiscount(cartSubtotal);
  }

  /// Check if coupon meets minimum order requirements
  bool isCouponValid(double cartSubtotal) {
    if (_appliedCoupon == null) return false;
    
    // Check expiry date
    if (_appliedCoupon!.expiryDate != null && 
        _appliedCoupon!.expiryDate!.isBefore(DateTime.now())) {
      return false;
    }
    
    // Check minimum order amount
    if (_appliedCoupon!.minOrderAmount != null && 
        cartSubtotal < _appliedCoupon!.minOrderAmount!) {
      return false;
    }
    
    return _appliedCoupon!.isActive;
  }

  /// Get coupon validation message
  String? getCouponValidationMessage(double cartSubtotal) {
    if (_appliedCoupon == null) return null;
    
    if (_appliedCoupon!.expiryDate != null && 
        _appliedCoupon!.expiryDate!.isBefore(DateTime.now())) {
      return 'Coupon has expired';
    }
    
    if (_appliedCoupon!.minOrderAmount != null && 
        cartSubtotal < _appliedCoupon!.minOrderAmount!) {
      return 'Minimum order amount is ₹${_appliedCoupon!.minOrderAmount!.toStringAsFixed(0)}';
    }
    
    if (!_appliedCoupon!.isActive) {
      return 'Coupon is not active';
    }
    
    return null;
  }

  /// Reset service state
  void reset() {
    _appliedCoupon = null;
    _availableCoupons = [];
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}