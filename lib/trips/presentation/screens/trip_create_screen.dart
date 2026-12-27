// lib/trips/presentation/screens/trip_create_screen.dart
import 'package:cargasafe/shared/presentation/widgets/app_scaffold.dart';
import 'package:cargasafe/trips/application/trips_bloc.dart';
import 'package:cargasafe/trips/domain/model/trip.dart';
import 'package:cargasafe/trips/domain/model/trip_status.dart';
import 'package:cargasafe/trips/domain/model/delivery_order.dart';
import 'package:cargasafe/trips/domain/model/delivery_order_status.dart';
import 'package:cargasafe/trips/presentation/widgets/delivery_order_form_dialog.dart';

import 'package:cargasafe/fleet/application/fleet_bloc.dart';
import 'package:cargasafe/fleet/application/fleet_state.dart';
import 'package:cargasafe/fleet/domain/model/device.dart';
import 'package:cargasafe/fleet/domain/model/vehicle.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class TripCreateScreen extends StatefulWidget {
  const TripCreateScreen({super.key});

  @override
  State<TripCreateScreen> createState() => _TripCreateScreenState();
}

class _TripCreateScreenState extends State<TripCreateScreen> {
  late TextEditingController driverNameController;
  late TextEditingController coDriverNameController;
  late TextEditingController vehicleIdController;
  late TextEditingController deviceImeiController;

  /// Lista local de delivery orders
  final List<DeliveryOrder> _deliveryOrders = [];

