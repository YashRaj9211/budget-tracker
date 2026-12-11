/// Build-time configuration, passed with `--dart-define`.
///
/// `flutter run --dart-define=API_URL=http://10.0.2.2:3001`
abstract final class AppConfig {
  /// Production API (`docs/reference/02-architecture.md`), used when
  /// `API_URL` is not given. Never create test data against it.
  static const String _productionApiUrl = 'https://api-dekhkar.prjly.org';

  static const String apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: _productionApiUrl,
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  /// Retries for idempotent requests (GET) after a network error or timeout.
  static const int maxRetries = 2;
  static const Duration retryBaseDelay = Duration(milliseconds: 600);
}
