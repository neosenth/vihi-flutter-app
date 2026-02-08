String addMediaTokenToCdnUrl(String url, String? token) {
  if (token == null || token.isEmpty) return url;
  final u = Uri.tryParse(url);
  if (u == null) return url;
  if (u.scheme != 'http' && u.scheme != 'https') return url;
  // Only attach token to our media CDN domain.
  if (u.host != 'media.vihi.neosenth.com') return url;
  final qp = Map<String, String>.from(u.queryParameters);
  qp['token'] = token;
  return u.replace(queryParameters: qp).toString();
}

/// Stable cache key for a CDN media URL.
///
/// Strips ephemeral auth params (e.g. `token`) so disk cache survives token rotation.
/// If parsing fails, falls back to the original string.
String stableMediaCacheKey(String url) {
  final u = Uri.tryParse(url);
  if (u == null) return url;
  if (u.scheme != 'http' && u.scheme != 'https') return url;
  if (u.host != 'media.vihi.neosenth.com') return url;

  final qp = Map<String, String>.from(u.queryParameters);
  qp.remove('token');
  return u.replace(queryParameters: qp).toString();
}

bool isMediaCdnUrl(String url) {
  final u = Uri.tryParse(url);
  if (u == null) return false;
  if (u.scheme != 'http' && u.scheme != 'https') return false;
  return u.host == 'media.vihi.neosenth.com';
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

