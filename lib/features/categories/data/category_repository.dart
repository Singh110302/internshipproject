import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/api_service.dart';
import 'models/category_model.dart';

class CategoryRepository {
  final ApiService apiService;

  CategoryRepository({required this.apiService});

  /// Get all categories
  Future<CategoriesResponse> getCategories({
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

      // Build query parameters into the path
      final path = '/api/categories?page=$page&limit=$limit';

      // Build headers with token if available
      final headers = authToken != null
          ? {'Authorization': 'Bearer $authToken'}
          : <String, String>{};

      final data = await apiService.get(path, headers: headers);

      if (data is Map<String, dynamic>) {
        if (data['status'] == true && data['data'] != null) {
          return CategoriesResponse.fromJson(data['data'] as Map<String, dynamic>);
        } else {
          throw Exception(data['message'] ?? 'Failed to fetch categories');
        }
      } else {
        throw Exception('Invalid response format');
      }
    } catch (e) {
      throw Exception('Error fetching categories: $e');
    }
  }

  /// Get category by ID
  Future<Category> getCategoryById({
    required String categoryId,
    String? token,
  }) async {
    try {
      // Get token from SharedPreferences if not provided
      String? authToken = token;
      if (authToken == null) {
        final prefs = await SharedPreferences.getInstance();
        authToken = prefs.getString('auth_token');
      }

      // Build headers with token if available
      final headers = authToken != null
          ? {'Authorization': 'Bearer $authToken'}
          : <String, String>{};

      final data = await apiService.get('/api/categories/$categoryId', headers: headers);

      if (data is Map<String, dynamic>) {
        if (data['status'] == true && data['data'] != null) {
          return Category.fromJson(data['data'] as Map<String, dynamic>);
        } else {
          throw Exception(data['message'] ?? 'Failed to fetch category');
        }
      } else {
        throw Exception('Invalid response format');
      }
    } catch (e) {
      throw Exception('Error fetching category: $e');
    }
  }

  /// Get parent categories only
  Future<List<Category>> getParentCategories({
    String? token,
  }) async {
    try {
      final response = await getCategories(
        page: 1,
        limit: 100, // Get all parent categories
        token: token,
      );
      
      // Filter to get only parent categories (where parent is null)
      return response.rows.where((cat) => cat.isParentCategory).toList();
    } catch (e) {
      throw Exception('Error fetching parent categories: $e');
    }
  }
}
