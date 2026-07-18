class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000',
  );

  static const Map<String, String> headers = {
    'Content-Type': 'application/json; charset=UTF-8',
  };
}
