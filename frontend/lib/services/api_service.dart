import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';

class ApiService {
  static const String baseUrl = String.fromEnvironment(
    'CINESCOPE_API_BASE',
    defaultValue: 'http://10.0.2.2:5000',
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

    final text = res.body;
    final data = text.isEmpty ? <String, dynamic>{} : jsonDecode(text) as Map<String, dynamic>;
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final token = (data['data'] is Map) ? (data['data']['token'] as String?) : null;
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

  // Movies
  Future<Map<String, dynamic>> getMovie(String id) async {
    return _request('/api/movies/$id');
  }

  Future<List<Map<String, dynamic>>> listMoviesRaw() async {
    final res = await _request('/api/movies');
    final data = res['data'];
    if (res['success'] == true && data is List) return data.cast<Map<String, dynamic>>();
    return <Map<String, dynamic>>[];
  }

  // Reviews
  Future<Map<String, dynamic>> getReviews(String movieId) async {
    return _request('/api/reviews/movie/$movieId');
  }

  Future<Map<String, dynamic>> addReview({
    required String movieId,
    required int rating,
    required String comment,
  }) async {
    return _request('/api/reviews/movie/$movieId', method: 'POST', body: {
      'rating': rating,
      'comment': comment,
    });
  }

  Future<Map<String, dynamic>> likeReview(String reviewId) async {
    return _request('/api/reviews/$reviewId/like', method: 'POST');
  }

  Future<Map<String, dynamic>> dislikeReview(String reviewId) async {
    return _request('/api/reviews/$reviewId/dislike', method: 'POST');
  }

  // Admin - Users
  Future<List<Map<String, dynamic>>> getUsers() async {
    final res = await _request('/api/users');
    final data = res['data'];
    if (res['success'] == true && data is List) {
      return data.cast<Map<String, dynamic>>();
    }
    return <Map<String, dynamic>>[];
  }

  Future<Map<String, dynamic>> updateUserRole({
    required String userId,
    required String role,
  }) async {
    return _request('/api/users/$userId/role',
        method: 'PATCH', body: {'role': role});
  }

  // Admin - Movies CRUD (multipart)
  Future<Map<String, dynamic>> createMovie({
    required String title,
    required String description,
    required String genreCsv,
    required int releaseYear,
    required String director,
    required String castCsv,
    required int duration,
    String? posterPath,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final uri = Uri.parse('$baseUrl/api/movies');
    final req = http.MultipartRequest('POST', uri);
    if (token != null) req.headers['Authorization'] = 'Bearer $token';
    req.fields.addAll({
      'title': title,
      'description': description,
      'genre': genreCsv,
      'releaseYear': releaseYear.toString(),
      'director': director,
      'cast': castCsv,
      'duration': duration.toString(),
    });
    if (posterPath != null && posterPath.isNotEmpty && File(posterPath).existsSync()) {
      req.files.add(await http.MultipartFile.fromPath('poster', posterPath));
    }
    final res = await http.Response.fromStream(await req.send());
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateMovie({
    required String id,
    required String title,
    required String description,
    required String genreCsv,
    required int releaseYear,
    required String director,
    required String castCsv,
    required int duration,
    String? posterPath,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final uri = Uri.parse('$baseUrl/api/movies/$id');
    final req = http.MultipartRequest('PUT', uri);
    if (token != null) req.headers['Authorization'] = 'Bearer $token';
    req.fields.addAll({
      'title': title,
      'description': description,
      'genre': genreCsv,
      'releaseYear': releaseYear.toString(),
      'director': director,
      'cast': castCsv,
      'duration': duration.toString(),
    });
    if (posterPath != null && posterPath.isNotEmpty && File(posterPath).existsSync()) {
      req.files.add(await http.MultipartFile.fromPath('poster', posterPath));
    }
    final res = await http.Response.fromStream(await req.send());
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> deleteMovie(String id) async {
    return _request('/api/movies/$id', method: 'DELETE');
  }
}
