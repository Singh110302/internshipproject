import '../data/models/order_model.dart';
import '../data/order_repository.dart';
import '../data/providers/order_service.dart';
import '../../../core/services/api_service.dart';

/// Example usage of the Order Tracking API integration
/// 
/// This demonstrates how to use the new order tracking functionality
/// to retrieve detailed tracking information for an order by its ID.
class OrderTrackingExample {
  late OrderService orderService;
  late OrderRepository orderRepository;
  late ApiService apiService;

  OrderTrackingExample() {
    // Initialize the services
    apiService = ApiService(baseUrl: 'http://13.61.23.154:5000');
    orderRepository = OrderRepository(apiService: apiService);
    orderService = OrderService(repository: orderRepository);
  }

  /// Example: Fetch order tracking details by order ID
  Future<void> demonstrateOrderTrackingFetch() async {
    try {
      print('🔍 Fetching order tracking details...');
      
      // Example order ID from the API specification
      const orderId = '69144e371988f35d4e8bd1fb';

      // Fetch order tracking details
      final OrderTrackingResponse response = await orderService.getOrderTracking(
        orderId: orderId,
      );

      print('✅ Order tracking fetched successfully!');
      print('📄 Message: ${response.message}');
      
      final data = response.data;
      
      // Basic order information
      print('\n📦 Order Information:');
      print('  Order ID: ${data.orderId}');
      print('  Order Number: ${data.orderNumber}');
      print('  Current Status: ${data.currentStatus}');
      print('  Payment Status: ${data.paymentStatus}');
      print('  Payment Method: ${data.paymentMethod}');
      print('  Total Price: ₹${data.totalPrice.toStringAsFixed(2)}');
      print('  Order Date: ${_formatDate(data.orderDate)}');
      print('  Last Updated: ${_formatDate(data.lastUpdated)}');
      
      // Estimated delivery
      if (data.estimatedDelivery != null) {
        print('  📅 Estimated Delivery: ${_formatDate(data.estimatedDelivery!)}');
      }
      
      // Tracking information
      if (data.hasTrackingNumber) {
        print('  📋 Tracking Number: ${data.trackingNumber}');
        print('  🚚 Carrier: ${data.carrier}');
      } else {
        print('  📋 Tracking Number: Not assigned yet');
      }

      // Address information
      print('\n🏠 Delivery Address:');
      print('  Address ID: ${data.address.addressId}');
      print('  Full Address: ${data.address.fullAddress}');

      // Order items
      print('\n🛍️ Order Items (${data.totalItemCount} total):');
      for (int i = 0; i < data.items.length; i++) {
        final item = data.items[i];
        print('  ${i + 1}. ${item.productName}');
        print('     Quantity: ${item.quantity}');
        print('     Unit Price: ₹${item.price.toStringAsFixed(2)}');
        print('     Total: ₹${item.totalPrice.toStringAsFixed(2)}');
        print('');
      }

      // Timeline tracking
      print('📋 Order Timeline:');
      for (int i = 0; i < data.timeline.length; i++) {
        final entry = data.timeline[i];
        final icon = entry.isCompleted ? '✅' : '⏳';
        print('  $icon ${entry.status}');
        print('     ${entry.message}');
        print('     ${_formatDate(entry.timestamp)}');
        print('');
      }

      // Status checks using helper getters
      print('🔍 Status Information:');
      print('  Pending: ${data.isPending}');
      print('  Confirmed: ${data.isConfirmed}');
      print('  Shipped: ${data.isShipped}');
      print('  Delivered: ${data.isDelivered}');
      print('  Cancelled: ${data.isCancelled}');
      print('  Payment Pending: ${data.isPaymentPending}');
      print('  Payment Completed: ${data.isPaymentCompleted}');

      // Latest timeline entry
      final latestEntry = data.latestTimeline;
      if (latestEntry != null) {
        print('\n🕒 Latest Update:');
        print('  Status: ${latestEntry.status}');
        print('  Message: ${latestEntry.message}');
        print('  Time: ${_formatDate(latestEntry.timestamp)}');
      }

      // Completed timeline entries
      final completedEntries = data.completedTimeline;
      print('\n✅ Completed Steps: ${completedEntries.length}/${data.timeline.length}');

    } catch (e) {
      print('❌ Error fetching order tracking: $e');
    }
  }

