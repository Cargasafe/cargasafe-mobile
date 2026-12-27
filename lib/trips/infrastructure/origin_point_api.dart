import 'package:cargasafe/trips/domain/model/origin_point.dart';
import 'package:cargasafe/trips/infrastructure/origin_point_assembler.dart';
import 'package:cargasafe/trips/infrastructure/origin_point_response.dart';
import 'package:dio/dio.dart';

class OriginPointApi {
  final Dio _dio;
  static const String _endpoint = '/origin-points';

  OriginPointApi(this._dio);

  Future<List<OriginPoint>> getOriginPoints() async {
    try {
      print('OriginPointApi.getOriginPoints() calling $_endpoint');
      final res = await _dio.get(_endpoint);

      print('OriginPointApi.getOriginPoints() received ${res.data.length} items');
      
      final resources = (res.data as List)
          .map((json) => OriginPointResponse.fromJson(json))
          .toList();

      return OriginPointAssembler.fromResources(resources);
    } catch (e) {
      print('OriginPointApi.getOriginPoints() error: $e');
      rethrow;
    }
  }

  Future<OriginPoint> getByTripId(int id) async {
    try {
      print('OriginPointApi.getByTripId($id) calling $_endpoint?tripId=$id');
      final res = await _dio.get('$_endpoint?tripId=$id');

      print('OriginPointApi.getByTripId($id) received data');
      
      final list = (res.data as List)
          .map((json) => OriginPointResponse.fromJson(json))
          .toList();

      return OriginPointAssembler.fromResource(list.first);
    } catch (e) {
      print('OriginPointApi.getByTripId($id) error: $e');
      rethrow;
    }
  }
}
