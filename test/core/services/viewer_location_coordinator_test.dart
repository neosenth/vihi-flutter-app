import 'dart:async';

import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:vihi/core/services/viewer_location_coordinator.dart';
import 'package:vihi/features/feed/data/repositories/feed_repository.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import 'package:vihi_api/user/v1/user.pb.dart';

class _StaticAuthStateNotifier extends AuthStateNotifier {
  _StaticAuthStateNotifier(this._state);

  final AuthState _state;

  @override
  Future<AuthState> build() async => _state;
}

class _NoopTransport implements Transport {
  @override
  Future<UnaryResponse<I, O>> unary<I extends Object, O extends Object>(
    Spec<I, O> spec,
    I input, [
    CallOptions? options,
  ]) {
    throw UnimplementedError();
  }

  @override
  Future<StreamResponse<I, O>> stream<I extends Object, O extends Object>(
    Spec<I, O> spec,
    Stream<I> input, [
    CallOptions? options,
  ]) {
    throw UnimplementedError();
  }
}

class _FakeFeedRepository extends FeedRepository {
  _FakeFeedRepository() : super(_NoopTransport());

  int updateCalls = 0;
  String? lastError;
  List<double> latitudes = <double>[];
  List<double> longitudes = <double>[];

  @override
  Future<FeedResult<feedv1.UpdateLocationResponse>> updateLocation({
    required feedv1.Location location,
  }) async {
    updateCalls++;
    latitudes.add(location.latitude);
    longitudes.add(location.longitude);
    if (lastError != null) {
      final error = lastError!;
      lastError = null;
      return FeedResult.failure(error);
    }
    return FeedResult.success(
      feedv1.UpdateLocationResponse(success: true, location: location),
    );
  }
}

class _FakeViewerLocationDeviceClient implements ViewerLocationDeviceClient {
  bool serviceEnabled = true;
  LocationPermission permission = LocationPermission.whileInUse;
  Position? lastKnownPosition;
  Position? currentPosition;
  Object? currentError;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<Position> getCurrentPosition({
    required LocationAccuracy accuracy,
    required Duration timeLimit,
  }) async {
    if (currentError != null) {
      throw currentError!;
    }
    if (currentPosition == null) {
      throw StateError('currentPosition not configured');
    }
    return currentPosition!;
  }

  @override
  Future<Position?> getLastKnownPosition() async => lastKnownPosition;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceEnabled;
}

Position _position({
  required double latitude,
  required double longitude,
  required DateTime timestamp,
}) {
  return Position(
    latitude: latitude,
    longitude: longitude,
    timestamp: timestamp,
    accuracy: 30,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );
}

ProviderContainer _buildContainer({
  required _FakeFeedRepository repository,
  required _FakeViewerLocationDeviceClient deviceClient,
  required DateTime Function() clock,
  ViewerLocationSyncConfig config = const ViewerLocationSyncConfig(),
}) {
  return ProviderContainer(
    overrides: [
      authStateProvider.overrideWith(
        () => _StaticAuthStateNotifier(
          AuthState(
            status: AuthStatus.authenticated,
            user: User(id: 'user-1'),
          ),
        ),
      ),
      feedRepositoryProvider.overrideWithValue(repository),
      viewerLocationDeviceClientProvider.overrideWith((ref) => deviceClient),
      viewerLocationClockProvider.overrideWith((ref) => clock),
      viewerLocationSyncConfigProvider.overrideWith((ref) => config),
    ],
  );
}

Future<void> _primeAuth(ProviderContainer container) async {
  await container.read(authStateProvider.future);
}

