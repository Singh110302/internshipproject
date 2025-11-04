import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/state/app_state.dart';
import '../../cart/data/cart_service.dart';
import '../../wallet/data/providers/wallet_service.dart';
import '../../address/data/models/address_model.dart';
import '../data/providers/order_service.dart';
import 'order_success_screen.dart';

const Color _primaryGreen = Color(0xFF0B5B29);
const Color _mutedText = Color(0xFF6B7280);

class WalletPaymentScreen extends StatelessWidget {
  const WalletPaymentScreen({
    super.key, 
    required this.amountToPay,
    this.selectedAddress,
  });

  final double amountToPay;
  final Address? selectedAddress;

  String _formatAmount(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final balance = appState.walletBalance;
    final coins = balance.round();
    final canPay = balance >= amountToPay;
    final bool hasDueAmount = amountToPay > 0;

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
                                _formatAmount(balance),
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
                            'Current Coins',
                            style: GoogleFonts.roboto(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                'assets/g_logo.png',
                                height: 20,
                                width: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '$coins',
                                style: GoogleFonts.roboto(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: _primaryGreen,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              if (!canPay)
                Text(
                  balance <= 0
                      ? 'Your wallet balance is zero. Please add funds.'
                      : 'Insufficient wallet balance for this order.',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.redAccent,
                  ),
                ),
              if (canPay && !hasDueAmount)
                Text(
                  'No payment required. Tap pay to confirm your order.',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _mutedText,
                  ),
                ),
              ElevatedButton(
                onPressed: canPay
                    ? () => _confirmPayment(context)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryGreen,
                  disabledBackgroundColor: _primaryGreen.withOpacity(0.4),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: const StadiumBorder(),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Pay ',
                      style: GoogleFonts.roboto(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Image.asset(
                      'assets/icons/prontow_coin.png',
                      height: 25,
                      width: 25,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatAmount(amountToPay),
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

  void _confirmPayment(BuildContext context) async {
    final appState = context.read<AppState>();
    final cartService = context.read<CartService>();
    final orderService = context.read<OrderService>();
    final walletService = context.read<WalletService>();
    final amount = amountToPay;

    if (amount > appState.walletBalance) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Insufficient wallet balance.',
            style: GoogleFonts.poppins(),
          ),
        ),
      );
      return;
    }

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
    print('[WalletPayment] Checking selected address...');
    final addressToUse = selectedAddress ;
    print('[WalletPayment] addressToUse: $addressToUse');
    print('[WalletPayment] cartService.selectedAddress: ${cartService.selectedAddress}');
    if (addressToUse == null) {
      print('[WalletPayment] No address selected - showing error');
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
    print('[WalletPayment] Address selected: ${addressToUse.label}');

    try {
      // Get auth token
      String? token;
      try {
        final prefs = await SharedPreferences.getInstance();
        token = prefs.getString('auth_token');
      } catch (_) {}

      // Create order via OrderService
      final createdOrder = await orderService.createOrder(
        address: addressToUse,
        token: token,
      );

      // Deduct money from wallet via API if amount > 0
      if (amount > 0) {
        final deductResult = await walletService.deductMoney(
          amount: amount,
          description: 'Payment for order #${createdOrder.id}',
          token: token,
        );
        
        // Update app state with new balance from API response
        appState.updateWalletBalance(deductResult['balance'] as double);
        
        print('Wallet deduction successful: ${deductResult['message']}');
        print('Transaction reference: ${deductResult['txnRef']}');
      }

      // Clear cart after successful order and payment
      await cartService.clearCart();

      // Show success and navigate
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Order placed and payment processed successfully!',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => OrderSuccessScreen(order: createdOrder),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error processing payment: ${e.toString()}',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