  /// Selección actual de vehicle/device
  Vehicle? _selectedVehicle;
  Device? _selectedDevice;
  bool _fleetInitialized = false;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    driverNameController = TextEditingController();
    coDriverNameController = TextEditingController();
    vehicleIdController = TextEditingController();
    deviceImeiController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Cargamos vehicles/devices una sola vez
    if (!_fleetInitialized) {
      final fleetBloc = context.read<FleetBloc>();
      fleetBloc.loadVehicles();
      fleetBloc.loadDevices();
      _fleetInitialized = true;
    }
  }

  @override
  void dispose() {
    driverNameController.dispose();
    coDriverNameController.dispose();
    vehicleIdController.dispose();
    deviceImeiController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // GUARDAR TRIP
  // ---------------------------------------------------------------------------
  Future<void> _saveTrip() async {
    if (driverNameController.text.isEmpty ||
        vehicleIdController.text.isEmpty ||
        _selectedDevice == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please fill all required fields and select a vehicle with an assigned device.',
          ),
        ),
      );
      return;
    }

    if (_deliveryOrders.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one delivery order')),
      );
      return;
    }

    setState(() => isSaving = true);

    final now = DateTime.now();

    // Parse IDs from form inputs
    int driverId = 1; // Valor por defecto si no se puede parsear
    try {
      // Intenta parsear driverId si contiene un número
      if (driverNameController.text.isNotEmpty) {
        final parsed = int.tryParse(driverNameController.text);
        if (parsed != null) {
          driverId = parsed;
        } else {
          // Si es texto (nombre), usa un ID por defecto
          driverId = 1;
        }
      }
    } catch (_) {
      driverId = 1;
    }

    // Parse coDriverId if provided
    int? coDriverId;
    if (coDriverNameController.text.isNotEmpty) {
      final parsed = int.tryParse(coDriverNameController.text);
      if (parsed != null) {
        coDriverId = parsed;
      }
    }

    int vehicleId = int.parse(vehicleIdController.text);
    int deviceId = _selectedDevice!.id ?? 1;
    int merchantId = 1; // ID de la empresa/merchant por defecto
    int originPointId = 1; // "Almacén Central Lima" - siempre es 1

    print('_saveTrip - Creating trip with:');
    print('  driverId: $driverId');
    print('  coDriverId: $coDriverId');
    print('  vehicleId: $vehicleId');
    print('  deviceId: $deviceId');
    print('  merchantId: $merchantId');
    print('  originPointId: $originPointId');

    final trip = Trip(
      id: 0, // lo asigna el backend
      driverId: driverId,
      coDriverId: coDriverId,
      vehicleId: vehicleId,
      deviceId: deviceId,
      merchantId: merchantId,
      originPointId: originPointId,
      originPoint: null,
      deliveryOrders: List.of(_deliveryOrders),
      createdAt: now,
      updatedAt: now,
      startedAt: null,
      completedAt: null,
      status: TripStatus.created,
    );

    final bloc = context.read<TripsBloc>();

    try {
      await bloc.createTrip(trip);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trip created successfully')),
      );

      context.pop(); // volver a la lista
    } catch (e) {
      if (!mounted) return;
      print('_saveTrip error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error creating trip: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // UI PARA DELIVERY ORDERS
  // ---------------------------------------------------------------------------

  void _openAddDeliveryOrderDialog() async {
    final result = await showDialog<DeliveryOrder>(
      context: context,
      builder: (ctx) => DeliveryOrderFormDialog(
        sequenceNumber: _deliveryOrders.length + 1,
      ),
    );

    if (result != null) {
      setState(() {
        _deliveryOrders.add(result);
      });
    }
  }

  void _editDeliveryOrder(int index) async {
    final result = await showDialog<DeliveryOrder>(
      context: context,
      builder: (ctx) => DeliveryOrderFormDialog(
        initialOrder: _deliveryOrders[index],
        sequenceNumber: _deliveryOrders[index].sequenceOrder,
      ),
    );

    if (result != null) {
      setState(() {
        _deliveryOrders[index] = result;
      });
    }
  }

  void _removeDeliveryOrder(int index) {
    setState(() {
      _deliveryOrders.removeAt(index);
    });
  }

  Widget _buildDeliveryOrdersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Delivery Orders',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              onPressed: _openAddDeliveryOrderDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_deliveryOrders.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blueGrey.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'No delivery orders yet. Tap + Add to create one.',
              style: TextStyle(color: Colors.black54),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _deliveryOrders.length,
            itemBuilder: (_, i) {
              final o = _deliveryOrders[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(o.address),
                  subtitle: Text(
                    'Email: ${o.clientEmail}\nSeq: ${o.sequenceOrder}',
                  ),
                  onTap: () => _editDeliveryOrder(i),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _removeDeliveryOrder(i),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppScaffold(
      title: 'Create Trip',
      showBackButton: true,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Trip Information',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // Driver Name
              TextField(
                controller: driverNameController,
                decoration: const InputDecoration(
                  labelText: 'Driver ID *',
                  border: OutlineInputBorder(),
                  hintText: 'Enter driver ID',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              // Co-Driver Name
              TextField(
                controller: coDriverNameController,
                decoration: const InputDecoration(
                  labelText: 'Co-Driver ID',
                  border: OutlineInputBorder(),
                  hintText: 'Enter co-driver ID (optional)',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              // VEHICLE: dropdown con vehículos
              BlocBuilder<FleetBloc, FleetState>(
                builder: (context, fleetState) {
                  final vehicles = fleetState.vehiclesState.data;
                  final isLoading = fleetState.vehiclesState.isLoading;

                  if (isLoading && vehicles.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (fleetState.vehiclesState.error != null &&
                      vehicles.isEmpty) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fleetState.vehiclesState.error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () =>
                              context.read<FleetBloc>().loadVehicles(),
                          child: const Text('Retry loading vehicles'),
                        ),
                      ],
                    );
                  }

                  final availableVehicles = vehicles;

                  return DropdownButtonFormField<Vehicle>(
                    initialValue: _selectedVehicle,
                    decoration: const InputDecoration(
                      labelText: 'Vehicle *',
                      border: OutlineInputBorder(),
                    ),
                    items: availableVehicles
                        .map(
                          (v) => DropdownMenuItem<Vehicle>(
                        value: v,
                        child: Text(v.plate),
                      ),
                    )
                        .toList(),
                    onChanged: (vehicle) {
                      final devices =
                          context.read<FleetBloc>().state.devicesState.data;

                      setState(() {
                        _selectedVehicle = vehicle;

                        if (vehicle == null) {
                          vehicleIdController.clear();
                          _selectedDevice = null;
                          deviceImeiController.clear();
                          return;
                        }

                        // guardamos el ID del vehicle
                        if (vehicle.id != null) {
                          vehicleIdController.text = vehicle.id.toString();
                        }

                        // ==== Buscar device asignado ====
                        Device? found;

                        // 1) por IMEIs del vehicle
                        if (vehicle.deviceImeis.isNotEmpty) {
                          try {
                            found = devices.firstWhere(
                                  (d) =>
                              vehicle.deviceImeis
                                  .contains(d.imei.trim()) ||
                                  vehicle.deviceImeis
                                      .contains(d.imei.toUpperCase()),
                            );
                          } catch (_) {
                            // no encontrado, seguimos
                          }
                        }

                        // 2) si no se encontró, por plate
                        if (found == null) {
                          try {
                            found = devices.firstWhere(
                                  (d) => d.vehiclePlate == vehicle.plate,
                            );
                          } catch (_) {
                            // tampoco encontrado
                          }
                        }

                        _selectedDevice = found;

                        if (found != null) {
                          deviceImeiController.text = found.imei;
                        } else {
                          deviceImeiController.clear();
                        }
                      });
                    },
                  );
                },
              ),
              const SizedBox(height: 16),

              TextField(
                controller: deviceImeiController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Device IMEI',
                  border: OutlineInputBorder(),
                  hintText: 'Automatically filled from selected vehicle',
                ),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: const Text(
                  'Origin Point: Almacén Central Lima',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.blue,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              _buildDeliveryOrdersSection(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isSaving ? null : _saveTrip,
        icon: isSaving
            ? const SizedBox(
          height: 18,
          width: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
          ),
        )
            : const Icon(Icons.check),
        label: Text(isSaving ? 'Saving...' : 'Create trip'),
        backgroundColor: theme.colorScheme.secondaryContainer,
        foregroundColor: theme.colorScheme.onSecondaryContainer,
      ),
    );
  }
}
