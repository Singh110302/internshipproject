import '../../../core/services/api_service.dart';

class OrderRepository {
  final ApiService apiService;

  OrderRepository({required this.apiService});

  /// Create an order on the server.
  /// POST /api/orders with body { addressId }
  /// Returns the parsed JSON response as Map<String, dynamic>.
  Future<Map<String, dynamic>> createOrder(String addressId, {String? token}) async {
    final headers = <String, String>{};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    final json = await apiService.post(
      '/api/orders',
      headers: headers,
      body: {
        'addressId': addressId,
      },
    );

    if (json == null) throw Exception('Empty response from create order endpoint');
    final data = json is Map<String, dynamic> ? Map<String, dynamic>.from(json) : <String, dynamic>{};
    return data;
  }

  /// List orders for the authenticated user. GET /api/orders
  Future<List<Map<String, dynamic>>> listOrders({String? token}) async {
    final headers = <String, String>{};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    final json = await apiService.get('/api/orders', headers: headers);
    if (json == null) throw Exception('Empty response from list orders endpoint');
    final bool status = json['status'] == true;
    if (!status) throw Exception(json['message']?.toString() ?? 'List orders failed');

    final data = json['data'];
    if (data is List) {
      return data.map((e) => e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{}).toList();
    }
    return <Map<String, dynamic>>[];
  }
}
