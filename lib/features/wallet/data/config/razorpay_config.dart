class RazorpayConfig {
  // Razorpay Test Keys - Replace with your actual keys
  static const String keyId = 'rzp_test_1DP5mmOlF5G5ag'; // Your test key ID
  static const String keySecret = 'YOUR_KEY_SECRET'; // Your test key secret
  
  // Production Keys - Uncomment and use for production
  // static const String keyId = 'rzp_live_XXXXXXXXXXXXXXX'; // Your live key ID
  // static const String keySecret = 'YOUR_LIVE_KEY_SECRET'; // Your live key secret
  
  // App Configuration
  static const String appName = 'Prontow';
  static const String currency = 'INR';
  static const String primaryColor = '#0B5B29';
  
  // Payment Methods Configuration
  static const Map<String, bool> paymentMethods = {
    'netbanking': true,
    'card': true,
    'upi': true,
    'wallet': true,
    'emi': false,
    'paylater': false,
  };
  
  // Minimum and Maximum amounts
  static const double minAmount = 1.0;
  static const double maxAmount = 200000.0;
  
  // Timeout configurations (in seconds)
  static const int paymentTimeout = 300; // 5 minutes
  static const int orderTimeout = 180; // 3 minutes
}