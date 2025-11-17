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
class RazorpayOrderData {
  final String razorpayOrderId;
  final int amount; // Amount in paise (smallest currency unit)
  final String currency;
  final String key;

  const RazorpayOrderData({
    required this.razorpayOrderId,
    required this.amount,
    required this.currency,
    required this.key,
  });

  factory RazorpayOrderData.fromJson(Map<String, dynamic> json) {
    return RazorpayOrderData(
      razorpayOrderId: json['razorpayOrderId'] as String,
      amount: json['amount'] as int,
      currency: json['currency'] as String,
      key: json['key'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'razorpayOrderId': razorpayOrderId,
        'amount': amount,
        'currency': currency,
        'key': key,
      };
}

@immutable
class OrderCreationResponse {
  final Order order;
  final RazorpayOrderData? razorpayData;
  final String message;

  const OrderCreationResponse({
    required this.order,
    this.razorpayData,
    required this.message,
  });

  factory OrderCreationResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    
    return OrderCreationResponse(
      order: Order.fromJson(data['order'] as Map<String, dynamic>),
      razorpayData: data.containsKey('razorpayOrderId') 
          ? RazorpayOrderData.fromJson(data)
          : null,
      message: json['message'] as String,
    );
  }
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
  final String paymentMethod;
  final String paymentStatus;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final String? razorpaySignature;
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
    required this.paymentMethod,
    required this.paymentStatus,
    this.razorpayOrderId,
    this.razorpayPaymentId,
    this.razorpaySignature,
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
      paymentMethod: json['paymentMethod'] as String? ?? 'razorpay',
      paymentStatus: json['paymentStatus'] as String? ?? 'pending',
      razorpayOrderId: json['razorpayOrderId'] as String?,
      razorpayPaymentId: json['razorpayPaymentId'] as String?,
      razorpaySignature: json['razorpaySignature'] as String?,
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
        'paymentMethod': paymentMethod,
        'paymentStatus': paymentStatus,
        'razorpayOrderId': razorpayOrderId,
        'razorpayPaymentId': razorpayPaymentId,
        'razorpaySignature': razorpaySignature,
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

  // CopyWith method for updating order properties
  Order copyWith({
    String? id,
    String? userId,
    OrderAddress? address,
    List<OrderItem>? items,
    double? totalPrice,
    double? discount,
    double? tax,
    String? status,
    String? paymentMethod,
    String? paymentStatus,
    String? razorpayOrderId,
    String? razorpayPaymentId,
    String? razorpaySignature,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      address: address ?? this.address,
      items: items ?? this.items,
      totalPrice: totalPrice ?? this.totalPrice,
      discount: discount ?? this.discount,
      tax: tax ?? this.tax,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      razorpayOrderId: razorpayOrderId ?? this.razorpayOrderId,
      razorpayPaymentId: razorpayPaymentId ?? this.razorpayPaymentId,
      razorpaySignature: razorpaySignature ?? this.razorpaySignature,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// Order History Models
@immutable
class OrderHistoryAddress {
  final String city;
  final String state;

  const OrderHistoryAddress({
    required this.city,
    required this.state,
  });

  factory OrderHistoryAddress.fromJson(Map<String, dynamic> json) {
    return OrderHistoryAddress(
      city: json['city'] as String,
      state: json['state'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'city': city,
        'state': state,
      };
}

@immutable
class OrderHistoryItem {
  final String id;
  final String orderNumber;
  final String status;
  final String paymentStatus;
  final String paymentMethod;
  final double totalPrice;
  final int itemCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final OrderHistoryAddress address;

  const OrderHistoryItem({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.totalPrice,
    required this.itemCount,
    required this.createdAt,
    required this.updatedAt,
    required this.address,
  });

  factory OrderHistoryItem.fromJson(Map<String, dynamic> json) {
    return OrderHistoryItem(
      id: json['_id'] as String,
      orderNumber: json['orderNumber'] as String,
      status: json['status'] as String,
      paymentStatus: json['paymentStatus'] as String,
      paymentMethod: json['paymentMethod'] as String,
      totalPrice: (json['totalPrice'] as num).toDouble(),
      itemCount: json['itemCount'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      address: OrderHistoryAddress.fromJson(json['address'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'orderNumber': orderNumber,
        'status': status,
        'paymentStatus': paymentStatus,
        'paymentMethod': paymentMethod,
        'totalPrice': totalPrice,
        'itemCount': itemCount,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'address': address.toJson(),
      };

  // Helper getters
  bool get isPending => status == 'Pending';
  bool get isConfirmed => status == 'Confirmed';
  bool get isShipped => status == 'Shipped';
  bool get isDelivered => status == 'Delivered';
  bool get isCancelled => status == 'Cancelled';
  bool get isPaymentPending => paymentStatus == 'pending';
  bool get isPaymentCompleted => paymentStatus == 'completed';
}

@immutable
class OrderHistoryPagination {
  final int currentPage;
  final int totalPages;
  final int totalOrders;
  final int limit;
  final bool hasNextPage;
  final bool hasPrevPage;

  const OrderHistoryPagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalOrders,
    required this.limit,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  factory OrderHistoryPagination.fromJson(Map<String, dynamic> json) {
    return OrderHistoryPagination(
      currentPage: json['currentPage'] as int,
      totalPages: json['totalPages'] as int,
      totalOrders: json['totalOrders'] as int,
      limit: json['limit'] as int,
      hasNextPage: json['hasNextPage'] as bool,
      hasPrevPage: json['hasPrevPage'] as bool,
    );
  }

  Map<String, dynamic> toJson() => {
        'currentPage': currentPage,
        'totalPages': totalPages,
        'totalOrders': totalOrders,
        'limit': limit,
        'hasNextPage': hasNextPage,
        'hasPrevPage': hasPrevPage,
      };
}

@immutable
class OrderHistoryResponse {
  final List<OrderHistoryItem> orders;
  final OrderHistoryPagination pagination;
  final String message;

  const OrderHistoryResponse({
    required this.orders,
    required this.pagination,
    required this.message,
  });

  factory OrderHistoryResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    
    return OrderHistoryResponse(
      orders: (data['orders'] as List)
          .map((item) => OrderHistoryItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      pagination: OrderHistoryPagination.fromJson(data['pagination'] as Map<String, dynamic>),
      message: json['message'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'data': {
          'orders': orders.map((order) => order.toJson()).toList(),
          'pagination': pagination.toJson(),
        },
        'message': message,
      };
}

// Order Tracking Models
@immutable
class OrderTrackingTimeline {
  final String status;
  final String message;
  final DateTime timestamp;
  final bool isCompleted;

  const OrderTrackingTimeline({
    required this.status,
    required this.message,
    required this.timestamp,
    required this.isCompleted,
  });

  factory OrderTrackingTimeline.fromJson(Map<String, dynamic> json) {
    return OrderTrackingTimeline(
      status: json['status'] as String,
      message: json['message'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isCompleted: json['isCompleted'] as bool,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
        'timestamp': timestamp.toIso8601String(),
        'isCompleted': isCompleted,
      };
}

@immutable
class OrderTrackingAddress {
  final String addressId;
  final String street;
  final String city;
  final String state;
  final String zip;
  final String country;

  const OrderTrackingAddress({
    required this.addressId,
    required this.street,
    required this.city,
    required this.state,
    required this.zip,
    required this.country,
  });

  factory OrderTrackingAddress.fromJson(Map<String, dynamic> json) {
    return OrderTrackingAddress(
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

  String get fullAddress => '$street, $city, $state $zip, $country';
}

@immutable
class OrderTrackingItem {
  final String productName;
  final int quantity;
  final double price;
  final String? productImage;
  final String? productDescription;
  final String? category;

  const OrderTrackingItem({
    required this.productName,
    required this.quantity,
    required this.price,
    this.productImage,
    this.productDescription,
    this.category,
  });

  factory OrderTrackingItem.fromJson(Map<String, dynamic> json) {
    return OrderTrackingItem(
      productName: json['productName'] as String,
      quantity: json['quantity'] as int,
      price: (json['price'] as num).toDouble(),
      productImage: json['productImage'] as String?,
      productDescription: json['productDescription'] as String?,
      category: json['category'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'productName': productName,
        'quantity': quantity,
        'price': price,
        'productImage': productImage,
        'productDescription': productDescription,
        'category': category,
      };

  double get totalPrice => price * quantity;
}

@immutable
class OrderTrackingData {
  final String orderId;
  final String orderNumber;
  final String currentStatus;
  final String paymentStatus;
  final String paymentMethod;
  final List<OrderTrackingTimeline> timeline;
  final DateTime? estimatedDelivery;
  final String? trackingNumber;
  final String? carrier;
  final OrderTrackingAddress address;
  final List<OrderTrackingItem> items;
  final double totalPrice;
  final DateTime orderDate;
  final DateTime lastUpdated;

  const OrderTrackingData({
    required this.orderId,
    required this.orderNumber,
    required this.currentStatus,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.timeline,
    this.estimatedDelivery,
    this.trackingNumber,
    this.carrier,
    required this.address,
    required this.items,
    required this.totalPrice,
    required this.orderDate,
    required this.lastUpdated,
  });

  factory OrderTrackingData.fromJson(Map<String, dynamic> json) {
    return OrderTrackingData(
      orderId: json['orderId'] as String,
      orderNumber: json['orderNumber'] as String,
      currentStatus: json['currentStatus'] as String,
      paymentStatus: json['paymentStatus'] as String,
      paymentMethod: json['paymentMethod'] as String,
      timeline: (json['timeline'] as List)
          .map((item) => OrderTrackingTimeline.fromJson(item as Map<String, dynamic>))
          .toList(),
      estimatedDelivery: json['estimatedDelivery'] != null
          ? DateTime.parse(json['estimatedDelivery'] as String)
          : null,
      trackingNumber: json['trackingNumber'] as String?,
      carrier: json['carrier'] as String?,
      address: OrderTrackingAddress.fromJson(json['address'] as Map<String, dynamic>),
      items: (json['items'] as List)
          .map((item) => OrderTrackingItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalPrice: (json['totalPrice'] as num).toDouble(),
      orderDate: DateTime.parse(json['orderDate'] as String),
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'orderId': orderId,
        'orderNumber': orderNumber,
        'currentStatus': currentStatus,
        'paymentStatus': paymentStatus,
        'paymentMethod': paymentMethod,
        'timeline': timeline.map((item) => item.toJson()).toList(),
        'estimatedDelivery': estimatedDelivery?.toIso8601String(),
        'trackingNumber': trackingNumber,
        'carrier': carrier,
        'address': address.toJson(),
        'items': items.map((item) => item.toJson()).toList(),
        'totalPrice': totalPrice,
        'orderDate': orderDate.toIso8601String(),
        'lastUpdated': lastUpdated.toIso8601String(),
      };

  // Helper getters for status checks
  bool get isPending => currentStatus == 'Pending';
  bool get isConfirmed => currentStatus == 'Confirmed';
  bool get isShipped => currentStatus == 'Shipped';
  bool get isDelivered => currentStatus == 'Delivered';
  bool get isCancelled => currentStatus == 'Cancelled';
  bool get isPaymentPending => paymentStatus == 'pending';
  bool get isPaymentCompleted => paymentStatus == 'completed';
  
  // Get the latest timeline entry
  OrderTrackingTimeline? get latestTimeline {
    if (timeline.isEmpty) return null;
    return timeline.reduce((a, b) => a.timestamp.isAfter(b.timestamp) ? a : b);
  }
  
  // Check if order has tracking number
  bool get hasTrackingNumber => trackingNumber != null && trackingNumber!.isNotEmpty;
  
  // Get completed timeline entries
  List<OrderTrackingTimeline> get completedTimeline {
    return timeline.where((entry) => entry.isCompleted).toList();
  }
  
  // Get total item count
  int get totalItemCount {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }
}

@immutable
class OrderTrackingResponse {
  final OrderTrackingData data;
  final String message;

  const OrderTrackingResponse({
    required this.data,
    required this.message,
  });

  factory OrderTrackingResponse.fromJson(Map<String, dynamic> json) {
    return OrderTrackingResponse(
      data: OrderTrackingData.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'data': data.toJson(),
        'message': message,
      };
}

@immutable
class OrderCancelTimeline {
  final String status;
  final String message;
  final DateTime timestamp;
  final String id;

  const OrderCancelTimeline({
    required this.status,
    required this.message,
    required this.timestamp,
    required this.id,
  });

  factory OrderCancelTimeline.fromJson(Map<String, dynamic> json) {
    return OrderCancelTimeline(
      status: json['status'] as String,
      message: json['message'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      id: json['_id'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
        'timestamp': timestamp.toIso8601String(),
        '_id': id,
      };
}

@immutable
class OrderCancelTracking {
  final List<OrderCancelTimeline> timeline;
  final DateTime? estimatedDelivery;
  final String? trackingNumber;
  final String? carrier;

  const OrderCancelTracking({
    required this.timeline,
    this.estimatedDelivery,
    this.trackingNumber,
    this.carrier,
  });

  factory OrderCancelTracking.fromJson(Map<String, dynamic> json) {
    return OrderCancelTracking(
      timeline: (json['timeline'] as List?)
              ?.map((item) => OrderCancelTimeline.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      estimatedDelivery: json['estimatedDelivery'] != null 
          ? DateTime.parse(json['estimatedDelivery'] as String)
          : null,
      trackingNumber: json['trackingNumber'] as String?,
      carrier: json['carrier'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'timeline': timeline.map((item) => item.toJson()).toList(),
        'estimatedDelivery': estimatedDelivery?.toIso8601String(),
        'trackingNumber': trackingNumber,
        'carrier': carrier,
      };
}

@immutable
class OrderCancelData {
  final Order order;
  final String? refund;

  const OrderCancelData({
    required this.order,
    this.refund,
  });

  factory OrderCancelData.fromJson(Map<String, dynamic> json) {
    return OrderCancelData(
      order: Order.fromJson(json['order'] as Map<String, dynamic>),
      refund: json['refund'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'order': order.toJson(),
        'refund': refund,
      };
}

@immutable
class OrderCancelResponse {
  final bool status;
  final OrderCancelData data;
  final String message;

  const OrderCancelResponse({
    required this.status,
    required this.data,
    required this.message,
  });

  factory OrderCancelResponse.fromJson(Map<String, dynamic> json) {
    return OrderCancelResponse(
      status: json['status'] as bool,
      data: OrderCancelData.fromJson(json['data'] as Map<String, dynamic>),
      message: json['message'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'data': data.toJson(),
        'message': message,
      };
}
