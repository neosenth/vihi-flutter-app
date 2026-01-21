import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Environment configuration
enum Environment {
  development,
  staging,
  production,
}

/// App configuration
class AppConfig {
  final Environment environment;
  final String apiBaseUrl;
  final String appName;
  final bool enableLogging;

  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.appName,
    required this.enableLogging,
  });

  /// Development configuration
  static const AppConfig development = AppConfig(
    environment: Environment.development,
    apiBaseUrl: 'https://dev-api.vihi.neosenth.com',
    appName: 'ViHi',
    enableLogging: true,
  );

  /// Staging configuration
  static const AppConfig staging = AppConfig(
    environment: Environment.staging,
    apiBaseUrl: 'https://staging-api.vihi.neosenth.com',
    appName: 'ViHi Staging',
    enableLogging: true,
  );

  /// Production configuration
  static const AppConfig production = AppConfig(
    environment: Environment.production,
    apiBaseUrl: 'https://api.vihi.neosenth.com',
    appName: 'ViHi',
    enableLogging: false,
  );

  bool get isDevelopment => environment == Environment.development;
  bool get isStaging => environment == Environment.staging;
  bool get isProduction => environment == Environment.production;
}

/// Provider for app configuration
final appConfigProvider = Provider<AppConfig>((ref) {
  // TODO: Switch based on build flavor or environment variables
  return AppConfig.development;
});
