import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:vihi/features/create_post/domain/entities/post_location.dart';
import 'package:vihi/features/create_post/presentation/providers/post_location_capture_provider.dart';

class _FakePostLocationDeviceClient implements PostLocationDeviceClient {
  _FakePostLocationDeviceClient({
    this.serviceEnabled = true,
    this.permission = LocationPermission.whileInUse,
    this.locationAccuracyStatus = LocationAccuracyStatus.precise,
    this.lastKnownPosition,
    this.streamPositions = const [],
    this.currentPosition,
    this.throwLastKnownPermissionDenied = false,
  });

  final bool serviceEnabled;
  final LocationPermission permission;
  final LocationAccuracyStatus locationAccuracyStatus;
  final Position? lastKnownPosition;
  final List<Position> streamPositions;
  final Position? currentPosition;
  final bool throwLastKnownPermissionDenied;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationAccuracyStatus> getLocationAccuracyStatus() async {
    return locationAccuracyStatus;
  }

  @override
  Future<Position?> getLastKnownPosition() async {
    if (throwLastKnownPermissionDenied) {
      throw const PermissionDeniedException(
        "User denied permissions to access the device's location.",
      );
    }
    return lastKnownPosition;
  }

  @override
  Stream<Position> getHighAccuracyPositionStream({
    required Duration timeLimit,
    required Duration intervalDuration,
  }) {
    return Stream<Position>.fromIterable(streamPositions);
  }

  @override
  Future<Position> getCurrentHighAccuracyPosition({
    required Duration timeLimit,
  }) async {
    if (currentPosition != null) return currentPosition!;
    throw StateError('No current position');
  }

  @override
  Future<LocationAccuracyStatus> requestTemporaryFullAccuracy({
    required String purposeKey,
  }) async {
    return LocationAccuracyStatus.unknown;
  }
}

class _FakePostLocationLabelResolver implements PostLocationLabelResolver {
  @override
  Future<PostLocationLabel?> reverseGeocode(
    double latitude,
    double longitude,
  ) async {
    return PostLocationLabel(
      localityLabel: 'Area ${latitude.toStringAsFixed(2)}',
      fullAddress: 'Area ${latitude.toStringAsFixed(2)}, City',
      placeId: 'place_${latitude.toStringAsFixed(2)}',
    );
  }
}

