class VehicleResponse {
  final int id;
  final String plate;
  final String type;
  final List<String>? capabilities;
  final String status;
  final int odometerKm;
  final List<String>? deviceImeis;

  VehicleResponse({
    required this.id,
    required this.plate,
    required this.type,
    required this.capabilities,
    required this.status,
    required this.odometerKm,
    required this.deviceImeis,
  });

  factory VehicleResponse.fromJson(Map<String, dynamic> json) {
    return VehicleResponse(
      id: json['id'] as int,
      plate: (json['plate'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      capabilities:
      (json['capabilities'] as List?)?.map((e) => e.toString()).toList(),
      status: (json['status'] ?? '').toString(),
      odometerKm: (json['odometerKm'] as num?)?.toInt() ?? 0,
      deviceImeis:
      (json['deviceImeis'] as List?)?.map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'plate': plate,
    'type': type,
    'capabilities': capabilities ?? [],
    'status': status,
    'odometerKm': odometerKm,
    'deviceImeis': deviceImeis ?? [],
  };
}
