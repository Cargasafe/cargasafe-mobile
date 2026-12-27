import 'package:cargasafe/iam/infrastructure/auth_api.dart';
import 'package:cargasafe/iam/infrastructure/auth_response.dart';

class AuthRemoteDataSource {
  final AuthApi _api;

  AuthRemoteDataSource({AuthApi? api}) : _api = api ?? AuthApi();

  Future<AuthResponse> login(String email, String password) async {
    return await _api.login(email, password);
  }

  Future<AuthResponse> register(Map<String, dynamic> payload) async {
    return await _api.register(payload);
  }

  Future<void> logout(String token) async {
    return await _api.logout(token);
  }

  Future<void> sendPasswordRecovery(String email) async {
    return await _api.sendPasswordRecovery(email);
  }

  Future<void> verifyOtp(String email, String code) async {
    return await _api.verifyOtp(email, code);
  }

  Future<void> resetPassword(String email, String newPassword, String otpOrToken) async {
    return await _api.resetPassword(email, newPassword, otpOrToken);
  }
}
