import 'package:flutter/material.dart';
import '../data/models/order_model.dart';

/// Example usage of the Enhanced Order Tracking Screen
/// 
/// This demonstrates how the updated order tracking screen now displays:
/// - Actual product photos from API or intelligent fallback images
/// - Real order tracking data from the tracking API
/// - Dynamic timeline based on actual order status
/// - Enhanced product details with categories and descriptions
class OrderTrackingExampleData {
  
  /// Example: Sample order tracking response data
  /// This shows the expected structure from the API
  static Map<String, dynamic> get sampleTrackingApiResponse => {
    'status': true,
    'data': {
      'orderId': '69144e371988f35d4e8bd1fb',
      'orderNumber': '4E8BD1FB',
      'currentStatus': 'Shipped',
      'paymentStatus': 'completed',
      'paymentMethod': 'razorpay',
      'timeline': [
        {
          'status': 'Pending',
          'message': 'Order placed and awaiting confirmation',
          'timestamp': '2025-11-12T09:07:03.409Z',
          'isCompleted': true
        },
        {
          'status': 'Confirmed',
          'message': 'Order confirmed and being prepared',
          'timestamp': '2025-11-12T11:30:00.000Z',
          'isCompleted': true
        },
        {
          'status': 'Packed',
          'message': 'Order packed and ready for shipment',
          'timestamp': '2025-11-12T14:15:00.000Z',
          'isCompleted': true
        },
        {
          'status': 'Shipped',
          'message': 'Order shipped and on the way',
          'timestamp': '2025-11-13T08:00:00.000Z',
          'isCompleted': false
        }
      ],
      'estimatedDelivery': '2025-11-19T09:07:03.411Z',
      'trackingNumber': 'TR123456789',
      'carrier': 'BlueDart Express',
      'address': {
        'addressId': '69086dc5e9f68740ed52efc4',
        'street': 'Lohia Enclave',
        'city': 'greater noida',
        'state': 'uttar pradesh',
        'zip': '201310',
        'country': 'India'
      },
      'items': [
        {
          'productName': 'Blue Sapphire Stone Premium Quality',
          'quantity': 1,
          'price': 125.50,
          'productImage': 'https://example.com/images/blue-sapphire.jpg',
          'productDescription': 'Premium quality blue sapphire stone with excellent clarity',
          'category': 'gemstones'
        },
        {
          'productName': 'A2 size notebook 300 pages',
          'quantity': 2,
          'price': 61.9,
          'productImage': null, // Will use fallback local image
          'productDescription': 'High quality A2 size notebook with 300 pages',
          'category': 'stationery'
        },
        {
          'productName': 'Golden Ring with Emerald',
          'quantity': 1,
          'price': 450.75,
          'productImage': 'https://example.com/images/golden-emerald-ring.jpg',
          'productDescription': 'Elegant golden ring with natural emerald stone',
          'category': 'jewelry'
        }
      ],
      'totalPrice': 699.65,
      'orderDate': '2025-11-12T09:07:03.411Z',
      'lastUpdated': '2025-11-13T08:00:00.000Z'
    },
    'message': 'Order tracking details retrieved successfully'
  };

  /// Example: How to create OrderTrackingResponse from API data
  static OrderTrackingResponse get sampleTrackingResponse {
    return OrderTrackingResponse.fromJson(sampleTrackingApiResponse);
  }

  /// Example: Enhanced Product Image Handling
  static void demonstrateImageHandling() {
    print('🖼️ Enhanced Product Image Handling:');
    print('');
    
    print('1. Network Images (from API):');
    print('   • If productImage URL is provided, display using CachedNetworkImage');
    print('   • Shows loading placeholder while image loads');
    print('   • Falls back to local image if network image fails');
    print('');
    
    print('2. Intelligent Fallback Images:');
    print('   • First attempts to match by product category');
    print('   • Then matches by first word of product name');
    print('   • Uses specific gemstone images for different colors:');
    print('     - Blue Sapphire → assets/gems/gem1.png (blue)');
    print('     - Emerald → assets/gems/gem2.png (green)');
    print('     - Ruby → assets/gems/gem3.png (red)');
    print('     - Amethyst → assets/gems/gem4.png (purple)');
    print('   • Books/notebooks → assets/books.png');
    print('   • Default fallback → assets/gemstones.png');
    print('');
    
    print('3. Error Handling:');
    print('   • If all images fail, shows generic shopping bag icon');
    print('   • Graceful degradation ensures UI never breaks');
  }

  /// Example: Real-time Order Status Updates
  static void demonstrateStatusTracking() {
    print('📋 Real-time Order Status Tracking:');
    print('');
    
    final trackingData = sampleTrackingResponse.data;
    
    print('Order Information:');
    print('  Order Number: ${trackingData.orderNumber}');
    print('  Current Status: ${trackingData.currentStatus}');
    print('  Payment Status: ${trackingData.paymentStatus}');
    print('  Total Items: ${trackingData.totalItemCount}');
    print('  Total Price: ₹${trackingData.totalPrice}');
    print('');
    
    print('Timeline Progress:');
    for (int i = 0; i < trackingData.timeline.length; i++) {
      final step = trackingData.timeline[i];
      final icon = step.isCompleted ? '✅' : '🔄';
      final currentIndicator = step.status == trackingData.currentStatus ? ' ← Current' : '';
      print('  $icon ${step.status}: ${step.message}$currentIndicator');
      print('     Time: ${_formatDateTime(step.timestamp)}');
    }
    print('');
    
    if (trackingData.estimatedDelivery != null) {
      print('📅 Estimated Delivery: ${_formatDateTime(trackingData.estimatedDelivery!)}');
    }
    
    if (trackingData.hasTrackingNumber) {
      print('📦 Tracking Number: ${trackingData.trackingNumber}');
      print('🚚 Carrier: ${trackingData.carrier}');
    }
  }

