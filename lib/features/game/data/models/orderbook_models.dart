import 'dart:convert';

/// Model for individual orderbook entry
class OrderBookEntry {
  final double price;
  final double quantity;
  final DateTime timestamp;

  const OrderBookEntry({
    required this.price,
    required this.quantity,
    required this.timestamp,
  });

  factory OrderBookEntry.fromJson(Map<String, dynamic> json) {
    return OrderBookEntry(
      price: (json['price'] as num).toDouble(),
      quantity: (json['quantity'] as num).toDouble(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'price': price,
      'quantity': quantity,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderBookEntry &&
          runtimeType == other.runtimeType &&
          price == other.price &&
          quantity == other.quantity;

  @override
  int get hashCode => price.hashCode ^ quantity.hashCode;
}

/// Model for complete orderbook data
class OrderBookData {
  final String eventId;
  final List<OrderBookEntry> yesEntries;
  final List<OrderBookEntry> noEntries;
  final DateTime lastUpdated;

  const OrderBookData({
    required this.eventId,
    required this.yesEntries,
    required this.noEntries,
    required this.lastUpdated,
  });

  factory OrderBookData.fromJson(Map<String, dynamic> json) {
    return OrderBookData(
      eventId: json['eventId'] as String,
      yesEntries: (json['yesEntries'] as List)
          .map((e) => OrderBookEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      noEntries: (json['noEntries'] as List)
          .map((e) => OrderBookEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      lastUpdated: DateTime.fromMillisecondsSinceEpoch(json['lastUpdated'] as int),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'eventId': eventId,
      'yesEntries': yesEntries.map((e) => e.toJson()).toList(),
      'noEntries': noEntries.map((e) => e.toJson()).toList(),
      'lastUpdated': lastUpdated.millisecondsSinceEpoch,
    };
  }

  OrderBookData copyWith({
    String? eventId,
    List<OrderBookEntry>? yesEntries,
    List<OrderBookEntry>? noEntries,
    DateTime? lastUpdated,
  }) {
    return OrderBookData(
      eventId: eventId ?? this.eventId,
      yesEntries: yesEntries ?? this.yesEntries,
      noEntries: noEntries ?? this.noEntries,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

/// WebSocket message types for orderbook streaming
enum OrderBookMessageType {
  subscribe,
  unsubscribe,
  update,
  snapshot,
  error,
}

/// WebSocket message model for orderbook communication
class OrderBookMessage {
  final OrderBookMessageType type;
  final String? eventId;
  final OrderBookData? data;
  final String? error;
  final DateTime timestamp;

  const OrderBookMessage({
    required this.type,
    this.eventId,
    this.data,
    this.error,
    required this.timestamp,
  });

  factory OrderBookMessage.fromJson(Map<String, dynamic> json) {
    return OrderBookMessage(
      type: OrderBookMessageType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => OrderBookMessageType.update,
      ),
      eventId: json['eventId'] as String?,
      data: json['data'] != null 
          ? OrderBookData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
      error: json['error'] as String?,
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'eventId': eventId,
      'data': data?.toJson(),
      'error': error,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  /// Factory methods for creating different message types
  factory OrderBookMessage.subscribe(String eventId) {
    return OrderBookMessage(
      type: OrderBookMessageType.subscribe,
      eventId: eventId,
      timestamp: DateTime.now(),
    );
  }

  factory OrderBookMessage.unsubscribe(String eventId) {
    return OrderBookMessage(
      type: OrderBookMessageType.unsubscribe,
      eventId: eventId,
      timestamp: DateTime.now(),
    );
  }

  factory OrderBookMessage.update(OrderBookData data) {
    return OrderBookMessage(
      type: OrderBookMessageType.update,
      eventId: data.eventId,
      data: data,
      timestamp: DateTime.now(),
    );
  }

  factory OrderBookMessage.snapshot(OrderBookData data) {
    return OrderBookMessage(
      type: OrderBookMessageType.snapshot,
      eventId: data.eventId,
      data: data,
      timestamp: DateTime.now(),
    );
  }

  factory OrderBookMessage.error(String error, {String? eventId}) {
    return OrderBookMessage(
      type: OrderBookMessageType.error,
      eventId: eventId,
      error: error,
      timestamp: DateTime.now(),
    );
  }
}

/// Connection status for WebSocket
enum WebSocketStatus {
  disconnected,
  connecting,
  connected,
  reconnecting,
  error,
}