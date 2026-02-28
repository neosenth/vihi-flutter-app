import 'package:flutter/foundation.dart';

import 'hls_proxy_cache.dart';

/// Allowlisted hosts for HLS playback. Only URLs with these hosts are accepted.
const Set<String> _hlsAllowedHosts = {'media.vihi.neosenth.com'};

bool isAllowedHlsUri(Uri uri) {
  if (!uri.hasScheme || !uri.hasAuthority) return false;
  if (uri.scheme.toLowerCase() != 'https') return false;
  final host = uri.host.toLowerCase();
  if (host.isEmpty) return false;
  return _hlsAllowedHosts.contains(host);
}

Uri? parseAllowedHlsUri(String rawUrl) {
  if (rawUrl.isEmpty) return null;
  final parsed = Uri.tryParse(rawUrl);
  if (parsed == null) return null;
  return isAllowedHlsUri(parsed) ? parsed : null;
}

/// Resolves and validates an HLS playback URL for feed/profile players.
///
/// Returns the URL only if it is HTTPS and its host is in [_hlsAllowedHosts].
/// Returns null for invalid URLs so callers must check before passing to the player.
/// You can plug in an HLS cache proxy by returning the proxy URL when available
/// (still subject to validation). Call [clearHlsCache] on logout if the proxy holds state.
String? resolveHlsPlaybackUrl(String hlsUrl) {
  final u = parseAllowedHlsUri(hlsUrl);
  if (u == null) return null;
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
