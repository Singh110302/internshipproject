import 'dart:collection';
import 'dart:async';

import 'package:flutter/foundation.dart';
import '../models/game_event.dart';
import '../../features/game/data/services/orderbook_websocket_service.dart';
import '../../features/game/data/models/orderbook_models.dart';

enum CatalogCategory { books, stones }

class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.name,
    required this.price,
    required this.mrp,
    required this.rating,
    required this.reviews,
    required this.image,
    this.discountLabel,
  });

  final int id;
  final String name;
  final double price;
  final double mrp;
  final double rating;
  final int reviews;
  final String image;
  final String? discountLabel;
}

class CartItem {
  const CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.mrp,
    required this.rating,
    required this.reviews,
    required this.quantity,
  });

  final int id;
  final String name;
  final double price;
  final double mrp;
  final double rating;
  final int reviews;
  final int quantity;

  double get lineTotal => price * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      id: id,
      name: name,
      price: price,
      mrp: mrp,
      rating: rating,
      reviews: reviews,
      quantity: quantity ?? this.quantity,
    );
  }
}

enum AddressType { home, work, others }
enum KycStep { mobile, email, pan, bank, done }


class SavedAddress {
  SavedAddress({
    required this.id,
    required this.type,
    required this.floor,
    required this.building,
    required this.landmark,
    required this.createdAt,
    this.receiverName,
    this.receiverPhone,
  });

  final String id;
  final AddressType type;
  final String floor;
  final String building;
  final String landmark;
  final String? receiverName;
  final String? receiverPhone;
  final DateTime createdAt;

  String get tagLabel {
    switch (type) {
      case AddressType.home:
        return 'Home';
      case AddressType.work:
        return 'Work';
      case AddressType.others:
        return 'Others';
    }
  }

  String get fullAddress {
    return [
      floor,
      building,
      landmark,
    ].where((segment) => segment.trim().isNotEmpty).join(', ');
  }

  SavedAddress copyWith({
    AddressType? type,
    String? floor,
    String? building,
    String? landmark,
    String? receiverName,
    String? receiverPhone,
  }) {
    return SavedAddress(
      id: id,
      type: type ?? this.type,
      floor: floor ?? this.floor,
      building: building ?? this.building,
      landmark: landmark ?? this.landmark,
      receiverName: receiverName ?? this.receiverName,
      receiverPhone: receiverPhone ?? this.receiverPhone,
      createdAt: createdAt,
    );
  }
}



class GameOrderBookEntry {
  const GameOrderBookEntry({required this.price, required this.quantity});

  final double price;
  final double quantity;
}

class GameTrade {
  GameTrade({
    required this.eventId,
    required this.eventName,
    required this.stake,
    required this.direction,
    required this.isOpen,
    required this.createdAt,
    this.currentValue,
  });

  final String eventId;
  final String eventName;
  final double stake;
  final GameDirection direction;
  final bool isOpen;
  final DateTime createdAt;
  final double? currentValue;
}

enum GameDirection { yes, no }

class GameTransaction {
  const GameTransaction({
    required this.id,
    required this.type,
    required this.status,
    required this.amount,
    required this.createdAt,
  });

  final String id;
  final String type; // Account, Add Cash, Withdraw
  final String status; // All, Success, Pending, Failed
  final double amount;
  final DateTime createdAt;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}

class AppState extends ChangeNotifier {
  AppState() {
    _userProfile.addAll(_defaultUserProfile);
    _seedAddresses();
    _seedGameData();
    _seedWalletTransactions();
    _seedNotifications();
    _initializeOrderBookService();
  }
  String currentScreen = 'home';

  void goTo(String screen) {
    currentScreen = screen;
    notifyListeners();
  }

  void goBack() {
    // Example: If you maintain navigation stack in future
    // For now, just set to home or last known
    currentScreen = 'home';
    notifyListeners();
  }

  final List<CartItem> _cartItems = [
    const CartItem(
      id: 1,
      name: 'Don Quixote By Sarah Gorge',
      price: 465,
      mrp: 500,
      rating: 4.7,
      reviews: 12,
      quantity: 2,
    ),
    const CartItem(
      id: 2,
      name: 'The Stone Collector',
      price: 325,
      mrp: 410,
      rating: 4.4,
      reviews: 8,
      quantity: 1,
    ),
  ];

  final Map<String, String> _defaultUserProfile = const {
    'firstName': 'Rohit Raj',
    'address': 'A-45, sector 53, GK, New Delhi-110021',
    'gender': 'Male',
    'dob': '01/01/2025',
    'phone': '+91 8596857485',
    'email': 'user@gmail.com',
  };

