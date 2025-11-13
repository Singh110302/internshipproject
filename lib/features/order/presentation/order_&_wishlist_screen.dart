import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/state/app_state.dart';
import '../data/providers/order_service.dart';
import '../data/models/order_model.dart' as OrderModels;
import '../../cart/data/cart_service.dart';
import '../../../screens/product_detail_screen.dart';
import '../../product/data/providers/product_service.dart';
import '../../product/data/models/product_models.dart';

import '../../dashboard/presentation/home_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import 'order_tracking_screen.dart';
import 'rating_screen.dart';

const Color _primaryDark = Color(0xFF1A5A0A);
const Color _accentRed = Color(0xFFDC3545);
const Color _lightBackground = Color(0xFFF5F7FA);

class OrderScreen extends StatefulWidget {
  final String? sourceScreen;
  const OrderScreen({super.key, this.sourceScreen});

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
      final orderService = Provider.of<OrderService>(context, listen: false);
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      
      // Load orders using OrderService
      await orderService.loadOrders(token: token);
    } catch (e) {
      debugPrint('Error loading orders: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderService>(
      builder: (context, orderService, child) {
        final orders = orderService.orders;
        final ongoingOrders = orders
            .where((order) => !order.isDelivered && !order.isCancelled)
            .toList();
        final historyOrders = orders
            .where((order) => order.isDelivered || order.isCancelled)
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
                    if (widget.sourceScreen == 'profile') {
                      Navigator.of(context).pop();
                    } else {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const HomeScreen()),
                      );
                    }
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
              child: _loading || orderService.isLoading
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
      },
    );
  }
}

class _OrdersList extends StatelessWidget {
  const _OrdersList({
    required this.orders,
    required this.isHistory,
    required this.emptyMessage,
  });

  final List<OrderModels.Order> orders;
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
    final productService = context.watch<ProductService>();

    // Get wishlist product IDs from AppState
    final wishlistProductIds = appState.wishlistProductIds.toList();
    
    // Get actual product data from ProductService
    final wishlistProducts = productService.getProductsByIds(wishlistProductIds);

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
        child: wishlistProducts.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Your wishlist is empty',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add items you love to your wishlist',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemBuilder: (context, index) {
                  final product = wishlistProducts[index];
                  return _ProductWishlistCard(
                    product: product,
                    onRemoveFromWishlist: () {
                      appState.removeFromWishlist(product.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${product.productName} removed from wishlist'),
                          duration: const Duration(seconds: 2),
                          backgroundColor: Colors.red,
                        ),
                      );
                    },
                    onAddToCart: () async {
                      try {
                        // Try to add to CartService using product ID
                        await context.read<CartService>().addToCart(product.id);
                        
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${product.productName} added to cart'),
                              duration: const Duration(seconds: 1),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      } catch (e) {
                        // If CartService fails, show error message
                        debugPrint('CartService failed for product: $e');
                        
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to add ${product.productName} to cart'),
                              duration: const Duration(seconds: 2),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemCount: wishlistProducts.length,
              ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.isHistory});

  final OrderModels.Order order;
  final bool isHistory;

  @override
  Widget build(BuildContext context) {
    final statusLabel = _statusMessage(order.status);
    final statusColor = order.isDelivered
        ? const Color(0xFF2E7D32)
        : _primaryDark;
    final amountText = order.finalPrice.toStringAsFixed(2);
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
                    Expanded(
                      flex: 2,
                      child: Column(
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
                            overflow: TextOverflow.ellipsis,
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
                    ),
                    const SizedBox(width: 8),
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
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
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
                      if (isHistory) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => RatingScreen(order: order),
                          ),
                        );
                      } else {
                        // Check if order can be cancelled
                        if (order.isDelivered || order.isCancelled) {
                          _showComingSoon(context, 'This order cannot be cancelled.');
                        } else {
                          _showCancelOrderDialog(context, order);
                        }
                      }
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

