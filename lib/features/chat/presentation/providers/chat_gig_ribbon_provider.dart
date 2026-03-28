import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;

import 'chat_session_notifier.dart';

final chatWorkflowProjectionsProvider = Provider.autoDispose
    .family<List<chatpb.ConversationWorkflowProjection>, String>((
      ref,
      sessionKey,
    ) {
      return ref
          .watch(chatSessionNotifierProvider(sessionKey))
          .workflowProjections;
    });

typedef ChatWorkflowProjectionLookup = ({
  String sessionKey,
  String workflowInstanceId,
});

final chatWorkflowProjectionProvider = Provider.autoDispose
    .family<
      chatpb.ConversationWorkflowProjection?,
      ChatWorkflowProjectionLookup
    >((ref, args) {
      final projections = ref.watch(
        chatWorkflowProjectionsProvider(args.sessionKey),
      );
      for (final projection in projections) {
        if (projection.workflowInstanceId == args.workflowInstanceId) {
          return projection;
        }
      }
      return null;
    });
