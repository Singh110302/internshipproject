import '../../../core/services/api_service.dart';

class ProductRepository {
  final ApiService apiService;

  ProductRepository({required this.apiService});

  /// Fetch products from server. GET /api/products
  /// Returns list of product maps (data.rows) on success.
  Future<List<Map<String, dynamic>>> getProducts({String? token}) async {
    final headers = <String, String>{};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    final json = await apiService.get('/api/products', headers: headers);
    if (json == null) throw Exception('Empty response from get products endpoint');
    final bool status = json['status'] == true;
    if (!status) throw Exception(json['message']?.toString() ?? 'Get products failed');

    final data = json['data'];
    if (data is Map && data['rows'] is List) {
      final rows = data['rows'] as List;
      return rows.map((e) => e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{}).toList();
    }
    return <Map<String, dynamic>>[];
  }
}
