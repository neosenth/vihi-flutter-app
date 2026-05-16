import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:protobuf/protobuf.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart';

import '../../../../shared/providers/auth_state_provider.dart';
import '../../data/inbox_snapshot_cache.dart';
import '../../data/repositories/chat_repository.dart';
import '../../domain/chat_participant_helpers.dart';
import '../../domain/direct_conversation_dedupe.dart';
import '../../domain/inbox_unread_logic.dart';
import '../../domain/inbox_workflow_summary_logic.dart';
import 'in_app_chat_notification_provider.dart';
import '../../domain/chat_user_display.dart';

/// Last-message override from a stream event (no API refetch).
class LastMessageDelta {
  final String content;
  final int createdAt;

  const LastMessageDelta({required this.content, required this.createdAt});
}

/// Base data from API + stream-derived deltas (Approach B).
class InboxState {
  final InboxFilter filter;
  final List<Conversation>? baseConversations;
  final Map<String, int>? baseUnreadCounts;
  final Map<String, LastMessageDelta> lastMessageDeltas;
  final Map<String, int> unreadDeltas;

  /// Conversations discovered only via message stream (new user messaged us). Pruned when they appear in base after refresh.
  final Map<String, Conversation> streamDiscoveredConversations;

  /// True while a refresh is in progress (stale-while-revalidate); list stays visible.
  final bool isRefreshing;

  /// Cold-start: list items from disk (name, message, time, avatarUrl, conversationId, otherUserId, unreadCount).
  final List<Map<String, dynamic>>? restoredSnapshot;

  /// After successful mark-as-read in chat: show 0 unread until next successful refresh (server is source of truth).
  final Set<String> optimisticClearedUnreadIds;

  const InboxState({
    this.filter = InboxFilter.all,
    this.baseConversations,
    this.baseUnreadCounts,
    this.lastMessageDeltas = const {},
    this.unreadDeltas = const {},
    this.streamDiscoveredConversations = const {},
    this.isRefreshing = false,
    this.restoredSnapshot,
    this.optimisticClearedUnreadIds = const {},
  });

  InboxState copyWith({
    InboxFilter? filter,
    List<Conversation>? baseConversations,
    Map<String, int>? baseUnreadCounts,
    Map<String, LastMessageDelta>? lastMessageDeltas,
    Map<String, int>? unreadDeltas,
    Map<String, Conversation>? streamDiscoveredConversations,
    bool? isRefreshing,
    List<Map<String, dynamic>>? restoredSnapshot,
    Set<String>? optimisticClearedUnreadIds,
    bool clearRestoredSnapshot = false,
  }) {
    return InboxState(
      filter: filter ?? this.filter,
      baseConversations: baseConversations ?? this.baseConversations,
      baseUnreadCounts: baseUnreadCounts ?? this.baseUnreadCounts,
      lastMessageDeltas: lastMessageDeltas ?? this.lastMessageDeltas,
      unreadDeltas: unreadDeltas ?? this.unreadDeltas,
      streamDiscoveredConversations:
          streamDiscoveredConversations ?? this.streamDiscoveredConversations,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      restoredSnapshot: clearRestoredSnapshot
          ? null
          : (restoredSnapshot ?? this.restoredSnapshot),
      optimisticClearedUnreadIds:
          optimisticClearedUnreadIds ?? this.optimisticClearedUnreadIds,
    );
  }
}

/// Merged data for the inbox UI: sorted list + unread counts + overrides for last message.
/// When [restoredListItems] is non-null, use it directly (cold-start from disk).
class MergedInboxData {
  final InboxFilter filter;
  final List<Conversation> sortedConversations;
  final Map<String, int> unreadCounts;
  final Map<String, LastMessageDelta> lastMessageOverrides;
  final bool isRefreshing;

  /// When set, inbox screen uses this instead of building from sortedConversations.
  final List<Map<String, dynamic>>? restoredListItems;

  const MergedInboxData({
    required this.filter,
    required this.sortedConversations,
    required this.unreadCounts,
    required this.lastMessageOverrides,
    this.isRefreshing = false,
    this.restoredListItems,
  });
}

