class AppConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://iot-solutions-development-cargasafe.onrender.com/api/v1',
  );

  // otros “tunables”
  static const int connectTimeoutMs = 8000;
  static const int receiveTimeoutMs = 10000;
}
