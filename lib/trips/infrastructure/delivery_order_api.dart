import 'package:cargasafe/shared/core/app_config.dart';
import 'package:cargasafe/trips/domain/model/delivery_order.dart';
import 'package:dio/dio.dart';
import 'delivery_order_assembler.dart';
import 'delivery_order_response.dart';

class DeliveryOrdersApi {
  final Dio _dio;
  final String baseUrl;
  final String endpoint = "/delivery-orders";

  DeliveryOrdersApi({Dio? dio, String? baseUrl})
      : _dio = dio ?? Dio(BaseOptions(baseUrl: AppConfig.baseUrl)),
        baseUrl = baseUrl ?? AppConfig.baseUrl;

  String get _full => endpoint;

  // ----------------------------------------------------
  // GET ALL DELIVERY ORDERS
  // ----------------------------------------------------
  Future<List<DeliveryOrder>> getAll() async {
    final response = await _dio.get(_full);

    final list = (response.data as List)
        .map((json) => DeliveryOrderResponse.fromJson(json))
        .toList();

    return list.map(DeliveryOrderAssembler.fromResource).toList();
  }

  // ----------------------------------------------------
  // MARK AS DELIVERED
  // ----------------------------------------------------
  Future<void> markAsDelivered(int orderId) async {
    await _dio.post("$_full/$orderId/delivery");
  }
}

class DeliveryOrderResource {}
