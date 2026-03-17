import 'package:flutter/foundation.dart';

import '../network/media_cdn_config.dart';
import 'hls_proxy_cache.dart';

bool isAllowedHlsUri(Uri uri) {
  if (!uri.hasScheme || !uri.hasAuthority) return false;
  if (uri.scheme.toLowerCase() != 'https') return false;
  final host = uri.host.toLowerCase();
  if (host.isEmpty) return false;
  return isAllowedMediaCdnHost(host);
}

Uri? parseAllowedHlsUri(String rawUrl) {
  if (rawUrl.isEmpty) return null;
  final parsed = Uri.tryParse(rawUrl);
  if (parsed == null) return null;
  return isAllowedHlsUri(parsed) ? parsed : null;
}

/// Returns true if the URI is a local proxy URL (http, 127.0.0.1 or localhost).
bool isProxyUri(Uri uri) {
  if (!uri.hasScheme || !uri.hasAuthority) return false;
  if (uri.scheme.toLowerCase() != 'http') return false;
  final host = uri.host.toLowerCase();
  return host == '127.0.0.1' || host == 'localhost';
}

/// Returns a URI suitable for fetching a manifest (for preload).
/// Accepts both proxy URLs (http://127.0.0.1/...) and allowlisted CDN URLs.
Uri? parseManifestFetchUri(String resolvedUrl) {
  if (resolvedUrl.isEmpty) return null;
  final parsed = Uri.tryParse(resolvedUrl);
  if (parsed == null) return null;
  if (isProxyUri(parsed)) return parsed;
  return parseAllowedHlsUri(resolvedUrl);
}

/// When true, bypass the local proxy and use direct HTTPS URLs.
/// Set to false for production so HLS cache/proxy is used (faster repeat playback, offline segments).
bool get useDirectHlsUrl => false;

/// Resolves and validates an HLS playback URL for feed/profile players.
///
/// Returns the URL only if it is HTTPS and its host is allowlisted media CDN.
/// Returns null for invalid URLs so callers must check before passing to the player.
/// You can plug in an HLS cache proxy by returning the proxy URL when available
/// (still subject to validation). Call [clearHlsCache] on logout if the proxy holds state.
String? resolveHlsPlaybackUrl(String hlsUrl) {
  final u = parseAllowedHlsUri(hlsUrl);
  if (u == null) return null;
  if (useDirectHlsUrl) {
    return hlsUrl;
  }
  final proxied = HlsProxyCache.instance.proxyUrl(hlsUrl);
  if (kDebugMode && proxied == null) {
    debugPrint(
      '[HLSResolver] proxy unavailable, using direct URL host=${u.host}',
    );
  }
  return proxied ?? hlsUrl;
}

/// Clears any HLS proxy cache. Call on logout.
/// No-op when no proxy is used.
Future<void> clearHlsCache() async {
  await HlsProxyCache.instance.clear();
}
