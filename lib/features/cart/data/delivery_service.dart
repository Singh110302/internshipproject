import 'models/cart_models.dart' as cart_models;
import '../../address/data/models/address_model.dart' as address_models;

class DeliveryInfo {
  final double charge;
  final bool isFree;
  final String description;
  final String estimatedDelivery;
  final double platformFee;
  
  const DeliveryInfo({
    required this.charge,
    required this.isFree,
    required this.description,
    required this.estimatedDelivery,
    required this.platformFee,
  });
}

class DeliveryService {
  // Delivery configuration - these could come from backend/config
  static const double _freeDeliveryThreshold = 500.0;
  static const double _standardDeliveryCharge = 40.0;
  static const double _expressDeliveryCharge = 80.0;
  static const double _platformFee = 10.0;
  
  // City-wise delivery charges (could be fetched from API)
  static const Map<String, double> _cityDeliveryRates = {
    'Mumbai': 30.0,
    'Delhi': 35.0,
    'Bangalore': 40.0,
    'Hyderabad': 40.0,
    'Chennai': 45.0,
    'Kolkata': 50.0,
    'Pune': 35.0,
    'Ahmedabad': 40.0,
    'Jaipur': 50.0,
    'Surat': 45.0,
  };
  
  // Weight-based charges (per kg)
  static const Map<String, double> _weightCharges = {
    'light': 0.0,    // 0-1kg
    'medium': 15.0,  // 1-5kg
    'heavy': 30.0,   // 5kg+
  };

  /// Calculate delivery information based on cart contents and address
  static DeliveryInfo calculateDelivery({
    required List<cart_models.CartItem> cartItems,
    required address_models.Address? deliveryAddress,
    bool expressDelivery = false,
  }) {
    if (cartItems.isEmpty) {
      return const DeliveryInfo(
        charge: 0.0,
        isFree: true,
        description: 'No items in cart',
        estimatedDelivery: '',
        platformFee: _platformFee,
      );
    }

    final subtotal = cartItems.fold(0.0, (sum, item) => 
        sum + (item.product.costPrice * item.quantity));
    
    // Calculate base delivery charge
    double baseCharge = expressDelivery ? _expressDeliveryCharge : _standardDeliveryCharge;
    
    // Apply city-specific rates if address is available
    if (deliveryAddress != null && deliveryAddress.city.isNotEmpty) {
      final cityRate = _getCityRate(deliveryAddress.city);
      if (cityRate > 0) {
        baseCharge = expressDelivery ? cityRate * 1.5 : cityRate;
      }
    }
    
    // Calculate weight-based charges
    final weightCharge = _calculateWeightCharge(cartItems);
    
    // Total delivery charge before discounts
    double totalCharge = baseCharge + weightCharge;
    
    // Apply free delivery threshold
    final isFreeDelivery = subtotal >= _freeDeliveryThreshold;
    if (isFreeDelivery) {
      totalCharge = 0.0;
    }
    
    // Generate description and estimated delivery
    final description = _generateDeliveryDescription(
      subtotal: subtotal,
      isFree: isFreeDelivery,
      expressDelivery: expressDelivery,
      city: deliveryAddress?.city,
    );
    
    final estimatedDelivery = _generateEstimatedDelivery(
      expressDelivery: expressDelivery,
      city: deliveryAddress?.city,
    );
    
    return DeliveryInfo(
      charge: totalCharge,
      isFree: isFreeDelivery,
      description: description,
      estimatedDelivery: estimatedDelivery,
      platformFee: _platformFee,
    );
  }

  /// Get city-specific delivery rate
  static double _getCityRate(String city) {
    // Normalize city name (remove extra spaces, standardize case)
    final normalizedCity = city.trim().toLowerCase();
    
    // Check for exact matches first
    for (final entry in _cityDeliveryRates.entries) {
      if (entry.key.toLowerCase() == normalizedCity) {
        return entry.value;
      }
    }
    
    // Check for partial matches (in case city name has additional info)
    for (final entry in _cityDeliveryRates.entries) {
      if (normalizedCity.contains(entry.key.toLowerCase()) ||
          entry.key.toLowerCase().contains(normalizedCity)) {
        return entry.value;
      }
    }
    
    // Default rate for unlisted cities
    return _standardDeliveryCharge;
  }

