import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../domain/entities/chat_message.dart';

typedef ReviewAutoPromptCandidate = ({
  String gigId,
  String workflowKey,
  String workflowInstanceId,
});

ReviewAutoPromptCandidate? reviewAutoPromptCandidateForMessage({
  required ChatMessage message,
  required Iterable<chatpb.ConversationWorkflowView> workflowViews,
}) {
  if (message.isMe || message.type != MessageType.workflowEvent) {
    return null;
  }

  final workflowId = message.workflowInstanceId?.trim() ?? '';
  if (workflowId.isEmpty) {
    return null;
  }

  final snapshot = message.workflowCardSnapshot;
  chatpb.ConversationWorkflowView? matchingView;
  for (final view in workflowViews) {
    if (view.workflowInstanceId.trim() == workflowId) {
      matchingView = view;
      break;
    }
  }

  final snapshotCompleted =
      snapshot?.workflowState ==
      gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED;
  final snapshotHasReviewAction = _hasReviewAction(
    snapshot?.actions ?? const [],
  );

  final viewCompleted =
      (matchingView?.hasRibbonItem() == true &&
          matchingView!.ribbonItem.workflowState ==
              gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED) ||
      (matchingView?.hasDetailCard() == true &&
          matchingView!.detailCard.workflowState ==
              gigv1.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED);
  final viewHasReviewAction =
      (matchingView?.hasRibbonItem() == true &&
          _hasWorkflowRibbonReviewAction(matchingView!.ribbonItem)) ||
      (matchingView?.hasDetailCard() == true &&
          _hasReviewAction(matchingView!.detailCard.actions));

  if (!(snapshotCompleted && snapshotHasReviewAction) &&
      !(viewCompleted && viewHasReviewAction)) {
    return null;
  }

  final gigId = _preferNonEmpty(
    snapshot?.gigId,
    matchingView?.gigId,
    matchingView?.hasDetailCard() == true
        ? matchingView!.detailCard.gigId
        : null,
    matchingView?.hasRibbonItem() == true
        ? matchingView!.ribbonItem.gigId
        : null,
  );
  if (gigId.isEmpty) {
    return null;
  }

  final version = _preferPositiveInt(
    message.workflowVersion,
    snapshot?.version.toInt(),
    matchingView?.workflowVersion.toInt(),
    matchingView?.hasDetailCard() == true
        ? matchingView!.detailCard.version.toInt()
        : null,
    matchingView?.hasRibbonItem() == true
        ? matchingView!.ribbonItem.version.toInt()
        : null,
  );

  return (
    gigId: gigId,
    workflowInstanceId: workflowId,
    workflowKey: '$workflowId:$version',
  );
}

ReviewAutoPromptCandidate? reviewAutoPromptCandidateForUnreadMessages({
  required Iterable<ChatMessage> messages,
  required Iterable<chatpb.ConversationWorkflowView> workflowViews,
}) {
  final ordered = messages.toList(growable: false);
  for (var index = ordered.length - 1; index >= 0; index -= 1) {
    final message = ordered[index];
    if (message.readByMe) {
      continue;
    }
    final candidate = reviewAutoPromptCandidateForMessage(
      message: message,
      workflowViews: workflowViews,
    );
    if (candidate != null) {
      return candidate;
    }
  }
  return null;
}

bool _hasWorkflowRibbonReviewAction(gigv1.WorkflowRibbonItem item) {
  return (item.hasPrimaryAction() &&
          item.primaryAction.actionType ==
              gigv1
                  .GigWorkflowActionType
                  .GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW) ||
      _hasReviewAction(item.secondaryActions);
}

bool _hasReviewAction(Iterable<gigv1.WorkflowAction> actions) {
  for (final action in actions) {
    if (action.actionType ==
        gigv1.GigWorkflowActionType.GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW) {
      return true;
    }
  }
  return false;
}

String _preferNonEmpty([
  String? first,
  String? second,
  String? third,
  String? fourth,
]) {
  for (final value in [first, second, third, fourth]) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isNotEmpty) {
      return trimmed;
    }
  }
  return '';
}

int _preferPositiveInt([
  int? first,
  int? second,
  int? third,
  int? fourth,
  int? fifth,
]) {
  for (final value in [first, second, third, fourth, fifth]) {
    if (value != null && value > 0) {
      return value;
    }
  }
  return 0;
}
