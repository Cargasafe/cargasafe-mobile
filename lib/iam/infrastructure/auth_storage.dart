import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models/session.dart';
import '../domain/models/user.dart';

class AuthStorage {
  static const String _keyAccess = 'iam_access_token';
  static const String _keyRefresh = 'iam_refresh_token';
  static const String _keyExpiresAt = 'iam_expires_at';
  static const String _keyUser = 'iam_user';

  Future<void> saveSession(User? user, Session session) async {
    final prefs = await SharedPreferences.getInstance();

    // Session.accessToken is non-nullable, so always persist it
    await prefs.setString(_keyAccess, session.accessToken);

    if (session.refreshToken != null) {
      await prefs.setString(_keyRefresh, session.refreshToken!);
    }

    if (session.expiresAt != null) {
      await prefs.setString(
        _keyExpiresAt,
        session.expiresAt!.toIso8601String(),
      );
    }

    if (user != null) {
      final map = {
        'id': user.id,
        'email': user.email,
        'firstName': user.firstName,
        'lastName': user.lastName,
        'roles': user.roles,
      };
      await prefs.setString(_keyUser, jsonEncode(map));
    }
  }

  Future<Map<String, dynamic>?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_keyAccess);
    if (token == null) return null;

    final refresh = prefs.getString(_keyRefresh);
    final expiresStr = prefs.getString(_keyExpiresAt);
    DateTime? expiresAt;
    if (expiresStr != null) {
      try {
        expiresAt = DateTime.parse(expiresStr);
      } catch (_) {
        // Ignore parsing errors
      }
    }

    final userJson = prefs.getString(_keyUser);
    Map<String, dynamic>? userMap;
    if (userJson != null) {
      try {
        final decoded = jsonDecode(userJson);
        userMap = Map<String, dynamic>.from(decoded as Map);
      } catch (_) {
        // Ignore parsing errors
      }
    }

    return {
      'accessToken': token,
      'refreshToken': refresh,
      'expiresAt': expiresAt,
      'user': userMap,
    };
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyAccess);
    await prefs.remove(_keyRefresh);
    await prefs.remove(_keyExpiresAt);
    await prefs.remove(_keyUser);
  }
}
