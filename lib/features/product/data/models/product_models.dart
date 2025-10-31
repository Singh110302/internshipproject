import 'package:flutter/foundation.dart';

@immutable
class Category {
  final String id;
  final String name;

  const Category({
    required this.id,
    required this.name,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['_id'] as String,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'name': name,
      };
}

@immutable
class Product {
  final String id;
  final String brandName;
  final String productName;
  final Category? category; // Made nullable
  final double mrp;
  final int stock;
  final String discount;
  final String description;
  final String image;

  const Product({
    required this.id,
    required this.brandName,
    required this.productName,
    this.category, // Made nullable
    required this.mrp,
    required this.stock,
    required this.discount,
    required this.description,
    required this.image,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'] as String,
      brandName: json['brandName'] as String,
      productName: json['productName'] as String,
      category: json['category'] != null 
          ? Category.fromJson(json['category'] as Map<String, dynamic>)
          : null, // Handle null category
      mrp: (json['mrp'] as num).toDouble(),
      stock: json['stock'] as int,
      discount: json['discount'] as String,
      description: json['description'] as String,
      image: json['image'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'brandName': brandName,
        'productName': productName,
        'category': category?.toJson(), // Handle null category
        'mrp': mrp,
        'stock': stock,
        'discount': discount,
        'description': description,
        'image': image,
      };
}

@immutable
class PaginatedResponse<T> {
  final List<T> rows;
  final int count;
  final int currentPage;
  final int totalPages;

  const PaginatedResponse({
    required this.rows,
    required this.count,
    required this.currentPage,
    required this.totalPages,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final rows = (json['rows'] as List)
        .map((item) => fromJson(item as Map<String, dynamic>))
        .toList();

    return PaginatedResponse(
      rows: rows,
      count: json['count'] as int,
      currentPage: json['currentPage'] as int,
      totalPages: json['totalPages'] as int,
    );
  }

  Map<String, dynamic> toJson(Map<String, dynamic> Function(T) toJson) => {
        'rows': rows.map(toJson).toList(),
        'count': count,
        'currentPage': currentPage,
        'totalPages': totalPages,
      };
}