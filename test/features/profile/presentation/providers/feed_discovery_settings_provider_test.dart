import 'dart:async';

import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/storage/auth_storage.dart';
import 'package:vihi/features/profile/data/repositories/profile_repository.dart';
import 'package:vihi/features/profile/presentation/providers/feed_discovery_settings_provider.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

class _StaticAuthNotifier extends AuthStateNotifier {
  _StaticAuthNotifier(this.authState);

  final AuthState authState;

  @override
  Future<AuthState> build() async => authState;
}

class _MutableAuthNotifier extends AuthStateNotifier {
  _MutableAuthNotifier(this._authState);

  AuthState _authState;

  @override
  Future<AuthState> build() async => _authState;

  void setAuthState(AuthState next) {
    _authState = next;
    state = AsyncValue.data(next);
  }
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

class _FakeAuthStorage extends AuthStorage {
  _FakeAuthStorage() : super(const FlutterSecureStorage());

  @override
  Future<String?> getUserId() async => 'user-1';
}

class _FakeProfileRepository extends ProfileRepository {
  _FakeProfileRepository(this.currentSettings)
    : super(_NoopTransport(), _FakeAuthStorage());

  FeedDiscoverySettingsPreference currentSettings;
  int getCalls = 0;
  int updateCalls = 0;
  bool failNextUpdate = false;
  FeedDiscoverySettingsPreference? lastUpdate;
  Completer<ProfileResult<FeedDiscoverySettingsPreference>>?
  pendingUpdateResult;

  @override
  Future<ProfileResult<FeedDiscoverySettingsPreference>>
  getFeedDiscoverySettings() async {
    getCalls++;
    return ProfileResult.success(currentSettings);
  }

