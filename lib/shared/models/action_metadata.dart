import 'smart_message_payload.dart';

enum ActionUiState { none, pending, accepted, denied, completed }

class ActionMetadata {
  const ActionMetadata({
    required this.state,
    required this.clientActions,
    required this.availableActions,
    required this.primaryActionId,
    required this.secondaryActionId,
    required this.primaryActionLabel,
    required this.secondaryActionLabel,
  });

  final ActionUiState state;
  final List<SmartClientAction> clientActions;
  final List<String> availableActions;
  final String primaryActionId;
  final String secondaryActionId;
  final String primaryActionLabel;
  final String secondaryActionLabel;

  factory ActionMetadata.fromMap(Map<String, dynamic>? source) {
    final payload = SmartMessagePayloadV1.fromMap(source);
    final clientActions = payload.clientActions;
    final availableActions = clientActions
        .map((item) => item.key)
        .toList(growable: false);

    return ActionMetadata(
      state: _parseState(payload.interactionState),
      clientActions: clientActions,
      availableActions: availableActions,
      primaryActionId: clientActions.isNotEmpty ? clientActions.first.key : '',
      secondaryActionId: clientActions.length > 1 ? clientActions[1].key : '',
      primaryActionLabel: clientActions.isNotEmpty
          ? clientActions.first.label
          : '',
      secondaryActionLabel: clientActions.length > 1
          ? clientActions[1].label
          : '',
    );
  }

  factory ActionMetadata.fromNotificationData(Map<String, String> data) {
    final source = data.map((k, v) => MapEntry(k, v));
    return ActionMetadata.fromMap(source);
  }
}

ActionUiState _parseState(String raw) {
  switch (raw.trim().toLowerCase()) {
    case 'pending':
      return ActionUiState.pending;
    case 'accepted':
      return ActionUiState.accepted;
    case 'completed':
    case 'expired':
    case 'superseded':
      return ActionUiState.completed;
    case 'denied':
    case 'declined':
    case 'cancelled':
      return ActionUiState.denied;
    default:
      return ActionUiState.none;
  }
}
