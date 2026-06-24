import 'dart:convert';
import 'package:amplify_auth_cognito/amplify_auth_cognito.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:http/http.dart' as http;
import '../constants/app_config.dart';

/// HTTP client for calling the NexaGrow Next.js API.
/// Automatically attaches the Cognito ID token as a Bearer token.
class ApiService {
  static String get _baseUrl => AppConfig.apiUrl;

  static Future<Map<String, String>> get _authHeaders async {
    String? token;
    try {
      final session =
          await Amplify.Auth.fetchAuthSession() as CognitoAuthSession;
      token = session.userPoolTokensResult.value?.idToken.raw;
    } catch (_) {}
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<List<Map<String, dynamic>>> getList(
    String path, {
    Map<String, String>? queryParams,
  }) async {
    final uri =
        Uri.parse('$_baseUrl$path').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: await _authHeaders);
    if (response.statusCode >= 400) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      throw ApiException(
          data['error'] as String? ?? 'Request failed', response.statusCode);
    }
    return List<Map<String, dynamic>>.from(jsonDecode(response.body) as List);
  }

  static Future<Map<String, dynamic>> getMap(
    String path, {
    Map<String, String>? queryParams,
  }) async {
    final uri =
        Uri.parse('$_baseUrl$path').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: await _authHeaders);
    if (response.statusCode >= 400) {
      final error = _parseError(response.body);
      throw ApiException(error, response.statusCode);
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // Alias kept for backwards compatibility
  static Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParams,
  }) =>
      getMap(path, queryParams: queryParams);

  static Future<Map<String, dynamic>> post(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final response = await http.post(uri,
        headers: await _authHeaders, body: jsonEncode(body));
    if (response.statusCode >= 400) {
      throw ApiException(_parseError(response.body), response.statusCode);
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> put(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final response = await http.put(uri,
        headers: await _authHeaders, body: jsonEncode(body));
    if (response.statusCode >= 400) {
      throw ApiException(_parseError(response.body), response.statusCode);
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> patch(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final response = await http.patch(uri,
        headers: await _authHeaders, body: jsonEncode(body));
    if (response.statusCode >= 400) {
      throw ApiException(_parseError(response.body), response.statusCode);
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static String _parseError(String body) {
    try {
      final data = jsonDecode(body) as Map<String, dynamic>;
      return data['error'] as String? ?? 'Request failed';
    } catch (_) {
      return 'Request failed';
    }
  }

  static Future<void> delete(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final request = http.Request('DELETE', uri);
    request.headers.addAll(await _authHeaders);
    if (body != null) request.body = jsonEncode(body);
    final streamed = await request.send();
    if (streamed.statusCode >= 400) {
      final responseBody = await streamed.stream.bytesToString();
      final data = jsonDecode(responseBody) as Map<String, dynamic>;
      throw ApiException(
          data['error'] as String? ?? 'Request failed', streamed.statusCode);
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  const ApiException(this.message, this.statusCode);

  @override
  String toString() => 'ApiException($statusCode): $message';
}
