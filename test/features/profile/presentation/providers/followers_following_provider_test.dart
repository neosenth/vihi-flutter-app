import 'dart:async';
import 'dart:collection';

import 'package:connectrpc/connect.dart' as connect;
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
import 'package:vihi/features/profile/presentation/providers/followers_following_provider.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

class _FakeTransport implements connect.Transport {
  @override
  Future<connect.StreamResponse<I, O>> stream<
    I extends Object,
    O extends Object
  >(connect.Spec<I, O> spec, Stream<I> input, [connect.CallOptions? options]) {
    throw UnimplementedError();
  }

  @override
  Future<connect.UnaryResponse<I, O>> unary<I extends Object, O extends Object>(
    connect.Spec<I, O> spec,
    I input, [
    connect.CallOptions? options,
  ]) {
    throw UnimplementedError();
  }
}

class _StaticAuthStateNotifier extends AuthStateNotifier {
  _StaticAuthStateNotifier(this._state);

  final AuthState _state;

  @override
  Future<AuthState> build() async => _state;
}

class _FakeProfileRepository extends ProfileRepository {
  _FakeProfileRepository()
    : super(_FakeTransport(), AuthStorage(const FlutterSecureStorage()));

  final Queue<Future<ProfileResult<GetFollowersResponse>>> _followersResults =
      Queue();
  final Queue<Future<ProfileResult<GetFollowingResponse>>> _followingResults =
      Queue();

  int followersCalls = 0;
  int followingCalls = 0;

  void enqueueFollowers(Future<ProfileResult<GetFollowersResponse>> result) {
    _followersResults.add(result);
  }

  void enqueueFollowing(Future<ProfileResult<GetFollowingResponse>> result) {
    _followingResults.add(result);
  }

  @override
  Future<ProfileResult<GetFollowersResponse>> getFollowers(
    String userId, {
    int page = 1,
    int pageSize = 50,
  }) async {
    followersCalls++;
    if (_followersResults.isEmpty) {
      return ProfileResult.success(GetFollowersResponse());
    }
    return _followersResults.removeFirst();
  }

  @override
  Future<ProfileResult<GetFollowingResponse>> getFollowing(
    String userId, {
    int page = 1,
    int pageSize = 50,
  }) async {
    followingCalls++;
    if (_followingResults.isEmpty) {
      return ProfileResult.success(GetFollowingResponse());
    }
    return _followingResults.removeFirst();
  }
}

PublicUser _publicUser(
  String id, {
  required String username,
  bool isFollowing = false,
}) {
  return PublicUser(
    id: id,
    username: username,
    firstName: username,
    lastName: 'User',
    isFollowing: isFollowing,
  );
}

Future<void> _seedCache({
  required SqliteApiCacheService cache,
  required FollowersFollowingListQuery query,
  required List<PublicUser> users,
  String viewerId = 'viewer-1',
}) {
  final policy = query.mode == FollowersTab.followers
      ? ApiCachePolicies.followersList
      : ApiCachePolicies.followingList;
  return cache.put(
    cacheKey: buildApiCacheKey(
      namespace: policy.namespace,
      userScope: viewerId,
      args: {'listUserId': query.listUserId, 'mode': query.mode.name},
    ),
    namespace: policy.namespace,
    userScope: viewerId,
    ttl: policy.ttl,
    version: policy.version,
    payload: encodePublicUserListForCache(users),
  );
}

