import 'dart:convert';

String buildApiCacheKey({
  required String namespace,
  required String userScope,
  Map<String, Object?>? args,
}) {
  final normalized = _normalizeObject(args ?? const <String, Object?>{});
  final encoded = base64Url.encode(utf8.encode(jsonEncode(normalized)));
  return 'v1|$namespace|$userScope|$encoded';
}

Object? _normalizeObject(Object? value) {
  if (value == null) return null;
  if (value is Map) {
    final entries =
        value.entries
            .map((e) => MapEntry(e.key.toString(), _normalizeObject(e.value)))
            .toList()
          ..sort((a, b) => a.key.compareTo(b.key));
    return <String, Object?>{for (final e in entries) e.key: e.value};
  }
  if (value is Iterable) {
    return value.map(_normalizeObject).toList(growable: false);
  }
  return value;
}
