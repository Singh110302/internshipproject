import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../order/data/order_repository.dart';

import '../../../core/state/app_state.dart';
import '../../dashboard/presentation/home_screen.dart';
import 'order_tracking_screen.dart';

const Color _primaryDark = Color(0xFF1A5A0A);
const Color _accentRed = Color(0xFFDC3545);
const Color _lightBackground = Color(0xFFF5F7FA);

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() => _loading = true);
    try {
      final appState = Provider.of<AppState>(context, listen: false);
      final orderRepo = Provider.of<OrderRepository>(context, listen: false);
      String? token;
      try {
        final prefs = await SharedPreferences.getInstance();
        token = prefs.getString('auth_token');
      } catch (_) {}

      final list = await orderRepo.listOrders(token: token);
      appState.updateOrdersFromServer(list.cast<Map<String, dynamic>>());
    } catch (_) {
      // ignore errors for now; UI will show local orders if any
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<AppState>().orders;
    final ongoingOrders = orders
        .where((order) => order.currentStage != OrderStage.delivered)
        .toList();
    final historyOrders = orders
        .where((order) => order.currentStage == OrderStage.delivered)
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: _lightBackground,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          leading: Padding(
            padding: const EdgeInsets.all(12.0),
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
            'My Orders',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(64),
            child: Column(
              children: [
                TabBar(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  indicator: const UnderlineTabIndicator(
                    borderSide: BorderSide(width: 3, color: _primaryDark),
                    insets: EdgeInsets.symmetric(horizontal: 16),
                  ),
                  indicatorWeight: 3,
                  labelColor: _primaryDark,
                  unselectedLabelColor: Colors.grey,
                  labelStyle: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  unselectedLabelStyle: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  tabs: const [
                    Tab(text: 'Ongoing'),
                    Tab(text: 'History'),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
              ],
            ),
          ),
        ),
        body: Container(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : TabBarView(
                  children: [
                    _OrdersList(
                      orders: ongoingOrders,
                      isHistory: false,
                      emptyMessage: 'No ongoing orders yet.',
                    ),
                    _OrdersList(
                      orders: historyOrders,
                      isHistory: true,
                      emptyMessage: 'No past orders yet.',
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _OrdersList extends StatelessWidget {
  const _OrdersList({
    required this.orders,
    required this.isHistory,
    required this.emptyMessage,
  });

  final List<Order> orders;
  final bool isHistory;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            emptyMessage,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      itemBuilder: (context, index) {
        final order = orders[index];
        return _OrderCard(order: order, isHistory: isHistory);
      },
      separatorBuilder: (_, __) => const SizedBox(height: 15),
      itemCount: orders.length,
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
        title: Text(
          'Wishlist',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18),
        ),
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
  const _OrderCard({required this.order, required this.isHistory});

  final Order order;
  final bool isHistory;

  @override
  Widget build(BuildContext context) {
    final statusLabel = _statusMessage(order.currentStage);
    final statusColor = order.currentStage == OrderStage.delivered
        ? const Color(0xFF2E7D32)
        : _primaryDark;
    final amountText = order.total.toStringAsFixed(2);
    final previewItems = order.items.take(2).toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatFullDate(order.createdAt),
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Order Id : #${order.id}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          statusLabel,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/icons/prontow_coin.png',
                              height: 16,
                              width: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              amountText,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${order.totalItems} items',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (previewItems.isNotEmpty)
                  Row(
                    children: [
                      for (final item in previewItems)
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: _OrderItemChip(item: item),
                        ),
                      if (order.items.length > previewItems.length)
                        _ExtraItemsChip(
                          count: order.items.length - previewItems.length,
                        ),
                    ],
                  ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _OrderActionButton(
                    text: isHistory ? 'Rate this' : 'Cancel order',
                    color: isHistory ? Colors.black87 : _accentRed,
                    isLeft: true,
                    onTap: () {
                      _showComingSoon(
                        context,
                        isHistory
                            ? 'Rating flow coming soon.'
                            : 'Cancellation support coming soon.',
                      );
                    },
                  ),
                ),
                Expanded(
                  child: _OrderActionButton(
                    text: isHistory ? 'Repeat Order' : 'Track your order',
                    color: _primaryDark,
                    isLeft: false,
                    onTap: () {
                      if (isHistory) {
                        _showComingSoon(
                          context,
                          'Repeat order will be available soon.',
                        );
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                OrderTrackingScreen(orderId: order.id),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _statusMessage(OrderStage stage) {
    switch (stage) {
      case OrderStage.placed:
        return 'Order Placed';
      case OrderStage.packed:
        return 'Order Packed';
      case OrderStage.shipped:
        return 'Out for Delivery';
      case OrderStage.delivered:
        return 'Delivered';
    }
  }

  static String _formatFullDate(DateTime date) {
    const monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    const weekdays = ['Mon.', 'Tue.', 'Wed.', 'Thu.', 'Fri.', 'Sat.', 'Sun.'];

    final weekday = weekdays[(date.weekday - 1) % weekdays.length];
    final month = monthNames[date.month - 1];
    return '$weekday ${date.day} $month ${date.year}';
  }

  static void _showComingSoon(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}

class _OrderItemChip extends StatelessWidget {
  const _OrderItemChip({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.grey.shade100,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Center(
        child: Text(
          item.name.isNotEmpty ? item.name[0].toUpperCase() : '-',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: _primaryDark,
          ),
        ),
      ),
    );
  }
}

class _ExtraItemsChip extends StatelessWidget {
  const _ExtraItemsChip({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Center(
        child: Text(
          '+$count',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.grey[600],
          ),
        ),
      ),
    );
  }
}

class _OrderActionButton extends StatelessWidget {
  const _OrderActionButton({
    required this.text,
    required this.color,
    required this.onTap,
    required this.isLeft,
  });

  final String text;
  final Color color;
  final VoidCallback onTap;
  final bool isLeft;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            bottomLeft: isLeft ? const Radius.circular(18) : Radius.zero,
            bottomRight: isLeft ? Radius.zero : const Radius.circular(18),
          ),
          border: isLeft
              ? Border(right: BorderSide(color: Colors.grey.shade200))
              : null,
        ),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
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
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 🖼 Product Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 72,
                height: 65,
                color: Colors.grey.shade200,
                child: const Image(
                  image: AssetImage('assets/prontowlogo.png'),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // 🧾 Product Details with Add to Cart Button
            Expanded(
              child: Stack(
                children: [
                  // Main Column
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Name + Favorite Icon
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Icon(
                            Icons.favorite,
                            color: _accentRed,
                            size: 22,
                          ),
                        ],
                      ),

                      const SizedBox(height: 4),

                      // ⭐ Rating
                      Row(
                        children: [
                          const Icon(Icons.star, size: 13, color: Colors.amber),
                          const SizedBox(width: 3),
                          Text(
                            '${item.rating.toStringAsFixed(1)} (${item.reviews})',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 4),

                      // 💰 Price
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
                                item.price.toStringAsFixed(0),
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
                                item.mrp.toStringAsFixed(0),
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: Colors.grey,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 30,
                      ), // Add extra spacing for button
                    ],
                  ),

                  // Positioned Add to Cart Button
                  Align(
                    alignment: Alignment.bottomRight,
                    child: ElevatedButton(
                      onPressed: onAddToCart,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryDark,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Text(
                        'Add to cart',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
          child: Icon(icon, color: Colors.black, size: 18),
        ),
      ),
    );
  }
}
