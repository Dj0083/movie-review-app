import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = String.fromEnvironment(
    'CINESCOPE_API_BASE',
    defaultValue: 'http://10.0.2.2:5000', // Android emulator localhost
  );

  Future<Map<String, dynamic>> _request(
    String path, {
    String method = 'GET',
    Map<String, String>? headers,
    Map<String, dynamic>? body,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final uri = Uri.parse('$baseUrl$path');

    final mergedHeaders = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
      ...?headers,
    };

    http.Response res;
    switch (method) {
      case 'POST':
        res = await http.post(uri, headers: mergedHeaders, body: jsonEncode(body ?? {}));
        break;
      case 'PUT':
        res = await http.put(uri, headers: mergedHeaders, body: jsonEncode(body ?? {}));
        break;
      case 'DELETE':
        res = await http.delete(uri, headers: mergedHeaders);
        break;
      default:
        res = await http.get(uri, headers: mergedHeaders);
    }

    final data = jsonDecode(res.body.isEmpty ? '{}' : res.body) as Map<String, dynamic>;
    if (res.statusCode >= 200 && res.statusCode < 300) {
      // Store token if present
      final token = data['data']?['token'] as String?;
      if (token != null) {
        await prefs.setString('token', token);
      }
      return data;
    }
    return {
      'success': false,
      'message': data['message'] ?? 'Request failed (${res.statusCode})',
    };
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
  }) async {
    return _request('/api/auth/register', method: 'POST', body: {
      'username': username,
      'email': email,
      'password': password,
    });
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    return _request('/api/auth/login', method: 'POST', body: {
      'email': email,
      'password': password,
    });
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    return _request('/api/auth/me');
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }
}
