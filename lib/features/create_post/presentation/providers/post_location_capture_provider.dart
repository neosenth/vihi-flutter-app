import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/services/google_maps_location_service.dart';
import '../../domain/entities/post_location.dart';
import 'create_post_draft_provider.dart';

class PostLocationLabel {
  const PostLocationLabel({
    required this.localityLabel,
    required this.fullAddress,
    this.placeId,
  });

  final String localityLabel;
  final String fullAddress;
  final String? placeId;
}

abstract class PostLocationLabelResolver {
  Future<PostLocationLabel?> reverseGeocode(double latitude, double longitude);
}

class GoogleMapsPostLocationLabelResolver implements PostLocationLabelResolver {
  GoogleMapsPostLocationLabelResolver(this._service);

  final GoogleMapsLocationService _service;

  @override
  Future<PostLocationLabel?> reverseGeocode(
    double latitude,
    double longitude,
  ) async {
    final result = await _service.reverseGeocode(latitude, longitude);
    if (result == null) return null;
    final localityLabel = result.localityLabel.trim();
    final fullAddress = result.fullAddress.trim();
    final placeId = result.placeId?.trim();
    if (localityLabel.isEmpty && fullAddress.isEmpty) {
      return null;
    }
    return PostLocationLabel(
      localityLabel: localityLabel.isNotEmpty ? localityLabel : fullAddress,
      fullAddress: fullAddress.isNotEmpty ? fullAddress : localityLabel,
      placeId: placeId != null && placeId.isNotEmpty ? placeId : null,
    );
  }
}

final postLocationLabelResolverProvider = Provider<PostLocationLabelResolver>((
  ref,
) {
  return GoogleMapsPostLocationLabelResolver(
    ref.read(googleMapsLocationServiceProvider),
  );
});

abstract class PostLocationDeviceClient {
  Future<bool> isLocationServiceEnabled();

  Future<LocationPermission> checkPermission();

  Future<LocationAccuracyStatus> getLocationAccuracyStatus();

  Future<Position?> getLastKnownPosition();

  Stream<Position> getHighAccuracyPositionStream({
    required Duration timeLimit,
    required Duration intervalDuration,
  });

  Future<Position> getCurrentHighAccuracyPosition({
    required Duration timeLimit,
  });

  Future<LocationAccuracyStatus> requestTemporaryFullAccuracy({
    required String purposeKey,
  });
}

class GeolocatorPostLocationDeviceClient implements PostLocationDeviceClient {
  @override
  Future<bool> isLocationServiceEnabled() {
    return Geolocator.isLocationServiceEnabled();
  }

  @override
  Future<LocationPermission> checkPermission() {
    return Geolocator.checkPermission();
  }

  @override
  Future<LocationAccuracyStatus> getLocationAccuracyStatus() async {
    try {
      return await Geolocator.getLocationAccuracy();
    } catch (_) {
      return LocationAccuracyStatus.unknown;
    }
  }

  @override
  Future<Position?> getLastKnownPosition() {
    return Geolocator.getLastKnownPosition();
  }

  @override
  Stream<Position> getHighAccuracyPositionStream({
    required Duration timeLimit,
    required Duration intervalDuration,
  }) {
    return Geolocator.getPositionStream(
      locationSettings: _buildLocationSettings(
        timeLimit: timeLimit,
        intervalDuration: intervalDuration,
      ),
    );
  }

  @override
  Future<Position> getCurrentHighAccuracyPosition({
    required Duration timeLimit,
  }) {
    return Geolocator.getCurrentPosition(
      locationSettings: _buildLocationSettings(
        timeLimit: timeLimit,
        intervalDuration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Future<LocationAccuracyStatus> requestTemporaryFullAccuracy({
    required String purposeKey,
  }) async {
    try {
      return await Geolocator.requestTemporaryFullAccuracy(
        purposeKey: purposeKey,
      );
    } catch (_) {
      return LocationAccuracyStatus.unknown;
    }
  }

  LocationSettings _buildLocationSettings({
    required Duration timeLimit,
    required Duration intervalDuration,
  }) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 0,
        timeLimit: timeLimit,
        intervalDuration: intervalDuration,
      );
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return AppleSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 0,
        timeLimit: timeLimit,
        activityType: ActivityType.other,
        pauseLocationUpdatesAutomatically: false,
      );
    }
    return LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 0,
      timeLimit: timeLimit,
    );
  }
}

