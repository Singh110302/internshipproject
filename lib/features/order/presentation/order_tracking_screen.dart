import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';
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
    final appState = context.watch<AppState>();
    final order = appState.getOrderById(orderId);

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

    final estimatedDelivery = _estimatedDelivery(order);
    final statusLabel = _statusLabel(order.currentStage);
    final orderDateLabel = _formatDate(order.createdAt);
    final items = order.items;
    final itemImages = [
      'assets/icons/diamonds.png',
      'assets/gemstones.png',
      'assets/prontowlogo.png',
    ];
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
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
              for (var i = 0; i < items.length; i++) ...[
                _OrderItemCard(
                  item: items[i],
                  orderId: order.id,
                  orderDate: orderDateLabel,
                  statusLabel: statusLabel,
                  estimatedDelivery: estimatedDelivery,
                  imagePath: itemImages[i % itemImages.length],
                  onCancel: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Cancel flow coming soon.',
                          style: GoogleFonts.poppins(),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),
              ],
              if (items.isEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _cardBorder),
                    color: Colors.white,
                  ),
                  child: Center(
                    child: Text(
                      'No items associated with this order.',
                      style: GoogleFonts.poppins(color: Colors.black54),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              Text(
                'Delivery Tracker',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 20),
              _DeliveryTracker(
                milestones: order.timeline,
                estimatedDelivery: estimatedDelivery,
              ),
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
  }
}

class _OrderItemCard extends StatelessWidget {
  const _OrderItemCard({
    required this.item,
    required this.orderId,
    required this.orderDate,
    required this.statusLabel,
    required this.estimatedDelivery,
    required this.imagePath,
    required this.onCancel,
  });

