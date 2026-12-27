import 'package:cargasafe/shared/presentation/widgets/app_scaffold.dart';
import 'package:cargasafe/trips/application/trips_bloc.dart';
import 'package:cargasafe/trips/presentation/widgets/trip_table_list_widget.dart';
import 'package:cargasafe/trips/presentation/widgets/trip_total_summary_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class TripsListScreen extends StatelessWidget {
  const TripsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // fuerza la creación del bloc si es necesario
    context.read<TripsBloc>();

    final theme = Theme.of(context);

    return AppScaffold(
      title: 'Trips',
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            TripTotalSummaryWidget(),
            SizedBox(height: 16),
            Expanded(child: TripTableListWidget()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/trips/create'),
        icon: const Icon(Icons.add),
        label: const Text('Create trip'),
        backgroundColor: theme.colorScheme.secondaryContainer,
        foregroundColor: theme.colorScheme.onSecondaryContainer,
      ),
    );
  }
}
