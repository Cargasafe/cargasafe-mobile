class OriginPointResponse {
  final int id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  OriginPointResponse({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  factory OriginPointResponse.fromJson(Map<String, dynamic> json) {
    return OriginPointResponse(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      address: json['address'] ?? '',
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
    );
  }
}
