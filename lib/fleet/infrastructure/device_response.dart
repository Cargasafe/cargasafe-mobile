class DeviceResponse {
  final int id;
  final String imei;
  final String firmware;
  final bool online;
  final String? vehiclePlate;

  DeviceResponse({
    required this.id,
    required this.imei,
    required this.firmware,
    required this.online,
    this.vehiclePlate,
  });

  factory DeviceResponse.fromJson(Map<String, dynamic> json) {
    return DeviceResponse(
      id: json['id'] as int,
      imei: (json['imei'] ?? '').toString(),
      firmware: (json['firmware'] ?? 'v1.0.0').toString(),
      online: json['online'] as bool? ?? false,
      vehiclePlate: json['vehiclePlate'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'imei': imei,
      'firmware': firmware,
      'online': online,
      'vehiclePlate': vehiclePlate,
    };
  }
}
