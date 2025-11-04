import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/state/app_state.dart';
import '../features/order/presentation/order_success_screen.dart';
import '../features/order/data/providers/order_service.dart';
import '../features/cart/data/cart_service.dart';

const Color _primaryDark = Color(0xFF1A5A0A);

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Payment',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Payment Method',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),

                // List of Payment Options
                _buildPaymentOption('Google Pay', 'assets/icons/gpay_logo.png'),
                _buildPaymentOption('Paytm', 'assets/icons/paytm_logo.png'),
                _buildPaymentOption('Credit/Debit Card', 'assets/icons/mastercard_logo.png'),
                _buildPaymentOption('PayPal', 'assets/icons/paypal_logo.png'),
                _buildPaymentOption('UPI ID', Icons.account_balance_wallet_outlined,),
                _buildPaymentOption('Cash on delivery', Icons.money),

                const SizedBox(height: 100), // Space for bottom button
              ],
            ),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20.0, left: 20, right: 20),
                child: ElevatedButton(
                onPressed: () async {
                  final appState = Provider.of<AppState>(
                    context,
                    listen: false,
                  );
                  final cartService = Provider.of<CartService>(context, listen: false);

                  if (cartService.items.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Add items to cart before placing an order.',
                          style: GoogleFonts.poppins(),
                        ),
                      ),
                    );
                    return;
                  }

                  // Check if address is selected
                  if (cartService.selectedAddress == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Please select a delivery address.',
                          style: GoogleFonts.poppins(),
                        ),
                      ),
                    );
                    return;
                  }
                  String? token;
                  try {
                    final prefs = await SharedPreferences.getInstance();
                    token = prefs.getString('auth_token');
                  } catch (_) {}


                  try {
                    final orderService = Provider.of<OrderService>(context, listen: false);
                    
                    final createdOrder = await orderService.createOrder(
                      address: cartService.selectedAddress!,
                      token: token,
                    );

                    await cartService.clearCart();
                    

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Order placed successfully!',
                            style: GoogleFonts.poppins(),
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                      
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => OrderSuccessScreen(),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Error placing order: ${e.toString()}',
                            style: GoogleFonts.poppins(),
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                    return;
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryDark,
                  padding: const EdgeInsets.symmetric(vertical: 18.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  minimumSize: Size(MediaQuery.of(context).size.width, 50),
                ),
                child: Text(
                  'Place Order',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(String title, dynamic asset) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: asset is String
            ? Image.asset(asset, height: 30)
            : Icon(asset, color: _primaryDark),
        title: Text(
          title,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () {
        },
      ),
    );
  }
}
