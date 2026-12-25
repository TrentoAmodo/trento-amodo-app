import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthUser {
  final String email;
  final String token;
  final DateTime expiresAt;

  const AuthUser({required this.email, required this.token, required this.expiresAt});

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    email: json['email'] as String,
    token: json['token'] as String,
    expiresAt: DateTime.parse(json['expiresAt'] as String),
  );

  Map<String, String> toJson() => {
    'email': email,
    'token': token,
    'expiresAt': expiresAt.toIso8601String(),
  };
}

/// The signed in user (null for guests), kept across app restarts.
class AuthSession {
  static const _key = 'auth_user';
  static final user = ValueNotifier<AuthUser?>(null);

  static Future<void> restore() async {
    try {
      final stored = (await SharedPreferences.getInstance()).getString(_key);
      if (stored == null) return;
      final restored = AuthUser.fromJson(jsonDecode(stored));
      if (restored.expiresAt.isAfter(DateTime.now())) user.value = restored;
    } catch (_) {
      // Unreadable storage: continue as a guest.
    }
  }

  static Future<void> save(AuthUser value) async {
    user.value = value;
    await (await SharedPreferences.getInstance()).setString(_key, jsonEncode(value.toJson()));
  }

  static Future<void> clear() async {
    user.value = null;
    await (await SharedPreferences.getInstance()).remove(_key);
  }
}
