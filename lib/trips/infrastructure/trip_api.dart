import 'package:cargasafe/shared/core/app_config.dart';
import 'package:cargasafe/trips/domain/model/trip.dart';
import 'package:cargasafe/trips/infrastructure/trip_assembler.dart';
import 'package:cargasafe/trips/infrastructure/trip_response.dart';
import 'package:dio/dio.dart';

class TripsApi {
  final Dio _dio;
  final String endpoint = "/trips";
  final String baseUrl;

  TripsApi({Dio? dio, String? baseUrl})
    : _dio = dio ?? Dio(BaseOptions(baseUrl: AppConfig.baseUrl)),
      baseUrl = baseUrl ?? AppConfig.baseUrl;

  String get _full => "$baseUrl$endpoint";

  // ----------------------------------------
  // GET ALL TRIPS (con parámetros opcionales)
  // ----------------------------------------
  Future<List<Trip>> getTrips({
    String? status,
    DateTime? fromDate,
    DateTime? toDate,
    String? search,
    int? page,
    int? pageSize,
  }) async {
    try {
      final params = <String, dynamic>{};
      
      if (status != null) params['status'] = status;
      if (fromDate != null) params['from'] = fromDate.toIso8601String();
      if (toDate != null) params['to'] = toDate.toIso8601String();
      if (search != null) params['search'] = search;
      if (page != null) params['page'] = page;
      if (pageSize != null) params['pageSize'] = pageSize;
      
      final response = await _dio.get(
        _full,
        queryParameters: params.isEmpty ? null : params,
      );
      
      // El backend puede devolver { data: [...] } o directamente [...]
      List<dynamic> data;
      if (response.data is Map) {
        // Si es un Map, extrae el campo 'data'
        data = response.data['data'] ?? [];
      } else if (response.data is List) {
        // Si es una List, úsala directamente
        data = response.data as List<dynamic>;
      } else {
        data = [];
      }

      print('TripsApi.getTrips received ${data.length} items');

      final list = data
          .map((json) {
            try {
              return TripResource.fromJson(json);
            } catch (e) {
              print('Error parsing trip: $e');
              rethrow;
            }
          })
          .toList();

      return list.map(TripAssembler.fromResource).toList();
    } catch (e) {
      print('TripsApi.getTrips error: $e');
      rethrow;
    }
  }

  // ----------------------------------------
  // GET TRIP BY ID
  // ----------------------------------------
  Future<Trip> getTripById(int id) async {
    try {
      final response = await _dio.get("$_full/$id");

      // Maneja respuestas envueltas o directas
      final data = response.data is Map && response.data['data'] != null 
          ? response.data['data'] 
          : response.data;

      print('TripsApi.getTripById($id) received data');

      final resource = TripResource.fromJson(data);
      return TripAssembler.fromResource(resource);
    } catch (e) {
      print('TripsApi.getTripById($id) error: $e');
      rethrow;
    }
  }

  // ----------------------------------------
  // GET TOTAL TRIPS SUMMARY  (mock igual que Angular)
  // ----------------------------------------
  Future<Map<String, dynamic>> getTotalTripsSummary() async {
    await Future.delayed(const Duration(milliseconds: 300));

    return {
      "totalTrips": {
        "today": 5,
        "yesterday": 8,
        "last7Days": 45,
        "lastYear": 520,
      },
    };
  }

  // ----------------------------------------
  // CREATE TRIP
  // ----------------------------------------
  Future<void> createTrip(Trip trip) async {
    try {
      final CreateTripResource payload = TripAssembler.toCreateResource(trip);
      
      print('TripsApi.createTrip() - Sending payload to $_full:');
      print('  driverId: ${payload.driverId}');
      print('  vehicleId: ${payload.vehicleId}');
      print('  deviceId: ${payload.deviceId}');
      print('  merchantId: ${payload.merchantId}');
      print('  originPointId: ${payload.originPointId}');
      print('  deliveryOrders count: ${payload.deliveryOrders.length}');
      print('  Full JSON: ${payload.toJson()}');
      
      final response = await _dio.post(_full, data: payload.toJson());
      
      print('TripsApi.createTrip() SUCCESS - Response: ${response.statusCode}');
      print('  Response data: ${response.data}');
    } catch (e) {
      print('TripsApi.createTrip() ERROR: $e');
      print('  Error type: ${e.runtimeType}');
      if (e is DioException) {
        print('  DioException - Status: ${e.response?.statusCode}');
        print('  DioException - Response: ${e.response?.data}');
      }
      rethrow;
    }
  }

  // ----------------------------------------
  // UPDATE TRIP STATUS
  // ----------------------------------------
  Future<Trip> updateTripStatus(int id, String newStatus) async {
    try {
      final response = await _dio.patch(
        "$_full/$id",
        data: {'status': newStatus},
      );

      final data = response.data is Map && response.data['data'] != null 
          ? response.data['data'] 
          : response.data;

      print('TripsApi.updateTripStatus($id) to $newStatus completed');

      final resource = TripResource.fromJson(data);
      return TripAssembler.fromResource(resource);
    } catch (e) {
      print('TripsApi.updateTripStatus($id) error: $e');
      rethrow;
    }
  }
}
