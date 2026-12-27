import 'package:cargasafe/alerts/presentation/screens/alert_screen/alerts_screen.dart';
import 'package:go_router/go_router.dart';

final List<GoRoute> alertRoutes = [
  GoRoute(
    path: '/alerts',
    name: 'alerts',
    builder: (_, __) => const AlertsPage(),
  ),
];