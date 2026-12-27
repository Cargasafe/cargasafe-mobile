class Session {
  final String accessToken;
  final String? refreshToken;
  final DateTime? expiresAt;

  Session({required this.accessToken, this.refreshToken, this.expiresAt});
}