Map<String, int> mergedInboxUnreadCountsFromState({
  required InboxState state,
  required String currentUserId,
}) {
  if (state.restoredSnapshot != null && state.restoredSnapshot!.isNotEmpty) {
    final unreadCounts = <String, int>{};
    for (final item in state.restoredSnapshot!) {
      final cid = item['conversationId'] as String?;
      final count = item['unreadCount'];
      if (cid != null && count != null) {
        unreadCounts[cid] = count is int ? count : 0;
      }
    }
    return unreadCounts;
  }

  final base = state.baseConversations ?? [];
  final baseUnread = state.baseUnreadCounts ?? {};
  final unreadDeltas = state.unreadDeltas;
  final optimisticClear = state.optimisticClearedUnreadIds;
  final streamDiscovered = state.streamDiscoveredConversations;
  final baseIds = base.map((c) => c.id).toSet();
  final streamOnly = streamDiscovered.values
      .where((c) => !baseIds.contains(c.id))
      .toList();
  final combined = [...base, ...streamOnly];
  final deduped = dedupeDirectConversations(
    currentUserId: currentUserId,
    conversations: combined,
  );
  final canonicalIds = deduped.canonicalConversationIdByConversationId;

  final unreadCounts = <String, int>{};
  for (final c in base) {
    final canonicalId = canonicalIds[c.id] ?? c.id;
    unreadCounts[canonicalId] =
        (unreadCounts[canonicalId] ?? 0) +
        inboxMergedUnreadCount(
          conversationId: c.id,
          isStreamOnlyConversation: false,
          baseUnread: baseUnread[c.id] ?? 0,
          unreadDelta: unreadDeltas[c.id] ?? 0,
          optimisticClearedUnreadIds: optimisticClear,
        );
  }
  for (final c in streamOnly) {
    final canonicalId = canonicalIds[c.id] ?? c.id;
    unreadCounts[canonicalId] =
        (unreadCounts[canonicalId] ?? 0) +
        inboxMergedUnreadCount(
          conversationId: c.id,
          isStreamOnlyConversation: true,
          baseUnread: 0,
          unreadDelta: unreadDeltas[c.id] ?? 0,
          optimisticClearedUnreadIds: optimisticClear,
        );
  }
  return unreadCounts;
}

int mergedInboxTotalUnreadFromState({
  required InboxState state,
  required String currentUserId,
}) {
  final unreadCounts = mergedInboxUnreadCountsFromState(
    state: state,
    currentUserId: currentUserId,
  );
  return unreadCounts.values.fold<int>(0, (sum, count) => sum + count);
}

/// Max delta keys to keep so long-running sessions don't grow unbounded.
const int _kMaxDeltaKeys = 100;
const Duration _kWorkflowInboxRefreshDebounce = Duration(milliseconds: 350);

ConversationWorkflowSummary? _conversationWorkflowSummaryOrNull(
  Conversation conversation,
) {
  if (!conversation.hasWorkflowSummary()) {
    return null;
  }
  final summary = conversation.workflowSummary;
  if (summary.liveWorkflowCount <= 0) {
    return null;
  }
  return summary;
}

Conversation _conversationWithWorkflowSummary(
  Conversation conversation,
  ConversationWorkflowSummary? summary,
) {
  if (summary == null) {
    return conversation;
  }
  final clone = Conversation()..mergeFromMessage(conversation);
  clone.workflowSummary = summary.deepCopy();
  return clone;
}

Map<String, dynamic> _workflowSummarySnapshotFields(
  ConversationWorkflowSummary? summary,
) {
  if (summary == null || summary.liveWorkflowCount <= 0) {
    return const <String, dynamic>{};
  }
  return <String, dynamic>{
    'workflowLiveCount': summary.liveWorkflowCount,
    'workflowOngoingCount': summary.ongoingWorkflowCount,
    'workflowAttentionCount': summary.attentionWorkflowCount,
    'workflowTopState': summary.topWorkflowState.value,
    'workflowTopRequiresAttention': summary.topRequiresAttention,
    'workflowTopUpdatedAt': summary.topUpdatedAt.toInt(),
  };
}

/// Notifier that holds base inbox data (from API) and applies stream deltas in place
/// so the inbox updates without refetching on every message (Approach B).
class InboxStateNotifier extends AsyncNotifier<InboxState> {
  final List<String> _deltaKeyOrder = [];
  Timer? _workflowRefreshDebounce;

