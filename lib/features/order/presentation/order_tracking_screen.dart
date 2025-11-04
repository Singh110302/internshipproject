import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../data/providers/order_service.dart';
import '../data/models/order_model.dart';
import '../../common/widgets/primary_bottom_nav.dart';
import '../../dashboard/presentation/home_screen.dart';

const Color _primaryGreen = Color(0xFF0B5B29);
const Color _accentRed = Color(0xFFE95454);
const Color _cardBorder = Color(0xFFE6E9ED);
const Color _activeLineColor = Color(0xFF2FB568);
const Color _inactiveLineColor = Color(0xFFDBE0E5);
const Color _glowColor = Color(0xFFFFD84C);

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderService>(
      builder: (context, orderService, child) {
        // Find the order by ID
        Order? order;
        try {
          order = orderService.orders.firstWhere(
            (o) => o.id == orderId,
          );
        } catch (e) {
          // Order not found
        }

        if (order == null) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              leadingWidth: 70,
              leading: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _RoundIconButton(
                  icon: Icons.arrow_back_rounded,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              title: Text(
                'Track Your order',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              centerTitle: true,
            ),
            body: Center(
              child: Text(
                'Order not found.',
                style: GoogleFonts.poppins(color: Colors.grey[600]),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leadingWidth: 70,
            leading: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _RoundIconButton(
                icon: Icons.arrow_back_rounded,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            title: Text(
              'Track Your order',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order Items - directly showing item cards
                  for (var i = 0; i < order.items.length; i++) ...[
                    _buildOrderItemCard(order.items[i], i, order),
                    const SizedBox(height: 18),
                  ],
                  
                  // Delivery Tracker
                  Text(
                    'Delivery Tracker',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildDeliveryTracker(order),
                ],
              ),
            ),
          ),
          bottomNavigationBar: PrimaryBottomNav(
            currentIndex: 1,
            onTap: (index) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => HomeScreen(initialIndex: index)),
                (route) => false,
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildOrderInfoCard(Order order) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order #${order.id.substring(order.id.length - 8)}',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              _buildStatusChip(order.status),
            ],
          ),
          const SizedBox(height: 12),
          _InfoRow(label: 'Order Date', value: _formatDate(order.createdAt)),
          _InfoRow(label: 'Total Amount', value: '₹${order.finalPrice.toStringAsFixed(2)}'),
          _InfoRow(label: 'Items', value: '${order.totalItems} items'),
          if (order.status != 'Cancelled')
            _InfoRow(
              label: 'Estimated Delivery', 
              value: _formatDate(_getEstimatedDelivery(order))
            ),
        ],
      ),
    );
  }

  Widget _buildOrderItemCard(OrderItem item, int index, Order order) {
    // Get image based on first word of product name (e.g., "Blue Sapphire Stone" -> "blue" -> gemstones.png)
    final firstWord = item.productName.split(' ').first.toLowerCase();
    final imagePath = _getImagePathByProductName(firstWord);
    
    final rating = 4.7; // Sample rating - you can get this from product data
    final orderIdDisplay = '#${order.id.substring(order.id.length - 8)}';
    final estimatedDelivery = _getEstimatedDelivery(order);
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gemstone Image
          Container(
            width: 60,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Image.asset(imagePath, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(width: 16),
          
          // Item Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                _InfoRowSmall(label: 'Order ID', value: orderIdDisplay),
                _InfoRowSmall(label: 'Order Date', value: _formatDateShort(order.createdAt)),
                _InfoRowSmall(label: 'Status', value: order.status),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      'Total Amount : ',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    Image.asset(
                      'assets/icons/prontow_coin.png',
                      height: 12,
                      width: 12,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${(item.price * item.quantity).toStringAsFixed(0)}',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          
          // Right side - Rating, Delivery, Cancel
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Rating
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Color(0xFFFFC107), size: 18),
                  const SizedBox(width: 4),
                  Text(
                    rating.toString(),
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              
              // Estimated Delivery
              Text(
                'Estimated Delivery:',
                style: GoogleFonts.poppins(fontSize: 9, color: Colors.black54),
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: 5),
              Text(
                _formatDateShort(estimatedDelivery),
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: 8),
              
              // Cancel Button
              SizedBox(
                width: 96,
                child: Builder(
                  builder: (context) => OutlinedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Cancel flow coming soon.',
                            style: GoogleFonts.poppins(),
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _accentRed,
                      side: const BorderSide(color: _accentRed, width: 1.4),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryTracker(Order order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Package Icon at top
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_primaryGreen, Color(0xFF2EBE72)],
            ),
            boxShadow: [
              BoxShadow(
                color: _primaryGreen.withOpacity(0.25),
                offset: const Offset(0, 10),
                blurRadius: 18,
              ),
            ],
          ),
          child: Container(
            margin: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Image.asset('assets/icons/Package.png', color: Colors.white),
          ),
        ),
        const SizedBox(height: 28),
        
        // Timeline Steps
        _buildTimelineStep(
          title: 'Packed',
          date: 'Sep 30, 2025',
          isCompleted: true,
          isCurrent: false,
          showConnectorBelow: true,
          connectorBelowActive: true,
        ),
        
        _buildTimelineStep(
          title: 'Shipping',
          date: 'Oct 2, 2025',
          subtitle: 'In Transit',
          isCompleted: false,
          isCurrent: true,
          showConnectorAbove: true,
          showConnectorBelow: true,
          connectorAboveActive: true,
          connectorBelowActive: false,
        ),
        
        _buildTimelineStep(
          title: 'Delivered',
          trailingTitle: 'Delivered',
          trailingDate: 'Oct 5, 2025',
          trailingSubtitle: 'Expected',
          isCompleted: false,
          isCurrent: false,
          showConnectorAbove: true,
          connectorAboveActive: false,
        ),
      ],
    );
  }

  Widget _buildTimelineStep({
    required String title,
    String? date,
    String? subtitle,
    String? trailingTitle,
    String? trailingDate,
    String? trailingSubtitle,
    required bool isCompleted,
    required bool isCurrent,
    bool showConnectorAbove = false,
    bool showConnectorBelow = false,
    bool connectorAboveActive = false,
    bool connectorBelowActive = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: SizedBox(
        height: 96,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left side - Title and details
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Checkbox
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isCompleted ? _activeLineColor : _inactiveLineColor,
                        width: 2,
                      ),
                      color: Colors.white,
                    ),
                    child: isCompleted
                        ? const Icon(Icons.check, size: 18, color: _activeLineColor)
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(width: 12),
                  
                  // Title and date
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        if (date != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            date,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Center - Timeline indicator
            SizedBox(
              width: 44,
              child: Column(
                children: [
                  // Connector above
                  if (showConnectorAbove)
                    Expanded(
                      child: Container(
                        width: 4,
                        margin: const EdgeInsets.only(bottom: 4),
                        decoration: connectorAboveActive
                            ? const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [_activeLineColor, Color(0xFF63E27C)],
                                ),
                              )
                            : BoxDecoration(color: _inactiveLineColor),
                      ),
                    ),
                  
                  // Timeline dot
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(
                        color: isCompleted || isCurrent
                            ? _activeLineColor
                            : _inactiveLineColor,
                        width: 3,
                      ),
                      boxShadow: isCurrent
                          ? [
                              BoxShadow(
                                color: _glowColor.withOpacity(0.5),
                                blurRadius: 18,
                                spreadRadius: 1,
                              ),
                            ]
                          : null,
                    ),
                  ),
                  
                  // Connector below
                  if (showConnectorBelow)
                    Expanded(
                      child: Container(
                        width: 4,
                        margin: const EdgeInsets.only(top: 4),
                        decoration: connectorBelowActive
                            ? const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [_activeLineColor, Color(0xFF63E27C)],
                                ),
                              )
                            : BoxDecoration(color: _inactiveLineColor),
                      ),
                    ),
                ],
              ),
            ),
            
            // Right side - Trailing content
            Expanded(
              child: trailingTitle != null || trailingDate != null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (trailingTitle != null)
                          Text(
                            trailingTitle,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                        if (trailingDate != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            trailingDate,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ],
                        if (trailingSubtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            trailingSubtitle,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ],
                      ],
                    )
                  : const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color backgroundColor;
    Color textColor;

    switch (status) {
      case 'Pending':
        backgroundColor = Colors.orange[100]!;
        textColor = Colors.orange[900]!;
        break;
      case 'Confirmed':
        backgroundColor = Colors.blue[100]!;
        textColor = Colors.blue[900]!;
        break;
      case 'Shipped':
        backgroundColor = Colors.purple[100]!;
        textColor = Colors.purple[900]!;
        break;
      case 'Delivered':
        backgroundColor = Colors.green[100]!;
        textColor = Colors.green[900]!;
        break;
      case 'Cancelled':
        backgroundColor = Colors.red[100]!;
        textColor = Colors.red[900]!;
        break;
      default:
        backgroundColor = Colors.grey[100]!;
        textColor = Colors.grey[900]!;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  DateTime _getEstimatedDelivery(Order order) {
    return order.createdAt.add(const Duration(days: 5));
  }

  String _formatDateShort(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _getImagePathByProductName(String firstWord) {
    // Map first word of product name to appropriate image
    switch (firstWord) {
      case 'blue':
      case 'sapphire':
      case 'emerald':
      case 'green':
      case 'ruby':
      case 'red':
      case 'amethyst':
      case 'purple':
      case 'topaz':
      case 'yellow':
      case 'garnet':
        return 'assets/gemstones.png'; // Colored gemstones
      case 'diamond':
      case 'white':
      case 'crystal':
      case 'platinum':
      case 'silver':
        return 'assets/icons/diamonds.png'; // Diamond and precious metals
      case 'gold':
      case 'golden':
      case 'coin':
      case 'medal':
        return 'assets/prontowlogo.png'; // Gold and branded items
      case 'book':
      case 'notebook':
        return 'assets/books.png'; // Books
      case 'wallet':
        return 'assets/icons/wallet_icon.png'; // Wallet items
      default:
        return 'assets/gemstones.png'; // Default fallback to gemstones
    }
  }
}

class _InfoRowSmall extends StatelessWidget {
  const _InfoRowSmall({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label : ',
            style: GoogleFonts.poppins(fontSize: 9, color: Colors.black87),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 8,
                fontWeight: FontWeight.w500,
                color: Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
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
      elevation: 4,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 18, color: _primaryGreen),
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}