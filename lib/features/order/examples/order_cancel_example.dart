import '../data/models/order_model.dart';
import '../data/order_repository.dart';
import '../data/providers/order_service.dart';
import '../../../core/services/api_service.dart';

/// Example usage of the Order Cancel API integration
/// 
/// This demonstrates how to use the new order cancel functionality
/// to cancel an order with a reason and handle the API response.
class OrderCancelExample {
  late OrderService orderService;
  late OrderRepository orderRepository;
  late ApiService apiService;

  OrderCancelExample() {
    // Initialize the services
    apiService = ApiService(baseUrl: 'http://13.61.23.154:5000');
    orderRepository = OrderRepository(apiService: apiService);
    orderService = OrderService(repository: orderRepository);
  }

  /// Example: Cancel an order with a reason
  Future<void> demonstrateOrderCancellation() async {
    try {
      print('🚫 Cancelling order...');
      
      // Example order ID and reason (these would come from user input)
      const orderId = '6916dec85710313ca556a653';
      const reason = 'Change of mind';

      print('📋 Cancelling order: $orderId');
      print('📝 Reason: $reason');

      // Cancel the order via OrderService
      final success = await orderService.cancelOrder(
        orderId: orderId,
        reason: reason,
      );

      if (success) {
        print('✅ Order cancelled successfully!');
        print('📄 Updated order status in local cache');
      } else {
        print('❌ Failed to cancel order');
      }
    } catch (e) {
      print('❌ Error cancelling order: $e');
    }
  }

  /// Example: Repository-level usage (for direct API calls)
  Future<void> demonstrateRepositoryUsage() async {
    try {
      print('\n🔧 Direct repository usage example:');
      
      final OrderCancelResponse response = await orderRepository.cancelOrder(
        orderId: '6916dec85710313ca556a653',
        reason: 'Change of mind',
      );

      print('✅ Repository call successful');
      print('📄 Message: ${response.message}');
      print('📦 Order Status: ${response.data.order.status}');
      print('💰 Refund Status: ${response.data.refund ?? 'No refund info'}');
      print('🕒 Last Updated: ${response.data.order.updatedAt}');
      
      // Check the tracking timeline for cancel entry
      if (response.data.order.status == 'Cancelled') {
        print('\n📈 Order Timeline Updated:');
        print('  Final Status: ${response.data.order.status}');
        print('  Updated At: ${response.data.order.updatedAt}');
      }
      
    } catch (e) {
      print('❌ Repository error: $e');
    }
  }

  /// Example: JSON handling for the cancel response
  void demonstrateJsonHandling() {
    print('\n📋 JSON Response Handling Example:');
    
    // Example JSON response (what comes from the API)
    const jsonResponse = {
      'status': true,
      'data': {
        'order': {
          'address': {
            'addressId': '69086dc5e9f68740ed52efc4',
            'street': 'Lohia Enclave',
            'city': 'greater noida',
            'state': 'uttar pradesh',
            'zip': '201310',
            'country': 'India'
          },
          'tracking': {
            'timeline': [
              {
                'status': 'Pending',
                'message': 'Order placed and awaiting confirmation',
                'timestamp': '2025-11-14T07:48:24.017Z',
                '_id': '6916dec85710313ca556a657'
              },
              {
                'status': 'Cancelled',
                'message': 'Order cancelled by user: Change of mind',
                'timestamp': '2025-11-14T07:50:00.108Z',
                '_id': '6916df285710313ca556a664'
              }
            ],
            'estimatedDelivery': null,
            'trackingNumber': null,
            'carrier': null
          },
          '_id': '6916dec85710313ca556a653',
          'user': '69009ed3d7963b1aff455508',
          'items': [
            {
              'productId': '69120e80e9f68740ed530c11',
              'productName': 'A5 size notebook 350 pages',
              'quantity': 8,
              'price': 72.58,
              '_id': '6916dec85710313ca556a654'
            },
            {
              'productId': '6912095de9f68740ed530be2',
              'productName': 'A2 size notebook 300 pages',
              'quantity': 7,
              'price': 61.9,
              '_id': '6916dec85710313ca556a655'
            },
            {
              'productId': '69005e96d7963b1aff455457',
              'productName': 'A3 size notebook 300 pages',
              'quantity': 1,
              'price': 71.16,
              '_id': '6916dec85710313ca556a656'
            }
          ],
          'totalPrice': 1085.07,
          'discount': 0,
          'tax': 0,
          'status': 'Cancelled',
          'paymentMethod': 'razorpay',
          'paymentStatus': 'pending',
          'razorpayOrderId': 'order_RfXjxD4xGzIqiC',
          'razorpayPaymentId': null,
          'razorpaySignature': null,
          'createdAt': '2025-11-14T07:48:24.019Z',
          'updatedAt': '2025-11-14T07:50:00.108Z',
          '__v': 1
        },
        'refund': null
      },
      'message': 'Order cancelled successfully'
    };

    // Parse JSON to model
    final OrderCancelResponse response = OrderCancelResponse.fromJson(jsonResponse);
    print('✅ Parsed response for order: ${response.data.order.id}');
    print('📦 Status: ${response.data.order.status}');
    print('📄 Message: ${response.message}');
    print('💰 Refund: ${response.data.refund ?? 'None'}');
    
    // Convert back to JSON
    final Map<String, dynamic> backToJson = response.toJson();
    print('✅ Converted back to JSON: ${backToJson['message']}');
  }

  /// Example: Order status progression after cancellation
  void demonstrateCancellationFlow() {
    print('\n📈 Order Cancellation Flow Example:');
    
    const cancellationSteps = [
      '1. User requests cancellation with reason',
      '2. API validates the order can be cancelled',
      '3. Order status updated to "Cancelled"',
      '4. Timeline entry added with cancellation details',
      '5. Refund process initiated (if applicable)',
      '6. User notified of successful cancellation'
    ];
    
    print('Typical cancellation flow:');
    for (String step in cancellationSteps) {
      print('  $step');
    }
  }

  /// Helper method to format dates
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

/// Main function to run the examples
Future<void> main() async {
  final example = OrderCancelExample();
  
  print('🚀 Order Cancel API Integration Examples\n');
  
  // Run all examples
  await example.demonstrateOrderCancellation();
  await example.demonstrateRepositoryUsage();
  example.demonstrateJsonHandling();
  example.demonstrateCancellationFlow();
  
  print('\n✨ Examples completed!');
}