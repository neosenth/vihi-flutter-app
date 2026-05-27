import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../features/chat/presentation/providers/in_app_chat_notification_provider.dart';
import '../../features/feed/data/repositories/feed_repository.dart';
import '../../shared/providers/auth_state_provider.dart';

class ViewerLocationSyncConfig {
  const ViewerLocationSyncConfig({
    this.foregroundRefreshInterval = const Duration(minutes: 5),
    this.minDisplacementMeters = 250,
    this.forceRefreshMeters = 2000,
    this.freshSyncTtl = const Duration(minutes: 30),
    this.syncAttemptCooldown = const Duration(minutes: 5),
    this.currentPositionTimeout = const Duration(seconds: 8),
    this.initialFeedWait = const Duration(milliseconds: 800),
  });

  final Duration foregroundRefreshInterval;
  final double minDisplacementMeters;
  final double forceRefreshMeters;
  final Duration freshSyncTtl;
  final Duration syncAttemptCooldown;
  final Duration currentPositionTimeout;
  final Duration initialFeedWait;
}

final viewerLocationSyncConfigProvider = Provider<ViewerLocationSyncConfig>((
  ref,
) {
  return const ViewerLocationSyncConfig();
});

final viewerLocationClockProvider = Provider<DateTime Function()>((ref) {
  return DateTime.now;
});

abstract class ViewerLocationDeviceClient {
  Future<bool> isLocationServiceEnabled();

  Future<LocationPermission> checkPermission();

  Future<Position?> getLastKnownPosition();

  Future<Position> getCurrentPosition({
    required LocationAccuracy accuracy,
    required Duration timeLimit,
  });
}

class GeolocatorViewerLocationDeviceClient
    implements ViewerLocationDeviceClient {
  @override
  Future<bool> isLocationServiceEnabled() {
    return Geolocator.isLocationServiceEnabled();
  }

  @override
  Future<LocationPermission> checkPermission() {
    return Geolocator.checkPermission();
  }

  @override
  Future<Position?> getLastKnownPosition() {
    return Geolocator.getLastKnownPosition();
  }

  @override
  Future<Position> getCurrentPosition({
    required LocationAccuracy accuracy,
    required Duration timeLimit,
  }) {
    return Geolocator.getCurrentPosition(
      locationSettings: _buildLocationSettings(
        accuracy: accuracy,
        timeLimit: timeLimit,
      ),
    );
  }

  LocationSettings _buildLocationSettings({
    required LocationAccuracy accuracy,
    required Duration timeLimit,
  }) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: accuracy,
        distanceFilter: 0,
        timeLimit: timeLimit,
        intervalDuration: const Duration(seconds: 1),
      );
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return AppleSettings(
        accuracy: accuracy,
        distanceFilter: 0,
        timeLimit: timeLimit,
        activityType: ActivityType.other,
        pauseLocationUpdatesAutomatically: false,
      );
    }
    return LocationSettings(accuracy: accuracy, timeLimit: timeLimit);
  }
}

final viewerLocationDeviceClientProvider = Provider<ViewerLocationDeviceClient>(
  (ref) {
    return GeolocatorViewerLocationDeviceClient();
  },
);

final viewerLocationCoordinatorProvider = Provider<ViewerLocationCoordinator>((
  ref,
) {
  final coordinator = ViewerLocationCoordinator(ref);
  ref.onDispose(coordinator.dispose);
  return coordinator;
});

enum ViewerLocationAvailabilityState {
  unknown,
  available,
  servicesDisabled,
  permissionDenied,
}

class ViewerLocationFeedStatus {
  const ViewerLocationFeedStatus({
    this.availability = ViewerLocationAvailabilityState.unknown,
    this.hasFreshLocation = false,
  });

  final ViewerLocationAvailabilityState availability;
  final bool hasFreshLocation;
}

class ViewerLocationFeedStatusNotifier
    extends Notifier<ViewerLocationFeedStatus> {
  @override
  ViewerLocationFeedStatus build() => const ViewerLocationFeedStatus();

  void setStatus(ViewerLocationFeedStatus status) {
    state = status;
  }
}

final viewerLocationFeedStatusProvider =
    NotifierProvider<
      ViewerLocationFeedStatusNotifier,
      ViewerLocationFeedStatus
    >(ViewerLocationFeedStatusNotifier.new);

class ViewerLocationSnapshot {
  const ViewerLocationSnapshot({
    required this.latitude,
    required this.longitude,
    required this.capturedAt,
    this.accuracyMeters,
  });

  final double latitude;
  final double longitude;
  final DateTime capturedAt;
  final double? accuracyMeters;

  feedv1.Location toProto() {
    return feedv1.Location(latitude: latitude, longitude: longitude);
  }

  static ViewerLocationSnapshot fromPosition(Position position) {
    return ViewerLocationSnapshot(
      latitude: position.latitude,
      longitude: position.longitude,
      capturedAt: position.timestamp,
      accuracyMeters: position.accuracy.isFinite ? position.accuracy : null,
    );
  }
}

class ViewerLocationCoordinator {
  ViewerLocationCoordinator(this._ref);

