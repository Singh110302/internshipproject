import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'dart:developer' as developer;
import '../config/razorpay_config.dart';

class RazorpayService {
  late Razorpay _razorpay;
  BuildContext? _context;
  Function(PaymentSuccessResponse)? _onSuccess;
  Function(PaymentFailureResponse)? _onError;
  Function(ExternalWalletResponse)? _onExternalWallet;

  // Razorpay configuration from config file
  static String get _keyId => RazorpayConfig.keyId;
  static String get _keySecret => RazorpayConfig.keySecret;

  void initialize({
    required BuildContext context,
    required Function(PaymentSuccessResponse) onSuccess,
    required Function(PaymentFailureResponse) onError,
    Function(ExternalWalletResponse)? onExternalWallet,
  }) {
    _context = context;
    _onSuccess = onSuccess;
    _onError = onError;
    _onExternalWallet = onExternalWallet;

    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void openPayment({
    required double amount,
    required String orderId,
    String? description,
    String? prefillContact,
    String? prefillEmail,
    String? prefillName,
  }) {
    var options = {
      'key': _keyId,
      'amount': (amount * 100).toInt(), // Amount in paise
      'name': RazorpayConfig.appName,
      'description': description ?? 'Wallet Top-up',
      'order_id': orderId, // Generate order_id using Orders API
      'prefill': {
        'contact': prefillContact ?? '',
        'email': prefillEmail ?? '',
        'name': prefillName ?? '',
      },
      'theme': {
        'color': RazorpayConfig.primaryColor,
      },
      'method': RazorpayConfig.paymentMethods,
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      developer.log('Razorpay Error: $e');
      _showErrorDialog('Failed to open payment gateway. Please try again.');
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    developer.log('Payment Success: ${response.paymentId}');
    _onSuccess?.call(response);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    developer.log('Payment Error: ${response.code} - ${response.message}');
    _onError?.call(response);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    developer.log('External Wallet: ${response.walletName}');
    _onExternalWallet?.call(response);
  }

  void _showErrorDialog(String message) {
    if (_context != null) {
      showDialog(
        context: _context!,
        builder: (context) => AlertDialog(
          title: const Text('Payment Error'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  void dispose() {
    _razorpay.clear();
  }

  // Method to create Razorpay order (you'll need to implement this on your backend)
  static Future<Map<String, dynamic>> createOrder({
    required double amount,
    required String currency,
    String? receipt,
  }) async {
    // This should call your backend API to create a Razorpay order
    // For now, returning a mock response
    return {
      'id': 'order_${DateTime.now().millisecondsSinceEpoch}',
      'entity': 'order',
      'amount': (amount * 100).toInt(),
      'currency': currency,
      'status': 'created',
    };
  }
}

// Extension to handle different payment methods
extension RazorpayMethods on RazorpayService {
  void openCardPayment({
    required double amount,
    required String orderId,
    String? description,
  }) {
    var options = {
      'key': RazorpayConfig.keyId,
      'amount': (amount * 100).toInt(),
      'name': RazorpayConfig.appName,
      'description': description ?? 'Card Payment',
      'order_id': orderId,
      'method': {'card': true},
      'theme': {'color': RazorpayConfig.primaryColor},
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      developer.log('Card Payment Error: $e');
    }
  }

  void openUPIPayment({
    required double amount,
    required String orderId,
    String? description,
  }) {
    var options = {
      'key': RazorpayConfig.keyId,
      'amount': (amount * 100).toInt(),
      'name': RazorpayConfig.appName,
      'description': description ?? 'UPI Payment',
      'order_id': orderId,
      'method': {'upi': true},
      'theme': {'color': RazorpayConfig.primaryColor},
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      developer.log('UPI Payment Error: $e');
    }
  }

  void openNetBankingPayment({
    required double amount,
    required String orderId,
    String? description,
  }) {
    var options = {
      'key': RazorpayConfig.keyId,
      'amount': (amount * 100).toInt(),
      'name': RazorpayConfig.appName,
      'description': description ?? 'Net Banking Payment',
      'order_id': orderId,
      'method': {'netbanking': true},
      'theme': {'color': RazorpayConfig.primaryColor},
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      developer.log('Net Banking Payment Error: $e');
    }
  }
}