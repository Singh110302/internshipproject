import '../data/models/order_model.dart';
import '../data/order_repository.dart';
import '../data/providers/order_service.dart';
import '../../../core/services/api_service.dart';

/// Example usage of the Order History API integration
/// 
/// This demonstrates how to use the new order history functionality
/// with Razorpay payment details to retrieve paginated order history.
class OrderHistoryExample {
  late OrderService orderService;
  late OrderRepository orderRepository;
  late ApiService apiService;

  OrderHistoryExample() {
    // Initialize the services
    apiService = ApiService(baseUrl: 'http://13.61.23.154:5000');
    orderRepository = OrderRepository(apiService: apiService);
    orderService = OrderService(repository: orderRepository);
  }

  /// Example: Fetch order history with Razorpay payment details
  Future<void> demonstrateOrderHistoryFetch() async {
    try {
      print('🔍 Fetching order history...');
      
      // Example Razorpay payment details (these would come from a successful payment)
      const razorpayOrderId = 'order_MXabc123xyz789';
      const razorpayPaymentId = 'pay_MXdef456uvw123';
      const razorpaySignature = 'signature_hash_example_12345';

      // Fetch first page with 10 items per page
      final OrderHistoryResponse response = await orderService.getOrderHistory(
        razorpayOrderId: razorpayOrderId,
        razorpayPaymentId: razorpayPaymentId,
        razorpaySignature: razorpaySignature,
        page: 1,
        limit: 10,
      );

      print('✅ Order history fetched successfully!');
      print('📄 Message: ${response.message}');
      print('📊 Total orders: ${response.pagination.totalOrders}');
      print('📖 Current page: ${response.pagination.currentPage}');
      print('📚 Total pages: ${response.pagination.totalPages}');
      print('➡️ Has next page: ${response.pagination.hasNextPage}');

      if (response.orders.isNotEmpty) {
        print('\n📦 Order Details:');
        for (int i = 0; i < response.orders.length; i++) {
          final order = response.orders[i];
          print('  ${i + 1}. Order #${order.orderNumber}');
          print('     Status: ${order.status} | Payment: ${order.paymentStatus}');
          print('     Items: ${order.itemCount} | Total: ₹${order.totalPrice.toStringAsFixed(2)}');
          print('     Location: ${order.address.city}, ${order.address.state}');
          print('     Created: ${_formatDate(order.createdAt)}');
          
          // Status checks using helper getters
          if (order.isPending) {
            print('     ⏳ Order is pending');
          } else if (order.isDelivered) {
            print('     ✅ Order delivered');
          }
          
          if (order.isPaymentCompleted) {
            print('     💳 Payment completed');
          }
          
          print('');
        }
      } else {
        print('📭 No orders found in history');
      }

      // Demonstrate pagination
      if (response.pagination.hasNextPage) {
        print('🔄 Fetching next page...');
        final nextPageResponse = await orderService.getOrderHistory(
          razorpayOrderId: razorpayOrderId,
          razorpayPaymentId: razorpayPaymentId,
          razorpaySignature: razorpaySignature,
          page: response.pagination.currentPage + 1,
          limit: 10,
        );
        
        print('📄 Next page has ${nextPageResponse.orders.length} orders');
      }

    } catch (e) {
      print('❌ Error fetching order history: $e');
    }
  }

  /// Example: Repository-level usage (for direct API calls)
  Future<void> demonstrateRepositoryUsage() async {
    try {
      print('\n🔧 Direct repository usage example:');
      
      final OrderHistoryResponse response = await orderRepository.getOrderHistory(
        razorpayOrderId: 'order_example123',
        razorpayPaymentId: 'pay_example456',
        razorpaySignature: 'signature_example789',
        page: 1,
        limit: 5,
      );

      print('✅ Repository call successful');
      print('📊 Found ${response.orders.length} orders on page ${response.pagination.currentPage}');
      
    } catch (e) {
      print('❌ Repository error: $e');
    }
  }

  /// Helper method to format dates nicely
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  /// Example: Filter orders by status
  void demonstrateOrderFiltering(List<OrderHistoryItem> orders) {
    print('\n🔍 Order filtering examples:');
    
    final pendingOrders = orders.where((order) => order.isPending).toList();
    final deliveredOrders = orders.where((order) => order.isDelivered).toList();
    final paidOrders = orders.where((order) => order.isPaymentCompleted).toList();
    
    print('⏳ Pending orders: ${pendingOrders.length}');
    print('✅ Delivered orders: ${deliveredOrders.length}');
    print('💳 Paid orders: ${paidOrders.length}');
  }

  /// Example: JSON serialization/deserialization
  void demonstrateJsonHandling() {
    print('\n📝 JSON handling example:');
    
    // Example JSON response (what comes from the API)
    const jsonResponse = {
      'status': true,
      'message': 'Order history retrieved successfully',
      'data': {
        'orders': [
          {
            '_id': '674123456789abcd',
            'orderNumber': 'ORD-2024-001',
            'status': 'Delivered',
            'paymentStatus': 'completed',
            'paymentMethod': 'razorpay',
            'totalPrice': 299.99,
            'itemCount': 2,
            'createdAt': '2024-01-15T10:30:00.000Z',
            'updatedAt': '2024-01-17T14:45:00.000Z',
            'address': {
              'city': 'Mumbai',
              'state': 'Maharashtra'
            }
          }
        ],
        'pagination': {
          'currentPage': 1,
          'totalPages': 1,
          'totalOrders': 1,
          'limit': 10,
          'hasNextPage': false,
          'hasPrevPage': false
        }
      }
    };

    // Parse JSON to model
    final OrderHistoryResponse response = OrderHistoryResponse.fromJson(jsonResponse);
    print('✅ Parsed response with ${response.orders.length} orders');
    
    // Convert back to JSON
    final Map<String, dynamic> backToJson = response.toJson();
    print('✅ Converted back to JSON: ${backToJson['message']}');
  }
}

/// Main function to run the examples
Future<void> main() async {
  final example = OrderHistoryExample();
  
  print('🚀 Order History API Integration Examples\n');
  
  // Run all examples
  await example.demonstrateOrderHistoryFetch();
  await example.demonstrateRepositoryUsage();
  example.demonstrateJsonHandling();
  
  print('\n✨ Examples completed!');
}