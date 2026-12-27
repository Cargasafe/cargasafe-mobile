import '../../domain/models/user.dart';
import '../../domain/models/session.dart';
import '../auth_assembler.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepository {
  final AuthRemoteDataSource _remote;

  AuthRepository({AuthRemoteDataSource? remote}) : _remote = remote ?? AuthRemoteDataSource();

  Future<Map<String, dynamic>> login(String email, String password) async {
    final resp = await _remote.login(email, password);
    final user = AuthAssembler.userFromResponse(resp);
    final session = AuthAssembler.sessionFromResponse(resp);

    return {'user': user, 'session': session};
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> payload) async {
    final resp = await _remote.register(payload);
    final user = AuthAssembler.userFromResponse(resp);
    final session = AuthAssembler.sessionFromResponse(resp);

    return {'user': user, 'session': session};
  }

  Future<bool> sendPasswordRecovery(String email) async {
    await _remote.sendPasswordRecovery(email);
    return true;
  }

  Future<bool> verifyOtp(String email, String code) async {
    await _remote.verifyOtp(email, code);
    return true;
  }

  Future<bool> resetPassword(String email, String newPassword, String otpOrToken) async {
    await _remote.resetPassword(email, newPassword, otpOrToken);
    return true;
  }

  Future<void> logout(String token) async {
    await _remote.logout(token);
  }
}