final postLocationDeviceClientProvider = Provider<PostLocationDeviceClient>((
  ref,
) {
  return GeolocatorPostLocationDeviceClient();
});

class PostLocationCaptureConfig {
  const PostLocationCaptureConfig({
    this.maxAutomaticAge = const Duration(minutes: 5),
    this.maxPrefillAge = const Duration(minutes: 15),
    this.liveFixTimeLimit = const Duration(seconds: 10),
    this.refinementWindow = const Duration(seconds: 8),
    this.streamUpdateInterval = const Duration(seconds: 2),
    this.preferredAccuracyMeters = 500,
    this.goodEnoughAccuracyMeters = 1500,
    this.temporaryFullAccuracyPurposeKey = 'create_post_location',
  });

  final Duration maxAutomaticAge;
  final Duration maxPrefillAge;
  final Duration liveFixTimeLimit;
  final Duration refinementWindow;
  final Duration streamUpdateInterval;
  final double preferredAccuracyMeters;
  final double goodEnoughAccuracyMeters;
  final String temporaryFullAccuracyPurposeKey;
}

final postLocationCaptureConfigProvider = Provider<PostLocationCaptureConfig>((
  ref,
) {
  return const PostLocationCaptureConfig();
});

class PostLocationCaptureState {
  static const _unset = Object();

  const PostLocationCaptureState({
    this.started = false,
    this.isCapturing = false,
    this.isResolvingLabel = false,
    this.location,
    this.permissionAccuracyStatus = LocationAccuracyStatus.unknown,
    this.hasManualOverride = false,
    this.error,
    this.confirmedCapturedAt,
  });

  final bool started;
  final bool isCapturing;
  final bool isResolvingLabel;
  final PostLocation? location;
  final LocationAccuracyStatus permissionAccuracyStatus;
  final bool hasManualOverride;
  final String? error;
  final DateTime? confirmedCapturedAt;

  bool get hasLocation => location != null;

  bool get isCurrentLocationConfirmed {
    if (hasManualOverride) return true;
    final capturedAt = location?.capturedAt;
    if (capturedAt == null || confirmedCapturedAt == null) return false;
    return capturedAt == confirmedCapturedAt;
  }

  bool get isReadyForAutomaticUse =>
      location != null && (hasManualOverride || location!.isGoodEnough);

  bool get needsConfirmation =>
      location != null &&
      !isReadyForAutomaticUse &&
      !isCurrentLocationConfirmed;

  PostLocationCaptureState copyWith({
    bool? started,
    bool? isCapturing,
    bool? isResolvingLabel,
    Object? location = _unset,
    LocationAccuracyStatus? permissionAccuracyStatus,
    bool? hasManualOverride,
    Object? error = _unset,
    Object? confirmedCapturedAt = _unset,
  }) {
    return PostLocationCaptureState(
      started: started ?? this.started,
      isCapturing: isCapturing ?? this.isCapturing,
      isResolvingLabel: isResolvingLabel ?? this.isResolvingLabel,
      location: location == _unset ? this.location : location as PostLocation?,
      permissionAccuracyStatus:
          permissionAccuracyStatus ?? this.permissionAccuracyStatus,
      hasManualOverride: hasManualOverride ?? this.hasManualOverride,
      error: error == _unset ? this.error : error as String?,
      confirmedCapturedAt: confirmedCapturedAt == _unset
          ? this.confirmedCapturedAt
          : confirmedCapturedAt as DateTime?,
    );
  }
}

class PostLocationCaptureNotifier extends Notifier<PostLocationCaptureState> {
  StreamSubscription<Position>? _positionSubscription;
  Completer<void>? _captureCompleter;
  int _captureToken = 0;
  int _resolveToken = 0;

  PostLocationDeviceClient get _deviceClient =>
      ref.read(postLocationDeviceClientProvider);

