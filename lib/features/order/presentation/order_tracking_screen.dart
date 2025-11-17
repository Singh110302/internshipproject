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

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  OrderTrackingResponse? _trackingData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Defer the API call until after the first frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTrackingData();
    });
  }

  Future<void> _loadTrackingData() async {
    if (!mounted) return;
    
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final orderService = context.read<OrderService>();
      final trackingResponse = await orderService.getOrderTracking(orderId: widget.orderId);
      
      if (mounted) {
        setState(() {
          _trackingData = trackingResponse;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _showCancelOrderDialog(BuildContext context) async {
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

    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(
                'Cancel Order',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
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
                      });
                    },
                    contentPadding: EdgeInsets.zero,
                  )),
                  if (selectedReason == 'Other') ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: customReasonController,
                      decoration: InputDecoration(
                        hintText: 'Please specify your reason',
                        hintStyle: GoogleFonts.poppins(fontSize: 12),
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                      style: GoogleFonts.poppins(fontSize: 13),
                      onChanged: (value) {
                        customReason = value;
                      },
                      maxLines: 2,
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Keep Order',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final reason = selectedReason == 'Other' ? customReason : selectedReason;
                    if (reason.isNotEmpty) {
                      Navigator.of(context).pop();
                      await _cancelOrder(reason: reason);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    'Cancel Order',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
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

  Future<void> _cancelOrder({String reason = 'Change of mind'}) async {
    // Store navigator for reliable dialog management
    final navigator = Navigator.of(context);
    
    // Show loading dialog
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
      final success = await orderService.cancelOrder(
        orderId: widget.orderId,
        reason: reason,
      );
      
      // Always close loading dialog first
      navigator.pop();
      
      if (success) {
        // Refresh the order tracking data
        if (mounted) {
          await _loadTrackingData();
        }
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Order cancelled successfully',
                style: GoogleFonts.poppins(fontSize: 14),
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to cancel order. Please try again.',
                style: GoogleFonts.poppins(fontSize: 14),
              ),
              backgroundColor: Colors.red,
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
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to cancel order: ${e.toString()}',
              style: GoogleFonts.poppins(fontSize: 14),
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
          'Track Your Order',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'Failed to load tracking data',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          style: GoogleFonts.poppins(color: Colors.grey[500]),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: _loadTrackingData,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : _trackingData == null
                    ? Center(
                        child: Text(
                          'No tracking data available.',
                          style: GoogleFonts.poppins(color: Colors.grey[600]),
                        ),
                      )
                    : _buildTrackingContent(),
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

  Widget _buildTrackingContent() {
    final data = _trackingData!.data;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order Items with actual product photos
          for (var i = 0; i < data.items.length; i++) ...[
            _buildOrderItemCard(data.items[i], i, data),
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
          _buildDeliveryTracker(data),
        ],
      ),
    );
  }



  Widget _buildOrderItemCard(OrderTrackingItem item, int index, OrderTrackingData orderData) {
    final rating = 4.7; // Sample rating - you can get this from product data
    final orderIdDisplay = '#${orderData.orderNumber}';
    final estimatedDelivery = orderData.estimatedDelivery;
    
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
          // Product Image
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
              child: _buildProductImage(item),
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
                _InfoRowSmall(label: 'Order Date', value: _formatDateShort(orderData.orderDate)),
                _InfoRowSmall(label: 'Status', value: orderData.currentStatus),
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
              if (estimatedDelivery != null) ...[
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
              ] else ...[
                Text(
                  'Delivery Date:',
                  style: GoogleFonts.poppins(fontSize: 9, color: Colors.black54),
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 5),
                Text(
                  'TBD',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: Colors.black54,
                  ),
                  textAlign: TextAlign.right,
                ),
              ],
              const SizedBox(height: 8),
              
              // Cancel Button
              SizedBox(
                width: 96,
                child: Builder(
                  builder: (context) => OutlinedButton(
                    onPressed: _trackingData?.data.currentStatus == 'Delivered' || 
                               _trackingData?.data.currentStatus == 'Cancelled'
                        ? null // Disable if already delivered or cancelled
                        : () => _showCancelOrderDialog(context),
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

  Widget _buildDeliveryTracker(OrderTrackingData orderData) {
    final timeline = orderData.timeline;
    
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
            child: Image.asset(
              'assets/icons/Package.png', 
              color: Colors.white,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.local_shipping,
                  color: Colors.white,
                  size: 24,
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 28),
        
        // Dynamic Timeline Steps based on API data
        if (timeline.isNotEmpty) ...[
          for (var i = 0; i < timeline.length; i++) ...[
            _buildTimelineStepFromData(
              timeline[i],
              isFirst: i == 0,
              isLast: i == timeline.length - 1,
              orderData: orderData,
            ),
          ],
        ] else ...[
          // Default timeline if no API data
          _buildTimelineStep(
            title: 'Order Placed',
            date: _formatDateShort(orderData.orderDate),
            isCompleted: true,
            isCurrent: false,
            showConnectorBelow: true,
            connectorBelowActive: false,
          ),
          _buildTimelineStep(
            title: orderData.currentStatus,
            subtitle: 'Current Status',
            isCompleted: false,
            isCurrent: true,
            showConnectorAbove: true,
            showConnectorBelow: orderData.estimatedDelivery != null,
            connectorAboveActive: true,
            connectorBelowActive: false,
          ),
        ],
        
        // Add expected delivery step if not delivered yet
        if (!orderData.isDelivered && orderData.estimatedDelivery != null)
          _buildTimelineStep(
            title: 'Delivered',
            trailingTitle: 'Expected Delivery',
            trailingDate: _formatDateShort(orderData.estimatedDelivery!),
            trailingSubtitle: 'Expected',
            isCompleted: false,
            isCurrent: false,
            showConnectorAbove: timeline.isNotEmpty,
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
      child: IntrinsicHeight(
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
                      mainAxisSize: MainAxisSize.min,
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



  String _formatDateShort(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Widget _buildProductImage(OrderTrackingItem item) {
    // If product has a network image URL, use that
    if (item.productImage != null && item.productImage!.isNotEmpty) {
      return Image.network(
        item.productImage!,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => _buildFallbackImage(item),
      );
    }
    
    // Otherwise use fallback local image
    return _buildFallbackImage(item);
  }

  Widget _buildFallbackImage(OrderTrackingItem item) {
    // Get image based on first word of product name or category
    final firstWord = item.productName.split(' ').first.toLowerCase();
    final category = item.category?.toLowerCase() ?? '';
    final imagePath = _getImagePathByProductName(firstWord, category);
    
    return Image.asset(
      imagePath,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.shopping_bag_outlined,
            color: Colors.grey[400],
            size: 24,
          ),
        );
      },
    );
  }

  Widget _buildTimelineStepFromData(
    OrderTrackingTimeline timelineItem,
    {
    required bool isFirst,
    required bool isLast,
    required OrderTrackingData orderData,
  }) {
    try {
      // Determine if this is the current step
      final isCurrent = !timelineItem.isCompleted && 
                       timelineItem.status == orderData.currentStatus;
      
      return _buildTimelineStep(
        title: timelineItem.status.isNotEmpty ? timelineItem.status : 'Processing',
        date: _formatDateShort(timelineItem.timestamp),
        subtitle: timelineItem.message.isNotEmpty ? timelineItem.message : 'Status update',
        isCompleted: timelineItem.isCompleted,
        isCurrent: isCurrent,
        showConnectorAbove: !isFirst,
        showConnectorBelow: !isLast || (!orderData.isDelivered && orderData.estimatedDelivery != null),
        connectorAboveActive: !isFirst && timelineItem.isCompleted,
        connectorBelowActive: timelineItem.isCompleted && !isLast,
      );
    } catch (e) {
      // Fallback if there's any issue with the timeline item
      return _buildTimelineStep(
        title: 'Update',
        date: 'N/A',
        subtitle: 'Status information unavailable',
        isCompleted: false,
        isCurrent: false,
        showConnectorAbove: !isFirst,
        showConnectorBelow: !isLast,
        connectorAboveActive: false,
        connectorBelowActive: false,
      );
    }
  }

  String _getImagePathByProductName(String firstWord, String category) {
    // First try to match by category
    switch (category) {
      case 'gemstones':
      case 'gems':
      case 'jewelry':
        return 'assets/gems/gem1.png';
      case 'books':
      case 'stationery':
      case 'notebook':
        return 'assets/books.png';
      case 'electronics':
        return 'assets/icons/cart.png';
      case 'clothing':
        return 'assets/icons/t_shirt.png';
      case 'food':
        return 'assets/icons/cart.png';
    }
    
    // Then fallback to product name matching
    switch (firstWord) {
      case 'blue':
      case 'sapphire':
        return 'assets/gems/gem1.png'; // Blue gemstone
      case 'emerald':
      case 'green':
        return 'assets/gems/gem2.png'; // Green gemstone
      case 'ruby':
      case 'red':
        return 'assets/gems/gem3.png'; // Red gemstone
      case 'amethyst':
      case 'purple':
        return 'assets/gems/gem4.png'; // Purple gemstone
      case 'topaz':
      case 'yellow':
        return 'assets/gems/gem5.png'; // Yellow gemstone
      case 'garnet':
      case 'orange':
        return 'assets/gems/gem6.png'; // Orange gemstone
      case 'diamond':
      case 'white':
      case 'crystal':
        return 'assets/gems/gem7.png'; // White/Clear gemstone
      case 'onyx':
      case 'black':
        return 'assets/gems/gem8.png'; // Black gemstone
      case 'gold':
      case 'golden':
      case 'coin':
      case 'medal':
        return 'assets/prontowlogo.png'; // Gold and branded items
      case 'book':
      case 'notebook':
      case 'a2':
      case 'a3':
        return 'assets/books.png'; // Books
      case 'wallet':
        return 'assets/wallet_das.png'; // Wallet items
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