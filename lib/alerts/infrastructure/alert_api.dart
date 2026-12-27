import 'package:dio/dio.dart';
import 'package:cargasafe/shared/core/app_config.dart';

import '../domain/models/alert.dart';
import 'alert_assembler.dart';

class AlertsApi {
  final Dio _dio;
  final String baseUrl;

  AlertsApi({Dio? dio, String? baseUrl})
      : _dio = dio ?? Dio(),
        baseUrl = baseUrl ?? AppConfig.baseUrl;

  String get _alertsUrl => '$baseUrl/alerts';

  Future<List<Alert>> getAlerts() async {
    final res = await _dio.get<List<dynamic>>(_alertsUrl);
    final data = res.data ?? [];
    return data.map((e) => AlertAssembler.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Alert> acknowledgeAlert(int id) async {
    final res = await _dio.patch<Map<String, dynamic>>('$_alertsUrl/$id/acknowledgment');
    return AlertAssembler.fromJson(res.data!);
  }

  Future<Alert> closeAlert(int id) async {
    final res = await _dio.patch<Map<String, dynamic>>('$_alertsUrl/$id/closure');
    return AlertAssembler.fromJson(res.data!);
  }
}
