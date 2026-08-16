class ApiConfig {
  /// Android emulator → 10.0.2.2, iOS simulator → localhost, real device → your LAN IP
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8090',
  );
}
