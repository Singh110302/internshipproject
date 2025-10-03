import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../core/state/app_state.dart';

const Color _primaryDark = Color(0xFF1A5A0A);
const Color _accentRed = Color(0xFFDC3545);
const Color _lightBackground = Color(0xFFF5F7FA);

class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // NOTE: This mock data should eventually be replaced by real data
    // fetched from Firestore (or similar) as we discussed previously.
    final orders = const [
      _OrderSummary(
        id: '#41526352',
        title: 'Notebooks',
        date: '02/01/2025',
        status: 'Delivered',
        price: 216,
        rating: 4.7,
        returnExpiresOn: 'On 4 Oct',
      ),
      _OrderSummary(
        id: '#41526352',
        title: 'Notebooks',
        date: '02/01/2025',
        status: 'Delivered',
        price: 216,
        rating: 4.7,
        isRefunded: true,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('My Order', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Container(
        color: _lightBackground,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: orders
                .map(
                  (order) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _OrderCard(order: order),
              ),
            )
                .toList(),
          ),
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
    // NOTE: This mock data should eventually be replaced by real data
    // fetched from Firestore (or similar) as we discussed previously.
    final wishlistItems = [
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: wishlistItems
              .map(
                (item) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _WishlistCard(
                item: item,
                onAddToCart: () {
                  // NOTE: Assuming CartItem and addItemToCart exist in AppState
                  // This code is commented out as the actual models were not provided,
                  // but kept the logic structure intact for when you add them back.
                  /*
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
                      */

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${item.title} added to cart'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ),
          )
              .toList(),
        ),
      ),
    );
  }
}

// NOTE: Assuming CartItem is defined elsewhere or will be defined later
// class CartItem { ... }


class _OrderSummary {
  const _OrderSummary({
    required this.id,
    required this.title,
    required this.date,
    required this.status,
    required this.price,
    required this.rating,
    this.returnExpiresOn,
    this.isRefunded = false,
  });

  final String id;
  final String title;
  final String date;
  final String status;
  final double price;
  final double rating;
  final String? returnExpiresOn;
  final bool isRefunded;
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final _OrderSummary order;

  @override
  Widget build(BuildContext context) {
    final actionLabel = order.isRefunded ? 'Refunded' : 'Exchange';
    final isReturnable = !order.isRefunded && order.returnExpiresOn != null;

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
                      order.title,
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 16, color: Colors.amber),
                        const SizedBox(width: 4),
                        Text(
                          order.rating.toStringAsFixed(1),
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
                  'Order Date : ${order.date}',
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[700]),
                ),
                Text(
                  'Status : ${order.status}',
                  style: GoogleFonts.poppins(fontSize: 12, color: _primaryDark, fontWeight: FontWeight.w600),
                ),
                Text(
                  'Total Amount : ₹${order.price.toStringAsFixed(0)}',
                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (isReturnable)
                    // FIX: Wrap the Text widget in Expanded to prevent overflow
                      Expanded(
                        child: Text(
                          'Return Expire ${order.returnExpiresOn}',
                          style: GoogleFonts.poppins(fontSize: 11, color: _accentRed),
                          overflow: TextOverflow.ellipsis, // Added to handle extremely long text gracefully
                        ),
                      )
                    else
                      const SizedBox(width: 1),

                    // The OutlinedButton will now take its natural size,
                    // and the Expanded Text will fill the rest of the available space.
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: order.isRefunded ? Colors.grey.shade400 : _primaryDark),
                        backgroundColor: order.isRefunded ? Colors.grey.shade100 : _primaryDark,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      child: Text(
                        actionLabel,
                        style: GoogleFonts.poppins(
                          color: order.isRefunded ? Colors.black87 : Colors.white,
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
