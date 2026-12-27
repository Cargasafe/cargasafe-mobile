import 'trip.dart';

class TripParameter {
  int id;
  int tripId;
  Trip? trip;

  double? minTemperature;
  double? maxTemperature;
  double? minHumidity;
  double? maxHumidity;
  double? maxVibration;

  TripParameter({
    required this.id,
    required this.tripId,
    this.trip,
    this.minTemperature,
    this.maxTemperature,
    this.minHumidity,
    this.maxHumidity,
    this.maxVibration,
  });

  /// --- FACTORY EMPTY ---
  factory TripParameter.createEmpty() {
    return TripParameter(
      id: 0,
      tripId: 0,
      trip: null,
      minTemperature: null,
      maxTemperature: null,
      minHumidity: null,
      maxHumidity: null,
      maxVibration: null,
    );
  }
}
