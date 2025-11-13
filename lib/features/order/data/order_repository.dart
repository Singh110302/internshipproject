import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/api_service.dart';
import '../../address/data/models/address_model.dart';
import 'models/order_model.dart';

class OrderRepository {
  final ApiService apiService;

  OrderRepository({required this.apiService});

  /// Create an order on the server.
  /// POST /api/orders with addressId and paymentMethod
  /// Returns OrderCreationResponse containing Order and Razorpay data.
  Future<OrderCreationResponse> createOrder({
    required Address address,
    String? token,
  }) async {
    try {
      // Get token from SharedPreferences if not provided
      String? authToken = token;
      if (authToken == null) {
        final prefs = await SharedPreferences.getInstance();
        authToken = prefs.getString('auth_token');
      }

      // Build headers
      final headers = <String, String>{};
      if (authToken != null && authToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $authToken';
      }

      print('[OrderRepository] Creating order with addressId: ${address.id} - ${address.label}');
      print('[OrderRepository] Using Razorpay payment method as requested');

      final json = await apiService.post(
        '/api/orders',
        headers: headers,
        body: {
          'paymentMethod': 'razorpay',
          'addressId': address.id,
        },
      );

      if (json == null) {
        throw Exception('Empty response from create order endpoint');
      }

      final bool status = json['status'] == true;
      if (!status) {
        throw Exception(json['message']?.toString() ?? 'Create order failed');
      }

      final data = json['data'];
      if (data is! Map<String, dynamic>) {
        throw Exception('Invalid response format: data is not a map');
      }

      // Return the complete response with Order and Razorpay data
      return OrderCreationResponse.fromJson(json);
    } catch (e) {
      throw Exception('Error creating order: $e');
    }
  }

  /// List orders for the authenticated user. GET /api/orders
  Future<List<Order>> listOrders({String? token}) async {
    try {
      // Get token from SharedPreferences if not provided
      String? authToken = token;
      if (authToken == null) {
        final prefs = await SharedPreferences.getInstance();
        authToken = prefs.getString('auth_token');
      }

      // Build headers
      final headers = <String, String>{};
      if (authToken != null && authToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $authToken';
      }

      final json = await apiService.get('/api/orders', headers: headers);
      
      if (json == null) {
        return [];
      }

      final bool status = json['status'] == true;
      
      // If status is false and message indicates no orders, return empty list
      if (!status) {
        final message = json['message']?.toString() ?? '';
        if (message.toLowerCase().contains('no orders found') || 
            message.toLowerCase().contains('not found')) {
          return [];
        }
        throw Exception(message.isNotEmpty ? message : 'List orders failed');
      }

      final data = json['data'];
      if (data is List) {
        return data
            .map((item) => Order.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      return [];
    } catch (e) {
      throw Exception('Error listing orders: $e');
    }
  }

  /// Get order by ID
  Future<Order> getOrderById({
    required String orderId,
    String? token,
  }) async {
    try {
      // Get token from SharedPreferences if not provided
      String? authToken = token;
      if (authToken == null) {
        final prefs = await SharedPreferences.getInstance();
        authToken = prefs.getString('auth_token');
      }

      // Build headers
      final headers = <String, String>{};
      if (authToken != null && authToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $authToken';
      }

      final json = await apiService.get('/api/orders/$orderId', headers: headers);

      if (json == null) {
        throw Exception('Empty response from get order endpoint');
      }

      final bool status = json['status'] == true;
      if (!status) {
        throw Exception(json['message']?.toString() ?? 'Get order failed');
      }

      final data = json['data'];
      if (data is! Map<String, dynamic>) {
        throw Exception('Invalid response format: data is not a map');
      }

      return Order.fromJson(data);
    } catch (e) {
      throw Exception('Error getting order: $e');
    }
  }

  /// Get order history with pagination and payment details
  /// POST /api/orders/history with razorpayOrderId, razorpayPaymentId, razorpaySignature
  Future<OrderHistoryResponse> getOrderHistory({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
    int page = 1,
    int limit = 10,
    String? token,
  }) async {
    try {
      // Get token from SharedPreferences if not provided
      String? authToken = token;
      if (authToken == null) {
        final prefs = await SharedPreferences.getInstance();
        authToken = prefs.getString('auth_token');
      }

      // Build headers
      final headers = <String, String>{};
      if (authToken != null && authToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $authToken';
      }

      print('[OrderRepository] Getting order history for razorpayOrderId: $razorpayOrderId');
      print('[OrderRepository] Page: $page, Limit: $limit');

      final json = await apiService.post(
        '/api/orders/history',
        headers: headers,
        body: {
          'razorpayOrderId': razorpayOrderId,
          'razorpayPaymentId': razorpayPaymentId,
          'razorpaySignature': razorpaySignature,
          'page': page,
          'limit': limit,
        },
      );

      if (json == null) {
        throw Exception('Empty response from order history endpoint');
      }

      final bool status = json['status'] == true;
      if (!status) {
        throw Exception(json['message']?.toString() ?? 'Get order history failed');
      }

      return OrderHistoryResponse.fromJson(json);
    } catch (e) {
      throw Exception('Error getting order history: $e');
    }
  }

  /// Get order tracking details by order ID
  /// GET /api/orders/tracking/{orderId}
  Future<OrderTrackingResponse> getOrderTracking({
    required String orderId,
    String? token,
  }) async {
    try {
      // Get token from SharedPreferences if not provided
      String? authToken = token;
      if (authToken == null) {
        final prefs = await SharedPreferences.getInstance();
        authToken = prefs.getString('auth_token');
      }

      // Build headers
      final headers = <String, String>{};
      if (authToken != null && authToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $authToken';
      }

      print('[OrderRepository] Getting order tracking for orderId: $orderId');

      final json = await apiService.get(
        '/api/orders/tracking/$orderId',
        headers: headers,
      );

      if (json == null) {
        throw Exception('Empty response from order tracking endpoint');
      }

      final bool status = json['status'] == true;
      if (!status) {
        throw Exception(json['message']?.toString() ?? 'Get order tracking failed');
      }

      return OrderTrackingResponse.fromJson(json);
    } catch (e) {
      throw Exception('Error getting order tracking: $e');
    }
  }
}
