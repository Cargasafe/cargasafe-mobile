import '../domain/model/vehicle.dart';
import '../domain/model/vehicle_status.dart';
import '../domain/model/vehicle_type.dart';
import 'vehicle_response.dart';

String _u(dynamic v) => v?.toString().trim().toUpperCase() ?? '';

String _parseType(String value) {
  final upper = _u(value);
  if (VehicleType.all.contains(upper)) return upper;
  throw ArgumentError('Unknown vehicle type: $upper');
}

String _parseStatus(String value) {
  final upper = _u(value);
  if (VehicleStatus.all.contains(upper)) return upper;
  throw ArgumentError('Unknown vehicle status: $upper');
}

Vehicle toVehicle(VehicleResponse dto) {
  return Vehicle(
    id: dto.id,
    plate: dto.plate.trim(),
    type: _parseType(dto.type),
    capabilities: (dto.capabilities ?? []).map(_u).toList(),
    status: _parseStatus(dto.status),
    odometerKm: dto.odometerKm,
    deviceImeis: dto.deviceImeis ?? const [],
  );
}

VehicleResponse fromVehicle(Vehicle v) {
  return VehicleResponse(
    id: v.id ?? 0,
    plate: v.plate,
    type: _u(v.type),
    capabilities: v.capabilities.map(_u).toList(),
    status: _u(v.status),
    odometerKm: v.odometerKm,
    deviceImeis: v.deviceImeis,
  );
}
