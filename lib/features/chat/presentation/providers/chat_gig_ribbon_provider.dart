import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../gig/data/repositories/gig_repository.dart';

/// Fetches active gigs/quotes for a conversation (for the gig ribbon in chat).
/// Returns empty list when conversationId is null or empty.
/// One ribbon item per active workflow instance; deduplicated by backend.
final chatGigRibbonProvider = FutureProvider.autoDispose
    .family<List<gigv1.WorkflowRibbonItem>, String?>((
      ref,
      conversationId,
    ) async {
      if (conversationId == null || conversationId.trim().isEmpty) {
        return [];
      }
      final repo = ref.watch(gigRepositoryProvider);
      final result = await repo.listActiveGigsForConversation(conversationId);
      if (!result.isSuccess || result.data == null) {
        return [];
      }
      return result.data!.workflowItems;
    });
