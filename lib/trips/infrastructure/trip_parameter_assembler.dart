import 'package:cargasafe/trips/domain/model/trip_parameter.dart';
import 'package:cargasafe/trips/infrastructure/trip_parameter_response.dart';

class TripParameterAssembler {
  static TripParameter fromResource(TripParameterResponse r) {
    return TripParameter(
      id: r.id,
      tripId: r.tripId,
      trip: null,
      minTemperature: r.minTemperature,
      maxTemperature: r.maxTemperature,
      minHumidity: r.minHumidity,
      maxHumidity: r.maxHumidity,
      maxVibration: r.maxVibration,
    );
  }

  static List<TripParameter> fromResources(List<TripParameterResponse> resources) {
    return resources.map((r) => fromResource(r)).toList();
  }

  static TripParameterResponse toResource(TripParameter entity) {
    return TripParameterResponse(
      id: entity.id,
      tripId: entity.tripId,
      minTemperature: entity.minTemperature,
      maxTemperature: entity.maxTemperature,
      minHumidity: entity.minHumidity,
      maxHumidity: entity.maxHumidity,
      maxVibration: entity.maxVibration,
    );
  }
}
