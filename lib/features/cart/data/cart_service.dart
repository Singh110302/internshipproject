import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'cart_repository.dart';
import 'models/cart_models.dart';
import '../../address/data/models/address_model.dart' as AddressModel;
import '../../address/data/providers/address_service.dart';
import 'coupon_service.dart';

class CartService extends ChangeNotifier {
  final CartRepository repository;
  final AddressService addressService;
  final CouponService couponService;
  bool _isLoading = false;
  String? _error;
  Cart? _cart;
  AddressModel.Address? _localSelectedAddress; // Local address storage

  CartService({
    required this.repository, 
    required this.addressService,
    required this.couponService,
  });

  bool get isLoading => _isLoading;
  String? get error => _error;
  Cart? get cart => _cart;
  List<CartItem> get items => _cart?.items ?? [];
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
  
  // Return the local selected address as proper Address model
  AddressModel.Address? get selectedAddress {
    // Reduced logging to avoid spam - only log when address is null or first time
    if (_localSelectedAddress == null) {
      print('[CartService] selectedAddress getter called - no address selected');
    }
    return _localSelectedAddress;
  }

  /// Initialize and load saved selected address
  Future<void> initializeSelectedAddress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedAddressJson = prefs.getString('selected_address');
      if (savedAddressJson != null) {
        final addressData = jsonDecode(savedAddressJson);
        _localSelectedAddress = AddressModel.Address.fromJson(addressData);
        print('[CartService] Restored selected address: ${_localSelectedAddress?.label}');
        notifyListeners();
      }
    } catch (e) {
      print('[CartService] Failed to restore selected address: $e');
    }
  }

  /// Save selected address to persistent storage
  Future<void> _saveSelectedAddress(AddressModel.Address address) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final addressJson = jsonEncode(address.toJson());
      await prefs.setString('selected_address', addressJson);
      print('[CartService] Saved selected address to preferences');
    } catch (e) {
      print('[CartService] Failed to save selected address: $e');
    }
  }

  /// Add a product to the cart
  Future<void> addToCart(String productId) async {
    print('[CartService] Starting addToCart for productId: $productId');
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('[CartService] Calling repository.addToCart');
      _cart = await repository.addToCart(productId: productId);
      print('[CartService] Successfully added to cart. Cart items: ${_cart?.items.length ?? 0}');
      _error = null;
    } catch (e) {
      print('[CartService] Error in addToCart: $e');
      _error = e.toString();
      rethrow; // Re-throw so the UI can handle it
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

  Future<void> selectAddress(String addressId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Find the address from the address service
      final addresses = addressService.addresses;
      print('[CartService] Selecting address $addressId from ${addresses.length} available addresses');
      print('[CartService] Available addresses: ${addresses.map((a) => '${a.id}: ${a.label}').toList()}');
      
      final selectedAddress = addresses.firstWhere(
        (address) => address.id == addressId,
        orElse: () => throw Exception('Address not found with ID: $addressId'),
      );
      
      // Try to select address via API, but don't fail if it doesn't work
      print('[CartService] Attempting to select address in cart via API: $addressId');
      try {
        await repository.selectCartAddress(addressId: addressId);
        print('[CartService] Successfully selected address in cart via API');
      } catch (apiError) {
        print('[CartService] API call failed, continuing with local selection: $apiError');
        if (apiError.toString().contains('404') || apiError.toString().contains('Cannot POST')) {
          print('[CartService] The /api/cart/select-address endpoint appears to not exist on the server');
          print('[CartService] Proceeding with local address selection only');
        }
        // Don't rethrow - continue with local selection
      }
      
      // Always store the selected address locally for UI purposes
      _localSelectedAddress = selectedAddress;
      _error = null;
      
      // Save to persistent storage
      await _saveSelectedAddress(selectedAddress);
      
      print('[CartService] Address selected locally: ${selectedAddress.label} - ${selectedAddress.street}');
      print('[CartService] _localSelectedAddress is now: $_localSelectedAddress');
    } catch (e) {
      _error = e.toString();
      print('[CartService] Error selecting address: $e');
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

  // Coupon-related methods
  
  /// Apply a coupon to the cart
  Future<void> applyCoupon(String couponCode) async {
    if (couponCode.trim().isEmpty) {
      throw ArgumentError('Coupon code cannot be empty');
    }

    final subtotal = calculateSubtotal();
    
    try {
      await couponService.applyCoupon(couponCode, cartSubtotal: subtotal);
      notifyListeners(); // Notify UI to update with discount
    } catch (e) {
      rethrow; // Let the UI handle the error
    }
  }

  /// Remove applied coupon
  Future<void> removeCoupon() async {
    try {
      await couponService.removeCoupon();
      notifyListeners(); // Notify UI to update without discount
    } catch (e) {
      rethrow;
    }
  }

  /// Get applied coupon
  Coupon? get appliedCoupon => couponService.appliedCoupon;

  /// Check if coupon is applied
  bool get hasCouponApplied => couponService.hasCouponApplied;

  /// Calculate cart subtotal (before discounts)
  double calculateSubtotal() {
    return items.fold(0.0, (sum, item) => sum + (item.product.costPrice * item.quantity));
  }

  /// Calculate coupon discount amount
  double calculateCouponDiscount() {
    final subtotal = calculateSubtotal();
    return couponService.calculateDiscount(subtotal);
  }

  /// Calculate final total (after all discounts and fees)
  double calculateTotal({
    double platformFee = 0.0,
    double deliveryFee = 0.0,
  }) {
    final subtotal = calculateSubtotal();
    final couponDiscount = calculateCouponDiscount();
    return subtotal - couponDiscount + platformFee + deliveryFee;
  }

  /// Get coupon validation message
  String? getCouponValidationMessage() {
    final subtotal = calculateSubtotal();
    return couponService.getCouponValidationMessage(subtotal);
  }

  /// Check if current coupon is valid for the cart
  bool isCouponValid() {
    final subtotal = calculateSubtotal();
    return couponService.isCouponValid(subtotal);
  }

  /// Reset the service state
  void reset() {
    _cart = null;
    _error = null;
    _isLoading = false;
    _localSelectedAddress = null;
    couponService.reset(); // Reset coupon state as well
    notifyListeners();
  }
}