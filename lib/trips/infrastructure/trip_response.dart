import 'package:cargasafe/trips/infrastructure/delivery_order_response.dart';
import 'package:cargasafe/trips/infrastructure/origin_point_response.dart';

class TripResource {
  final int id;
  final int driverId;
  final int? coDriverId;
  final int deviceId;
  final int vehicleId;
  final int merchantId;
  final String status;
  final String createdAt;
  final String updatedAt;
  final String? startedAt;
  final String? completedAt;
  final OriginPointResponse originPoint;
  final List<DeliveryOrderResponse> deliveryOrders;

  TripResource({
    required this.id,
    required this.driverId,
    this.coDriverId,
    required this.deviceId,
    required this.vehicleId,
    required this.merchantId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.startedAt,
    this.completedAt,
    required this.originPoint,
    required this.deliveryOrders,
  });

  factory TripResource.fromJson(Map<String, dynamic> json) {
    // Handle missing or null originPoint gracefully
    final originPointData = json['originPoint'];
    if (originPointData == null) {
      throw Exception('Trip must have an originPoint. Received: $json');
    }

    final deliveryOrdersData = json['deliveryOrders'] ?? [];
    if (deliveryOrdersData is! List) {
      throw Exception('deliveryOrders must be a list, got: ${deliveryOrdersData.runtimeType}');
    }

    return TripResource(
      id: json['id'] ?? 0,
      driverId: json['driverId'] ?? 0,
      coDriverId: json['coDriverId'],
      deviceId: json['deviceId'] ?? 0,
      vehicleId: json['vehicleId'] ?? 0,
      merchantId: json['merchantId'] ?? 0,
      status: json['status'] ?? 'UNKNOWN',
      createdAt: json['createdAt'] ?? DateTime.now().toIso8601String(),
      updatedAt: json['updatedAt'] ?? DateTime.now().toIso8601String(),
      startedAt: json['startedAt'],
      completedAt: json['completedAt'],
      originPoint: OriginPointResponse.fromJson(originPointData),
      deliveryOrders: (deliveryOrdersData as List)
          .map((x) => DeliveryOrderResponse.fromJson(x as Map<String, dynamic>))
          .toList(),
    );
  }
}

class CreateTripResource {
  final int driverId;
  final int deviceId;
  final int vehicleId;
  final int merchantId;
  final int originPointId;
  final List<CreateTripDeliveryOrderResource> deliveryOrders;

  CreateTripResource({
    required this.driverId,
    required this.deviceId,
    required this.vehicleId,
    required this.merchantId,
    required this.originPointId,
    required this.deliveryOrders,
  });

  Map<String, dynamic> toJson() {
    return {
      'driverId': driverId,
      'deviceId': deviceId,
      'vehicleId': vehicleId,
      'merchantId': merchantId,
      'originPointId': originPointId,
      'deliveryOrders': deliveryOrders.map((d) => d.toJson()).toList(),
    };
  }
}

class CreateTripDeliveryOrderResource {
  final String clientEmail;
  final String address;
  final double latitude;
  final double longitude;
  final int sequenceOrder;
  final double? maxHumidity;
  final double? minHumidity;
  final double? maxTemperature;
  final double? minTemperature;
  final double? maxVibration;

  CreateTripDeliveryOrderResource({
    required this.clientEmail,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.sequenceOrder,
    this.maxHumidity,
    this.minHumidity,
    this.maxTemperature,
    this.minTemperature,
    this.maxVibration,
  });

  Map<String, dynamic> toJson() {
    return {
      'clientEmail': clientEmail,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'sequenceOrder': sequenceOrder,
      'maxHumidity': maxHumidity,
      'minHumidity': minHumidity,
      'maxTemperature': maxTemperature,
      'minTemperature': minTemperature,
      'maxVibration': maxVibration,
    };
  }
}
