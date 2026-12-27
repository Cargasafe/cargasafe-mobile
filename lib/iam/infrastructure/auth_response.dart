class AuthResponse {
  final String accessToken;
  final String? refreshToken;
  final int? expiresIn;
  final Map<String, dynamic>? user;

  AuthResponse({
    required this.accessToken,
    this.refreshToken,
    this.expiresIn,
    this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['accessToken'] ?? json['access_token'] ?? '',
      refreshToken: json['refreshToken'] ?? json['refresh_token'],
      expiresIn: json['expiresIn'] ?? json['expires_in'],
      user: json['user'] as Map<String, dynamic>?,
    );
  }
}
