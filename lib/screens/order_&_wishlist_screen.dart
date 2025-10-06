import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../core/state/app_state.dart';
import '../features/order/presentation/order_tracking_screen.dart';

const Color _primaryDark = Color(0xFF1A5A0A);
const Color _accentRed = Color(0xFFDC3545);
const Color _lightBackground = Color(0xFFF5F7FA);

class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<AppState>().orders;

    return Scaffold(
      appBar: AppBar(
        title: Text('My Order', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Container(
        color: _lightBackground,
        child: orders.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    'You have not placed any orders yet.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return _OrderCard(order: order);
                },
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemCount: orders.length,
              ),
      ),
    );
  }
}

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    // Demo data – replace with persisted wishlist entries when available.
    final wishlistItems = const [
      _WishlistItem(
        id: 501,
        title: 'Notebooks',
        price: 216,
        mrp: 270,
        rating: 4.7,
        reviews: 2500,
      ),
      _WishlistItem(
        id: 502,
        title: 'Notebooks',
        price: 216,
        mrp: 270,
        rating: 4.7,
        reviews: 2500,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Wishlist', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Container(
        color: _lightBackground,
        child: ListView.separated(
          padding: const EdgeInsets.all(20),
          itemBuilder: (context, index) {
            final item = wishlistItems[index];
            return _WishlistCard(
              item: item,
              onAddToCart: () {
                appState.addItemToCart(
                  CartItem(
                    id: item.id,
                    name: item.title,
                    price: item.price,
                    mrp: item.mrp,
                    rating: item.rating,
                    reviews: item.reviews,
                    quantity: 1,
                  ),
                );

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${item.title} added to cart'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            );
          },
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemCount: wishlistItems.length,
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final firstItem = order.items.isNotEmpty ? order.items.first : null;
    final displayTitle = firstItem?.name ?? 'Order';
    final rating = firstItem?.rating ?? 0;
    final statusLabel = _stageLabel(order.currentStage);
    final isDelivered = order.currentStage == OrderStage.delivered;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey.shade200,
              image: const DecorationImage(
                image: AssetImage('assets/prontowlogo.png'),
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      displayTitle,
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text(
                          rating.toStringAsFixed(1),
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.black87),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Order ID : ${order.id}',
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[700]),
                ),
                Text(
                  'Order Date : ${_formatDate(order.createdAt)}',
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[700]),
                ),
                Text(
                  'Status : $statusLabel',
                  style: GoogleFonts.poppins(fontSize: 12, color: _primaryDark, fontWeight: FontWeight.w600),
                ),
                Text(
                  'Total Amount : ₹${order.total.toStringAsFixed(0)}',
                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (isDelivered)
                      Text(
                        'Return Expire\nOn ${_formatReturnDate(order.createdAt)}',
                        style: GoogleFonts.poppins(fontSize: 11, color: _accentRed),
                      )
                    else
                      const SizedBox(width: 1),
                    OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OrderTrackingScreen(orderId: order.id),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: _primaryDark),
                        backgroundColor: _primaryDark,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      child: Text(
                        isDelivered ? 'Exchange' : 'Track',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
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
    );
  }

  static String _stageLabel(OrderStage stage) {
    switch (stage) {
      case OrderStage.placed:
        return 'Placed';
      case OrderStage.packed:
        return 'Packed';
      case OrderStage.shipped:
        return 'Shipped';
      case OrderStage.delivered:
        return 'Delivered';
    }
  }

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  static String _formatReturnDate(DateTime date) {
    final expireDate = date.add(const Duration(days: 7));
    const monthNames = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${expireDate.day} ${monthNames[expireDate.month - 1]}';
  }
}

class _WishlistItem {
  const _WishlistItem({
    required this.id,
    required this.title,
    required this.price,
    required this.mrp,
    required this.rating,
    required this.reviews,
  });

  final int id;
  final String title;
  final double price;
  final double mrp;
  final double rating;
  final int reviews;
}

class _WishlistCard extends StatelessWidget {
  const _WishlistCard({required this.item, required this.onAddToCart});

  final _WishlistItem item;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey.shade200,
              image: const DecorationImage(
                image: AssetImage('assets/prontowlogo.png'),
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.title,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const Icon(Icons.favorite, color: _accentRed, size: 22),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star, size: 16, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(
                      item.rating.toStringAsFixed(1),
                      style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[700]),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Total Amount : ₹${item.price.toStringAsFixed(0)}',
                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton(
                    onPressed: onAddToCart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryDark,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    child: Text(
                      'Add to cart',
                      style: GoogleFonts.poppins(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w600),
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
