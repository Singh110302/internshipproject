import '../../../core/services/api_service.dart';
import 'models/product_models.dart';

class ProductRepository {
  final ApiService apiService;

  ProductRepository({required this.apiService});

  /// Fetch products from server. GET /api/products
  /// Returns paginated response of products on success.
  Future<PaginatedResponse<Product>> getProducts({String? token}) async {
    final headers = <String, String>{};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    final json = await apiService.get('/api/products', headers: headers);
    if (json == null) throw Exception('Empty response from get products endpoint');
    final bool status = json['status'] == true;
    if (!status) throw Exception(json['message']?.toString() ?? 'Get products failed');

    final data = json['data'];
    if (data is! Map<String, dynamic>) throw Exception('Invalid response format: data is not a map');
    
    return PaginatedResponse.fromJson(
      Map<String, dynamic>.from(data),
      (json) => Product.fromJson(json),
    );
  }

  /// Fetch filtered products with pagination and sorting
  /// GET /api/products?page=1&limit=10&sortBy=mrp&sortOrder=asc
  /// Parameters:
  /// - page: Page number (default: 1)
  /// - limit: Items per page (default: 10)
  /// - sortBy: Field to sort by (e.g., 'mrp', 'productName', 'stock')
  /// - sortOrder: Sort order ('asc' or 'desc')
  /// - categoryId: Filter by category ID
  /// - brandName: Filter by brand name
  /// - token: Authentication token
  Future<PaginatedResponse<Product>> getFilteredProducts({
    int page = 1,
    int limit = 10,
    String? sortBy,
    String? sortOrder,
    String? categoryId,
    String? brandName,
    String? token,
  }) async {
    // Build query parameters
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (sortBy != null && sortBy.isNotEmpty) {
      queryParams['sortBy'] = sortBy;
    }

    if (sortOrder != null && sortOrder.isNotEmpty) {
      queryParams['sortOrder'] = sortOrder;
    }

    if (categoryId != null && categoryId.isNotEmpty) {
      queryParams['category'] = categoryId;
    }

    if (brandName != null && brandName.isNotEmpty) {
      queryParams['brandName'] = brandName;
    }

    // Build URL with query parameters
    final queryString = queryParams.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');
    final path = '/api/products?$queryString';

    // Build headers
    final headers = <String, String>{};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    final json = await apiService.get(path, headers: headers);
    if (json == null) {
      throw Exception('Empty response from get filtered products endpoint');
    }

    final bool status = json['status'] == true;
    if (!status) {
      throw Exception(json['message']?.toString() ?? 'Get filtered products failed');
    }

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid response format: data is not a map');
    }

    return PaginatedResponse.fromJson(
      Map<String, dynamic>.from(data),
      (json) => Product.fromJson(json),
    );
  }
}
