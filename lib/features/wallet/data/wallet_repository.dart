import '../../../core/services/api_service.dart';
import 'models/wallet_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WalletRepository {
  final ApiService apiService;

  WalletRepository({required this.apiService});

  /// Get wallet details for the authenticated user
  /// GET /api/wallet
  /// Requires authentication token
  Future<Wallet> getWallet({String? token}) async {
    // Ensure we have an auth token
    if (token == null) {
      final prefs = await SharedPreferences.getInstance();
      token = prefs.getString('auth_token');
      if (token == null) {
        throw Exception('Authentication required');
      }
    }

    final headers = {
      'Authorization': 'Bearer $token',
    };

    final json = await apiService.get('/api/wallet', headers: headers);
    
    if (json == null) {
      throw Exception('Empty response from wallet endpoint');
    }
    
    final bool status = json['status'] == true;
    if (!status) {
      throw Exception(json['message']?.toString() ?? 'Get wallet failed');
    }

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid response format: data is not a map');
    }

    return Wallet.fromJson(data);
  }

  /// Add money to wallet
  /// POST /api/wallet/add
  /// Body: { amount: number, description: string }
  /// Returns updated balance and transaction reference
  Future<Map<String, dynamic>> addMoney({
    required double amount,
    required String description,
    String? token,
  }) async {
    if (token == null) {
      final prefs = await SharedPreferences.getInstance();
      token = prefs.getString('auth_token');
      if (token == null) {
        throw Exception('Authentication required');
      }
    }

    final headers = {
      'Authorization': 'Bearer $token',
    };

    final body = {
      'amount': amount,
      'description': description,
    };

    final json = await apiService.post(
      '/api/wallet/add',
      headers: headers,
      body: body,
    );

    if (json == null) {
      throw Exception('Empty response from add money endpoint');
    }

    final bool status = json['status'] == true;
    if (!status) {
      throw Exception(json['message']?.toString() ?? 'Add money failed');
    }

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid response format: data is not a map');
    }

    // Return the response data containing balance and txnRef
    return {
      'balance': (data['balance'] as num).toDouble(),
      'txnRef': data['txnRef']?.toString(),
      'message': json['message']?.toString() ?? 'Money credited successfully',
    };
  }

  /// Withdraw money from wallet (for future implementation)
  /// POST /api/wallet/withdraw
  Future<Wallet> withdrawMoney({
    required double amount,
    String? token,
  }) async {
    if (token == null) {
      final prefs = await SharedPreferences.getInstance();
      token = prefs.getString('auth_token');
      if (token == null) {
        throw Exception('Authentication required');
      }
    }

    final headers = {
      'Authorization': 'Bearer $token',
    };

    final body = {
      'amount': amount,
    };

    final json = await apiService.post(
      '/api/wallet/withdraw',
      headers: headers,
      body: body,
    );

    if (json == null) {
      throw Exception('Empty response from withdraw endpoint');
    }

    final bool status = json['status'] == true;
    if (!status) {
      throw Exception(json['message']?.toString() ?? 'Withdraw failed');
    }

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid response format: data is not a map');
    }

    return Wallet.fromJson(data);
  }

  /// Deduct money from wallet
  /// POST /api/wallet/deduct
  /// Body: { amount: number, description: string }
  /// Returns updated balance and transaction reference
  Future<Map<String, dynamic>> deductMoney({
    required double amount,
    required String description,
    String? token,
  }) async {
    if (token == null) {
      final prefs = await SharedPreferences.getInstance();
      token = prefs.getString('auth_token');
      if (token == null) {
        throw Exception('Authentication required');
      }
    }

    final headers = {
      'Authorization': 'Bearer $token',
    };

    final body = {
      'amount': amount,
      'description': description,
    };

    final json = await apiService.post(
      '/api/wallet/deduct',
      headers: headers,
      body: body,
    );

    if (json == null) {
      throw Exception('Empty response from deduct money endpoint');
    }

    final bool status = json['status'] == true;
    if (!status) {
      throw Exception(json['message']?.toString() ?? 'Deduct money failed');
    }

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid response format: data is not a map');
    }

    // Return the response data containing balance and txnRef
    return {
      'balance': (data['balance'] as num).toDouble(),
      'txnRef': data['txnRef']?.toString(),
      'message': json['message']?.toString() ?? 'Money debited successfully',
    };
  }
}
