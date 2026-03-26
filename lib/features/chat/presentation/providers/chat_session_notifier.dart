import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;

import '../../../../core/router/chat_route_args.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/repositories/chat_repository.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/direct_conversation_dedupe.dart';
import '../chat_pending_stream_buffer.dart';
import '../chat_stream_connection.dart';
import 'chat_providers.dart';
import 'inbox_state_notifier.dart';

/// Stable family key for [chatSessionNotifierProvider].
String chatSessionFamilyKey(ChatRouteArgs args) {
  final c = args.conversationId?.trim();
  if (c != null && c.isNotEmpty) return 'c:$c';
  return 'u:${args.otherUserId!.trim()}';
}

({String? conversationId, String? otherUserId}) _parseFamilyKey(String key) {
  if (key.startsWith('c:')) {
    return (conversationId: key.substring(2), otherUserId: null);
  }
  if (key.startsWith('u:')) {
    return (conversationId: null, otherUserId: key.substring(2));
  }
  throw ArgumentError('Invalid chat session key: $key');
}

/// Message list + load/resolve/stream state for one chat session (per [chatSessionFamilyKey]).
class ChatSessionState {
  static const int kMaxMessagesInView = 500;
  static const int kInitialPageSize = 50;

  final List<ChatMessage> messages;
  final String? conversationIdFromArgs;
  final String? otherUserIdFromArgs;
  final String? resolvedConversationId;
  final bool resolveConversationInProgress;
  final String? resolveConversationError;
  final bool loadedFromApi;
  final bool isLoadingMessagesInBackground;
  final int olderPageLoaded;
  final bool hasMoreOlder;
  final bool isLoadingOlder;

  const ChatSessionState({
    this.messages = const [],
    this.conversationIdFromArgs,
    this.otherUserIdFromArgs,
    this.resolvedConversationId,
    this.resolveConversationInProgress = false,
    this.resolveConversationError,
    this.loadedFromApi = false,
    this.isLoadingMessagesInBackground = false,
    this.olderPageLoaded = 1,
    this.hasMoreOlder = true,
    this.isLoadingOlder = false,
  });

  String? get effectiveConversationId =>
      conversationIdFromArgs ?? resolvedConversationId;

  String? get effectiveCacheKey {
    final cid = effectiveConversationId;
    if (cid != null) return cid;
    final uid = otherUserIdFromArgs?.trim();
    if (uid != null && uid.isNotEmpty) return 'user:$uid';
    return null;
  }

  ChatSessionState copyWith({
    List<ChatMessage>? messages,
    String? conversationIdFromArgs,
    String? otherUserIdFromArgs,
    String? resolvedConversationId,
    bool? resolveConversationInProgress,
    String? resolveConversationError,
    bool clearResolveConversationError = false,
    bool? loadedFromApi,
    bool? isLoadingMessagesInBackground,
    int? olderPageLoaded,
    bool? hasMoreOlder,
    bool? isLoadingOlder,
  }) {
    return ChatSessionState(
      messages: messages ?? this.messages,
      conversationIdFromArgs:
          conversationIdFromArgs ?? this.conversationIdFromArgs,
      otherUserIdFromArgs: otherUserIdFromArgs ?? this.otherUserIdFromArgs,
      resolvedConversationId:
          resolvedConversationId ?? this.resolvedConversationId,
      resolveConversationInProgress:
          resolveConversationInProgress ?? this.resolveConversationInProgress,
      resolveConversationError: clearResolveConversationError
          ? null
          : (resolveConversationError ?? this.resolveConversationError),
      loadedFromApi: loadedFromApi ?? this.loadedFromApi,
      isLoadingMessagesInBackground:
          isLoadingMessagesInBackground ?? this.isLoadingMessagesInBackground,
      olderPageLoaded: olderPageLoaded ?? this.olderPageLoaded,
      hasMoreOlder: hasMoreOlder ?? this.hasMoreOlder,
      isLoadingOlder: isLoadingOlder ?? this.isLoadingOlder,
    );
  }
}

/// Owns chat message list, API pagination, resolve-by-user, and stream ingestion for one session.
class ChatSessionNotifier extends Notifier<ChatSessionState> {
  ChatSessionNotifier(this._familyKey);
  final String _familyKey;

  static const int _kStreamEchoTimeWindowMs = 30000;

  final ChatPendingStreamBuffer _pendingStreamBuffer = ChatPendingStreamBuffer(
    maxSize: 64,
  );
  StreamSubscription<ChatStreamMessageEvent>? _streamSub;
  StreamSubscription<void>? _reconnectSub;
  bool _bootstrapped = false;

  bool get _mounted => ref.mounted;

