import 'dart:async';

import 'package:connectrpc/connect.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/cache/sqlite_api_cache_service.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/features/chat/data/inbox_snapshot_cache.dart';
import 'package:vihi/features/chat/data/repositories/chat_repository.dart';
import 'package:vihi/features/chat/presentation/providers/inbox_state_notifier.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;
import 'package:vihi_api/user/v1/user.pb.dart';

class _NoopTransport implements Transport {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StaticAuthNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async {
    return AuthState(
      status: AuthStatus.authenticated,
      user: User(id: 'viewer-1', username: 'viewer'),
      onboardingCompleted: true,
    );
  }
}

class _FakeChatRepository extends ChatRepository {
  _FakeChatRepository()
    : conversationsCompleter =
          Completer<ChatResult<chatpb.GetConversationsResponse>>(),
      unreadCountsCompleter =
          Completer<ChatResult<chatpb.GetUnreadCountsResponse>>(),
      super(_NoopTransport());

  final Completer<ChatResult<chatpb.GetConversationsResponse>>
  conversationsCompleter;
  final Completer<ChatResult<chatpb.GetUnreadCountsResponse>>
  unreadCountsCompleter;

  @override
  Future<ChatResult<chatpb.GetConversationsResponse>> getConversations({
    int page = 1,
    int pageSize = 20,
    bool unreadOnly = false,
    chatpb.ConversationListScope scope =
        chatpb.ConversationListScope.CONVERSATION_LIST_SCOPE_ALL,
  }) {
    return conversationsCompleter.future;
  }

  @override
  Future<ChatResult<chatpb.GetUnreadCountsResponse>> getUnreadCounts() {
    return unreadCountsCompleter.future;
  }
}

Future<void> _drain() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(const Duration(milliseconds: 10));
}

void main() {
  test('merged unread total derives directly from inbox state', () {
    final state = InboxState(
      baseConversations: [
        chatpb.Conversation(id: 'conv-1'),
        chatpb.Conversation(id: 'conv-2'),
      ],
      baseUnreadCounts: const {'conv-1': 2},
      unreadDeltas: const {'conv-2': 3},
    );

    expect(
      mergedInboxTotalUnreadFromState(state: state, currentUserId: 'viewer-1'),
      5,
    );
  });

  test('merged unread total supports restored inbox snapshots', () {
    final state = InboxState(
      restoredSnapshot: const [
        {'conversationId': 'conv-cached-1', 'unreadCount': 2},
        {'conversationId': 'conv-cached-2', 'unreadCount': 4},
      ],
    );

    expect(
      mergedInboxTotalUnreadFromState(state: state, currentUserId: 'viewer-1'),
      6,
    );
  });

  test(
    'inbox restores a cached snapshot before the network refresh completes',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final cacheService = SqliteApiCacheService(database: database);
      final repo = _FakeChatRepository();
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(_StaticAuthNotifier.new),
          chatRepositoryProvider.overrideWithValue(repo),
          sqliteApiCacheServiceProvider.overrideWithValue(cacheService),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      await container
          .read(inboxSnapshotCacheProvider)
          .put(
            viewerId: 'viewer-1',
            items: const [
              {
                'name': 'Cached Alice',
                'message': 'Cached last message',
                'time': '1m',
                'avatarUrl': '',
                'conversationId': 'conv-cached',
                'otherUserId': 'user-2',
                'unreadCount': 2,
              },
            ],
          );

      final sub = container.listen(inboxStateNotifierProvider, (prev, next) {});
      addTearDown(sub.close);

      await _drain();

      final restored = container.read(inboxStateNotifierProvider).value;
      expect(restored?.restoredSnapshot, isNotNull);
      expect(
        restored?.restoredSnapshot?.single['conversationId'],
        'conv-cached',
      );

      repo.conversationsCompleter.complete(
        ChatResult.success(
          chatpb.GetConversationsResponse(
            conversations: [
              chatpb.Conversation(
                id: 'conv-live',
                lastMessage: chatpb.Message(content: 'Live message'),
              ),
            ],
          ),
        ),
      );
      repo.unreadCountsCompleter.complete(
        ChatResult.success(
          chatpb.GetUnreadCountsResponse(unreadCounts: {'conv-live': 1}),
        ),
      );

      await _drain();

      final loaded = container.read(inboxStateNotifierProvider).value;
      expect(loaded?.restoredSnapshot, isNull);
      expect(loaded?.baseConversations?.single.id, 'conv-live');
      expect(loaded?.baseUnreadCounts?['conv-live'], 1);
    },
  );

  test(
    'inbox overwrites stale snapshot when the server returns no conversations',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final cacheService = SqliteApiCacheService(database: database);
      final repo = _FakeChatRepository();
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith(_StaticAuthNotifier.new),
          chatRepositoryProvider.overrideWithValue(repo),
          sqliteApiCacheServiceProvider.overrideWithValue(cacheService),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });

      await container
          .read(inboxSnapshotCacheProvider)
          .put(
            viewerId: 'viewer-1',
            items: const [
              {
                'name': 'Cached Alice',
                'message': 'Cached last message',
                'time': '1m',
                'avatarUrl': '',
                'conversationId': 'conv-cached',
                'otherUserId': 'user-2',
                'unreadCount': 2,
              },
            ],
          );

      final sub = container.listen(inboxStateNotifierProvider, (prev, next) {});
      addTearDown(sub.close);
      await _drain();

      repo.conversationsCompleter.complete(
        ChatResult.success(chatpb.GetConversationsResponse()),
      );
      repo.unreadCountsCompleter.complete(
        ChatResult.success(chatpb.GetUnreadCountsResponse()),
      );
      await _drain();

      final cached = await container
          .read(inboxSnapshotCacheProvider)
          .get(viewerId: 'viewer-1');
      expect(cached, isNotNull);
      expect(cached!.value, isEmpty);
    },
  );
}