  String _currentUserId = '';
  int _generation = 0;

  bool _isCurrentSession(String userId, int generation) {
    return userId.isNotEmpty &&
        _currentUserId == userId &&
        _generation == generation;
  }

  @override
  Future<InboxState> build() async {
    ref.onDispose(() {
      _workflowRefreshDebounce?.cancel();
      _workflowRefreshDebounce = null;
    });
    ref.listen<AsyncValue<AuthState>>(authStateProvider, (previous, next) {
      final nextAuth = next.whenOrNull(data: (value) => value);
      if (nextAuth == null) return;

      final previousAuth = previous?.whenOrNull(data: (value) => value);
      var previousUserId = '';
      if (previousAuth != null &&
          previousAuth.status == AuthStatus.authenticated) {
        previousUserId = previousAuth.user?.id.trim() ?? '';
      }
      final nextUserId = nextAuth.status == AuthStatus.authenticated
          ? nextAuth.user?.id.trim() ?? ''
          : '';

      if (nextUserId.isEmpty) {
        reset();
        return;
      }

      if (previousUserId != nextUserId ||
          previousAuth == null ||
          previousAuth.status != AuthStatus.authenticated) {
        unawaited(_bootstrapForUser(nextUserId));
      }
    });

    state = const AsyncValue.data(InboxState());

    final initialAuth = await ref.read(authStateProvider.future);
    final initialUserId = initialAuth.status == AuthStatus.authenticated
        ? initialAuth.user?.id.trim() ?? ''
        : '';
    if (initialUserId.isEmpty) {
      return const InboxState();
    }

    await _bootstrapForUser(initialUserId);
    return state.whenOrNull(data: (v) => v) ?? const InboxState();
  }

  void reset() {
    _generation++;
    _deltaKeyOrder.clear();
    _workflowRefreshDebounce?.cancel();
    _workflowRefreshDebounce = null;
    _currentUserId = '';
    state = const AsyncValue.data(InboxState());
  }

  Future<void> _bootstrapForUser(String userId) async {
    final normalizedUserId = userId.trim();
    if (normalizedUserId.isEmpty) {
      reset();
      return;
    }

    final generation = ++_generation;
    _deltaKeyOrder.clear();
    _currentUserId = normalizedUserId;
    state = const AsyncValue.data(InboxState());

    final restored = await ref
        .read(inboxSnapshotCacheProvider)
        .get(viewerId: normalizedUserId);
    if (!_isCurrentSession(normalizedUserId, generation)) {
      return;
    }
    if (restored != null) {
      state = AsyncValue.data(InboxState(restoredSnapshot: restored.value));
    }

    await _loadBase(userId: normalizedUserId, generation: generation);
  }

  /// Loads base data from API. Does not set loading() so list stays visible (stale-while-revalidate).
  Future<void> _loadBase({String? userId, int? generation}) async {
    final normalizedUserId = (userId ?? _currentUserId).trim();
    final currentGeneration = generation ?? _generation;
    if (normalizedUserId.isEmpty) return;
    final requestedFilter =
        state.whenOrNull(data: (value) => value.filter) ?? InboxFilter.all;
    final request = conversationRequestForInboxFilter(requestedFilter);

    final repo = ref.read(chatRepositoryProvider);
    final results = await Future.wait<Object>([
      repo.getConversations(
        page: 1,
        pageSize: 50,
        unreadOnly: request.unreadOnly,
        scope: request.scope,
      ),
      repo.getUnreadCounts(),
    ]);
    if (!_isCurrentSession(normalizedUserId, currentGeneration)) {
      return;
    }
    if (_currentFilter != requestedFilter) {
      return;
    }
    final convResult = results[0] as ChatResult<GetConversationsResponse>;
    final unreadResult = results[1] as ChatResult<GetUnreadCountsResponse>;
    final current = state.whenOrNull(data: (value) => value);
    if (!convResult.isSuccess || convResult.data == null) {
      if (current != null &&
          ((current.restoredSnapshot?.isNotEmpty ?? false) ||
              (current.baseConversations?.isNotEmpty ?? false))) {
        state = AsyncValue.data(current.copyWith(isRefreshing: false));
      } else {
        state = AsyncValue.error(
          Exception(convResult.error ?? 'Failed to load conversations'),
          StackTrace.current,
        );
      }
      return;
    }
    final unreadCounts = unreadResult.isSuccess && unreadResult.data != null
        ? Map<String, int>.from(unreadResult.data!.unreadCounts)
        : <String, int>{};
    state = AsyncValue.data(
      InboxState(
        filter: requestedFilter,
        baseConversations: convResult.data!.conversations,
        baseUnreadCounts: unreadCounts,
        lastMessageDeltas: {},
        unreadDeltas: {},
        streamDiscoveredConversations: {},
        restoredSnapshot: null,
        optimisticClearedUnreadIds: const {},
      ),
    );
    if (_isCurrentSession(normalizedUserId, currentGeneration)) {
      _persistInbox(
        state.whenOrNull(data: (value) => value),
        userId: normalizedUserId,
      );
    }
  }

