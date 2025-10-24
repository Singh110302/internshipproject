import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';
import 'order_tracking_screen.dart';


class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, this.order, this.orderId});

  final Order? order;
  final String? orderId;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final resolvedOrder =
        order ??
        (orderId != null ? appState.getOrderById(orderId!) : null) ??
        (appState.orders.isNotEmpty ? appState.orders.first : null);

    if (resolvedOrder == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          foregroundColor: Colors.black,
          title: Text(
            'Order Status',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: Center(
          child: Text(
            'No order details available.',
            style: GoogleFonts.poppins(fontSize: 14),
          ),
        ),
      );
    }

    final subtotal = resolvedOrder.items.fold<double>(
      0,
      (sum, item) => sum + item.lineTotal,
    );
    final estimatedDelivery = resolvedOrder.createdAt.add(
      const Duration(days: 5),
    );
    final deliveryStart = resolvedOrder.createdAt.add(const Duration(days: 3));
    final deliveryWindow =
        '${_formatDate(deliveryStart)} - ${_formatDate(estimatedDelivery)}';
    final trackingNumber =
        '#PRW-SHIP-${resolvedOrder.id.hashCode.abs().toString().padLeft(6, '0')}';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 2,
        foregroundColor: Colors.black,
        centerTitle: true,
        title: Text(
          'Order Status',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SuccessHeader(orderId: resolvedOrder.id),
            const SizedBox(height: 24),
            _OrderSummaryCard(order: resolvedOrder),
            const SizedBox(height: 12),
            _OrderDetailsCard(order: resolvedOrder, subtotal: subtotal),
            const SizedBox(height: 16),
            _ShippingInfoCard(
              orderId: resolvedOrder.id,
              trackingNumber: trackingNumber,
              deliveryWindow: deliveryWindow,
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
}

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
  const _OrderDetailsCard({required this.order, required this.subtotal});

  final Order order;
  final double subtotal;

  @override
  Widget build(BuildContext context) {
    final createdLabel = _formatDate(order.createdAt);
    final deliveryChargeLabel = order.deliveryCharge == 0
        ? 'FREE'
        : _formatCurrency(order.deliveryCharge);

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
          _DetailRow(label: 'Subtotal', value: _formatCurrency(subtotal)),
          const SizedBox(height: 6),
          _DetailRow(label: 'Order ID', value: order.id),
          _DetailRow(label: 'Placed On', value: createdLabel),
          const SizedBox(height: 12),
          const Divider(color:Color(0xFFF2F4F6), thickness: 1),
          const SizedBox(height: 8),
          _DetailRow(
            label: 'Total',
            value: _formatCurrency(order.total),
            emphasize: true,
          ),
        ],
      ),
    );
  }
}

class _ShippingInfoCard extends StatelessWidget {
  const _ShippingInfoCard({
    required this.orderId,
    required this.trackingNumber,
    required this.deliveryWindow,
  });

  final String orderId;
  final String trackingNumber;
  final String deliveryWindow;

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
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
              children: [
                TextSpan(
                  text: deliveryWindow,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
           Divider(color:Color(0xFFF2F4F6), thickness: 1),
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
              _GradientButton(
                label: 'Track Order',
                width: 110,
                textStyle: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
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
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.label,
    required this.onTap,
    this.width,
    this.padding = const EdgeInsets.symmetric(vertical: 16),
    this.textStyle,
    this.borderRadius = 30,
  });

  final String label;
  final VoidCallback onTap;
  final double? width;
  final EdgeInsetsGeometry padding;
  final TextStyle? textStyle;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: Color(0xFF09580C),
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
          style:
              textStyle ??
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final baseStyle = GoogleFonts.poppins(
      fontSize: emphasize ? 14 : 13,
      color: emphasize ? Colors.black : Colors.black87,
      fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: baseStyle),
          Text(value, style: baseStyle),
        ],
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
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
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
