import 'package:flutter/foundation.dart';
import 'cart_repository.dart';
import 'models/cart_models.dart';

class CartService extends ChangeNotifier {
  final CartRepository repository;
  bool _isLoading = false;
  String? _error;
  Cart? _cart;

  CartService({required this.repository});

  bool get isLoading => _isLoading;
  String? get error => _error;
  Cart? get cart => _cart;
  List<CartItem> get items => _cart?.items ?? [];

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
      final data = await repository.getCart();
      if (data.isNotEmpty) {
        _cart = Cart.fromJson(data.first);
      } else {
        _cart = null;
      }
    } catch (e) {
      _error = e.toString();
      _cart = null;
    }
    notifyListeners();
  }

  /// Load initial cart contents
  Future<void> loadCart() => _refreshCart();
}