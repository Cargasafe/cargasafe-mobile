import 'vehicle_status.dart';
import 'vehicle_type.dart';

class Vehicle {
  final int? id;
  final String plate;
  final String type; // valores de VehicleType
  final List<String> capabilities;
  final String status; // valores de VehicleStatus
  final int odometerKm;
  final List<String> deviceImeis;

  Vehicle({
    this.id,
    required this.plate,
    required this.type,
    required this.capabilities,
    required this.status,
    required this.odometerKm,
    required this.deviceImeis,
  });

  Vehicle copyWith({
    int? id,
    String? plate,
    String? type,
    List<String>? capabilities,
    String? status,
    int? odometerKm,
    List<String>? deviceImeis,
  }) {
    return Vehicle(
      id: id ?? this.id,
      plate: plate ?? this.plate,
      type: type ?? this.type,
      capabilities: capabilities ?? this.capabilities,
      status: status ?? this.status,
      odometerKm: odometerKm ?? this.odometerKm,
      deviceImeis: deviceImeis ?? this.deviceImeis,
    );
  }

  static Vehicle get defaultVehicle => Vehicle(
    plate: '',
    type: VehicleType.truck,
    capabilities: const [],
    status: VehicleStatus.inService,
    odometerKm: 0,
    deviceImeis: const [],
  );
}
