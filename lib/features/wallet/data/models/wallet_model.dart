import 'package:flutter/foundation.dart';

@immutable
class WalletTransaction {
  final String id;
  final String type; // CREDIT or DEBIT
  final double amount;
  final String description;
  final String? orderId;
  final DateTime createdAt;

  const WalletTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    this.orderId,
    required this.createdAt,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: json['_id'] as String,
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String? ?? '',
      orderId: json['orderId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'type': type,
        'amount': amount,
        'description': description,
        'orderId': orderId,
        'createdAt': createdAt.toIso8601String(),
      };

  bool get isCredit => type == 'CREDIT';
  bool get isDebit => type == 'DEBIT';
}

@immutable
class Wallet {
  final String id;
  final String userId;
  final double balance;
  final List<WalletTransaction> transactions;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Wallet({
    required this.id,
    required this.userId,
    required this.balance,
    required this.transactions,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['_id'] as String,
      userId: json['user'] as String,
      balance: (json['balance'] as num).toDouble(),
      transactions: (json['transactions'] as List?)
              ?.map((e) => WalletTransaction.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'user': userId,
        'balance': balance,
        'transactions': transactions.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  Wallet copyWith({
    double? balance,
    List<WalletTransaction>? transactions,
    DateTime? updatedAt,
  }) {
    return Wallet(
      id: id,
      userId: userId,
      balance: balance ?? this.balance,
      transactions: transactions ?? this.transactions,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
