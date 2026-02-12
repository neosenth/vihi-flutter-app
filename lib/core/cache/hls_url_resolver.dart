/// Resolves an HLS playback URL for feed/profile players.
///
/// By default returns the raw URL. You can plug in an HLS cache proxy (e.g. a
/// local server that caches segments) by changing this implementation so that
/// [resolveHlsPlaybackUrl] returns the proxy URL when available, and the raw
/// URL as fallback. Call [clearHlsCache] on logout if the proxy holds state.
String resolveHlsPlaybackUrl(String hlsUrl) {
  return hlsUrl;
}

/// Clears any HLS proxy cache. Call on logout.
/// No-op when no proxy is used.
Future<void> clearHlsCache() async {
  // When integrating e.g. video_cache_server or a custom proxy, clear its cache here.
}
