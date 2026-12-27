import 'package:equatable/equatable.dart';
import 'package:cargasafe/shared/helpers/async_state.dart';
import 'package:cargasafe/trips/domain/model/trip.dart';
import 'package:cargasafe/trips/domain/model/trip_parameter.dart';

class TripsState extends Equatable {
  final AsyncState<List<Trip>> trips;
  final AsyncState<Trip?> trip;
  final AsyncState<Map<String, dynamic>?> summary;
  final AsyncState<List<TripParameter>> tripParameters;

  const TripsState({
    required this.trips,
    required this.trip,
    required this.summary,
    required this.tripParameters,
  });

  factory TripsState.initial() => TripsState(
    trips: AsyncState.initial([]),
    trip: AsyncState.initial(null),
    summary: AsyncState.initial(null),
    tripParameters: AsyncState.initial([]),
  );

  TripsState copyWith({
    AsyncState<List<Trip>>? trips,
    AsyncState<Trip?>? trip,
    AsyncState<Map<String, dynamic>?>? summary,
    AsyncState<List<TripParameter>>? tripParameters,
  }) {
    return TripsState(
      trips: trips ?? this.trips,
      trip: trip ?? this.trip,
      summary: summary ?? this.summary,
      tripParameters: tripParameters ?? this.tripParameters,
    );
  }

  @override
  List<Object?> get props => [trips, trip, summary, tripParameters];
}
