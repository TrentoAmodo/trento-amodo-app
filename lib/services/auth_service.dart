import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'auth_session.dart';

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  AuthService({
    http.Client? client,
    this.baseUrl = const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://trento-amodo-api.briansivieri.com',
    ),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Future<AuthUser> login(String email, String password) async => AuthUser.fromJson(
    jsonDecode((await _post('login', {'email': email, 'password': password})).body),
  );

  Future<AuthUser> register(String email, String password) async => AuthUser.fromJson(
    jsonDecode((await _post('register', {'email': email, 'password': password})).body),
  );

  Future<void> forgotPassword(String email) =>
      _post('forgot-password', {'email': email});

  Future<void> resetPassword(String email, String code, String newPassword) =>
      _post('reset-password', {
        'email': email,
        'code': code,
        'newPassword': newPassword,
      });

  Future<void> logout(String token) =>
      _post('logout', const {}, token: token);

  Future<http.Response> _post(
    String path,
    Map<String, String> body, {
    String? token,
  }) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('$baseUrl/Auth/$path'),
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw const AuthException('Cannot reach the server. Check your connection.');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) return response;
    throw AuthException(switch (response.statusCode) {
      400 => path == 'reset-password'
          ? 'Invalid or expired code.'
          : 'Please check the details you entered.',
      401 => 'Wrong e-mail or password.',
      409 => 'An account with this e-mail already exists.',
      429 => 'Too many attempts. Please wait a minute.',
      _ => 'Something went wrong (${response.statusCode}).',
    });
  }
}
