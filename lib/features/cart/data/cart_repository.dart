import '../../../core/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/cart_models.dart';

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
  /// Returns the updated Cart object
  Future<Cart> addToCart({
    required String productId,
    String? token,
  }) async {
    print('[CartRepository] addToCart called with productId: $productId');
    
    // Ensure we have an auth token
    if (token == null) {
      final prefs = await SharedPreferences.getInstance();
      token = prefs.getString('auth_token');
      if (token == null) {
        print('[CartRepository] No auth token found');
        throw Exception('Authentication required');
      }
    }
    print('[CartRepository] Using auth token: ${token?.substring(0, 10)}...');

    final headers = {
      'Authorization': 'Bearer $token',
    };

    final body = {
      'productId': productId,
    };
    
    print('[CartRepository] Making POST request to /api/cart with body: $body');

    final json = await apiService.post(
      '/api/cart',
      headers: headers,
      body: body,
    );
    
    print('[CartRepository] API response: $json');

    if (json == null) {
      print('[CartRepository] Received null response');
      throw Exception('Empty response from add to cart endpoint');
    }

    final bool status = json['status'] == true;
    if (!status) {
      print('[CartRepository] API returned status false: ${json['message']}');
      throw Exception(json['message']?.toString() ?? 'Add to cart failed');
    }

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      print('[CartRepository] Invalid data format in response');
      throw Exception('Invalid response format: data is not a map');
    }

    print('[CartRepository] Successfully parsed cart data');
    return Cart.fromJson(data);
  }

  /// Increment item quantity in cart. 
  /// Tries multiple endpoint patterns to find the correct one.
  /// Returns the updated Cart object
  Future<Cart> incrementCartItem({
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

    final body = {
      'itemId': itemId,
    };

    print('[CartRepository] Incrementing cart item with ID: $itemId');
    
    // Try different endpoint patterns
    final endpoints = [
      '/api/cart/increment',           // Pattern 1: Simple increment
      '/api/cart/item/increment',      // Pattern 2: Item-specific path
      '/api/cart/$itemId/increment',   // Pattern 3: ItemId in path (original)
      '/api/cart/items/increment',     // Pattern 4: Items plural
      '/api/cart/update',              // Pattern 5: Update endpoint
    ];

    Exception? lastException;
    
    for (String endpoint in endpoints) {
      try {
        print('[CartRepository] Trying endpoint: $endpoint');
        print('[CartRepository] Body: $body');

        final json = await apiService.post(
          endpoint,
          headers: headers,
          body: body,
        );

        if (json != null) {
          final bool status = json['status'] == true;
          if (status) {
            final data = json['data'];
            if (data is Map<String, dynamic>) {
              print('[CartRepository] SUCCESS with endpoint: $endpoint');
              return Cart.fromJson(data);
            }
          }
        }
      } catch (e) {
        print('[CartRepository] Failed with endpoint $endpoint: $e');
        lastException = e as Exception;
        continue; // Try next endpoint
      }
    }

    // If we get here, all endpoints failed
    throw lastException ?? Exception('All increment endpoints failed');
  }

  /// Decrement item quantity in cart. POST /api/cart/:itemId/decrement
  /// Uses the item's _id (not product ID) in URL path with null body.
  /// Returns the updated Cart object
  Future<Cart> decrementCartItem({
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

    print('[CartRepository] Decrementing cart item with ID: $itemId');
    print('[CartRepository] URL: /api/cart/$itemId/decrement');
    print('[CartRepository] Body: null (no body)');

    final json = await apiService.post(
      '/api/cart/$itemId/decrement',
      headers: headers,
      // No body needed - null body as specified
    );

    if (json == null) {
      throw Exception('Empty response from decrement cart item endpoint');
    }

    final bool status = json['status'] == true;
    if (!status) {
      throw Exception(json['message']?.toString() ?? 'Decrement cart item failed');
    }

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid response format: data is not a map');
    }

    print('[CartRepository] Successfully decremented item: ${json['message']}');
    return Cart.fromJson(data);
  }

  /// Remove an item from cart. DELETE /api/cart/:itemId
  /// Requires authentication token.
  /// Returns the updated Cart object
  Future<Cart> removeCartItem({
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

    final json = await apiService.delete(
      '/api/cart/$itemId',
      headers: headers,
    );

    if (json == null) {
      throw Exception('Empty response from remove cart item endpoint');
    }

    final bool status = json['status'] == true;
    if (!status) {
      throw Exception(json['message']?.toString() ?? 'Remove cart item failed');
    }

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid response format: data is not a map');
    }

    return Cart.fromJson(data);
  }

  /// Get cart contents. GET /api/cart
  /// Requires authentication token.
  /// Returns the Cart object
  Future<Cart?> getCart({String? token}) async {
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
    
    print('GET CART RESPONSE: $json'); // Debug log
    
    if (json == null) {
      print('GET CART: Response is null');
      return null;
    }

    final bool status = json['status'] == true;
    
    // Handle "no cart found" gracefully
    if (!status) {
      final message = json['message']?.toString() ?? '';
      print('GET CART: Status is false, message: $message');
      if (message.toLowerCase().contains('no cart found') || 
          message.toLowerCase().contains('not found') ||
          message.toLowerCase().contains('cart is empty')) {
        return null;
      }
      throw Exception(message.isNotEmpty ? message : 'Get cart failed');
    }

    final data = json['data'];
    
    print('GET CART DATA: $data'); // Debug log
    print('GET CART DATA TYPE: ${data.runtimeType}'); // Debug log
    
    // Handle null or invalid data
    if (data == null) {
      print('GET CART: Data is null');
      return null;
    }
    
    if (data is! Map<String, dynamic>) {
      print('GET CART: Data is not a Map, type is ${data.runtimeType}');
      return null;
    }

    try {
      final cart = Cart.fromJson(data);
      print('GET CART: Successfully parsed cart with ${cart.items.length} items');
      return cart;
    } catch (e, stackTrace) {
      print('GET CART ERROR: Failed to parse cart: $e');
      print('STACK TRACE: $stackTrace');
      rethrow;
    }
  }

  /// Select an address for the cart. POST /api/cart/select-address  
  /// Requires authentication token.
  /// Body: { addressId: string }
  /// Returns the updated Cart object
  Future<Cart> selectCartAddress({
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

    print('[CartRepository] Calling POST /api/cart/select-address with addressId: $addressId');
    print('[CartRepository] Full URL will be: ${apiService.baseUrl}/api/cart/select-address');
    print('[CartRepository] Headers: $headers');
    print('[CartRepository] Body: $body');
    
    try {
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

      final data = json['data'];
      if (data is! Map<String, dynamic>) {
        throw Exception('Invalid response format: data is not a map');
      }

      print('[CartRepository] Successfully selected address in cart: ${json['message']}');
      return Cart.fromJson(data);
      
    } catch (postError) {
      print('[CartRepository] POST failed, trying PUT method: $postError');
      
      // Try PUT as alternative
      final json = await apiService.put(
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

      final data = json['data'];
      if (data is! Map<String, dynamic>) {
        throw Exception('Invalid response format: data is not a map');
      }

      print('[CartRepository] Successfully selected address in cart via PUT: ${json['message']}');
      return Cart.fromJson(data);
    }
  }

  /// Empty/Clear the cart. DELETE /api/cart
  /// Requires authentication token.
  /// Returns the updated (empty) Cart object
  Future<Cart> emptyCart({String? token}) async {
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

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid response format: data is not a map');
    }

    return Cart.fromJson(data);
  }
}