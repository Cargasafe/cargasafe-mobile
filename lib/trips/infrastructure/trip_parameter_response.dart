class TripParameterResponse {
  final int id;
  final int tripId;
  final double? minTemperature;
  final double? maxTemperature;
  final double? minHumidity;
  final double? maxHumidity;
  final double? maxVibration;

  TripParameterResponse({
    required this.id,
    required this.tripId,
    this.minTemperature,
    this.maxTemperature,
    this.minHumidity,
    this.maxHumidity,
    this.maxVibration,
  });

  factory TripParameterResponse.fromJson(Map<String, dynamic> json) {
    return TripParameterResponse(
      id: json['id'] ?? 0,
      tripId: json['tripId'] ?? 0,
      minTemperature: json['minTemperature']?.toDouble(),
      maxTemperature: json['maxTemperature']?.toDouble(),
      minHumidity: json['minHumidity']?.toDouble(),
      maxHumidity: json['maxHumidity']?.toDouble(),
      maxVibration: json['maxVibration']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tripId': tripId,
      'minTemperature': minTemperature,
      'maxTemperature': maxTemperature,
      'minHumidity': minHumidity,
      'maxHumidity': maxHumidity,
      'maxVibration': maxVibration,
    };
  }
}