  /// Refreshes base data from API. Keeps current list visible (no loading() clear); sets isRefreshing for subtle indicator.
  Future<void> refresh() async {
    final normalizedUserId = _currentUserId.trim();
    if (normalizedUserId.isEmpty) {
      reset();
      return;
    }
    final currentGeneration = _generation;
    final current = state.whenOrNull(data: (v) => v);
    if (current == null) return;
    final request = conversationRequestForInboxFilter(current.filter);
    state = AsyncValue.data(current.copyWith(isRefreshing: true));
    final repo = ref.read(chatRepositoryProvider);
    final results = await Future.wait<Object>([
      repo.getConversations(
        page: 1,
        pageSize: 50,
        unreadOnly: request.unreadOnly,
        scope: request.scope,
      ),
      repo.getUnreadCounts(),
    ]);
    if (!_isCurrentSession(normalizedUserId, currentGeneration)) {
      return;
    }
    if (_currentFilter != current.filter) {
      return;
    }
    final convResult = results[0] as ChatResult<GetConversationsResponse>;
    final unreadResult = results[1] as ChatResult<GetUnreadCountsResponse>;
    if (!convResult.isSuccess || convResult.data == null) {
      state = AsyncValue.data(current.copyWith(isRefreshing: false));
      return;
    }
    final unreadCounts = unreadResult.isSuccess && unreadResult.data != null
        ? Map<String, int>.from(unreadResult.data!.unreadCounts)
        : <String, int>{};
    final baseIds = convResult.data!.conversations.map((c) => c.id).toSet();
    final prunedStream = Map<String, Conversation>.from(
      current.streamDiscoveredConversations,
    )..removeWhere((id, _) => baseIds.contains(id));
    state = AsyncValue.data(
      InboxState(
        filter: current.filter,
        baseConversations: convResult.data!.conversations,
        baseUnreadCounts: unreadCounts,
        lastMessageDeltas: current.lastMessageDeltas,
        unreadDeltas: const {},
        streamDiscoveredConversations: prunedStream,
        isRefreshing: false,
        optimisticClearedUnreadIds: const {},
      ),
    );
    if (_isCurrentSession(normalizedUserId, currentGeneration)) {
      _persistInbox(
        state.whenOrNull(data: (value) => value),
        userId: normalizedUserId,
      );
    }
  }

  Future<void> syncAfterForegroundGap() async {
    final normalizedUserId = _currentUserId.trim();
    if (normalizedUserId.isEmpty) {
      final auth = await ref.read(authStateProvider.future);
      final userId = auth.status == AuthStatus.authenticated
          ? auth.user?.id.trim() ?? ''
          : '';
      if (userId.isEmpty) {
        reset();
        return;
      }
      await _bootstrapForUser(userId);
      return;
    }
    if (state.whenOrNull(data: (value) => value) == null) {
      await _loadBase(userId: normalizedUserId, generation: _generation);
      return;
    }
    await refresh();
  }

  void _persistInbox(InboxState? s, {String? userId}) {
    final normalizedUserId = (userId ?? _currentUserId).trim();
    if (s == null ||
        s.filter != InboxFilter.all ||
        normalizedUserId.isEmpty ||
        s.baseConversations == null) {
      return;
    }
    final items = _stateToListItems(s);
    unawaited(
      ref
          .read(inboxSnapshotCacheProvider)
          .put(viewerId: normalizedUserId, items: items),
    );
  }

