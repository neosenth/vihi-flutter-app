import 'dart:async';

import 'package:fixnum/fixnum.dart';
import 'package:protobuf/protobuf.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigpb;

import '../../../../core/util/server_convergence.dart';
import '../../../../core/router/chat_route_args.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../gig/data/repositories/gig_repository.dart';
import '../../data/chat_snapshot_cache.dart';
import '../../data/repositories/chat_repository.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/direct_conversation_dedupe.dart';
import '../chat_pending_stream_buffer.dart';
import '../chat_stream_connection.dart';
import 'chat_outbox_provider.dart';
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

List<chatpb.ConversationWorkflowView> _sortWorkflowViews(
  Iterable<chatpb.ConversationWorkflowView> views,
) {
  final sorted = views.toList(growable: false);
  sorted.sort((a, b) {
    final attentionCompare =
        (b.ribbonItem.requiresAttention ? 1 : 0) -
        (a.ribbonItem.requiresAttention ? 1 : 0);
    if (attentionCompare != 0) return attentionCompare;

    final updatedCompare = b.updatedAt.toInt().compareTo(a.updatedAt.toInt());
    if (updatedCompare != 0) return updatedCompare;

    final versionCompare = b.workflowVersion.toInt().compareTo(
      a.workflowVersion.toInt(),
    );
    if (versionCompare != 0) return versionCompare;

    return a.workflowInstanceId.compareTo(b.workflowInstanceId);
  });
  return sorted;
}

