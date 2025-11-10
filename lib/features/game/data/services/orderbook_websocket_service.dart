import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/orderbook_models.dart';

/// Mock WebSocket service for real-time orderbook data streaming
/// This simulates real-time updates without requiring actual WebSocket connection
class OrderBookWebSocketService extends ChangeNotifier {
  Timer? _simulationTimer;
  Timer? _reconnectTimer;
  Timer? _heartbeatTimer;
  WebSocketStatus _status = WebSocketStatus.disconnected;
  String? _error;

  static const String _baseUrl = 'wss://api.prontow.com/ws/orderbook';
  static const Duration _reconnectInterval = Duration(seconds: 5);
  static const Duration _heartbeatInterval = Duration(seconds: 30);
  static const int _maxReconnectAttempts = 10;
  

  int _reconnectAttempts = 0;
  final Set<String> _subscribedEventIds = {};
  final Map<String, OrderBookData> _orderBookCache = {};
  

  final StreamController<OrderBookData> _orderBookController = StreamController<OrderBookData>.broadcast();
  final StreamController<String> _errorController = StreamController<String>.broadcast();
  
  // Getters
  WebSocketStatus get status => _status;
  String? get error => _error;
  bool get isConnected => _status == WebSocketStatus.connected;
  Stream<OrderBookData> get orderBookStream => _orderBookController.stream;
  Stream<String> get errorStream => _errorController.stream;
  Set<String> get subscribedEvents => Set.unmodifiable(_subscribedEventIds);
  

  OrderBookData? getOrderBookData(String eventId) {
    return _orderBookCache[eventId];
  }
  
  /// Connect to simulated WebSocket server
  Future<void> connect() async {
    if (_status == WebSocketStatus.connected || _status == WebSocketStatus.connecting) {
      return;
    }
    
    _setStatus(WebSocketStatus.connecting);
    
    try {
      debugPrint('[OrderBookWebSocket] Connecting to simulation service...');
      

      await Future.delayed(const Duration(milliseconds: 500));
      
      _setStatus(WebSocketStatus.connected);
      _reconnectAttempts = 0;
      _error = null;
      
      debugPrint('[OrderBookWebSocket] Connected successfully (simulated)');
      

      _startSimulation();
      

      if (_subscribedEventIds.isNotEmpty) {
        for (final eventId in _subscribedEventIds.toList()) {
          await _sendSubscribe(eventId);
        }
      }
      
    } catch (e) {
      debugPrint('[OrderBookWebSocket] Connection failed: $e');
      _setError('Connection failed: $e');
      _scheduleReconnect();
    }
  }
  
  /// Disconnect from simulated WebSocket server
  Future<void> disconnect() async {
    debugPrint('[OrderBookWebSocket] Disconnecting...');
    
    _stopReconnectTimer();
    _stopSimulation();
    
    _setStatus(WebSocketStatus.disconnected);
    _subscribedEventIds.clear();
  }
  
  /// Subscribe to orderbook updates for an event
  Future<void> subscribeToEvent(String eventId) async {
    debugPrint('[OrderBookWebSocket] Subscribing to event: $eventId');
    
    _subscribedEventIds.add(eventId);
    
    if (isConnected) {
      await _sendSubscribe(eventId);
    } else {

      await connect();
    }
  }
  
  /// Unsubscribe from orderbook updates for an event
  Future<void> unsubscribeFromEvent(String eventId) async {
    debugPrint('[OrderBookWebSocket] Unsubscribing from event: $eventId');
    
    _subscribedEventIds.remove(eventId);
    _orderBookCache.remove(eventId);
    
    if (isConnected) {
      await _sendUnsubscribe(eventId);
    }
  }
  
  /// Send subscribe message
  Future<void> _sendSubscribe(String eventId) async {
    final message = OrderBookMessage.subscribe(eventId);
    await _sendMessage(message);
  }
  
  /// Send unsubscribe message
  Future<void> _sendUnsubscribe(String eventId) async {
    final message = OrderBookMessage.unsubscribe(eventId);
    await _sendMessage(message);
  }
  
  /// Send message to simulated WebSocket
  Future<void> _sendMessage(OrderBookMessage message) async {
    if (isConnected) {
      try {
        debugPrint('[OrderBookWebSocket] Sent message: ${message.type.name}');
        

        if (message.type == OrderBookMessageType.subscribe && message.eventId != null) {
          _startDataSimulation(message.eventId!);
        } else if (message.type == OrderBookMessageType.unsubscribe && message.eventId != null) {
          _stopDataSimulation(message.eventId!);
        }
      } catch (e) {
        debugPrint('[OrderBookWebSocket] Failed to send message: $e');
      }
    }
  }
  
