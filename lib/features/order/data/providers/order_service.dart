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

  /// Clear all data (on logout)
  void clear() {
    _orders = [];
    _currentOrder = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}
