import 'package:cargasafe/shared/core/app_config.dart';
import 'package:cargasafe/trips/domain/model/trip_parameter.dart';
import 'package:cargasafe/trips/infrastructure/trip_parameter_assembler.dart';
import 'package:cargasafe/trips/infrastructure/trip_parameter_response.dart';
import 'package:dio/dio.dart';

class TripParametersApi {
  final Dio _dio;
  final String baseUrl;
  final String endpoint = "/trip_parameters";

  TripParametersApi({Dio? dio, String? baseUrl})
      : _dio = dio ?? Dio(BaseOptions(baseUrl: AppConfig.baseUrl)),
        baseUrl = baseUrl ?? AppConfig.baseUrl;

  String get _full => endpoint;

  // ----------------------------------------
  // GET TRIP PARAMETERS BY TRIP ID
  // ----------------------------------------
  Future<List<TripParameter>> getTripParametersByTripId(int tripId) async {
    try {
      final response = await _dio.get(
        _full,
        queryParameters: {'tripId': tripId},
      );

      final list = (response.data as List)
          .map((json) => TripParameterResponse.fromJson(json as Map<String, dynamic>))
          .toList();

      return TripParameterAssembler.fromResources(list);
    } catch (e) {
      print('TripParametersApi.getTripParametersByTripId error: $e');
      rethrow;
    }
  }

  // ----------------------------------------
  // GET ALL TRIP PARAMETERS
  // ----------------------------------------
  Future<List<TripParameter>> getAll() async {
    try {
      final response = await _dio.get(_full);

      final list = (response.data as List)
          .map((json) => TripParameterResponse.fromJson(json as Map<String, dynamic>))
          .toList();

      return TripParameterAssembler.fromResources(list);
    } catch (e) {
      print('TripParametersApi.getAll error: $e');
      rethrow;
    }
  }
}
