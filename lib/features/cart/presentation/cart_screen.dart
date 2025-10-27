import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';
import '../../dashboard/presentation/home_screen.dart';
import '../../order/presentation/wallet_payment_screen.dart';

const Color _primaryGreen = Color(0xFF1A5A0A);
const Color _dangerRed = Color(0xFFDC3545);
const Color _lightBackground = Color(0xFFF5F7FA);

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

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final cartItems = appState.cartItems;
    final totalItems = cartItems.fold<int>(
      0,
      (count, item) => count + item.quantity,
    );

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
      ),
      body: Container(
        color: Colors.white,
        child: Stack(
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 140),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 20),
                  _AddressCard(appState: appState),
                  const SizedBox(height: 16),
                  if (cartItems.isEmpty)
                    const _EmptyCartState()
                  else ...[
                    for (final item in cartItems)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _CartItemTile(item: item),
                      ),
                    const SizedBox(height: 8),
                    const _CouponCard(),
                    const SizedBox(height: 16),
                    _SummaryCard(appState: appState, totalItems: totalItems),
                    const SizedBox(height: 20),
                    // 🛒 Place Order button
                    AnimatedOpacity(
                      opacity: _showPlaceOrderButton ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: _showPlaceOrderButton
                          ? ElevatedButton(
                              onPressed: () {
                                final amountToPay = appState.total;
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => WalletPaymentScreen(
                                      amountToPay: amountToPay,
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
  const _AddressCard({required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final profile = appState.userProfile;
    final address = profile['address'] ?? 'Update your address from profile';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: Colors.grey.shade400,
          width: 1,
        ), // Grey border
        borderRadius: BorderRadius.circular(12), // Rounded corners
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              address,
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () {
              // Handle address change here
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Color(0xFF09580C),
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: Text(
                'Change address',
                style: GoogleFonts.poppins(
                  fontSize: 12,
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
  const _CartItemTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();
    final priceText = item.price.toStringAsFixed(0);
    final mrpText = item.mrp.toStringAsFixed(0);
    final discountText = _buildDiscountLabel(item);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 1),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
                height: 40,
                color: Colors.grey.shade200,
                child: Image.asset('assets/notebook.png', fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 12),

            // 🧾 Product Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment:
                    MainAxisAlignment.center, // 🔹 Center all vertically
                children: [
                  // 🧾 Name + Delete (aligned perfectly in one row)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment
                        .center, // 🔹 Align text & icon symmetrically
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                          size: 16,
                        ),
                        onPressed: () => appState.removeItemFromCart(item.id),
                      ),
                    ],
                  ),

                  const SizedBox(height: 2), // 🔹 Reduced vertical spacing
                  // ⭐ Rating + Reviews
                  Row(
                    children: [
                      const Icon(Icons.star, size: 13, color: Colors.amber),
                      const SizedBox(width: 3),
                      Text(
                        '${item.rating.toStringAsFixed(1)} ${_formatReviewCount(item.reviews)}',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 2),

                  // 🛒 Quantity
                  Text(
                    'Quantity : ${item.quantity}',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 2),

                  // 💰 Price Row
                  Row(
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/icons/prontow_coin.png',
                            height: 14,
                            width: 14,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            priceText,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 6),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/icons/prontow_coin.png',
                            height: 13,
                            width: 13,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            mrpText,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ),
                      if (_buildDiscountLabel(item) != null) ...[
                        const SizedBox(width: 5),
                        Text(
                          _buildDiscountLabel(item)!,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      // ➕➖ Quantity Control Buttons
                      SizedBox(width: 30),
                      Container(
                        decoration: BoxDecoration(
                          color: Color(0xFF09580C),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Color(0xFF09580C)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _QuantityButton(
                              icon: Icons.remove,
                              onTap: item.quantity > 1
                                  ? () => appState.updateCartQuantity(
                                      item.id,
                                      item.quantity - 1,
                                    )
                                  : null,
                              size: 14,
                              padding: 2,
                              // Reduced icon size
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
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            _QuantityButton(
                              icon: Icons.add,
                              onTap: () => appState.updateCartQuantity(
                                item.id,
                                item.quantity + 1,
                              ),
                              size: 14,
                              padding: 2, // Reduced icon size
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

  static String _formatReviewCount(int reviews) {
    if (reviews >= 1000) {
      return '(${(reviews / 1000).toStringAsFixed(1)}K)';
    }
    return '($reviews)';
  }

  String? _buildDiscountLabel(CartItem item) {
    if (item.mrp <= 0) return null;
    final discountPercentage = 100 - ((item.price / item.mrp) * 100);
    return discountPercentage > 0 ? '${discountPercentage.round()}% off' : null;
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
    this.size = 8,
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
          color: onTap == null ? Colors.grey.shade200 : const Color(0xFF09580C),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Icon(
          icon,
          size: 16,
          color: onTap == null ? Colors.grey : Colors.white,
        ),
      ),
    );
  }
}

class _CouponCard extends StatelessWidget {
  const _CouponCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Have Coupon?',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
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
                ),
              ),

              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryGreen,
                  minimumSize: const Size(0, 47),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(0),
                      bottomLeft: Radius.circular(0),
                      // Rounded right corner
                      topRight: Radius.circular(8),
                      bottomRight: Radius.circular(8),
                    ),
                  ),
                  elevation: 0,
                ),
                child: Text(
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
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.appState, required this.totalItems});

  final AppState appState;
  final int totalItems;

  static const _primaryGreen = Color(0xFF1A5A0A);
  static const _dangerRed = Color(0xFFE53935);

  @override
  Widget build(BuildContext context) {
    final profile = appState.userProfile;
    final totalPrice = appState.subtotal;
    final discountAmount = appState.discount;
    final platformFee = appState.platformFee;
    final deliveryCharge = appState.deliveryCharge;
    final deliveryIsFree = deliveryCharge == 0;
    final totalAmount = appState.total;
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
          // User Info Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _primaryGreen.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person_outline, color: _primaryGreen),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile['firstName'] ?? 'Guest User',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 18,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            profile['address'] ??
                                'Add your address from profile',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),

          // Price Details with coin icon
          _SummaryRowWithIcon(label: 'Total price', value: totalPrice),
          _SummaryRowWithIcon(
            label: 'Discount',
            value: discountAmount,
            valueColor: _dangerRed,
          ),
          _SummaryRowWithIcon(label: 'Platform Fee', value: platformFee),
          _SummaryRowWithIcon(
            label: 'Delivery charge',
            value: deliveryIsFree ? null : deliveryCharge,
            free: deliveryIsFree,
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
  });

  final String label;
  final double? value;
  final Color? valueColor;
  final bool free;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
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
