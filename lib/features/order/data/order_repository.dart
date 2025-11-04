import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/api_service.dart';
import '../../address/data/models/address_model.dart';
import 'models/order_model.dart';

class OrderRepository {
  final ApiService apiService;

  OrderRepository({required this.apiService});

  /// Create an order on the server.
  /// POST /api/orders with complete address information
  /// Returns the created Order object.
  Future<Order> createOrder({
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

      print('[OrderRepository] Creating order with address: ${address.id} - ${address.label}');
      print('[OrderRepository] Sending complete address object since cart API is not available');

      final json = await apiService.post(
        '/api/orders',
        headers: headers,
        body: {
          'address': {
            'addressId': address.id,
            'street': address.street,
            'city': address.city,
            'state': address.state,
            'zip': address.zip,
            'country': address.country,
            'label': address.label,
          },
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

      return Order.fromJson(data);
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
}
