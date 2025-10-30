import 'package:http/http.dart';

import '../../../core/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartRepository {
  final ApiService apiService;

  CartRepository({
    ApiService? apiService,
  }) : this.apiService = apiService ?? ApiService(
    baseUrl: 'http://13.61.23.154:5000',
    enableLogging: true
  );

  /// Add a product to the cart. POST /api/cart
  /// Requires authentication token.
  /// Body: { productId: string }
  Future<Map<String, dynamic>> addToCart({
    required String productId,
    String? token,
  }) async {
    // Ensure we have an auth token
    if (token == null) {
      final prefs = await SharedPreferences.getInstance();
      token = prefs.getString('auth_token');
      if (token == null) {
        throw Exception('Authentication required');
      }
    }

    final headers = {
      'Authorization': 'Bearer $token',
    };

    final body = {
      'productId': productId,
    };

    final json = await apiService.post(
      '/api/cart',
      headers: headers,
      body: body,
    );

    if (json == null) {
      throw Exception('Empty response from add to cart endpoint');
    }

    final bool status = json['status'] == true;
    if (!status) {
      throw Exception(json['message']?.toString() ?? 'Add to cart failed');
    }

    final data = json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : <String, dynamic>{};
    return data;
  }

  /// Increment item quantity in cart. POST /api/cart/:itemId/increment
  /// Requires authentication token.
  Future<Map<String, dynamic>> incrementCartItem({
    required String itemId,
    String? token,
  }) async {
    // Ensure we have an auth token
    if (token == null) {
      final prefs = await SharedPreferences.getInstance();
      token = prefs.getString('auth_token');
      if (token == null) {
        throw Exception('Authentication required');
      }
    }

    final headers = {
      'Authorization': 'Bearer $token',
    };

    final json = await apiService.post(
      '/api/cart/$itemId/increment',
      headers: headers,
      // No body needed for increment
    );

    if (json == null) {
      throw Exception('Empty response from increment cart item endpoint');
    }

    final bool status = json['status'] == true;
    if (!status) {
      throw Exception(json['message']?.toString() ?? 'Increment cart item failed');
    }

    final data = json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : <String, dynamic>{};
    return data;
  }

  /// Get cart contents. GET /api/cart
  /// Requires authentication token.
  Future<List<Map<String, dynamic>>> getCart({String? token}) async {
    // Ensure we have an auth token
    if (token == null) {
      final prefs = await SharedPreferences.getInstance();
      token = prefs.getString('auth_token');
      if (token == null) {
        throw Exception('Authentication required');
      }
    }

    final headers = {
      'Authorization': 'Bearer $token',
    };

    final json = await apiService.get('/api/cart', headers: headers);
    if (json == null) {
      throw Exception('Empty response from get cart endpoint');
    }

    final bool status = json['status'] == true;
    if (!status) {
      throw Exception(json['message']?.toString() ?? 'Get cart failed');
    }

    final data = json['data'];
    if (data is List) {
      return data.map((e) => e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{}).toList();
    }
    return [];
  }

  /// Select an address for the cart. POST /api/cart/select-address
  /// Requires authentication token.
  /// Body: { addressId: string }
  Future<Map<String, dynamic>> selectCartAddress({
    required String addressId,
    String? token,
  }) async {
    // Ensure we have an auth token
    if (token == null) {
      final prefs = await SharedPreferences.getInstance();
      token = prefs.getString('auth_token');
      if (token == null) {
        throw Exception('Authentication required');
      }
    }

    final headers = {
      'Authorization': 'Bearer $token',
    };

    final body = {
      'addressId': addressId,
    };

    final json = await apiService.post(
      '/api/cart/select-address',
      headers: headers,
      body: body,
    );

    if (json == null) {
      throw Exception('Empty response from select cart address endpoint');
    }

    final bool status = json['status'] == true;
    if (!status) {
      throw Exception(json['message']?.toString() ?? 'Select cart address failed');
    }

    final data = json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : <String, dynamic>{};
    return data;
  }

  /// Empty/Clear the cart. DELETE /api/cart
  /// Requires authentication token.
  Future<Map<String, dynamic>> emptyCart({String? token}) async {
    // Ensure we have an auth token
    if (token == null) {
      final prefs = await SharedPreferences.getInstance();
      token = prefs.getString('auth_token');
      if (token == null) {
        throw Exception('Authentication required');
      }
    }

    final headers = {
      'Authorization': 'Bearer $token',
    };

    final json = await apiService.delete(
      '/api/cart',
      headers: headers,
    );

    if (json == null) {
      throw Exception('Empty response from clear cart endpoint');
    }

    final bool status = json['status'] == true;
    if (!status) {
      throw Exception(json['message']?.toString() ?? 'Clear cart failed');
    }

    final data = json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : <String, dynamic>{};
    return data;
  }
}