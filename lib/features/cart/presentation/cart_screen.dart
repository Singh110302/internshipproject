import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/state/app_state.dart';
import '../../address/data/providers/address_service.dart';
import '../../profile/presentation/Address/address_list_screen.dart';
import '../data/cart_service.dart';
import '../data/models/cart_models.dart' as cart_models;
import '../data/delivery_service.dart';
import '../../address/data/models/address_model.dart' as address_models;
import '../../dashboard/presentation/home_screen.dart';
import '../../order/presentation/wallet_payment_screen.dart';

const Color _primaryGreen = Color(0xFF1A5A0A);
const Color _lightBackground = Color(0xFFF5F7FA);
const Color _dangerRed = Color(0xFFE53E3E);

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showPlaceOrderButton = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
    // Load cart from API when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cartService = context.read<CartService>();
      cartService.loadCart();
      cartService.initializeSelectedAddress(); // Initialize saved address
    });
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    final isAtBottom = position.pixels >= (position.maxScrollExtent - 50);

    if (isAtBottom != _showPlaceOrderButton) {
      setState(() => _showPlaceOrderButton = isAtBottom);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    super.dispose();
  }

  double _calculateTotal(List<cart_models.CartItem> items) {
    return items.fold(0.0, (total, item) => total + (item.product.costPrice * item.quantity));
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final cartService = context.watch<CartService>();
    final cartItems = cartService.items;
    final totalItems = cartItems.fold<int>(
      0,
      (count, item) => count + item.quantity,
    );
    final isLoading = cartService.isLoading;
    final error = cartService.error;

    return Scaffold(
      backgroundColor: _lightBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 20.0), // optional spacing
          child: _RoundIconButton(
            icon: Icons.arrow_back_rounded,
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const HomeScreen()),
              );
            },
          ),
        ),
        title: Text(
          'Cart',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.black87,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
        actions: [
          if (cartItems.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                  size: 24,
                ),
                onPressed: () async {
                  // Show confirmation dialog
                  final bool? confirmed = await showDialog<bool>(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: Text(
                          'Clear Cart',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                        ),
                        content: Text(
                          'Are you sure you want to remove all items from your cart?',
                          style: GoogleFonts.poppins(),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.poppins(color: Colors.grey),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: Text(
                              'Clear',
                              style: GoogleFonts.poppins(color: Colors.red),
                            ),
                          ),
                        ],
                      );
                    },
                  );

                  if (confirmed == true && context.mounted) {
                    try {
                      await context.read<CartService>().clearCart();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Cart cleared successfully',
                              style: GoogleFonts.poppins(),
                            ),
                            backgroundColor: Colors.green,
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Failed to clear cart: ${e.toString()}',
                              style: GoogleFonts.poppins(),
                            ),
                            backgroundColor: Colors.red,
                            duration: const Duration(seconds: 3),
                          ),
                        );
                      }
                    }
                  }
                },
                tooltip: 'Clear Cart',
              ),
            ),
        ],
      ),
      body: Container(
        color: Colors.white,
        child: Stack(
          children: [
            if (isLoading && cartItems.isEmpty)
              const Center(
                child: CircularProgressIndicator(color: _primaryGreen),
              )
            else if (error != null && cartItems.isEmpty)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load cart',
                      style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Text(
                        error,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => cartService.loadCart(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryGreen,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                      ),
                      child: Text('Retry', style: GoogleFonts.poppins(color: Colors.white)),
                    ),
                  ],
                ),
              )
            else
              SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 140),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: 20),
                    _AddressCard(appState: appState, cartService: cartService),
                    const SizedBox(height: 16),
                    if (cartItems.isEmpty)
                      const _EmptyCartState()
                    else ...[
                      for (final item in cartItems)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _CartItemTile(item: item, cartService: cartService),
                        ),
                      const SizedBox(height: 8),
                      _CouponCard(cartService: cartService),
                      const SizedBox(height: 16),
                      _SummaryCard(
                        cartService: cartService,
                        totalItems: totalItems,
                        selectedAddress: cartService.selectedAddress,
                      ),
                      const SizedBox(height: 20),
                      // Place Order button
                      AnimatedOpacity(
                        opacity: _showPlaceOrderButton ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 300),
                        child: _showPlaceOrderButton
                            ? ElevatedButton(
                          onPressed: () {
                            // Debug: Check if address is selected before navigation
                            final cartService = Provider.of<CartService>(context, listen: false);
                            print('[CartScreen] Before navigation - selectedAddress: ${cartService.selectedAddress}');
                            
                            // Validate address selection before proceeding
                            if (cartService.selectedAddress == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Please select a delivery address before placing order.',
                                    style: GoogleFonts.poppins(),
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                            
                            final subtotal = _calculateTotal(cartItems);
                            final deliveryInfo = DeliveryService.calculateDelivery(
                              cartItems: cartItems,
                              deliveryAddress: cartService.selectedAddress,
                            );
                            final amountToPay = subtotal + deliveryInfo.platformFee + deliveryInfo.charge;
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => WalletPaymentScreen(
                                  amountToPay: amountToPay,
                                  selectedAddress: cartService.selectedAddress,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryGreen,
                            padding: const EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(32),
                            ),
                            minimumSize: const Size.fromHeight(52),
                          ),
                          child: Text(
                            'Place Order',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

///Address Card
class _AddressCard extends StatelessWidget {
  const _AddressCard({required this.appState, required this.cartService});

  final AppState appState;
  final CartService cartService;

  @override
  Widget build(BuildContext context) {
    final selectedAddress = cartService.selectedAddress;
    final address = selectedAddress != null
        ? '${selectedAddress.street}, ${selectedAddress.city}, ${selectedAddress.state} ${selectedAddress.zip}'
        : 'Select delivery address';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: Colors.grey.shade400,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              address,
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.black87,fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () async {
              // Ensure addresses are loaded before navigating
              final addressService = context.read<AddressService>();
              print('[CartScreen] AddressService has ${addressService.addresses.length} addresses');
              if (addressService.addresses.isEmpty) {
                print('[CartScreen] Loading addresses...');
                await addressService.loadAddresses();
                print('[CartScreen] After loading: ${addressService.addresses.length} addresses');
              }
              
              // Navigate to address list screen for selection
              final result = await Navigator.of(context).push<String>(
                MaterialPageRoute(
                  builder: (_) => const AddressListScreen(isSelectMode: true),
                ),
              );
              
              print('[CartScreen] Address selection returned: $result');
              
              // If an address was selected, update cart
              if (result != null && context.mounted) {
                try {
                  print('[CartScreen] Calling selectAddress with: $result');
                  await context.read<CartService>().selectAddress(result);
                  print('[CartScreen] Address selection result: ${context.read<CartService>().selectedAddress}');
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Address updated',
                          style: GoogleFonts.poppins(),
                        ),
                        backgroundColor: Colors.green,
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Failed to select address: ${e.toString()}',
                          style: GoogleFonts.poppins(),
                        ),
                        backgroundColor: Colors.red,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                }
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal:6, vertical: 10),
              decoration: BoxDecoration(
                color: Color(0xFF09580C),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: Text(
                selectedAddress == null ? 'Select' : 'Change address',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.item, required this.cartService});

  final cart_models.CartItem item;
  final CartService cartService;

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    final priceText = product.costPrice.toStringAsFixed(0);
    final mrpText = product.mrp.toStringAsFixed(0);
    final discountPercentage = _calculateDiscount(product.mrp, product.costPrice);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 1),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey, width: .5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 1.5),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 🖼 Product Image
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 85,
                height: 20,
                color: Colors.grey.shade200,
                child: Image.asset(
                  product.image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),

            // 🧾 Product Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 🧾 Name
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          product.productName,
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  
                  // ⭐ Rating
                  Row(
                    children: [
                      const Icon(Icons.star, size: 16, color: Colors.amber),
                      const SizedBox(width: 3),
                      Text(
                        '4.5 (2,500)', // Default rating - you can make this dynamic from product data
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // 🛒 Quantity
                  Text(
                    'Quantity : ${item.quantity}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.black,
                      fontWeight: FontWeight.w600
                    ),
                  ),

                  const SizedBox(height: 2),
                  // 💰 Price Row with Quantity Controls
                  Row(
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/icons/prontow_coin.png',
                              height: 16,
                              width: 16,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                priceText,
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/icons/prontow_coin.png',
                              height: 14,
                              width: 14,
                            ),
                            const SizedBox(width: 1),
                            Flexible(
                              child: Text(
                                mrpText,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.black,
                                  decoration: TextDecoration.lineThrough,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),

                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '${discountPercentage}% off',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      SizedBox(width: 40),
                      // ➕➖ Quantity Control Buttons at the end of price row
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF09580C),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFF09580C)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _QuantityButton(
                              icon: Icons.remove,
                              onTap: item.quantity > 1
                                  ? () async {
                                try {
                                  await context.read<CartService>().decrementItem(item.id);
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Failed to update quantity: ${e.toString()}',
                                          style: GoogleFonts.poppins(),
                                        ),
                                        backgroundColor: Colors.red,
                                        duration: const Duration(seconds: 3),
                                      ),
                                    );
                                  }
                                }
                              }
                                  : null,
                              size: 14,
                              padding: 2,
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              child: Text(
                                item.quantity.toString(),
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 10,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            _QuantityButton(
                              icon: Icons.add,
                              onTap: () async {
                                try {
                                  await cartService.incrementItem(item.id);
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Failed to update quantity: ${e.toString()}',
                                          style: GoogleFonts.poppins(),
                                        ),
                                        backgroundColor: Colors.red,
                                        duration: const Duration(seconds: 3),
                                      ),
                                    );
                                  }
                                }
                              },
                              size: 14,
                              padding: 2,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _calculateDiscount(double mrp, double costPrice) {
    if (mrp <= 0) return 0;
    final discountPercentage = 100 - ((costPrice / mrp) * 100);
    return discountPercentage > 0 ? discountPercentage.round() : 0;
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final double padding;

  const _QuantityButton({
    required this.icon,
    this.onTap,
    this.size = 6,
    this.padding = 4,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: onTap == null ? Color(0xFF09580C) : const Color(0xFF09580C),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Icon(
          icon,
          size: 16,
          color: onTap == null ? Colors.white : Colors.white,
        ),
      ),
    );
  }
}

