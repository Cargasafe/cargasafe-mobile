import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../application/fleet_bloc.dart';
import '../../application/fleet_state.dart';
import '../../domain/model/device.dart';
import '../../domain/model/vehicle.dart';
import '../styles/fleet_styles.dart';
import '../../../shared/presentation/widgets/app_scaffold.dart';
import '../widgets/device_form_sheet.dart';

class DeviceDetailScreen extends StatefulWidget {
  final int deviceId;

  const DeviceDetailScreen({super.key, required this.deviceId});

  @override
  State<DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<DeviceDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<FleetBloc>().loadDeviceById(widget.deviceId);
  }

  Future<void> _reload() async {
    await context.read<FleetBloc>().loadDeviceById(widget.deviceId);
  }

  Future<void> _openUpdateFirmwareDialog(
      BuildContext context, Device device) async {
    final bloc = context.read<FleetBloc>();
    final controller = TextEditingController(text: device.firmware);

    final newFirmware = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update firmware'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Firmware version',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Update'),
          ),
        ],
      ),
    );

    if (newFirmware != null &&
        newFirmware.isNotEmpty &&
        device.id != null) {
      await bloc.updateDeviceFirmware(device.id!, newFirmware);
      await _reload();
    }
  }

  Future<void> _openAssignVehicleDialog(
      BuildContext context, Device device) async {
    final bloc = context.read<FleetBloc>();

    await bloc.loadVehicles();
    final vehicles = bloc.state.vehiclesState.data;

    if (!mounted) return;

    if (vehicles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No vehicles available')),
      );
      return;
    }

    Vehicle selected = vehicles.first;

    final result = await showDialog<Vehicle>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Assign to vehicle'),
        content: DropdownButtonFormField<Vehicle>(
          value: selected,
          items: vehicles
              .map(
                (v) => DropdownMenuItem<Vehicle>(
              value: v,
              child: Text('${v.plate} — ${v.type}'),
            ),
          )
              .toList(),
          onChanged: (value) {
            if (value != null) selected = value;
          },
          decoration: const InputDecoration(labelText: 'Vehicle'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, selected),
            child: const Text('Assign'),
          ),
        ],
      ),
    );

    if (result != null && result.id != null) {
      await bloc.assignDeviceToVehicle(result.id!, device.imei);
      await _reload();
    }
  }

  Future<void> _unlinkVehicle(BuildContext context, Device device) async {
    final bloc = context.read<FleetBloc>();
    final plate = device.vehiclePlate;

    if (plate == null) return;

    await bloc.loadVehicles();
    final vehicles = bloc.state.vehiclesState.data;

    Vehicle? vehicle;
    try {
      vehicle = vehicles.firstWhere((v) => v.plate == plate);
    } catch (_) {
      vehicle = null;
    }

    if (!mounted) return;

    if (vehicle == null || vehicle.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vehicle $plate not found')),
      );
      return;
    }

    await bloc.unassignDeviceFromVehicle(vehicle.id!, device.imei);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FleetBloc, FleetState>(
      builder: (context, state) {
        final device = state.deviceState.data;

        return AppScaffold(
          title: 'Device Detail',
          showBackButton: true,
          floatingActionButton: device == null
              ? null
              : FloatingActionButton(
            onPressed: () async {
              final updated = await showDeviceFormBottomSheet(
                context,
                initial: device,
              );
              if (updated != null) {
                await context.read<FleetBloc>().updateDevice(updated);
              }
            },
            child: const Icon(Icons.edit),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: state.deviceState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : device == null
                ? const Center(child: Text('Device not found'))
                : ListView(
              children: [
                Container(
                  decoration: FleetStyles.cardDeco,
                  padding: FleetStyles.cardPadding,
                  child: DefaultTextStyle.merge(
                    style: const TextStyle(fontSize: 16),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          'IMEI: ${device.imei}',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text('Status: '
                            '${device.online ? 'Online' : 'Offline'}'),
                        Text('Firmware: ${device.firmware}'),
                        Text(
                          'Vehicle: ${device.vehiclePlate ?? '—'}',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (state.devicesState.isLoading)
                  const LinearProgressIndicator(),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: device.id == null
                          ? null
                          : () async {
                        await context
                            .read<FleetBloc>()
                            .updateDeviceOnline(
                          device.id!,
                          !device.online,
                        );
                        await _reload();
                      },
                      child: Text(
                        device.online
                            ? 'Set Offline'
                            : 'Set Online',
                      ),
                    ),
                    OutlinedButton(
                      onPressed: device.id == null
                          ? null
                          : () => _openUpdateFirmwareDialog(
                        context,
                        device,
                      ),
                      child: const Text('Update firmware'),
                    ),
                    OutlinedButton(
                      onPressed: () =>
                          _openAssignVehicleDialog(
                              context, device),
                      child: const Text('Link to vehicle'),
                    ),
                    OutlinedButton(
                      onPressed: device.vehiclePlate == null
                          ? null
                          : () => _unlinkVehicle(
                        context,
                        device,
                      ),
                      child: const Text('Unlink vehicle'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
