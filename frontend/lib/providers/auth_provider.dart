import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  User? _user;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAdmin => _user?.role == 'admin' || _user?.email == 'admin@cinescope.local';

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.getCurrentUser();
      if (response['success'] == true && response['data'] != null) {
        _user = User.fromJson(response['data'] as Map<String, dynamic>);
        _isAuthenticated = true;
        _error = null;
      }
    } catch (_) {
      _isAuthenticated = false;
      _error = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> register({
    required String username,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.register(
        username: username,
        email: email,
        password: password,
      );

      if (response['success'] == true) {
        final data = response['data'] as Map<String, dynamic>;
        _user = User.fromJson(data['user'] as Map<String, dynamic>);
        _isAuthenticated = true;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['message'] as String?;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (_) {
      _error = 'Registration failed. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.login(
        email: email,
        password: password,
      );

      if (response['success'] == true) {
        final data = response['data'] as Map<String, dynamic>;
        _user = User.fromJson(data['user'] as Map<String, dynamic>);
        _isAuthenticated = true;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['message'] as String?;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (_) {
      _error = 'Login failed. Please check your credentials.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _apiService.logout();
    _user = null;
    _isAuthenticated = false;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  bool isInWatchlist(String movieId) {
    return _user?.watchlist.contains(movieId) ?? false;
  }

  void updateWatchlist(String movieId, bool add) {
    if (_user != null) {
      if (add) {
        _user!.watchlist.add(movieId);
      } else {
        _user!.watchlist.remove(movieId);
      }
      notifyListeners();
    }
  }
}
