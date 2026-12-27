// lib/trips/application/trips_bloc.dart
import 'package:cargasafe/shared/core/app_config.dart';
import 'package:cargasafe/shared/helpers/async_state.dart';
import 'package:cargasafe/trips/domain/model/trip.dart';
import 'package:cargasafe/trips/infrastructure/delivery_order_api.dart';
import 'package:cargasafe/trips/infrastructure/origin_point_api.dart';
import 'package:cargasafe/trips/infrastructure/trip_api.dart';
import 'package:cargasafe/trips/infrastructure/trip_parameters_api.dart';
import 'package:dio/dio.dart';

import 'trips_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TripsBloc extends Cubit<TripsState> {
  final TripsApi tripsApi;
  final DeliveryOrdersApi deliveryOrdersApi;
  final OriginPointApi originPointApi;
  final TripParametersApi tripParametersApi;

  TripsBloc({
    TripsApi? tripsApi,
    DeliveryOrdersApi? deliveryOrdersApi,
    OriginPointApi? originPointApi,
    TripParametersApi? tripParametersApi,
    Dio? dio,
  })  : tripsApi = tripsApi ?? TripsApi(dio: dio),
        deliveryOrdersApi = deliveryOrdersApi ?? DeliveryOrdersApi(dio: dio),
        originPointApi = originPointApi ?? OriginPointApi(dio ?? Dio(BaseOptions(baseUrl: AppConfig.baseUrl))),
        tripParametersApi = tripParametersApi ?? TripParametersApi(dio: dio),
        super(TripsState.initial());

  // -----------------------------------------------------
  // LOAD TRIPS
  // -----------------------------------------------------
  Future<void> loadTrips() async {
    emit(state.copyWith(trips: state.trips.copyWith(loading: true, error: null)));

    try {
      final trips = await tripsApi.getTrips();
      emit(state.copyWith(trips: AsyncState(data: trips)));
    } catch (e) {
      print('TripsBloc.loadTrips error: $e');
      emit(
        state.copyWith(
          trips: state.trips.copyWith(
            loading: false,
            error: "Failed to load trips: ${e.toString()}",
          ),
        ),
      );
    }
  }

  // -----------------------------------------------------
  // LOAD TRIP BY ID
  // -----------------------------------------------------
  Future<void> loadTripById(int id) async {
    emit(state.copyWith(trip: state.trip.copyWith(loading: true, error: null)));

    try {
      final t = await tripsApi.getTripById(id);
      emit(state.copyWith(trip: AsyncState(data: t)));
    } catch (e) {
      print('TripsBloc.loadTripById error: $e');
      emit(
        state.copyWith(
          trip: state.trip.copyWith(
            loading: false,
            error: "Failed to load trip",
          ),
        ),
      );
    }
  }

  // -----------------------------------------------------
  // LOAD SUMMARY
  // -----------------------------------------------------
  Future<void> loadTotalTripsSummary() async {
    emit(state.copyWith(summary: state.summary.copyWith(loading: true, error: null)));

    try {
      final s = await tripsApi.getTotalTripsSummary();
      emit(state.copyWith(summary: AsyncState(data: s)));
    } catch (e) {
      print('TripsBloc.loadTotalTripsSummary error: $e');
      emit(
        state.copyWith(
          summary: state.summary.copyWith(
            loading: false,
            error: "Failed to load summary",
          ),
        ),
      );
    }
  }

  // -----------------------------------------------------
  // MARK ORDER AS DELIVERED
  // -----------------------------------------------------
  Future<void> markOrderAsDelivered(int orderId) async {
    final currentTrip = state.trip.data;
    if (currentTrip == null) return;

    final order = currentTrip.deliveryOrders.firstWhere(
          (o) => o.id == orderId,
      orElse: () => throw Exception("Order not found"),
    );

    try {
      await deliveryOrdersApi.markAsDelivered(orderId);

      // mutar entidad (igual que en Angular)
      order.markAsDelivered();

      // volvemos a emitir el mismo trip, pero mutado
      emit(state.copyWith(trip: AsyncState(data: currentTrip)));
    } catch (e) {
      print('TripsBloc.markOrderAsDelivered error: $e');
      // si quieres, podrías setear error en trip
    }
  }

  // -----------------------------------------------------
  // CREATE TRIP (similar a store de Angular)
  // -----------------------------------------------------
  Future<void> createTrip(Trip trip) async {
    // opcional: marcar loading en lista
    emit(state.copyWith(
      trips: state.trips.copyWith(loading: true, error: null),
    ));

    try {
      await tripsApi.createTrip(trip);

      // recarga lista y summary, igual que haría el store del frontend
      await loadTrips();
      await loadTotalTripsSummary();
    } catch (e) {
      print('TripsBloc.createTrip error: $e');
      emit(
        state.copyWith(
          trips: state.trips.copyWith(
            loading: false,
            error: "Failed to create trip: ${e.toString()}",
          ),
        ),
      );
      rethrow; // para que la UI pueda mostrar SnackBar si quiere
    }
  }

  // -----------------------------------------------------
  // LOAD TRIP PARAMETERS BY TRIP ID
  // -----------------------------------------------------
  Future<void> loadTripParametersByTripId(int tripId) async {
    emit(state.copyWith(tripParameters: state.tripParameters.copyWith(loading: true, error: null)));

    try {
      final params = await tripParametersApi.getTripParametersByTripId(tripId);
      emit(state.copyWith(tripParameters: AsyncState(data: params)));
    } catch (e) {
      print('TripsBloc.loadTripParametersByTripId error: $e');
      emit(
        state.copyWith(
          tripParameters: state.tripParameters.copyWith(
            loading: false,
            error: "Failed to load trip parameters",
          ),
        ),
      );
    }
  }

  // -----------------------------------------------------
  // UPDATE TRIP STATUS
  // -----------------------------------------------------
  Future<void> updateTripStatus(int tripId, String newStatus) async {
    try {
      final updatedTrip = await tripsApi.updateTripStatus(tripId, newStatus);

      // Actualizar en lista
      final trips = state.trips.data ?? [];
      final index = trips.indexWhere((t) => t.id == tripId);
      if (index >= 0) {
        trips[index] = updatedTrip;
        emit(state.copyWith(trips: AsyncState(data: trips)));
      }

      // Actualizar trip singular
      if (state.trip.data?.id == tripId) {
        emit(state.copyWith(trip: AsyncState(data: updatedTrip)));
      }
    } catch (e) {
      print('TripsBloc.updateTripStatus error: $e');
      emit(
        state.copyWith(
          trips: state.trips.copyWith(error: "Failed to update trip status"),
        ),
      );
      rethrow;
    }
  }

  // -----------------------------------------------------
  // FILTER TRIPS (búsqueda y filtrado)
  // -----------------------------------------------------
  Future<void> filterTrips({
    String? searchTerm,
    String? status,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    emit(state.copyWith(trips: state.trips.copyWith(loading: true, error: null)));

    try {
      final trips = await tripsApi.getTrips(
        status: status,
        fromDate: fromDate,
        toDate: toDate,
        search: searchTerm,
      );
      emit(state.copyWith(trips: AsyncState(data: trips)));
    } catch (e) {
      print('TripsBloc.filterTrips error: $e');
      emit(
        state.copyWith(
          trips: state.trips.copyWith(
            loading: false,
            error: "Failed to filter trips: ${e.toString()}",
          ),
        ),
      );
    }
  }
}
