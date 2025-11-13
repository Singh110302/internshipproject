import 'package:flutter/foundation.dart';
import '../product_repository.dart';
import '../models/product_models.dart';

class ProductService extends ChangeNotifier {
  final ProductRepository repository;

  bool _isLoading = false;
  String? _error;
  List<Product> _products = [];
  int _currentPage = 1;
  int _totalPages = 0;
  int _totalCount = 0;

  // Filter parameters
  int _limit = 10;
  String? _sortBy;
  String? _sortOrder;
  String? _categoryId;
  String? _brandName;

  ProductService({required this.repository});

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Product> get products => _products;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalCount => _totalCount;
  int get limit => _limit;
  String? get sortBy => _sortBy;
  String? get sortOrder => _sortOrder;
  String? get categoryId => _categoryId;
  String? get brandName => _brandName;
  bool get hasMore => _currentPage < _totalPages;

  /// Load all products (without filters)
  Future<void> loadAllProducts({String? token}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await repository.getProducts(token: token);

      _products = response.rows;
      _currentPage = response.currentPage;
      _totalPages = response.totalPages;
      _totalCount = response.count;
      _error = null;
    } catch (e) {
      _error = e.toString();
      _products = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load products with filters
  Future<void> loadProducts({
    int page = 1,
    int? limit,
    String? sortBy,
    String? sortOrder,
    String? categoryId,
    String? brandName,
    String? token,
    bool append = false,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Update filter parameters
      if (limit != null) _limit = limit;
      _sortBy = sortBy;
      _sortOrder = sortOrder;
      _categoryId = categoryId;
      _brandName = brandName;

      final response = await repository.getFilteredProducts(
        page: page,
        limit: _limit,
        sortBy: _sortBy,
        sortOrder: _sortOrder,
        categoryId: _categoryId,
        brandName: _brandName,
        token: token,
      );

      if (append) {
        _products.addAll(response.rows);
      } else {
        _products = response.rows;
      }

      _currentPage = response.currentPage;
      _totalPages = response.totalPages;
      _totalCount = response.count;
      _error = null;
    } catch (e) {
      _error = e.toString();
      if (!append) {
        _products = [];
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh products (reload from page 1)
  Future<void> refreshProducts({String? token}) async {
    _currentPage = 1;
    await loadProducts(
      page: 1,
      limit: _limit,
      sortBy: _sortBy,
      sortOrder: _sortOrder,
      categoryId: _categoryId,
      brandName: _brandName,
      token: token,
    );
  }

  /// Load more products (next page)
  Future<void> loadMoreProducts({String? token}) async {
    if (!hasMore || _isLoading) return;

    await loadProducts(
      page: _currentPage + 1,
      limit: _limit,
      sortBy: _sortBy,
      sortOrder: _sortOrder,
      categoryId: _categoryId,
      brandName: _brandName,
      token: token,
      append: true,
    );
  }

  /// Update filters and reload
  Future<void> updateFilters({
    int? limit,
    String? sortBy,
    String? sortOrder,
    String? categoryId,
    String? brandName,
    String? token,
  }) async {
    _currentPage = 1;
    await loadProducts(
      page: 1,
      limit: limit ?? _limit,
      sortBy: sortBy,
      sortOrder: sortOrder,
      categoryId: categoryId,
      brandName: brandName,
      token: token,
    );
  }

  /// Clear filters
  Future<void> clearFilters({String? token}) async {
    _sortBy = null;
    _sortOrder = null;
    _categoryId = null;
    _brandName = null;
    _currentPage = 1;
    await loadProducts(page: 1, limit: _limit, token: token);
  }

  /// Search products by name
  List<Product> searchProducts(String query) {
    if (query.isEmpty) return _products;

    final lowerQuery = query.toLowerCase();
    return _products.where((product) {
      return product.productName.toLowerCase().contains(lowerQuery) ||
          product.brandName.toLowerCase().contains(lowerQuery) ||
          product.description.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Get products by category
  List<Product> getProductsByCategory(String categoryId) {
    return _products.where((product) => product.category?.id == categoryId).toList();
  }

  /// Get products by brand
  List<Product> getProductsByBrand(String brandName) {
    return _products.where((product) => product.brandName == brandName).toList();
  }

  /// Sort products locally
  void sortProductsLocally({required String sortBy, required String sortOrder}) {
    final ascending = sortOrder.toLowerCase() == 'asc';

    _products.sort((a, b) {
      switch (sortBy) {
        case 'mrp':
          return ascending ? a.mrp.compareTo(b.mrp) : b.mrp.compareTo(a.mrp);
        case 'productName':
          return ascending
              ? a.productName.compareTo(b.productName)
              : b.productName.compareTo(a.productName);
        case 'stock':
          return ascending ? a.stock.compareTo(b.stock) : b.stock.compareTo(a.stock);
        case 'brandName':
          return ascending
              ? a.brandName.compareTo(b.brandName)
              : b.brandName.compareTo(a.brandName);
        default:
          return 0;
      }
    });

    notifyListeners();
  }

  /// Get product by ID from cached products
  Product? getProductById(String productId) {
    try {
      return _products.firstWhere((product) => product.id == productId);
    } catch (e) {
      return null; // Product not found
    }
  }

  /// Get multiple products by IDs from cached products
  List<Product> getProductsByIds(List<String> productIds) {
    return _products.where((product) => productIds.contains(product.id)).toList();
  }

  /// Filter products by price range
  List<Product> filterByPriceRange(double minPrice, double maxPrice) {
    return _products.where((product) => 
      product.mrp >= minPrice && product.mrp <= maxPrice
    ).toList();
  }

  /// Filter products by brands
  List<Product> filterByBrands(Set<String> brands) {
    if (brands.isEmpty) return _products;
    return _products.where((product) => brands.contains(product.brandName)).toList();
  }

  /// Apply multiple filters and return filtered products
  List<Product> applyFilters({
    double? minPrice,
    double? maxPrice,
    Set<String>? brands,
    String? sortBy,
    String? sortOrder,
  }) {
    List<Product> filteredProducts = List.from(_products);

    // Apply price filter
    if (minPrice != null && maxPrice != null) {
      filteredProducts = filteredProducts.where((product) =>
        product.mrp >= minPrice && product.mrp <= maxPrice
      ).toList();
    }

    // Apply brand filter
    if (brands != null && brands.isNotEmpty) {
      filteredProducts = filteredProducts.where((product) =>
        brands.contains(product.brandName)
      ).toList();
    }

    // Apply sorting
    if (sortBy != null && sortOrder != null) {
      final ascending = sortOrder.toLowerCase() == 'asc';
      
      filteredProducts.sort((a, b) {
        switch (sortBy) {
          case 'mrp':
            return ascending ? a.mrp.compareTo(b.mrp) : b.mrp.compareTo(a.mrp);
          case 'productName':
            return ascending
                ? a.productName.compareTo(b.productName)
                : b.productName.compareTo(a.productName);
          case 'stock':
            return ascending ? a.stock.compareTo(b.stock) : b.stock.compareTo(a.stock);
          case 'brandName':
            return ascending
                ? a.brandName.compareTo(b.brandName)
                : b.brandName.compareTo(a.brandName);
          default:
            return 0;
        }
      });
    }

    return filteredProducts;
  }

  /// Clear all data (on logout)
  void clear() {
    _products = [];
    _error = null;
    _isLoading = false;
    _currentPage = 1;
    _totalPages = 0;
    _totalCount = 0;
    _sortBy = null;
    _sortOrder = null;
    _categoryId = null;
    _brandName = null;
    notifyListeners();
  }
}
