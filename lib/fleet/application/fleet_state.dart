import 'package:equatable/equatable.dart';

import '../domain/model/device.dart';
import '../domain/model/vehicle.dart';
import '../domain/model/vehicle_status.dart';

class AsyncState<T> extends Equatable {
  final T data;
  final bool isLoading;
  final String? error;

  const AsyncState({
    required this.data,
    this.isLoading = false,
    this.error,
  });

  AsyncState<T> copyWith({
    T? data,
    bool? isLoading,
    String? error,
  }) {
    return AsyncState<T>(
      data: data ?? this.data,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  @override
  List<Object?> get props => [data, isLoading, error];
}

class FleetState extends Equatable {
  final AsyncState<List<Device>> devicesState;
  final AsyncState<Device?> deviceState;
  final AsyncState<List<Vehicle>> vehiclesState;
  final AsyncState<Vehicle?> vehicleState;

  const FleetState({
    required this.devicesState,
    required this.deviceState,
    required this.vehiclesState,
    required this.vehicleState,
  });

  factory FleetState.initial() => const FleetState(
    devicesState: AsyncState<List<Device>>(data: []),
    deviceState: AsyncState<Device?>(data: null),
    vehiclesState: AsyncState<List<Vehicle>>(data: []),
    vehicleState: AsyncState<Vehicle?>(data: null),
  );

  FleetState copyWith({
    AsyncState<List<Device>>? devicesState,
    AsyncState<Device?>? deviceState,
    AsyncState<List<Vehicle>>? vehiclesState,
    AsyncState<Vehicle?>? vehicleState,
  }) {
    return FleetState(
      devicesState: devicesState ?? this.devicesState,
      deviceState: deviceState ?? this.deviceState,
      vehiclesState: vehiclesState ?? this.vehiclesState,
      vehicleState: vehicleState ?? this.vehicleState,
    );
  }

  // KPI helpers (igual frontend)
  int get inServiceCount =>
      vehiclesState.data.where((v) => v.status == VehicleStatus.inService).length;

  int get outOfServiceCount =>
      vehiclesState.data.where((v) => v.status == VehicleStatus.outOfService).length;

  int get maintenanceCount =>
      vehiclesState.data.where((v) => v.status == VehicleStatus.maintenance).length;

  int get retiredCount =>
      vehiclesState.data.where((v) => v.status == VehicleStatus.retired).length;

  @override
  List<Object?> get props => [
    devicesState,
    deviceState,
    vehiclesState,
    vehicleState,
  ];
}
