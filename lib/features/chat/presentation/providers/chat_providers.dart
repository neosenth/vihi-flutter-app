import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;

import '../../../../core/cache/app_media_cache.dart';
import '../../../../core/network/media_url.dart';
import '../../../../core/network/network_recovery_notifier.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/chat_snapshot_cache.dart';
import '../../data/repositories/chat_repository.dart';
import '../../domain/entities/chat_message.dart';
import '../chat_stream_connection.dart';
import 'in_app_chat_notification_provider.dart';
import 'inbox_state_notifier.dart';

/// Max conversation keys to keep in memory (evict oldest when over).
const int _kMaxCachedConversations = 20;

/// Max messages per conversation in cache to avoid unbounded growth in long-running chats.
const int _kMaxMessagesPerConversation = 500;

/// In-memory cache of messages per conversation (and per "user:$otherUserId" for unresolved).
/// Survives navigation so chat screen can show previous state instantly.
/// Evicts oldest keys when over [_kMaxCachedConversations].
class ChatMessagesCacheNotifier
    extends Notifier<Map<String, List<ChatMessage>>> {
  final List<String> _keyOrder = [];

  @override
  Map<String, List<ChatMessage>> build() => {};

  Future<String> _viewerIdForCache() async {
    final authState =
        ref.read(authStateProvider).value ??
        await ref.read(authStateProvider.future);
    if (authState?.status != AuthStatus.authenticated) {
      return '';
    }
    return authState?.user?.id.trim() ?? '';
  }

  Set<String> _allMediaCacheKeys(Map<String, List<ChatMessage>> cache) {
    final keys = <String>{};
    for (final entry in cache.entries) {
      for (final m in entry.value) {
        if (m.type != MessageType.image &&
            m.type != MessageType.video &&
            m.type != MessageType.file) {
          continue;
        }
        final data = m.data;
        if (data == null) continue;
        final p = data['path'];
        if (p is String &&
            (p.startsWith('http://') || p.startsWith('https://'))) {
          keys.add(stableMediaCacheKey(p));
        }
        final t = data['thumbnail'];
        if (t is String &&
            (t.startsWith('http://') || t.startsWith('https://'))) {
          keys.add(stableMediaCacheKey(t));
        }
      }
    }
    return keys;
  }

  void _reconcileMediaDiskCache({
    required Map<String, List<ChatMessage>> before,
    required Map<String, List<ChatMessage>> after,
  }) {
    final beforeKeys = _allMediaCacheKeys(before);
    final afterKeys = _allMediaCacheKeys(after);
    final removed = beforeKeys.difference(afterKeys);
    if (removed.isEmpty) return;
    for (final k in removed) {
      // Fire-and-forget: eviction should never block UI.
      unawaited(AppMediaCacheManager.instance.removeFile(k));
    }
  }

  /// Returns key to evict if over limit.
  String? _touchKey(String key) {
    _keyOrder.remove(key);
    _keyOrder.add(key);
    if (_keyOrder.length <= _kMaxCachedConversations) return null;
    return _keyOrder.removeAt(0);
  }

  void setMessages(String key, List<ChatMessage> messages) {
    final before = state;
    final evict = _touchKey(key);
    final next = Map<String, List<ChatMessage>>.from(state)
      ..remove(evict)
      ..[key] = List<ChatMessage>.from(messages);
    state = next;
    _reconcileMediaDiskCache(before: before, after: next);
    unawaited(
      _persistRecentMessages(key: key, messages: messages, evict: evict),
    );
  }

  void appendMessage(String key, ChatMessage message) {
    final before = state;
    final evict = _touchKey(key);
    final list = List<ChatMessage>.from(state[key] ?? []);
    if (message.id != null && list.any((m) => m.id == message.id)) return;
    list.add(message);
    final trimmed = list.length > _kMaxMessagesPerConversation
        ? list.sublist(list.length - _kMaxMessagesPerConversation)
        : list;
    final next = Map<String, List<ChatMessage>>.from(state)
      ..remove(evict)
      ..[key] = trimmed;
    state = next;
    _reconcileMediaDiskCache(before: before, after: next);
    unawaited(
      _persistRecentMessages(key: key, messages: trimmed, evict: evict),
    );
  }

  /// Copy messages from one key to another (e.g. user:xyz -> conversationId when resolved).
  void copyKey(String fromKey, String toKey) {
    final list = state[fromKey];
    if (list == null || list.isEmpty) return;
    final before = state;
    final evict = _touchKey(toKey);
    final next = Map<String, List<ChatMessage>>.from(state)
      ..remove(evict)
      ..[toKey] = List<ChatMessage>.from(list);
    state = next;
    _reconcileMediaDiskCache(before: before, after: next);
    unawaited(
      _copyRecentMessages(fromKey: fromKey, toKey: toKey, evict: evict),
    );
  }

  void clearKey(String key) {
    if (!state.containsKey(key)) return;
    final before = state;
    _keyOrder.remove(key);
    final next = Map<String, List<ChatMessage>>.from(state)..remove(key);
    state = next;
    _reconcileMediaDiskCache(before: before, after: next);
    unawaited(_deleteRecentMessages(key));
  }

  void clearAll() {
    if (state.isEmpty) return;
    final before = state;
    _keyOrder.clear();
    state = {};
    _reconcileMediaDiskCache(before: before, after: const {});
  }

  Future<List<ChatMessage>> hydratePersisted(String key) async {
    final normalizedKey = key.trim();
    if (normalizedKey.isEmpty || (state[normalizedKey]?.isNotEmpty ?? false)) {
      return state[normalizedKey] ?? const <ChatMessage>[];
    }
    final viewerId = await _viewerIdForCache();
    if (viewerId.isEmpty) {
      return const <ChatMessage>[];
    }
    final persisted = await ref
        .read(chatSnapshotCacheProvider)
        .getRecentMessages(viewerId: viewerId, cacheKey: normalizedKey);
    if (!ref.mounted) {
      return const <ChatMessage>[];
    }
    if (persisted.isEmpty) {
      return const <ChatMessage>[];
    }
    final evict = _touchKey(normalizedKey);
    state = Map<String, List<ChatMessage>>.from(state)
      ..remove(evict)
      ..[normalizedKey] = persisted;
    return persisted;
  }

  Future<void> _persistRecentMessages({
    required String key,
    required List<ChatMessage> messages,
    required String? evict,
  }) async {
    try {
      final viewerId = await _viewerIdForCache();
      if (!ref.mounted || viewerId.isEmpty) {
        return;
      }
      await ref
          .read(chatSnapshotCacheProvider)
          .putRecentMessages(
            viewerId: viewerId,
            cacheKey: key,
            messages: messages,
          );
      if (evict != null) {
        await ref
            .read(chatSnapshotCacheProvider)
            .deleteRecentMessages(viewerId: viewerId, cacheKey: evict);
      }
    } catch (_) {
      // Best effort cache persistence.
    }
  }

  Future<void> _copyRecentMessages({
    required String fromKey,
    required String toKey,
    required String? evict,
  }) async {
    try {
      final viewerId = await _viewerIdForCache();
      if (!ref.mounted || viewerId.isEmpty) {
        return;
      }
      await ref
          .read(chatSnapshotCacheProvider)
          .copyRecentMessages(
            viewerId: viewerId,
            fromCacheKey: fromKey,
            toCacheKey: toKey,
          );
      if (evict != null) {
        await ref
            .read(chatSnapshotCacheProvider)
            .deleteRecentMessages(viewerId: viewerId, cacheKey: evict);
      }
    } catch (_) {
      // Best effort cache persistence.
    }
  }

  Future<void> _deleteRecentMessages(String key) async {
    try {
      final viewerId = await _viewerIdForCache();
      if (!ref.mounted || viewerId.isEmpty) {
        return;
      }
      await ref
          .read(chatSnapshotCacheProvider)
          .deleteRecentMessages(viewerId: viewerId, cacheKey: key);
    } catch (_) {
      // Best effort cache persistence.
    }
  }
}