  List<Map<String, dynamic>> _stateToListItems(InboxState s) {
    final deduped = dedupeDirectConversations(
      currentUserId: _currentUserId,
      conversations: s.baseConversations!,
    );
    final base = deduped.conversations;
    final canonicalIds = deduped.canonicalConversationIdByConversationId;
    final baseUnread = s.baseUnreadCounts ?? {};
    final overrides = s.lastMessageDeltas;
    final unreadDeltas = s.unreadDeltas;
    final mergedOverrides = <String, LastMessageDelta>{};
    for (final entry in overrides.entries) {
      final canonicalId = canonicalIds[entry.key] ?? entry.key;
      final current = mergedOverrides[canonicalId];
      if (current == null || entry.value.createdAt > current.createdAt) {
        mergedOverrides[canonicalId] = entry.value;
      }
    }

    final mergedUnreadCounts = <String, int>{};
    final mergedWorkflowSummaries = <String, ConversationWorkflowSummary?>{};
    for (final conversation in s.baseConversations!) {
      final canonicalId = canonicalIds[conversation.id] ?? conversation.id;
      mergedUnreadCounts[canonicalId] =
          (mergedUnreadCounts[canonicalId] ?? 0) +
          inboxMergedUnreadCount(
            conversationId: conversation.id,
            isStreamOnlyConversation: false,
            baseUnread: baseUnread[conversation.id] ?? 0,
            unreadDelta: unreadDeltas[conversation.id] ?? 0,
            optimisticClearedUnreadIds: s.optimisticClearedUnreadIds,
          );
      mergedWorkflowSummaries[canonicalId] = mergeInboxWorkflowSummaries(
        mergedWorkflowSummaries[canonicalId],
        _conversationWorkflowSummaryOrNull(conversation),
      );
    }

    int lastCreatedAt(Conversation c) {
      final delta = mergedOverrides[c.id];
      if (delta != null) return delta.createdAt;
      return c.lastMessage.createdAt.toInt();
    }

    final canonicalBase = base
        .map(
          (conversation) => _conversationWithWorkflowSummary(
            conversation,
            mergedWorkflowSummaries[conversation.id],
          ),
        )
        .toList(growable: false);

    final sorted = List<Conversation>.from(canonicalBase)
      ..sort((a, b) => lastCreatedAt(b).compareTo(lastCreatedAt(a)));
    return sorted.map((c) {
      // Safe: returns null instead of crashing on empty or self-only lists.
      final other = otherParticipantForDirectChat(
        _currentUserId,
        c.participants,
      );
      final delta = mergedOverrides[c.id];
      final content = delta?.content ?? c.lastMessage.content;
      final ms = delta != null
          ? delta.createdAt
          : c.lastMessage.createdAt.toInt();
      final name = other != null
          ? chatUserDisplayNameFromParticipant(other)
          : '';
      final unread = mergedUnreadCounts[c.id] ?? 0;
      return <String, dynamic>{
        'name': name,
        'message': content,
        'time': _formatTime(ms),
        'avatarUrl': (other != null && other.avatarUrl.isNotEmpty)
            ? other.avatarUrl
            : '',
        'conversationId': c.id,
        'otherUserId': other?.userId ?? '',
        'unreadCount': unread,
        ..._workflowSummarySnapshotFields(
          _conversationWorkflowSummaryOrNull(c),
        ),
      };
    }).toList();
  }

