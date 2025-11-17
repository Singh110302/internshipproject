import 'package:flutter/foundation.dart';
import '../../../address/data/models/address_model.dart';
import '../order_repository.dart';
import '../models/order_model.dart';

class OrderService extends ChangeNotifier {
  final OrderRepository repository;

  bool _isLoading = false;
  String? _error;
  List<Order> _orders = [];
  Order? _currentOrder;

  OrderService({required this.repository});

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Order> get orders => _orders;
  Order? get currentOrder => _currentOrder;

  /// Create a new order with Razorpay integration
  Future<OrderCreationResponse> createOrder({
    required Address address,
    String? token,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await repository.createOrder(
        address: address,
        token: token,
      );

      _currentOrder = response.order;
      _orders.insert(0, response.order); // Add to the beginning of the list
      _error = null;
      notifyListeners();

      return response;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load all orders
  Future<void> loadOrders({String? token}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await repository.listOrders(token: token);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _orders = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh orders
  Future<void> refreshOrders({String? token}) async {
    await loadOrders(token: token);
  }

  /// Refresh orders silently (without loading state for the UI)
  Future<void> refreshOrdersSilently({String? token}) async {
    try {
      final newOrders = await repository.listOrders(token: token);
      _orders = newOrders;
      _error = null;
      notifyListeners(); // Only notify for data changes
    } catch (e) {
      _error = e.toString();
      print('[OrderService] Silent refresh failed: $e');
    }
  }

  /// Get order by ID
  Future<Order> getOrderById({
    required String orderId,
    String? token,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final order = await repository.getOrderById(
        orderId: orderId,
        token: token,
      );

      _currentOrder = order;
      _error = null;
      notifyListeners();

      return order;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get orders by status
  List<Order> getOrdersByStatus(String status) {
    return _orders.where((order) => order.status == status).toList();
  }

  /// Get pending orders
  List<Order> get pendingOrders {
    return _orders.where((order) => order.isPending).toList();
  }

  /// Get confirmed orders
  List<Order> get confirmedOrders {
    return _orders.where((order) => order.isConfirmed).toList();
  }

  /// Get shipped orders
  List<Order> get shippedOrders {
    return _orders.where((order) => order.isShipped).toList();
  }

  /// Get delivered orders
  List<Order> get deliveredOrders {
    return _orders.where((order) => order.isDelivered).toList();
  }

  /// Get cancelled orders
  List<Order> get cancelledOrders {
    return _orders.where((order) => order.isCancelled).toList();
  }

  /// Search orders by product name
  List<Order> searchOrders(String query) {
    if (query.isEmpty) return _orders;

    final lowerQuery = query.toLowerCase();
    return _orders.where((order) {
      return order.items.any((item) =>
          item.productName.toLowerCase().contains(lowerQuery));
    }).toList();
  }

  /// Get total spent
  double get totalSpent {
    return _orders.fold(0.0, (sum, order) => sum + order.finalPrice);
  }

  /// Get total orders count
  int get totalOrders => _orders.length;

  /// Get order history with Razorpay payment details
  Future<OrderHistoryResponse> getOrderHistory({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
    int page = 1,
    int limit = 10,
    String? token,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await repository.getOrderHistory(
        razorpayOrderId: razorpayOrderId,
        razorpayPaymentId: razorpayPaymentId,
        razorpaySignature: razorpaySignature,
        page: page,
        limit: limit,
        token: token,
      );

      _error = null;
      return response;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get order tracking details by order ID
  Future<OrderTrackingResponse> getOrderTracking({
    required String orderId,
    String? token,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await repository.getOrderTracking(
        orderId: orderId,
        token: token,
      );

      _error = null;
      return response;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Cancel an order
  Future<bool> cancelOrder({
    required String orderId,
    required String reason,
    String? token,
  }) async {
    // Don't set global loading state for cancel operations
    // This prevents the main screen from showing loading indicator
    print('[OrderService] Cancelling order: $orderId, current orders count: ${_orders.length}');
    try {
      final response = await repository.cancelOrder(
        orderId: orderId,
        reason: reason,
        token: token,
      );
      print('[OrderService] Repository cancel response: ${response.message}');

      // Check if cancellation was successful
      if (response.status) {
        // Update local order status using the returned order data
        final cancelledOrder = response.data.order;
        final orderIndex = _orders.indexWhere((order) => order.id == orderId);
        
        print('[OrderService] Found order at index: $orderIndex');
        if (orderIndex != -1) {
          final oldStatus = _orders[orderIndex].status;
          // Replace with the updated order from the API response
          _orders[orderIndex] = cancelledOrder;
          print('[OrderService] Updated order status from $oldStatus to ${cancelledOrder.status}');
        } else {
          print('[OrderService] Order not found in local cache, this is expected for already cancelled orders');
        }

        // Update current order if it's the one being cancelled
        if (_currentOrder?.id == orderId) {
          _currentOrder = cancelledOrder;
          print('[OrderService] Updated current order status to ${cancelledOrder.status}');
        }

        print('[OrderService] Calling notifyListeners()');
        notifyListeners(); // Only notify for data changes, not loading state
        return true;
      }

      print('[OrderService] Cancel operation returned false');
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners(); // Only notify for error state
      return false;
    }
  }

  /// Clear all data (on logout)
  void clear() {
    _orders = [];
    _currentOrder = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}