  final Map<String, String> _userProfile = {};
  final List<SavedAddress> _addresses = [];
  final List<GameEvent> _gameEvents = [];
  final Map<String, List<GameOrderBookEntry>> _gameOrderBookYes = {};
  final Map<String, List<GameOrderBookEntry>> _gameOrderBookNo = {};
  final List<GameTrade> _gameTrades = [];
  final List<GameTransaction> _gameTransactions = [];
  double _gameBalance = 239327.30;
  double _gameWalletDepositBalance = 200850.43;
  double _gameWalletWinningsBalance = 218; // Initial tokens for spinning
  double _gameWalletPromotionalBalance = 16580;

  // WebSocket service for real-time orderbook updates
  final OrderBookWebSocketService _orderBookService = OrderBookWebSocketService();
  StreamSubscription<OrderBookData>? _orderBookSubscription;
  StreamSubscription<String>? _orderBookErrorSubscription;

  final Map<CatalogCategory, List<CatalogItem>> _catalogItems = {
    CatalogCategory.books: [
      const CatalogItem(
        id: 101,
        name: 'Notebook Classic',
        price: 220,
        mrp: 260,
        rating: 4.5,
        reviews: 14,
        image: 'assets/prontowlogo.png',
        discountLabel: '15% off',
      ),
      const CatalogItem(
        id: 102,
        name: 'Daily Journal',
        price: 180,
        mrp: 220,
        rating: 4.2,
        reviews: 9,
        image: 'assets/prontowlogo.png',
        discountLabel: 'Save ₹40',
      ),
      const CatalogItem(
        id: 103,
        name: 'Sketchbook A4',
        price: 250,
        mrp: 310,
        rating: 4.6,
        reviews: 11,
        image: 'assets/prontowlogo.png',
        discountLabel: 'Limited',
      ),
      const CatalogItem(
        id: 104,
        name: 'Planner 2025',
        price: 299,
        mrp: 360,
        rating: 4.8,
        reviews: 17,
        image: 'assets/prontowlogo.png',
        discountLabel: 'Hot',
      ),
    ],
    CatalogCategory.stones: [
      const CatalogItem(
        id: 201,
        name: 'Paraiba Tourmaline',
        price: 465,
        mrp: 520,
        rating: 4.9,
        reviews: 21,
        image: 'assets/prontowlogo.png',
        discountLabel: '20% off',
      ),
      const CatalogItem(
        id: 202,
        name: 'Amethyst Crystal',
        price: 420,
        mrp: 510,
        rating: 4.6,
        reviews: 18,
        image: 'assets/prontowlogo.png',
        discountLabel: 'Best Seller',
      ),
      const CatalogItem(
        id: 203,
        name: 'Citrine Gem',
        price: 390,
        mrp: 470,
        rating: 4.3,
        reviews: 12,
        image: 'assets/prontowlogo.png',
        discountLabel: 'Hot Deal',
      ),
      const CatalogItem(
        id: 204,
        name: 'Ruby Royal',
        price: 520,
        mrp: 640,
        rating: 4.7,
        reviews: 25,
        image: 'assets/prontowlogo.png',
        discountLabel: 'Flat 15%',
      ),
    ],
  };

  final Map<CatalogCategory, List<String>> _catalogFilters = {
    CatalogCategory.books: const [
      'By Binding Type',
      'By Size',
      'By Page Style',
      'By Purpose',
      'By Brand',
    ],
    CatalogCategory.stones: const [
      'Composition',
      'By Color Family',
      'By Zodiac Use',
      'By Shape',
      'By Purpose',
      'By Origin',
    ],
  };

  double _platformFee = 15;
  double _deliveryCharge = 0;

  double _walletBalance = 1855;
  final List<WalletTransaction> _walletTransactions = [];
  final List<Order> _orders = [];
  final List<AppNotification> _notifications = [];
  final List<String> _wishlistProductIds = [];

  UnmodifiableListView<CartItem> get cartItems =>
      UnmodifiableListView(_cartItems);
  Map<String, String> get userProfile => Map.unmodifiable(_userProfile);
  UnmodifiableListView<SavedAddress> get addresses =>
      UnmodifiableListView(_addresses);
  UnmodifiableListView<GameEvent> get gameEvents =>
      UnmodifiableListView(_gameEvents);
  double get gameBalance => _gameBalance;
  double get gameWalletDepositBalance => _gameWalletDepositBalance;
  double get gameWalletWinningsBalance => _gameWalletWinningsBalance;
  double get gameWalletPromotionalBalance => _gameWalletPromotionalBalance;

