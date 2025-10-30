import 'package:flutter/foundation.dart' hide Category;
import '../category_repository.dart';
import '../models/category_model.dart';

class CategoryService extends ChangeNotifier {
  final CategoryRepository repository;
  
  bool _isLoading = false;
  String? _error;
  List<Category> _categories = [];
  List<Category> _parentCategories = [];
  int _currentPage = 1;
  int _totalCategories = 0;
  int _limit = 10;

  CategoryService({required this.repository});

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Category> get categories => _categories;
  List<Category> get parentCategories => _parentCategories;
  int get currentPage => _currentPage;
  int get totalCategories => _totalCategories;
  int get limit => _limit;
  bool get hasMore => _categories.length < _totalCategories;

  /// Load categories from server
  Future<void> loadCategories({
    int page = 1,
    int limit = 10,
    String? token,
    bool append = false,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await repository.getCategories(
        page: page,
        limit: limit,
        token: token,
      );
      
      if (append) {
        _categories.addAll(response.rows);
      } else {
        _categories = response.rows;
      }
      
      _currentPage = response.page;
      _totalCategories = response.total;
      _limit = response.limit;
      _error = null;
    } catch (e) {
      _error = e.toString();
      if (!append) {
        _categories = [];
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh categories (reload from page 1)
  Future<void> refreshCategories({String? token}) async {
    _currentPage = 1;
    await loadCategories(page: 1, limit: _limit, token: token);
  }

  /// Load more categories (pagination)
  Future<void> loadMoreCategories({String? token}) async {
    if (!hasMore || _isLoading) return;
    
    await loadCategories(
      page: _currentPage + 1,
      limit: _limit,
      token: token,
      append: true,
    );
  }

  /// Load parent categories only
  Future<void> loadParentCategories({String? token}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _parentCategories = await repository.getParentCategories(token: token);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _parentCategories = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get category by ID from loaded categories
  Category? getCategoryById(String id) {
    try {
      return _categories.firstWhere((cat) => cat.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get subcategories for a parent category
  List<Category> getSubcategories(String parentId) {
    return _categories.where((cat) => cat.parent == parentId).toList();
  }

  /// Search categories by name
  List<Category> searchCategories(String query) {
    if (query.isEmpty) return _categories;
    
    final lowerQuery = query.toLowerCase();
    return _categories.where((cat) {
      return cat.name.toLowerCase().contains(lowerQuery) ||
             cat.description.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Clear category data (on logout)
  void clear() {
    _categories = [];
    _parentCategories = [];
    _error = null;
    _isLoading = false;
    _currentPage = 1;
    _totalCategories = 0;
    notifyListeners();
  }
}
