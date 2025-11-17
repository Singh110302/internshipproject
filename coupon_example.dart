import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'lib/features/cart/data/coupon_service.dart';
import 'lib/core/services/api_service.dart';

/// Example usage of the Coupon functionality in Cart
/// 
/// This demonstrates:
/// - Applying coupon codes
/// - Calculating discounts
/// - Validating coupon requirements
/// - Removing applied coupons
class CouponExampleWidget extends StatefulWidget {
  const CouponExampleWidget({super.key});

  @override
  State<CouponExampleWidget> createState() => _CouponExampleWidgetState();
}

class _CouponExampleWidgetState extends State<CouponExampleWidget> {
  final TextEditingController _couponController = TextEditingController();
  double _cartAmount = 500.0; // Example cart amount

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coupon Functionality Example'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Consumer<CouponService>(
        builder: (context, couponService, child) {
          final discount = couponService.calculateDiscount(_cartAmount);
          final finalAmount = _cartAmount - discount;
          
          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Cart Summary
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Cart Summary',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Subtotal:'),
                          Text('₹${_cartAmount.toStringAsFixed(0)}'),
                        ],
                      ),
                      if (couponService.hasCouponApplied) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Coupon (${couponService.appliedCoupon?.code}):'),
                            Text(
                              '- ₹${discount.toStringAsFixed(0)}',
                              style: const TextStyle(color: Colors.green),
                            ),
                          ],
                        ),
                      ],
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '₹${finalAmount.toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Coupon Section
                const Text(
                  'Apply Coupon',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                if (!couponService.hasCouponApplied) ...[
                  // Coupon Input
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _couponController,
                          decoration: InputDecoration(
                            hintText: 'Enter coupon code',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          textCapitalization: TextCapitalization.characters,
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: couponService.isLoading
                            ? null
                            : () => _applyCoupon(context, couponService),
                        child: couponService.isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Apply'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Sample Coupon Codes
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Sample Coupon Codes:',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 8),
                        _buildSampleCoupon('SAVE10', '10% off (min ₹200)'),
                        _buildSampleCoupon('FLAT50', '₹50 off (min ₹300)'),
                        _buildSampleCoupon('NEWUSER', '15% off (max ₹100)'),
                      ],
                    ),
                  ),
                ] else ...[
                  // Applied Coupon Display
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Applied: ${couponService.appliedCoupon?.code}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                                if (couponService.appliedCoupon?.description.isNotEmpty == true)
                                  Text(
                                    couponService.appliedCoupon!.description,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                              ],
                            ),
                            IconButton(
                              onPressed: () => _removeCoupon(context, couponService),
                              icon: const Icon(Icons.close, color: Colors.red),
                            ),
                          ],
                        ),
                        if (!couponService.isCouponValid(_cartAmount)) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.warning, color: Colors.orange, size: 16),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    couponService.getCouponValidationMessage(_cartAmount) ??
                                        'Coupon requirements not met',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.orange,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Cart Amount Adjustment
                const Text(
                  'Adjust Cart Amount (for testing)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () => setState(() => _cartAmount = 150.0),
                      child: const Text('₹150'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => setState(() => _cartAmount = 300.0),
                      child: const Text('₹300'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => setState(() => _cartAmount = 500.0),
                      child: const Text('₹500'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => setState(() => _cartAmount = 1000.0),
                      child: const Text('₹1000'),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Error Display
                if (couponService.error != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error, color: Colors.red, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            couponService.error!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSampleCoupon(String code, String description) {
    return GestureDetector(
      onTap: () {
        _couponController.text = code;
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                code,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                description,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _applyCoupon(BuildContext context, CouponService couponService) async {
    final code = _couponController.text.trim();
    if (code.isEmpty) {
      _showSnackBar(context, 'Please enter a coupon code', isError: true);
      return;
    }

    try {
      await couponService.applyCoupon(code, cartSubtotal: _cartAmount);
      _couponController.clear();
      
      final discount = couponService.calculateDiscount(_cartAmount);
      _showSnackBar(
        context,
        'Coupon applied! You saved ₹${discount.toStringAsFixed(0)}',
        isError: false,
      );
    } catch (e) {
      String message = e.toString();
      if (message.contains('Exception:')) {
        message = message.replaceFirst('Exception: ', '');
      }
      _showSnackBar(context, message, isError: true);
    }
  }

  Future<void> _removeCoupon(BuildContext context, CouponService couponService) async {
    try {
      await couponService.removeCoupon();
      _showSnackBar(context, 'Coupon removed successfully', isError: false);
    } catch (e) {
      _showSnackBar(context, 'Failed to remove coupon', isError: true);
    }
  }

  void _showSnackBar(BuildContext context, String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

/// Example usage in main.dart:
/// ```dart
/// void main() {
///   runApp(
///     MultiProvider(
///       providers: [
///         ChangeNotifierProvider(
///           create: (_) => CouponService(
///             apiService: ApiService(baseUrl: 'http://13.61.23.154:5000'),
///           ),
///         ),
///       ],
///       child: MaterialApp(
///         home: CouponExampleWidget(),
///       ),
///     ),
///   );
/// }
/// ```

/// API Integration Notes:
/// 
/// The coupon functionality expects these API endpoints:
/// 
/// 1. **Apply Coupon**: POST /api/coupons/apply
///    - Body: { couponCode: string, cartAmount?: number }
///    - Response: { status: bool, message: string, data: CouponObject }
/// 
/// 2. **Remove Coupon**: POST /api/coupons/remove (optional)
///    - Body: { couponCode: string }
/// 
/// 3. **Available Coupons**: GET /api/coupons/available (optional)
///    - Response: { status: bool, data: CouponObject[] }
/// 
/// Example coupon object structure:
/// ```json
/// {
///   "code": "SAVE10",
///   "type": "percentage",
///   "value": 10,
///   "minOrderAmount": 200,
///   "maxDiscountAmount": 100,
///   "description": "10% off on orders above ₹200",
///   "expiryDate": "2024-12-31T23:59:59.000Z",
///   "isActive": true
/// }
/// ```