final chatMessagesCacheProvider =
    NotifierProvider<ChatMessagesCacheNotifier, Map<String, List<ChatMessage>>>(
      ChatMessagesCacheNotifier.new,
    );

/// In-memory cache of workflow views per conversation.
/// Survives navigation so workflow ribbon/live-bubble state can render
/// immediately while the chat workflow projection revalidates in background.
class ChatWorkflowViewsCacheNotifier
    extends Notifier<Map<String, List<chatpb.ConversationWorkflowView>>> {
  final List<String> _keyOrder = [];

  @override
  Map<String, List<chatpb.ConversationWorkflowView>> build() => {};

  Future<String> _viewerIdForCache() async {
    final authState =
        ref.read(authStateProvider).value ??
        await ref.read(authStateProvider.future);
    if (authState?.status != AuthStatus.authenticated) {
      return '';
    }
    return authState?.user?.id.trim() ?? '';
  }

  String? _touchKey(String key) {
    _keyOrder.remove(key);
    _keyOrder.add(key);
    if (_keyOrder.length <= _kMaxCachedConversations) return null;
    return _keyOrder.removeAt(0);
  }

  void setViews(String key, List<chatpb.ConversationWorkflowView> views) {
    final normalizedKey = key.trim();
    if (normalizedKey.isEmpty) return;
    final evict = _touchKey(normalizedKey);
    state = Map<String, List<chatpb.ConversationWorkflowView>>.from(state)
      ..remove(evict)
      ..[normalizedKey] = List<chatpb.ConversationWorkflowView>.from(views);
    unawaited(
      _persistWorkflowViews(
        conversationId: normalizedKey,
        views: views,
        evict: evict,
      ),
    );
  }

  void clearKey(String key) {
    final normalizedKey = key.trim();
    if (normalizedKey.isEmpty || !state.containsKey(normalizedKey)) return;
    _keyOrder.remove(normalizedKey);
    state = Map<String, List<chatpb.ConversationWorkflowView>>.from(state)
      ..remove(normalizedKey);
    unawaited(_deleteWorkflowViews(normalizedKey));
  }

  void clearAll() {
    if (state.isEmpty) return;
    _keyOrder.clear();
    state = {};
  }

  Future<List<chatpb.ConversationWorkflowView>> hydratePersisted(
    String key,
  ) async {
    final normalizedKey = key.trim();
    if (normalizedKey.isEmpty || (state[normalizedKey]?.isNotEmpty ?? false)) {
      return state[normalizedKey] ?? const <chatpb.ConversationWorkflowView>[];
    }
    final viewerId = await _viewerIdForCache();
    if (viewerId.isEmpty) {
      return const <chatpb.ConversationWorkflowView>[];
    }
    final persisted = await ref
        .read(chatSnapshotCacheProvider)
        .getWorkflowViews(viewerId: viewerId, conversationId: normalizedKey);
    if (!ref.mounted) {
      return const <chatpb.ConversationWorkflowView>[];
    }
    if (persisted.isEmpty) {
      return const <chatpb.ConversationWorkflowView>[];
    }
    final evict = _touchKey(normalizedKey);
    state = Map<String, List<chatpb.ConversationWorkflowView>>.from(state)
      ..remove(evict)
      ..[normalizedKey] = persisted;
    return persisted;
  }

  Future<void> _persistWorkflowViews({
    required String conversationId,
    required List<chatpb.ConversationWorkflowView> views,
    required String? evict,
  }) async {
    try {
      final viewerId = await _viewerIdForCache();
      if (!ref.mounted || viewerId.isEmpty) {
        return;
      }
      await ref
          .read(chatSnapshotCacheProvider)
          .putWorkflowViews(
            viewerId: viewerId,
            conversationId: conversationId,
            views: views,
          );
      if (evict != null) {
        await ref
            .read(chatSnapshotCacheProvider)
            .deleteWorkflowViews(viewerId: viewerId, conversationId: evict);
      }
    } catch (_) {
      // Best effort cache persistence.
    }
  }

  Future<void> _deleteWorkflowViews(String conversationId) async {
    try {
      final viewerId = await _viewerIdForCache();
      if (!ref.mounted || viewerId.isEmpty) {
        return;
      }
      await ref
          .read(chatSnapshotCacheProvider)
          .deleteWorkflowViews(
            viewerId: viewerId,
            conversationId: conversationId,
          );
    } catch (_) {
      // Best effort cache persistence.
    }
  }
}

