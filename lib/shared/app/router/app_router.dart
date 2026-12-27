import 'package:cargasafe/alerts/presentation/routing/alert_routes.dart';
import 'package:cargasafe/dashboard/presentation/routing/dashboard_routes.dart';
import 'package:cargasafe/fleet/presentation/fleet_routes.dart';
import 'package:cargasafe/trips/presentation/trips_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:cargasafe/iam/presentation/routing/iam_routes.dart';

import '../layout/main_layout.dart';
import 'package:cargasafe/shared/presentation/pages/page_not_found.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
  errorBuilder: (context, state) => const PageNotFound(),
  routes: [
    // public / auth routes (outside main application shell)
    ...iamRoutes,
    ShellRoute(
      builder: (context, state, child) => MainLayout(child: child),
      routes: [
        ...dashboardRoutes,
        ...alertRoutes,
        ...fleetRoutes,
        ...tripsRoutes,
      ],
    ),
  ],
);