  /// Example: Repository-level usage (for direct API calls)
  Future<void> demonstrateRepositoryUsage() async {
    try {
      print('\n🔧 Direct repository usage example:');
      
      final OrderTrackingResponse response = await orderRepository.getOrderTracking(
        orderId: '69144e371988f35d4e8bd1fb',
      );

      print('✅ Repository call successful');
      print('📦 Order ${response.data.orderNumber} - ${response.data.currentStatus}');
      print('📋 Timeline entries: ${response.data.timeline.length}');
      
    } catch (e) {
      print('❌ Repository error: $e');
    }
  }

  /// Helper method to format dates nicely
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  /// Example: Filter timeline by completion status
  void demonstrateTimelineFiltering(List<OrderTrackingTimeline> timeline) {
    print('\n🔍 Timeline filtering examples:');
    
    final completedSteps = timeline.where((entry) => entry.isCompleted).toList();
    final pendingSteps = timeline.where((entry) => !entry.isCompleted).toList();
    
    print('✅ Completed steps: ${completedSteps.length}');
    print('⏳ Pending steps: ${pendingSteps.length}');
    
    if (completedSteps.isNotEmpty) {
      print('\nCompleted Steps:');
      for (final step in completedSteps) {
        print('  • ${step.status}: ${step.message}');
      }
    }
  }

  /// Example: JSON serialization/deserialization
  void demonstrateJsonHandling() {
    print('\n📝 JSON handling example:');
    
    // Example JSON response (what comes from the API)
    const jsonResponse = {
      'status': true,
      'data': {
        'orderId': '69144e371988f35d4e8bd1fb',
        'orderNumber': '4E8BD1FB',
        'currentStatus': 'Pending',
        'paymentStatus': 'pending',
        'paymentMethod': 'razorpay',
        'timeline': [
          {
            'status': 'Pending',
            'message': 'Order placed and awaiting confirmation',
            'timestamp': '2025-11-12T09:07:03.409Z',
            'isCompleted': true
          }
        ],
        'estimatedDelivery': '2025-11-19T09:07:03.411Z',
        'trackingNumber': null,
        'carrier': null,
        'address': {
          'addressId': '69086dc5e9f68740ed52efc4',
          'street': 'Lohia Enclave',
          'city': 'greater noida',
          'state': 'uttar pradesh',
          'zip': '201310',
          'country': 'India'
        },
        'items': [
          {
            'productName': 'A2 size notebook 300 pages',
            'quantity': 2,
            'price': 61.9
          }
        ],
        'totalPrice': 242.55,
        'orderDate': '2025-11-12T09:07:03.411Z',
        'lastUpdated': '2025-11-12T09:07:04.051Z'
      },
      'message': 'Order tracking details retrieved successfully'
    };

    // Parse JSON to model
    final OrderTrackingResponse response = OrderTrackingResponse.fromJson(jsonResponse);
    print('✅ Parsed response for order: ${response.data.orderNumber}');
    print('📦 Status: ${response.data.currentStatus}');
    print('📋 Timeline entries: ${response.data.timeline.length}');
    
    // Convert back to JSON
    final Map<String, dynamic> backToJson = response.toJson();
    print('✅ Converted back to JSON: ${backToJson['message']}');
  }

  /// Example: Order status progression tracking
  void demonstrateStatusProgression() {
    print('\n📈 Order Status Progression Example:');
    
    const statusOrder = [
      'Pending',
      'Confirmed',
      'Processing',
      'Shipped',
      'Out for Delivery',
      'Delivered'
    ];
    
    print('Typical order progression:');
    for (int i = 0; i < statusOrder.length; i++) {
      final status = statusOrder[i];
      final isLast = i == statusOrder.length - 1;
      final connector = isLast ? '' : ' → ';
      print('  ${i + 1}. $status$connector');
    }
  }
}

/// Main function to run the examples
Future<void> main() async {
  final example = OrderTrackingExample();
  
  print('🚀 Order Tracking API Integration Examples\n');
  
  // Run all examples
  await example.demonstrateOrderTrackingFetch();
  await example.demonstrateRepositoryUsage();
  example.demonstrateJsonHandling();
  example.demonstrateStatusProgression();
  
  print('\n✨ Examples completed!');
}