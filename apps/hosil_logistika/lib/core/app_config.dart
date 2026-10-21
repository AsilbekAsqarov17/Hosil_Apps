/// Application configuration for Hosil Logistika.
class AppConfig {
  static const String appName = 'Hosil Logistika';
  static const String apiBaseUrl = String.fromEnvironment(
    'HOSIL_API_BASE_URL',
    defaultValue: 'http://localhost:8080/api/v1',
  );

  static const Duration requestTimeout = Duration(seconds: 15);
}
