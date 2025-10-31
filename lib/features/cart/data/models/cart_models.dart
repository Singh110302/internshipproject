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
    // Get the image URL and validate it
    String imageUrl = json['image'] as String? ?? '';
    
    // Check if the image URL is valid (not empty and not an example URL)
    final bool isValidUrl = imageUrl.isNotEmpty && 
                           !imageUrl.contains('example.com') &&
                           Uri.tryParse(imageUrl) != null;
    
    // Use safe asset path if URL is invalid
    if (!isValidUrl) {
      imageUrl = 'assets/notebook.png';
    }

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
      image: imageUrl, // Use validated/safe image URL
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
    try {
      // Handle both cases: product as full object or just ID
      Product parsedProduct;
      final productData = json['product'];
      
      if (productData is Map<String, dynamic>) {
        // Full product object
        parsedProduct = Product.fromJson(productData);
      } else if (productData is String) {
        // Product is just an ID - create a minimal Product object
        // This happens when selecting address (backend returns simplified data)
        parsedProduct = Product(
          id: productData,
          brandName: '',
          productName: 'Loading...',
          category: '',
          company: '',
          mrp: 0,
          costPrice: 0,
          stock: 0,
          itemCode: '',
          gst: 0,
          hsnCode: '',
          size: '',
          discount: '',
          packSize: '',
          description: '',
          image: '',
          productStatus: '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      } else {
        throw Exception('Invalid product data type: ${productData.runtimeType}');
      }
      
      return CartItem(
        product: parsedProduct,
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        id: json['_id']?.toString() ?? '',
      );
    } catch (e) {
      print('Error parsing CartItem from JSON: $e');
      print('JSON data: $json');
      rethrow;
    }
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
    try {
      return Address(
        location: json['location'] != null && json['location'] is Map
            ? Map<String, dynamic>.from(json['location'] as Map)
            : {},
        id: json['_id']?.toString() ?? '',
        user: json['user']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
        street: json['street']?.toString() ?? '',
        city: json['city']?.toString() ?? '',
        state: json['state']?.toString() ?? '',
        country: json['country']?.toString() ?? '',
        zip: json['zip']?.toString() ?? '',
        isDefault: json['isDefault'] == true,
        deletedAt: json['deletedAt'] != null 
            ? DateTime.tryParse(json['deletedAt'].toString())
            : null,
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
            : DateTime.now(),
        updatedAt: json['updatedAt'] != null
            ? DateTime.tryParse(json['updatedAt'].toString()) ?? DateTime.now()
            : DateTime.now(),
      );
    } catch (e) {
      print('Error parsing Address from JSON: $e');
      print('JSON data: $json');
      rethrow;
    }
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
    try {
      // Parse items list safely
      final itemsList = json['items'];
      List<CartItem> parsedItems = [];
      
      if (itemsList != null && itemsList is List) {
        parsedItems = itemsList
            .map((item) {
              if (item is Map<String, dynamic>) {
                return CartItem.fromJson(item);
              }
              return null;
            })
            .whereType<CartItem>()
            .toList();
      }

      // Handle selectedAddress being either String (ID) or full object
      Address? parsedAddress;
      final addressData = json['selectedAddress'];
      
      if (addressData != null) {
        if (addressData is Map<String, dynamic>) {
          // Full address object
          parsedAddress = Address.fromJson(addressData);
        } else if (addressData is String) {
          // Address is just an ID - create minimal Address object
          parsedAddress = Address(
            location: {},
            id: addressData,
            user: json['user']?.toString() ?? '',
            label: 'Selected Address',
            street: '',
            city: '',
            state: '',
            country: '',
            zip: '',
            isDefault: false,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
        }
      }

      return Cart(
        id: json['_id']?.toString() ?? '',
        user: json['user']?.toString() ?? '',
        items: parsedItems,
        selectedAddress: parsedAddress,
        createdAt: json['createdAt'] != null 
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : DateTime.now(),
      );
    } catch (e) {
      // Log the error for debugging
      print('Error parsing Cart from JSON: $e');
      print('JSON data: $json');
      rethrow;
    }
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