  final Ref _ref;

  Timer? _periodicTimer;
  Future<void>? _inFlightRefresh;
  DateTime? _lastRefreshStartedAt;
  DateTime? _lastSyncAttemptAt;
  DateTime? _lastSyncSucceededAt;
  ViewerLocationSnapshot? _lastSyncedLocation;
  String _activeViewerId = '';
  bool _allowPeriodicRefresh = true;
  bool _disposed = false;
  ViewerLocationAvailabilityState _availabilityState =
      ViewerLocationAvailabilityState.unknown;

  @visibleForTesting
  ViewerLocationSnapshot? get lastSyncedLocation => _lastSyncedLocation;

  ViewerLocationAvailabilityState get availabilityState => _availabilityState;

  feedv1.Location? freshLocationProtoForFeed() {
    final lastSyncedLocation = _lastSyncedLocation;
    final lastSyncSucceededAt = _lastSyncSucceededAt;
    if (lastSyncedLocation == null || lastSyncSucceededAt == null) {
      return null;
    }
    final now = _now();
    if (now.difference(lastSyncSucceededAt) > _config.freshSyncTtl) {
      return null;
    }
    if (!_isSnapshotFreshEnough(lastSyncedLocation, now: now)) {
      return null;
    }
    return lastSyncedLocation.toProto();
  }

  Future<void> requestForegroundRefresh() async {
    final refresh = _startRefreshIfEligible(force: false);
    if (refresh == null) {
      _scheduleNextRefreshIfNeeded();
      return;
    }
    await refresh;
  }

