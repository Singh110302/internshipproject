import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/state/app_state.dart';
import '../../dashboard/presentation/home_screen.dart';
import 'order_tracking_screen.dart';

const Color _successGreen = Color(0xFF0B5B29);
const Color _mutedText = Color(0xFF6B7280);
const Color _cardBorder = Color(0xFFE5E7EB);

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final createdAt = order.createdAt;
    final estimatedDelivery = createdAt.add(const Duration(days: 7));
    final trackingId = '#PRW-SHIP-${order.id.hashCode.abs()}';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TopBar(onBack: () => Navigator.of(context).pop()),
              const SizedBox(height: 22),
              const _SuccessBadge(),
              const SizedBox(height: 22),
              Center(
                child: Text(
                  'Order Successfully \nPlaced!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: _successGreen,
                  ),
                ),
              ),
              const SizedBox(height: 26),
              _SummaryCard(order: order),
              const SizedBox(height: 16),
              _DetailsCard(order: order),
              const SizedBox(height: 16),
              _ShippingCard(
                deliveryDate: estimatedDelivery,
                trackingId: trackingId,
                onTrack: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => OrderTrackingScreen(orderId: order.id),
                    ),
                  );
                },
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _successGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: Text(
                  'Continue Shopping',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: onBack,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18,
              color: Colors.black87,
            ),
          ),
        ),
        const CircleAvatar(
          radius: 22,
          backgroundImage: AssetImage('assets/profile1.png'),
        ),
      ],
    );
  }
}

class _SuccessBadge extends StatelessWidget {
  const _SuccessBadge();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 110,
        height: 110,
        child: Image.asset('assets/complete_order.png')
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.transparent, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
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
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Column(
            children: order.items
                .map(
                  (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    _ItemAvatar(name: item.name),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${item.name}${item.quantity > 1 ? ' × ${item.quantity}' : ''}',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
                .toList(),
          ),
        ],
      ),
    );
  }
}


class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final formattedDate =
        '${order.createdAt.day.toString().padLeft(2, '0')} ${_monthLabel(order.createdAt.month)}, ${order.createdAt.year}';
    final subtotal = order.total - order.platformFee - order.deliveryCharge;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.transparent, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Card title
          Text(
            'Order Details',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),

          /// Details list
          _DetailRow(label: 'Subtotal', value: _formatCurrency(subtotal)),
          const SizedBox(height: 8),
          _DetailRow(label: 'Order', value: '#${order.id}'),
          _DetailRow(label: 'Date', value: formattedDate),
          _DetailRow(label: 'Shipping', value: 'Standard'),
          _DetailRow(label: 'Payment', value: 'Mastercard **** 4587'),
          const Divider(height: 20, color: Color(0xFFE5E5E5)),

          /// Total amount row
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


class _ShippingCard extends StatelessWidget {
  const _ShippingCard({
    required this.deliveryDate,
    required this.trackingId,
    required this.onTrack,
  });

  final DateTime deliveryDate;
  final String trackingId;
  final VoidCallback onTrack;

  @override
  Widget build(BuildContext context) {
    final formattedDate =
        '${deliveryDate.day.toString().padLeft(2, '0')} ${_monthLabel(deliveryDate.month)} ${deliveryDate.year}';

    return Container(

      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.transparent, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Title + Date in one line
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                'Shipping Delivery:  ',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              Text(
                'Expected: $formattedDate',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
           Divider(color: Colors.grey.shade200,),
          const SizedBox(height: 14),

          /// Tracking + Button Row
          Row(
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    text: 'Tracking ',
                    style:
                    GoogleFonts.poppins(fontSize: 13, color: Colors.black87),
                    children: [
                      TextSpan(
                        text: trackingId,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF159947),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 40,
                child: ElevatedButton(
                  onPressed: onTrack,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _successGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  child: Text(
                    'Track Order',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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
}


class _CardWrapper extends StatelessWidget {
  const _CardWrapper({required this.title, this.subtitle, required this.child});

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: GoogleFonts.poppins(fontSize: 12, color: _mutedText),
            ),
          ],
          const SizedBox(height: 12),
          child,
        ],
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
      fontSize: 11,
      color: emphasize ? Colors.black : _mutedText,
      fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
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

class _ItemAvatar extends StatelessWidget {
  const _ItemAvatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final asset = _thumbnailForName(name);
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _cardBorder),
      ),
      alignment: Alignment.center,
      child: asset != null
          ? Image.asset(asset, width: 30, height: 30, fit: BoxFit.contain)
          : Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
    );
  }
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

String _monthLabel(int month) {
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
  return months[month - 1];
}

String _formatCurrency(double value) {
  return '₹ ${value.toStringAsFixed(2)}';
}
