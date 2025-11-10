import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => 'ApiException: $message';
}

class ApiService {
  final String baseUrl;
  final Map<String, String> defaultHeaders;
  final bool enableLogging;

  ApiService({
    this.baseUrl = 'https://api.example.com',
    this.defaultHeaders = const {
      'Content-Type': 'application/json',
    },
    this.enableLogging = false,
  });

  Future<dynamic> get(String path, {Map<String, String>? headers}) async {
    final uri = Uri.parse('$baseUrl$path');
    final combinedHeaders = {...defaultHeaders, ...?headers};
    final sw = Stopwatch()..start();
    try {
      if (enableLogging) {
        developer.log('API GET -> $uri', name: 'ApiService');
        developer.log('Headers: ${jsonEncode(combinedHeaders)}', name: 'ApiService');
      }
      final response = await http.get(uri, headers: combinedHeaders);
      sw.stop();
      if (enableLogging) {
        developer.log('Response (${sw.elapsedMilliseconds}ms) [${response.statusCode}]: ${response.body}', name: 'ApiService');
      }
      return _handleResponse(response);
    } catch (e, st) {
      sw.stop();
      if (enableLogging) {
        developer.log('GET ERROR (${sw.elapsedMilliseconds}ms): $e', name: 'ApiService', error: e, stackTrace: st);
      }
      rethrow;
    }
  }

  Future<dynamic> post(String path, {Map<String, String>? headers, dynamic body}) async {
    final uri = Uri.parse('$baseUrl$path');
    final combinedHeaders = {...defaultHeaders, ...?headers};
    final encodedBody = body != null ? jsonEncode(body) : null;
    final sw = Stopwatch()..start();
    try {
      if (enableLogging) {
        developer.log('API POST -> $uri', name: 'ApiService');
        developer.log('Headers: ${jsonEncode(combinedHeaders)}', name: 'ApiService');
        developer.log('Body: ${encodedBody ?? '<empty>'}', name: 'ApiService');
      }
      final response = await http.post(
        uri,
        headers: combinedHeaders,
        body: encodedBody,
      );
      sw.stop();
      if (enableLogging) {
        developer.log('Response (${sw.elapsedMilliseconds}ms) [${response.statusCode}]: ${response.body}', name: 'ApiService');
      }
      return _handleResponse(response);
    } catch (e, st) {
      sw.stop();
      if (enableLogging) {
        developer.log('POST ERROR (${sw.elapsedMilliseconds}ms): $e', name: 'ApiService', error: e, stackTrace: st);
      }
      rethrow;
    }
  }

  Future<dynamic> delete(String path, {Map<String, String>? headers}) async {
    final uri = Uri.parse('$baseUrl$path');
    final combinedHeaders = {...defaultHeaders, ...?headers};
    final sw = Stopwatch()..start();
    try {
      if (enableLogging) {
        developer.log('API DELETE -> $uri', name: 'ApiService');
        developer.log('Headers: ${jsonEncode(combinedHeaders)}', name: 'ApiService');
      }
      final response = await http.delete(uri, headers: combinedHeaders);
      sw.stop();
      if (enableLogging) {
        developer.log('Response (${sw.elapsedMilliseconds}ms) [${response.statusCode}]: ${response.body}', name: 'ApiService');
      }
      return _handleResponse(response);
    } catch (e, st) {
      sw.stop();
      if (enableLogging) {
        developer.log('DELETE ERROR (${sw.elapsedMilliseconds}ms): $e', name: 'ApiService', error: e, stackTrace: st);
      }
      rethrow;
    }
  }

  Future<dynamic> put(String path, {Map<String, String>? headers, dynamic body}) async {
    final uri = Uri.parse('$baseUrl$path');
    final combinedHeaders = {...defaultHeaders, ...?headers};
    final encodedBody = body != null ? jsonEncode(body) : null;
    final sw = Stopwatch()..start();
    try {
      if (enableLogging) {
        developer.log('API PUT -> $uri', name: 'ApiService');
        developer.log('Headers: ${jsonEncode(combinedHeaders)}', name: 'ApiService');
        developer.log('Body: ${encodedBody ?? '<empty>'}', name: 'ApiService');
      }
      final response = await http.put(
        uri,
        headers: combinedHeaders,
        body: encodedBody,
      );
      sw.stop();
      if (enableLogging) {
        developer.log('Response (${sw.elapsedMilliseconds}ms) [${response.statusCode}]: ${response.body}', name: 'ApiService');
      }
      return _handleResponse(response);
    } catch (e, st) {
      sw.stop();
      if (enableLogging) {
        developer.log('PUT ERROR (${sw.elapsedMilliseconds}ms): $e', name: 'ApiService', error: e, stackTrace: st);
      }
      rethrow;
    }
  }

  Future<dynamic> patch(String path, {Map<String, String>? headers, dynamic body}) async {
    final uri = Uri.parse('$baseUrl$path');
    final combinedHeaders = {...defaultHeaders, ...?headers};
    final encodedBody = body != null ? jsonEncode(body) : null;
    final sw = Stopwatch()..start();
    try {
      if (enableLogging) {
        developer.log('API PATCH -> $uri', name: 'ApiService');
        developer.log('Headers: ${jsonEncode(combinedHeaders)}', name: 'ApiService');
        developer.log('Body: ${encodedBody ?? '<empty>'}', name: 'ApiService');
      }
      final response = await http.patch(
        uri,
        headers: combinedHeaders,
        body: encodedBody,
      );
      sw.stop();
      if (enableLogging) {
        developer.log('Response (${sw.elapsedMilliseconds}ms) [${response.statusCode}]: ${response.body}', name: 'ApiService');
      }
      return _handleResponse(response);
    } catch (e, st) {
      sw.stop();
      if (enableLogging) {
        developer.log('PATCH ERROR (${sw.elapsedMilliseconds}ms): $e', name: 'ApiService', error: e, stackTrace: st);
      }
      rethrow;
    }
  }

  dynamic _handleResponse(http.Response response) {
    final status = response.statusCode;
    
    // Success responses (2xx)
    if (status >= 200 && status < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }
    
    // Special handling for 404 - try to parse JSON response first
    if (status == 404) {
      try {
        final errorJson = jsonDecode(response.body);
        // If it's a valid JSON with status and message, return it
        // This allows the repository to handle "no data" scenarios gracefully
        if (errorJson is Map && errorJson.containsKey('status')) {
          return errorJson;
        }
      } catch (_) {
        // If JSON parsing fails, throw standard error
      }
    }
    
    // Try to parse error response as JSON for better error messages
    try {
      final errorJson = jsonDecode(response.body);
      if (errorJson is Map && errorJson.containsKey('message')) {
        throw ApiException('HTTP ${response.statusCode}: ${errorJson['message']}');
      }
    } catch (e) {
      // If JSON parsing fails or already threw ApiException, continue
      if (e is ApiException) rethrow;
    }
    
    throw ApiException('HTTP ${response.statusCode}: ${response.body}');
  }
}
