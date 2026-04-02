import 'dart:async';
import 'dart:collection';

import 'package:connectrpc/connect.dart' as connect;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:vihi/core/cache/api_cache_policy.dart';
import 'package:vihi/core/cache/cache_key_builder.dart';
import 'package:vihi/core/cache/sqlite_api_cache_service.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/core/storage/auth_storage.dart';
import 'package:vihi/features/profile/data/profile_cache_codecs.dart';
import 'package:vihi/features/profile/data/repositories/profile_repository.dart';
import 'package:vihi/features/profile/presentation/providers/followers_following_provider.dart';
import 'package:vihi/features/profile/presentation/screens/followers_following_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';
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

Widget _buildHarness({
  required _FakeProfileRepository repository,
  required SqliteApiCacheService cache,
  required Widget child,
}) {
  return ProviderScope(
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
    child: MaterialApp(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    ),
  );
}

void main() {
  late AppDatabase database;
  late SqliteApiCacheService cache;
  late _FakeProfileRepository repository;

  setUp(() {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    database = AppDatabase.forTesting(NativeDatabase.memory());
    cache = SqliteApiCacheService(database: database);
    repository = _FakeProfileRepository();
  });

  tearDown(() async {
    await database.close();
  });

  testWidgets(
    'renders cached followers immediately and keeps stale list visible during pull refresh',
    (tester) async {
      await _seedCache(
        cache: cache,
        query: const FollowersFollowingListQuery(
          listUserId: 'viewer-1',
          mode: FollowersTab.followers,
        ),
        users: [_publicUser('cached-user', username: 'cached')],
      );
      final initialCompleter = Completer<ProfileResult<GetFollowersResponse>>();
      repository.enqueueFollowers(initialCompleter.future);
      final refreshCompleter = Completer<ProfileResult<GetFollowersResponse>>();
      repository.enqueueFollowers(refreshCompleter.future);

      await tester.pumpWidget(
        _buildHarness(
          repository: repository,
          cache: cache,
          child: const FollowersFollowingScreen(username: '@viewer'),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('@cached'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      initialCompleter.complete(
        ProfileResult.success(
          GetFollowersResponse(
            followers: [_publicUser('fresh-user', username: 'fresh')],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('@fresh'), findsOneWidget);

      await tester.fling(
        find.byType(ListView).first,
        const Offset(0, 500),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(repository.followersCalls, 2);
      expect(find.text('@fresh'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      refreshCompleter.complete(
        ProfileResult.success(
          GetFollowersResponse(
            followers: [_publicUser('new-user', username: 'newuser')],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('@newuser'), findsOneWidget);
    },
  );

  testWidgets('empty state remains refreshable', (tester) async {
    repository.enqueueFollowers(
      Future.value(ProfileResult.success(GetFollowersResponse())),
    );
    repository.enqueueFollowers(
      Future.value(
        ProfileResult.success(
          GetFollowersResponse(
            followers: [_publicUser('returned-user', username: 'returned')],
          ),
        ),
      ),
    );

    await tester.pumpWidget(
      _buildHarness(
        repository: repository,
        cache: cache,
        child: const FollowersFollowingScreen(username: '@viewer'),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('No followers yet'), findsOneWidget);

    await tester.fling(find.byType(ListView).first, const Offset(0, 500), 1000);
    await tester.pumpAndSettle();

    expect(repository.followersCalls, 2);
    expect(find.text('@returned'), findsOneWidget);
  });

  testWidgets(
    'does not throw when unmounted after visibility callbacks queue',
    (tester) async {
      await _seedCache(
        cache: cache,
        query: const FollowersFollowingListQuery(
          listUserId: 'viewer-1',
          mode: FollowersTab.followers,
        ),
        users: [_publicUser('cached-user', username: 'cached')],
      );
      repository.enqueueFollowers(
        Future.value(
          ProfileResult.success(
            GetFollowersResponse(
              followers: [_publicUser('fresh-user', username: 'fresh')],
            ),
          ),
        ),
      );

      await tester.pumpWidget(
        _buildHarness(
          repository: repository,
          cache: cache,
          child: const FollowersFollowingScreen(username: '@viewer'),
        ),
      );
      await tester.pump();

      await tester.pumpWidget(const SizedBox.shrink());
      VisibilityDetectorController.instance.notifyNow();
      await tester.pump();

      expect(tester.takeException(), isNull);
    },
  );
}
