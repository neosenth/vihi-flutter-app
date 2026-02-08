import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart';

import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/repositories/chat_repository.dart';
import '../../domain/entities/chat_message.dart';
import '../chat_stream_connection.dart';
import 'inbox_state_notifier.dart';

/// Max conversation keys to keep in memory (evict oldest when over).
const int _kMaxCachedConversations = 20;

/// In-memory cache of messages per conversation (and per "user:$otherUserId" for unresolved).
/// Survives navigation so chat screen can show previous state instantly.
/// Evicts oldest keys when over [_kMaxCachedConversations].
class ChatMessagesCacheNotifier extends Notifier<Map<String, List<ChatMessage>>> {
  final List<String> _keyOrder = [];

  @override
  Map<String, List<ChatMessage>> build() => {};

  /// Returns key to evict if over limit.
  String? _touchKey(String key) {
    _keyOrder.remove(key);
    _keyOrder.add(key);
    if (_keyOrder.length <= _kMaxCachedConversations) return null;
    return _keyOrder.removeAt(0);
  }

  void setMessages(String key, List<ChatMessage> messages) {
    final evict = _touchKey(key);
    state = Map<String, List<ChatMessage>>.from(state)
      ..remove(evict)
      ..[key] = List<ChatMessage>.from(messages);
  }

  void appendMessage(String key, ChatMessage message) {
    final evict = _touchKey(key);
    final list = List<ChatMessage>.from(state[key] ?? []);
    if (message.id != null && list.any((m) => m.id == message.id)) return;
    list.add(message);
    state = Map<String, List<ChatMessage>>.from(state)
      ..remove(evict)
      ..[key] = list;
  }

  /// Copy messages from one key to another (e.g. user:xyz -> conversationId when resolved).
  void copyKey(String fromKey, String toKey) {
    final list = state[fromKey];
    if (list == null || list.isEmpty) return;
    final evict = _touchKey(toKey);
    state = Map<String, List<ChatMessage>>.from(state)
      ..remove(evict)
      ..[toKey] = List<ChatMessage>.from(list);
  }

  void clearKey(String key) {
    if (!state.containsKey(key)) return;
    _keyOrder.remove(key);
    final next = Map<String, List<ChatMessage>>.from(state)..remove(key);
    state = next;
  }
}

final chatMessagesCacheProvider =
    NotifierProvider<ChatMessagesCacheNotifier, Map<String, List<ChatMessage>>>(
  ChatMessagesCacheNotifier.new,
);

/// Cached messages for a conversation (or "user:$otherUserId"). Empty until loaded or cached.
final conversationMessagesProvider =
    Provider.autoDispose.family<List<ChatMessage>, String>((ref, key) {
  final cache = ref.watch(chatMessagesCacheProvider);
  return cache[key] ?? [];
});

/// Fetches conversations from the chat API for the inbox.
final conversationsProvider = FutureProvider.autoDispose<GetConversationsResponse>((ref) async {
  final repo = ref.watch(chatRepositoryProvider);
  final result = await repo.getConversations(page: 1, pageSize: 50);
  if (!result.isSuccess) {
    throw Exception(result.error);
  }
  return result.data!;
});

/// Unread counts per conversation (conversationId -> count). Use for inbox/tab badge.
final unreadCountsProvider = FutureProvider.autoDispose<Map<String, int>>((ref) async {
  final repo = ref.watch(chatRepositoryProvider);
  final result = await repo.getUnreadCounts();
  if (!result.isSuccess || result.data == null) {
    return {};
  }
  return Map<String, int>.from(result.data!.unreadCounts);
});

/// Per-user chat stream connection. When a message is received, applies the
/// delta to the inbox state notifier (optimized: no API refetch).
final _chatStreamConnectionForUserProvider = Provider.autoDispose
    .family<ChatStreamConnection?, String>((ref, userId) {
  final repo = ref.watch(chatRepositoryProvider);
  final connection = ChatStreamConnection(
    currentUserId: userId,
    onMessageReceived: (conversationId, content, createdAtMs, isFromMe) {
      ref.read(inboxStateNotifierProvider.notifier).applyMessageSent(
            conversationId: conversationId,
            content: content,
            createdAt: createdAtMs,
            isFromMe: isFromMe,
          );
    },
  );
  connection.start(repo);
  ref.onDispose(connection.dispose);
  return connection;
});

/// Active chat stream connection for the current user, or null if not logged in.
/// Inbox and chat screen use this to get real-time message events.
final chatStreamConnectionProvider = Provider.autoDispose<ChatStreamConnection?>((ref) {
  final userId = ref.watch(authStateProvider).whenOrNull(
        data: (AuthState s) => s.user?.id,
      );
  if (userId == null || userId.isEmpty) return null;
  return ref.watch(_chatStreamConnectionForUserProvider(userId));
});
