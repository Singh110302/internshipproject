import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_state.dart';
import 'order_success_screen.dart';

const Color _primaryGreen = Color(0xFF0B5B29);
const Color _mutedText = Color(0xFF6B7280);

class WalletPaymentScreen extends StatelessWidget {
  const WalletPaymentScreen({
    super.key,
    required this.amountToPay,
  });

  final double amountToPay;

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
                      color: Colors.black.withOpacity(0.08),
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
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF7EE),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/icons/wallet_icon.png',
                          width: 40,
                          height: 40,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current Balance',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: _mutedText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '₹${_formatAmount(balance)}',
                            style: GoogleFonts.poppins(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: _primaryGreen,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Current Coins',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: _mutedText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$coins Coins',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: _primaryGreen,
                            ),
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
              const Spacer(),
              ElevatedButton(
                onPressed: canPay
                    ? () => _handlePayment(context, amountToPay)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryGreen,
                  disabledBackgroundColor: _primaryGreen.withOpacity(0.4),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  'Pay ₹${_formatAmount(amountToPay)}',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handlePayment(BuildContext context, double amount) {
    final appState = Provider.of<AppState>(context, listen: false);
    if (appState.walletBalance < amount) {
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

    final order = appState.placeOrder();
    if (order == null) {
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

    if (amount > 0) {
      appState.addWalletDebit(
        amount: amount,
        title: 'Order Payment',
      );
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => OrderSuccessScreen(order: order),
      ),
    );
  }
}
