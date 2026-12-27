import '../../domain/entities/trip.dart';
import '../../domain/entities/alert.dart';
import '../../domain/entities/incidents_by_month.dart';
import '../../domain/enums/alert_type.dart';
import '../../domain/enums/alert_severity.dart';
import '../../domain/enums/trip_status.dart';
import '../../domain/value_objects/sensor_data.dart';
import '../services/dashboard_api_service.dart';

class DashboardRemoteDataSource {
  final DashboardApiService _apiService;

  DashboardRemoteDataSource({DashboardApiService? apiService})
      : _apiService = apiService ?? DashboardApiService();

  // Get all trips
  Future<List<Trip>> getTrips() async {
    try {
      final jsonList = await _apiService.getTrips();
      print('DashboardRemoteDataSource: getTrips received ${jsonList.length} items');
      print('First trip data: ${jsonList.isNotEmpty ? jsonList[0] : 'empty'}');
      return jsonList.map((json) => _tripFromJson(json)).toList();
    } catch (e) {
      print('DashboardRemoteDataSource: Error fetching trips: $e');
      throw Exception('Error fetching trips: $e');
    }
  }

  // Get trip by ID
  Future<Trip> getTripById(String id) async {
    try {
      final jsonData = await _apiService.getTripById(id);
      return _tripFromJson(jsonData);
    } catch (e) {
      throw Exception('Error fetching trip: $e');
    }
  }

  // Get all alerts
  Future<List<Alert>> getAlerts() async {
    try {
      final jsonList = await _apiService.getAlerts();
      return jsonList.map((json) => _alertFromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching alerts: $e');
    }
  }

  // Get alerts by trip ID
  Future<List<Alert>> getAlertsByTripId(String tripId) async {
    try {
      final jsonList = await _apiService.getAlertsByTripId(tripId);
      return jsonList.map((json) => _alertFromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching alerts: $e');
    }
  }

  // Get incidents by month
  Future<List<IncidentsByMonth>> getIncidentsByMonth() async {
    try {
      final jsonList = await _apiService.getIncidentsByMonth();
      return jsonList.map((json) => _incidentsByMonthFromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching incidents: $e');
    }
  }

  // Private mapper methods
  Trip _tripFromJson(Map<String, dynamic> json) {
    // Handle both /analytics/trips and /trips endpoint structures
    final id = json['id']?.toString() ?? '';
    
    // Try to extract origin and destination from originPoint or fallback to direct fields
    final originPoint = json['originPoint'] as Map<String, dynamic>?;
    final origin = originPoint?['name']?.toString() ?? json['origin']?.toString() ?? 'Unknown Origin';
    final destination = json['destination']?.toString() ?? json['deliveryOrders']?[0]?['address']?.toString() ?? 'Unknown Destination';
    
    // Vehicle plate from trip or related object
    final vehiclePlate = json['vehiclePlate']?.toString() ?? 'N/A';
    
    // Driver name - try multiple fields
    final driverName = json['driverName']?.toString() ?? 'Driver ${json['driverId'] ?? 'Unknown'}';
    
    // Cargo type
    final cargoType = json['cargoType']?.toString() ?? json['type']?.toString() ?? 'Cargo';
    
    // Parse status - handle both formats
    String statusStr = json['status']?.toString() ?? 'CREATED';
    
    // Parse dates
    final startDate = json['startDate'] != null 
        ? DateTime.parse(json['startDate'].toString()) 
        : (json['createdAt'] != null ? DateTime.parse(json['createdAt'].toString()) : DateTime.now());
    
    final endDate = json['endDate'] != null 
        ? DateTime.parse(json['endDate'].toString()) 
        : (json['completedAt'] != null ? DateTime.parse(json['completedAt'].toString()) : null);
    
    // Distance
    final distance = (json['distance'] ?? 291.0).toDouble();
    
    // Alert IDs
    final alertIds = <String>[];
    if (json['alertIds'] is List) {
      alertIds.addAll(
        (json['alertIds'] as List).map((id) => id.toString()).toList()
      );
    }

    print('_tripFromJson: id=$id, origin=$origin, destination=$destination, vehiclePlate=$vehiclePlate, driverName=$driverName');

    return Trip(
      id: id,
      startDate: startDate,
      endDate: endDate,
      origin: origin,
      destination: destination,
      vehiclePlate: vehiclePlate,
      driverName: driverName,
      cargoType: cargoType,
      status: TripStatus.fromString(statusStr),
      distance: distance,
      alertIds: alertIds,
    );
  }

  Alert _alertFromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['id']?.toString() ?? '',
      tripId: json['tripId']?.toString() ?? '',
      deviceId: json['deviceId']?.toString() ?? '',
      vehiclePlate: json['vehiclePlate']?.toString() ?? '',
      type: AlertType.fromString(json['type']?.toString() ?? 'TEMPERATURE'),
      severity: AlertSeverity.fromString(json['severity']?.toString() ?? 'LOW'),
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp'].toString()) : DateTime.now(),
      location: Location.fromJson(json['location'] ?? {}),
      sensorData: SensorData.fromJson(json['sensorData'] ?? {}),
      resolved: json['resolved'] ?? false,
    );
  }

  IncidentsByMonth _incidentsByMonthFromJson(Map<String, dynamic> json) {
    return IncidentsByMonth(
      id: json['id']?.toString() ?? '',
      month: json['month'] ?? '',
      year: json['year'] ?? DateTime.now().year,
      temperatureIncidents: json['temperatureIncidents'] ?? 0,
      movementIncidents: json['movementIncidents'] ?? 0,
      totalIncidents: json['totalIncidents'] ?? 0,
    );
  }
}

