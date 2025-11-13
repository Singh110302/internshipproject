import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/providers/order_service.dart';
import '../data/order_repository.dart';
import '../presentation/order_tracking_screen.dart';
import '../../../core/services/api_service.dart';

/// Test widget for OrderTrackingScreen to verify it works correctly
/// This helps identify and fix any runtime issues
class OrderTrackingTestWidget extends StatelessWidget {
  const OrderTrackingTestWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Order Tracking Test',
      home: MultiProvider(
        providers: [
          Provider(
            create: (_) => ApiService(baseUrl: 'http://13.61.23.154:5000'),
          ),
          ProxyProvider<ApiService, OrderRepository>(
            update: (_, apiService, __) => OrderRepository(apiService: apiService),
          ),
          ChangeNotifierProxyProvider<OrderRepository, OrderService>(
            create: (context) => OrderService(
              repository: context.read<OrderRepository>(),
            ),
            update: (_, repository, __) => OrderService(repository: repository),
          ),
        ],
        child: const OrderTrackingTestScreen(),
      ),
    );
  }
}

class OrderTrackingTestScreen extends StatelessWidget {
  const OrderTrackingTestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Tracking Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Test Order Tracking Screen',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            
            const Text(
              'Click the button below to test the order tracking screen with a sample order ID:',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const OrderTrackingScreen(
                      orderId: '69144e371988f35d4e8bd1fb', // Sample order ID
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: const Text('Test Order Tracking Screen'),
            ),
            
            const SizedBox(height: 20),
            
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What to expect:',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    SizedBox(height: 10),
                    Text('• Loading indicator while fetching data'),
                    Text('• Product cards with images (network or fallback)'),
                    Text('• Dynamic timeline based on order status'),
                    Text('• Error handling if API call fails'),
                    Text('• Retry button on errors'),
                    Text('• Proper navigation and UI components'),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            const Card(
              color: Colors.orange,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Potential Issues Fixed:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold, 
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      '✅ Fixed context.read() in initState()',
                      style: TextStyle(color: Colors.white),
                    ),
                    Text(
                      '✅ Added mounted checks for setState',
                      style: TextStyle(color: Colors.white),
                    ),
                    Text(
                      '✅ Removed cached_network_image dependency',
                      style: TextStyle(color: Colors.white),
                    ),
                    Text(
                      '✅ Added null safety for timeline data',
                      style: TextStyle(color: Colors.white),
                    ),
                    Text(
                      '✅ Fixed asset paths for existing images',
                      style: TextStyle(color: Colors.white),
                    ),
                    Text(
                      '✅ Added error handling for image loading',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Common issues that were addressed:
class OrderTrackingIssuesSolved {
  static const List<String> issues = [
    '1. Context Access in initState: Used WidgetsBinding.instance.addPostFrameCallback',
    '2. Widget Lifecycle: Added mounted checks before setState calls',
    '3. Package Dependencies: Removed unused cached_network_image dependency',
    '4. Null Safety: Added checks for timeline data and empty states',
    '5. Asset Paths: Fixed references to existing asset files',
    '6. Error Handling: Added graceful fallbacks for failed image loads',
    '7. Network Images: Used Image.network with proper error handling',
    '8. Timeline Safety: Added fallback timeline if API data is empty',
  ];
  
  static void printIssuesSolved() {
    print('🐛 Order Tracking Screen Issues Resolved:');
    print('');
    for (String issue in issues) {
      print('  $issue');
    }
    print('');
    print('✅ The order tracking screen should now work without errors!');
  }
}

void main() {
  OrderTrackingIssuesSolved.printIssuesSolved();
  runApp(const OrderTrackingTestWidget());
}