void main() {
  test(
    'requestForegroundRefresh syncs location once for same-point fixes',
    () async {
      var now = DateTime(2026, 4, 7, 10, 0, 0);
      final repository = _FakeFeedRepository();
      final deviceClient = _FakeViewerLocationDeviceClient()
        ..lastKnownPosition = _position(
          latitude: 12.9716,
          longitude: 77.5946,
          timestamp: now.subtract(const Duration(minutes: 2)),
        )
        ..currentPosition = _position(
          latitude: 12.9716,
          longitude: 77.5946,
          timestamp: now,
        );
      final container = _buildContainer(
        repository: repository,
        deviceClient: deviceClient,
        clock: () => now,
      );
      addTearDown(container.dispose);
      await _primeAuth(container);

      await container
          .read(viewerLocationCoordinatorProvider)
          .requestForegroundRefresh();

      expect(repository.updateCalls, 1);
      expect(repository.latitudes.single, 12.9716);
      expect(repository.longitudes.single, 77.5946);
    },
  );

  test(
    'freshLocationProtoForFeed returns only fresh synced location',
    () async {
      var now = DateTime(2026, 4, 7, 10, 0, 0);
      final repository = _FakeFeedRepository();
      final deviceClient = _FakeViewerLocationDeviceClient()
        ..currentPosition = _position(
          latitude: 12.9716,
          longitude: 77.5946,
          timestamp: now,
        );
      final container = _buildContainer(
        repository: repository,
        deviceClient: deviceClient,
        clock: () => now,
        config: const ViewerLocationSyncConfig(
          freshSyncTtl: Duration(minutes: 30),
        ),
      );
      addTearDown(container.dispose);
      await _primeAuth(container);

      final coordinator = container.read(viewerLocationCoordinatorProvider);
      expect(coordinator.freshLocationProtoForFeed(), isNull);

      await coordinator.requestForegroundRefresh();

      final freshLocation = coordinator.freshLocationProtoForFeed();
      expect(freshLocation, isNotNull);
      expect(freshLocation!.latitude, 12.9716);
      expect(freshLocation.longitude, 77.5946);
      expect(
        container.read(viewerLocationFeedStatusProvider).availability,
        ViewerLocationAvailabilityState.available,
      );
      expect(
        container.read(viewerLocationFeedStatusProvider).hasFreshLocation,
        isTrue,
      );

      now = now.add(const Duration(minutes: 31));
      expect(coordinator.freshLocationProtoForFeed(), isNull);
    },
  );

  test('small movement does not trigger another backend sync', () async {
    var now = DateTime(2026, 4, 7, 10, 0, 0);
    final repository = _FakeFeedRepository();
    final deviceClient = _FakeViewerLocationDeviceClient()
      ..currentPosition = _position(
        latitude: 12.9716,
        longitude: 77.5946,
        timestamp: now,
      );
    final container = _buildContainer(
      repository: repository,
      deviceClient: deviceClient,
      clock: () => now,
      config: const ViewerLocationSyncConfig(
        foregroundRefreshInterval: Duration(seconds: 1),
      ),
    );
    addTearDown(container.dispose);
    await _primeAuth(container);

    final coordinator = container.read(viewerLocationCoordinatorProvider);
    await coordinator.requestForegroundRefresh();

    now = now.add(const Duration(seconds: 2));
    deviceClient.currentPosition = _position(
      latitude: 12.9720,
      longitude: 77.5946,
      timestamp: now,
    );
    await coordinator.requestForegroundRefresh();

    expect(repository.updateCalls, 1);
  });

  test(
    'material movement triggers another backend sync after cooldown',
    () async {
      var now = DateTime(2026, 4, 7, 10, 0, 0);
      final repository = _FakeFeedRepository();
      final deviceClient = _FakeViewerLocationDeviceClient()
        ..currentPosition = _position(
          latitude: 12.9716,
          longitude: 77.5946,
          timestamp: now,
        );
      final container = _buildContainer(
        repository: repository,
        deviceClient: deviceClient,
        clock: () => now,
        config: const ViewerLocationSyncConfig(
          foregroundRefreshInterval: Duration(seconds: 1),
          syncAttemptCooldown: Duration(seconds: 1),
        ),
      );
      addTearDown(container.dispose);
      await _primeAuth(container);

      final coordinator = container.read(viewerLocationCoordinatorProvider);
      await coordinator.requestForegroundRefresh();

      now = now.add(const Duration(seconds: 2));
      deviceClient.currentPosition = _position(
        latitude: 12.9755,
        longitude: 77.5946,
        timestamp: now,
      );
      await coordinator.requestForegroundRefresh();

      expect(repository.updateCalls, 2);
    },
  );

  test(
    'stale last-known position is not synced or exposed as fresh feed location',
    () async {
      final now = DateTime(2026, 4, 7, 10, 0, 0);
      final repository = _FakeFeedRepository();
      final deviceClient = _FakeViewerLocationDeviceClient()
        ..lastKnownPosition = _position(
          latitude: 12.9716,
          longitude: 77.5946,
          timestamp: now.subtract(const Duration(hours: 3)),
        )
        ..currentError = TimeoutException('timed out');
      final container = _buildContainer(
        repository: repository,
        deviceClient: deviceClient,
        clock: () => now,
        config: const ViewerLocationSyncConfig(
          freshSyncTtl: Duration(minutes: 30),
        ),
      );
      addTearDown(container.dispose);
      await _primeAuth(container);

      final coordinator = container.read(viewerLocationCoordinatorProvider);
      await coordinator.requestForegroundRefresh();

      expect(repository.updateCalls, 0);
      expect(coordinator.freshLocationProtoForFeed(), isNull);
    },
  );

  test(
    'stale last-known position is ignored when a fresh current fix is available',
    () async {
      final now = DateTime(2026, 4, 7, 10, 0, 0);
      final repository = _FakeFeedRepository();
      final deviceClient = _FakeViewerLocationDeviceClient()
        ..lastKnownPosition = _position(
          latitude: 12.9716,
          longitude: 77.5946,
          timestamp: now.subtract(const Duration(hours: 3)),
        )
        ..currentPosition = _position(
          latitude: 12.9999,
          longitude: 77.6001,
          timestamp: now,
        );
      final container = _buildContainer(
        repository: repository,
        deviceClient: deviceClient,
        clock: () => now,
        config: const ViewerLocationSyncConfig(
          freshSyncTtl: Duration(minutes: 30),
        ),
      );
      addTearDown(container.dispose);
      await _primeAuth(container);

      final coordinator = container.read(viewerLocationCoordinatorProvider);
      await coordinator.requestForegroundRefresh();

      expect(repository.updateCalls, 1);
      expect(repository.latitudes.single, 12.9999);
      expect(repository.longitudes.single, 77.6001);
      final freshLocation = coordinator.freshLocationProtoForFeed();
      expect(freshLocation, isNotNull);
      expect(freshLocation!.latitude, 12.9999);
      expect(freshLocation.longitude, 77.6001);
    },
  );

  test('permission denied skips backend sync', () async {
    var now = DateTime(2026, 4, 7, 10, 0, 0);
    final repository = _FakeFeedRepository();
    final deviceClient = _FakeViewerLocationDeviceClient()
      ..permission = LocationPermission.denied
      ..currentPosition = _position(
        latitude: 12.9716,
        longitude: 77.5946,
        timestamp: now,
      );
    final container = _buildContainer(
      repository: repository,
      deviceClient: deviceClient,
      clock: () => now,
    );
    addTearDown(container.dispose);
    await _primeAuth(container);

    await container
        .read(viewerLocationCoordinatorProvider)
        .requestForegroundRefresh();

    expect(repository.updateCalls, 0);
    final status = container.read(viewerLocationFeedStatusProvider);
    expect(
      status.availability,
      ViewerLocationAvailabilityState.permissionDenied,
    );
    expect(status.hasFreshLocation, isFalse);
  });

  test(
    'available permission without a fresh coordinate does not look permission denied',
    () async {
      final now = DateTime(2026, 4, 7, 10, 0, 0);
      final repository = _FakeFeedRepository();
      final deviceClient = _FakeViewerLocationDeviceClient()
        ..currentError = TimeoutException('timed out');
      final container = _buildContainer(
        repository: repository,
        deviceClient: deviceClient,
        clock: () => now,
      );
      addTearDown(container.dispose);
      await _primeAuth(container);

      await container
          .read(viewerLocationCoordinatorProvider)
          .requestForegroundRefresh();

      final status = container.read(viewerLocationFeedStatusProvider);
      expect(status.availability, ViewerLocationAvailabilityState.available);
      expect(status.hasFreshLocation, isFalse);
      expect(repository.updateCalls, 0);
    },
  );

  test(
    'ensureFreshLocationForFeed starts a refresh and tolerates timeouts',
    () async {
      var now = DateTime(2026, 4, 7, 10, 0, 0);
      final repository = _FakeFeedRepository();
      final deviceClient = _FakeViewerLocationDeviceClient()
        ..currentPosition = _position(
          latitude: 12.9716,
          longitude: 77.5946,
          timestamp: now,
        );
      final container = _buildContainer(
        repository: repository,
        deviceClient: deviceClient,
        clock: () => now,
      );
      addTearDown(container.dispose);
      await _primeAuth(container);

      await container
          .read(viewerLocationCoordinatorProvider)
          .ensureFreshLocationForFeed(
            maxWait: const Duration(milliseconds: 20),
          );

      expect(repository.updateCalls, 1);

      now = now.add(const Duration(seconds: 2));
      deviceClient.currentError = TimeoutException('timed out');
      await container
          .read(viewerLocationCoordinatorProvider)
          .requestForegroundRefresh();

      expect(repository.updateCalls, 1);
    },
  );
}
