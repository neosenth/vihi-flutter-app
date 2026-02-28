final RegExp _routeIdPattern = RegExp(r'^[A-Za-z0-9_-]{1,128}$');

/// Returns a normalized route ID when it is safe to embed in path segments.
/// Rejects empty or malformed values that may break routing.
String? sanitizeRouteId(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  if (!_routeIdPattern.hasMatch(trimmed)) return null;
  return trimmed;
}
