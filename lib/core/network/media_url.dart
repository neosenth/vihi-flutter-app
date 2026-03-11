import 'media_cdn_config.dart';

@Deprecated(
  'Auth is now handled via Cookie in AuthenticatedFileService. '
  'Pass raw URLs to VihiImage / AppMediaCacheManager instead.',
)
String addMediaTokenToCdnUrl(String url, String? token) {
  if (token == null || token.isEmpty) return url;
  final u = Uri.tryParse(url);
  if (u == null) return url;
  if (u.scheme != 'http' && u.scheme != 'https') return url;
  // Only attach token to our media CDN domain.
  if (!isAllowedMediaCdnHost(u.host)) return url;
  final tokenParam = getMediaTokenQueryParam();
  if (tokenParam.isEmpty) return url;
  final qp = Map<String, String>.from(u.queryParameters);
  qp[tokenParam] = token;
  return u.replace(queryParameters: qp).toString();
}

/// Stable cache key for a CDN media URL.
///
/// Strips ephemeral auth params (e.g. configured media token query key)
/// so disk cache survives token rotation.
/// If parsing fails, falls back to the original string.
String stableMediaCacheKey(String url) {
  final u = Uri.tryParse(url);
  if (u == null) return url;
  if (u.scheme != 'http' && u.scheme != 'https') return url;
  if (!isAllowedMediaCdnHost(u.host)) return url;

  final tokenParam = getMediaTokenQueryParam();
  final qp = Map<String, String>.from(u.queryParameters);
  if (tokenParam.isNotEmpty) {
    qp.remove(tokenParam);
  }
  return u.replace(queryParameters: qp).toString();
}

bool isMediaCdnUrl(String url) {
  final u = Uri.tryParse(url);
  if (u == null) return false;
  if (u.scheme != 'http' && u.scheme != 'https') return false;
  return isAllowedMediaCdnHost(u.host);
}

bool looksLikeVideoUrl(String url) {
  final u = Uri.tryParse(url);
  final path = (u?.path ?? url).toLowerCase();
  return path.endsWith('.mp4') ||
      path.endsWith('.mov') ||
      path.endsWith('.m4v') ||
      path.endsWith('.webm') ||
      path.endsWith('.mkv') ||
      path.endsWith('.avi');
}
