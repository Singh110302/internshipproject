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
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
  Address? get selectedAddress => _cart?.selectedAddress;

  /// Add a product to the cart
  Future<void> addToCart(String productId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _cart = await repository.addToCart(productId: productId);
      _error = null;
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
      _cart = await repository.incrementCartItem(itemId: itemId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Decrement quantity of an item in the cart
  Future<void> decrementItem(String itemId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _cart = await repository.decrementCartItem(itemId: itemId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Remove an item from the cart
  Future<void> removeItem(String itemId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _cart = await repository.removeCartItem(itemId: itemId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get cart contents
  Future<void> loadCart() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _cart = await repository.getCart();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _cart = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Select an address for the cart
  Future<void> selectAddress(String addressId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _cart = await repository.selectCartAddress(addressId: addressId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Empty the cart
  Future<void> clearCart() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _cart = await repository.emptyCart();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Reset the service state
  void reset() {
    _cart = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}