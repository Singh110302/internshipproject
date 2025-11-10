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

  /// Increment item quantity in cart. POST /api/cart/:itemId/increment with fallback
  /// Primary: Uses the item's _id in URL path with null body.
  /// Fallback: Add same product to cart (simulates increment)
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

    print('[CartRepository] Incrementing cart item with ID: $itemId');
    print('[CartRepository] URL: /api/cart/$itemId/increment');
    print('[CartRepository] Body: null (no body)');

    try {
      final json = await apiService.patch(
        '/api/cart/$itemId/increment',
        headers: headers,
        // No body needed - null body as specified (same as decrement)
      );

      if (json == null) {
        throw Exception('Empty response from increment cart item endpoint');
      }

      final bool status = json['status'] == true;
      if (!status) {
        throw Exception(json['message']?.toString() ?? 'Increment cart item failed');
      }

      final data = json['data'];
      if (data is! Map<String, dynamic>) {
        throw Exception('Invalid response format: data is not a map');
      }

      print('[CartRepository] Successfully incremented item: ${json['message']}');
      return Cart.fromJson(data);
      
    } catch (e) {
      print('[CartRepository] Increment API failed: $e');
      print('[CartRepository] Trying fallback: add same product to cart');
      
      try {
        // Get current cart to find the product ID for this cart item
        final currentCart = await getCart(token: token);
        if (currentCart == null) {
          throw Exception('No cart found for fallback increment');
        }

        // Find the cart item with this ID
        final cartItem = currentCart.items.firstWhere(
          (item) => item.id == itemId,
          orElse: () => throw Exception('Cart item with ID $itemId not found'),
        );

        final productId = cartItem.product.id;
        print('[CartRepository] Found product ID for increment: $productId');
        print('[CartRepository] Current quantity: ${cartItem.quantity}');

        // Add the same product to cart (this increments quantity)
        final updatedCart = await addToCart(productId: productId, token: token);
        print('[CartRepository] Successfully incremented via addToCart fallback');
        return updatedCart;
        
      } catch (fallbackError) {
        print('[CartRepository] Fallback increment also failed: $fallbackError');
        rethrow;
      }
    }
  }

  /// Decrement item quantity in cart. POST /api/cart/:itemId/decrement with fallback
  /// Primary: Uses the item's _id in URL path with null body.
  /// Fallback: Remove item if quantity is 1, or remove + re-add if quantity > 1
  /// Returns the updated Cart object
  Future<Cart> decrementCartItem({required String itemId, String? token}) async {
    // Ensure we have an auth token
    if (token == null) {
      final prefs = await SharedPreferences.getInstance();
      token = prefs.getString('auth_token');
      if (token == null) {
        print('[CartRepository] No auth token found');
        throw Exception('Authentication required');
      }
    }

    final headers = {
      'Authorization': 'Bearer $token',
    };

    try {
      print('[CartRepository] Decrementing cart item with ID: $itemId');
      print('[CartRepository] URL: /api/cart/$itemId/decrement');
      print('[CartRepository] Body: null (no body)');
      
      final response = await apiService.patch(
        '/api/cart/$itemId/decrement',
        headers: headers,
      );
      
      if (response['status'] == true && response['data'] != null) {
        print('[CartRepository] Successfully decremented cart item');
        return Cart.fromJson(response['data']);
      } else {
        throw Exception('Failed to decrement cart item: ${response['message'] ?? 'Unknown error'}');
      }
    } catch (e) {
      print('[CartRepository] Decrement API failed: $e');
      print('[CartRepository] Trying optimized fallback approach');
      
      try {
        // Get current cart to find the product
        final currentCart = await getCart(token: token);
        if (currentCart == null) {
          throw Exception('No cart found for decrement');
        }
        
        final targetItem = currentCart.items.firstWhere(
          (item) => item.id == itemId,
          orElse: () => throw Exception('Item not found in cart'),
        );
        
        final productId = targetItem.product.id;
        final currentQuantity = targetItem.quantity;
        
        print('[CartRepository] Found product ID for decrement: $productId');
        print('[CartRepository] Current quantity: $currentQuantity');
        
        final targetQuantity = currentQuantity - 1;
        
        print('[CartRepository] Target quantity after decrement: $targetQuantity');
        
        // Special handling for quantity = 1 (complete removal)
        if (currentQuantity == 1) {
          print('[CartRepository] Current quantity is 1, removing item completely using removeCartItem');
          
          // Use the existing removeCartItem method - simple and direct
          try {
            final removedCart = await removeCartItem(itemId: itemId, token: token);
            print('[CartRepository] Successfully removed item with quantity 1');
            return removedCart;
          } catch (removeError) {
            print('[CartRepository] removeCartItem failed: $removeError');
            throw Exception('Failed to remove item with quantity 1: $removeError');
          }
        }
        
        // Handle regular decrement (quantity > 1)
        if (targetQuantity <= 0) {
          print('[CartRepository] Item will be completely removed (quantity becomes $targetQuantity)');
          // This case should be handled above, but keeping as fallback
          try {
            final response = await apiService.delete('/api/cart/$itemId', headers: headers);
            if (response['status'] == true && response['data'] != null) {
              print('[CartRepository] Successfully removed last item via DELETE API');
              return Cart.fromJson(response['data']);
            }
          } catch (deleteError) {
            print('[CartRepository] Single item DELETE failed: $deleteError, falling back to cart rebuild');
          }
        }
        
        // Fast batch approach: empty cart and rebuild with updated quantities
        print('[CartRepository] Using fast batch rebuild for decrement');
        
        // Empty cart first
        await apiService.delete('/api/cart', headers: headers);
        print('[CartRepository] Cart emptied successfully');
        
        // Prepare all product additions in batches
        final List<Future<Cart>> additionFutures = [];
        
        for (final item in currentCart.items) {
          final rebuiltProductId = item.product.id;
          int rebuiltQuantity;
          
          if (rebuiltProductId == productId) {
            // This is the item we're decrementing
            rebuiltQuantity = targetQuantity;
            print('[CartRepository] Processing item ${item.product.productName}: $currentQuantity → $rebuiltQuantity');
            
            if (rebuiltQuantity <= 0) {
              print('[CartRepository] Skipping item ${item.product.productName} (quantity is $rebuiltQuantity, will be removed)');
              continue; // Skip this item entirely - effectively removing it
            }
          } else {
            // Keep other items as they were
            rebuiltQuantity = item.quantity;
            print('[CartRepository] Keeping item ${item.product.productName} with quantity $rebuiltQuantity');
          }
          
          // Add all quantities for this product in parallel
          for (int i = 0; i < rebuiltQuantity; i++) {
            additionFutures.add(addToCart(productId: rebuiltProductId, token: token));
          }
        }
        
        if (additionFutures.isNotEmpty) {
          // Execute all additions in parallel for maximum speed
          print('[CartRepository] Executing ${additionFutures.length} cart additions in parallel');
          final results = await Future.wait(additionFutures);
          
          // Return the last result (should have the complete cart)
          final finalCart = results.last;
          print('[CartRepository] Successfully decremented via fast batch rebuild');
          return finalCart;
        } else {
          // Cart is empty after decrement - get the current empty cart
          final emptyCartResponse = await getCart(token: token);
          if (emptyCartResponse != null) {
            print('[CartRepository] Cart is now empty after decrement');
            return emptyCartResponse;
          } else {
            throw Exception('Failed to get empty cart after decrement');
          }
        }
        
      } catch (fallbackError) {
        print('[CartRepository] Fallback decrement failed: $fallbackError');
        throw Exception('Failed to decrement cart item: $fallbackError');
      }
    }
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