  static String _statusMessage(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Order Placed';
      case 'confirmed':
        return 'Order Confirmed';
      case 'shipped':
        return 'Out for Delivery';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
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

  static void _showCancelOrderDialog(BuildContext context, OrderModels.Order order) {
    final List<String> cancellationReasons = [
      'Change of mind',
      'Found a better price elsewhere',
      'Ordered by mistake',
      'Product no longer needed',
      'Delivery too slow',
      'Payment issues',
      'Other',
    ];

    String selectedReason = cancellationReasons.first;
    String customReason = '';
    final TextEditingController customReasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(
                'Cancel Order',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Please select a reason for cancelling this order:',
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  ...cancellationReasons.map((reason) => RadioListTile<String>(
                    title: Text(
                      reason,
                      style: GoogleFonts.poppins(fontSize: 13),
                    ),
                    value: reason,
                    groupValue: selectedReason,
                    onChanged: (value) {
                      setState(() {
                        selectedReason = value!;
                        if (selectedReason != 'Other') {
                          customReason = '';
                          customReasonController.clear();
                        }
                      });
                    },
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                  )).toList(),
                  if (selectedReason == 'Other') ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: customReasonController,
                      decoration: InputDecoration(
                        hintText: 'Please specify your reason',
                        hintStyle: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      style: GoogleFonts.poppins(fontSize: 13),
                      maxLines: 2,
                      onChanged: (value) {
                        customReason = value;
                      },
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.poppins(color: Colors.grey[600]),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    final reason = selectedReason == 'Other' ? customReason : selectedReason;
                    if (reason.isNotEmpty) {
                      Navigator.of(context).pop();
                      _cancelOrder(context, order.id, reason);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accentRed,
                  ),
                  child: Text(
                    'Confirm Cancel',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  static void _cancelOrder(BuildContext context, String orderId, String reason) async {
    // Store the navigator for reliable dialog management
    final navigator = Navigator.of(context);
    
    // Show loading dialog and get the context
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Text(
              'Cancelling order...',
              style: GoogleFonts.poppins(),
            ),
          ],
        ),
      ),
    );

    try {
      final orderService = Provider.of<OrderService>(context, listen: false);
      
      print('[Cancel Order] Attempting to cancel order: $orderId with reason: $reason');
      final success = await orderService.cancelOrder(
        orderId: orderId,
        reason: reason,
      );
      print('[Cancel Order] Result: $success');

      // Always close loading dialog first
      navigator.pop();
      
      if (success) {
        // Refresh orders silently to ensure UI reflects the latest state
        try {
          await orderService.refreshOrdersSilently();
          print('[Cancel Order] Orders refreshed silently after cancellation');
        } catch (refreshError) {
          print('[Cancel Order] Failed to refresh orders: $refreshError');
        }
        
        // Show success message
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Order cancelled successfully',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        // Show error message
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to cancel order. Please try again.',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: _accentRed,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      // Always close loading dialog in case of error
      try {
        navigator.pop();
      } catch (popError) {
        print('[Cancel Order] Error closing dialog: $popError');
      }
      
      // Show error message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: ${e.toString()}',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: _accentRed,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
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

  final OrderModels.OrderItem item;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _navigateToProductDetails(context, item),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: Colors.grey.shade100,
            border: Border.all(color: Colors.grey.shade300),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              item.productName.isNotEmpty ? item.productName[0].toUpperCase() : '-',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _primaryDark,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToProductDetails(BuildContext context, OrderModels.OrderItem item) {
    // Convert OrderItem to product format expected by ProductDetailScreen
    final productData = _orderItemToProductData(item);
    
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(
          product: productData,
          relatedProducts: [], // Empty for now, could be enhanced later
        ),
      ),
    );
  }

  Map<String, dynamic> _orderItemToProductData(OrderModels.OrderItem item) {
    // Create a product data map from OrderItem
    // This provides fallback data when full product details aren't available
    return {
      'id': item.productId,
      '_id': item.productId,
      'title': item.productName, // ProductDetailScreen expects 'title'
      'productName': item.productName,
      'brandName': 'Unknown Brand', // Fallback
      'category': 'General', // Fallback
      'company': 'Unknown Company', // Fallback
      'price': item.price, // ProductDetailScreen expects 'price'
      'mrp': item.price * 1.2, // Higher MRP for discount calculation
      'costPrice': item.price * 0.8, // Estimated cost price
      'stock': 10, // Fallback stock
      'itemCode': item.productId,
      'gst': 18, // Default GST
      'hsnCode': '0000', // Fallback
      'size': 'Standard', // Fallback
      'discount': '15%', // Fallback
      'packSize': '1 Unit', // Fallback
      'description': 'Product details for ${item.productName}',
      'image': 'assets/notebook.png', // Fallback image
      'productStatus': 'active',
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
      // Required fields for ProductDetailScreen
      'rating': 4.2, // Default rating as number
      'reviews': 127, // Default review count
      // Additional fields for gallery
      'gallery': ['assets/notebook.png'],
    };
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

class _ProductWishlistCard extends StatelessWidget {
  const _ProductWishlistCard({
    required this.product,
    required this.onAddToCart,
    required this.onRemoveFromWishlist,
  });

  final Product product;
  final VoidCallback onAddToCart;
  final VoidCallback onRemoveFromWishlist;

  @override
  Widget build(BuildContext context) {
    // Calculate discounted price if discount exists
    double discountPercent = 0;
    if (product.discount.isNotEmpty) {
      try {
        discountPercent = double.parse(product.discount.replaceAll('%', ''));
      } catch (e) {
        discountPercent = 0;
      }
    }
    
    double discountedPrice = product.mrp;
    if (discountPercent > 0) {
      discountedPrice = product.mrp * (1 - discountPercent / 100);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade300),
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
            // Product Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 72,
                height: 65,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                ),
                child: product.image.isNotEmpty
                    ? Image.network(
                        product.image,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Image(
                            image: AssetImage('assets/prontowlogo.png'),
                            fit: BoxFit.contain,
                          );
                        },
                      )
                    : const Image(
                        image: AssetImage('assets/prontowlogo.png'),
                        fit: BoxFit.contain,
                      ),
              ),
            ),
            const SizedBox(width: 16),

            // Product Details
            Expanded(
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Product name and remove from wishlist icon
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              product.productName,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          GestureDetector(
                            onTap: onRemoveFromWishlist,
                            child: const Icon(
                              Icons.favorite,
                              color: _accentRed,
                              size: 22,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      // Brand name
                      Text(
                        product.brandName,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Price
                      Row(
                        children: [
                          // Current/Discounted price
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
                                discountedPrice.toStringAsFixed(0),
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          
                          // Original price (if discounted)
                          if (discountPercent > 0) ...[
                            const SizedBox(width: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'assets/icons/prontow_coin.png',
                                  height: 12,
                                  width: 12,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  product.mrp.toStringAsFixed(0),
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: Colors.grey,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          
                          // Discount badge
                          if (discountPercent > 0) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${discountPercent.toStringAsFixed(0)}% OFF',
                                style: GoogleFonts.poppins(
                                  fontSize: 9,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),

                      const SizedBox(height: 30), // Space for button
                    ],
                  ),

                  // Add to Cart Button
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
