import 'package:flutter_test/flutter_test.dart';
import '../lib/features/cart/data/delivery_service.dart';
import '../lib/features/cart/data/models/cart_models.dart';
import '../lib/features/address/data/models/address_model.dart' as address_models;

void main() {
  group('DeliveryService Tests', () {
    // Mock data for testing
    final mockProduct1 = Product(
      id: '1',
      brandName: 'Test Brand',
      productName: 'Test Product 1',
      category: 'Test',
      company: 'Test Company',
      mrp: 100.0,
      costPrice: 80.0,
      stock: 10,
      itemCode: 'TEST001',
      gst: 18,
      hsnCode: '1234',
      size: 'Medium',
      discount: '20%',
      packSize: '1 Unit',
      description: 'Test product',
      image: 'test.jpg',
      productStatus: 'active',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final mockProduct2 = Product(
      id: '2',
      brandName: 'Test Brand',
      productName: 'Test Product 2',
      category: 'Test',
      company: 'Test Company',
      mrp: 200.0,
      costPrice: 160.0,
      stock: 5,
      itemCode: 'TEST002',
      gst: 18,
      hsnCode: '5678',
      size: 'Large',
      discount: '20%',
      packSize: '1 Unit',
      description: 'Test product 2',
      image: 'test2.jpg',
      productStatus: 'active',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final mockAddress = address_models.Address(
      location: address_models.Location.fromLatLng(lat: 19.0760, lng: 72.8777),
      id: 'addr1',
      user: 'user1',
      label: 'Home',
      street: 'Test Street',
      city: 'Mumbai',
      state: 'Maharashtra',
      country: 'India',
      zip: '400001',
      isDefault: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    test('Should calculate free delivery for orders above ₹500', () {
      final cartItems = [
        CartItem(product: mockProduct1, quantity: 3, id: 'cart1'), // 240
        CartItem(product: mockProduct2, quantity: 2, id: 'cart2'), // 320
      ]; // Total: 560

      final deliveryInfo = DeliveryService.calculateDelivery(
        cartItems: cartItems,
        deliveryAddress: mockAddress,
      );

      expect(deliveryInfo.isFree, true);
      expect(deliveryInfo.charge, 0.0);
      expect(deliveryInfo.description, contains('FREE delivery'));
    });

    test('Should calculate delivery charge for orders below ₹500', () {
      final cartItems = [
        CartItem(product: mockProduct1, quantity: 2, id: 'cart1'), // 160
      ]; // Total: 160

      final deliveryInfo = DeliveryService.calculateDelivery(
        cartItems: cartItems,
        deliveryAddress: mockAddress,
      );

      expect(deliveryInfo.isFree, false);
      expect(deliveryInfo.charge, greaterThan(0));
      expect(deliveryInfo.description, contains('delivery'));
    });

    test('Should use city-specific rates', () {
      final cartItems = [
        CartItem(product: mockProduct1, quantity: 1, id: 'cart1'), // 80
      ];

      // Test Mumbai rate
      final mumbaiAddress = address_models.Address(
        location: address_models.Location.fromLatLng(lat: 19.0760, lng: 72.8777),
        id: 'addr1',
        user: 'user1',
        label: 'Home',
        street: 'Test Street',
        city: 'Mumbai',
        state: 'Maharashtra',
        country: 'India',
        zip: '400001',
        isDefault: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final mumbaiDelivery = DeliveryService.calculateDelivery(
        cartItems: cartItems,
        deliveryAddress: mumbaiAddress,
      );

      // Test Delhi rate
      final delhiAddress = mumbaiAddress.copyWith(city: 'Delhi');
      final delhiDelivery = DeliveryService.calculateDelivery(
        cartItems: cartItems,
        deliveryAddress: delhiAddress,
      );

      // Both should have delivery charges but may differ
      expect(mumbaiDelivery.charge, greaterThan(0));
      expect(delhiDelivery.charge, greaterThan(0));
    });

    test('Should calculate express delivery correctly', () {
      final cartItems = [
        CartItem(product: mockProduct1, quantity: 1, id: 'cart1'), // 80
      ];

      final standardDelivery = DeliveryService.calculateDelivery(
        cartItems: cartItems,
        deliveryAddress: mockAddress,
        expressDelivery: false,
      );

      final expressDelivery = DeliveryService.calculateDelivery(
        cartItems: cartItems,
        deliveryAddress: mockAddress,
        expressDelivery: true,
      );

      expect(expressDelivery.charge, greaterThan(standardDelivery.charge));
    });

    test('Should provide free delivery progress correctly', () {
      final progress400 = DeliveryService.getFreeDeliveryProgress(400.0);
      final progress600 = DeliveryService.getFreeDeliveryProgress(600.0);

      expect(progress400['isEligible'], false);
      expect(progress400['remaining'], 100.0);
      expect(progress400['progress'], 0.8);

      expect(progress600['isEligible'], true);
      expect(progress600['remaining'], 0.0);
      expect(progress600['progress'], 1.0);
    });

    test('Should check express delivery availability', () {
      final mumbaiAddress = mockAddress;
      final tierTwoAddress = mockAddress.copyWith(city: 'Jaipur');
      final unknownAddress = mockAddress.copyWith(city: 'Unknown City');

      expect(DeliveryService.isExpressDeliveryAvailable(mumbaiAddress), true);
      expect(DeliveryService.isExpressDeliveryAvailable(tierTwoAddress), false);
      expect(DeliveryService.isExpressDeliveryAvailable(unknownAddress), false);
      expect(DeliveryService.isExpressDeliveryAvailable(null), false);
    });

    test('Should handle empty cart gracefully', () {
      final deliveryInfo = DeliveryService.calculateDelivery(
        cartItems: [],
        deliveryAddress: mockAddress,
      );

      expect(deliveryInfo.charge, 0.0);
      expect(deliveryInfo.isFree, true);
      expect(deliveryInfo.description, 'No items in cart');
    });
  });
}

// Extension to add copyWith method for testing
extension AddressCopyWith on address_models.Address {
  address_models.Address copyWith({
    address_models.Location? location,
    String? id,
    String? user,
    String? label,
    String? street,
    String? city,
    String? state,
    String? country,
    String? zip,
    bool? isDefault,
    DateTime? deletedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return address_models.Address(
      location: location ?? this.location,
      id: id ?? this.id,
      user: user ?? this.user,
      label: label ?? this.label,
      street: street ?? this.street,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      zip: zip ?? this.zip,
      isDefault: isDefault ?? this.isDefault,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}