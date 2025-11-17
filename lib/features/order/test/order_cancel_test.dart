import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/providers/order_service.dart';
import '../data/order_repository.dart';
import '../../../core/services/api_service.dart';

/// Test widget for Order Cancel functionality to verify it works correctly
/// This helps identify and fix any runtime issues
class OrderCancelTestWidget extends StatefulWidget {
  const OrderCancelTestWidget({super.key});

  @override
  State<OrderCancelTestWidget> createState() => _OrderCancelTestWidgetState();
}

class _OrderCancelTestWidgetState extends State<OrderCancelTestWidget> {
  final TextEditingController _orderIdController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  
  bool _isLoading = false;
  String? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Pre-fill with test data
    _orderIdController.text = '6916dec85710313ca556a653';
    _reasonController.text = 'Change of mind';
  }

  Future<void> _cancelOrder() async {
    final orderId = _orderIdController.text.trim();
    final reason = _reasonController.text.trim();

    if (orderId.isEmpty || reason.isEmpty) {
      setState(() {
        _error = 'Please enter both Order ID and reason';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _result = null;
    });

    try {
      final orderService = context.read<OrderService>();
      final success = await orderService.cancelOrder(
        orderId: orderId,
        reason: reason,
      );

      setState(() {
        _isLoading = false;
        if (success) {
          _result = 'Order cancelled successfully!';
        } else {
          _error = 'Failed to cancel order';
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = 'Error: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Order Cancel Test',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Test Order Cancel API',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 32),
            
            // Order ID Input
            TextField(
              controller: _orderIdController,
              decoration: InputDecoration(
                labelText: 'Order ID',
                labelStyle: GoogleFonts.poppins(),
                border: const OutlineInputBorder(),
                hintText: 'Enter order ID to cancel',
                hintStyle: GoogleFonts.poppins(color: Colors.grey),
              ),
              style: GoogleFonts.poppins(),
            ),
            const SizedBox(height: 16),
            
            // Reason Input
            TextField(
              controller: _reasonController,
              decoration: InputDecoration(
                labelText: 'Cancellation Reason',
                labelStyle: GoogleFonts.poppins(),
                border: const OutlineInputBorder(),
                hintText: 'Enter reason for cancellation',
                hintStyle: GoogleFonts.poppins(color: Colors.grey),
              ),
              style: GoogleFonts.poppins(),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            
            // Cancel Button
            ElevatedButton(
              onPressed: _isLoading ? null : _cancelOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isLoading
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Cancelling...',
                          style: GoogleFonts.poppins(fontSize: 16),
                        ),
                      ],
                    )
                  : Text(
                      'Cancel Order',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
            const SizedBox(height: 24),
            
            // Results
            if (_result != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _result!,
                        style: GoogleFonts.poppins(
                          color: Colors.green[800],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error, color: Colors.red),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _error!,
                        style: GoogleFonts.poppins(
                          color: Colors.red[800],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: 32),
            
            // API Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'API Endpoint:',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: Colors.blue[800],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'POST http://13.61.23.154:5000/api/orders/{orderId}/cancel',
                    style: GoogleFonts.robotoMono(
                      fontSize: 12,
                      color: Colors.blue[700],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Request Body:',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: Colors.blue[800],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '{ "reason": "Change of mind" }',
                    style: GoogleFonts.robotoMono(
                      fontSize: 12,
                      color: Colors.blue[700],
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

  @override
  void dispose() {
    _orderIdController.dispose();
    _reasonController.dispose();
    super.dispose();
  }
}

/// Standalone test app that includes the necessary providers
class OrderCancelTestApp extends StatelessWidget {
  const OrderCancelTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Order Cancel Test',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: MultiProvider(
        providers: [
          Provider(
            create: (_) => ApiService(
              baseUrl: 'http://13.61.23.154:5000',
              enableLogging: true,
            ),
          ),
          ProxyProvider<ApiService, OrderRepository>(
            update: (_, apiService, __) => OrderRepository(apiService: apiService),
          ),
          ChangeNotifierProxyProvider<OrderRepository, OrderService>(
            create: (context) => OrderService(
              repository: context.read<OrderRepository>(),
            ),
            update: (_, repository, previous) => 
                previous ?? OrderService(repository: repository),
          ),
        ],
        child: const OrderCancelTestWidget(),
      ),
    );
  }
}

/// Entry point for testing
void main() {
  runApp(const OrderCancelTestApp());
}