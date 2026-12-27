import 'dart:convert';
import 'package:jwt_decoder/jwt_decoder.dart';

class JwtHelper {
  /// Decodes a JWT token and extracts the payload
  static Map<String, dynamic> decodeToken(String token) {
    try {
      // jwt_decoder devuelve directamente un Map<String, dynamic>
      final Map<String, dynamic> decoded = JwtDecoder.decode(token);
      return decoded;
    } catch (e) {
      print('[JwtHelper] Error decoding token: $e');
      return {};
    }
  }

  /// Extracts roles from JWT token
  static List<String> extractRolesFromToken(String token) {
    try {
      final decoded = decodeToken(token);
      final roles = decoded['roles'] as List<dynamic>?;

      if (roles != null) {
        return roles.map((e) => e.toString()).toList();
      }
      return [];
    } catch (e) {
      print('[JwtHelper] Error extracting roles: $e');
      return [];
    }
  }

  /// Extracts user email from JWT token
  static String? extractEmailFromToken(String token) {
    try {
      final decoded = decodeToken(token);
      return decoded['sub'] as String?;
    } catch (e) {
      print('[JwtHelper] Error extracting email: $e');
      return null;
    }
  }

  /// Extracts user ID from JWT token
  static int? extractUserIdFromToken(String token) {
    try {
      final decoded = decodeToken(token);

      final userId = decoded['user_id'];
      if (userId is int) return userId;
      if (userId is String) return int.tryParse(userId);
      return null;
    } catch (e) {
      print('[JwtHelper] Error extracting user ID: $e');
      return null;
    }
  }
}
