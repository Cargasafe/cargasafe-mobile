import '../domain/models/session.dart';
import '../domain/models/user.dart';
import 'auth_response.dart';
import '../../shared/helpers/jwt_helper.dart';

class AuthAssembler {
  static User userFromResponse(AuthResponse r) {
    final data = r.user ?? {};
    
    // Try to extract roles from the JWT token if not in user data
    List<String> roles = (data['roles'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [];
    
    if (roles.isEmpty && r.accessToken.isNotEmpty) {
      roles = JwtHelper.extractRolesFromToken(r.accessToken);
      print('[AuthAssembler] Extracted roles from JWT: $roles');
    }
    
    // Try to extract user info from JWT if not in user data
    String email = data['email']?.toString() ?? '';
    if (email.isEmpty) {
      email = JwtHelper.extractEmailFromToken(r.accessToken) ?? '';
      print('[AuthAssembler] Extracted email from JWT: $email');
    }
    
    return User(
      id: data['id']?.toString() ?? '',
      email: email,
      firstName: data['firstName']?.toString(),
      lastName: data['lastName']?.toString(),
      roles: roles,
    );
  }

  static Session sessionFromResponse(AuthResponse r) {
    final expiresAt = r.expiresIn != null
        ? DateTime.now().add(Duration(seconds: r.expiresIn!))
        : null;

    return Session(
      accessToken: r.accessToken,
      refreshToken: r.refreshToken,
      expiresAt: expiresAt,
    );
  }
}
