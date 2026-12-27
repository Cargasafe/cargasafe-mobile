import 'package:dio/dio.dart';

import '../domain/model/vehicle.dart';
import '../domain/model/vehicle_status.dart';
import '../domain/model/vehicle_type.dart';
import 'vehicle_assembler.dart';
import 'vehicle_response.dart';
import 'update_vehicle_status_dto.dart';

class VehicleApi {
  final Dio _dio;
  final String baseUrl;

  VehicleApi({
    required Dio dio,
    required this.baseUrl,
  }) : _dio = dio;

  String _vehiclesUrl() => '$baseUrl/fleet/vehicles';
  String _vehicleByIdUrl(int id) => '$baseUrl/fleet/vehicles/$id';
  String _vehicleAssignUrl(int id, String imei) =>
      '$baseUrl/fleet/vehicles/$id/assign-device/${Uri.encodeComponent(imei)}';
  String _vehicleUnassignUrl(int id, String imei) =>
      '$baseUrl/fleet/vehicles/$id/unassign-device/${Uri.encodeComponent(imei)}';
  String _vehicleStatusUrl(int id) => '$baseUrl/fleet/vehicles/$id/status';
  String _vehiclesByTypeUrl(String type) =>
      '$baseUrl/fleet/vehicles/by-type/${Uri.encodeComponent(type)}';
  String _vehiclesByStatusUrl(String status) =>
      '$baseUrl/fleet/vehicles/by-status/${Uri.encodeComponent(status)}';
  String _vehicleByPlateUrl(String plate) =>
      '$baseUrl/fleet/vehicles/by-plate/${Uri.encodeComponent(plate)}';

  Future<List<Vehicle>> getAll() async {
    final res = await _dio.get<List<dynamic>>(_vehiclesUrl());
    final list = res.data ?? [];
    return list
        .map(
          (e) => toVehicle(
        VehicleResponse.fromJson(e as Map<String, dynamic>),
      ),
    )
        .toList();
  }

  Future<Vehicle> getById(int id) async {
    final res = await _dio.get<Map<String, dynamic>>(_vehicleByIdUrl(id));
    return toVehicle(VehicleResponse.fromJson(res.data!));
  }

  Future<Vehicle> create(Vehicle vehicle) async {
    final dto = fromVehicle(vehicle);
    final res = await _dio.post<Map<String, dynamic>>(
      _vehiclesUrl(),
      data: dto.toJson(),
    );
    return toVehicle(VehicleResponse.fromJson(res.data!));
  }

  Future<Vehicle> update(Vehicle vehicle) async {
    final dto = fromVehicle(vehicle);
    final res = await _dio.put<Map<String, dynamic>>(
      _vehicleByIdUrl(vehicle.id!),
      data: dto.toJson(),
    );
    return toVehicle(VehicleResponse.fromJson(res.data!));
  }

  Future<void> delete(int id) async {
    await _dio.delete<void>(_vehicleByIdUrl(id));
  }

  Future<Vehicle> assignDevice(int vehicleId, String imei) async {
    final res = await _dio.post<Map<String, dynamic>>(
      _vehicleAssignUrl(vehicleId, imei),
      data: const {},
    );
    return toVehicle(VehicleResponse.fromJson(res.data!));
  }

  Future<void> unassignDevice(int vehicleId, String imei) async {
    await _dio.post<void>(
      _vehicleUnassignUrl(vehicleId, imei),
      data: const {},
    );
  }

  Future<Vehicle> updateStatus(int id, String status) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      _vehicleStatusUrl(id),
      data: UpdateVehicleStatusDto(status).toJson(),
    );
    return toVehicle(VehicleResponse.fromJson(res.data!));
  }

  Future<List<Vehicle>> findByType(String type) async {
    final upper = type.toUpperCase();
    if (!VehicleType.all.contains(upper)) {
      throw ArgumentError('Unknown type: $upper');
    }

    final res = await _dio.get<List<dynamic>>(_vehiclesByTypeUrl(upper));
    final list = res.data ?? [];
    return list
        .map(
          (e) => toVehicle(
        VehicleResponse.fromJson(e as Map<String, dynamic>),
      ),
    )
        .toList();
  }

  Future<List<Vehicle>> findByStatus(String status) async {
    final upper = status.toUpperCase();
    if (!VehicleStatus.all.contains(upper)) {
      throw ArgumentError('Unknown status: $upper');
    }

    final res = await _dio.get<List<dynamic>>(_vehiclesByStatusUrl(upper));
    final list = res.data ?? [];
    return list
        .map(
          (e) => toVehicle(
        VehicleResponse.fromJson(e as Map<String, dynamic>),
      ),
    )
        .toList();
  }

  Future<Vehicle> findByPlate(String plate) async {
    final res = await _dio.get<Map<String, dynamic>>(
      _vehicleByPlateUrl(plate),
    );
    return toVehicle(VehicleResponse.fromJson(res.data!));
  }
}
