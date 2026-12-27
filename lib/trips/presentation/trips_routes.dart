import 'package:cargasafe/trips/presentation/screens/trips_list_screen.dart';
import 'package:cargasafe/trips/presentation/screens/trip_detail_screen.dart';
import 'package:cargasafe/trips/presentation/screens/trip_create_screen.dart';
import 'package:go_router/go_router.dart';

final List<GoRoute> tripsRoutes = [
  GoRoute(
    path: '/trips',
    name: 'trips',
    builder: (_, __) => const TripsListScreen(),
    routes: [
      GoRoute(
        path: 'create',
        name: 'trips-create',
        builder: (_, __) => const TripCreateScreen(),
      ),
      GoRoute(
        path: ':id',
        name: 'trip-detail',
        builder: (_, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '0') ?? 0;
          return TripDetailScreen(tripId: id);
        },
      ),
    ],
  ),
];
