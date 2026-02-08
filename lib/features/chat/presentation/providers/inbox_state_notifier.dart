import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart';

import '../../data/repositories/chat_repository.dart';

/// Last-message override from a stream event (no API refetch).
class LastMessageDelta {
  final String content;
  final int createdAt;

  const LastMessageDelta({required this.content, required this.createdAt});
}

/// Base data from API + stream-derived deltas (Approach B).
class InboxState {
  final List<Conversation>? baseConversations;
  final Map<String, int>? baseUnreadCounts;
  final Map<String, LastMessageDelta> lastMessageDeltas;
  final Map<String, int> unreadDeltas;
  /// True while a refresh is in progress (stale-while-revalidate); list stays visible.
  final bool isRefreshing;

  const InboxState({
    this.baseConversations,
    this.baseUnreadCounts,
    this.lastMessageDeltas = const {},
    this.unreadDeltas = const {},
    this.isRefreshing = false,
  });

  InboxState copyWith({
    List<Conversation>? baseConversations,
    Map<String, int>? baseUnreadCounts,
    Map<String, LastMessageDelta>? lastMessageDeltas,
    Map<String, int>? unreadDeltas,
    bool? isRefreshing,
  }) {
    return InboxState(
      baseConversations: baseConversations ?? this.baseConversations,
      baseUnreadCounts: baseUnreadCounts ?? this.baseUnreadCounts,
      lastMessageDeltas: lastMessageDeltas ?? this.lastMessageDeltas,
      unreadDeltas: unreadDeltas ?? this.unreadDeltas,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }
}

/// Merged data for the inbox UI: sorted list + unread counts + overrides for last message.
class MergedInboxData {
  final List<Conversation> sortedConversations;
  final Map<String, int> unreadCounts;
  final Map<String, LastMessageDelta> lastMessageOverrides;
  final bool isRefreshing;

  const MergedInboxData({
    required this.sortedConversations,
    required this.unreadCounts,
    required this.lastMessageOverrides,
    this.isRefreshing = false,
  });
}

/// Notifier that holds base inbox data (from API) and applies stream deltas in place
/// so the inbox updates without refetching on every message (Approach B).
class InboxStateNotifier extends AsyncNotifier<InboxState> {
  @override
  Future<InboxState> build() async {
    // Show empty state immediately; load in background (no full-screen loader).
    state = const AsyncValue.data(InboxState());
    await _loadBase();
    return state.whenOrNull(data: (v) => v) ?? const InboxState();
  }

  /// Loads base data from API. Does not set loading() so list stays visible (stale-while-revalidate).
  Future<void> _loadBase() async {
    final repo = ref.read(chatRepositoryProvider);
    final convResult = await repo.getConversations(page: 1, pageSize: 50);
    final unreadResult = await repo.getUnreadCounts();
    if (!convResult.isSuccess || convResult.data == null) {
      state = AsyncValue.error(
        Exception(convResult.error ?? 'Failed to load conversations'),
        StackTrace.current,
      );
      return;
    }
    final unreadCounts = unreadResult.isSuccess && unreadResult.data != null
        ? Map<String, int>.from(unreadResult.data!.unreadCounts)
        : <String, int>{};
    state = AsyncValue.data(InboxState(
      baseConversations: convResult.data!.conversations,
      baseUnreadCounts: unreadCounts,
      lastMessageDeltas: {},
      unreadDeltas: {},
    ));
  }

  /// Refreshes base data from API. Keeps current list visible (no loading() clear); sets isRefreshing for subtle indicator.
  Future<void> refresh() async {
    final current = state.whenOrNull(data: (v) => v);
    if (current == null) return;
    state = AsyncValue.data(current.copyWith(isRefreshing: true));
    final repo = ref.read(chatRepositoryProvider);
    final convResult = await repo.getConversations(page: 1, pageSize: 50);
    final unreadResult = await repo.getUnreadCounts();
    if (!convResult.isSuccess || convResult.data == null) {
      state = AsyncValue.data(current.copyWith(isRefreshing: false));
      return;
    }
    final unreadCounts = unreadResult.isSuccess && unreadResult.data != null
        ? Map<String, int>.from(unreadResult.data!.unreadCounts)
        : <String, int>{};
    state = AsyncValue.data(InboxState(
      baseConversations: convResult.data!.conversations,
      baseUnreadCounts: unreadCounts,
      lastMessageDeltas: {},
      unreadDeltas: {},
      isRefreshing: false,
    ));
  }

  /// Applies a message_sent from the stream: update last message for the conversation
  /// and increment unread if we are the recipient. No API call.
  void applyMessageSent({
    required String conversationId,
    required String content,
    required int createdAt,
    required bool isFromMe,
  }) {
    final current = state.whenOrNull(data: (v) => v);
    if (current == null) return;
    final newDeltas = Map<String, LastMessageDelta>.from(current.lastMessageDeltas)
      ..[conversationId] = LastMessageDelta(content: content, createdAt: createdAt);
    final newUnreadDeltas = Map<String, int>.from(current.unreadDeltas);
    if (!isFromMe) {
      newUnreadDeltas[conversationId] = (newUnreadDeltas[conversationId] ?? 0) + 1;
    }
    state = AsyncValue.data(current.copyWith(
      lastMessageDeltas: newDeltas,
      unreadDeltas: newUnreadDeltas,
    ));
  }
}

/// Kept without autoDispose so list survives navigation (instant UI when returning to inbox).
final inboxStateNotifierProvider =
    AsyncNotifierProvider<InboxStateNotifier, InboxState>(() {
  return InboxStateNotifier();
});

/// Merged inbox data: base list sorted by last message time with stream overrides applied.
final inboxMergedProvider = Provider.autoDispose<AsyncValue<MergedInboxData>>((ref) {
  final asyncState = ref.watch(inboxStateNotifierProvider);
  return asyncState.when(
    data: (s) {
      final base = s.baseConversations ?? [];
      final baseUnread = s.baseUnreadCounts ?? {};
      final overrides = s.lastMessageDeltas;
      final unreadDeltas = s.unreadDeltas;
      final unreadCounts = <String, int>{};
      for (final c in base) {
        unreadCounts[c.id] = (baseUnread[c.id] ?? 0) + (unreadDeltas[c.id] ?? 0);
      }
      int lastCreatedAt(Conversation c) {
        final delta = overrides[c.id];
        if (delta != null) return delta.createdAt;
        final msg = c.lastMessage;
        return msg.createdAt.toInt();
      }
      final sorted = List<Conversation>.from(base)
        ..sort((a, b) => lastCreatedAt(b).compareTo(lastCreatedAt(a)));
      return AsyncValue.data(MergedInboxData(
        sortedConversations: sorted,
        unreadCounts: unreadCounts,
        lastMessageOverrides: overrides,
        isRefreshing: s.isRefreshing,
      ));
    },
    loading: () => const AsyncValue.data(MergedInboxData(
      sortedConversations: [],
      unreadCounts: {},
      lastMessageOverrides: {},
    )),
    error: (e, st) => AsyncValue.error(e, st),
  );
});