  UnmodifiableListView<GameTrade> get activeGameTrades =>
      UnmodifiableListView(_gameTrades.where((trade) => trade.isOpen).toList());
  UnmodifiableListView<GameTrade> get closedGameTrades => UnmodifiableListView(
    _gameTrades.where((trade) => !trade.isOpen).toList(),
  );
  UnmodifiableListView<GameTransaction> get gameTransactions =>
      UnmodifiableListView(_gameTransactions);

  UnmodifiableListView<GameOrderBookEntry> getOrderBookYes(String eventId) {
    // First try to get real-time data from WebSocket service
    final orderBookData = _orderBookService.getOrderBookData(eventId);
    if (orderBookData != null) {
      return UnmodifiableListView(
        orderBookData.yesEntries.map((entry) => 
          GameOrderBookEntry(price: entry.price, quantity: entry.quantity)
        ).toList()
      );
    }
    // Fallback to cached static data
    return UnmodifiableListView(_gameOrderBookYes[eventId] ?? const []);
  }

  UnmodifiableListView<GameOrderBookEntry> getOrderBookNo(String eventId) {
    // First try to get real-time data from WebSocket service
    final orderBookData = _orderBookService.getOrderBookData(eventId);
    if (orderBookData != null) {
      return UnmodifiableListView(
        orderBookData.noEntries.map((entry) => 
          GameOrderBookEntry(price: entry.price, quantity: entry.quantity)
        ).toList()
      );
    }
    // Fallback to cached static data
    return UnmodifiableListView(_gameOrderBookNo[eventId] ?? const []);
  }

  // WebSocket service getters and methods
  OrderBookWebSocketService get orderBookService => _orderBookService;
  WebSocketStatus get orderBookConnectionStatus => _orderBookService.status;
  bool get isOrderBookConnected => _orderBookService.isConnected;

  /// Subscribe to real-time orderbook updates for an event
  Future<void> subscribeToOrderBook(String eventId) async {
    try {
      await _orderBookService.subscribeToEvent(eventId);
      debugPrint('[AppState] Subscribed to orderbook for event: $eventId');
    } catch (e) {
      debugPrint('[AppState] Failed to subscribe to orderbook: $e');
    }
  }

  /// Unsubscribe from real-time orderbook updates for an event
  Future<void> unsubscribeFromOrderBook(String eventId) async {
    try {
      await _orderBookService.unsubscribeFromEvent(eventId);
      debugPrint('[AppState] Unsubscribed from orderbook for event: $eventId');
    } catch (e) {
      debugPrint('[AppState] Failed to unsubscribe from orderbook: $e');
    }
  }

  double get walletBalance => _walletBalance;
  UnmodifiableListView<WalletTransaction> get walletTransactions =>
      UnmodifiableListView(_walletTransactions);
  UnmodifiableListView<Order> get orders => UnmodifiableListView(_orders);
  UnmodifiableListView<AppNotification> get notifications =>
      UnmodifiableListView(_notifications);
  int get unreadNotificationCount =>
      _notifications.where((notification) => !notification.isRead).length;

  UnmodifiableListView<CatalogItem> getCatalogItems(CatalogCategory category) {
    return UnmodifiableListView(_catalogItems[category] ?? const []);
  }

  UnmodifiableListView<String> getCatalogFilters(CatalogCategory category) {
    return UnmodifiableListView(_catalogFilters[category] ?? const []);
  }

  double get subtotal =>
      _cartItems.fold(0, (total, item) => total + item.lineTotal);
  double get mrpTotal =>
      _cartItems.fold(0, (total, item) => total + (item.mrp * item.quantity));
  double get discount => (mrpTotal - subtotal).clamp(0, double.infinity);
  double get platformFee => _platformFee;
  double get deliveryCharge => _deliveryCharge;
  double get total => subtotal + platformFee + deliveryCharge;

  bool get hasItems => _cartItems.isNotEmpty;

  void addItemToCart(CartItem item) {
    final index = _cartItems.indexWhere((element) => element.id == item.id);
    if (index >= 0) {
      final existing = _cartItems[index];
      _cartItems[index] = existing.copyWith(
        quantity: existing.quantity + item.quantity,
      );
    } else {
      _cartItems.add(item);
    }
    notifyListeners();
  }

  void addCatalogItemToCart(CatalogItem item) {
    addItemToCart(
      CartItem(
        id: item.id,
        name: item.name,
        price: item.price,
        mrp: item.mrp,
        rating: item.rating,
        reviews: item.reviews,
        quantity: 1,
      ),
    );
  }