  @override
  Future<ProfileResult<FeedDiscoverySettingsPreference>>
  updateFeedDiscoverySettings({
    required bool showOnlyNearbyGigs,
    required int gigRadiusKm,
  }) async {
    updateCalls++;
    lastUpdate = FeedDiscoverySettingsPreference(
      showOnlyNearbyGigs: showOnlyNearbyGigs,
      gigRadiusKm: gigRadiusKm,
    );
    if (failNextUpdate) {
      failNextUpdate = false;
      return ProfileResult.failure('backend said no');
    }
    if (pendingUpdateResult != null) {
      return pendingUpdateResult!.future;
    }
    currentSettings = lastUpdate!;
    return ProfileResult.success(currentSettings);
  }
}

Future<void> _flush() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

ProviderContainer _buildContainer(_FakeProfileRepository repository) {
  return ProviderContainer(
    overrides: [
      authStateProvider.overrideWith(
        () => _StaticAuthNotifier(
          AuthState(
            status: AuthStatus.authenticated,
            user: User(id: 'user-1', username: 'demo-user'),
            onboardingCompleted: true,
          ),
        ),
      ),
      profileRepositoryProvider.overrideWithValue(repository),
    ],
  );
}

ProviderContainer _buildContainerWithAuth(
  _FakeProfileRepository repository,
  AuthStateNotifier authNotifier,
) {
  return ProviderContainer(
    overrides: [
      authStateProvider.overrideWith(() => authNotifier),
      profileRepositoryProvider.overrideWithValue(repository),
    ],
  );
}

void main() {
  group('feedDiscoverySettingsProvider', () {
    test('normalizes radius values to the current slider range', () {
      expect(kDefaultGigRadiusKm, 15);
      expect(kGigRadiusOptions, <int>[1, 5, 10, 15, 25, 50]);
      expect(normalizeGigRadiusKm(0), 15);
      expect(normalizeGigRadiusKm(3), 5);
      expect(normalizeGigRadiusKm(125), 50);
    });

    test('loads persisted settings for the authenticated user once', () async {
      final repository = _FakeProfileRepository(
        const FeedDiscoverySettingsPreference(
          showOnlyNearbyGigs: true,
          gigRadiusKm: 15,
        ),
      );
      final container = _buildContainer(repository);
      addTearDown(container.dispose);
      final subscription = container.listen(
        feedDiscoverySettingsProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);

      await _flush();

      final state = container.read(feedDiscoverySettingsProvider);
      expect(repository.getCalls, 1);
      expect(state.isLoading, isFalse);
      expect(state.showOnlyNearbyGigs, isTrue);
      expect(state.gigRadiusKm, 15);
    });

    test(
      'normalizes legacy persisted radius to an allowed slider value',
      () async {
        final repository = _FakeProfileRepository(
          const FeedDiscoverySettingsPreference(
            showOnlyNearbyGigs: true,
            gigRadiusKm: 125,
          ),
        );
        final container = _buildContainer(repository);
        addTearDown(container.dispose);
        final subscription = container.listen(
          feedDiscoverySettingsProvider,
          (_, _) {},
        );
        addTearDown(subscription.close);

        await _flush();

        final state = container.read(feedDiscoverySettingsProvider);
        expect(state.showOnlyNearbyGigs, isTrue);
        expect(state.gigRadiusKm, 50);
      },
    );

    test(
      'slider preview does not save until saveGigRadius is called',
      () async {
        final repository = _FakeProfileRepository(
          const FeedDiscoverySettingsPreference(
            showOnlyNearbyGigs: false,
            gigRadiusKm: 15,
          ),
        );
        final container = _buildContainer(repository);
        addTearDown(container.dispose);
        final subscription = container.listen(
          feedDiscoverySettingsProvider,
          (_, _) {},
        );
        addTearDown(subscription.close);

        await _flush();

        final notifier = container.read(feedDiscoverySettingsProvider.notifier);
        notifier.setGigRadiusPreview(25);
        notifier.setGigRadiusPreview(50);

        expect(repository.updateCalls, 0);
        expect(container.read(feedDiscoverySettingsProvider).gigRadiusKm, 50);

        await notifier.saveGigRadius();

        expect(repository.updateCalls, 1);
        expect(repository.lastUpdate?.gigRadiusKm, 50);
        expect(container.read(feedDiscoverySettingsProvider).gigRadiusKm, 50);
      },
    );

    test('toggle saves immediately', () async {
      final repository = _FakeProfileRepository(
        const FeedDiscoverySettingsPreference(
          showOnlyNearbyGigs: false,
          gigRadiusKm: 15,
        ),
      );
      final container = _buildContainer(repository);
      addTearDown(container.dispose);
      final subscription = container.listen(
        feedDiscoverySettingsProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);

      await _flush();

      final notifier = container.read(feedDiscoverySettingsProvider.notifier);
      await notifier.setShowOnlyNearbyGigs(true);

      expect(repository.updateCalls, 1);
      expect(repository.lastUpdate?.showOnlyNearbyGigs, isTrue);
      expect(
        container.read(feedDiscoverySettingsProvider).showOnlyNearbyGigs,
        isTrue,
      );
    });

    test('save failure reverts to the last persisted snapshot', () async {
      final repository = _FakeProfileRepository(
        const FeedDiscoverySettingsPreference(
          showOnlyNearbyGigs: false,
          gigRadiusKm: 15,
        ),
      );
      final container = _buildContainer(repository);
      addTearDown(container.dispose);
      final subscription = container.listen(
        feedDiscoverySettingsProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);

      await _flush();

      final notifier = container.read(feedDiscoverySettingsProvider.notifier);
      notifier.setGigRadiusPreview(25);
      repository.failNextUpdate = true;

      final error = await notifier.saveGigRadius();
      final state = container.read(feedDiscoverySettingsProvider);

      expect(error, 'backend said no');
      expect(state.gigRadiusKm, 15);
      expect(state.showOnlyNearbyGigs, isFalse);
      expect(state.error, 'backend said no');
    });

    test('reloading after save returns the persisted value', () async {
      final repository = _FakeProfileRepository(
        const FeedDiscoverySettingsPreference(
          showOnlyNearbyGigs: false,
          gigRadiusKm: 15,
        ),
      );

      final firstContainer = _buildContainer(repository);
      final firstSubscription = firstContainer.listen(
        feedDiscoverySettingsProvider,
        (_, _) {},
      );
      await _flush();

      await firstContainer
          .read(feedDiscoverySettingsProvider.notifier)
          .setShowOnlyNearbyGigs(true);
      firstContainer
          .read(feedDiscoverySettingsProvider.notifier)
          .setGigRadiusPreview(50);
      await firstContainer
          .read(feedDiscoverySettingsProvider.notifier)
          .saveGigRadius();

      firstSubscription.close();
      firstContainer.dispose();

      final secondContainer = _buildContainer(repository);
      addTearDown(secondContainer.dispose);
      final secondSubscription = secondContainer.listen(
        feedDiscoverySettingsProvider,
        (_, _) {},
      );
      addTearDown(secondSubscription.close);
      await _flush();

      final state = secondContainer.read(feedDiscoverySettingsProvider);
      expect(state.showOnlyNearbyGigs, isTrue);
      expect(state.gigRadiusKm, 50);
    });

    test('stale save response is ignored after session change', () async {
      final repository = _FakeProfileRepository(
        const FeedDiscoverySettingsPreference(
          showOnlyNearbyGigs: false,
          gigRadiusKm: 15,
        ),
      );
      repository.pendingUpdateResult =
          Completer<ProfileResult<FeedDiscoverySettingsPreference>>();
      final authNotifier = _MutableAuthNotifier(
        AuthState(
          status: AuthStatus.authenticated,
          user: User(id: 'user-1', username: 'demo-user'),
          onboardingCompleted: true,
        ),
      );

      final container = _buildContainerWithAuth(repository, authNotifier);
      addTearDown(container.dispose);
      final subscription = container.listen(
        feedDiscoverySettingsProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);

      await _flush();

      final notifier = container.read(feedDiscoverySettingsProvider.notifier);
      final saveFuture = notifier.setShowOnlyNearbyGigs(true);

      authNotifier.setAuthState(
        const AuthState(status: AuthStatus.unauthenticated),
      );
      await _flush();

      repository.pendingUpdateResult!.complete(
        ProfileResult.success(
          const FeedDiscoverySettingsPreference(
            showOnlyNearbyGigs: true,
            gigRadiusKm: 15,
          ),
        ),
      );
      final error = await saveFuture;
      final state = container.read(feedDiscoverySettingsProvider);

      expect(error, isNull);
      expect(state.showOnlyNearbyGigs, isFalse);
      expect(state.gigRadiusKm, kDefaultGigRadiusKm);
      expect(state.isLoading, isFalse);
      expect(state.isSaving, isFalse);
      expect(state.error, isNull);
    });
  });
}
