import 'package:flutter/foundation.dart';
import '../wallet_repository.dart';
import '../models/wallet_model.dart';

class WalletService extends ChangeNotifier {
  final WalletRepository repository;
  
  bool _isLoading = false;
  String? _error;
  Wallet? _wallet;

  WalletService({required this.repository});

  bool get isLoading => _isLoading;
  String? get error => _error;
  Wallet? get wallet => _wallet;
  double get balance => _wallet?.balance ?? 0.0;
  List<WalletTransaction> get transactions => _wallet?.transactions ?? [];

  /// Load wallet data from server
  Future<void> loadWallet({String? token}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _wallet = await repository.getWallet(token: token);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _wallet = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh wallet data
  Future<void> refreshWallet({String? token}) async {
    try {
      _wallet = await repository.getWallet(token: token);
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  /// Add money to wallet
  Future<Map<String, dynamic>> addMoney({
    required double amount,
    required String description,
    String? token,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Amount must be greater than 0');
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await repository.addMoney(
        amount: amount,
        description: description,
        token: token,
      );
      
      // Update the wallet balance if we have wallet data
      if (_wallet != null) {
        _wallet = _wallet!.copyWith(
          balance: result['balance'] as double,
          updatedAt: DateTime.now(),
        );
      }
      
      _error = null;
      notifyListeners();
      
      // Refresh full wallet data to get updated transactions
      await refreshWallet(token: token);
      
      return result;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Withdraw money from wallet
  Future<void> withdrawMoney({
    required double amount,
    String? token,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Amount must be greater than 0');
    }

    if (_wallet != null && amount > _wallet!.balance) {
      throw Exception('Insufficient balance');
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _wallet = await repository.withdrawMoney(
        amount: amount,
        token: token,
      );
      _error = null;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Deduct money from wallet
  Future<Map<String, dynamic>> deductMoney({
    required double amount,
    required String description,
    String? token,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Amount must be greater than 0');
    }

    if (_wallet != null && amount > _wallet!.balance) {
      throw Exception('Insufficient balance');
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await repository.deductMoney(
        amount: amount,
        description: description,
        token: token,
      );
      
      // Update the wallet balance if we have wallet data
      if (_wallet != null) {
        _wallet = _wallet!.copyWith(
          balance: result['balance'] as double,
          updatedAt: DateTime.now(),
        );
      }
      
      _error = null;
      notifyListeners();
      
      // Refresh full wallet data to get updated transactions
      await refreshWallet(token: token);
      
      return result;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear wallet data (on logout)
  void clear() {
    _wallet = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  /// Get transactions filtered by type
  List<WalletTransaction> getTransactionsByType(String type) {
    return transactions.where((tx) => tx.type == type).toList();
  }

  /// Get credit transactions
  List<WalletTransaction> get creditTransactions {
    return transactions.where((tx) => tx.isCredit).toList();
  }

  /// Get debit transactions
  List<WalletTransaction> get debitTransactions {
    return transactions.where((tx) => tx.isDebit).toList();
  }
}
