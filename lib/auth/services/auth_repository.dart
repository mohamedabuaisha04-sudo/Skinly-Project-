import 'dart:convert';
import 'dart:io';
import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/app_env.dart';
import '../../model/user_dm.dart';

class AuthException implements Exception {
  final String message;

  AuthException(this.message);

  @override
  String toString() => message;
}

class AuthRepository {
  AuthRepository._();

  static final AuthRepository instance = AuthRepository._();

  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';
  static const _requestTimeout = Duration(seconds: 15);

  Uri _uri(String path) => Uri.parse('${AppEnv.baseUrl}$path');

  String get _networkErrorMessage =>
      'Cannot reach server at ${AppEnv.baseUrl}. Make sure the backend is running and API_BASE_URL is correct.';

  Future<http.Response> _safeRequest(
    Future<http.Response> Function() request,
  ) async {
    try {
      return await request().timeout(_requestTimeout);
    } on SocketException {
      throw AuthException(_networkErrorMessage);
    } on TimeoutException {
      throw AuthException(
        'Request timed out. Please check your connection and try again.',
      );
    } on HttpException {
      throw AuthException(_networkErrorMessage);
    }
  }

  Future<Map<String, dynamic>> _post(
    String path, {
    required Map<String, dynamic> body,
    String? token,
  }) async {
    final response = await _safeRequest(
      () => http.post(
        _uri(path),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      ),
    );

    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> _get(String path, {String? token}) async {
    final response = await _safeRequest(
      () => http.get(
        _uri(path),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ),
    );

    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> _delete(String path, {String? token}) async {
    final response = await _safeRequest(
      () => http.delete(
        _uri(path),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ),
    );

    return _parseResponse(response);
  }

  Map<String, dynamic> _parseResponse(http.Response response) {
    Map<String, dynamic> decoded = <String, dynamic>{};
    if (response.body.isNotEmpty) {
      try {
        decoded = jsonDecode(response.body) as Map<String, dynamic>;
      } on FormatException {
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw AuthException(
            'Server error (${response.statusCode}). Please try again.',
          );
        }
        throw AuthException('Invalid response from server');
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthException(
        decoded['message']?.toString() ?? 'Something went wrong',
      );
    }

    return decoded;
  }

  Future<void> _saveSession(String token, Map<String, dynamic> userJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(userJson));

    UserDM.currentUser = UserDM.fromJson(userJson);
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    UserDM.currentUser = null;
  }

  Future<UserDM> login({
    required String email,
    required String password,
  }) async {
    final data = await _post(
      '/api/auth/login',
      body: {'email': email.trim(), 'password': password},
    );

    final token = data['token']?.toString();
    final userMap = data['user'] as Map<String, dynamic>?;

    if (token == null || userMap == null) {
      throw AuthException('Invalid response from server');
    }

    await _saveSession(token, userMap);
    return UserDM.currentUser!;
  }

  Future<String> requestPasswordReset({required String email}) async {
    final data = await _post(
      '/api/auth/forgot-password',
      body: {'email': email.trim()},
    );

    return data['demoCode']?.toString() ?? '';
  }

  Future<void> verifyResetCode({
    required String email,
    required String code,
  }) async {
    await _post(
      '/api/auth/verify-reset-code',
      body: {'email': email.trim(), 'code': code.trim()},
    );
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
    required String confirmPassword,
  }) async {
    await _post(
      '/api/auth/reset-password',
      body: {
        'email': email.trim(),
        'code': code.trim(),
        'password': password,
        'confirmPassword': confirmPassword,
      },
    );
  }

  Future<UserDM> register({
    required String name,
    required String email,
    required String password,
    String role = 'patient',
  }) async {
    final data = await _post(
      '/api/auth/register',
      body: {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
        'role': role,
      },
    );

    final token = data['token']?.toString();
    final userMap = data['user'] as Map<String, dynamic>?;

    if (token == null || userMap == null) {
      throw AuthException('Invalid response from server');
    }

    await _saveSession(token, userMap);
    return UserDM.currentUser!;
  }

  Future<UserDM?> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);

    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final data = await _get('/api/auth/me', token: token);
      final userMap = data['user'] as Map<String, dynamic>?;
      if (userMap == null) {
        await _clearSession();
        return null;
      }

      await _saveSession(token, userMap);
      return UserDM.currentUser;
    } catch (_) {
      await _clearSession();
      return null;
    }
  }

  Future<void> logout() async {
    await _clearSession();
  }

  Future<void> deleteAccount() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token == null || token.isEmpty) throw AuthException('Not authenticated');

    await _delete('/api/auth/delete-account', token: token);
    await _clearSession();
  }
}
