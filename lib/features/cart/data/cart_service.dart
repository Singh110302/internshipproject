import 'package:flutter/foundation.dart';
import 'cart_repository.dart';

class CartService extends ChangeNotifier {
  final CartRepository repository;
  bool _isLoading = false;
  String? _error;
  List<Map<String, dynamic>> _items = [];

  CartService({required this.repository});

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Map<String, dynamic>> get items => List.unmodifiable(_items);

  /// Add a product to the cart
  Future<void> addToCart(String productId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await repository.addToCart(productId: productId);
      // Refresh cart contents after adding
      await _refreshCart();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Increment quantity of an item in the cart
  Future<void> incrementItem(String itemId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await repository.incrementCartItem(itemId: itemId);
      // Refresh cart contents after incrementing
      await _refreshCart();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh cart contents
  Future<void> _refreshCart() async {
    try {
      _items = await repository.getCart();
    } catch (e) {
      _error = e.toString();
      _items = [];
    }
    notifyListeners();
  }

  /// Load initial cart contents
  Future<void> loadCart() => _refreshCart();
}