  void addNotification(AppNotification notification) {
    _notifications.insert(0, notification);
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final index = _notifications.indexWhere((element) => element.id == id);
    if (index == -1 || _notifications[index].isRead) {
      return;
    }
    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    bool updated = false;
    for (var i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
        updated = true;
      }
    }
    if (updated) {
      notifyListeners();
    }
  }

  void clearAllNotifications() {
    _notifications.clear();
    notifyListeners();
  }

  // Wishlist methods
  UnmodifiableListView<String> get wishlistProductIds =>
      UnmodifiableListView(_wishlistProductIds);

  void addToWishlist(String productId) {
    if (!_wishlistProductIds.contains(productId)) {
      _wishlistProductIds.add(productId);
      notifyListeners();
    }
  }

  void removeFromWishlist(String productId) {
    _wishlistProductIds.remove(productId);
    notifyListeners();
  }

  bool isInWishlist(String productId) {
    return _wishlistProductIds.contains(productId);
  }

  int get wishlistCount => _wishlistProductIds.length;

  void updateCartQuantity(int itemId, int quantity) {
    final index = _cartItems.indexWhere((element) => element.id == itemId);
    if (index == -1) {
      return;
    }

    if (quantity <= 0) {
      _cartItems.removeAt(index);
    } else {
      _cartItems[index] = _cartItems[index].copyWith(quantity: quantity);
    }
    notifyListeners();
  }

  void removeItemFromCart(int itemId) {
    _cartItems.removeWhere((element) => element.id == itemId);
    notifyListeners();
  }

  Order? placeOrder() {
    if (_cartItems.isEmpty) {
      return null;
    }
    final now = DateTime.now();
    final orderId = 'ORD${now.millisecondsSinceEpoch}';
    final capturedPlatformFee = _platformFee;
    final capturedDeliveryCharge = _deliveryCharge;
    final orderTotal = total;

    final orderItems = _cartItems
        .map(
          (item) => CartItem(
            id: item.id,
            name: item.name,
            price: item.price,
            mrp: item.mrp,
            rating: item.rating,
            reviews: item.reviews,
            quantity: item.quantity,
          ),
        )
        .toList();

    final order = Order(
      id: orderId,
      createdAt: now,
      items: orderItems,
      total: orderTotal,
      platformFee: capturedPlatformFee,
      deliveryCharge: capturedDeliveryCharge,
      timeline: [
        OrderMilestone(stage: OrderStage.placed, completedAt: now),
        OrderMilestone(stage: OrderStage.packed),
        OrderMilestone(stage: OrderStage.shipped),
        OrderMilestone(stage: OrderStage.delivered),
      ],
    );

    _orders.insert(0, order);
    _cartItems.clear();
    notifyListeners();
    return order;
  }

  Order? getOrderById(String orderId) {
    for (final order in _orders) {
      if (order.id == orderId) {
        return order;
      }
    }
    return null;
  }

  void advanceOrderStage(String orderId) {
    final order = getOrderById(orderId);
    if (order == null) {
      return;
    }

    OrderMilestone? next;
    for (final milestone in order.timeline) {
      if (!milestone.isCompleted) {
        next = milestone;
        break;
      }
    }

    if (next == null) {
      return;
    }

    next.completedAt = DateTime.now();
    notifyListeners();
  }

  void updateOrderStage(
    String orderId,
    OrderStage stage, {
    DateTime? completedAt,
  }) {
    final order = getOrderById(orderId);
    if (order == null) {
      return;
    }

    OrderMilestone? milestone;
    for (final entry in order.timeline) {
      if (entry.stage == stage) {
        milestone = entry;
        break;
      }
    }

    if (milestone == null) {
      return;
    }

    milestone.completedAt = completedAt ?? DateTime.now();
    notifyListeners();
  }

  void updateUserProfile({
    String? firstName,
    String? address,
    String? gender,
    String? dob,
    String? phone,
  }) {
    if (firstName != null) {
      _userProfile['firstName'] = firstName;
    }
    if (address != null) {
      _userProfile['address'] = address;
    }
    if (gender != null) {
      _userProfile['gender'] = gender;
    }
    if (dob != null) {
      _userProfile['dob'] = dob;
    }
    if (phone != null) {
      _userProfile['phone'] = phone;
    }
    notifyListeners();
  }

  /// Replace local orders with server-provided orders.
  /// Expects a list where each entry matches the server `orders` item structure.
  void updateOrdersFromServer(List<Map<String, dynamic>> serverOrders) {
    _orders.clear();
    for (final srv in serverOrders) {
      try {
        final id = srv['_id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString();
        final createdAtStr = srv['createdAt']?.toString();
        final createdAt = createdAtStr != null ? DateTime.tryParse(createdAtStr) ?? DateTime.now() : DateTime.now();

        final itemsRaw = srv['items'] as List<dynamic>? ?? <dynamic>[];
        final items = itemsRaw.map<CartItem>((it) {
          return CartItem(
            id: int.tryParse((it['productId']?.toString() ?? '0').replaceAll(RegExp('[^0-9]'), '')) ?? 0,
            name: it['productName']?.toString() ?? 'Item',
            price: (it['price'] is num) ? (it['price'] as num).toDouble() : double.tryParse(it['price']?.toString() ?? '0') ?? 0.0,
            mrp: (it['price'] is num) ? (it['price'] as num).toDouble() : double.tryParse(it['price']?.toString() ?? '0') ?? 0.0,
            rating: 0,
            reviews: 0,
            quantity: (it['quantity'] is num) ? (it['quantity'] as num).toInt() : int.tryParse(it['quantity']?.toString() ?? '0') ?? 0,
          );
        }).toList();

        final total = (srv['totalPrice'] is num) ? (srv['totalPrice'] as num).toDouble() : double.tryParse(srv['totalPrice']?.toString() ?? '0') ?? 0.0;

        final order = Order(
          id: id,
          createdAt: createdAt,
          items: items,
          total: total,
          platformFee: 0.0,
          deliveryCharge: 0.0,
          timeline: [
            OrderMilestone(stage: OrderStage.placed, completedAt: createdAt),
            OrderMilestone(stage: OrderStage.packed),
            OrderMilestone(stage: OrderStage.shipped),
            OrderMilestone(stage: OrderStage.delivered),
          ],
        );

        _orders.add(order);
      } catch (_) {
        // Skip malformed entries
      }
    }
    notifyListeners();
  }

  /// Replace local addresses with server-provided addresses.
  /// Each server address should contain fields like _id, label, street, city, state, country, zip, createdAt.
  void updateAddressesFromServer(List<dynamic> serverAddresses) {
    _addresses.clear();
    for (final srv in serverAddresses) {
      try {
        final id = srv['_id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString();
        final label = srv['label']?.toString() ?? '';
        AddressType type;
        if (label.toLowerCase() == 'home') {
          type = AddressType.home;
        } else if (label.toLowerCase() == 'work' || label.toLowerCase() == 'office') {
          type = AddressType.work;
        } else {
          type = AddressType.others;
        }

        final street = srv['street']?.toString() ?? '';
        final city = srv['city']?.toString() ?? '';
        final state = srv['state']?.toString() ?? '';
        final country = srv['country']?.toString() ?? '';
        final zip = srv['zip']?.toString() ?? '';

        final createdAtStr = srv['createdAt']?.toString();
        final createdAt = createdAtStr != null ? DateTime.tryParse(createdAtStr) ?? DateTime.now() : DateTime.now();

        final address = SavedAddress(
          id: id,
          type: type,
          floor: '',
          building: street,
          landmark: '',
          receiverName: null,
          receiverPhone: null,
          createdAt: createdAt,
        );

        _addresses.add(address);
      } catch (_) {
        // skip malformed
      }
    }

    // update displayed profile address if any
    if (_addresses.isNotEmpty) {
      _userProfile['address'] = _addresses.first.fullAddress;
    }
    notifyListeners();
  }

  SavedAddress? getAddressById(String id) {
    try {
      return _addresses.firstWhere((address) => address.id == id);
    } catch (_) {
      return null;
    }
  }

  SavedAddress addOrUpdateAddress({
    String? id,
    required AddressType type,
    required String floor,
    required String building,
    required String landmark,
    String? receiverName,
    String? receiverPhone,
  }) {
    final trimmedFloor = floor.trim();
    final trimmedBuilding = building.trim();
    final trimmedLandmark = landmark.trim();
    final trimmedReceiverName = receiverName?.trim();
    final trimmedReceiverPhone = receiverPhone?.trim();

    final existingIndex = id == null
        ? -1
        : _addresses.indexWhere((address) => address.id == id);

    final createdAt = existingIndex >= 0
        ? _addresses[existingIndex].createdAt
        : DateTime.now();

    final address = SavedAddress(
      id: id ?? _nextAddressId(),
      type: type,
      floor: trimmedFloor,
      building: trimmedBuilding,
      landmark: trimmedLandmark,
      receiverName: (trimmedReceiverName?.isEmpty ?? true)
          ? null
          : trimmedReceiverName,
      receiverPhone: (trimmedReceiverPhone?.isEmpty ?? true)
          ? null
          : trimmedReceiverPhone,
      createdAt: createdAt,
    );

    if (existingIndex >= 0) {
      _addresses[existingIndex] = address;
    } else {
      _addresses.insert(0, address);
    }

    _userProfile['address'] = address.fullAddress;
    notifyListeners();
    return address;
  }

  void deleteAddress(String id) {
    final initialLength = _addresses.length;
    _addresses.removeWhere((address) => address.id == id);
    if (initialLength != _addresses.length) {
      if (_addresses.isNotEmpty) {
        _userProfile['address'] = _addresses.first.fullAddress;
      } else {
        _userProfile['address'] = _defaultUserProfile['address'] ?? '';
      }
      notifyListeners();
    }
  }

  void resetUserProfile() {
    _userProfile
      ..clear()
      ..addAll(_defaultUserProfile);
    notifyListeners();
  }

  void setCharges({double? platformFee, double? deliveryCharge}) {
    if (platformFee != null) {
      _platformFee = platformFee;
    }
    if (deliveryCharge != null) {
      _deliveryCharge = deliveryCharge;
    }
    notifyListeners();
  }

  void addWalletTopUp({
    required double amount,
    required String paymentMethod,
    String status = 'Success',
    String? promoCode,
  }) {
    if (amount <= 0) {
      return;
    }

    final transaction = WalletTransaction(
      id: _nextTransactionId(),
      title: 'Added money',
      amount: amount,
      date: DateTime.now(),
      type: WalletTransactionType.credit,
      status: status,
      paymentMethod: paymentMethod,
      promoCode: promoCode,
    );

    _recordWalletTransaction(transaction);
  }

  void addWalletDebit({
    required double amount,
    String title = 'Purchase',
    String status = 'Completed',
    String? paymentMethod,
  }) {
    if (amount <= 0 || _walletBalance < amount) {
      return;
    }

    final transaction = WalletTransaction(
      id: _nextTransactionId(),
      title: title,
      amount: amount,
      date: DateTime.now(),
      type: WalletTransactionType.debit,
      status: status,
      paymentMethod: paymentMethod ?? 'Wallet',
    );

    _recordWalletTransaction(transaction);
  }

  void removeWalletTransaction(String id) {
    final index = _walletTransactions.indexWhere((tx) => tx.id == id);
    if (index == -1) {
      return;
    }

    final transaction = _walletTransactions.removeAt(index);
    if (transaction.type == WalletTransactionType.credit) {
      _walletBalance = (_walletBalance - transaction.amount).clamp(
        0,
        double.infinity,
      );
    } else {
      _walletBalance += transaction.amount;
    }

    notifyListeners();
  }

  void _recordWalletTransaction(
    WalletTransaction transaction, {
    bool notify = true,
  }) {
    if (transaction.type == WalletTransactionType.credit) {
      _walletBalance += transaction.amount;
    } else {
      _walletBalance = (_walletBalance - transaction.amount).clamp(
        0,
        double.infinity,
      );
    }

    _walletTransactions.insert(0, transaction);
    if (notify) {
      notifyListeners();
    }
  }

  /// Update wallet balance directly (typically from API responses)
  void updateWalletBalance(double newBalance) {
    _walletBalance = newBalance;
    notifyListeners();
  }

  /// Spin Wheel Token Management Methods
  
  /// Use tokens for spin wheel (deducts from winning tokens)
  bool useTokensForSpin(double amount) {
    if (amount <= 0 || _gameWalletWinningsBalance < amount) {
      return false;
    }
    
    _gameWalletWinningsBalance -= amount;
    
    // Record transaction
    final transaction = GameTransaction(
      id: _nextGameTransactionId(),
      type: 'Spin Cost',
      status: 'Success',
      amount: amount,
      createdAt: DateTime.now(),
    );
    _gameTransactions.insert(0, transaction);
    
    notifyListeners();
    return true;
  }
  
  /// Add winnings from spin wheel
  void addSpinWinnings({
    required double amount,
    required String type, // 'Cash Winnings' or 'Game Tokens'
    required int percentage,
  }) {
    if (amount <= 0) return;
    
    if (type.contains('Cash')) {
      // Add to winnings balance
      _gameWalletWinningsBalance += amount;
      
      // Record cash winnings transaction
      final transaction = GameTransaction(
        id: _nextGameTransactionId(),
        type: 'Spin Win - Cash ($percentage%)',
        status: 'Success',
        amount: amount,
        createdAt: DateTime.now(),
      );
      _gameTransactions.insert(0, transaction);
    } else {
      // Add to promotional balance for game tokens
      _gameWalletPromotionalBalance += amount;
      
      // Record game token winnings transaction
      final transaction = GameTransaction(
        id: _nextGameTransactionId(),
        type: 'Spin Win - Tokens ($percentage%)',
        status: 'Success',
        amount: amount,
        createdAt: DateTime.now(),
      );
      _gameTransactions.insert(0, transaction);
    }
    
    notifyListeners();
  }
  
  /// Get available tokens for spinning (only winning tokens can be used)
  double get availableSpinTokens => _gameWalletWinningsBalance;

  String _nextTransactionId() {
    return 'tx_${DateTime.now().millisecondsSinceEpoch}';
  }
  
  String _nextGameTransactionId() {
    return 'gtx_${DateTime.now().millisecondsSinceEpoch}';
  }

  String _nextAddressId() {
    return 'addr_${DateTime.now().millisecondsSinceEpoch}';
  }

  void _seedAddresses() {
    if (_addresses.isNotEmpty) {
      return;
    }

    final initial = SavedAddress(
      id: 'addr_1001',
      type: AddressType.home,
      floor: 'A-45',
      building: 'Sector 53, GK',
      landmark: 'New Delhi - 110021',
      receiverName: _defaultUserProfile['firstName'],
      receiverPhone: _defaultUserProfile['phone'],
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    );

    _addresses.add(initial);
    _userProfile['address'] = initial.fullAddress;
  }

  void _seedGameData() {
    if (_gameEvents.isNotEmpty) {
      return;
    }

    final now = DateTime.now();
    final events = [
      GameEvent(
        id: 'game_evt_1',
        match: 'DUR vs HAM',
        question: 'Who Will Win The Toss',
        traders: 2,
        volume: 10,
        startedAt: now.subtract(const Duration(hours: 2)),
        endsAt: now.add(const Duration(hours: 5)),
        priceYes: 0.5,
        priceNo: 0.5,
        icon: 'assets/icons/game_logo.png',
      ),
      GameEvent(
        id: 'game_evt_2',
        match: 'DUR vs HAM',
        question: 'What Will Be Target Runs For 2nd Innings Teams',
        traders: 2,
        volume: 12,
        startedAt: now.subtract(const Duration(hours: 1, minutes: 20)),
        endsAt: now.add(const Duration(hours: 3)),
        priceYes: 5,
        priceNo: 5,
        icon: 'assets/icons/game_logo.png',
      ),
      GameEvent(
        id: 'game_evt_3',
        match: 'DUR vs HAM',
        question: 'Which Team Will Win The Match',
        traders: 2,
        volume: 16,
        startedAt: now.subtract(const Duration(minutes: 45)),
        endsAt: now.add(const Duration(hours: 2, minutes: 30)),
        priceYes: 0.5,
        priceNo: 0.5,
        icon: 'assets/icons/game_logo.png',
      ),
    ];

    _gameEvents.addAll(events);

    for (final event in events) {
      _gameOrderBookYes[event.id] = [
        const GameOrderBookEntry(price: 7.5, quantity: 0),
        const GameOrderBookEntry(price: 8, quantity: 0),
        const GameOrderBookEntry(price: 8.5, quantity: 0),
        const GameOrderBookEntry(price: 9, quantity: 0),
        const GameOrderBookEntry(price: 9.5, quantity: 0),
      ];
      _gameOrderBookNo[event.id] = [
        const GameOrderBookEntry(price: 7.5, quantity: 0),
        const GameOrderBookEntry(price: 8, quantity: 0),
        const GameOrderBookEntry(price: 8.5, quantity: 0),
        const GameOrderBookEntry(price: 9, quantity: 0),
        const GameOrderBookEntry(price: 9.5, quantity: 0),
      ];
    }

    _gameTrades
      ..add(
        GameTrade(
          eventId: 'game_evt_1',
          eventName: 'Who Will Win The Toss',
          stake: 10,
          direction: GameDirection.yes,
          isOpen: true,
          currentValue: 12,
          createdAt: now.subtract(const Duration(minutes: 30)),
        ),
      )
      ..add(
        GameTrade(
          eventId: 'game_evt_2',
          eventName: 'Target Runs For 2nd Innings Team',
          stake: 20,
          direction: GameDirection.no,
          isOpen: false,
          currentValue: 18,
          createdAt: now.subtract(const Duration(hours: 6)),
        ),
      );

    _gameTransactions
      ..add(
        GameTransaction(
          id: 'gtx_1',
          type: 'Account',
          status: 'Success',
          amount: 1000,
          createdAt: now.subtract(const Duration(days: 1)),
        ),
      )
      ..add(
        GameTransaction(
          id: 'gtx_2',
          type: 'Withdraw',
          status: 'Pending',
          amount: 500,
          createdAt: now.subtract(const Duration(hours: 12)),
        ),
      );
  }

  void _seedWalletTransactions() {
    final seedTransactions = <WalletTransaction>[
      WalletTransaction(
        id: 'tx_1001',
        title: 'Refund',
        amount: 465,
        date: DateTime(2025, 9, 20),
        type: WalletTransactionType.credit,
        status: 'Success',
        paymentMethod: 'Support',
      ),
      WalletTransaction(
        id: 'tx_1002',
        title: 'Book purchase',
        amount: 320,
        date: DateTime(2025, 9, 26),
        type: WalletTransactionType.debit,
        status: 'Completed',
        paymentMethod: 'Wallet',
      ),
      WalletTransaction(
        id: 'tx_1003',
        title: 'Added money',
        amount: 500,
        date: DateTime(2025, 9, 28),
        type: WalletTransactionType.credit,
        status: 'Success',
        paymentMethod: 'UPI',
      ),
    ];

    for (final transaction in seedTransactions) {
      _recordWalletTransaction(transaction, notify: false);
    }

    notifyListeners();
  }

  void _seedNotifications() {
    _notifications
      ..clear()
      ..addAll([
        AppNotification(
          id: 'notif-1',
          title: 'Flash Sale: 50% off notebooks',
          message:
              'Grab your favourite notebooks with a flat 50% discount today only.',
          timestamp: DateTime.now().subtract(const Duration(minutes: 12)),
        ),
        AppNotification(
          id: 'notif-2',
          title: 'Order update',
          message:
              'Order #ORD123456 has been packed and will be shipped shortly.',
          timestamp: DateTime.now().subtract(const Duration(hours: 3)),
        ),
        AppNotification(
          id: 'notif-3',
          title: 'New gemstones in store',
          message:
              'Explore the latest additions to our premium gemstone collection.',
          timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
          isRead: true,
        ),
      ]);
  }

  /// Initialize WebSocket service for real-time orderbook updates
  void _initializeOrderBookService() {
    // Listen to orderbook updates
    _orderBookSubscription = _orderBookService.orderBookStream.listen(
      (orderBookData) {
        debugPrint('[AppState] Received orderbook update for event: ${orderBookData.eventId}');
        // Update UI by notifying listeners
        notifyListeners();
      },
      onError: (error) {
        debugPrint('[AppState] OrderBook stream error: $error');
      },
    );

    // Listen to error updates
    _orderBookErrorSubscription = _orderBookService.errorStream.listen(
      (error) {
        debugPrint('[AppState] OrderBook service error: $error');
        // Handle error (could show snackbar, etc.)
      },
    );

    // Auto-connect when service is initialized
    _orderBookService.connect().catchError((error) {
      debugPrint('[AppState] Failed to connect to orderbook service: $error');
    });
  }

  @override
  void dispose() {
    // Clean up WebSocket connections
    _orderBookSubscription?.cancel();
    _orderBookErrorSubscription?.cancel();
    _orderBookService.dispose();
    super.dispose();
  }
}

enum WalletTransactionType { credit, debit }

class WalletTransaction {
  WalletTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    required this.status,
    this.paymentMethod,
    this.promoCode,
  });

  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final WalletTransactionType type;
  final String status;
  final String? paymentMethod;
  final String? promoCode;

  bool get isCredit => type == WalletTransactionType.credit;
}