class _CouponCard extends StatefulWidget {
  final CartService cartService;
  
  const _CouponCard({required this.cartService});

  @override
  State<_CouponCard> createState() => _CouponCardState();
}

class _CouponCardState extends State<_CouponCard> {
  final TextEditingController _couponController = TextEditingController();
  bool _isApplying = false;

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  Future<void> _applyCoupon() async {
    final code = _couponController.text.trim();
    if (code.isEmpty) {
      _showMessage('Please enter a coupon code', isError: true);
      return;
    }

    setState(() => _isApplying = true);

    try {
      await widget.cartService.applyCoupon(code);
      _couponController.clear();
      
      final appliedCoupon = widget.cartService.appliedCoupon;
      if (appliedCoupon != null) {
        final discount = widget.cartService.calculateCouponDiscount();
        _showMessage(
          'Coupon "${appliedCoupon.code}" applied! You saved ₹${discount.toStringAsFixed(0)}',
          isError: false,
        );
      }
    } catch (e) {
      String errorMessage = e.toString();
      if (errorMessage.contains('Exception:')) {
        errorMessage = errorMessage.replaceFirst('Exception: ', '');
      }
      _showMessage(errorMessage, isError: true);
    } finally {
      setState(() => _isApplying = false);
    }
  }

  Future<void> _removeCoupon() async {
    try {
      await widget.cartService.removeCoupon();
      _showMessage('Coupon removed successfully', isError: false);
    } catch (e) {
      _showMessage('Failed to remove coupon', isError: true);
    }
  }

