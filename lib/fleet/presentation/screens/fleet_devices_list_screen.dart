import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../application/fleet_bloc.dart';
import '../../application/fleet_state.dart';
import '../widgets/device_table_list_widget.dart';
import '../widgets/device_create_edit_dialog.dart';
import '../../../shared/presentation/utils/error_dialog_service.dart';
import '../../../shared/presentation/widgets/app_scaffold.dart';

class FleetDevicesListScreen extends StatelessWidget {
  const FleetDevicesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FleetBloc, FleetState>(
      listenWhen: (prev, next) =>
      prev.devicesState.error != next.devicesState.error,
      listener: (context, state) {
        final error = state.devicesState.error;
        if (error != null) {
          ErrorDialogService.showErrorDialog(
            context,
            title: 'IoT Device Management Error',
            message: error,
          );
        }
      },
      builder: (context, state) {
        final bloc = context.read<FleetBloc>();

        // Carga inicial
        if (!state.devicesState.isLoading &&
            state.devicesState.data.isEmpty) {
          bloc.loadDevices();
        }

        return AppScaffold(
          title: 'IoT Devices',
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              final created =
              await DeviceCreateEditDialog.show(context);
              if (created != null) {
                await bloc.createDevice(created);
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('Register'),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: DeviceTableListWidget(
                devices: state.devicesState.data,
                onView: (d) {
                  if (d.id != null) {
                    context.push('/fleet/devices/${d.id}');
                  }
                },
                onEdit: (d) async {
                  final updated =
                  await DeviceCreateEditDialog.show(
                    context,
                    initial: d,
                  );
                  if (updated != null) {
                    await bloc.updateDevice(updated);
                  }
                },
                onDelete: (d) {
                  if (d.id != null) {
                    bloc.deleteDevice(d.id!);
                  }
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
