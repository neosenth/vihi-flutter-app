import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart';

import '../../data/repositories/chat_repository.dart';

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
