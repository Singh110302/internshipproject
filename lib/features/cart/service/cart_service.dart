import '../data/cart_repository.dart';

class CartService {
  final CartRepository repository;

  CartService({required this.repository});

  /// Add a product to the cart
  Future<Map<String, dynamic>> addToCart({required String productId}) async {
    return repository.addToCart(productId: productId);
  }

  /// Increment the quantity of an item in the cart
  Future<Map<String, dynamic>> incrementCartItem({required String itemId}) async {
    return repository.incrementCartItem(itemId: itemId);
  }

  /// Get the current cart contents
  Future<List<Map<String, dynamic>>> getCart() async {
    return repository.getCart();
  }

  /// Select an address for the cart
  Future<Map<String, dynamic>> selectCartAddress({required String addressId}) async {
    return repository.selectCartAddress(addressId: addressId);
  }

  /// Empty/Clear the cart
  Future<Map<String, dynamic>> emptyCart() async {
    return repository.emptyCart();
  }
}