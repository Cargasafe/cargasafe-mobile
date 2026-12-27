import 'package:cargasafe/dashboard/presentation/pages/dashboard_page/dashboard_page.dart';
import 'package:cargasafe/dashboard/presentation/pages/trip_detail_page/trip_detail_page.dart';
import 'package:go_router/go_router.dart';

final List<GoRoute> dashboardRoutes = [
  GoRoute(
    path: '/dashboard',
    name: 'dashboard',
    builder: (_, __) => const DashboardPage(),
    routes: [
      GoRoute(
        path: 'trips/:id',
        name: 'dashboard-trip-detail',
        builder: (_, state) {
          final id = state.pathParameters['id'] ?? '0';
          return TripDetailPage(tripId: id);
        },
      ),
    ],
  ),
];

