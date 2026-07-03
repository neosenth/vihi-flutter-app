// Regression tests for the stale-while-revalidate profile read.
//
// The cache previously short-circuited on freshness (`if (cached.isFresh)
// return;`), so a server-side change (admin approving a provider application,
// a verification result) stayed invisible for the whole 20-minute TTL — even
// across app restarts, because the cache is SQLite-persisted. These tests pin
// the fix: the cached profile paints first, and GetMe is ALWAYS called.
import 'dart:async';

import 'package:connectrpc/connect.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/cache/api_cache_policy.dart';
import 'package:vihi/core/cache/cache_key_builder.dart';
import 'package:vihi/core/cache/sqlite_api_cache_service.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/core/storage/auth_storage.dart';
import 'package:vihi/features/profile/data/profile_cache_codecs.dart';
import 'package:vihi/features/profile/data/repositories/profile_repository.dart';
import 'package:vihi/features/profile/domain/entities/viewer_profile_data.dart';
import 'package:vihi/features/profile/presentation/providers/current_user_profile_provider.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

class _StaticAuthNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async => AuthState(
    status: AuthStatus.authenticated,
    user: User(id: 'viewer-1', username: 'viewer'),
    onboardingCompleted: true,
  );
}

class _NoopTransport implements Transport {
  @override
  Future<StreamResponse<I, O>> stream<I extends Object, O extends Object>(
    Spec<I, O> spec,
    Stream<I> input, [
    CallOptions? options,
  ]) {
    throw UnimplementedError();
  }

  @override
  Future<UnaryResponse<I, O>> unary<I extends Object, O extends Object>(
    Spec<I, O> spec,
    I input, [
    CallOptions? options,
  ]) {
    throw UnimplementedError();
  }
}

class _FakeAuthStorage extends AuthStorage {
  _FakeAuthStorage() : super(const FlutterSecureStorage());
}

class _ControllableProfileRepository extends ProfileRepository {
  _ControllableProfileRepository()
    : super(_NoopTransport(), _FakeAuthStorage());

  final Completer<void> getMeStarted = Completer<void>();
  final Completer<ProfileResult<GetMeResponse>> getMeCompleter =
      Completer<ProfileResult<GetMeResponse>>();

  @override
  Future<ProfileResult<GetMeResponse>> getMe() {
    if (!getMeStarted.isCompleted) {
      getMeStarted.complete();
    }
    return getMeCompleter.future;
  }

  @override
  Future<ProfileResult<ViewerProfileData>> getUserProfile(String userId) {
    throw UnimplementedError();
  }
}

User _userWithProviderStatus(ProviderStatus status) => User(
  id: 'viewer-1',
  username: 'viewer',
  isProvider: true,
  providerProfile: ProviderProfile(status: status),
);

void main() {
  test(
    'fresh cache paints first but GetMe still revalidates (SWR) and a changed '
    'provider status is yielded',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final cacheService = SqliteApiCacheService(database: database);
      final repository = _ControllableProfileRepository();
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          sqliteApiCacheServiceProvider.overrideWithValue(cacheService),
          authStateProvider.overrideWith(_StaticAuthNotifier.new),
          profileRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(database.close);

      // Seed a FRESH cache entry: application still pending review.
      final policy = ApiCachePolicies.currentUserProfile;
      await cacheService.put(
        cacheKey: buildApiCacheKey(
          namespace: policy.namespace,
          userScope: 'viewer-1',
        ),
        namespace: policy.namespace,
        userScope: 'viewer-1',
        ttl: policy.ttl,
        version: policy.version,
        payload: encodeUserForCache(
          _userWithProviderStatus(ProviderStatus.PROVIDER_STATUS_PENDING_REVIEW),
        ),
      );

      final emissions = <ProviderStatus>[];
      container.listen(currentUserProfileProvider, (_, next) {
        final user = next.asData?.value;
        if (user != null) emissions.add(user.providerProfile.status);
      });

      // SWR: the network call MUST start even though the cache is fresh.
      await repository.getMeStarted.future.timeout(
        const Duration(seconds: 5),
        onTimeout: () => fail(
          'GetMe was never called — a fresh cache must not suppress '
          'revalidation (stale-while-revalidate)',
        ),
      );

      // Server has approved the application in the meantime.
      repository.getMeCompleter.complete(
        ProfileResult.success(
          GetMeResponse(
            user: _userWithProviderStatus(ProviderStatus.PROVIDER_STATUS_LIVE),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(
        emissions.first,
        ProviderStatus.PROVIDER_STATUS_PENDING_REVIEW,
        reason: 'cached profile should paint immediately',
      );
      expect(
        emissions.last,
        ProviderStatus.PROVIDER_STATUS_LIVE,
        reason: 'revalidated profile must surface the approval',
      );
    },
  );
}
