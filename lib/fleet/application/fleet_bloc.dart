import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/model/device.dart';
import '../domain/model/vehicle.dart';
import '../infrastructure/device_api.dart';
import '../infrastructure/vehicle_api.dart';
import 'fleet_state.dart';
import '../../shared/core/api_exception.dart';

class FleetBloc extends Cubit<FleetState> {
  final DeviceApi deviceApi;
  final VehicleApi vehicleApi;

  FleetBloc({
    required this.deviceApi,
    required this.vehicleApi,
  }) : super(FleetState.initial());

  // ===================== DEVICES =====================

  Future<void> loadDevices() async {
    emit(state.copyWith(
      devicesState: state.devicesState.copyWith(isLoading: true, error: null),
    ));

    try {
      final devices = await deviceApi.getAll();
      emit(state.copyWith(
        devicesState: state.devicesState.copyWith(
          isLoading: false,
          data: devices,
          error: null,
        ),
      ));
    } catch (e) {
      emit(state.copyWith(
        devicesState: state.devicesState.copyWith(
          isLoading: false,
          error: _mapDeviceError(e),
        ),
      ));
    }
  }

  Future<void> loadDeviceById(int id) async {
    emit(state.copyWith(
      deviceState: state.deviceState.copyWith(isLoading: true, error: null),
    ));

    try {
      final device = await deviceApi.getById(id);
      emit(state.copyWith(
        deviceState: state.deviceState.copyWith(
          isLoading: false,
          data: device,
          error: null,
        ),
      ));
    } catch (e) {
      emit(state.copyWith(
        deviceState: state.deviceState.copyWith(
          isLoading: false,
          error: _mapDeviceError(e),
        ),
      ));
    }
  }

  Future<void> createDevice(Device device) async {
    try {
      await deviceApi.create(device);
      await loadDevices();
    } catch (e) {
      emit(state.copyWith(
        devicesState: state.devicesState.copyWith(
          error: _mapDeviceError(e),
        ),
      ));
    }
  }

  Future<void> updateDevice(Device device) async {
    try {
      await deviceApi.update(device);
      await loadDevices();
    } catch (e) {
      emit(state.copyWith(
        devicesState: state.devicesState.copyWith(
          error: _mapDeviceError(e),
        ),
      ));
    }
  }

  Future<void> deleteDevice(int id) async {
    try {
      await deviceApi.delete(id);
      await loadDevices();
    } catch (e) {
      emit(state.copyWith(
        devicesState: state.devicesState.copyWith(
          error: _mapDeviceError(e),
        ),
      ));
    }
  }

  Future<void> updateDeviceOnline(int id, bool online) async {
    try {
      await deviceApi.updateOnline(id, online);
      await loadDevices();
    } catch (e) {
      emit(state.copyWith(
        devicesState: state.devicesState.copyWith(
          error: _mapDeviceError(e),
        ),
      ));
    }
  }

  Future<void> updateDeviceFirmware(int id, String firmware) async {
    try {
      await deviceApi.updateFirmware(id, firmware);
      await loadDevices();
    } catch (e) {
      emit(state.copyWith(
        devicesState: state.devicesState.copyWith(
          error: _mapDeviceError(e),
        ),
      ));
    }
  }

  Future<void> findDevicesByOnline(bool online) async {
    emit(state.copyWith(
      devicesState: state.devicesState.copyWith(isLoading: true, error: null),
    ));

    try {
      final devices = await deviceApi.findByOnline(online);
      emit(state.copyWith(
        devicesState: state.devicesState.copyWith(
          isLoading: false,
          data: devices,
        ),
      ));
    } catch (e) {
      emit(state.copyWith(
        devicesState: state.devicesState.copyWith(
          isLoading: false,
          error: _mapDeviceError(e),
        ),
      ));
    }
  }

  Future<void> findDeviceByImei(String imei) async {
    emit(state.copyWith(
      deviceState: state.deviceState.copyWith(isLoading: true, error: null),
    ));

    try {
      final device = await deviceApi.findByImei(imei);
      emit(state.copyWith(
        deviceState: state.deviceState.copyWith(
          isLoading: false,
          data: device,
          error: null,
        ),
      ));
    } catch (e) {
      emit(state.copyWith(
        deviceState: state.deviceState.copyWith(
          isLoading: false,
          error: _mapDeviceError(e),
        ),
      ));
    }
  }

  // ===================== VEHICLES =====================

  Future<void> loadVehicles() async {
    emit(state.copyWith(
      vehiclesState:
      state.vehiclesState.copyWith(isLoading: true, error: null),
    ));

    try {
      final vehicles = await vehicleApi.getAll();
      emit(state.copyWith(
        vehiclesState: state.vehiclesState.copyWith(
          isLoading: false,
          data: vehicles,
          error: null,
        ),
      ));
    } catch (e) {
      emit(state.copyWith(
        vehiclesState: state.vehiclesState.copyWith(
          isLoading: false,
          error: _mapVehicleError(e),
        ),
      ));
    }
  }