  /// Calculate weight-based delivery charges
  static double _calculateWeightCharge(List<cart_models.CartItem> cartItems) {
    // Estimate total weight based on items (this is a simple estimation)
    // In a real app, each product would have a weight field
    final totalItems = cartItems.fold(0, (sum, item) => sum + item.quantity);
    
    // Simple weight estimation: assume each item weighs ~0.5kg on average
    final estimatedWeight = totalItems * 0.5;
    
    if (estimatedWeight <= 1.0) {
      return _weightCharges['light'] ?? 0.0;
    } else if (estimatedWeight <= 5.0) {
      return _weightCharges['medium'] ?? 0.0;
    } else {
      return _weightCharges['heavy'] ?? 0.0;
    }
  }

  /// Generate delivery description text
  static String _generateDeliveryDescription({
    required double subtotal,
    required bool isFree,
    required bool expressDelivery,
    String? city,
  }) {
    if (isFree) {
      return 'FREE delivery on orders above ₹${_freeDeliveryThreshold.toInt()}';
    }
    
    final deliveryType = expressDelivery ? 'Express' : 'Standard';
    final cityInfo = city != null && city.isNotEmpty ? ' to $city' : '';
    
    final amountNeeded = _freeDeliveryThreshold - subtotal;
    if (amountNeeded > 0 && amountNeeded <= 200) {
      return '$deliveryType delivery$cityInfo. Add ₹${amountNeeded.toInt()} more for FREE delivery';
    }
    
    return '$deliveryType delivery$cityInfo';
  }

  /// Generate estimated delivery time
  static String _generateEstimatedDelivery({
    required bool expressDelivery,
    String? city,
  }) {
    final now = DateTime.now();
    
    if (expressDelivery) {
      // Express delivery: same day or next day
      if (now.hour < 12) {
        return 'Today by ${now.hour < 10 ? "6 PM" : "9 PM"}';
      } else {
        final tomorrow = now.add(const Duration(days: 1));
        return 'Tomorrow by 12 PM';
      }
    } else {
      // Standard delivery: 2-4 days based on city
      int deliveryDays = 3; // Default
      
      if (city != null) {
        final normalizedCity = city.toLowerCase();
        if (['mumbai', 'delhi', 'bangalore', 'pune'].any((metro) => 
            normalizedCity.contains(metro))) {
          deliveryDays = 2;
        } else if (['kolkata', 'jaipur', 'surat'].any((tier2) => 
            normalizedCity.contains(tier2))) {
          deliveryDays = 4;
        }
      }
      
      final deliveryDate = now.add(Duration(days: deliveryDays));
      final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      final dayName = dayNames[deliveryDate.weekday - 1];
      
      return '$dayName, ${deliveryDate.day}/${deliveryDate.month}';
    }
  }

  /// Check if express delivery is available for the given address
  static bool isExpressDeliveryAvailable(address_models.Address? address) {
    if (address == null || address.city.isEmpty) return false;
    
    final normalizedCity = address.city.toLowerCase();
    const expressCities = ['mumbai', 'delhi', 'bangalore', 'pune', 'hyderabad'];
    
    return expressCities.any((city) => normalizedCity.contains(city));
  }

  /// Get free delivery progress information
  static Map<String, dynamic> getFreeDeliveryProgress(double subtotal) {
    final remaining = _freeDeliveryThreshold - subtotal;
    final progress = (subtotal / _freeDeliveryThreshold).clamp(0.0, 1.0);
    
    return {
      'isEligible': subtotal >= _freeDeliveryThreshold,
      'remaining': remaining > 0 ? remaining : 0.0,
      'progress': progress,
      'threshold': _freeDeliveryThreshold,
    };
  }
}