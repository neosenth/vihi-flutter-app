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