  @override
  ChatSessionState build() {
    final parts = _parseFamilyKey(_familyKey);
    ref.onDispose(() {
      _streamSub?.cancel();
      _reconnectSub?.cancel();
    });

    ref.listen<ChatStreamConnection?>(
      chatStreamConnectionProvider,
      (prev, next) => _syncStreamConnection(next),
      fireImmediately: true,
    );

    if (!_bootstrapped) {
      _bootstrapped = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_mounted) {
          unawaited(_bootstrap());
        }
      });
    }

    return ChatSessionState(
      conversationIdFromArgs: parts.conversationId,
      otherUserIdFromArgs: parts.otherUserId,
    );
  }

  Future<void> _bootstrap() async {
    if (state.conversationIdFromArgs != null) {
      _hydrateFromCacheThenLoad();
    } else if (state.otherUserIdFromArgs != null &&
        state.otherUserIdFromArgs!.trim().isNotEmpty) {
      await resolveConversationAndLoadMessages();
    }
  }

  List<ChatMessage> _trimToLastChunk(List<ChatMessage> list) {
    if (list.length <= ChatSessionState.kInitialPageSize) return list;
    return list.sublist(list.length - ChatSessionState.kInitialPageSize);
  }

  void _hydrateFromCacheThenLoad() {
    final key = state.effectiveCacheKey;
    if (key != null) {
      final cached = ref.read(conversationMessagesProvider(key));
      if (cached.isNotEmpty) {
        state = state.copyWith(
          messages: List<ChatMessage>.from(_trimToLastChunk(cached)),
        );
      }
    }
    loadMessagesFromApi();
  }

  Future<void> resolveConversationAndLoadMessages() async {
    final otherUserId = state.otherUserIdFromArgs?.trim() ?? '';
    if (otherUserId.isEmpty) return;
    if (state.resolveConversationInProgress) return;

    final userKey = 'user:$otherUserId';
    final cached = ref.read(conversationMessagesProvider(userKey));
    if (cached.isNotEmpty) {
      state = state.copyWith(
        messages: List<ChatMessage>.from(_trimToLastChunk(cached)),
      );
    }

    state = state.copyWith(
      resolveConversationInProgress: true,
      clearResolveConversationError: true,
    );

    final currentUserId = _currentUserId();
    final inboxState = ref
        .read(inboxStateNotifierProvider)
        .whenOrNull(data: (value) => value);
    if (inboxState != null) {
      final existingConversation = findExistingDirectConversationForUser(
        currentUserId: currentUserId,
        otherUserId: otherUserId,
        conversations: [
          ...?inboxState.baseConversations,
          ...inboxState.streamDiscoveredConversations.values,
        ],
      );
      if (existingConversation != null) {
        ref
            .read(chatMessagesCacheProvider.notifier)
            .copyKey(userKey, existingConversation.id);
        state = state.copyWith(
          resolvedConversationId: existingConversation.id,
          resolveConversationInProgress: false,
          clearResolveConversationError: true,
        );
        loadMessagesFromApi();
        return;
      }
    }

    final repo = ref.read(chatRepositoryProvider);
    final result = await repo.getOrCreateConversation(otherUserId);
    if (!_mounted) return;

    if (result.isSuccess && result.data != null) {
      final cid = result.data!.conversation.id;
      ref.read(chatMessagesCacheProvider.notifier).copyKey(userKey, cid);
      state = state.copyWith(
        resolvedConversationId: cid,
        resolveConversationInProgress: false,
        clearResolveConversationError: true,
      );
      loadMessagesFromApi();
    } else {
      state = state.copyWith(
        resolveConversationInProgress: false,
        resolveConversationError:
            result.error ?? 'Could not start conversation',
      );
    }
  }

  void loadMessagesFromApi() {
    final cid = state.effectiveConversationId;
    if (cid == null || state.loadedFromApi) return;
    state = state.copyWith(loadedFromApi: true);
    if (state.messages.isNotEmpty) {
      state = state.copyWith(isLoadingMessagesInBackground: true);
    }
    final repo = ref.read(chatRepositoryProvider);
    final currentUserId = ref.read(authStateProvider).value?.user?.id ?? '';
    repo
        .getMessages(cid, page: 1, pageSize: ChatSessionState.kInitialPageSize)
        .then((result) {
          if (!_mounted) return;
          state = state.copyWith(isLoadingMessagesInBackground: false);
          if (!result.isSuccess || result.data == null) return;
          final list = result.data!.messages;
          final domainList = <ChatMessage>[];
          for (final chatpb.Message m in list) {
            domainList.add(
              chatMessageFromProto(
                m,
                m.senderId == currentUserId,
                currentUserId: currentUserId,
              ),
            );
          }
          final ordered = domainList.reversed.toList();
          ref
              .read(chatMessagesCacheProvider.notifier)
              .setMessages(cid, ordered);
          state = state.copyWith(
            messages: ordered,
            hasMoreOlder: ordered.length >= ChatSessionState.kInitialPageSize,
          );
          _replayPendingStreamBuffer(cid);
        });
  }

  void refetchMessagesAfterReconnect() {
    if (state.effectiveConversationId == null) return;
    state = state.copyWith(loadedFromApi: false);
    loadMessagesFromApi();
  }

  void reloadMessages() {
    final cid = state.effectiveConversationId;
    if (cid == null) return;
    state = state.copyWith(
      loadedFromApi: false,
      olderPageLoaded: 1,
      hasMoreOlder: true,
    );
    loadMessagesFromApi();
  }

  Future<void> syncAfterForegroundGap() async {
    if (state.effectiveConversationId != null) {
      reloadMessages();
      return;
    }
    final otherUserId = state.otherUserIdFromArgs?.trim() ?? '';
    if (otherUserId.isEmpty) {
      return;
    }
    await resolveConversationAndLoadMessages();
  }

  void _syncStreamConnection(ChatStreamConnection? connection) {
    _streamSub?.cancel();
    _streamSub = null;
    _reconnectSub?.cancel();
    _reconnectSub = null;
    if (connection == null) return;
    _streamSub = connection.events.listen(_dispatchStreamMessage);
    _reconnectSub = connection.reconnected.listen((_) {
      refetchMessagesAfterReconnect();
    });
  }

  String _currentUserId() => ref.read(authStateProvider).value?.user?.id ?? '';

  void _dispatchStreamMessage(ChatStreamMessageEvent event) {
    if (!_mounted) return;
    final cid = state.effectiveConversationId;
    final peerUid = state.otherUserIdFromArgs?.trim() ?? '';
    final waitingForResolve = cid == null && peerUid.isNotEmpty;

    if (waitingForResolve) {
      if (!_pendingStreamBuffer.shouldAcceptWhileResolving(
        event,
        peerUserId: peerUid,
        currentUserId: _currentUserId(),
      )) {
        return;
      }
      _pendingStreamBuffer.enqueue(event);
      return;
    }

    if (event.conversationId != cid) return;
    _applyStreamMessageToChat(event);
  }

  void _replayPendingStreamBuffer(String resolvedCid) {
    final matching = _pendingStreamBuffer.drainMatching(resolvedCid);
    for (final e in matching) {
      if (!_mounted) return;
      _applyStreamMessageToChat(e);
    }
  }

  void _applyStreamMessageToChat(ChatStreamMessageEvent event) {
    if (!_mounted) return;
    final currentUserId = _currentUserId();

    if (event.isPayloadUpdate && event.message.id.isNotEmpty) {
      final idx = state.messages.indexWhere((m) => m.id == event.message.id);
      if (idx >= 0) {
        final updated = chatMessageFromProto(
          event.message,
          event.isFromMe,
          currentUserId: currentUserId,
        );
        final list = List<ChatMessage>.from(state.messages);
        list[idx] = updated;
        state = state.copyWith(messages: list);
        final cacheKey = state.effectiveCacheKey;
        if (cacheKey != null) {
          ref
              .read(chatMessagesCacheProvider.notifier)
              .setMessages(cacheKey, List<ChatMessage>.from(list));
        }
      }
      return;
    }

    if (event.message.id.isNotEmpty &&
        state.messages.any((m) => m.id == event.message.id)) {
      return;
    }
    final cacheNotifier = ref.read(chatMessagesCacheProvider.notifier);
    final msg = chatMessageFromProto(
      event.message,
      event.isFromMe,
      currentUserId: currentUserId,
    );
    final cacheKey = state.effectiveCacheKey;

    if (event.isFromMe) {
      final proto = event.message;
      final serverTimeMs = proto.createdAt.toInt();
      final list = List<ChatMessage>.from(state.messages);
      for (int i = list.length - 1; i >= 0; i--) {
        final m = list[i];
        if (!m.isMe || m.id != null) continue;
        if (m.type != msg.type) continue;
        final mTimeMs = m.time.millisecondsSinceEpoch;
        if ((serverTimeMs - mTimeMs).abs() > _kStreamEchoTimeWindowMs) {
          continue;
        }
        final contentMatch = proto.content == (m.text ?? '');
        final mediaMatch =
            proto.mediaUrl.isNotEmpty &&
            (m.data?['path'] == proto.mediaUrl ||
                (m.text ?? '') == proto.content);
        if (msg.type == MessageType.text
            ? contentMatch
            : (mediaMatch || contentMatch)) {
          list[i] = msg;
          state = state.copyWith(messages: list);
          if (cacheKey != null) {
            cacheNotifier.setMessages(cacheKey, List<ChatMessage>.from(list));
          }
          return;
        }
      }
    }

    var next = List<ChatMessage>.from(state.messages)..add(msg);
    if (next.length > ChatSessionState.kMaxMessagesInView) {
      next = next.sublist(next.length - ChatSessionState.kMaxMessagesInView);
    }
    state = state.copyWith(messages: next);
    cacheNotifier.appendMessage(event.conversationId, msg);
  }

  Future<void> loadOlderMessages() async {
    final cid = state.effectiveConversationId;
    if (cid == null || state.isLoadingOlder || !state.hasMoreOlder) return;

    state = state.copyWith(isLoadingOlder: true);
    final repo = ref.read(chatRepositoryProvider);
    final currentUserId = ref.read(authStateProvider).value?.user?.id ?? '';
    final nextPage = state.olderPageLoaded + 1;
    final result = await repo.getMessages(
      cid,
      page: nextPage,
      pageSize: ChatSessionState.kInitialPageSize,
    );
    if (!_mounted) return;
    state = state.copyWith(isLoadingOlder: false);
    if (!result.isSuccess || result.data == null) return;

    final list = result.data!.messages;
    final olderList = <ChatMessage>[];
    for (final chatpb.Message m in list) {
      olderList.add(
        chatMessageFromProto(
          m,
          m.senderId == currentUserId,
          currentUserId: currentUserId,
        ),
      );
    }
    var hasMore = state.hasMoreOlder;
    if (olderList.length < ChatSessionState.kInitialPageSize) {
      hasMore = false;
    }
    var merged = List<ChatMessage>.from(state.messages);
    for (var i = olderList.length - 1; i >= 0; i--) {
      merged.insert(0, olderList[i]);
    }
    if (merged.length > ChatSessionState.kMaxMessagesInView) {
      merged = merged.sublist(
        merged.length - ChatSessionState.kMaxMessagesInView,
      );
    }
    state = state.copyWith(
      messages: merged,
      olderPageLoaded: nextPage,
      hasMoreOlder: hasMore,
    );
    ref.read(chatMessagesCacheProvider.notifier).setMessages(cid, merged);
  }

  void appendOutgoingMessage(ChatMessage message) {
    final next = List<ChatMessage>.from(state.messages)..add(message);
    state = state.copyWith(messages: next);
    final cacheKey = state.effectiveCacheKey;
    if (cacheKey != null) {
      ref
          .read(chatMessagesCacheProvider.notifier)
          .appendMessage(cacheKey, message);
    }
  }

  void setMessagesReplacingList(List<ChatMessage> next) {
    state = state.copyWith(messages: List<ChatMessage>.from(next));
    final cacheKey = state.effectiveCacheKey;
    if (cacheKey != null) {
      ref
          .read(chatMessagesCacheProvider.notifier)
          .setMessages(cacheKey, List<ChatMessage>.from(next));
    }
  }

  void updateMessageAt(int index, ChatMessage message) {
    if (index < 0 || index >= state.messages.length) return;
    final next = List<ChatMessage>.from(state.messages);
    next[index] = message;
    state = state.copyWith(messages: next);
    final cacheKey = state.effectiveCacheKey;
    if (cacheKey != null) {
      ref
          .read(chatMessagesCacheProvider.notifier)
          .setMessages(cacheKey, List<ChatMessage>.from(next));
    }
  }

  /// Returns whether any message was updated.
  bool applyReadUpToIndex(int upToIndex) {
    final next = List<ChatMessage>.from(state.messages);
    var changed = false;
    for (int i = 0; i <= upToIndex && i < next.length; i++) {
      final m = next[i];
      if (m.isMe) continue;
      final id = m.id;
      if (id == null || id.isEmpty) continue;
      if (m.readByMe) continue;
      next[i] = m.copyWith(readByMe: true);
      changed = true;
    }
    if (!changed) return false;
    state = state.copyWith(messages: next);
    final cacheKey = state.effectiveCacheKey;
    if (cacheKey != null) {
      ref
          .read(chatMessagesCacheProvider.notifier)
          .setMessages(cacheKey, List<ChatMessage>.from(next));
    }
    return true;
  }
}

final chatSessionNotifierProvider = NotifierProvider.autoDispose
    .family<ChatSessionNotifier, ChatSessionState, String>(
      ChatSessionNotifier.new,
    );