  static String _formatTime(int ms) {
    if (ms == 0) return '';
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}hr';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${(diff.inDays / 7).floor()}w';
  }

  /// Applies a message_sent from the stream: update last message for the conversation
  /// and increment unread if we are the recipient. For unknown conversations,
  /// fetches the exact conversation by ID so the inbox doesn't attach the event to the wrong thread.
  /// Evicts oldest delta keys when over [_kMaxDeltaKeys] to avoid unbounded growth.
  void applyMessageSent({
    required String conversationId,
    required String content,
    required int createdAt,
    required bool isFromMe,
    String senderId = '',
  }) {
    if (_currentUserId.trim().isEmpty) return;
    final current = state.whenOrNull(data: (v) => v);
    if (current == null) return;

    final inBase =
        current.baseConversations?.any((c) => c.id == conversationId) ?? false;
    final inStream = current.streamDiscoveredConversations.containsKey(
      conversationId,
    );

    if (!inBase && !inStream && !isFromMe && senderId.isNotEmpty) {
      unawaited(
        _fetchAndAddStreamConversation(
          conversationId: conversationId,
          senderId: senderId,
          content: content,
          createdAt: createdAt,
        ),
      );
      return;
    }

    _applyDeltasOnly(
      current: current,
      conversationId: conversationId,
      content: content,
      createdAt: createdAt,
      isFromMe: isFromMe,
      suppressUnreadIncrement: _suppressUnreadIncrementForOpenChat(
        conversationId,
        senderId,
        isFromMe,
      ),
    );
  }

  Future<void> _fetchAndAddStreamConversation({
    required String conversationId,
    required String senderId,
    required String content,
    required int createdAt,
  }) async {
    final normalizedUserId = _currentUserId.trim();
    final currentGeneration = _generation;
    if (!_isCurrentSession(normalizedUserId, currentGeneration)) {
      return;
    }

    final repo = ref.read(chatRepositoryProvider);
    final result = await repo.getConversation(conversationId);
    if (!_isCurrentSession(normalizedUserId, currentGeneration)) {
      return;
    }

    final current = state.whenOrNull(data: (value) => value);
    if (current == null) return;
    final conv = result.data?.conversation;
    if (!result.isSuccess || conv == null) {
      _applyDeltasOnly(
        current: current,
        conversationId: conversationId,
        content: content,
        createdAt: createdAt,
        isFromMe: false,
        suppressUnreadIncrement: _suppressUnreadIncrementForOpenChat(
          conversationId,
          senderId,
          false,
        ),
      );
      return;
    }
    final newStream = Map<String, Conversation>.from(
      current.streamDiscoveredConversations,
    )..[conversationId] = conv;
    final next = current.copyWith(streamDiscoveredConversations: newStream);
    _applyDeltasOnly(
      current: next,
      conversationId: conversationId,
      content: content,
      createdAt: createdAt,
      isFromMe: false,
      suppressUnreadIncrement: _suppressUnreadIncrementForOpenChat(
        conversationId,
        senderId,
        false,
      ),
    );
  }

  /// Inbound unread should not tick up while the user is viewing that chat (inbox or profile entry).
  bool _suppressUnreadIncrementForOpenChat(
    String conversationId,
    String senderId,
    bool isFromMe,
  ) {
    final open = ref.read(currentOpenChatNotifierProvider);
    return shouldSuppressUnreadIncrementForOpenChat(
      conversationId: conversationId,
      senderId: senderId,
      isFromMe: isFromMe,
      openConversationId: open.conversationId,
      openOtherUserId: open.otherUserId,
    );
  }

  void _applyDeltasOnly({
    required InboxState current,
    required String conversationId,
    required String content,
    required int createdAt,
    required bool isFromMe,
    bool suppressUnreadIncrement = false,
  }) {
    final newDeltas =
        Map<String, LastMessageDelta>.from(current.lastMessageDeltas)
          ..[conversationId] = LastMessageDelta(
            content: content,
            createdAt: createdAt,
          );
    final newUnreadDeltas = Map<String, int>.from(current.unreadDeltas);
    var newOptimistic = current.optimisticClearedUnreadIds;
    if (!isFromMe && !suppressUnreadIncrement) {
      newUnreadDeltas[conversationId] =
          (newUnreadDeltas[conversationId] ?? 0) + 1;
      if (newOptimistic.contains(conversationId)) {
        newOptimistic = Set<String>.from(newOptimistic)..remove(conversationId);
      }
    }
    _deltaKeyOrder.remove(conversationId);
    _deltaKeyOrder.add(conversationId);
    while (_deltaKeyOrder.length > _kMaxDeltaKeys) {
      final evict = _deltaKeyOrder.removeAt(0);
      newDeltas.remove(evict);
      newUnreadDeltas.remove(evict);
    }
    state = AsyncValue.data(
      current.copyWith(
        lastMessageDeltas: newDeltas,
        unreadDeltas: newUnreadDeltas,
        optimisticClearedUnreadIds: newOptimistic,
      ),
    );
  }

  /// Returns display name for a conversation or sender (for in-app notification banner). Synchronous read of current state.
  String getDisplayNameForConversationOrSender(
    String conversationId,
    String senderId,
  ) {
    final s = state.whenOrNull(data: (v) => v);
    if (s == null) return 'New message';
    Conversation? conv = s.streamDiscoveredConversations[conversationId];
    if (conv == null && s.baseConversations != null) {
      for (final c in s.baseConversations!) {
        if (c.id == conversationId) {
          conv = c;
          break;
        }
      }
    }
    if (conv != null) {
      // Prefer exact sender match.
      for (final p in conv.participants) {
        if (p.userId == senderId) return chatUserDisplayNameFromParticipant(p);
      }
      // Fall back to the other participant (non-self).
      final other = otherParticipantForDirectChat(
        _currentUserId,
        conv.participants,
      );
      if (other != null) return chatUserDisplayNameFromParticipant(other);
    }
    // Search all base conversations for sender.
    for (final c in s.baseConversations ?? <Conversation>[]) {
      for (final p in c.participants) {
        if (p.userId == senderId) return chatUserDisplayNameFromParticipant(p);
      }
    }
    // Search stream-discovered conversations.
    for (final c in s.streamDiscoveredConversations.values) {
      for (final p in c.participants) {
        if (p.userId == senderId) return chatUserDisplayNameFromParticipant(p);
      }
    }
    return 'New message';
  }

  /// Call after a successful [ChatRepository.markAsRead] so inbox/badge match the chat screen.
  void reconcileUnreadAfterMarkRead(String conversationId) {
    final id = conversationId.trim();
    if (id.isEmpty) return;
    final current = state.whenOrNull(data: (v) => v);
    if (current == null) return;
    final newUnread = Map<String, int>.from(current.unreadDeltas)..remove(id);
    final optimistic = Set<String>.from(current.optimisticClearedUnreadIds)
      ..add(id);
    state = AsyncValue.data(
      current.copyWith(
        unreadDeltas: newUnread,
        optimisticClearedUnreadIds: optimistic,
      ),
    );
  }

  InboxFilter get _currentFilter =>
      state.whenOrNull(data: (value) => value.filter) ?? InboxFilter.all;

  Future<void> setFilter(InboxFilter filter) async {
    final current = state.whenOrNull(data: (value) => value);
    if (current == null || current.filter == filter) {
      return;
    }
    state = AsyncValue.data(
      current.copyWith(
        filter: filter,
        isRefreshing: true,
        clearRestoredSnapshot: true,
      ),
    );
    if (_currentUserId.trim().isEmpty) {
      return;
    }
    await refresh();
  }

  void scheduleRefreshFromWorkflowViewEvent() {
    if (_currentUserId.trim().isEmpty) {
      return;
    }
    _workflowRefreshDebounce?.cancel();
    _workflowRefreshDebounce = Timer(_kWorkflowInboxRefreshDebounce, () {
      _workflowRefreshDebounce = null;
      if (_currentUserId.trim().isEmpty) {
        return;
      }
      unawaited(refresh());
    });
  }
}