  final CartItem item;
  final String orderId;
  final String orderDate;
  final String statusLabel;
  final DateTime estimatedDelivery;
  final String imagePath;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final totalAmount = item.lineTotal;
    final itemRating = item.rating.toStringAsFixed(1);
    final estimatedLabel = _formatTimelineDate(estimatedDelivery);
    final formattedOrderId = orderId.isEmpty || orderId.startsWith('#')
        ? orderId
        : '#$orderId';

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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 10),
                _InfoRow(label: 'Order ID', value: formattedOrderId),
                _InfoRow(label: 'Order Date', value: orderDate),
                _InfoRow(label: 'Status', value: statusLabel),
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
                      totalAmount.toStringAsFixed(0),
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Color(0xFFFFC107), size: 18),
                  const SizedBox(width: 4),
                  Text(
                    itemRating,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Estimated Delivery:',
                style: GoogleFonts.poppins(fontSize: 9, color: Colors.black54),
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: 5),
              Text(
                estimatedLabel,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: 96,
                child: OutlinedButton(
                  onPressed: onCancel,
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
            ],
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

class _DeliveryTracker extends StatelessWidget {
  const _DeliveryTracker({
    required this.milestones,
    required this.estimatedDelivery,
  });

  final List<OrderMilestone> milestones;
  final DateTime estimatedDelivery;

  @override
  Widget build(BuildContext context) {
    final filtered = milestones
        .where((milestone) => milestone.stage != OrderStage.placed)
        .toList();

    if (filtered.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 32),
        alignment: Alignment.center,
        child: Text(
          'No delivery updates yet.',
          style: GoogleFonts.poppins(color: Colors.black54),
        ),
      );
    }

    final firstPendingIndex = filtered.indexWhere(
      (milestone) => !milestone.isCompleted,
    );
    final currentIndex = firstPendingIndex == -1
        ? filtered.length - 1
        : firstPendingIndex;

    OrderMilestone? deliveredEntry;
    for (final milestone in filtered) {
      if (milestone.stage == OrderStage.delivered) {
        deliveredEntry = milestone;
        break;
      }
    }
    deliveredEntry ??= filtered.last;
    final rightTitle = 'Delivered';
    final rightDate = deliveredEntry.completedAt != null
        ? deliveredEntry.completedAt!
        : estimatedDelivery;
    final rightCaption = deliveredEntry.isCompleted ? 'Completed' : 'Expected';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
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
        for (var index = 0; index < filtered.length; index++)
          _TimelineRow(
            title: _stageLabel(filtered[index].stage),
            leftDetails: _leftDetails(filtered[index], estimatedDelivery),
            trailingTitle: index == filtered.length - 1 ? rightTitle : null,
            trailingDetails: index == filtered.length - 1
                ? [_formatTimelineDate(rightDate), rightCaption]
                : const [],
            isCompleted: filtered[index].isCompleted,
            isCurrent: index == currentIndex,
            showConnectorAbove: index != 0,
            showConnectorBelow: index != filtered.length - 1,
            connectorAboveActive: index > 0
                ? filtered[index - 1].isCompleted
                : false,
            connectorBelowActive: index == filtered.length - 1
                ? filtered[index].isCompleted
                : filtered[index].isCompleted || index == currentIndex,
          ),
      ],
    );
  }

  List<String> _leftDetails(OrderMilestone milestone, DateTime estimated) {
    final details = <String>[];
    final date = milestone.completedAt ?? estimated;
    details.add(_formatTimelineDate(date));

    switch (milestone.stage) {
      case OrderStage.placed:
        break;
      case OrderStage.packed:
        break;
      case OrderStage.shipped:
        details.add('In Transit');
        break;
      case OrderStage.delivered:
        details.add(milestone.isCompleted ? 'Completed' : 'In Transit');
        break;
    }
    return details;
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.title,
    required this.leftDetails,
    required this.isCompleted,
    required this.isCurrent,
    required this.showConnectorAbove,
    required this.showConnectorBelow,
    required this.connectorAboveActive,
    required this.connectorBelowActive,
    this.trailingTitle,
    this.trailingDetails = const [],
  });

  final String title;
  final List<String> leftDetails;
  final String? trailingTitle;
  final List<String> trailingDetails;
  final bool isCompleted;
  final bool isCurrent;
  final bool showConnectorAbove;
  final bool showConnectorBelow;
  final bool connectorAboveActive;
  final bool connectorBelowActive;

  @override
  Widget build(BuildContext context) {
    final titleStyle = GoogleFonts.poppins(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: Colors.black,
    );
    final detailStyle = GoogleFonts.poppins(
      fontSize: 12,
      color: Colors.black54,
    );
    final trailingTitleStyle = GoogleFonts.poppins(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: Colors.black,
    );
    final trailingDetailStyle = GoogleFonts.poppins(
      fontSize: 12,
      color: Colors.black54,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: SizedBox(
        height: 96,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StageCheck(isActive: isCompleted || isCurrent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: titleStyle),
                        const SizedBox(height: 6),
                        for (var i = 0; i < leftDetails.length; i++)
                          Padding(
                            padding: EdgeInsets.only(
                              bottom: i == leftDetails.length - 1 ? 0 : 4,
                            ),
                            child: Text(leftDetails[i], style: detailStyle),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 44,
              child: _TimelineIndicator(
                showConnectorAbove: showConnectorAbove,
                showConnectorBelow: showConnectorBelow,
                connectorAboveActive: connectorAboveActive,
                connectorBelowActive: connectorBelowActive,
                isCompleted: isCompleted,
                isCurrent: isCurrent,
              ),
            ),
            Expanded(
              child: trailingTitle == null && trailingDetails.isEmpty
                  ? const SizedBox()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(trailingTitle ?? '', style: trailingTitleStyle),
                        const SizedBox(height: 6),
                        for (var i = 0; i < trailingDetails.length; i++)
                          Padding(
                            padding: EdgeInsets.only(
                              bottom: i == trailingDetails.length - 1 ? 0 : 4,
                            ),
                            child: Text(
                              trailingDetails[i],
                              style: trailingDetailStyle,
                              textAlign: TextAlign.right,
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

class _StageCheck extends StatelessWidget {
  const _StageCheck({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isActive ? _activeLineColor : _inactiveLineColor,
          width: 2,
        ),
        color: Colors.white,
      ),
      child: isActive
          ? const Icon(Icons.check, size: 18, color: _activeLineColor)
          : const SizedBox.shrink(),
    );
  }
}

class _TimelineIndicator extends StatelessWidget {
  const _TimelineIndicator({
    required this.showConnectorAbove,
    required this.showConnectorBelow,
    required this.connectorAboveActive,
    required this.connectorBelowActive,
    required this.isCompleted,
    required this.isCurrent,
  });

  final bool showConnectorAbove;
  final bool showConnectorBelow;
  final bool connectorAboveActive;
  final bool connectorBelowActive;
  final bool isCompleted;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 96,
      child: Column(
        children: [
          _connector(showConnectorAbove, connectorAboveActive),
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
          _connector(showConnectorBelow, connectorBelowActive),
        ],
      ),
    );
  }

  Widget _connector(bool show, bool active) {
    if (!show) {
      return const Expanded(child: SizedBox());
    }
    return Expanded(
      child: Container(
        width: 4,
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: active
            ? const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_activeLineColor, Color(0xFF63E27C)],
                ),
              )
            : BoxDecoration(color: _inactiveLineColor),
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

const List<String> _monthNames = [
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

DateTime _estimatedDelivery(Order order) {
  OrderMilestone? delivered;
  for (final milestone in order.timeline) {
    if (milestone.stage == OrderStage.delivered) {
      delivered = milestone;
      break;
    }
  }

  if (delivered != null && delivered.completedAt != null) {
    return delivered.completedAt!;
  }

  final anchor = order.timeline.isNotEmpty
      ? (order.timeline.first.completedAt ?? order.createdAt)
      : order.createdAt;
  return anchor.add(const Duration(days: 5));
}

String _statusLabel(OrderStage stage) {
  switch (stage) {
    case OrderStage.placed:
      return 'Placed';
    case OrderStage.packed:
      return 'Packed';
    case OrderStage.shipped:
      return 'In Transit';
    case OrderStage.delivered:
      return 'Delivered';
  }
}

String _stageLabel(OrderStage stage) {
  switch (stage) {
    case OrderStage.placed:
      return 'Placed';
    case OrderStage.packed:
      return 'Packed';
    case OrderStage.shipped:
      return 'Shipping';
    case OrderStage.delivered:
      return 'Delivered';
  }
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

String _formatTimelineDate(DateTime date) {
  final month = _monthNames[date.month - 1];
  final day = date.day.toString().padLeft(2, '0');
  return '$month $day, ${date.year}';
}
