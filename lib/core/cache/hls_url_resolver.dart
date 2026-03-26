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

/// Resolves and validates an HLS playback URL for feed/profile players.
///
/// Returns a loopback proxy URL when the local HLS proxy is ready.
/// Returns null if the input is invalid or the proxy is not available yet.
/// Authenticated HLS playback must not fall back to direct CDN URLs.
String? resolveHlsPlaybackUrl(String hlsUrl) {
  final u = parseAllowedHlsUri(hlsUrl);
  if (u == null) return null;
  final proxied = HlsProxyCache.instance.proxyUrl(hlsUrl);
  if (kDebugMode && proxied == null) {
    debugPrint(
      '[HLSResolver] proxy unavailable, playback blocked host=${u.host}',
    );
  }
  return proxied;
}

/// Resets any HLS proxy cache and restarts the proxy if it is currently used.
/// No-op when no proxy is used.
Future<void> clearHlsCache({bool restart = true}) async {
  await HlsProxyCache.instance.reset(restart: restart);
}
