import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Central service that listens to connectivity changes and emits when
/// connectivity is restored (offline → online). Consumers use
/// [onConnectivityRestored] to trigger recovery (e.g. retry API calls,
/// reconnect streams, refresh feed).
class NetworkRecoveryService {
  NetworkRecoveryService({
    Connectivity? connectivity,
    Duration offlineConfirmationDelay = const Duration(seconds: 2),
    Duration reachableGracePeriod = const Duration(seconds: 12),
  }) : _connectivity = connectivity ?? Connectivity(),
       _offlineConfirmationDelay = offlineConfirmationDelay,
       _reachableGracePeriod = reachableGracePeriod {
    _init();
  }

  final Connectivity _connectivity;
  final Duration _offlineConfirmationDelay;
  final Duration _reachableGracePeriod;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _offlineTimer;
  final StreamController<void> _restoredController =
      StreamController<void>.broadcast();

  /// Emits when connectivity transitions from offline to online.
  /// Consumers should listen to this to trigger recovery actions.
  Stream<void> get onConnectivityRestored => _restoredController.stream;

  /// Current offline state. True when device has no connectivity.
  /// Use with [ValueListenableBuilder] for UI (e.g. offline banner).
  final ValueNotifier<bool> isOfflineNotifier = ValueNotifier<bool>(false);

  DateTime? _lastReachableAt;
  bool _disposed = false;

  void _init() {
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      if (_disposed) return;
      _onConnectivityChanged(results);
    });
    // Set initial state from current connectivity
    _connectivity.checkConnectivity().then((results) {
      if (_disposed) return;
      _onConnectivityChanged(results);
    });
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    if (_isOnline(results)) {
      markReachable();
      return;
    }
    _scheduleOfflineConfirmation();
  }

  /// Records that a real network request succeeded.
  ///
  /// iOS can transiently report [ConnectivityResult.none] during handoffs even
  /// while HTTP requests are still succeeding, so API success is treated as a
  /// stronger reachability signal than the platform connectivity hint.
  void markReachable() {
    if (_disposed) return;
    _lastReachableAt = DateTime.now();
    _offlineTimer?.cancel();
    _offlineTimer = null;

    final wasOffline = isOfflineNotifier.value;
    isOfflineNotifier.value = false;
    if (wasOffline) {
      if (kDebugMode) {
        debugPrint('[NetworkRecovery] connectivity restored');
      }
      if (!_restoredController.isClosed) {
        _restoredController.add(null);
      }
    }
  }

  void _scheduleOfflineConfirmation() {
    if (_disposed || _offlineTimer != null) {
      return;
    }
    final recentReachabilityDelay = _remainingReachabilityGrace();
    final delay = recentReachabilityDelay > Duration.zero
        ? recentReachabilityDelay
        : _offlineConfirmationDelay;
    _offlineTimer = Timer(delay, () {
      _offlineTimer = null;
      unawaited(_confirmOffline());
    });
  }

  Future<void> _confirmOffline() async {
    if (_disposed) return;
    final results = await _connectivity.checkConnectivity();
    if (_disposed) return;
    if (_isOnline(results)) {
      markReachable();
      return;
    }
    if (_remainingReachabilityGrace() > Duration.zero) {
      _scheduleOfflineConfirmation();
      return;
    }

    if (!isOfflineNotifier.value && kDebugMode) {
      debugPrint('[NetworkRecovery] connectivity lost');
    }
    isOfflineNotifier.value = true;
  }

  Duration _remainingReachabilityGrace() {
    final lastReachableAt = _lastReachableAt;
    if (lastReachableAt == null) {
      return Duration.zero;
    }
    final elapsed = DateTime.now().difference(lastReachableAt);
    if (elapsed >= _reachableGracePeriod) {
      return Duration.zero;
    }
    return _reachableGracePeriod - elapsed;
  }

  static bool _isOnline(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _offlineTimer?.cancel();
    _offlineTimer = null;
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