  void _showMessage(String message, {required bool isError}) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasCoupon = widget.cartService.hasCouponApplied;
    final appliedCoupon = widget.cartService.appliedCoupon;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                hasCoupon ? 'Coupon Applied' : 'Have Coupon?',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: hasCoupon ? _primaryGreen : Colors.black,
                ),
              ),
              if (hasCoupon)
                IconButton(
                  onPressed: _removeCoupon,
                  icon: const Icon(
                    Icons.close,
                    size: 20,
                    color: Colors.red,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          
          if (hasCoupon && appliedCoupon != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _primaryGreen.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.local_offer,
                    color: _primaryGreen,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appliedCoupon.code,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: _primaryGreen,
                          ),
                        ),
                        if (appliedCoupon.description.isNotEmpty)
                          Text(
                            appliedCoupon.description,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    '- ₹${widget.cartService.calculateCouponDiscount().toStringAsFixed(0)}',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: _primaryGreen,
                    ),
                  ),
                ],
              ),
            ),
            
            // Show validation message if coupon is invalid
            if (!widget.cartService.isCouponValid()) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.orange,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        widget.cartService.getCouponValidationMessage() ?? 'Coupon requirements not met',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.orange[800],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ] else ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _couponController,
                    enabled: !_isApplying,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      hintText: 'Type your coupon code here....',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          bottomLeft: Radius.circular(10),
                          topRight: Radius.circular(0),
                          bottomRight: Radius.circular(0),
                        ),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    onSubmitted: (_) => _applyCoupon(),
                  ),
                ),
                ElevatedButton(
                  onPressed: _isApplying ? null : _applyCoupon,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryGreen,
                    disabledBackgroundColor: Colors.grey,
                    minimumSize: const Size(0, 47),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(0),
                        bottomLeft: Radius.circular(0),
                        topRight: Radius.circular(8),
                        bottomRight: Radius.circular(8),
                      ),
                    ),
                    elevation: 0,
                  ),
                  child: _isApplying
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Apply',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                        ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.cartService,
    required this.totalItems,
    required this.selectedAddress,
  });

  final CartService cartService;
  final int totalItems;
  final address_models.Address? selectedAddress;

  static const _primaryGreen = Color(0xFF1A5A0A);
  static const _dangerRed = Color(0xFFE53935);

  @override
  Widget build(BuildContext context) {
    final items = cartService.items;
    final subtotal = cartService.calculateSubtotal();
    final mrpTotal = items.fold(0.0, (sum, item) => sum + (item.product.mrp * item.quantity));
    final discountAmount = mrpTotal - subtotal;
    final couponDiscount = cartService.calculateCouponDiscount();
    
    // Calculate delivery info using the new delivery service
    final deliveryInfo = DeliveryService.calculateDelivery(
      cartItems: items,
      deliveryAddress: selectedAddress,
    );
    final totalAmount = cartService.calculateTotal(
      platformFee: deliveryInfo.platformFee,
      deliveryFee: deliveryInfo.isFree ? 0.0 : deliveryInfo.charge,
    );
    final itemLabel = totalItems == 1 ? 'ITEM' : 'ITEMS';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Address Info Row
          if (selectedAddress != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _primaryGreen.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.location_on, color: _primaryGreen, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedAddress!.label,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${selectedAddress!.street}, ${selectedAddress!.city}, ${selectedAddress!.state} ${selectedAddress!.zip}',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.warning_amber, color: Colors.orange, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Please select a delivery address',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.orange[800],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),

          // Estimated Delivery Info
          if (selectedAddress != null && deliveryInfo.estimatedDelivery.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _primaryGreen.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.local_shipping, color: _primaryGreen, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estimated Delivery',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          deliveryInfo.estimatedDelivery,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: _primaryGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 16),
          
          // Free Delivery Progress (if not yet eligible)
          if (!deliveryInfo.isFree) ...[
            _FreeDeliveryProgressWidget(subtotal: subtotal),
            const SizedBox(height: 12),
          ],
          
          const Divider(),
          const SizedBox(height: 12),

          // Price Details with coin icon
          _SummaryRowWithIcon(label: 'Total price', value: subtotal),
          _SummaryRowWithIcon(
            label: 'Discount',
            value: discountAmount,
            valueColor: _dangerRed,
          ),
          // Show coupon discount if applied
          if (cartService.hasCouponApplied)
            _SummaryRowWithIcon(
              label: 'Coupon (${cartService.appliedCoupon?.code})',
              value: couponDiscount,
              valueColor: _dangerRed,
              description: cartService.appliedCoupon?.description,
            ),
          _SummaryRowWithIcon(label: 'Platform Fee', value: deliveryInfo.platformFee),
          _SummaryRowWithIcon(
            label: 'Delivery charge',
            value: deliveryInfo.isFree ? null : deliveryInfo.charge,
            free: deliveryInfo.isFree,
            description: deliveryInfo.description,
          ),

          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),

          // Total Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Amount:',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'Total ($totalItems $itemLabel)',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Image.asset(
                    'assets/icons/prontow_coin.png',
                    width: 20,
                    height: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    totalAmount.toStringAsFixed(0),
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: _primaryGreen,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRowWithIcon extends StatelessWidget {
  const _SummaryRowWithIcon({
    required this.label,
    this.value,
    this.valueColor,
    this.free = false,
    this.description,
  });

  final String label;
  final double? value;
  final Color? valueColor;
  final bool free;
  final String? description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$label:',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              Row(
                children: [
                  if (free)
                    Text(
                      'FREE',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.redAccent,
                      ),
                    )
                  else ...[
                    Image.asset(
                      'assets/icons/prontow_coin.png',
                      width: 20,
                      height: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      value!.toStringAsFixed(0),
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: valueColor ?? Colors.black87,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          if (description != null && description!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      description!,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

///While Cart Is Empty
class _EmptyCartState extends StatelessWidget {
  const _EmptyCartState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 60),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 20),
          Text(
            'Your cart is empty',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add items from the home tab to get started.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 14),
          ),
        ],
      ),
    );
  }

}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 1,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(icon, color: Colors.black, size: 16),
        ),
      ),
    );
  }
}

class _FreeDeliveryProgressWidget extends StatelessWidget {
  const _FreeDeliveryProgressWidget({required this.subtotal});

  final double subtotal;

  @override
  Widget build(BuildContext context) {
    final progress = DeliveryService.getFreeDeliveryProgress(subtotal);
    final remaining = progress['remaining'] as double;
    final progressValue = progress['progress'] as double;
    
    if (remaining <= 0) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _primaryGreen.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _primaryGreen.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Add ₹${remaining.toInt()} more for FREE delivery',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _primaryGreen,
                ),
              ),
              Text(
                '${(progressValue * 100).toInt()}%',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _primaryGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progressValue,
            backgroundColor: _primaryGreen.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
            minHeight: 4,
          ),
        ],
      ),
    );
  }
}