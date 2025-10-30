import 'dart:convert';

import '../../../core/services/api_service.dart';
import 'models/address_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddressRepository {
  final ApiService apiService;

  AddressRepository({required this.apiService});


  Future<Address> addAddress({
    required String label,
    required String street,
    required String city,
    required String state,
    required String country,
    required String zip,
    Map<String, double>? location,
    String? token,
  }) async {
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

    final body = {
      'label': label,
      'street': street,
      'city': city,
      'state': state,
      'country': country,
      'zip': zip,
    };

    if (location != null) {
      body['location'] = jsonEncode(Location.fromLatLng(
        lat: location['lat'] ?? 0.0,
        lng: location['lng'] ?? 0.0,
      ));
    }

    final json = await apiService.post('/api/addresses', headers: headers, body: body);
    if (json == null) throw Exception('Empty response from add address endpoint');
    final bool status = json['status'] == true;
    if (!status) throw Exception(json['message']?.toString() ?? 'Add address failed');

    final data = json['data'];
    if (data is! Map<String, dynamic>) throw Exception('Invalid response format: data is not a map');

    return Address.fromJson(data);
  }

  Future<List<Address>> listAddresses({String? token}) async {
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

    try {
      final json = await apiService.get('/api/addresses', headers: headers);
      if (json == null) throw Exception('Empty response from list addresses endpoint');
      final bool status = json['status'] == true;
      if (!status) throw Exception(json['message']?.toString() ?? 'List addresses failed');

      final data = json['data'];
      if (data is List) {
        return data.map((item) => Address.fromJson(item as Map<String, dynamic>)).toList();
      }
      return <Address>[];
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('404') || msg.contains('No addresses found')) {
        return <Address>[];
      }
      rethrow;
    }
  }

  /// Update an existing address. PUT /api/addresses/:id
  /// Requires authentication token.
  Future<Address> updateAddress({
    required String id,
    required String label,
    required String street,
    required String city,
    required String state,
    required String country,
    required String zip,
    Map<String, double>? location,
    bool? isDefault,
    String? token,
  }) async {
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

    final body = {
      'label': label,
      'street': street,
      'city': city,
      'state': state,
      'country': country,
      'zip': zip,
    };

    if (location != null) {
      body['location'] = jsonEncode(Location.fromLatLng(
        lat: location['lat'] ?? 0.0,
        lng: location['lng'] ?? 0.0,
      ));
    }

    if (isDefault != null) {
      body['isDefault'] = isDefault.toString();
    }

    final json = await apiService.put(
      '/api/addresses/$id',
      headers: headers,
      body: body,
    );

    if (json == null) throw Exception('Empty response from update address endpoint');
    final bool status = json['status'] == true;
    if (!status) throw Exception(json['message']?.toString() ?? 'Update address failed');

    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid response format: data is not a map');
    }

    return Address.fromJson(data);
  }

  /// Delete an address. DELETE /api/addresses/:id
  /// Requires authentication token.
  Future<void> deleteAddress({
    required String id,
    String? token,
  }) async {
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

    final json = await apiService.delete(
      '/api/addresses/$id',
      headers: headers,
    );

    if (json == null) throw Exception('Empty response from delete address endpoint');
    final bool status = json['status'] == true;
    if (!status) {
      final message = json['message']?.toString() ?? 'Delete address failed';
      if (message.contains('not found')) {
        throw Exception('Address not found');
      }
      throw Exception(message);
    }
  }
}
