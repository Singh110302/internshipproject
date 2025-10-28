import '../../../core/services/api_service.dart';

class AuthOtpResponse {
  final int otp;
  final bool isNew;

  AuthOtpResponse({required this.otp, required this.isNew});
}

class AuthRepository {
  final ApiService apiService;

  AuthRepository({required this.apiService});

  /// Requests an OTP for the given phone number.
  /// Calls POST /api/auth/login with body { "phoneNumber": "..." }
  Future<AuthOtpResponse> requestOtp(String phoneNumber) async {
    final json = await apiService.post('/api/auth/login', body: {
      'phoneNumber': phoneNumber,
    });

    if (json == null) {
      throw Exception('Empty response from auth endpoint');
    }

    final bool status = json['status'] == true;
    if (!status) {
      final msg = json['message']?.toString() ?? 'Unknown error from auth';
      throw Exception(msg);
    }

    final data = json['data'] ?? {};
    final otp = data['otp'] is num ? (data['otp'] as num).toInt() : int.tryParse(data['otp']?.toString() ?? '') ?? 0;
    final isNew = data['isNew'] == true;

    return AuthOtpResponse(otp: otp, isNew: isNew);
  }

  /// Verify OTP for a phone number. Calls POST /api/auth/otp/verify
  /// Returns a map with 'user' and 'token' on success.
  Future<Map<String, dynamic>> verifyOtp(String phoneNumber, int otp) async {
    final json = await apiService.post('/api/auth/otp/verify', body: {
      'phoneNumber': phoneNumber,
      'otp': otp,
    });

    if (json == null) throw Exception('Empty response from verify endpoint');
    final bool status = json['status'] == true;
    if (!status) {
      throw Exception(json['message']?.toString() ?? 'OTP verify failed');
    }

    final data = json['data'] ?? {};
    final token = data['token']?.toString();
    final user = data['user'] is Map ? Map<String, dynamic>.from(data['user'] as Map) : <String, dynamic>{};

    return {
      'token': token,
      'user': user,
    };
  }

  /// Update user profile. Requires Authorization header (token).
  /// Calls POST /api/profile with body { firstName, dateofBirth }
  Future<Map<String, dynamic>> updateProfile(String firstName, String dateOfBirth, {String? token}) async {
    final headers = <String, String>{};
    if (token != null) headers['Authorization'] = 'Bearer $token';

    final json = await apiService.post('/api/profile', headers: headers, body: {
      'firstName': firstName,
      'dateofBirth': dateOfBirth,
    });

    if (json == null) throw Exception('Empty response from profile endpoint');
    final bool status = json['status'] == true;
    if (!status) throw Exception(json['message']?.toString() ?? 'Profile update failed');

    final data = json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : <String, dynamic>{};
    return data;
  }

  /// Fetch current user profile. Calls GET /api/profile with optional Authorization header.
  /// Returns the `data` object from the response as a Map.
  Future<Map<String, dynamic>> getProfile({String? token}) async {
    final headers = <String, String>{};
    if (token != null) headers['Authorization'] = 'Bearer $token';

    final json = await apiService.get('/api/profile', headers: headers);
    if (json == null) throw Exception('Empty response from get profile endpoint');
    final bool status = json['status'] == true;
    if (!status) throw Exception(json['message']?.toString() ?? 'Get profile failed');

    final data = json['data'] is Map ? Map<String, dynamic>.from(json['data'] as Map) : <String, dynamic>{};
    return data;
  }
}
