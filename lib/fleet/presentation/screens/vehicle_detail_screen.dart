import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../application/fleet_bloc.dart';
import '../../application/fleet_state.dart';
import '../../domain/model/vehicle.dart';
import '../../domain/model/vehicle_status.dart';
import '../../domain/model/device.dart';
import '../styles/fleet_styles.dart';
import '../../../shared/presentation/widgets/app_scaffold.dart';
import '../widgets/vehicle_form_sheet.dart';

class VehicleDetailScreen extends StatefulWidget {
  final int vehicleId;

  const VehicleDetailScreen({super.key, required this.vehicleId});

  @override
  State<VehicleDetailScreen> createState() => _VehicleDetailScreenState();
}

class _VehicleDetailScreenState extends State<VehicleDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<FleetBloc>().loadVehicleById(widget.vehicleId);
  }

  Future<void> _reload() async {
    await context.read<FleetBloc>().loadVehicleById(widget.vehicleId);
  }

  Future<void> _openAssignDeviceDialog(
      BuildContext context,
      Vehicle vehicle,
      ) async {
    final bloc = context.read<FleetBloc>();

    // Cargamos devices para tener datos frescos
    await bloc.loadDevices();
    final devices = bloc.state.devicesState.data;

    // Solo los que no tienen vehículo asignado (opcional)
    final available = devices.where((d) => d.vehiclePlate == null).toList();

    if (!mounted) return;

    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No available IoT devices to assign')),
      );
      return;
    }

    Device selected = available.first;

    final result = await showDialog<Device>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Assign IoT Device'),
        content: DropdownButtonFormField<Device>(
          value: selected,
          items: available
              .map(
                (d) => DropdownMenuItem<Device>(
              value: d,
              child: Text(
                '${d.imei} — ${d.online ? 'Online' : 'Offline'}',
              ),
            ),
          )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              selected = value;
            }
          },
          decoration: const InputDecoration(labelText: 'Device'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(selected),
            child: const Text('Assign'),
          ),
        ],
      ),
    );

    if (result != null && vehicle.id != null) {
      await bloc.assignDeviceToVehicle(vehicle.id!, result.imei);
      await _reload();
    }
  }

  Future<void> _openUnassignDeviceDialog(
      BuildContext context,
      Vehicle vehicle,
      ) async {
    final bloc = context.read<FleetBloc>();

    if (vehicle.id == null || vehicle.deviceImeis.isEmpty) return;

    String? selectedImei;

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setInnerState) {
          return AlertDialog(
            title: const Text('Unassign IoT Device'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final imei in vehicle.deviceImeis)
                  RadioListTile<String>(
                    title: Text(imei),
                    value: imei,
                    groupValue: selectedImei,
                    onChanged: (value) {
                      setInnerState(() => selectedImei = value);
                    },
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: selectedImei == null
                    ? null
                    : () => Navigator.of(ctx).pop(selectedImei),
                child: const Text('Unassign'),
              ),
            ],
          );
        },
      ),
    );

    if (result != null) {
      await bloc.unassignDeviceFromVehicle(vehicle.id!, result);
      await _reload();
    }
  }

  Future<void> _unassignAllDevices(Vehicle vehicle) async {
    final bloc = context.read<FleetBloc>();

    if (vehicle.id == null || vehicle.deviceImeis.isEmpty) return;

    for (final imei in vehicle.deviceImeis) {
      await bloc.unassignDeviceFromVehicle(vehicle.id!, imei);
    }
    await _reload();
  }


  Future<void> _confirmRetireVehicle(Vehicle vehicle) async {
    if (vehicle.id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Retire vehicle ${vehicle.plate}?'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to retire this vehicle?'),
            SizedBox(height: 8),
            Text(
              'Once a vehicle is set to RETIRED, its status cannot be changed '
                  'again. You will only be able to delete it from the fleet and it '
                  'will not be able to assign any devices.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Yes, retire vehicle'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await context
          .read<FleetBloc>()
          .updateVehicleStatus(vehicle.id!, VehicleStatus.retired);
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FleetBloc, FleetState>(
      builder: (context, state) {
        final vehicle = state.vehicleState.data;

        return AppScaffold(
          title: 'Vehicle Detail',
          showBackButton: true,
          floatingActionButton: vehicle == null
              ? null
              : FloatingActionButton(
            onPressed: () async {
              final updated = await showVehicleFormBottomSheet(
                context,
                initial: vehicle,
              );
              if (updated != null) {
                await context.read<FleetBloc>().updateVehicle(updated);
              }
            },
            child: const Icon(Icons.edit),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: state.vehicleState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : vehicle == null
                ? const Center(child: Text('Vehicle not found'))
                : ListView(
              children: [
                Container(
                  decoration: FleetStyles.cardDeco,
                  padding: FleetStyles.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Plate: ${vehicle.plate}',
                        style:
                        Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text('Type: ${vehicle.type.toUpperCase()}'),
                      Text(
                        'Status: ${vehicle.status.replaceAll('_', ' ')}',
                      ),
                      Text(
                        'Odometer: ${vehicle.odometerKm} km',
                      ),
                      Text(
                        'Capabilities: '
                            '${vehicle.capabilities.isNotEmpty ? vehicle.capabilities.join(', ') : '—'}',
                      ),
                      Text(
                        'IoT Devices: '
                            '${vehicle.deviceImeis.isNotEmpty ? vehicle.deviceImeis.join(', ') : '—'}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (state.vehiclesState.isLoading)
                  const LinearProgressIndicator(),
                const SizedBox(height: 12),

                // === Quick actions ===
                Builder(
                  builder: (context) {
                    final bool isRetired =
                        vehicle.status == VehicleStatus.retired;

                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton(
                          onPressed: vehicle.id == null || isRetired
                              ? null
                              : () async {
                            await context
                                .read<FleetBloc>()
                                .updateVehicleStatus(
                              vehicle.id!,
                              VehicleStatus.inService,
                            );
                            await _reload();
                          },
                          child: const Text('Set In Service'),
                        ),
                        FilledButton.tonal(
                          onPressed: vehicle.id == null || isRetired
                              ? null
                              : () async {
                            await context
                                .read<FleetBloc>()
                                .updateVehicleStatus(
                              vehicle.id!,
                              VehicleStatus.outOfService,
                            );
                            await _reload();
                          },
                          child: const Text('Set Out of Service'),
                        ),
                        FilledButton.tonal(
                          onPressed: vehicle.id == null || isRetired
                              ? null
                              : () async {
                            await context
                                .read<FleetBloc>()
                                .updateVehicleStatus(
                              vehicle.id!,
                              VehicleStatus.maintenance,
                            );
                            await _reload();
                          },
                          child: const Text('Set in Maintenance'),
                        ),
                        OutlinedButton(
                          // botón que abre el diálogo de retiro
                          onPressed: vehicle.id == null || isRetired
                              ? null
                              : () => _confirmRetireVehicle(vehicle),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                          ),
                          child: const Text('Set as Retired'),
                        ),
                        OutlinedButton(
                          onPressed: vehicle.id == null || isRetired
                              ? null
                              : () => _openAssignDeviceDialog(
                            context,
                            vehicle,
                          ),
                          child: const Text('Assign IoT device'),
                        ),
                        OutlinedButton(
                          onPressed: vehicle.id == null ||
                              vehicle.deviceImeis.isEmpty ||
                              isRetired
                              ? null
                              : () => _openUnassignDeviceDialog(
                            context,
                            vehicle,
                          ),
                          child: const Text('Unassign device'),
                        ),
                        OutlinedButton(
                          onPressed: vehicle.id == null ||
                              vehicle.deviceImeis.isEmpty ||
                              isRetired
                              ? null
                              : () => _unassignAllDevices(vehicle),
                          child: const Text('Unassign all'),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
