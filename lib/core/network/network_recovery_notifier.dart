import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Central service that listens to connectivity changes and emits when
/// connectivity is restored (offline → online). Consumers use
/// [onConnectivityRestored] to trigger recovery (e.g. retry API calls,
/// reconnect streams, refresh feed).
class NetworkRecoveryService {
  NetworkRecoveryService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity() {
    _init();
  }

  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  final StreamController<void> _restoredController =
      StreamController<void>.broadcast();

  /// Emits when connectivity transitions from offline to online.
  /// Consumers should listen to this to trigger recovery actions.
  Stream<void> get onConnectivityRestored => _restoredController.stream;

  /// Current offline state. True when device has no connectivity.
  /// Use with [ValueListenableBuilder] for UI (e.g. offline banner).
  final ValueNotifier<bool> isOfflineNotifier = ValueNotifier<bool>(false);

  bool _wasOffline = false;
  bool _hasBeenOffline = false;
  bool _disposed = false;

  void _init() {
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      if (_disposed) return;
      _onConnectivityChanged(results);
    });
    // Set initial state from current connectivity
    _connectivity.checkConnectivity().then((results) {
      if (_disposed) return;
      isOfflineNotifier.value = !_isOnline(results);
    });
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    final isOnline = _isOnline(results);
    isOfflineNotifier.value = !isOnline;
    if (!isOnline) {
      _wasOffline = true;
      _hasBeenOffline = true;
      if (kDebugMode) {
        debugPrint('[NetworkRecovery] connectivity lost');
      }
    } else {
      // Online: emit only if we had been offline (transition)
      if (_hasBeenOffline && _wasOffline) {
        _wasOffline = false;
        if (kDebugMode) {
          debugPrint('[NetworkRecovery] connectivity restored');
        }
        if (!_restoredController.isClosed) {
          _restoredController.add(null);
        }
      } else {
        _wasOffline = false;
      }
    }
  }

  static bool _isOnline(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _subscription?.cancel();
    _subscription = null;
    _restoredController.close();
  }
}

/// Provider for [NetworkRecoveryService]. Keep this watched (e.g. in [VihiApp])
/// so the service stays active and emits [onConnectivityRestored] when
/// connectivity is restored.
final networkRecoveryServiceProvider = Provider<NetworkRecoveryService>((ref) {
  final service = NetworkRecoveryService();
  ref.onDispose(() => service.dispose());
  return service;
});
