import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;

import 'chat_session_notifier.dart';

final chatWorkflowViewsProvider = Provider.autoDispose
    .family<List<chatpb.ConversationWorkflowView>, String>((ref, sessionKey) {
      return ref.watch(chatSessionNotifierProvider(sessionKey)).workflowViews;
    });

typedef ChatWorkflowViewLookup = ({
  String sessionKey,
  String workflowInstanceId,
});

final chatWorkflowViewProvider = Provider.autoDispose
    .family<chatpb.ConversationWorkflowView?, ChatWorkflowViewLookup>((
      ref,
      args,
    ) {
      final views = ref.watch(chatWorkflowViewsProvider(args.sessionKey));
      for (final view in views) {
        if (view.workflowInstanceId == args.workflowInstanceId) {
          return view;
        }
      }
      return null;
    });

final workflowActionLocksProvider = Provider.autoDispose
    .family<Set<String>, String>((ref, sessionKey) {
      return ref
          .watch(chatSessionNotifierProvider(sessionKey))
          .workflowActionLocks;
    });

typedef WorkflowActionLockLookup = ({
  String sessionKey,
  String workflowInstanceId,
});

final workflowActionLockedProvider = Provider.autoDispose
    .family<bool, WorkflowActionLockLookup>((ref, args) {
      final lockedWorkflowIds = ref.watch(
        workflowActionLocksProvider(args.sessionKey),
      );
      return lockedWorkflowIds.contains(args.workflowInstanceId);
    });
