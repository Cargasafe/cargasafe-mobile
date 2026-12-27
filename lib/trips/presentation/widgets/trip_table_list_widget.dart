// lib/trips/presentation/widgets/trip_table_list_widget.dart
import 'package:cargasafe/trips/application/trips_bloc.dart';
import 'package:cargasafe/trips/application/trips_state.dart';
import 'package:cargasafe/trips/domain/model/trip.dart';
import 'package:cargasafe/trips/domain/model/trip_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class TripTableListWidget extends StatefulWidget {
  const TripTableListWidget({super.key});

  @override
  State<TripTableListWidget> createState() => _TripTableListWidgetState();
}

class _TripTableListWidgetState extends State<TripTableListWidget> {
  String search = "";
  String filter = "all";
  String order = "desc";

  Trip? selected;
  bool showToast = false;
  String toastMessage = "";

  @override
  void initState() {
    super.initState();
    // igual que el store en Angular: cargar lista + summary
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final bloc = context.read<TripsBloc>();
        bloc.loadTrips();
        bloc.loadTotalTripsSummary();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TripsBloc, TripsState>(
      builder: (context, state) {
        // Si hay error, muéstralo
        if (state.trips.isError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Error: ${state.trips.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    final bloc = context.read<TripsBloc>();
                    bloc.loadTrips();
                    bloc.loadTotalTripsSummary();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        // Si está cargando, muestra loader
        if (state.trips.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final list = _applyFilters(state.trips.data);

        // Si no hay datos
        if (list.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.inbox, size: 48, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('No trips found'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    final bloc = context.read<TripsBloc>();
                    bloc.loadTrips();
                    bloc.loadTotalTripsSummary();
                  },
                  child: const Text('Refresh'),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            _buildFilters(),
            Expanded(
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final trip = list[i];
                  return ListTile(
                    title: Text("Trip #${trip.id}"),
                    subtitle: Text("Driver: ${trip.driverId}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.visibility),
                          onPressed: () => context.push('/trips/${trip.id}'),
                        ),
                        if (trip.isCreated())
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _openModifyModal(trip),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            if (showToast)
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  toastMessage,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
          ],
        );
      },
    );
  }

  //-------------------------------------------------------------------------
  // FILTERS
  //-------------------------------------------------------------------------

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          TextField(
            decoration: const InputDecoration(labelText: "Search"),
            onChanged: (v) => setState(() => search = v),
          ),
          Row(
            children: [
              DropdownButton<String>(
                value: filter,
                items: const [
                  DropdownMenuItem(value: "all", child: Text("All")),
                  DropdownMenuItem(value: "0", child: Text("Completado")),
                  DropdownMenuItem(value: "1", child: Text("Cancelado")),
                  DropdownMenuItem(value: "2", child: Text("En curso")),
                  DropdownMenuItem(value: "3", child: Text("Programado")),
                ],
                onChanged: (v) => setState(() => filter = v!),
              ),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: order,
                items: const [
                  DropdownMenuItem(value: "desc", child: Text("Recent")),
                  DropdownMenuItem(value: "asc", child: Text("Oldest")),
                ],
                onChanged: (v) => setState(() => order = v!),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Trip> _applyFilters(List<Trip> items) {
    var list = [...items];

    // SEARCH
    if (search.isNotEmpty) {
      final q = search.toLowerCase();
      list = list
          .where(
            (t) =>
        t.id.toString().contains(q) ||
            t.driverId.toString().contains(q),
      )
          .toList();
    }

    // FILTER BY STATUS (como en Angular)
    list = list.where((t) {
      if (filter == "all") return true;

      switch (filter) {
        case "0": // Completado
          return t.status == TripStatus.completed;
        case "1": // Cancelado
          return t.status == TripStatus.cancelled;
        case "2": // En curso
          return t.status == TripStatus.inProgress;
        case "3": // Programado / creado
          return t.status == TripStatus.created;
      }
      return true;
    }).toList();

    // ORDER
    if (order == "desc") {
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } else {
      list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }

    return list;
  }

  //-------------------------------------------------------------------------
  // MODIFY BOTTOM SHEET
  //-------------------------------------------------------------------------

  void _openModifyModal(Trip trip) {
    selected = trip;

    showModalBottomSheet(
      context: context,
      builder: (_) => _buildModifySheet(),
    );
  }

  Widget _buildModifySheet() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Modificar viaje", style: TextStyle(fontSize: 18)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _confirmModify(),
            child: const Text("Guardar cambios"),
          ),
        ],
      ),
    );
  }

  void _confirmModify() {
    Navigator.pop(context);

    setState(() {
      toastMessage = "Trip updated";
      showToast = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => showToast = false);
    });
  }
}
