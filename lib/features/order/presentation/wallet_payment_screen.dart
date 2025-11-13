import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../../core/state/app_state.dart';
import '../../cart/data/cart_service.dart';
import '../../wallet/data/providers/wallet_service.dart';
import '../../address/data/models/address_model.dart';
import '../data/providers/order_service.dart';
import '../data/models/order_model.dart' as OrderModel;
import 'order_success_screen.dart';

const Color _primaryGreen = Color(0xFF0B5B29);
const Color _mutedText = Color(0xFF6B7280);

class WalletPaymentScreen extends StatefulWidget {
  const WalletPaymentScreen({
    super.key, 
    required this.amountToPay,
    this.selectedAddress,
  });

  final double amountToPay;
  final Address? selectedAddress;

  @override
  State<WalletPaymentScreen> createState() => _WalletPaymentScreenState();
}

class _WalletPaymentScreenState extends State<WalletPaymentScreen> {
  late Razorpay _razorpay;
  OrderModel.Order? _currentOrder;
  bool _isProcessingOrder = false;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    super.dispose();
    _razorpay.clear();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    print('Payment Success: ${response.paymentId}');
    
    // Clear cart after successful payment
    final cartService = context.read<CartService>();
    await cartService.clearCart();
    
    // Payment successful, navigate to success screen
    if (mounted && _currentOrder != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(order: _currentOrder!),
        ),
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Payment successful! Order placed.',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    print('Payment Error: ${response.code} - ${response.message}');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Payment failed: ${response.message}',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    print('External Wallet: ${response.walletName}');
  }

  String _formatAmount(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final bool hasDueAmount = widget.amountToPay > 0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: Colors.black87,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Wallet',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/icons/wallet_new.png',
                          width: 110,
                          height: 110,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(width: 40),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current Shopping Coins',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                'assets/icons/prontow_coin.png',
                                height: 22,
                                width: 22,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _formatAmount(widget.amountToPay),
                                style: GoogleFonts.poppins(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                  color: _primaryGreen,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Amount to Pay',
                            style: GoogleFonts.roboto(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Payment via Razorpay',
                            style: GoogleFonts.roboto(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: _mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              if (!hasDueAmount)
                Text(
                  'No payment required. Tap to confirm your order.',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _mutedText,
                  ),
                ),
              if (hasDueAmount)
                Text(
                  'Proceed with Razorpay payment to complete your order.',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _mutedText,
                  ),
                ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isProcessingOrder 
                    ? null 
                    : () => _initiatePayment(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryGreen,
                  disabledBackgroundColor: _primaryGreen.withOpacity(0.4),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: const StadiumBorder(),
                ),
                child: _isProcessingOrder
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Pay ₹',
                            style: GoogleFonts.roboto(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            _formatAmount(widget.amountToPay),
                            style: GoogleFonts.roboto(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _initiatePayment(BuildContext context) async {
    final cartService = context.read<CartService>();
    final orderService = context.read<OrderService>();

    // Check if cart has items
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
    print('[RazorpayPayment] Checking selected address...');
    final addressToUse = widget.selectedAddress;
    print('[RazorpayPayment] addressToUse: $addressToUse');
    if (addressToUse == null) {
      print('[RazorpayPayment] No address selected - showing error');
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
    print('[RazorpayPayment] Address selected: ${addressToUse.label}');

    setState(() {
      _isProcessingOrder = true;
    });

    try {
      // Get auth token
      String? token;
      try {
        final prefs = await SharedPreferences.getInstance();
        token = prefs.getString('auth_token');
      } catch (_) {}

      // Create order via OrderService (which now returns OrderCreationResponse)
      final response = await orderService.createOrder(
        address: addressToUse,
        token: token,
      );

      _currentOrder = response.order;
      
      // If there's Razorpay data, start Razorpay payment
      if (response.razorpayData != null && widget.amountToPay > 0) {
        final razorpayData = response.razorpayData!;
        
        var options = {
          'key': razorpayData.key,
          'amount': razorpayData.amount, // Amount in paise
          'name': 'Prontow',
          'description': 'Payment for Order #${response.order.id}',
          'order_id': razorpayData.razorpayOrderId,
          'prefill': {
            'contact': '', // You can add user phone
            'email': ''    // You can add user email
          }
        };
        
        print('[RazorpayPayment] Starting Razorpay with options: $options');
        _razorpay.open(options);
      } else {
        // No payment needed or no Razorpay data, clear cart and go to success
        await cartService.clearCart();
        
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => OrderSuccessScreen(order: response.order),
            ),
          );
        }
      }
    } catch (e) {
      print('[RazorpayPayment] Error creating order: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error creating order: ${e.toString()}',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingOrder = false;
        });
      }
    }
  }
}
