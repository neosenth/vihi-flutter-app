import 'dart:convert';

enum ActionUiState { none, pending, accepted, denied, completed }

class ActionMetadata {
  const ActionMetadata({
    required this.state,
    required this.availableActions,
    required this.primaryActionId,
    required this.secondaryActionId,
    required this.primaryActionLabel,
    required this.secondaryActionLabel,
  });

  final ActionUiState state;
  final List<String> availableActions;
  final String primaryActionId;
  final String secondaryActionId;
  final String primaryActionLabel;
  final String secondaryActionLabel;

  factory ActionMetadata.fromMap(Map<String, dynamic>? source) {
    final data = source ?? const <String, dynamic>{};
    final state = _parseState(data['action_state']?.toString() ?? '');

    final primaryActionId = _normalizeActionId(
      data['primary_action_id']?.toString() ?? '',
    );
    final secondaryActionId = _normalizeActionId(
      data['secondary_action_id']?.toString() ?? '',
    );

    final availableActions = _parseAvailableActions(data['available_actions']);

    return ActionMetadata(
      state: state,
      availableActions: availableActions,
      primaryActionId: primaryActionId,
      secondaryActionId: secondaryActionId,
      primaryActionLabel: (data['primary_action_label']?.toString() ?? '')
          .trim(),
      secondaryActionLabel: (data['secondary_action_label']?.toString() ?? '')
          .trim(),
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
    case 'denied':
      return ActionUiState.denied;
    case 'completed':
      return ActionUiState.completed;
    default:
      return ActionUiState.none;
  }
}

String _normalizeActionId(String raw) => raw.trim().toUpperCase();

List<String> _parseAvailableActions(dynamic raw) {
  if (raw == null) return const <String>[];
  if (raw is List) {
    return raw
        .map((item) => _normalizeActionId(item.toString()))
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  final text = raw.toString().trim();
  if (text.isEmpty) return const <String>[];

  if (text.startsWith('[')) {
    try {
      final decoded = jsonDecode(text);
      if (decoded is List) {
        return decoded
            .map((item) => _normalizeActionId(item.toString()))
            .where((item) => item.isNotEmpty)
            .toList(growable: false);
      }
    } catch (_) {
      // Fall back to CSV parsing below.
    }
  }

  return text
      .replaceAll('[', '')
      .replaceAll(']', '')
      .split(',')
      .map(_normalizeActionId)
      .where((item) => item.isNotEmpty)
      .toList(growable: false);
}

Map<String, dynamic> parseSmartMessagePayload(String payload) {
  final raw = payload.trim();
  if (raw.isEmpty) return const <String, dynamic>{};
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) {
      return decoded.map((k, v) => MapEntry(k.toString(), v));
    }
  } catch (_) {
    return const <String, dynamic>{};
  }
  return const <String, dynamic>{};
}
