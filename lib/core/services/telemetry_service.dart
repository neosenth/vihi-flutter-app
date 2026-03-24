import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class TelemetryService {
  TelemetryService._();

  static final TelemetryService instance = TelemetryService._();

  FirebaseAnalytics? _analytics;
  bool _initialized = false;
  bool _collectionEnabled = false;

  bool get isCollectionEnabled => _collectionEnabled;

  Future<void> initialize({required bool enableCollection}) async {
    _collectionEnabled = enableCollection;
    _analytics = FirebaseAnalytics.instance;
    await _analytics!.setAnalyticsCollectionEnabled(enableCollection);
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      enableCollection,
    );

    if (!enableCollection) {
      _initialized = true;
      return;
    }

    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };

    _initialized = true;
  }

  Future<void> logScreenView(String screenName) async {
    if (!_initialized || !_collectionEnabled || _analytics == null) {
      return;
    }
    await _analytics!.logScreenView(screenName: screenName);
  }

  Future<void> logEvent(
    String name, {
    Map<String, Object?> parameters = const {},
  }) async {
    if (!_initialized || !_collectionEnabled || _analytics == null) {
      return;
    }
    final sanitized = <String, Object>{};
    for (final entry in parameters.entries) {
      final value = entry.value;
      if (value == null) continue;
      if (value is String || value is int || value is double) {
        sanitized[entry.key] = value;
        continue;
      }
      if (value is bool) {
        sanitized[entry.key] = value ? 'true' : 'false';
        continue;
      }
      sanitized[entry.key] = value.toString();
    }
    await _analytics!.logEvent(name: name, parameters: sanitized);
  }

  Future<void> logHlsPreloadEvent({
    required String stage,
    required String status,
    Map<String, Object?> parameters = const {},
  }) async {
    await logEvent(
      'hls_preload',
      parameters: <String, Object?>{
        'stage': stage,
        'status': status,
        ...parameters,
      },
    );
  }

  Future<void> recordNonFatal(
    Object error,
    StackTrace stackTrace, {
    String? reason,
  }) async {
    if (!_initialized || !_collectionEnabled) {
      return;
    }
    await FirebaseCrashlytics.instance.recordError(
      error,
      stackTrace,
      reason: reason,
      fatal: false,
    );
  }

  void logInfo(String message) {
    if (kDebugMode) {
      debugPrint(message);
    }
  }
}
