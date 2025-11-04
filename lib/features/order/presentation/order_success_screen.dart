import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';
import '../data/models/order_model.dart' as OrderModels;
import 'order_tracking_screen.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({
    super.key,
    this.order,
    this.orderId,
  });

  final OrderModels.Order? order;
  final String? orderId;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    // Handle OrderModels.Order case (from OrderService)
    if (order != null) {
      return _buildOrderModelsSuccess(context, order!);
    }

    // Handle AppState Order case (from orderId lookup or fallback)
    final appStateOrder = (orderId != null 
        ? appState.getOrderById(orderId!) 
        : null) ??
        (appState.orders.isNotEmpty ? appState.orders.first : null);

    if (appStateOrder == null) {
      return _buildNoOrderFound(context);
    }

    return _buildAppStateSuccess(context, appStateOrder);
  }

  Widget _buildNoOrderFound(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        foregroundColor: Colors.black,
      ),
    );
  }

  Widget _buildOrderModelsSuccess(BuildContext context, OrderModels.Order order) {
    final subtotal = order.items.fold<double>(
      0.0,
      (sum, item) => sum + (item.price * item.quantity),
    );
    final estimatedDelivery = order.createdAt.add(const Duration(days: 7));
    final deliveryStart = order.createdAt.add(const Duration(days: 3));
    final deliveryWindow = '${_formatDate(deliveryStart)} - ${_formatDate(estimatedDelivery)}';
    final trackingNumber = '#PRW-SHIP-${order.id.hashCode.abs().toString().padLeft(6, '0')}';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SuccessHeader(orderId: order.id),
            const SizedBox(height: 24),
            _OrderModelsOrderSummaryCard(order: order),
            const SizedBox(height: 12),
            _OrderModelsOrderDetailsCard(order: order, subtotal: subtotal),
            const SizedBox(height: 16),
            _ShippingInfoCard(
              orderId: order.id,
              trackingNumber: trackingNumber,
              deliveryWindow: deliveryWindow,
              onCancelOrder: () => _showCancelOrderDialog(context, order.id),
            ),
            const SizedBox(height: 32),
            _GradientButton(
              label: 'Continue Shopping',
              onTap: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppStateSuccess(BuildContext context, Order appStateOrder) {
    final subtotal = appStateOrder.items.fold<double>(
      0.0,
      (sum, item) => sum + item.lineTotal,
    );
    final estimatedDelivery = appStateOrder.createdAt.add(const Duration(days: 7));
    final deliveryStart = appStateOrder.createdAt.add(const Duration(days: 3));
    final deliveryWindow = '${_formatDate(deliveryStart)} - ${_formatDate(estimatedDelivery)}';
    final trackingNumber = '#PRW-SHIP-${appStateOrder.id.hashCode.abs().toString().padLeft(6, '0')}';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SuccessHeader(orderId: appStateOrder.id),
            const SizedBox(height: 24),
            _OrderSummaryCard(order: appStateOrder),
            const SizedBox(height: 12),
            _OrderDetailsCard(order: appStateOrder, subtotal: subtotal),
            const SizedBox(height: 16),
            _ShippingInfoCard(
              orderId: appStateOrder.id,
              trackingNumber: trackingNumber,
              deliveryWindow: deliveryWindow,
              onCancelOrder: () => _showCancelOrderDialog(context, appStateOrder.id),
            ),
            const SizedBox(height: 32),
            _GradientButton(
              label: 'Continue Shopping',
              onTap: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      foregroundColor: Colors.black,
    );
  }

  void _showCancelOrderDialog(BuildContext context, String orderId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Cancel Order',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          content: Text(
            'Are you sure you want to cancel this order? This action cannot be undone.',
            style: GoogleFonts.poppins(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Keep Order',
                style: GoogleFonts.poppins(color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _cancelOrder(context, orderId);
              },
              child: Text(
                'Cancel Order',
                style: GoogleFonts.poppins(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _cancelOrder(BuildContext context, String orderId) async {
    try {
      // For now, just show a success message since we don't have cancel API
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Order cancellation request submitted.',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.orange,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to cancel order: ${e.toString()}',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

// MARK: - Success Header Component
class _SuccessHeader extends StatelessWidget {
  const _SuccessHeader({required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Image.asset(
              'assets/success_new.png',
              width: 110,
              height: 110,
              fit: BoxFit.contain,
            ),
          ),
        ),
        Text(
          'Order Successfully Placed!',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// MARK: - Order Models Components
class _OrderModelsOrderSummaryCard extends StatelessWidget {
  const _OrderModelsOrderSummaryCard({required this.order});

  final OrderModels.Order order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Summary',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          ...order.items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                _ItemThumbnail(name: item.productName),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productName,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Qty: ${item.quantity}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                _CoinAmountText(
                  amount: item.price * item.quantity,
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

class _OrderModelsOrderDetailsCard extends StatelessWidget {
  const _OrderModelsOrderDetailsCard({
    required this.order,
    required this.subtotal,
  });

  final OrderModels.Order order;
  final double subtotal;

  @override
  Widget build(BuildContext context) {
    final createdLabel = _formatDate(order.createdAt);
    final orderNumber = 'Order #PRW-${order.id.substring(order.id.length - 5)}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Details',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          
          // Subtotal and Order Number row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Subtotal:',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                orderNumber,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          
          // Date and Shipping row
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'Date: $createdLabel',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),

            ],
          ),
          const SizedBox(height: 8),

          
          // Payment method row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Shipping:',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                'Payment:',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                'Mastercard **** 4587',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          const Divider(color: Color(0xFFF2F4F6), thickness: 1),
          const SizedBox(height: 8),
          
          // Total row with coin
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.black,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Total:',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.black,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  _CoinAmountText(
                    amount: order.finalPrice,
                    textStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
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

// MARK: - App State Components
class _OrderSummaryCard extends StatelessWidget {
  const _OrderSummaryCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Summary',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 14),
          ...order.items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isLast = index == order.items.length - 1;

            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ItemThumbnail(name: item.name),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Qty: ${item.quantity}',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _CoinAmountText(
                      amount: item.lineTotal,
                      textStyle: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                if (!isLast)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _OrderDetailsCard extends StatelessWidget {
  const _OrderDetailsCard({
    required this.order,
    required this.subtotal,
  });

  final Order order;
  final double subtotal;

  @override
  Widget build(BuildContext context) {
    final createdLabel = _formatDate(order.createdAt);
    final deliveryChargeLabel = order.deliveryCharge == 0
        ? 'FREE'
        : _formatCurrency(order.deliveryCharge);
    final orderNumber = 'Order #PRW-${order.id.substring(order.id.length - 5)}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Details',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          
          // Subtotal and Order Number row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Subtotal:',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                orderNumber,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Date and Shipping row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Date: $createdLabel',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                'Shipping:',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          // Payment method row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Payment:',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                'Mastercard **** 4587',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          const Divider(color: Color(0xFFF2F4F6), thickness: 1),
          const SizedBox(height: 8),
          
          // Total row with coin
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.black,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Total:',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.black,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  _CoinAmountText(
                    amount: order.total,
                    textStyle: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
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

// MARK: - Shipping Info Component
class _ShippingInfoCard extends StatelessWidget {
  const _ShippingInfoCard({
    required this.orderId,
    required this.trackingNumber,
    required this.deliveryWindow,
    required this.onCancelOrder,
  });

  final String orderId;
  final String trackingNumber;
  final String deliveryWindow;
  final VoidCallback onCancelOrder;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 14,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: 'Shipping Delivery: ',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
              children: [
                TextSpan(
                  text: deliveryWindow,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Divider(color: Color(0xFFF2F4F6), thickness: 1),
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: 'Tracking ',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                    children: [
                      TextSpan(
                        text: trackingNumber,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1EB980),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  _GradientButton(
                    label: 'Track Order',
                    width: 90,
                    textStyle: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                    borderRadius: 10,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => OrderTrackingScreen(orderId: orderId),
                        ),
                      );
                    },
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

// MARK: - Common UI Components
class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.label,
    required this.onTap,
    this.width,
    this.padding = const EdgeInsets.symmetric(vertical: 16),
    this.textStyle,
    this.borderRadius = 30,
    this.backgroundColor,
  });

  final String label;
  final VoidCallback onTap;
  final double? width;
  final EdgeInsetsGeometry padding;
  final TextStyle? textStyle;
  final double borderRadius;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor ?? const Color(0xFF09580C),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: padding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: Text(
          label,
          style: textStyle ??
              GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
        ),
      ),
    );
  }
}

class _ItemThumbnail extends StatelessWidget {
  const _ItemThumbnail({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final asset = _thumbnailForName(name);
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 48,
        height: 48,
        color: const Color(0xFFF6F7FB),
        alignment: Alignment.center,
        child: asset != null
            ? Image.asset(asset, fit: BoxFit.cover)
            : Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
      ),
    );
  }
}

class _CoinAmountText extends StatelessWidget {
  const _CoinAmountText({
    required this.amount,
    this.textStyle,
    this.iconSize = 16,
    this.iconColor,
  });

  final double amount;
  final TextStyle? textStyle;
  final double iconSize;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/icons/prontow_coin.png',
          height: iconSize,
          width: iconSize,
          color: iconColor,
        ),
        const SizedBox(width: 4),
        Text(_formatNumber(amount), style: textStyle),
      ],
    );
  }
}

// MARK: - Utility Functions
String _formatNumber(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(2);
}

String _formatCurrency(double value) {
  return '₹${_formatNumber(value)}';
}

String _formatDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final month = months[date.month - 1];
  return '$month ${date.day}, ${date.year}';
}

String? _thumbnailForName(String name) {
  final normalized = name.toLowerCase();
  if (normalized.contains('notebook') || normalized.contains('book')) {
    return 'assets/books.png';
  }
  if (normalized.contains('gem') || normalized.contains('stone')) {
    return 'assets/gemstones.png';
  }
  return null;
}
