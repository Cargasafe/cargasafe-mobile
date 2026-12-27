// lib/trips/presentation/screens/trip_detail_screen.dart
import 'package:cargasafe/shared/presentation/widgets/app_scaffold.dart';
import 'package:cargasafe/trips/application/trips_bloc.dart';
import 'package:cargasafe/trips/application/trips_state.dart';
import 'package:cargasafe/trips/domain/model/delivery_order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class TripDetailScreen extends StatefulWidget {
  final int tripId;

  const TripDetailScreen({super.key, required this.tripId});

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Load trip by ID
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TripsBloc>().loadTripById(widget.tripId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Trip Details',
      showBackButton: true,
      body: BlocBuilder<TripsBloc, TripsState>(
        builder: (context, state) {
          // Error
          if (state.trip.isError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${state.trip.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<TripsBloc>().loadTripById(widget.tripId),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Loading
          if (state.trip.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // No data
          if (state.trip.data == null) {
            return const Center(
              child: Text('No trip found'),
            );
          }

          final trip = state.trip.data!;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Trip Header
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Trip #${trip.id}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('Status: ${trip.status.value}'),
                          Text('Driver ID: ${trip.driverId}'),
                          Text('Vehicle ID: ${trip.vehicleId}'),
                          Text('Device ID: ${trip.deviceId}'),
                          Text('Created: ${trip.createdAt}'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Origin Point
                  if (trip.originPoint != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Origin Point',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('Name: ${trip.originPoint!.name}'),
                            Text('Address: ${trip.originPoint!.address}'),
                            Text('Lat: ${trip.originPoint!.latitude}'),
                            Text('Lng: ${trip.originPoint!.longitude}'),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Delivery Orders
                  Text(
                    'Delivery Orders (${trip.deliveryOrders.length})',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (trip.deliveryOrders.isEmpty)
                    const Text('No delivery orders')
                  else
                    ...trip.deliveryOrders.map((order) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Order #${order.id}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text('Address: ${order.address}'),
                              Text('Email: ${order.clientEmail}'),
                              Text('Status: ${order.status.value}'),
                              if (order.maxTemperature != null)
                                Text(
                                  'Temp: ${order.minTemperature}°C - ${order.maxTemperature}°C',
                                ),
                              const SizedBox(height: 8),
                              _buildOrderActions(context, order),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderActions(BuildContext context, DeliveryOrder order) {
    final bloc = context.read<TripsBloc>();

    final canMarkDelivered =
        order.isPending() || order.status.value == 'IN_PROGRESS';

    if (!canMarkDelivered) return const SizedBox.shrink();

    return Align(
      alignment: Alignment.centerRight,
      child: ElevatedButton.icon(
        onPressed: () async {
          await bloc.markOrderAsDelivered(order.id);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Order marked as delivered')),
          );
        },
        icon: const Icon(Icons.check_circle),
        label: const Text('Mark as delivered'),
      ),
    );
  }
}
