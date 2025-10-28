import '../../../core/services/api_service.dart';

class AddressRepository {
  final ApiService apiService;

  AddressRepository({required this.apiService});

  /// Add an address on server. POST /api/addresses
  /// Expects body: { label, street, city, state, country, zip, location: {lat,lng} }
  Future<Map<String, dynamic>> addAddress({
    required String label,
    required String street,
    required String city,
    required String state,
    required String country,
    required String zip,
    Map<String, double>? location,
    String? token,
  }) async {
    final headers = <String, String>{};
    if (token != null && token.isNotEmpty) headers['Authorization'] = 'Bearer $token';

    // Validate and format location
    final locationMap = location != null ? {
      'latitude': location['latitude'],
      'longitude': location['longitude']
    } : null;

    final body = {
      'label': label,
      'street': street,
      'city': city,
      'state': state,
      'country': country,
      'zip': zip,
      if (locationMap != null) 'location': locationMap,
    };

    final json = await apiService.post('/api/addresses', headers: headers, body: body);
    if (json == null) throw Exception('Empty response from add address endpoint');
    final bool status = json['status'] == true;
    if (!status) throw Exception(json['message']?.toString() ?? 'Add address failed');

    final data = json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : <String, dynamic>{};
    return data;
  }

  /// List addresses for the authenticated user. GET /api/addresses
  Future<List<Map<String, dynamic>>> listAddresses({String? token}) async {
    final headers = <String, String>{};
    if (token != null && token.isNotEmpty) headers['Authorization'] = 'Bearer $token';
    try {
      final json = await apiService.get('/api/addresses', headers: headers);
      if (json == null) throw Exception('Empty response from list addresses endpoint');
      final bool status = json['status'] == true;
      if (!status) throw Exception(json['message']?.toString() ?? 'List addresses failed');

      final data = json['data'];
      if (data is List) {
        return data.map((e) => e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{}).toList();
      }
      return <Map<String, dynamic>>[];
    } catch (e) {
      // The API returns 404 with message "No addresses found" when the user has none.
      // Treat that as an empty list instead of an error so UI can handle it gracefully.
      final msg = e?.toString() ?? '';
      if (msg.contains('404') || msg.contains('No addresses found')) {
        return <Map<String, dynamic>>[];
      }
      rethrow;
    }
  }
}
