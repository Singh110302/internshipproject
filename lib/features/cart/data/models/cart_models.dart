import 'package:flutter/foundation.dart';

@immutable
class Product {
  final String id;
  final String brandName;
  final String productName;
  final String category;
  final String company;
  final double mrp;
  final double costPrice;
  final int stock;
  final String itemCode;
  final int gst;
  final String hsnCode;
  final String size;
  final String discount;
  final String packSize;
  final String description;
  final String image;
  final String productStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Product({
    required this.id,
    required this.brandName,
    required this.productName,
    required this.category,
    required this.company,
    required this.mrp,
    required this.costPrice,
    required this.stock,
    required this.itemCode,
    required this.gst,
    required this.hsnCode,
    required this.size,
    required this.discount,
    required this.packSize,
    required this.description,
    required this.image,
    required this.productStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'] as String,
      brandName: json['brandName'] as String,
      productName: json['productName'] as String,
      category: json['category'] as String,
      company: json['company'] as String,
      mrp: (json['mrp'] as num).toDouble(),
      costPrice: (json['costPrice'] as num).toDouble(),
      stock: json['stock'] as int,
      itemCode: json['itemCode'] as String,
      gst: json['gst'] as int,
      hsnCode: json['hsnCode'] as String,
      size: json['size'] as String,
      discount: json['discount'] as String,
      packSize: json['packSize'] as String,
      description: json['description'] as String,
      image: json['image'] as String,
      productStatus: json['productStatus'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'brandName': brandName,
        'productName': productName,
        'category': category,
        'company': company,
        'mrp': mrp,
        'costPrice': costPrice,
        'stock': stock,
        'itemCode': itemCode,
        'gst': gst,
        'hsnCode': hsnCode,
        'size': size,
        'discount': discount,
        'packSize': packSize,
        'description': description,
        'image': image,
        'productStatus': productStatus,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };
}

@immutable
class CartItem {
  final Product product;
  final int quantity;
  final String id;

  const CartItem({
    required this.product,
    required this.quantity,
    required this.id,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      product: Product.fromJson(json['product'] as Map<String, dynamic>),
      quantity: json['quantity'] as int,
      id: json['_id'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'quantity': quantity,
        '_id': id,
      };
}

@immutable
class Address {
  final Map<String, dynamic> location;
  final String id;
  final String user;
  final String label;
  final String street;
  final String city;
  final String state;
  final String country;
  final String zip;
  final bool isDefault;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Address({
    required this.location,
    required this.id,
    required this.user,
    required this.label,
    required this.street,
    required this.city,
    required this.state,
    required this.country,
    required this.zip,
    required this.isDefault,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      location: Map<String, dynamic>.from(json['location'] as Map),
      id: json['_id'] as String,
      user: json['user'] as String,
      label: json['label'] as String,
      street: json['street'] as String,
      city: json['city'] as String,
      state: json['state'] as String,
      country: json['country'] as String,
      zip: json['zip'] as String,
      isDefault: json['isDefault'] as bool,
      deletedAt: json['deletedAt'] != null ? DateTime.parse(json['deletedAt'] as String) : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'location': location,
        '_id': id,
        'user': user,
        'label': label,
        'street': street,
        'city': city,
        'state': state,
        'country': country,
        'zip': zip,
        'isDefault': isDefault,
        'deletedAt': deletedAt?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };
}

@immutable
class Cart {
  final String id;
  final String user;
  final List<CartItem> items;
  final Address? selectedAddress;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Cart({
    required this.id,
    required this.user,
    required this.items,
    this.selectedAddress,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Cart.fromJson(Map<String, dynamic> json) {
    return Cart(
      id: json['_id'] as String,
      user: json['user'] as String,
      items: (json['items'] as List)
          .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      selectedAddress: json['selectedAddress'] != null
          ? Address.fromJson(json['selectedAddress'] as Map<String, dynamic>)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'user': user,
        'items': items.map((item) => item.toJson()).toList(),
        'selectedAddress': selectedAddress?.toJson(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };
}