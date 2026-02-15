import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Environment configuration
enum Environment { development, staging, production }

/// App configuration
class AppConfig {
  final Environment environment;
  final String apiBaseUrl;
  final String appName;
  final bool enableLogging;

  /// When true, log request and response bodies for all API calls (env: LOG_API_REQUESTS, default false).
  final bool enableApiRequestLogging;

  /// Base URL for share domain (web preview, short links). Used for optional CreateShortLink in share flow.
  final String shareLinkBaseUrl;

  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.appName,
    required this.enableLogging,
    this.enableApiRequestLogging = false,
    this.shareLinkBaseUrl = 'https://vihi.neosenth.com',
  });

  /// Development configuration
  static const AppConfig development = AppConfig(
    environment: Environment.development,
    apiBaseUrl: 'https://dev-api.vihi.neosenth.com',
    appName: 'ViHi',
    enableLogging: true,
    enableApiRequestLogging: false,
    shareLinkBaseUrl: 'https://vihi.neosenth.com',
  );

  /// Staging configuration
  static const AppConfig staging = AppConfig(
    environment: Environment.staging,
    apiBaseUrl: 'https://staging-api.vihi.neosenth.com',
    appName: 'ViHi Staging',
    enableLogging: true,
    enableApiRequestLogging: false,
    shareLinkBaseUrl: 'https://vihi.neosenth.com',
  );

  /// Production configuration
  static const AppConfig production = AppConfig(
    environment: Environment.production,
    apiBaseUrl: 'https://api.vihi.neosenth.com',
    appName: 'ViHi',
    enableLogging: false,
    enableApiRequestLogging: false,
    shareLinkBaseUrl: 'https://vihi.neosenth.com',
  );

  bool get isDevelopment => environment == Environment.development;
  bool get isStaging => environment == Environment.staging;
  bool get isProduction => environment == Environment.production;
}

/// Parses LOG_API_REQUESTS from env: "1", "true", "yes" (case-insensitive) → true; default false.
bool _parseLogApiRequestsFromEnv() {
  final fromDotenv = dotenv.env['LOG_API_REQUESTS']?.trim().toLowerCase();
  if (fromDotenv == '1' || fromDotenv == 'true' || fromDotenv == 'yes') {
    return true;
  }
  final fromDefine = String.fromEnvironment(
    'LOG_API_REQUESTS',
    defaultValue: '',
  ).trim().toLowerCase();
  return fromDefine == '1' || fromDefine == 'true' || fromDefine == 'yes';
}

/// Provider for app configuration
final appConfigProvider = Provider<AppConfig>((ref) {
  // TODO: Switch based on build flavor or environment variables
  final base = AppConfig.development;
  final enableApiRequestLogging = _parseLogApiRequestsFromEnv();
  return AppConfig(
    environment: base.environment,
    apiBaseUrl: base.apiBaseUrl,
    appName: base.appName,
    enableLogging: base.enableLogging,
    enableApiRequestLogging: enableApiRequestLogging,
    shareLinkBaseUrl: base.shareLinkBaseUrl,
  );
});
