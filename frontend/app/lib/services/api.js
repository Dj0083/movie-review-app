import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:5000/api';

  // Get token from shared preferences
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Save token to shared preferences
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  // Get headers with auth token
  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // AUTH ENDPOINTS
  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        await _saveToken(data['data']['token']);
      }

      return data;
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        await _saveToken(data['data']['token']);
      }

      return data;
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: headers,
      );

      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  // MOVIE ENDPOINTS
  Future<Map<String, dynamic>> getMovies({
    String? search,
    String? genre,
    double? minRating,
    int? year,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
        if (search != null) 'search': search,
        if (genre != null) 'genre': genre,
        if (minRating != null) 'minRating': minRating.toString(),
        if (year != null) 'year': year.toString(),
      };

      final uri = Uri.parse('$baseUrl/movies').replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: await _getHeaders());

      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to get movies: $e');
    }
  }

  Future<Map<String, dynamic>> getMovie(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/movies/$id'),
        headers: await _getHeaders(),
      );

      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to get movie: $e');
    }
  }

  Future<Map<String, dynamic>> createMovie(Map<String, dynamic> movieData) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/movies'),
        headers: headers,
        body: jsonEncode(movieData),
      );

      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to create movie: $e');
    }
  }

  // REVIEW ENDPOINTS
  Future<Map<String, dynamic>> getMovieReviews(String movieId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/reviews/movie/$movieId'),
        headers: await _getHeaders(),
      );

      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to get reviews: $e');
    }
  }

  Future<Map<String, dynamic>> createReview({
    required String movieId,
    required int rating,
    required String comment,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/reviews/$movieId'),
        headers: headers,
        body: jsonEncode({
          'rating': rating,
          'comment': comment,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to create review: $e');
    }
  }

  Future<Map<String, dynamic>> updateReview({
    required String reviewId,
    required int rating,
    required String comment,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/reviews/$reviewId'),
        headers: headers,
        body: jsonEncode({
          'rating': rating,
          'comment': comment,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to update review: $e');
    }
  }

  Future<Map<String, dynamic>> deleteReview(String reviewId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/reviews/$reviewId'),
        headers: headers,
      );

      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to delete review: $e');
    }
  }

  Future<Map<String, dynamic>> likeReview(String reviewId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/reviews/$reviewId/like'),
        headers: headers,
      );

      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to like review: $e');
    }
  }

  Future<Map<String, dynamic>> dislikeReview(String reviewId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/reviews/$reviewId/dislike'),
        headers: headers,
      );

      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to dislike review: $e');
    }
  }

  // WATCHLIST ENDPOINTS
  Future<Map<String, dynamic>> addToWatchlist(String movieId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/users/watchlist/$movieId'),
        headers: headers,
      );

      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to add to watchlist: $e');
    }
  }

  Future<Map<String, dynamic>> removeFromWatchlist(String movieId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/users/watchlist/$movieId'),
        headers: headers,
      );

      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to remove from watchlist: $e');
    }
  }

  Future<Map<String, dynamic>> getWatchlist() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/users/watchlist'),
        headers: headers,
      );

      return jsonDecode(response.body);
    } catch (e) {
      throw Exception('Failed to get watchlist: $e');
    }
  }
}