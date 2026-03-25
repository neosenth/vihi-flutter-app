import 'dart:convert';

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

class SmartClientAction {
  const SmartClientAction({
    required this.key,
    required this.label,
    required this.style,
  });

  final String key;
  final String label;
  final String style;

  factory SmartClientAction.fromMap(Map<String, dynamic> source) {
    final key = _normalizeActionKey(source['key']?.toString() ?? '');
    final label = (source['label']?.toString() ?? '').trim();
    final style = (source['style']?.toString() ?? 'secondary').trim();
    return SmartClientAction(
      key: key,
      label: label.isEmpty ? key : label,
      style: style.isEmpty ? 'secondary' : style,
    );
  }
}

class SmartMessageAttribute {
  const SmartMessageAttribute({required this.label, required this.value});

  final String label;
  final String value;

  factory SmartMessageAttribute.fromMap(Map<String, dynamic> source) {
    return SmartMessageAttribute(
      label: (source['label']?.toString() ?? '').trim(),
      value: (source['value']?.toString() ?? '').trim(),
    );
  }
}

class SmartMessagePayloadV1 {
  const SmartMessagePayloadV1({
    required this.schemaVersion,
    required this.uiTemplateId,
    required this.title,
    required this.body,
    required this.interactionState,
    required this.clientActions,
    required this.dataHooks,
    required this.attributes,
    required this.raw,
  });

  final String schemaVersion;
  final String uiTemplateId;
  final String title;
  final String body;
  final String interactionState;
  final List<SmartClientAction> clientActions;
  final Map<String, dynamic> dataHooks;
  final List<SmartMessageAttribute> attributes;
  final Map<String, dynamic> raw;

  factory SmartMessagePayloadV1.fromMap(Map<String, dynamic>? source) {
    final data = source ?? const <String, dynamic>{};
    final schemaVersion = (data['schema_version']?.toString() ?? '').trim();
    final uiTemplateId = (data['ui_template_id']?.toString() ?? '').trim();
    final title = (data['title']?.toString() ?? '').trim();
    final body = (data['body']?.toString() ?? data['message']?.toString() ?? '')
        .trim();
    final interactionState = (data['interaction_state']?.toString() ?? '')
        .trim()
        .toLowerCase();

    final hooks = _parseMap(data['data_hooks']);
    final attributes = _parseAttributes(data['attributes']);
    final clientActions = _parseClientActions(data['client_actions']);

    return SmartMessagePayloadV1(
      schemaVersion: schemaVersion,
      uiTemplateId: uiTemplateId,
      title: title,
      body: body,
      interactionState: interactionState,
      clientActions: clientActions,
      dataHooks: hooks,
      attributes: attributes,
      raw: Map<String, dynamic>.from(data),
    );
  }

  factory SmartMessagePayloadV1.fromJsonString(String payload) =>
      SmartMessagePayloadV1.fromMap(parseSmartMessagePayload(payload));
}

String _normalizeActionKey(String raw) => raw.trim().toUpperCase();

Map<String, dynamic> _parseMap(dynamic raw) {
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) {
    return raw.map((k, v) => MapEntry(k.toString(), v));
  }
  if (raw is String && raw.trim().startsWith('{')) {
    return parseSmartMessagePayload(raw);
  }
  return const <String, dynamic>{};
}

List<SmartMessageAttribute> _parseAttributes(dynamic raw) {
  if (raw is List) {
    return raw
        .whereType<Map>()
        .map(
          (item) => SmartMessageAttribute.fromMap(
            item.map((k, v) => MapEntry(k.toString(), v)),
          ),
        )
        .where((item) => item.label.isNotEmpty && item.value.isNotEmpty)
        .toList(growable: false);
  }
  if (raw is String && raw.trim().startsWith('[')) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return _parseAttributes(decoded);
      }
    } catch (_) {}
  }
  return const <SmartMessageAttribute>[];
}

List<SmartClientAction> _parseClientActions(dynamic raw) {
  if (raw is List) {
    return raw
        .map((item) {
          if (item is Map<String, dynamic>) {
            return SmartClientAction.fromMap(item);
          }
          if (item is Map) {
            return SmartClientAction.fromMap(
              item.map((k, v) => MapEntry(k.toString(), v)),
            );
          }
          final key = _normalizeActionKey(item.toString());
          if (key.isEmpty) return null;
          return SmartClientAction(key: key, label: key, style: 'secondary');
        })
        .whereType<SmartClientAction>()
        .toList(growable: false);
  }
  if (raw is String && raw.trim().startsWith('[')) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return _parseClientActions(decoded);
      }
    } catch (_) {}
  }
  return const <SmartClientAction>[];
}
