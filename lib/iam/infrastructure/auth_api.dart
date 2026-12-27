import 'package:dio/dio.dart';
import 'package:cargasafe/shared/core/app_config.dart';
import 'auth_response.dart';

class AuthApi {
  final Dio _dio;

  // This must match the route exposed by the API Gateway:
  //   /api/v1/authentication/**
  final String _endpoint = '/authentication';
  final String baseUrl = AppConfig.baseUrl;

  AuthApi()
      : _dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.baseUrl,
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  String get _authBase => '$baseUrl$_endpoint';

  Future<AuthResponse> login(String email, String password) async {
    try {
      // Backend expects /authentication/sign-in
      final response = await _dio.post(
        '$_authBase/sign-in',
        data: {
          'email': email,
          'password': password,
        },
      );
      print('[AuthApi] Login response: ${response.data}');
      return AuthResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      print('[AuthApi] Login error: ${e.response?.data}');
      final status = e.response?.statusCode;
      if (status == 400 || status == 401) {
        throw Exception('Invalid email or password');
      }
      if (status == 404) {
        throw Exception(
          'Authentication endpoint not found. Check base URL and API Gateway route.',
        );
      }
      throw Exception('Unable to login. Please try again later.');
    }
  }

  Future<AuthResponse> register(Map<String, dynamic> payload) async {
    try {
      // Backend expects /authentication/sign-up
      final response = await _dio.post(
        '$_authBase/sign-up',
        data: payload,
      );
      return AuthResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 400 || status == 409) {
        throw Exception('Unable to register. Please check your data.');
      }
      throw Exception('Registration failed. Please try again later.');
    }
  }

  Future<void> logout(String token) async {
    try {
      await _dio.post(
        '$_authBase/logout',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
    } on DioException {
      // Best-effort logout: ignore backend errors here
    }
  }

  Future<void> sendPasswordRecovery(String email) async {
    try {
      await _dio.post(
        '$_authBase/password/recovery',
        data: {'email': email},
      );
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 404) {
        throw Exception('Email not found');
      }
      throw Exception('Unable to send recovery code.');
    }
  }

  Future<void> verifyOtp(String email, String code) async {
    try {
      await _dio.post(
        '$_authBase/password/verify',
        data: {
          'email': email,
          'code': code,
        },
      );
    } on DioException {
      throw Exception('Invalid verification code.');
    }
  }

  Future<void> resetPassword(
      String email,
      String newPassword,
      String otpOrToken,
      ) async {
    try {
      await _dio.post(
        '$_authBase/password/reset',
        data: {
          'email': email,
          'password': newPassword,
          'token': otpOrToken,
        },
      );
    } on DioException {
      throw Exception('Unable to reset password. Please try again.');
    }
  }
}
