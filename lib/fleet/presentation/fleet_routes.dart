import 'package:cargasafe/fleet/presentation/screens/fleet_vehicles_list_screen.dart';
import 'package:cargasafe/fleet/presentation/screens/fleet_devices_list_screen.dart';
import 'package:cargasafe/fleet/presentation/screens/device_detail_screen.dart';
import 'package:cargasafe/fleet/presentation/screens/vehicle_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';



final List<RouteBase> fleetRoutes = <RouteBase>[
  // Lista de vehículos
  GoRoute(
    path: '/fleet/vehicles',
    name: 'fleet-vehicles',
    builder: (BuildContext context, GoRouterState state) {
      return const FleetVehiclesListScreen();
    },
  ),

  // Detalle de vehículo
  GoRoute(
    path: '/fleet/vehicles/:id',
    name: 'fleet-vehicle-detail',
    builder: (BuildContext context, GoRouterState state) {
      final idParam = state.pathParameters['id'];
      final id = int.tryParse(idParam ?? '');
      if (id == null) {
        // Si algo raro pasa con el id, mejor volvemos a la lista
        return const FleetVehiclesListScreen();
      }
      return VehicleDetailScreen(vehicleId: id);
    },
  ),

  // Lista de devices
  GoRoute(
    path: '/fleet/devices',
    name: 'fleet-devices',
    builder: (BuildContext context, GoRouterState state) {
      return const FleetDevicesListScreen();
    },
  ),

  // Detalle de device
  GoRoute(
    path: '/fleet/devices/:id',
    name: 'fleet-device-detail',
    builder: (BuildContext context, GoRouterState state) {
      final idParam = state.pathParameters['id'];
      final id = int.tryParse(idParam ?? '');
      if (id == null) {
        return const FleetDevicesListScreen();
      }
      return DeviceDetailScreen(deviceId: id);
    },
  ),
];