enum OrderStage { placed, packed, shipped, delivered }

class OrderMilestone {
  OrderMilestone({required this.stage, this.completedAt});

  final OrderStage stage;
  DateTime? completedAt;

  bool get isCompleted => completedAt != null;
}

class Order {
  Order({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.total,
    required this.platformFee,
    required this.deliveryCharge,
    required this.timeline,
  });

  final String id;
  final DateTime createdAt;
  final List<CartItem> items;
  final double total;
  final double platformFee;
  final double deliveryCharge;
  final List<OrderMilestone> timeline;

  int get totalItems => items.fold<int>(0, (sum, item) => sum + item.quantity);

  OrderStage get currentStage {
    OrderMilestone? lastCompleted;
    for (final milestone in timeline) {
      if (milestone.isCompleted) {
        lastCompleted = milestone;
      } else {
        break;
      }
    }
    return lastCompleted?.stage ?? timeline.first.stage;
  }

  void markStageCompleted(OrderStage stage, {DateTime? timestamp}) {
    for (final milestone in timeline) {
      if (milestone.stage == stage) {
        milestone.completedAt = timestamp ?? DateTime.now();
        break;
      }
    }
  }

  void advanceToNextStage() {
    for (final milestone in timeline) {
      if (!milestone.isCompleted) {
        milestone.completedAt = DateTime.now();
        break;
      }
    }
  }
}



