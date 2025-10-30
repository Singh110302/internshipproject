import 'package:flutter/foundation.dart';
import 'models/product_models.dart';
import 'product_repository.dart';

class ProductService extends ChangeNotifier {
  final ProductRepository repository;
  bool _isLoading = false;
  String? _error;
  PaginatedResponse<Product>? _products;

  ProductService({required this.repository});

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Product> get products => _products?.rows ?? [];
  int get totalPages => _products?.totalPages ?? 0;
  int get currentPage => _products?.currentPage ?? 0;
  int get totalCount => _products?.count ?? 0;

  /// Load products from the server
  Future<void> loadProducts({String? token}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await repository.getProducts(token: token);
    } catch (e) {
      _error = e.toString();
      _products = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Reset the state
  void reset() {
    _isLoading = false;
    _error = null;
    _products = null;
    notifyListeners();
  }
}