  Future<void> ensureFreshLocationForFeed({Duration? maxWait}) async {
    final refresh = _startRefreshIfEligible(force: false);
    if (refresh == null) {
      return;
    }
    final waitDuration = maxWait ?? _config.initialFeedWait;
    try {
      await refresh.timeout(waitDuration);
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('[ViewerLocation] feed wait timed out');
      }
    }
  }

  void dispose() {
    _disposed = true;
    _periodicTimer?.cancel();
    _periodicTimer = null;
  }

  Future<void>? _startRefreshIfEligible({required bool force}) {
    _syncSessionState();
    if (_disposed || !_isAuthenticated || !_isLifecycleResumed) {
      return null;
    }
    if (_inFlightRefresh != null) {
      return _inFlightRefresh;
    }
    if (!force && !_shouldStartRefresh()) {
      return null;
    }

    final completer = Completer<void>();
    _lastRefreshStartedAt = _now();
    _inFlightRefresh = completer.future;
    unawaited(_performRefresh(completer));
    return _inFlightRefresh;
  }

  Future<void> _performRefresh(Completer<void> completer) async {
    try {
      final deviceClient = _ref.read(viewerLocationDeviceClientProvider);
      final enabled = await deviceClient.isLocationServiceEnabled();
      if (!enabled || _disposed || !_isLifecycleResumed) {
        _allowPeriodicRefresh = false;
        _setAvailabilityState(ViewerLocationAvailabilityState.servicesDisabled);
        return;
      }

      final permission = await deviceClient.checkPermission();
      if (!_isGranted(permission) || _disposed || !_isLifecycleResumed) {
        _allowPeriodicRefresh = false;
        _setAvailabilityState(ViewerLocationAvailabilityState.permissionDenied);
        return;
      }
      _allowPeriodicRefresh = true;
      _setAvailabilityState(ViewerLocationAvailabilityState.available);

      final lastKnown = await _safeLastKnownPosition(deviceClient);
      var syncedLastKnown = false;
      if (lastKnown != null) {
        syncedLastKnown = await _maybeSyncPosition(lastKnown);
      }

      final current = await _safeCurrentPosition(deviceClient);
      if (current != null) {
        await _maybeSyncPosition(
          current,
          bypassAttemptCooldown: !syncedLastKnown,
        );
      }
    } finally {
      if (!completer.isCompleted) {
        completer.complete();
      }
      _inFlightRefresh = null;
      _scheduleNextRefreshIfNeeded();
    }
  }

  Future<Position?> _safeLastKnownPosition(
    ViewerLocationDeviceClient deviceClient,
  ) async {
    try {
      return await deviceClient.getLastKnownPosition();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[ViewerLocation] last-known lookup failed: $e');
      }
      return null;
    }
  }

  Future<Position?> _safeCurrentPosition(
    ViewerLocationDeviceClient deviceClient,
  ) async {
    try {
      return await deviceClient.getCurrentPosition(
        accuracy: LocationAccuracy.medium,
        timeLimit: _config.currentPositionTimeout,
      );
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('[ViewerLocation] current-position timed out');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[ViewerLocation] current-position failed: $e');
      }
      return null;
    }
  }

  Future<bool> _maybeSyncPosition(
    Position position, {
    bool bypassAttemptCooldown = false,
  }) async {
    if (!_isValidCoordinate(position.latitude, isLatitude: true) ||
        !_isValidCoordinate(position.longitude, isLatitude: false)) {
      return false;
    }

    final now = _now();
    final snapshot = ViewerLocationSnapshot.fromPosition(position);
    if (!_isSnapshotFreshEnough(snapshot, now: now)) {
      if (kDebugMode) {
        debugPrint(
          '[ViewerLocation] ignoring stale device fix captured at ${snapshot.capturedAt.toIso8601String()}',
        );
      }
      return false;
    }
    if (!_shouldSyncSnapshot(
      snapshot,
      now: now,
      bypassAttemptCooldown: bypassAttemptCooldown,
    )) {
      return false;
    }

    _lastSyncAttemptAt = now;
    final result = await _ref
        .read(feedRepositoryProvider)
        .updateLocation(location: snapshot.toProto());
    if (!result.isSuccess) {
      if (kDebugMode) {
        debugPrint(
          '[ViewerLocation] updateLocation failed: ${result.error ?? "unknown"}',
        );
      }
      return false;
    }

    _lastSyncedLocation = snapshot;
    _lastSyncSucceededAt = now;
    _setAvailabilityState(ViewerLocationAvailabilityState.available);
    return true;
  }

  bool _shouldSyncSnapshot(
    ViewerLocationSnapshot snapshot, {
    required DateTime now,
    required bool bypassAttemptCooldown,
  }) {
    final lastSyncedLocation = _lastSyncedLocation;
    final lastSyncSucceededAt = _lastSyncSucceededAt;
    if (lastSyncedLocation == null || lastSyncSucceededAt == null) {
      return true;
    }

    if (now.difference(lastSyncSucceededAt) >= _config.freshSyncTtl) {
      return true;
    }

    final displacementMeters = Geolocator.distanceBetween(
      lastSyncedLocation.latitude,
      lastSyncedLocation.longitude,
      snapshot.latitude,
      snapshot.longitude,
    );
    if (displacementMeters >= _config.forceRefreshMeters) {
      return true;
    }

    final lastAttemptAt = _lastSyncAttemptAt;
    final attemptCooldownSatisfied =
        bypassAttemptCooldown ||
        lastAttemptAt == null ||
        now.difference(lastAttemptAt) >= _config.syncAttemptCooldown;

    return displacementMeters >= _config.minDisplacementMeters &&
        attemptCooldownSatisfied;
  }

  void _scheduleNextRefreshIfNeeded() {
    _periodicTimer?.cancel();
    _periodicTimer = null;
    _syncSessionState();
    if (_disposed ||
        !_isAuthenticated ||
        !_isLifecycleResumed ||
        !_allowPeriodicRefresh) {
      return;
    }

    _periodicTimer = Timer(_config.foregroundRefreshInterval, () {
      _periodicTimer = null;
      if (_disposed || !_isLifecycleResumed) {
        return;
      }
      unawaited(requestForegroundRefresh());
    });
  }

  bool _shouldStartRefresh() {
    final lastRefreshStartedAt = _lastRefreshStartedAt;
    if (lastRefreshStartedAt == null) {
      return true;
    }
    return _now().difference(lastRefreshStartedAt) >=
        _config.foregroundRefreshInterval;
  }

  void _syncSessionState() {
    final viewerId = _currentViewerId;
    if (viewerId == _activeViewerId) {
      return;
    }
    _activeViewerId = viewerId;
    _lastRefreshStartedAt = null;
    _lastSyncAttemptAt = null;
    _lastSyncSucceededAt = null;
    _lastSyncedLocation = null;
    _allowPeriodicRefresh = true;
    _setAvailabilityState(ViewerLocationAvailabilityState.unknown);
    _periodicTimer?.cancel();
    _periodicTimer = null;
  }

  void _setAvailabilityState(ViewerLocationAvailabilityState availability) {
    _availabilityState = availability;
    _publishFeedStatus();
  }

  void _publishFeedStatus() {
    if (_disposed) {
      return;
    }
    _ref
        .read(viewerLocationFeedStatusProvider.notifier)
        .setStatus(
          ViewerLocationFeedStatus(
            availability: _availabilityState,
            hasFreshLocation: freshLocationProtoForFeed() != null,
          ),
        );
  }

  bool get _isAuthenticated => _currentViewerId.isNotEmpty;

  bool get _isLifecycleResumed =>
      _ref.read(appLifecycleStateProvider) == AppLifecycleState.resumed;

  String get _currentViewerId {
    final authState = _ref.read(authStateProvider).value;
    if (authState?.status != AuthStatus.authenticated) {
      return '';
    }
    return authState?.user?.id.trim() ?? '';
  }

  ViewerLocationSyncConfig get _config =>
      _ref.read(viewerLocationSyncConfigProvider);

  DateTime _now() => _ref.read(viewerLocationClockProvider).call();

  bool _isGranted(LocationPermission permission) {
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  bool _isValidCoordinate(double value, {required bool isLatitude}) {
    if (value.isNaN || value.isInfinite) {
      return false;
    }
    return isLatitude
        ? value >= -90 && value <= 90
        : value >= -180 && value <= 180;
  }

  bool _isSnapshotFreshEnough(
    ViewerLocationSnapshot snapshot, {
    required DateTime now,
  }) {
    return now.difference(snapshot.capturedAt) <= _config.freshSyncTtl;
  }
}
