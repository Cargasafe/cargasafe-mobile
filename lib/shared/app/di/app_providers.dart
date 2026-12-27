// lib/shared/app/di/app_providers.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// ============ DASHBOARD ============
import 'package:cargasafe/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:cargasafe/dashboard/application/dashboard_service.dart';
import 'package:cargasafe/dashboard/infrastructure/repositories/dashboard_repository.dart';
import 'package:cargasafe/dashboard/infrastructure/datasources/dashboard_remote_datasource.dart';
import 'package:cargasafe/dashboard/infrastructure/services/dashboard_api_service.dart';

// ============ ALERTS ============
import 'package:cargasafe/alerts/application/alert_bloc.dart';
import 'package:cargasafe/alerts/application/alert_event.dart';
import 'package:cargasafe/alerts/infrastructure/alert_api.dart';

// ============ TRIPS ============
import 'package:cargasafe/trips/application/trips_bloc.dart';

// ============ FLEET (NUEVO, versión BLoC) ============
import 'package:dio/dio.dart';
import 'package:cargasafe/fleet/application/fleet_bloc.dart';
import 'package:cargasafe/fleet/infrastructure/device_api.dart';
import 'package:cargasafe/fleet/infrastructure/vehicle_api.dart';

// ============ CONFIG ============
import 'package:cargasafe/shared/core/app_config.dart';
// ============ IAM ============
import 'package:cargasafe/iam/application/auth_bloc.dart';
import 'package:cargasafe/iam/infrastructure/repositories/auth_repository.dart';
import 'package:cargasafe/iam/infrastructure/auth_storage.dart';
// ============ DIO INTERCEPTOR ============
import 'package:cargasafe/shared/infrastructure/dio/auth_interceptor.dart';

import '../../../trips/infrastructure/delivery_order_api.dart';
import '../../../trips/infrastructure/trip_api.dart';

final List<SingleChildWidget> appProviders = [
  // ===== AUTH STORAGE (singleton for all interceptors) =====
  Provider<AuthStorage>(
    create: (_) => AuthStorage(),
  ),

  // ===== DASHBOARD =====
  ChangeNotifierProvider<DashboardProvider>(
    create: (context) {
      final authStorage = context.read<AuthStorage>();
      final dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );
      dio.interceptors.add(AuthInterceptor(authStorage));

      final dashboardDS = DashboardRemoteDataSource(
        apiService: DashboardApiService(dio: dio),
      );
      final dashboardRepo = DashboardRepository(remoteDataSource: dashboardDS);
      final dashboardService = DashboardService(repository: dashboardRepo);
      return DashboardProvider(service: dashboardService);
    },
  ),

  // ===== ALERTS =====
  BlocProvider<AlertBloc>(
    create: (context) {
      final authStorage = context.read<AuthStorage>();
      final dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );
      dio.interceptors.add(AuthInterceptor(authStorage));

      final alertsApi = AlertsApi(dio: dio, baseUrl: AppConfig.baseUrl);
      final bloc = AlertBloc(alertsApi)..add(LoadAlerts());
      return bloc;
    },
  ),

  // ===== TRIPS =====
  BlocProvider<TripsBloc>(
    create: (context) {
      final authStorage = context.read<AuthStorage>();
      final dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );
      dio.interceptors.add(AuthInterceptor(authStorage));
      final tripsApi = TripsApi(dio: dio, baseUrl: AppConfig.baseUrl);
      final deliveryOrdersApi = DeliveryOrdersApi(dio: dio, baseUrl: AppConfig.baseUrl);
      return TripsBloc(tripsApi: tripsApi, deliveryOrdersApi: deliveryOrdersApi);
    },
  ),

  // ===== FLEET (BLoC + APIs directas) =====
  BlocProvider<FleetBloc>(
    create: (context) {
      final authStorage = context.read<AuthStorage>();
      final dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );
      dio.interceptors.add(AuthInterceptor(authStorage));

      final deviceApi = DeviceApi(dio: dio, baseUrl: AppConfig.baseUrl);
      final vehicleApi = VehicleApi(dio: dio, baseUrl: AppConfig.baseUrl);

      return FleetBloc(
        deviceApi: deviceApi,
        vehicleApi: vehicleApi,
      );
    },
  ),

  // ===== IAM =====
  BlocProvider<AuthBloc>(
    create: (context) {
      final authStorage = context.read<AuthStorage>();
      final repo = AuthRepository();
      return AuthBloc(repository: repo, storage: authStorage);
    },
  ),
];
