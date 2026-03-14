import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/job/v1/job.pb.dart' as jobv1;

import '../../../job/data/repositories/job_repository.dart';

/// Fetches active jobs/bids for a conversation (for the job ribbon in chat).
/// Returns empty list when conversationId is null or empty.
/// One ribbon item per job; deduplicated by backend.
final chatJobRibbonProvider = FutureProvider.autoDispose
    .family<List<jobv1.ChatJobRibbonItem>, String?>((ref, conversationId) async {
  if (conversationId == null || conversationId.trim().isEmpty) {
    return [];
  }
  final repo = ref.watch(jobRepositoryProvider);
  final result = await repo.listActiveJobsForConversation(conversationId);
  if (!result.isSuccess || result.data == null) {
    return [];
  }
  return result.data!.items;
});
