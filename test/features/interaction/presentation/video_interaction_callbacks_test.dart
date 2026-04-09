import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:connectivity_plus_platform_interface/connectivity_plus_platform_interface.dart';
import 'package:connectrpc/connect.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/core/db/daos/offline_actions_dao.dart';
import 'package:vihi/core/network/action_queue_service.dart';
import 'package:vihi/core/network/sync_manager.dart';
import 'package:vihi/core/storage/auth_storage.dart';
import 'package:vihi/features/feed/data/repositories/feed_repository.dart';
import 'package:vihi/features/feed/domain/content_comment.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/gig/data/repositories/gig_repository.dart';
import 'package:vihi/features/interaction/data/repositories/interaction_repository.dart';
import 'package:vihi/features/interaction/presentation/content_interaction_overrides.dart';
import 'package:vihi/features/interaction/presentation/video_interaction_callbacks.dart';
import 'package:vihi/features/profile/data/repositories/profile_repository.dart';

class _NoopTransport implements Transport {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _AlwaysOnlineConnectivityPlatform extends ConnectivityPlatform {
  @override
  Future<List<ConnectivityResult>> checkConnectivity() async {
    return const <ConnectivityResult>[ConnectivityResult.wifi];
  }

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      const Stream<List<ConnectivityResult>>.empty();
}

class _FakeAuthStorage extends AuthStorage {
  _FakeAuthStorage() : super(const FlutterSecureStorage());
}

class _FakeInteractionRepository extends InteractionRepository {
  _FakeInteractionRepository({required List<ContentComment> comments})
    : _comments = List<ContentComment>.from(comments),
      super(_NoopTransport());

  final List<ContentComment> _comments;
  int likeCalls = 0;
  int unlikeCalls = 0;
  int contentLikeCalls = 0;
  int contentUnlikeCalls = 0;

  @override
  Future<InteractionResult<List<ContentComment>>> getContentComments(
    String contentId, {
    int page = 1,
    int pageSize = 20,
    String sortBy = 'newest',
  }) async {
    return InteractionResult.success(
      _comments.map((comment) => comment.copyWith()).toList(growable: false),
    );
  }

  @override
  Future<InteractionResult<List<ContentComment>>> getCommentReplies(
    String commentId, {
    int page = 1,
    int pageSize = 100,
  }) async {
    return InteractionResult.success(<ContentComment>[]);
  }

  @override
  Future<InteractionResult<LikeResult>> likeComment(String commentId) async {
    likeCalls++;
    return InteractionResult.success(LikeResult(isLiked: true, likeCount: 2));
  }

  @override
  Future<InteractionResult<LikeResult>> unlikeComment(String commentId) async {
    unlikeCalls++;
    return InteractionResult.success(LikeResult(isLiked: false, likeCount: 1));
  }

  @override
  Future<InteractionResult<LikeResult>> likeContent(String contentId) async {
    contentLikeCalls++;
    return InteractionResult.success(LikeResult(isLiked: true, likeCount: 11));
  }

  @override
  Future<InteractionResult<LikeResult>> unlikeContent(String contentId) async {
    contentUnlikeCalls++;
    return InteractionResult.success(LikeResult(isLiked: false, likeCount: 10));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ConnectivityPlatform originalConnectivityPlatform;

  setUp(() {
    originalConnectivityPlatform = ConnectivityPlatform.instance;
    ConnectivityPlatform.instance = _AlwaysOnlineConnectivityPlatform();
  });

  tearDown(() {
    ConnectivityPlatform.instance = originalConnectivityPlatform;
  });

  test(
    'comment like state persists across sheet reloads in the same session',
    () async {
      final repo = _FakeInteractionRepository(
        comments: const <ContentComment>[
          ContentComment(
            id: 'comment-1',
            authorId: 'author-1',
            authorUsername: 'alice',
            text: 'hello',
            likeCount: 1,
            isLiked: false,
          ),
        ],
      );
      final overridesContainer = ProviderContainer();
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final dao = OfflineActionsDao(database);
      final connectivity = Connectivity();
      final syncManager = SyncManager(
        offlineActionsDao: dao,
        interactionRepo: repo,
        gigRepo: GigRepository(_NoopTransport()),
        profileRepo: ProfileRepository(_NoopTransport(), _FakeAuthStorage()),
        feedRepo: FeedRepository(_NoopTransport()),
        connectivity: connectivity,
      );
      final queueService = ActionQueueService(
        offlineActionsDao: dao,
        syncManager: syncManager,
        connectivity: connectivity,
      );
      final callbacks = VideoInteractionCallbacks(
        repo: repo,
        overrides: overridesContainer.read(
          contentInteractionOverridesProvider.notifier,
        ),
        queueService: queueService,
        connectivity: connectivity,
      );

      addTearDown(() async {
        syncManager.dispose();
        overridesContainer.dispose();
        await database.close();
      });

      var comments = await callbacks.fetchComments('video-1');
      expect(comments.single.isLiked, isFalse);
      expect(comments.single.likeCount, 1);

      await callbacks.onLikeComment(comments.single);

      comments = await callbacks.fetchComments('video-1');
      expect(comments.single.isLiked, isTrue);
      expect(comments.single.likeCount, 2);

      await callbacks.onLikeComment(comments.single);

      comments = await callbacks.fetchComments('video-1');
      expect(comments.single.isLiked, isFalse);
      expect(comments.single.likeCount, 1);
      expect(repo.likeCalls, 1);
      expect(repo.unlikeCalls, 1);
    },
  );

  testWidgets('video like toggle uses explicit like and unlike calls', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Placeholder()));
    final context = tester.element(find.byType(Placeholder));

    final repo = _FakeInteractionRepository(comments: const <ContentComment>[]);
    final overridesContainer = ProviderContainer();
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final dao = OfflineActionsDao(database);
    final connectivity = Connectivity();
    final syncManager = SyncManager(
      offlineActionsDao: dao,
      interactionRepo: repo,
      gigRepo: GigRepository(_NoopTransport()),
      profileRepo: ProfileRepository(_NoopTransport(), _FakeAuthStorage()),
      feedRepo: FeedRepository(_NoopTransport()),
      connectivity: connectivity,
    );
    final queueService = ActionQueueService(
      offlineActionsDao: dao,
      syncManager: syncManager,
      connectivity: connectivity,
    );
    final callbacks = VideoInteractionCallbacks(
      repo: repo,
      overrides: overridesContainer.read(
        contentInteractionOverridesProvider.notifier,
      ),
      queueService: queueService,
      connectivity: connectivity,
    );

    addTearDown(() async {
      syncManager.dispose();
      overridesContainer.dispose();
      await database.close();
    });

    await callbacks.onLike(
      context,
      const FeedContent(id: 'row-1', contentId: 'content-1', likeCount: 10),
    );
    await callbacks.onLike(
      context,
      const FeedContent(
        id: 'row-1',
        contentId: 'content-1',
        likeCount: 11,
        isLiked: true,
      ),
    );

    expect(repo.contentLikeCalls, 1);
    expect(repo.contentUnlikeCalls, 1);
  });
}
