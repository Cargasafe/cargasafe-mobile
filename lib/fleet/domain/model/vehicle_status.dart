class VehicleStatus {
  static const String inService = 'IN_SERVICE';
  static const String outOfService = 'OUT_OF_SERVICE';
  static const String maintenance = 'MAINTENANCE';
  static const String retired = 'RETIRED';

  static const List<String> all = [
    inService,
    outOfService,
    maintenance,
    retired,
  ];
}
