import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../application/fleet_bloc.dart';
import '../../application/fleet_state.dart';
import '../widgets/vehicle_kpi_summary_widget.dart';
import '../widgets/vehicle_table_list_widget.dart';
import '../widgets/vehicle_create_edit_dialog.dart';
import '../../../shared/presentation/utils/error_dialog_service.dart';
import '../../../shared/presentation/widgets/app_scaffold.dart';

class FleetVehiclesListScreen extends StatelessWidget {
  const FleetVehiclesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FleetBloc, FleetState>(
      listenWhen: (prev, next) =>
      prev.vehiclesState.error != next.vehiclesState.error,
      listener: (context, state) {
        final error = state.vehiclesState.error;
        if (error != null) {
          ErrorDialogService.showErrorDialog(
            context,
            title: 'Fleet Vehicle Management Error',
            message: error,
          );
        }
      },
      builder: (context, state) {
        final bloc = context.read<FleetBloc>();

        // Carga inicial
        if (!state.vehiclesState.isLoading &&
            state.vehiclesState.data.isEmpty) {
          bloc.loadVehicles();
        }

        // Contadores para los KPI (igual que en el frontend web)
        final inService = state.inServiceCount;
        final outOfService = state.outOfServiceCount;
        final maintenance = state.maintenanceCount;
        final retired = state.retiredCount;

        return AppScaffold(
          title: 'Vehicles',
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              final created =
              await VehicleCreateEditDialog.show(context);
              if (created != null) {
                await bloc.createVehicle(created);
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Vehicle'),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VehicleKpiSummaryWidget(
                    inService: inService,
                    outOfService: outOfService,
                    maintenance: maintenance,
                    retired: retired,
                  ),
                  const SizedBox(height: 16),
                  VehicleTableListWidget(
                    vehicles: state.vehiclesState.data,
                    onView: (v) {
                      if (v.id != null) {
                        context.push('/fleet/vehicles/${v.id}');
                      }
                    },
                    onEdit: (v) async {
                      final updated =
                      await VehicleCreateEditDialog.show(
                        context,
                        initial: v,
                      );
                      if (updated != null) {
                        await bloc.updateVehicle(updated);
                      }
                    },
                    onDelete: (v) {
                      if (v.id != null) {
                        bloc.deleteVehicle(v.id!);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
