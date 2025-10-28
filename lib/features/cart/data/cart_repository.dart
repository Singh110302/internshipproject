import '../../../core/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartRepository {
  final ApiService apiService;

  CartRepository({required this.apiService});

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
}