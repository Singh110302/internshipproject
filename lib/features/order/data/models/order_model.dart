import 'package:flutter/foundation.dart';

@immutable
class OrderAddress {
  final String addressId;
  final String street;
  final String city;
  final String state;
  final String zip;
  final String country;

  const OrderAddress({
    required this.addressId,
    required this.street,
    required this.city,
    required this.state,
    required this.zip,
    required this.country,
  });

  factory OrderAddress.fromJson(Map<String, dynamic> json) {
    return OrderAddress(
      addressId: json['addressId'] as String,
      street: json['street'] as String,
      city: json['city'] as String,
      state: json['state'] as String,
      zip: json['zip'] as String,
      country: json['country'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'addressId': addressId,
        'street': street,
        'city': city,
        'state': state,
        'zip': zip,
        'country': country,
      };
}

@immutable
class OrderItem {
  final String id;
  final String productId;
  final String productName;
  final int quantity;
  final double price;

  const OrderItem({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['_id'] as String,
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      quantity: json['quantity'] as int,
      price: (json['price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'productId': productId,
        'productName': productName,
        'quantity': quantity,
        'price': price,
      };
}

@immutable
class Order {
  final String id;
  final String userId;
  final OrderAddress address;
  final List<OrderItem> items;
  final double totalPrice;
  final double discount;
  final double tax;
  final String status; // Pending, Confirmed, Shipped, Delivered, Cancelled
  final DateTime createdAt;
  final DateTime updatedAt;

  const Order({
    required this.id,
    required this.userId,
    required this.address,
    required this.items,
    required this.totalPrice,
    required this.discount,
    required this.tax,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['_id'] as String,
      userId: json['user'] as String,
      address: OrderAddress.fromJson(json['address'] as Map<String, dynamic>),
      items: (json['items'] as List)
          .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalPrice: (json['totalPrice'] as num).toDouble(),
      discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
      tax: (json['tax'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'user': userId,
        'address': address.toJson(),
        'items': items.map((item) => item.toJson()).toList(),
        'totalPrice': totalPrice,
        'discount': discount,
        'tax': tax,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  // Helper getters
  bool get isPending => status == 'Pending';
  bool get isConfirmed => status == 'Confirmed';
  bool get isShipped => status == 'Shipped';
  bool get isDelivered => status == 'Delivered';
  bool get isCancelled => status == 'Cancelled';

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  double get finalPrice => totalPrice + tax - discount;
}