  PostLocationLabelResolver get _labelResolver =>
      ref.read(postLocationLabelResolverProvider);

  PostLocationCaptureConfig get _config =>
      ref.read(postLocationCaptureConfigProvider);

  @override
  PostLocationCaptureState build() {
    ref.onDispose(() {
      unawaited(_cancelCapture());
    });
    return const PostLocationCaptureState();
  }

  Future<void> startSession() async {
    await _cancelCapture();
    _captureToken++;
    _resolveToken++;
    ref.read(createPostDraftProvider.notifier).setLocation(null);
    state = const PostLocationCaptureState(started: true, isCapturing: true);
    await _runCapture(token: _captureToken, includeLastKnown: true);
  }

  Future<void> ensureSession() async {
    if (state.started) return;
    await startSession();
  }

  Future<void> refreshIfNeeded({bool force = false}) async {
    if (state.hasManualOverride) return;
    if (!force && state.isReadyForAutomaticUse) return;
    if (_captureCompleter != null) {
      await _captureCompleter!.future;
      return;
    }
    state = state.copyWith(started: true, isCapturing: true, error: null);
    _captureToken++;
    await _runCapture(token: _captureToken, includeLastKnown: false);
  }

  void setManualLocation(PostLocation location) {
    final now = DateTime.now();
    final manualLocation = location.copyWith(
      placeName: location.placeName.trim(),
      fullAddress: (location.fullAddress ?? location.placeName).trim(),
      localityLabel:
          (location.localityLabel ?? location.placeName).trim().isNotEmpty
          ? (location.localityLabel ?? location.placeName).trim()
          : location.placeName.trim(),
      capturedAt: location.capturedAt ?? now,
      accuracyMeters: location.accuracyMeters ?? 0,
      source: PostLocationSource.manualPick,
      quality: PostLocationQuality.goodEnough,
    );
    _resolveToken++;
    state = state.copyWith(
      started: true,
      isCapturing: false,
      isResolvingLabel: false,
      location: manualLocation,
      hasManualOverride: true,
      error: null,
      confirmedCapturedAt: manualLocation.capturedAt,
    );
    ref.read(createPostDraftProvider.notifier).setLocation(manualLocation);
  }

  void confirmCurrentLocation() {
    final capturedAt = state.location?.capturedAt;
    if (capturedAt == null) return;
    state = state.copyWith(confirmedCapturedAt: capturedAt);
  }

  void reset() {
    unawaited(_cancelCapture());
    _captureToken++;
    _resolveToken++;
    state = const PostLocationCaptureState();
  }

  Future<void> _runCapture({
    required int token,
    required bool includeLastKnown,
  }) async {
    final completer = Completer<void>();
    _captureCompleter = completer;
    try {
      final canUseLocation = await _canUseDeviceLocation();
      if (!_isTokenCurrent(token)) return;
      if (!canUseLocation) {
        state = state.copyWith(started: false, isCapturing: false, error: null);
        return;
      }

      final accuracyStatus = await _deviceClient.getLocationAccuracyStatus();
      if (!_isTokenCurrent(token)) return;
      state = state.copyWith(permissionAccuracyStatus: accuracyStatus);

      if (includeLastKnown) {
        final lastKnown = await _deviceClient.getLastKnownPosition();
        if (lastKnown != null && _isLastKnownFreshEnough(lastKnown.timestamp)) {
          await _considerPosition(
            lastKnown,
            source: PostLocationSource.lastKnown,
            token: token,
          );
        }
      }

      await _listenForRefinedFixes(token);
      if (!_isTokenCurrent(token)) return;

      if (state.permissionAccuracyStatus == LocationAccuracyStatus.reduced &&
          state.location != null &&
          !state.location!.isGoodEnough &&
          defaultTargetPlatform == TargetPlatform.iOS) {
        final requestedAccuracy = await _deviceClient
            .requestTemporaryFullAccuracy(
              purposeKey: _config.temporaryFullAccuracyPurposeKey,
            );
        if (_isTokenCurrent(token) &&
            requestedAccuracy != LocationAccuracyStatus.unknown) {
          state = state.copyWith(permissionAccuracyStatus: requestedAccuracy);
        }
        if (_isTokenCurrent(token) &&
            state.permissionAccuracyStatus == LocationAccuracyStatus.precise) {
          try {
            final preciseFix = await _deviceClient
                .getCurrentHighAccuracyPosition(
                  timeLimit: _config.liveFixTimeLimit,
                );
            await _considerPosition(
              preciseFix,
              source: PostLocationSource.currentFix,
              token: token,
            );
          } catch (_) {
            // Best-effort precision upgrade.
          }
        }
      }
    } catch (error, stackTrace) {
      if (_isPermissionDeniedError(error)) {
        if (_isTokenCurrent(token)) {
          state = state.copyWith(
            started: false,
            isCapturing: false,
            error: null,
          );
        }
        return;
      }
      debugPrint(
        'PostLocationCaptureNotifier._runCapture failed: $error\n$stackTrace',
      );
      if (_isTokenCurrent(token)) {
        state = state.copyWith(
          error:
              'We could not detect your area automatically. You can refine it on the map.',
        );
      }
    } finally {
      if (_isTokenCurrent(token)) {
        state = state.copyWith(isCapturing: false);
      }
      if (!completer.isCompleted) {
        completer.complete();
      }
      if (identical(_captureCompleter, completer)) {
        _captureCompleter = null;
      }
    }
  }