  /// Start simulation of real-time data
  void _startSimulation() {
    debugPrint('[OrderBookWebSocket] Starting data simulation...');

  }

  /// Stop simulation
  void _stopSimulation() {
    _simulationTimer?.cancel();
    _simulationTimer = null;
  }
  
  /// Handle incoming WebSocket messages
  void _handleMessage(OrderBookMessage message) {
    debugPrint('[OrderBookWebSocket] Received message: ${message.type.name}');
    
    switch (message.type) {
      case OrderBookMessageType.snapshot:
      case OrderBookMessageType.update:
        if (message.data != null) {
          _orderBookCache[message.data!.eventId] = message.data!;
          _orderBookController.add(message.data!);
        }
        break;
        
      case OrderBookMessageType.error:
        if (message.error != null) {
          _setError(message.error!);
          _errorController.add(message.error!);
        }
        break;
        
      default:
        break;
    }
  }
  
  /// Start data simulation for specific event
  void _startDataSimulation(String eventId) {
    debugPrint('[OrderBookWebSocket] Starting data simulation for event: $eventId');
    

    final initialData = _generateMockOrderBookData(eventId);
    _orderBookCache[eventId] = initialData;
    _orderBookController.add(initialData);
    

    Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!_subscribedEventIds.contains(eventId) || !isConnected) {
        timer.cancel();
        return;
      }
      
      final updatedData = _generateMockOrderBookData(eventId);
      _orderBookCache[eventId] = updatedData;
      _orderBookController.add(updatedData);
    });
  }
  
  /// Stop data simulation for specific event
  void _stopDataSimulation(String eventId) {
    debugPrint('[OrderBookWebSocket] Stopping data simulation for event: $eventId');

  }
  
  /// Schedule reconnection attempt
  void _scheduleReconnect() {
    if (_status == WebSocketStatus.disconnected) {
      return;
    }
    
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      debugPrint('[OrderBookWebSocket] Max reconnect attempts reached');
      _setError('Max reconnection attempts reached');
      return;
    }
    
    _setStatus(WebSocketStatus.reconnecting);
    
    _stopReconnectTimer();
    _reconnectTimer = Timer(_reconnectInterval, () {
      _reconnectAttempts++;
      debugPrint('[OrderBookWebSocket] Reconnect attempt $_reconnectAttempts/$_maxReconnectAttempts');
      connect();
    });
  }
  
  /// Stop reconnection timer
  void _stopReconnectTimer() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }
  
  /// Set connection status
  void _setStatus(WebSocketStatus status) {
    if (_status != status) {
      _status = status;
      notifyListeners();
    }
  }
  
  /// Set error message
  void _setError(String error) {
    _error = error;
    _setStatus(WebSocketStatus.error);
  }
  
  /// Generate mock orderbook data with realistic variations
  OrderBookData _generateMockOrderBookData(String eventId) {
    final now = DateTime.now();
    final random = Random();
    

    final yesEntries = List.generate(5, (index) {
      final basePrice = 7.0 + (index * 0.5) + (random.nextDouble() - 0.5) * 0.2;
      final quantity = 10.0 + (index * 5.0) + (random.nextDouble() - 0.5) * 4.0;
      return OrderBookEntry(
        price: double.parse(basePrice.toStringAsFixed(1)),
        quantity: double.parse(quantity.toStringAsFixed(0)),
        timestamp: now.subtract(Duration(seconds: index)),
      );
    });


    final noEntries = List.generate(5, (index) {
      final basePrice = 2.5 + (index * 0.5) + (random.nextDouble() - 0.5) * 0.2;
      final quantity = 8.0 + (index * 3.0) + (random.nextDouble() - 0.5) * 3.0;
      return OrderBookEntry(
        price: double.parse(basePrice.toStringAsFixed(1)),
        quantity: double.parse(quantity.toStringAsFixed(0)),
        timestamp: now.subtract(Duration(seconds: index)),
      );
    });
    
    return OrderBookData(
      eventId: eventId,
      yesEntries: yesEntries,
      noEntries: noEntries,
      lastUpdated: now,
    );
  }
  

  
  @override
  void dispose() {
    disconnect();
    _orderBookController.close();
    _errorController.close();
    super.dispose();
  }
}