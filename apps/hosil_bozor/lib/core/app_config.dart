/// Application configuration and environment values for Hosil Bozor.
class AppConfig {
  static const String appName = 'Hosil Bozor';
  static const String apiBaseUrl = String.fromEnvironment(
    'HOSIL_API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8080/api/v1',
  );

  static const Duration requestTimeout = Duration(seconds: 15);
}