  Future<bool> _canUseDeviceLocation() async {
    try {
      final serviceEnabled = await _deviceClient.isLocationServiceEnabled();
      if (!serviceEnabled) return false;
      final permission = await _deviceClient.checkPermission();
      return permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
    } catch (_) {
      return false;
    }
  }

  bool _isPermissionDeniedError(Object error) {
    return error is PermissionDeniedException ||
        error.toString().toLowerCase().contains('denied');
  }

  Future<void> _listenForRefinedFixes(int token) async {
    final completer = Completer<void>();
    var receivedFix = false;
    await _positionSubscription?.cancel();
    _positionSubscription = _deviceClient
        .getHighAccuracyPositionStream(
          timeLimit: _config.liveFixTimeLimit,
          intervalDuration: _config.streamUpdateInterval,
        )
        .listen(
          (position) {
            receivedFix = true;
            unawaited(
              _considerPosition(
                position,
                source: PostLocationSource.currentFix,
                token: token,
              ),
            );
            final location = state.location;
            if (location != null &&
                location.isPreferred &&
                !completer.isCompleted) {
              completer.complete();
            }
          },
          onError: (_) {
            if (!completer.isCompleted) {
              completer.complete();
            }
          },
          cancelOnError: false,
        );

    try {
      await Future.any<void>([
        completer.future,
        Future<void>.delayed(_config.refinementWindow),
      ]);
    } finally {
      await _positionSubscription?.cancel();
      _positionSubscription = null;
    }

    if (!receivedFix && _isTokenCurrent(token)) {
      try {
        final currentFix = await _deviceClient.getCurrentHighAccuracyPosition(
          timeLimit: _config.liveFixTimeLimit,
        );
        await _considerPosition(
          currentFix,
          source: PostLocationSource.currentFix,
          token: token,
        );
      } catch (_) {
        // Keep best available location.
      }
    }
  }

  Future<void> _considerPosition(
    Position position, {
    required PostLocationSource source,
    required int token,
  }) async {
    if (!_isTokenCurrent(token) || state.hasManualOverride) return;
    final candidate = _positionToLocation(position, source: source);
    final current = state.location;
    if (!_shouldReplaceCurrent(current, candidate)) return;

    final shouldClearConfirmation =
        current?.capturedAt != null &&
        candidate.capturedAt != null &&
        current!.capturedAt != candidate.capturedAt;

    state = state.copyWith(
      location: candidate,
      isResolvingLabel: true,
      error: null,
      confirmedCapturedAt: shouldClearConfirmation
          ? null
          : state.confirmedCapturedAt,
    );
    ref.read(createPostDraftProvider.notifier).setLocation(candidate);

    final resolveToken = ++_resolveToken;
    final label = await _labelResolver.reverseGeocode(
      candidate.latitude,
      candidate.longitude,
    );
    if (!_isTokenCurrent(token) ||
        state.hasManualOverride ||
        resolveToken != _resolveToken) {
      return;
    }

    final resolved = candidate.copyWith(
      placeName: (label?.localityLabel ?? candidate.placeName).trim(),
      localityLabel: (label?.localityLabel ?? candidate.localityLabel)?.trim(),
      fullAddress: (label?.fullAddress ?? candidate.fullAddress)?.trim(),
      placeId: label?.placeId ?? candidate.placeId,
    );

    state = state.copyWith(location: resolved, isResolvingLabel: false);
    ref.read(createPostDraftProvider.notifier).setLocation(resolved);
  }