bool _isActiveWorkflowView(chatpb.ConversationWorkflowView view) {
  if (!view.hasRibbonItem() || !view.hasDetailCard()) return false;
  final hasActions =
      view.detailCard.actions.isNotEmpty ||
      view.ribbonItem.hasPrimaryAction() ||
      view.ribbonItem.secondaryActions.isNotEmpty;
  return !view.ribbonItem.isTerminal || hasActions;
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
  final List<chatpb.ConversationWorkflowView> workflowViews;
  final Set<String> workflowActionLocks;
  final bool workflowViewsLoaded;
  final bool isLoadingWorkflowViews;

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
    this.workflowViews = const [],
    this.workflowActionLocks = const <String>{},
    this.workflowViewsLoaded = false,
    this.isLoadingWorkflowViews = false,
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

  List<chatpb.ConversationWorkflowView> get activeWorkflowViews =>
      workflowViews.where(_isActiveWorkflowView).toList(growable: false);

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
    List<chatpb.ConversationWorkflowView>? workflowViews,
    Set<String>? workflowActionLocks,
    bool? workflowViewsLoaded,
    bool? isLoadingWorkflowViews,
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
      workflowViews: workflowViews ?? this.workflowViews,
      workflowActionLocks:
          workflowActionLocks ?? Set<String>.from(this.workflowActionLocks),
      workflowViewsLoaded: workflowViewsLoaded ?? this.workflowViewsLoaded,
      isLoadingWorkflowViews:
          isLoadingWorkflowViews ?? this.isLoadingWorkflowViews,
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
  StreamSubscription<ChatStreamWorkflowViewEvent>? _workflowViewSub;
  StreamSubscription<ChatStreamReceiptEvent>? _receiptSub;
  StreamSubscription<void>? _reconnectSub;
  bool _bootstrapped = false;
  final Set<String> _workflowSnapshotRepairInFlight = <String>{};

  bool get _mounted => ref.mounted;

  void _persistWorkflowViewsCache(
    List<chatpb.ConversationWorkflowView> workflowViews,
  ) {
    final cid = state.effectiveConversationId?.trim() ?? '';
    if (cid.isEmpty) return;
    ref
        .read(chatWorkflowViewsCacheProvider.notifier)
        .setViews(cid, workflowViews);
  }

  void _setWorkflowViews(
    List<chatpb.ConversationWorkflowView> workflowViews, {
    bool markLoaded = true,
  }) {
    final sortedViews = _sortWorkflowViews(workflowViews);
    state = state.copyWith(
      workflowViewsLoaded: markLoaded,
      workflowViews: sortedViews,
    );
    _persistWorkflowViewsCache(sortedViews);
  }

  @override
  ChatSessionState build() {
    final parts = _parseFamilyKey(_familyKey);
    ref.onDispose(() {
      _streamSub?.cancel();
      _workflowViewSub?.cancel();
      _receiptSub?.cancel();
      _reconnectSub?.cancel();
    });

    ref.listen<ChatStreamConnection?>(
      chatStreamConnectionProvider,
      (prev, next) => _syncStreamConnection(next),
      fireImmediately: true,
    );
    ref.listen<AsyncValue<List<ChatMessage>>>(
      chatOutboxProjectedMessagesProvider(_familyKey),
      (prev, next) {
        final messages = next.whenOrNull(data: (value) => value);
        if (messages == null) return;
        _syncProjectedOutboxMessages(messages);
      },
      fireImmediately: true,
    );
    ref.listen<AsyncValue<ChatOutboxSendEvent>>(chatOutboxSendEventsProvider, (
      prev,
      next,
    ) {
      final event = next.whenOrNull(data: (value) => value);
      if (event == null || !_matchesOutboxSendEvent(event)) return;
      reconcileOutgoingMessageWithServerMessage(
        optimistic: ChatMessage(
          text: event.serverMessage.content,
          isMe: true,
          time: DateTime.now(),
          type: _messageTypeFromOutboxEvent(event.serverMessage),
          data: {'localMessageId': event.localMessageId},
        ),
        serverMessage: event.serverMessage,
      );
    });

    if (!_bootstrapped) {
      _bootstrapped = true;
      Future.microtask(() {
        if (_mounted) {
          unawaited(_bootstrap());
        }
      });
    }

    final initialMessages = _initialMessagesFromMemory(parts);
    final initialWorkflowViews = _initialWorkflowViewsFromMemory(parts);

    return ChatSessionState(
      messages: initialMessages,
      conversationIdFromArgs: parts.conversationId,
      otherUserIdFromArgs: parts.otherUserId,
      workflowViews: initialWorkflowViews,
    );
  }

  Future<void> _bootstrap() async {
    if (state.conversationIdFromArgs != null) {
      await _hydrateFromCacheThenLoad();
    } else if (state.otherUserIdFromArgs != null &&
        state.otherUserIdFromArgs!.trim().isNotEmpty) {
      await resolveConversationAndLoadMessages();
    }
  }

  List<ChatMessage> _trimToLastChunk(List<ChatMessage> list) {
    if (list.length <= ChatSessionState.kInitialPageSize) return list;
    return list.sublist(list.length - ChatSessionState.kInitialPageSize);
  }

  String? _existingDirectConversationIdForUser(String otherUserId) {
    final normalizedOtherUserId = otherUserId.trim();
    if (normalizedOtherUserId.isEmpty) return null;

    final inboxState = ref
        .read(inboxStateNotifierProvider)
        .whenOrNull(data: (value) => value);
    if (inboxState == null) return null;

    final existingConversation = findExistingDirectConversationForUser(
      currentUserId: _currentUserId(),
      otherUserId: normalizedOtherUserId,
      conversations: [
        ...?inboxState.baseConversations,
        ...inboxState.streamDiscoveredConversations.values,
      ],
    );
    final conversationId = existingConversation?.id.trim() ?? '';
    return conversationId.isEmpty ? null : conversationId;
  }

  List<String> _initialMessageCacheKeys(
    ({String? conversationId, String? otherUserId}) parts,
  ) {
    final keys = <String>[];
    final conversationId = parts.conversationId?.trim();
    if (conversationId != null && conversationId.isNotEmpty) {
      keys.add(conversationId);
    }

    final otherUserId = parts.otherUserId?.trim();
    if (otherUserId != null && otherUserId.isNotEmpty) {
      final existingConversationId = _existingDirectConversationIdForUser(
        otherUserId,
      );
      if (existingConversationId != null) {
        keys.add(existingConversationId);
      }
      keys.add('user:$otherUserId');
    }

    return keys.toSet().toList(growable: false);
  }

  List<ChatMessage> _initialMessagesFromMemory(
    ({String? conversationId, String? otherUserId}) parts,
  ) {
    final memoryCache = ref.read(chatMessagesCacheProvider);
    List<ChatMessage>? bestMessages;
    DateTime? bestLastMessageTime;

    for (final key in _initialMessageCacheKeys(parts)) {
      final messages = memoryCache[key];
      if (messages == null || messages.isEmpty) continue;
      final lastMessageTime = messages.last.time;
      if (bestMessages == null ||
          bestLastMessageTime == null ||
          lastMessageTime.isAfter(bestLastMessageTime)) {
        bestMessages = messages;
        bestLastMessageTime = lastMessageTime;
      }
    }

    if (bestMessages == null || bestMessages.isEmpty) {
      return const <ChatMessage>[];
    }
    return List<ChatMessage>.from(_trimToLastChunk(bestMessages));
  }

  bool _memoryCacheHasMessages(String key) {
    return ref.read(chatMessagesCacheProvider)[key]?.isNotEmpty ?? false;
  }

  void _setMessagesCacheIfMissing(String key, List<ChatMessage> messages) {
    if (key.trim().isEmpty ||
        messages.isEmpty ||
        _memoryCacheHasMessages(key)) {
      return;
    }
    ref
        .read(chatMessagesCacheProvider.notifier)
        .setMessages(key, List<ChatMessage>.from(messages));
  }

  void _copyCacheKeyIfNewer(String fromKey, String toKey) {
    final normalizedFromKey = fromKey.trim();
    final normalizedToKey = toKey.trim();
    if (normalizedFromKey.isEmpty || normalizedToKey.isEmpty) return;

    final cache = ref.read(chatMessagesCacheProvider);
    final fromMessages = cache[normalizedFromKey];
    if (fromMessages == null || fromMessages.isEmpty) return;

    final toMessages = cache[normalizedToKey];
    if (toMessages != null && toMessages.isNotEmpty) {
      final fromLastTime = fromMessages.last.time;
      final toLastTime = toMessages.last.time;
      if (!fromLastTime.isAfter(toLastTime)) return;
    }

    ref
        .read(chatMessagesCacheProvider.notifier)
        .copyKey(normalizedFromKey, normalizedToKey);
  }

  String? _initialWorkflowConversationIdFromMemory(
    ({String? conversationId, String? otherUserId}) parts,
  ) {
    final conversationId = parts.conversationId?.trim();
    if (conversationId != null && conversationId.isNotEmpty) {
      return conversationId;
    }
    final otherUserId = parts.otherUserId?.trim();
    if (otherUserId == null || otherUserId.isEmpty) {
      return null;
    }
    return _existingDirectConversationIdForUser(otherUserId);
  }

  List<chatpb.ConversationWorkflowView> _initialWorkflowViewsFromMemory(
    ({String? conversationId, String? otherUserId}) parts,
  ) {
    final conversationId = _initialWorkflowConversationIdFromMemory(parts);
    if (conversationId == null || conversationId.isEmpty) {
      return const <chatpb.ConversationWorkflowView>[];
    }

    final workflowViews = ref.read(
      chatWorkflowViewsCacheProvider,
    )[conversationId];
    if (workflowViews == null || workflowViews.isEmpty) {
      return const <chatpb.ConversationWorkflowView>[];
    }
    return _sortWorkflowViews(workflowViews);
  }

  Future<void> _hydrateFromCacheThenLoad() async {
    final viewerId = await _currentViewerIdForCache();
    if (!_mounted) {
      return;
    }
    final key = state.effectiveCacheKey;
    if (key != null && viewerId.isNotEmpty) {
      final cachedMessages = await ref
          .read(chatSnapshotCacheProvider)
          .getRecentMessages(viewerId: viewerId, cacheKey: key);
      if (!_mounted) {
        return;
      }
      if (cachedMessages.isNotEmpty) {
        if (state.messages.isEmpty) {
          state = state.copyWith(
            messages: List<ChatMessage>.from(_trimToLastChunk(cachedMessages)),
          );
        }
        _setMessagesCacheIfMissing(key, cachedMessages);
      }
    }
    final conversationId = state.effectiveConversationId;
    if (conversationId != null &&
        conversationId.trim().isNotEmpty &&
        viewerId.isNotEmpty) {
      final cachedWorkflowViews = await ref
          .read(chatSnapshotCacheProvider)
          .getWorkflowViews(viewerId: viewerId, conversationId: conversationId);
      if (!_mounted) {
        return;
      }
      if (cachedWorkflowViews.isNotEmpty) {
        if (state.workflowViews.isEmpty) {
          state = state.copyWith(
            workflowViews: _sortWorkflowViews(cachedWorkflowViews),
          );
        }
        ref
            .read(chatWorkflowViewsCacheProvider.notifier)
            .setViews(conversationId, cachedWorkflowViews);
      }
    }
    if (!_mounted) {
      return;
    }
    loadMessagesFromApi();
    unawaited(loadWorkflowViews());
  }

  Future<void> resolveConversationAndLoadMessages() async {
    final otherUserId = state.otherUserIdFromArgs?.trim() ?? '';
    if (otherUserId.isEmpty) return;
    if (state.resolveConversationInProgress) return;

    final viewerId = await _currentViewerIdForCache();
    if (!_mounted) {
      return;
    }

    final userKey = 'user:$otherUserId';
    final cachedMessages = viewerId.isEmpty
        ? const <ChatMessage>[]
        : await ref
              .read(chatSnapshotCacheProvider)
              .getRecentMessages(viewerId: viewerId, cacheKey: userKey);
    if (!_mounted) {
      return;
    }
    if (cachedMessages.isNotEmpty) {
      if (state.messages.isEmpty) {
        state = state.copyWith(
          messages: List<ChatMessage>.from(_trimToLastChunk(cachedMessages)),
        );
      }
      _setMessagesCacheIfMissing(userKey, cachedMessages);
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
        _copyCacheKeyIfNewer(userKey, existingConversation.id);
        state = state.copyWith(
          resolvedConversationId: existingConversation.id,
          resolveConversationInProgress: false,
          clearResolveConversationError: true,
        );
        final cachedWorkflowViews = viewerId.isEmpty
            ? const <chatpb.ConversationWorkflowView>[]
            : await ref
                  .read(chatSnapshotCacheProvider)
                  .getWorkflowViews(
                    viewerId: viewerId,
                    conversationId: existingConversation.id,
                  );
        if (!_mounted) {
          return;
        }
        if (cachedWorkflowViews.isNotEmpty) {
          if (state.workflowViews.isEmpty) {
            state = state.copyWith(
              workflowViews: _sortWorkflowViews(cachedWorkflowViews),
            );
          }
          ref
              .read(chatWorkflowViewsCacheProvider.notifier)
              .setViews(existingConversation.id, cachedWorkflowViews);
        }
        loadMessagesFromApi();
        unawaited(loadWorkflowViews());
        return;
      }
    }

    final repo = ref.read(chatRepositoryProvider);
    final result = await repo.getOrCreateConversation(otherUserId);
    if (!_mounted) return;

    if (result.isSuccess && result.data != null) {
      final cid = result.data!.conversation.id;
      _copyCacheKeyIfNewer(userKey, cid);
      state = state.copyWith(
        resolvedConversationId: cid,
        resolveConversationInProgress: false,
        clearResolveConversationError: true,
      );
      final cachedWorkflowViews = viewerId.isEmpty
          ? const <chatpb.ConversationWorkflowView>[]
          : await ref
                .read(chatSnapshotCacheProvider)
                .getWorkflowViews(viewerId: viewerId, conversationId: cid);
      if (!_mounted) {
        return;
      }
      if (cachedWorkflowViews.isNotEmpty) {
        if (state.workflowViews.isEmpty) {
          state = state.copyWith(
            workflowViews: _sortWorkflowViews(cachedWorkflowViews),
          );
        }
        ref
            .read(chatWorkflowViewsCacheProvider.notifier)
            .setViews(cid, cachedWorkflowViews);
      }
      loadMessagesFromApi();
      unawaited(loadWorkflowViews());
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
          unawaited(_selfHealWorkflowViewsFromMessages(state.messages));
        });
  }

  void refetchMessagesAfterReconnect() {
    if (state.effectiveConversationId == null) return;
    state = state.copyWith(loadedFromApi: false);
    loadMessagesFromApi();
    unawaited(loadWorkflowViews(force: true));
  }

  void revalidateMessagesInBackground() {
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

  Future<void> loadWorkflowViews({bool force = false}) async {
    final cid = state.effectiveConversationId;
    if (cid == null) return;
    if (state.isLoadingWorkflowViews) return;
    if (state.workflowViewsLoaded && !force) return;

    state = state.copyWith(isLoadingWorkflowViews: true);
    final repo = ref.read(chatRepositoryProvider);
    final result = await repo.getConversationWorkflowViews(cid);
    if (!_mounted) return;

    state = state.copyWith(
      isLoadingWorkflowViews: false,
      workflowViewsLoaded: true,
    );
    if (!result.isSuccess || result.data == null) {
      unawaited(_selfHealWorkflowViewsFromMessages(state.messages));
      return;
    }

    final fetchedViews = result.data!.views;
    if (fetchedViews.isEmpty) {
      unawaited(_selfHealWorkflowViewsFromMessages(state.messages));
      return;
    }

    _setWorkflowViews(_reconcileFetchedWorkflowViews(fetchedViews));
    unawaited(_selfHealWorkflowViewsFromMessages(state.messages));
  }

  Future<void> refreshWorkflowViews() => loadWorkflowViews(force: true);

  Future<ServerConvergenceResult<chatpb.ConversationWorkflowView>>
  waitForWorkflowViewConvergence({
    required String workflowInstanceId,
    required int previousVersion,
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final cid = state.effectiveConversationId;
    if (cid == null || workflowInstanceId.trim().isEmpty) {
      return const ServerConvergenceResult<chatpb.ConversationWorkflowView>(
        value: null,
        converged: false,
        attempts: 0,
      );
    }

    return waitForServerConvergence<chatpb.ConversationWorkflowView>(
      timeout: timeout,
      fetch: () async {
        final result = await ref
            .read(chatRepositoryProvider)
            .getConversationWorkflowViews(cid);
        if (!result.isSuccess || result.data == null) {
          return null;
        }
        final views = result.data!.views.isEmpty
            ? state.workflowViews
            : _reconcileFetchedWorkflowViews(result.data!.views);
        if (_mounted) {
          _setWorkflowViews(views);
        }
        for (final view in views) {
          if (view.workflowInstanceId == workflowInstanceId) {
            return view;
          }
        }
        return null;
      },
      isConverged: (view) => view.workflowVersion.toInt() > previousVersion,
    );
  }

  chatpb.ConversationWorkflowView? workflowViewFor(String workflowInstanceId) {
    final workflowId = workflowInstanceId.trim();
    if (workflowId.isEmpty) return null;
    for (final view in state.workflowViews) {
      if (view.workflowInstanceId == workflowId) {
        return view;
      }
    }
    return null;
  }

  List<chatpb.ConversationWorkflowView> _reconcileFetchedWorkflowViews(
    Iterable<chatpb.ConversationWorkflowView> fetchedViews,
  ) {
    final next = List<chatpb.ConversationWorkflowView>.from(
      state.workflowViews,
    );
    for (final view in fetchedViews) {
      final index = next.indexWhere(
        (candidate) =>
            candidate.workflowInstanceId == view.workflowInstanceId &&
            candidate.viewerId == view.viewerId,
      );
      if (index >= 0) {
        if (_shouldApplyWorkflowView(
          next[index],
          view,
          allowSameVersionReplacement: true,
        )) {
          next[index] = view;
        }
      } else {
        next.add(view);
      }
    }
    return _sortWorkflowViews(next);
  }

  void mergeWorkflowView(chatpb.ConversationWorkflowView view) {
    _applyWorkflowViewToState(view, allowSameVersionReplacement: true);
  }

  void setWorkflowActionLocked(String workflowInstanceId, bool locked) {
    final workflowId = workflowInstanceId.trim();
    if (workflowId.isEmpty) return;
    final next = <String>{...state.workflowActionLocks};
    if (locked) {
      next.add(workflowId);
    } else {
      next.remove(workflowId);
    }
    state = state.copyWith(workflowActionLocks: next);
  }

  void mergeWorkflowViewFromSnapshot({
    required String workflowInstanceId,
    required gigpb.WorkflowSnapshot snapshot,
    String? conversationId,
    String? gigId,
    String? quoteId,
  }) {
    final workflowId = workflowInstanceId.trim();
    if (workflowId.isEmpty || !snapshot.hasRibbonItem()) return;

    final existing = workflowViewFor(workflowId);
    final detailCard = snapshot.cards.isNotEmpty
        ? snapshot.cards.first.deepCopy()
        : (existing?.hasDetailCard() == true
              ? existing!.detailCard.deepCopy()
              : gigpb.WorkflowCard());

    mergeWorkflowView(
      chatpb.ConversationWorkflowView(
        conversationId: _preferNonEmpty(
          conversationId,
          existing?.conversationId,
          state.effectiveConversationId,
          snapshot.ribbonItem.conversationId,
        ),
        workflowInstanceId: workflowId,
        gigId: _preferNonEmpty(
          snapshot.ribbonItem.gigId,
          gigId,
          existing?.gigId,
        ),
        quoteId: _preferNonEmpty(
          snapshot.ribbonItem.quoteId,
          quoteId,
          existing?.quoteId,
        ),
        viewerId: _preferNonEmpty(existing?.viewerId, _currentUserId()),
        workflowVersion: Int64(snapshot.ribbonItem.version.toInt()),
        sourceEventId: '',
        ribbonItem: snapshot.ribbonItem.deepCopy(),
        detailCard: detailCard,
        updatedAt: Int64(0),
      ),
    );
  }

  Future<void> syncAfterForegroundGap() async {
    if (state.effectiveConversationId != null) {
      reloadMessages();
      await refreshWorkflowViews();
      return;
    }
    final otherUserId = state.otherUserIdFromArgs?.trim() ?? '';
    if (otherUserId.isEmpty) {
      return;
    }
    await resolveConversationAndLoadMessages();
  }

  Future<void> ensureFreshSessionOnOpen() async {
    final conversationId = state.effectiveConversationId;
    if (conversationId != null && conversationId.trim().isNotEmpty) {
      if (state.loadedFromApi) {
        revalidateMessagesInBackground();
      } else {
        loadMessagesFromApi();
      }
      await refreshWorkflowViews();
      return;
    }

    final otherUserId = state.otherUserIdFromArgs?.trim() ?? '';
    if (otherUserId.isEmpty) return;

    await resolveConversationAndLoadMessages();
    if (!_mounted) return;
    if (state.effectiveConversationId != null) {
      await refreshWorkflowViews();
    }
  }

  void _syncStreamConnection(ChatStreamConnection? connection) {
    _streamSub?.cancel();
    _streamSub = null;
    _workflowViewSub?.cancel();
    _workflowViewSub = null;
    _receiptSub?.cancel();
    _receiptSub = null;
    _reconnectSub?.cancel();
    _reconnectSub = null;
    if (connection == null) return;
    _streamSub = connection.events.listen(_dispatchStreamMessage);
    _workflowViewSub = connection.workflowViewEvents.listen(
      _dispatchWorkflowView,
    );
    _receiptSub = connection.receiptEvents.listen(_dispatchReceiptEvent);
    _reconnectSub = connection.reconnected.listen((_) {
      refetchMessagesAfterReconnect();
    });
  }

  String _currentUserId() => ref.read(authStateProvider).value?.user?.id ?? '';

  Future<String> _currentViewerIdForCache() async {
    final authState =
        ref.read(authStateProvider).value ??
        await ref.read(authStateProvider.future);
    if (!_mounted || authState?.status != AuthStatus.authenticated) {
      return '';
    }
    return authState?.user?.id.trim() ?? '';
  }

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

  void _dispatchWorkflowView(ChatStreamWorkflowViewEvent event) {
    if (!_mounted) return;
    final cid = state.effectiveConversationId;
    if (cid == null) return;
    if (event.view.conversationId != cid) return;
    _applyWorkflowViewToState(event.view);
  }

  void _dispatchReceiptEvent(ChatStreamReceiptEvent event) {
    if (!_mounted) return;
    final cid = state.effectiveConversationId;
    if (cid == null) return;
    if (event.conversationId != cid) return;
    _applyReceiptEvent(event);
  }

  void _setMessagesAndPersist(List<ChatMessage> messages) {
    state = state.copyWith(messages: messages);
    final cacheKey = state.effectiveCacheKey;
    if (cacheKey != null) {
      ref
          .read(chatMessagesCacheProvider.notifier)
          .setMessages(cacheKey, List<ChatMessage>.from(messages));
    }
  }

  void _replayPendingStreamBuffer(String resolvedCid) {
    final matching = _pendingStreamBuffer.drainMatching(resolvedCid);
    for (final e in matching) {
      if (!_mounted) return;
      _applyStreamMessageToChat(e);
    }
  }

  int _messageSortKey(ChatMessage message) {
    return message.conversationSeq ?? message.time.microsecondsSinceEpoch;
  }

  String? _localMessageIdOf(ChatMessage message) {
    final data = message.data;
    if (data == null) return null;
    final value = data['localMessageId'];
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  bool _matchesOutboxSendEvent(ChatOutboxSendEvent event) {
    final conversationId = state.effectiveConversationId?.trim();
    if (conversationId != null && conversationId.isNotEmpty) {
      return (event.conversationId ?? '').trim() == conversationId;
    }
    final otherUserId = state.otherUserIdFromArgs?.trim();
    if (otherUserId == null || otherUserId.isEmpty) return false;
    return (event.otherUserId ?? '').trim() == otherUserId;
  }

  MessageType _messageTypeFromOutboxEvent(chatpb.Message message) {
    if (message.messageType == chatpb.MessageType.MESSAGE_TYPE_IMAGE) {
      return MessageType.image;
    }
    if (message.messageType == chatpb.MessageType.MESSAGE_TYPE_VIDEO) {
      return MessageType.video;
    }
    if (message.messageType == chatpb.MessageType.MESSAGE_TYPE_CONTENT_SHARE) {
      return MessageType.contentShare;
    }
    if (message.messageType == chatpb.MessageType.MESSAGE_TYPE_PROFILE_SHARE) {
      return MessageType.profileShare;
    }
    if (message.messageType == chatpb.MessageType.MESSAGE_TYPE_LOCATION) {
      return MessageType.location;
    }
    if (message.messageType == chatpb.MessageType.MESSAGE_TYPE_DOCUMENT) {
      return MessageType.file;
    }
    return MessageType.text;
  }

  List<ChatMessage> _insertMessageInCanonicalOrder(
    List<ChatMessage> messages,
    ChatMessage incoming,
  ) {
    final next = List<ChatMessage>.from(messages);
    final incomingKey = _messageSortKey(incoming);
    var insertAt = next.length;
    for (var index = next.length - 1; index >= 0; index--) {
      final candidate = next[index];
      if (_messageSortKey(candidate) <= incomingKey) {
        insertAt = index + 1;
        break;
      }
      insertAt = index;
    }
    next.insert(insertAt, incoming);
    if (next.length > ChatSessionState.kMaxMessagesInView) {
      return next.sublist(next.length - ChatSessionState.kMaxMessagesInView);
    }
    return next;
  }

  bool _matchesOptimisticTextMessage(
    ChatMessage candidate,
    ChatMessage server,
  ) {
    return (candidate.text ?? '') == (server.text ?? '');
  }

  bool _matchesOptimisticMediaMessage(
    ChatMessage candidate,
    ChatMessage server,
  ) {
    final candidatePath = candidate.data?['path'] as String?;
    final serverPath = server.data?['path'] as String?;
    if (candidatePath != null &&
        candidatePath.isNotEmpty &&
        serverPath != null &&
        serverPath.isNotEmpty &&
        candidatePath == serverPath) {
      return true;
    }
    final uploadKey = candidate.data?['uploadKey'] as String?;
    if (uploadKey != null && uploadKey.isNotEmpty) {
      return true;
    }
    return _matchesOptimisticTextMessage(candidate, server);
  }

  int _findMatchingOptimisticOutgoingIndex(
    List<ChatMessage> messages, {
    ChatMessage? optimistic,
    required ChatMessage server,
  }) {
    final optimisticLocalMessageId = optimistic == null
        ? null
        : _localMessageIdOf(optimistic);
    for (int i = messages.length - 1; i >= 0; i--) {
      final candidate = messages[i];
      if (!candidate.isMe || candidate.isPersisted) continue;
      if (optimisticLocalMessageId != null &&
          _localMessageIdOf(candidate) == optimisticLocalMessageId) {
        return i;
      }
      if (optimistic != null && identical(candidate, optimistic)) {
        return i;
      }
      if (candidate.type != server.type) continue;
      final candidateTimeMs = candidate.time.millisecondsSinceEpoch;
      final serverTimeMs = server.time.millisecondsSinceEpoch;
      if ((serverTimeMs - candidateTimeMs).abs() > _kStreamEchoTimeWindowMs) {
        continue;
      }
      final matches = switch (server.type) {
        MessageType.image ||
        MessageType.video ||
        MessageType.file => _matchesOptimisticMediaMessage(candidate, server),
        _ => _matchesOptimisticTextMessage(candidate, server),
      };
      if (matches) {
        return i;
      }
    }
    return -1;
  }

  void reconcileOutgoingMessageWithServerMessage({
    required ChatMessage optimistic,
    required chatpb.Message serverMessage,
  }) {
    final currentUserId = _currentUserId();
    final persisted = chatMessageFromProto(
      serverMessage,
      true,
      currentUserId: currentUserId,
    );
    final persistedId = persisted.id?.trim() ?? '';
    var next = List<ChatMessage>.from(state.messages);
    final optimisticIndex = _findMatchingOptimisticOutgoingIndex(
      next,
      optimistic: optimistic,
      server: persisted,
    );
    final existingPersistedIndex = persistedId.isEmpty
        ? -1
        : next.indexWhere((message) => message.id == persistedId);

    if (existingPersistedIndex >= 0) {
      next[existingPersistedIndex] = persisted;
      if (optimisticIndex >= 0 && optimisticIndex != existingPersistedIndex) {
        next.removeAt(optimisticIndex);
      }
      _setMessagesAndPersist(next);
      return;
    }

    if (optimisticIndex >= 0) {
      next.removeAt(optimisticIndex);
      next = _insertMessageInCanonicalOrder(next, persisted);
      _setMessagesAndPersist(next);
      return;
    }

    next = _insertMessageInCanonicalOrder(next, persisted);
    _setMessagesAndPersist(next);
  }

  void _syncProjectedOutboxMessages(List<ChatMessage> projectedMessages) {
    if (projectedMessages.isEmpty && state.messages.isEmpty) {
      return;
    }
    final next = state.messages
        .where((message) => _localMessageIdOf(message) == null)
        .toList(growable: true);
    for (final message in projectedMessages) {
      next.add(message);
    }
    next.sort((a, b) => _messageSortKey(a).compareTo(_messageSortKey(b)));
    _setMessagesAndPersist(next);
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
        _setMessagesAndPersist(list);
        if (_isWorkflowMessage(updated)) {
          unawaited(_selfHealWorkflowViewsFromMessages([updated]));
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

    if (event.isFromMe) {
      final optimisticIndex = _findMatchingOptimisticOutgoingIndex(
        state.messages,
        server: msg,
      );
      if (optimisticIndex >= 0) {
        final list = List<ChatMessage>.from(state.messages)
          ..removeAt(optimisticIndex);
        final next = _insertMessageInCanonicalOrder(list, msg);
        _setMessagesAndPersist(next);
        return;
      }
    }

    final next = _insertMessageInCanonicalOrder(state.messages, msg);
    state = state.copyWith(messages: next);
    cacheNotifier.setMessages(
      event.conversationId,
      List<ChatMessage>.from(next),
    );
    if (_isWorkflowMessage(msg)) {
      unawaited(_selfHealWorkflowViewsFromMessages([msg]));
    }
  }

  bool _isWorkflowMessage(ChatMessage message) {
    return message.type == MessageType.workflowEvent;
  }

  Future<void> _selfHealWorkflowViewsFromMessages(
    Iterable<ChatMessage> messages,
  ) async {
    final workflowIds = <String>{};
    for (final message in messages) {
      if (!_isWorkflowMessage(message)) continue;
      final workflowId = message.workflowInstanceId?.trim() ?? '';
      if (workflowId.isEmpty) continue;
      if (workflowViewFor(workflowId) != null) continue;
      if (_workflowSnapshotRepairInFlight.contains(workflowId)) continue;
      workflowIds.add(workflowId);
    }
    for (final workflowId in workflowIds) {
      _workflowSnapshotRepairInFlight.add(workflowId);
      unawaited(_repairWorkflowViewFromSnapshot(workflowId));
    }
  }

  Future<void> _repairWorkflowViewFromSnapshot(
    String workflowInstanceId,
  ) async {
    try {
      final result = await ref
          .read(gigRepositoryProvider)
          .getWorkflowSnapshot(workflowInstanceId);
      if (!_mounted || !result.isSuccess || result.data == null) {
        return;
      }
      mergeWorkflowViewFromSnapshot(
        workflowInstanceId: workflowInstanceId,
        snapshot: result.data!.snapshot,
        conversationId: state.effectiveConversationId,
      );
    } finally {
      _workflowSnapshotRepairInFlight.remove(workflowInstanceId);
    }
  }

  bool _shouldApplyWorkflowView(
    chatpb.ConversationWorkflowView current,
    chatpb.ConversationWorkflowView incoming, {
    bool allowSameVersionReplacement = false,
  }) {
    final currentVersion = current.workflowVersion.toInt();
    final incomingVersion = incoming.workflowVersion.toInt();
    if (incomingVersion > currentVersion) return true;
    if (incomingVersion < currentVersion) return false;
    if (allowSameVersionReplacement) return true;

    final currentUpdatedAt = current.updatedAt.toInt();
    final incomingUpdatedAt = incoming.updatedAt.toInt();
    if (incomingUpdatedAt > currentUpdatedAt) return true;
    if (incomingUpdatedAt < currentUpdatedAt) return false;
    return true;
  }

  void _applyWorkflowViewToState(
    chatpb.ConversationWorkflowView view, {
    bool allowSameVersionReplacement = false,
  }) {
    final next = List<chatpb.ConversationWorkflowView>.from(
      state.workflowViews,
    );
    final index = next.indexWhere(
      (candidate) =>
          candidate.workflowInstanceId == view.workflowInstanceId &&
          candidate.viewerId == view.viewerId,
    );
    if (index >= 0) {
      if (_shouldApplyWorkflowView(
        next[index],
        view,
        allowSameVersionReplacement: allowSameVersionReplacement,
      )) {
        next[index] = _mergeWorkflowViewForReplacement(next[index], view);
      }
    } else {
      next.add(view);
    }
    _setWorkflowViews(next);
  }

  void _applyReceiptEvent(ChatStreamReceiptEvent event) {
    final index = state.messages.indexWhere(
      (message) => message.id == event.messageId,
    );
    if (index < 0) return;
    final original = state.messages[index];
    final deliveredBy = List<String>.from(original.deliveredByUserIds);
    final readBy = List<String>.from(original.readByUserIds);
    var changed = false;

    if (event.kind == ChatStreamReceiptKind.delivered &&
        !deliveredBy.contains(event.userId)) {
      deliveredBy.add(event.userId);
      changed = true;
    }

    if (event.kind == ChatStreamReceiptKind.seen) {
      if (!deliveredBy.contains(event.userId)) {
        deliveredBy.add(event.userId);
        changed = true;
      }
      if (!readBy.contains(event.userId)) {
        readBy.add(event.userId);
        changed = true;
      }
    }

    if (!changed) return;

    final updated = original.copyWith(
      deliveredByUserIds: deliveredBy,
      readByUserIds: readBy,
      readByMe: original.readByMe || readBy.contains(_currentUserId()),
    );
    final next = List<ChatMessage>.from(state.messages);
    next[index] = updated;
    _setMessagesAndPersist(next);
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
    unawaited(_selfHealWorkflowViewsFromMessages(merged));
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
    _setMessagesAndPersist(List<ChatMessage>.from(next));
  }

  void updateMessageAt(int index, ChatMessage message) {
    if (index < 0 || index >= state.messages.length) return;
    final next = List<ChatMessage>.from(state.messages);
    next[index] = message;
    _setMessagesAndPersist(next);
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
      final readByUsers = List<String>.from(m.readByUserIds);
      if (!readByUsers.contains(_currentUserId())) {
        readByUsers.add(_currentUserId());
        next[i] = next[i].copyWith(readByUserIds: readByUsers);
      }
      changed = true;
    }
    if (!changed) return false;
    _setMessagesAndPersist(next);
    return true;
  }
}

chatpb.ConversationWorkflowView _mergeWorkflowViewForReplacement(
  chatpb.ConversationWorkflowView current,
  chatpb.ConversationWorkflowView incoming,
) {
  final merged = incoming.deepCopy();
  merged.conversationId = _preferNonEmpty(
    incoming.conversationId,
    current.conversationId,
  );
  merged.gigId = _preferNonEmpty(incoming.gigId, current.gigId);
  merged.quoteId = _preferNonEmpty(incoming.quoteId, current.quoteId);
  merged.viewerId = _preferNonEmpty(incoming.viewerId, current.viewerId);

  if (incoming.hasRibbonItem() || current.hasRibbonItem()) {
    merged.ribbonItem = _mergeWorkflowRibbonItem(
      current.hasRibbonItem() ? current.ribbonItem : null,
      incoming.hasRibbonItem() ? incoming.ribbonItem : null,
    );
  }
  if (incoming.hasDetailCard() || current.hasDetailCard()) {
    merged.detailCard = _mergeWorkflowCard(
      current.hasDetailCard() ? current.detailCard : null,
      incoming.hasDetailCard() ? incoming.detailCard : null,
    );
  }
  return merged;
}

gigpb.WorkflowRibbonItem _mergeWorkflowRibbonItem(
  gigpb.WorkflowRibbonItem? current,
  gigpb.WorkflowRibbonItem? incoming,
) {
  final merged = (incoming ?? current ?? gigpb.WorkflowRibbonItem()).deepCopy();
  if (current == null) return merged;

  merged.workflowInstanceId = _preferNonEmpty(
    incoming?.workflowInstanceId,
    current.workflowInstanceId,
  );
  merged.gigId = _preferNonEmpty(incoming?.gigId, current.gigId);
  merged.quoteId = _preferNonEmpty(incoming?.quoteId, current.quoteId);
  merged.conversationId = _preferNonEmpty(
    incoming?.conversationId,
    current.conversationId,
  );
  merged.title = _preferNonEmpty(incoming?.title, current.title);
  merged.description = _preferNonEmpty(
    incoming?.description,
    current.description,
  );
  merged.truncatedDescription = _preferNonEmpty(
    incoming?.truncatedDescription,
    current.truncatedDescription,
    current.description,
  );
  merged.stateLabel = _preferNonEmpty(incoming?.stateLabel, current.stateLabel);
  merged.currency = _preferNonEmpty(incoming?.currency, current.currency);
  merged.mediaUrl = _preferNonEmpty(incoming?.mediaUrl, current.mediaUrl);
  merged.contentId = _preferNonEmpty(incoming?.contentId, current.contentId);
  merged.locationName = _preferNonEmpty(
    incoming?.locationName,
    current.locationName,
  );
  if (merged.price.toInt() <= 0 && current.price.toInt() > 0) {
    merged.price = current.price;
  }
  if (merged.scheduledTime.toInt() <= 0 && current.scheduledTime.toInt() > 0) {
    merged.scheduledTime = current.scheduledTime;
  }
  return merged;
}

gigpb.WorkflowCard _mergeWorkflowCard(
  gigpb.WorkflowCard? current,
  gigpb.WorkflowCard? incoming,
) {
  final merged = (incoming ?? current ?? gigpb.WorkflowCard()).deepCopy();
  if (current == null) return merged;

  merged.workflowInstanceId = _preferNonEmpty(
    incoming?.workflowInstanceId,
    current.workflowInstanceId,
  );
  merged.gigId = _preferNonEmpty(incoming?.gigId, current.gigId);
  merged.quoteId = _preferNonEmpty(incoming?.quoteId, current.quoteId);
  merged.conversationId = _preferNonEmpty(
    incoming?.conversationId,
    current.conversationId,
  );
  merged.gigTitle = _preferNonEmpty(incoming?.gigTitle, current.gigTitle);
  merged.title = _preferNonEmpty(incoming?.title, current.title);
  merged.body = _preferNonEmpty(incoming?.body, current.body);
  merged.stateLabel = _preferNonEmpty(incoming?.stateLabel, current.stateLabel);
  merged.currency = _preferNonEmpty(incoming?.currency, current.currency);
  merged.mediaUrl = _preferNonEmpty(incoming?.mediaUrl, current.mediaUrl);
  merged.contentId = _preferNonEmpty(incoming?.contentId, current.contentId);
  if (merged.price.toInt() <= 0 && current.price.toInt() > 0) {
    merged.price = current.price;
  }
  return merged;
}

String _preferNonEmpty(
  String? first, [
  String? second,
  String? third,
  String? fourth,
]) {
  for (final candidate in [first, second, third, fourth]) {
    final trimmed = candidate?.trim() ?? '';
    if (trimmed.isNotEmpty) return trimmed;
  }
  return '';
}

final chatSessionNotifierProvider = NotifierProvider.autoDispose
    .family<ChatSessionNotifier, ChatSessionState, String>(
      ChatSessionNotifier.new,
    );