final chatWorkflowViewsCacheProvider =
    NotifierProvider<
      ChatWorkflowViewsCacheNotifier,
      Map<String, List<chatpb.ConversationWorkflowView>>
    >(ChatWorkflowViewsCacheNotifier.new);

final conversationWorkflowViewsCacheProvider = Provider.autoDispose
    .family<List<chatpb.ConversationWorkflowView>, String>((ref, key) {
      final cache = ref.watch(chatWorkflowViewsCacheProvider);
      return cache[key] ?? const <chatpb.ConversationWorkflowView>[];
    });

/// Cached messages for a conversation (or "user:$otherUserId"). Empty until loaded or cached.
final conversationMessagesProvider = Provider.autoDispose
    .family<List<ChatMessage>, String>((ref, key) {
      final cache = ref.watch(chatMessagesCacheProvider);
      return cache[key] ?? [];
    });

/// Fetches conversations from the chat API for the inbox.
final conversationsProvider =
    FutureProvider.autoDispose<chatpb.GetConversationsResponse>((ref) async {
      final repo = ref.watch(chatRepositoryProvider);
      final result = await repo.getConversations(page: 1, pageSize: 50);
      if (!result.isSuccess) {
        throw Exception(result.error);
      }
      return result.data!;
    });

/// Unread counts per conversation (conversationId -> count). Use for inbox/tab badge.
final unreadCountsProvider = FutureProvider.autoDispose<Map<String, int>>((
  ref,
) async {
  final repo = ref.watch(chatRepositoryProvider);
  final result = await repo.getUnreadCounts();
  if (!result.isSuccess || result.data == null) {
    return {};
  }
  return Map<String, int>.from(result.data!.unreadCounts);
});

