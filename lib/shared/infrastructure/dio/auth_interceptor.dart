import 'package:dio/dio.dart';
import 'package:cargasafe/iam/infrastructure/auth_storage.dart';

class AuthInterceptor extends Interceptor {
  final AuthStorage _authStorage;

  AuthInterceptor(this._authStorage);

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      final session = await _authStorage.getSession();
      if (session != null && session['accessToken'] != null) {
        final token = session['accessToken'] as String;
        options.headers['Authorization'] = 'Bearer $token';
      }
    } catch (e) {
      // if token retrieval fails, continue without auth
    }
    return handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle 401 errors (unauthorized - token expired)
    if (err.response?.statusCode == 401) {
      // TODO: implement token refresh logic or redirect to login
    }
    return handler.next(err);
  }
}
