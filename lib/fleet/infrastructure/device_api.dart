import 'package:dio/dio.dart';

import '../domain/model/device.dart';
import 'device_assembler.dart';
import 'device_response.dart';
import 'update_device_online_dto.dart';

class DeviceApi {
  final Dio _dio;
  final String baseUrl;

  DeviceApi({
    required Dio dio,
    required this.baseUrl,
  }) : _dio = dio;

  String _devicesUrl() => '$baseUrl/fleet/devices';
  String _deviceByIdUrl(int id) => '$baseUrl/fleet/devices/$id';
  String _deviceFirmwareUrl(int id) => '$baseUrl/fleet/devices/$id/firmware';
  String _deviceOnlineUrl(int id) => '$baseUrl/fleet/devices/$id/online';
  String _devicesByOnlineUrl(bool online) =>
      '$baseUrl/fleet/devices/by-online/$online';
  String _deviceByImeiUrl(String imei) =>
      '$baseUrl/fleet/devices/by-imei/${Uri.encodeComponent(imei)}';

  Future<List<Device>> getAll() async {
    final res = await _dio.get<List<dynamic>>(_devicesUrl());
    final list = res.data ?? [];
    return list
        .map((e) => toDevice(DeviceResponse.fromJson(e as Map<String, dynamic>)))
        .toList();
  }

  Future<Device> getById(int id) async {
    final res = await _dio.get<Map<String, dynamic>>(_deviceByIdUrl(id));
    return toDevice(DeviceResponse.fromJson(res.data!));
  }

  Future<Device> create(Device device) async {
    final dto = fromDevice(device);
    final res =
    await _dio.post<Map<String, dynamic>>(_devicesUrl(), data: dto.toJson());
    return toDevice(DeviceResponse.fromJson(res.data!));
  }

  Future<Device> update(Device device) async {
    final dto = fromDevice(device);
    final res = await _dio.put<Map<String, dynamic>>(
      _deviceByIdUrl(device.id!),
      data: dto.toJson(),
    );
    return toDevice(DeviceResponse.fromJson(res.data!));
  }

  Future<void> delete(int id) async {
    await _dio.delete<void>(_deviceByIdUrl(id));
  }

  Future<Device> updateFirmware(int id, String firmware) async {
    final res = await _dio.post<Map<String, dynamic>>(
      _deviceFirmwareUrl(id),
      queryParameters: {'firmware': firmware.trim()},
    );
    return toDevice(DeviceResponse.fromJson(res.data!));
  }

  Future<Device> updateOnline(int id, bool online) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      _deviceOnlineUrl(id),
      data: UpdateDeviceOnlineDto(online).toJson(),
    );
    return toDevice(DeviceResponse.fromJson(res.data!));
  }

  Future<List<Device>> findByOnline(bool online) async {
    final res = await _dio.get<List<dynamic>>(_devicesByOnlineUrl(online));
    final list = res.data ?? [];
    return list
        .map((e) => toDevice(DeviceResponse.fromJson(e as Map<String, dynamic>)))
        .toList();
  }

  Future<Device> findByImei(String imei) async {
    final res = await _dio.get<Map<String, dynamic>>(_deviceByImeiUrl(imei));
    return toDevice(DeviceResponse.fromJson(res.data!));
  }
}
