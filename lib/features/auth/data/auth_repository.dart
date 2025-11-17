import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/api_service.dart';
import 'models/user_model.dart';

class AuthOtpResponse {
  final int otp;
  final bool isNew;

  AuthOtpResponse({required this.otp, required this.isNew});
}

class AuthRepository {
  final ApiService apiService;

  AuthRepository({required this.apiService});

  Future<AuthOtpResponse> requestOtp(String phoneNumber) async {
    try {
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
    } catch (e) {
      // Re-throw with original error for better debugging
      rethrow;
    }
  }

  /// Verify OTP for a phone number
  /// Returns a map containing the token and user data
  /// Example: { token: string, user: User }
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
    if (token == null) throw Exception('Token not found in response');
    
    final userJson = data['user'];
    if (userJson == null) throw Exception('User data not found in response');
    
    final user = User.fromJson(userJson as Map<String, dynamic>);

    return {
      'token': token,
      'user': user,
    };
  }

  /// Update user profile. Requires Authorization header (token).
  /// Calls PUT /api/profile with body { firstName, dateofBirth, profilePic }
  Future<User> updateProfile({
    required String firstName,
    required String dateOfBirth,
    String? profilePic,
    String? token,
  }) async {
    try {
      // Get token from SharedPreferences if not provided
      String? authToken = token;
      if (authToken == null) {
        final prefs = await SharedPreferences.getInstance();
        authToken = prefs.getString('auth_token');
      }

      // Build headers
      final headers = <String, String>{};
      if (authToken != null && authToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $authToken';
      }

      print('[AuthRepository] Updating profile with firstName: $firstName, dateOfBirth: $dateOfBirth');

      // Prepare the request body according to the new API specification
      final requestBody = <String, dynamic>{
        'firstName': firstName,
        'dateofBirth': dateOfBirth,
      };

      // Add profilePic if provided
      if (profilePic != null && profilePic.isNotEmpty) {
        requestBody['profilePic'] = profilePic;
      }

      // API call using PUT method to /api/profile
      final json = await apiService.put('/api/profile', headers: headers, body: requestBody);

      if (json == null) {
        throw Exception('Empty response from profile update endpoint');
      }

      final bool status = json['status'] == true;
      if (!status) {
        throw Exception(json['message']?.toString() ?? 'Profile update failed');
      }

      final data = json['data'];
      if (data is! Map<String, dynamic>) {
        throw Exception('Invalid response format: data is not a map');
      }

      print('[AuthRepository] Profile updated successfully: ${json['message']}');
      return User.fromJson(data);
    } catch (e) {
      print('[AuthRepository] Profile update error: $e');
      throw Exception('Error updating profile: $e');
    }
  }

  /// Update complete user profile with all fields
  Future<User> updateFullProfile({
    required String role,
    required String name,
    required String email,
    required String phoneNumber,
    String? profilePic,
    String? token,
  }) async {
    final headers = <String, String>{};
    if (token != null) headers['Authorization'] = 'Bearer $token';

    final body = <String, dynamic>{
      'role': role,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
    };

    if (profilePic != null && profilePic.isNotEmpty) {
      body['profilePic'] = profilePic;
    }

    print('[AuthRepository] Updating profile with payload: $body');

    final json = await apiService.put('/api/profile', headers: headers, body: body);

    if (json == null) throw Exception('Empty response from profile endpoint');
    final bool status = json['status'] == true;
    if (!status) throw Exception(json['message']?.toString() ?? 'Profile update failed');

    final data = json['data'];
    if (data is! Map<String, dynamic>) throw Exception('Invalid response format: data is not a map');
    
    print('[AuthRepository] Profile updated successfully');
    return User.fromJson(data);
  }

 
  Future<Map<String, dynamic>> getProfile({String? token}) async {
    final headers = <String, String>{};
    if (token != null) headers['Authorization'] = 'Bearer $token';

    final json = await apiService.get('/api/profile', headers: headers);
    if (json == null) throw Exception('Empty response from get profile endpoint');
    final bool status = json['status'] == true;
    if (!status) throw Exception(json['message']?.toString() ?? 'Get profile failed');

    final data = json['data'];
    if (data is! Map<String, dynamic>) throw Exception('Invalid response format: data is not a map');
    
    return data;
  }
}