/// Active chat stream connection for the current user, or null if not logged in.
/// Inbox and chat screen use this to get real-time message events.
final chatStreamConnectionProvider = Provider<ChatStreamConnection?>((ref) {
  final userId = ref
      .watch(authStateProvider)
      .whenOrNull(data: (AuthState s) => s.user?.id);
  if (userId == null || userId.isEmpty) return null;

  final repo = ref.watch(chatRepositoryProvider);
  final networkRecovery = ref.watch(networkRecoveryServiceProvider);
  final connection = ChatStreamConnection(
    currentUserId: userId,
    onConnectivityRestored: networkRecovery.onConnectivityRestored,
    onWorkflowViewReceived: (_) {
      ref
          .read(inboxStateNotifierProvider.notifier)
          .scheduleRefreshFromWorkflowViewEvent();
    },
    onMessageReceived:
        (conversationId, content, createdAtMs, isFromMe, senderId) {
          ref
              .read(inboxStateNotifierProvider.notifier)
              .applyMessageSent(
                conversationId: conversationId,
                content: content,
                createdAt: createdAtMs,
                isFromMe: isFromMe,
                senderId: senderId,
              );
          if (!isFromMe && senderId.isNotEmpty) {
            final current = ref.read(currentOpenChatNotifierProvider);
            if (current.conversationId == conversationId) return;
            if (current.otherUserId == senderId) return;
            final name = ref
                .read(inboxStateNotifierProvider.notifier)
                .getDisplayNameForConversationOrSender(
                  conversationId,
                  senderId,
                );
            final preview = content.length > 40
                ? '${content.substring(0, 40)}…'
                : content;
            ref
                .read(inAppChatNotificationNotifierProvider.notifier)
                .setPending(
                  PendingInAppChatNotification(
                    conversationId: conversationId,
                    senderId: senderId,
                    contentPreview: preview,
                    senderName: name,
                  ),
                );
          }
        },
  );
  connection.start(repo);
  ref.onDispose(connection.dispose);
  return connection;
});