Position _position({
  required double latitude,
  required double longitude,
  required double accuracy,
  required DateTime timestamp,
}) {
  return Position(
    latitude: latitude,
    longitude: longitude,
    timestamp: timestamp,
    accuracy: accuracy,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}

void main() {
  test('prefers newer better fix over coarse last known position', () async {
    final now = DateTime.now();
    final container = ProviderContainer(
      overrides: [
        postLocationDeviceClientProvider.overrideWith((ref) {
          return _FakePostLocationDeviceClient(
            lastKnownPosition: _position(
              latitude: 12.90,
              longitude: 77.50,
              accuracy: 2200,
              timestamp: now.subtract(const Duration(minutes: 1)),
            ),
            streamPositions: [
              _position(
                latitude: 12.91,
                longitude: 77.61,
                accuracy: 320,
                timestamp: now,
              ),
            ],
          );
        }),
        postLocationLabelResolverProvider.overrideWith((ref) {
          return _FakePostLocationLabelResolver();
        }),
      ],
    );
    addTearDown(container.dispose);

    await container.read(postLocationCaptureProvider.notifier).startSession();

    final state = container.read(postLocationCaptureProvider);
    expect(state.location, isNotNull);
    expect(state.location!.latitude, closeTo(12.91, 0.0001));
    expect(state.location!.quality, PostLocationQuality.preferred);
    expect(state.isReadyForAutomaticUse, isTrue);
    expect(state.location!.placeName, 'Area 12.91');
  });

  test('manual override is preserved when refresh is requested', () async {
    final now = DateTime.now();
    final container = ProviderContainer(
      overrides: [
        postLocationDeviceClientProvider.overrideWith((ref) {
          return _FakePostLocationDeviceClient(
            streamPositions: [
              _position(
                latitude: 12.95,
                longitude: 77.65,
                accuracy: 400,
                timestamp: now,
              ),
            ],
            currentPosition: _position(
              latitude: 13.10,
              longitude: 77.80,
              accuracy: 180,
              timestamp: now.add(const Duration(seconds: 1)),
            ),
          );
        }),
        postLocationLabelResolverProvider.overrideWith((ref) {
          return _FakePostLocationLabelResolver();
        }),
      ],
    );
    addTearDown(container.dispose);

    await container.read(postLocationCaptureProvider.notifier).startSession();
    container
        .read(postLocationCaptureProvider.notifier)
        .setManualLocation(
          const PostLocation(
            placeName: 'Manual Area',
            localityLabel: 'Manual Area',
            fullAddress: 'Manual Area, City',
            latitude: 10.0,
            longitude: 20.0,
            source: PostLocationSource.manualPick,
          ),
        );

    await container
        .read(postLocationCaptureProvider.notifier)
        .refreshIfNeeded(force: true);

    final state = container.read(postLocationCaptureProvider);
    expect(state.hasManualOverride, isTrue);
    expect(state.location!.source, PostLocationSource.manualPick);
    expect(state.location!.latitude, 10.0);
    expect(state.location!.placeName, 'Manual Area');
  });

  test('reduced broad fix requires confirmation', () async {
    final now = DateTime.now();
    final container = ProviderContainer(
      overrides: [
        postLocationDeviceClientProvider.overrideWith((ref) {
          return _FakePostLocationDeviceClient(
            locationAccuracyStatus: LocationAccuracyStatus.reduced,
            streamPositions: [
              _position(
                latitude: 12.80,
                longitude: 77.40,
                accuracy: 2600,
                timestamp: now,
              ),
            ],
          );
        }),
        postLocationLabelResolverProvider.overrideWith((ref) {
          return _FakePostLocationLabelResolver();
        }),
      ],
    );
    addTearDown(container.dispose);

    await container.read(postLocationCaptureProvider.notifier).startSession();

    final state = container.read(postLocationCaptureProvider);
    expect(state.permissionAccuracyStatus, LocationAccuracyStatus.reduced);
    expect(state.location, isNotNull);
    expect(state.location!.quality, PostLocationQuality.broad);
    expect(state.needsConfirmation, isTrue);
    expect(state.isReadyForAutomaticUse, isFalse);
  });

  test(
    'denied location permission skips automatic capture without error',
    () async {
      final container = ProviderContainer(
        overrides: [
          postLocationDeviceClientProvider.overrideWith((ref) {
            return _FakePostLocationDeviceClient(
              permission: LocationPermission.denied,
              lastKnownPosition: _position(
                latitude: 12.90,
                longitude: 77.50,
                accuracy: 2200,
                timestamp: DateTime.now(),
              ),
            );
          }),
          postLocationLabelResolverProvider.overrideWith((ref) {
            return _FakePostLocationLabelResolver();
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(postLocationCaptureProvider.notifier).startSession();

      final state = container.read(postLocationCaptureProvider);
      expect(state.started, isFalse);
      expect(state.isCapturing, isFalse);
      expect(state.location, isNull);
      expect(state.error, isNull);
    },
  );

  test(
    'disabled location service skips automatic capture without error',
    () async {
      final container = ProviderContainer(
        overrides: [
          postLocationDeviceClientProvider.overrideWith((ref) {
            return _FakePostLocationDeviceClient(
              serviceEnabled: false,
              permission: LocationPermission.whileInUse,
            );
          }),
          postLocationLabelResolverProvider.overrideWith((ref) {
            return _FakePostLocationLabelResolver();
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(postLocationCaptureProvider.notifier).startSession();

      final state = container.read(postLocationCaptureProvider);
      expect(state.started, isFalse);
      expect(state.isCapturing, isFalse);
      expect(state.location, isNull);
      expect(state.error, isNull);
    },
  );

  test(
    'permission exception during capture is treated as a quiet skip',
    () async {
      final container = ProviderContainer(
        overrides: [
          postLocationDeviceClientProvider.overrideWith((ref) {
            return _FakePostLocationDeviceClient(
              permission: LocationPermission.whileInUse,
              throwLastKnownPermissionDenied: true,
            );
          }),
          postLocationLabelResolverProvider.overrideWith((ref) {
            return _FakePostLocationLabelResolver();
          }),
        ],
      );
      addTearDown(container.dispose);

      await container.read(postLocationCaptureProvider.notifier).startSession();

      final state = container.read(postLocationCaptureProvider);
      expect(state.started, isFalse);
      expect(state.isCapturing, isFalse);
      expect(state.location, isNull);
      expect(state.error, isNull);
    },
  );
}
