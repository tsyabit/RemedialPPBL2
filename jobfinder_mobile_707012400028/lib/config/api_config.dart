abstract final class ApiConfig {
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.1.15:8000/api',
  );
  static const timeout = Duration(seconds: 10);
}