/// Kept without autoDispose so list survives navigation (instant UI when returning to inbox).
final inboxStateNotifierProvider =
    AsyncNotifierProvider<InboxStateNotifier, InboxState>(() {
      return InboxStateNotifier();
    });

/// Merged inbox data: base list sorted by last message time with stream overrides applied.
///
/// This is intentionally not auto-disposed. It is shared by the inbox route and
/// other surfaces that may be paused by Flutter's [TickerMode] during route
/// transitions; keeping it alive avoids Riverpod pause/resume churn while the
/// underlying [inboxStateNotifierProvider] already owns the durable state.
final inboxMergedProvider = Provider<AsyncValue<MergedInboxData>>((ref) {
  final asyncState = ref.watch(inboxStateNotifierProvider);
  return asyncState.when(
    data: (s) {
      if (s.restoredSnapshot != null && s.restoredSnapshot!.isNotEmpty) {
        final unreadCounts = mergedInboxUnreadCountsFromState(
          state: s,
          currentUserId: ref.read(authStateProvider).value?.user?.id ?? '',
        );
        return AsyncValue.data(
          MergedInboxData(
            filter: s.filter,
            sortedConversations: const [],
            unreadCounts: unreadCounts,
            lastMessageOverrides: const {},
            isRefreshing: false,
            restoredListItems: s.restoredSnapshot,
          ),
        );
      }
      final base = s.baseConversations ?? [];
      final baseUnread = s.baseUnreadCounts ?? {};
      final overrides = s.lastMessageDeltas;
      final unreadDeltas = s.unreadDeltas;
      final optimisticClear = s.optimisticClearedUnreadIds;
      final streamDiscovered = s.streamDiscoveredConversations;
      final baseIds = base.map((c) => c.id).toSet();
      final streamOnly = streamDiscovered.values
          .where((c) => !baseIds.contains(c.id))
          .toList();
      final combined = [...base, ...streamOnly];
      final deduped = dedupeDirectConversations(
        currentUserId: ref.read(authStateProvider).value?.user?.id ?? '',
        conversations: combined,
      );
      final canonicalIds = deduped.canonicalConversationIdByConversationId;
      final mergedWorkflowSummaries = <String, ConversationWorkflowSummary?>{};

      final unreadCounts = <String, int>{};
      for (final c in base) {
        final canonicalId = canonicalIds[c.id] ?? c.id;
        unreadCounts[canonicalId] =
            (unreadCounts[canonicalId] ?? 0) +
            inboxMergedUnreadCount(
              conversationId: c.id,
              isStreamOnlyConversation: false,
              baseUnread: baseUnread[c.id] ?? 0,
              unreadDelta: unreadDeltas[c.id] ?? 0,
              optimisticClearedUnreadIds: optimisticClear,
            );
        mergedWorkflowSummaries[canonicalId] = mergeInboxWorkflowSummaries(
          mergedWorkflowSummaries[canonicalId],
          _conversationWorkflowSummaryOrNull(c),
        );
      }
      for (final c in streamOnly) {
        final canonicalId = canonicalIds[c.id] ?? c.id;
        unreadCounts[canonicalId] =
            (unreadCounts[canonicalId] ?? 0) +
            inboxMergedUnreadCount(
              conversationId: c.id,
              isStreamOnlyConversation: true,
              baseUnread: 0,
              unreadDelta: unreadDeltas[c.id] ?? 0,
              optimisticClearedUnreadIds: optimisticClear,
            );
        mergedWorkflowSummaries[canonicalId] = mergeInboxWorkflowSummaries(
          mergedWorkflowSummaries[canonicalId],
          _conversationWorkflowSummaryOrNull(c),
        );
      }

      final mergedOverrides = <String, LastMessageDelta>{};
      for (final entry in overrides.entries) {
        final canonicalId = canonicalIds[entry.key] ?? entry.key;
        final existing = mergedOverrides[canonicalId];
        if (existing == null || entry.value.createdAt > existing.createdAt) {
          mergedOverrides[canonicalId] = entry.value;
        }
      }

      int lastCreatedAt(Conversation c) {
        final delta = mergedOverrides[c.id];
        if (delta != null) return delta.createdAt;
        final msg = c.lastMessage;
        return msg.createdAt.toInt();
      }

      final canonicalConversations = deduped.conversations
          .map(
            (conversation) => _conversationWithWorkflowSummary(
              conversation,
              mergedWorkflowSummaries[conversation.id],
            ),
          )
          .toList(growable: false);
      final sorted = List<Conversation>.from(canonicalConversations)
        ..sort((a, b) => lastCreatedAt(b).compareTo(lastCreatedAt(a)));
      final filtered = sorted
          .where(
            (conversation) => conversationMatchesInboxFilter(
              filter: s.filter,
              conversation: conversation,
              unreadCount: unreadCounts[conversation.id] ?? 0,
            ),
          )
          .toList(growable: false);
      return AsyncValue.data(
        MergedInboxData(
          filter: s.filter,
          sortedConversations: filtered,
          unreadCounts: unreadCounts,
          lastMessageOverrides: mergedOverrides,
          isRefreshing: s.isRefreshing,
        ),
      );
    },
    loading: () => const AsyncValue.data(
      MergedInboxData(
        filter: InboxFilter.all,
        sortedConversations: [],
        unreadCounts: {},
        lastMessageOverrides: {},
      ),
    ),
    error: (e, st) => AsyncValue.error(e, st),
  );
});
