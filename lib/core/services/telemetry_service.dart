import 'package:connectrpc/connect.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import 'app_shutdown_coordinator.dart';
import 'camera_cleanup_error_classifier.dart';
import 'network_error_classifier.dart';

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
    _installGlobalErrorHandlers();

    if (!enableCollection) {
      _initialized = true;
      return;
    }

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

  void _installGlobalErrorHandlers() {
    FlutterError.onError = (details) {
      if (_shouldSuppressExpectedGlobalError(details.exception)) {
        return;
      }
      FlutterError.presentError(details);
      if (!_collectionEnabled) {
        return;
      }
      // Transient network failures (DNS blips, dropped sockets, failed image
      // downloads) are not crashes -- record them as non-fatal so they keep
      // their Crashlytics visibility without polluting the crash-free metric.
      if (isTransientNetworkError(details.exception)) {
        FirebaseCrashlytics.instance.recordError(
          details.exception,
          details.stack,
          reason: 'transient-network',
          fatal: false,
        );
        return;
      }
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      if (_shouldSuppressExpectedGlobalError(error)) {
        return true;
      }
      if (!_collectionEnabled) {
        return false;
      }
      if (isTransientNetworkError(error)) {
        FirebaseCrashlytics.instance.recordError(
          error,
          stack,
          reason: 'transient-network',
          fatal: false,
        );
        return true;
      }
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  @visibleForTesting
  bool shouldSuppressExpectedShutdownErrorForTest(Object error) {
    return _shouldSuppressExpectedGlobalError(error);
  }

  @visibleForTesting
  bool shouldSuppressExpectedGlobalErrorForTest(Object error) {
    return _shouldSuppressExpectedGlobalError(error);
  }

  @visibleForTesting
  bool isTransientNetworkErrorForTest(Object error) {
    return isTransientNetworkError(error);
  }

  bool _shouldSuppressExpectedGlobalError(Object error) {
    if (isExpectedCameraXPreviewSurfaceDisposeError(error)) {
      return true;
    }

    if (_isExpectedRealtimeLocalCancellation(error)) {
      return true;
    }

    if (!AppShutdownCoordinator.instance.isShuttingDown) {
      return false;
    }

    if (error is ConnectException && error.code == Code.canceled) {
      return true;
    }

    final message = error.toString();
    if (_containsExpectedRealtimeLabel(message) &&
        message.contains('[canceled]')) {
      return true;
    }
    if (message.contains(
      'VideoPlayerController was used after being disposed',
    )) {
      return true;
    }
    return false;
  }

  bool _isExpectedRealtimeLocalCancellation(Object error) {
    if (error is ConnectException && error.code != Code.canceled) {
      return false;
    }

    final message = error.toString();
    if (!_containsExpectedRealtimeLabel(message)) {
      return false;
    }
    if (!message.contains('[canceled]') &&
        !(error is ConnectException && error.code == Code.canceled)) {
      return false;
    }

    final normalized = message.toLowerCase();
    return normalized.contains('paused') ||
        normalized.contains('disposed') ||
        normalized.contains('restarted') ||
        normalized.contains('starting new attempt') ||
        normalized.contains('attempt finished') ||
        normalized.contains('connect timeout') ||
        normalized.contains('stopped');
  }

  bool _containsExpectedRealtimeLabel(String message) {
    return message.contains('ChatStream') ||
        message.contains('[GlobalPresence]') ||
        message.contains('[NotificationsRealtime]');
  }
}
