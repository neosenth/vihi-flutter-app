/// Allowlisted hosts for HLS playback. Only URLs with these hosts are accepted.
const Set<String> _hlsAllowedHosts = {'media.vihi.neosenth.com'};

/// Resolves and validates an HLS playback URL for feed/profile players.
///
/// Returns the URL only if it is HTTPS and its host is in [_hlsAllowedHosts].
/// Returns null for invalid URLs so callers must check before passing to the player.
/// You can plug in an HLS cache proxy by returning the proxy URL when available
/// (still subject to validation). Call [clearHlsCache] on logout if the proxy holds state.
String? resolveHlsPlaybackUrl(String hlsUrl) {
  if (hlsUrl.isEmpty) return null;
  final u = Uri.tryParse(hlsUrl);
  if (u == null || !u.hasScheme || !u.hasAuthority) return null;
  if (u.scheme != 'https') return null;
  if (!_hlsAllowedHosts.contains(u.host.toLowerCase())) return null;
  return hlsUrl;
}

/// Clears any HLS proxy cache. Call on logout.
/// No-op when no proxy is used.
Future<void> clearHlsCache() async {
  // When integrating e.g. video_cache_server or a custom proxy, clear its cache here.
}
