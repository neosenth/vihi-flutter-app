import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Environment configuration
enum Environment { development, production }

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
    apiBaseUrl: 'https://api.dev.vihi.neosenth.com',
    appName: 'ViHi',
    enableLogging: true,
    enableApiRequestLogging: false,
    shareLinkBaseUrl: 'https://dev.vihi.neosenth.com',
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

String _readConfigValue(String key, {bool includeDotenv = true}) {
  final fromDefine = String.fromEnvironment(key, defaultValue: '').trim();
  if (fromDefine.isNotEmpty) {
    return fromDefine;
  }
  if (!includeDotenv) {
    return '';
  }
  return dotenv.env[key]?.trim() ?? '';
}

Environment _resolveEnvironment() {
  final value = _readConfigValue(
    'APP_ENV',
    includeDotenv: !kReleaseMode,
  ).toLowerCase();
  switch (value) {
    case 'dev':
    case 'development':
      return Environment.development;
    case 'prod':
    case 'production':
      return Environment.production;
    case '':
      return kReleaseMode ? Environment.production : Environment.development;
    default:
      if (kReleaseMode) {
        throw StateError('Invalid APP_ENV value in release: $value');
      }
      return Environment.development;
  }
}

/// Provider for app configuration
final appConfigProvider = Provider<AppConfig>((ref) {
  final env = _resolveEnvironment();
  final base = switch (env) {
    Environment.development => AppConfig.development,
    Environment.production => AppConfig.production,
  };
  if (kReleaseMode && base.environment == Environment.development) {
    throw StateError('Release builds cannot run with development environment');
  }

  final configuredApiBaseUrl = _readConfigValue(
    'API_BASE_URL',
    includeDotenv: !kReleaseMode,
  );
  final apiBaseUrl = configuredApiBaseUrl.isEmpty
      ? base.apiBaseUrl
      : configuredApiBaseUrl;
  if (kReleaseMode && apiBaseUrl.startsWith('http://')) {
    throw StateError('Release API_BASE_URL must use HTTPS');
  }
  if (kReleaseMode &&
      Uri.tryParse(apiBaseUrl)?.host != 'api.vihi.neosenth.com') {
    throw StateError(
      'Release API_BASE_URL must point to api.vihi.neosenth.com',
    );
  }

  final configuredShareBaseUrl = _readConfigValue(
    'SHARE_LINK_BASE_URL',
    includeDotenv: !kReleaseMode,
  );
  final shareLinkBaseUrl = configuredShareBaseUrl.isEmpty
      ? base.shareLinkBaseUrl
      : configuredShareBaseUrl;
  if (kReleaseMode && shareLinkBaseUrl.startsWith('http://')) {
    throw StateError('Release SHARE_LINK_BASE_URL must use HTTPS');
  }
  // Accept both the legacy host and the vihi.now brand domain (additive rollout).
  const allowedShareHosts = {'vihi.neosenth.com', 'vihi.now'};
  if (kReleaseMode &&
      !allowedShareHosts.contains(Uri.tryParse(shareLinkBaseUrl)?.host)) {
    throw StateError(
      'Release SHARE_LINK_BASE_URL must point to vihi.neosenth.com or vihi.now',
    );
  }

  final enableApiRequestLogging = kReleaseMode
      ? false
      : _parseLogApiRequestsFromEnv();
  return AppConfig(
    environment: base.environment,
    apiBaseUrl: apiBaseUrl,
    appName: base.appName,
    enableLogging: base.enableLogging,
    enableApiRequestLogging: enableApiRequestLogging,
    shareLinkBaseUrl: shareLinkBaseUrl,
  );
});