  PostLocation _positionToLocation(
    Position position, {
    required PostLocationSource source,
  }) {
    final effectiveAccuracy = position.accuracy > 0
        ? position.accuracy
        : double.infinity;
    final quality = _deriveQuality(
      accuracyMeters: effectiveAccuracy,
      capturedAt: position.timestamp,
      source: source,
    );
    return PostLocation(
      placeName: '',
      latitude: position.latitude,
      longitude: position.longitude,
      accuracyMeters: effectiveAccuracy.isFinite ? effectiveAccuracy : null,
      capturedAt: position.timestamp,
      source: source,
      quality: quality,
    );
  }

  PostLocationQuality _deriveQuality({
    required double accuracyMeters,
    required DateTime capturedAt,
    required PostLocationSource source,
  }) {
    if (source == PostLocationSource.manualPick ||
        source == PostLocationSource.existingVideo) {
      return PostLocationQuality.goodEnough;
    }
    final age = DateTime.now().difference(capturedAt);
    if (age > _config.maxAutomaticAge) {
      return PostLocationQuality.stale;
    }
    if (accuracyMeters <= _config.preferredAccuracyMeters) {
      return PostLocationQuality.preferred;
    }
    if (accuracyMeters <= _config.goodEnoughAccuracyMeters) {
      return PostLocationQuality.goodEnough;
    }
    return PostLocationQuality.broad;
  }

  bool _shouldReplaceCurrent(PostLocation? current, PostLocation candidate) {
    if (current == null) return true;
    if (current.source == PostLocationSource.manualPick) return false;
    if (candidate.source == PostLocationSource.manualPick) return true;

    final currentRank = _qualityRank(current.quality);
    final candidateRank = _qualityRank(candidate.quality);
    if (candidateRank > currentRank) return true;
    if (candidateRank < currentRank) return false;

    final currentAccuracy = current.accuracyMeters ?? double.infinity;
    final candidateAccuracy = candidate.accuracyMeters ?? double.infinity;
    if (candidateAccuracy + 100 < currentAccuracy) return true;

    final currentCapturedAt =
        current.capturedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final candidateCapturedAt =
        candidate.capturedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    if (candidateCapturedAt.isAfter(currentCapturedAt) &&
        candidateAccuracy <= currentAccuracy * 1.2) {
      return true;
    }
    return false;
  }

  int _qualityRank(PostLocationQuality quality) {
    switch (quality) {
      case PostLocationQuality.preferred:
        return 4;
      case PostLocationQuality.goodEnough:
        return 3;
      case PostLocationQuality.broad:
        return 2;
      case PostLocationQuality.stale:
        return 1;
      case PostLocationQuality.unknown:
        return 0;
    }
  }

  bool _isLastKnownFreshEnough(DateTime timestamp) {
    return DateTime.now().difference(timestamp) <= _config.maxPrefillAge;
  }

  bool _isTokenCurrent(int token) => token == _captureToken;

  Future<void> _cancelCapture() async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    if (_captureCompleter != null && !_captureCompleter!.isCompleted) {
      _captureCompleter!.complete();
    }
    _captureCompleter = null;
  }
}

final postLocationCaptureProvider =
    NotifierProvider<PostLocationCaptureNotifier, PostLocationCaptureState>(
      PostLocationCaptureNotifier.new,
    );