  Future<void> loadVehicleById(int id) async {
    emit(state.copyWith(
      vehicleState: state.vehicleState.copyWith(isLoading: true, error: null),
    ));

    try {
      final vehicle = await vehicleApi.getById(id);
      emit(state.copyWith(
        vehicleState: state.vehicleState.copyWith(
          isLoading: false,
          data: vehicle,
          error: null,
        ),
      ));
    } catch (e) {
      emit(state.copyWith(
        vehicleState: state.vehicleState.copyWith(
          isLoading: false,
          error: _mapVehicleError(e),
        ),
      ));
    }
  }

  Future<void> createVehicle(Vehicle vehicle) async {
    try {
      await vehicleApi.create(vehicle);
      await loadVehicles();
    } catch (e) {
      emit(state.copyWith(
        vehiclesState: state.vehiclesState.copyWith(
          error: _mapVehicleError(e),
        ),
      ));
    }
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    try {
      await vehicleApi.update(vehicle);
      await loadVehicles();
    } catch (e) {
      emit(state.copyWith(
        vehiclesState: state.vehiclesState.copyWith(
          error: _mapVehicleError(e),
        ),
      ));
    }
  }

  Future<void> deleteVehicle(int id) async {
    try {
      await vehicleApi.delete(id);
      await loadVehicles();
    } catch (e) {
      emit(state.copyWith(
        vehiclesState: state.vehiclesState.copyWith(
          error: _mapVehicleError(e),
        ),
      ));
    }
  }

  Future<void> assignDeviceToVehicle(int vehicleId, String imei) async {
    try {
      await vehicleApi.assignDevice(vehicleId, imei);
      await loadVehicles();
    } catch (e) {
      emit(state.copyWith(
        vehiclesState: state.vehiclesState.copyWith(
          error: _mapVehicleError(e),
        ),
      ));
    }
  }

  Future<void> unassignDeviceFromVehicle(int vehicleId, String imei) async {
    try {
      await vehicleApi.unassignDevice(vehicleId, imei);
      await loadVehicles();
    } catch (e) {
      emit(state.copyWith(
        vehiclesState: state.vehiclesState.copyWith(
          error: _mapVehicleError(e),
        ),
      ));
    }
  }

  Future<void> updateVehicleStatus(int id, String status) async {
    try {
      await vehicleApi.updateStatus(id, status);
      await loadVehicles();
    } catch (e) {
      emit(state.copyWith(
        vehiclesState: state.vehiclesState.copyWith(
          error: _mapVehicleError(e),
        ),
      ));
    }
  }

  Future<void> findVehiclesByType(String type) async {
    emit(state.copyWith(
      vehiclesState:
      state.vehiclesState.copyWith(isLoading: true, error: null),
    ));

    try {
      final vehicles = await vehicleApi.findByType(type);
      emit(state.copyWith(
        vehiclesState: state.vehiclesState.copyWith(
          isLoading: false,
          data: vehicles,
        ),
      ));
    } catch (e) {
      emit(state.copyWith(
        vehiclesState: state.vehiclesState.copyWith(
          isLoading: false,
          error: _mapVehicleError(e),
        ),
      ));
    }
  }

  Future<void> findVehiclesByStatus(String status) async {
    emit(state.copyWith(
      vehiclesState:
      state.vehiclesState.copyWith(isLoading: true, error: null),
    ));

    try {
      final vehicles = await vehicleApi.findByStatus(status);
      emit(state.copyWith(
        vehiclesState: state.vehiclesState.copyWith(
          isLoading: false,
          data: vehicles,
        ),
      ));
    } catch (e) {
      emit(state.copyWith(
        vehiclesState: state.vehiclesState.copyWith(
          isLoading: false,
          error: _mapVehicleError(e),
        ),
      ));
    }
  }

  Future<void> findVehicleByPlate(String plate) async {
    emit(state.copyWith(
      vehicleState: state.vehicleState.copyWith(isLoading: true, error: null),
    ));

    try {
      final vehicle = await vehicleApi.findByPlate(plate);
      emit(state.copyWith(
        vehicleState: state.vehicleState.copyWith(
          isLoading: false,
          data: vehicle,
          error: null,
        ),
      ));
    } catch (e) {
      emit(state.copyWith(
        vehicleState: state.vehicleState.copyWith(
          isLoading: false,
          error: _mapVehicleError(e),
        ),
      ));
    }
  }

  // ===================== Error mapping =====================

  String _mapDeviceError(Object error) {
    if (error is ApiException) return error.message;
    return 'Device operation failed. Please try again.';
  }

  String _mapVehicleError(Object error) {
    if (error is ApiException) return error.message;
    return 'Vehicle operation failed. Please try again.';
  }
}