Future<void> _pumpAsync() async {
  for (var i = 0; i < 6; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late AppDatabase database;
  late SqliteApiCacheService cache;
  late _FakeProfileRepository repository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    cache = SqliteApiCacheService(database: database);
    repository = _FakeProfileRepository();
  });

  tearDown(() async {
    await database.close();
  });

  Future<ProviderContainer> _buildContainer() async {
    final container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWith(
          () => _StaticAuthStateNotifier(
            AuthState(
              status: AuthStatus.authenticated,
              user: User(id: 'viewer-1'),
            ),
          ),
        ),
        profileRepositoryProvider.overrideWith((ref) => repository),
        sqliteApiCacheServiceProvider.overrideWith((ref) => cache),
      ],
    );
    await container.read(authStateProvider.future);
    return container;
  }

  test(
    'hydrates from cache immediately and replaces with fresh network data',
    () async {
      const query = FollowersFollowingListQuery(
        listUserId: 'profile-1',
        mode: FollowersTab.followers,
      );
      await _seedCache(
        cache: cache,
        query: query,
        users: [_publicUser('cached-user', username: 'cached')],
      );

      final completer = Completer<ProfileResult<GetFollowersResponse>>();
      repository.enqueueFollowers(completer.future);

      final container = await _buildContainer();
      addTearDown(container.dispose);
      final sub = container.listen(
        followersFollowingListControllerProvider(query),
        (_, __) {},
        fireImmediately: true,
      );
      addTearDown(sub.close);

      await _pumpAsync();

      expect(sub.read().hasHydrated, isTrue);
      expect(sub.read().isRefreshing, isTrue);
      expect(sub.read().users.single.username, 'cached');

      completer.complete(
        ProfileResult.success(
          GetFollowersResponse(
            followers: [_publicUser('fresh-user', username: 'fresh')],
          ),
        ),
      );
      await _pumpAsync();

      expect(repository.followersCalls, 1);
      expect(sub.read().isRefreshing, isFalse);
      expect(sub.read().users.single.username, 'fresh');
    },
  );

  test(
    'manual refresh keeps stale following list visible while revalidating',
    () async {
      const query = FollowersFollowingListQuery(
        listUserId: 'profile-1',
        mode: FollowersTab.following,
      );
      repository.enqueueFollowing(
        Future.value(
          ProfileResult.success(
            GetFollowingResponse(
              following: [_publicUser('initial-user', username: 'initial')],
            ),
          ),
        ),
      );
      final refreshCompleter = Completer<ProfileResult<GetFollowingResponse>>();
      repository.enqueueFollowing(refreshCompleter.future);

      final container = await _buildContainer();
      addTearDown(container.dispose);
      final sub = container.listen(
        followersFollowingListControllerProvider(query),
        (_, __) {},
        fireImmediately: true,
      );
      addTearDown(sub.close);

      await _pumpAsync();

      expect(sub.read().isRefreshing, isFalse);
      expect(sub.read().users.single.username, 'initial');

      final refreshFuture = container
          .read(followersFollowingListControllerProvider(query).notifier)
          .refresh();
      await _pumpAsync();

      expect(sub.read().isRefreshing, isTrue);
      expect(sub.read().users.single.username, 'initial');

      refreshCompleter.complete(
        ProfileResult.success(
          GetFollowingResponse(
            following: [_publicUser('refreshed-user', username: 'refreshed')],
          ),
        ),
      );
      await refreshFuture;
      await _pumpAsync();

      expect(repository.followingCalls, 2);
      expect(sub.read().isRefreshing, isFalse);
      expect(sub.read().users.single.username, 'refreshed');
    },
  );

  test('keeps cached followers when background refresh fails', () async {
    const query = FollowersFollowingListQuery(
      listUserId: 'profile-1',
      mode: FollowersTab.followers,
    );
    await _seedCache(
      cache: cache,
      query: query,
      users: [_publicUser('cached-user', username: 'cached')],
    );
    repository.enqueueFollowers(
      Future.value(ProfileResult<GetFollowersResponse>.failure('boom')),
    );

    final container = await _buildContainer();
    addTearDown(container.dispose);
    final sub = container.listen(
      followersFollowingListControllerProvider(query),
      (_, __) {},
      fireImmediately: true,
    );
    addTearDown(sub.close);

    await _pumpAsync();

    expect(sub.read().hasHydrated, isTrue);
    expect(sub.read().isRefreshing, isFalse);
    expect(sub.read().users.single.username, 'cached');
    expect(sub.read().error, isNull);
  });

  test('surfaces error when there is no cache to hydrate', () async {
    const query = FollowersFollowingListQuery(
      listUserId: 'profile-1',
      mode: FollowersTab.followers,
    );
    repository.enqueueFollowers(
      Future.value(ProfileResult<GetFollowersResponse>.failure('boom')),
    );

    final container = await _buildContainer();
    addTearDown(container.dispose);
    final sub = container.listen(
      followersFollowingListControllerProvider(query),
      (_, __) {},
      fireImmediately: true,
    );
    addTearDown(sub.close);

    await _pumpAsync();

    expect(sub.read().hasHydrated, isTrue);
    expect(sub.read().isRefreshing, isFalse);
    expect(sub.read().users, isEmpty);
    expect(sub.read().error, 'boom');
  });
}