  /// Example: Product Details Display
  static void demonstrateProductDetails() {
    print('🛍️ Enhanced Product Details Display:');
    print('');
    
    final trackingData = sampleTrackingResponse.data;
    
    for (int i = 0; i < trackingData.items.length; i++) {
      final item = trackingData.items[i];
      print('Product ${i + 1}:');
      print('  Name: ${item.productName}');
      print('  Category: ${item.category ?? 'Not specified'}');
      print('  Description: ${item.productDescription ?? 'No description'}');
      print('  Quantity: ${item.quantity}');
      print('  Unit Price: ₹${item.price}');
      print('  Total: ₹${item.totalPrice}');
      print('  Image: ${item.productImage ?? 'Using fallback image'}');
      print('');
    }
  }

  /// Example: API Integration Flow
  static void demonstrateApiIntegration() {
    print('🔗 API Integration Flow:');
    print('');
    
    print('1. Screen Initialization:');
    print('   • OrderTrackingScreen receives orderId parameter');
    print('   • Calls orderService.getOrderTracking(orderId: orderId)');
    print('   • Shows loading indicator while fetching data');
    print('');
    
    print('2. API Call:');
    print('   • GET /api/orders/tracking/{orderId}');
    print('   • Returns complete tracking data with timeline and items');
    print('   • Includes product images, descriptions, and categories');
    print('');
    
    print('3. Data Processing:');
    print('   • Parses JSON response into OrderTrackingResponse model');
    print('   • Extracts timeline, items, and delivery information');
    print('   • Builds dynamic UI based on actual order status');
    print('');
    
    print('4. UI Updates:');
    print('   • Displays actual product photos or intelligent fallbacks');
    print('   • Shows real timeline with completion status');
    print('   • Updates delivery estimates from API data');
    print('   • Handles error states gracefully');
  }

  /// Example: Error Handling
  static void demonstrateErrorHandling() {
    print('⚠️ Error Handling Scenarios:');
    print('');
    
    print('1. Network Errors:');
    print('   • Shows retry button if API call fails');
    print('   • Displays user-friendly error messages');
    print('   • Maintains app stability during network issues');
    print('');
    
    print('2. Image Loading Errors:');
    print('   • Network images fallback to local assets');
    print('   • Local assets fallback to generic icons');
    print('   • No broken image displays in UI');
    print('');
    
    print('3. Data Validation:');
    print('   • Handles missing or null data gracefully');
    print('   • Shows "TBD" for missing delivery dates');
    print('   • Displays appropriate messages for empty states');
    print('');
    
    print('4. Performance Optimization:');
    print('   • Uses CachedNetworkImage for efficient image loading');
    print('   • Caches network images for offline viewing');
    print('   • Lazy loads images as needed');
  }

  /// Example: UI Enhancement Features
  static void demonstrateUIEnhancements() {
    print('🎨 UI Enhancement Features:');
    print('');
    
    print('1. Product Image Display:');
    print('   • 60x80px image containers with rounded borders');
    print('   • Proper aspect ratio maintenance');
    print('   • Loading indicators and error fallbacks');
    print('   • Category-specific image selection');
    print('');
    
    print('2. Timeline Visualization:');
    print('   • Dynamic timeline based on API data');
    print('   • Completed steps shown with checkmarks');
    print('   • Current step highlighted with glow effect');
    print('   • Connecting lines show progress flow');
    print('');
    
    print('3. Product Details Cards:');
    print('   • Enhanced product information display');
    print('   • Rating system (4.7★ sample)');
    print('   • Order ID and status information');
    print('   • Cancel button for order management');
    print('');
    
    print('4. Responsive Design:');
    print('   • Adapts to different screen sizes');
    print('   • Maintains visual hierarchy');
    print('   • Consistent spacing and typography');
  }

  static String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}

/// Usage example for the enhanced order tracking screen
void main() {
  print('🚀 Enhanced Order Tracking Screen Examples\n');
  
  // Demonstrate all the new features
  OrderTrackingExampleData.demonstrateImageHandling();
  print('${'=' * 60}\n');
  
  OrderTrackingExampleData.demonstrateStatusTracking();
  print('${'=' * 60}\n');
  
  OrderTrackingExampleData.demonstrateProductDetails();
  print('${'=' * 60}\n');
  
  OrderTrackingExampleData.demonstrateApiIntegration();
  print('${'=' * 60}\n');
  
  OrderTrackingExampleData.demonstrateErrorHandling();
  print('${'=' * 60}\n');
  
  OrderTrackingExampleData.demonstrateUIEnhancements();
  
  print('\n✨ Enhanced order tracking is now ready with actual product photos and real-time data!');
}