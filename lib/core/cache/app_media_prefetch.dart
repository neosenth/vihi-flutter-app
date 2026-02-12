import 'dart:async';

import '../network/media_url.dart';

import 'app_media_cache_keys.dart';
import 'app_media_cache_manager.dart';

/// Prefetches a media URL into the app cache (fire-and-forget).
///
/// Use for warming the cache before the user opens a screen (e.g. next feed
/// item). For CDN URLs, pass [token] so the download uses an authenticated URL;
/// the cache key remains stable (no token) so it survives token rotation.
void prefetchMedia(String url, {String? token}) {
  if (url.isEmpty) return;
  final resolved = isMediaCdnUrl(url) && token != null
      ? addMediaTokenToCdnUrl(url, token)
      : url;
  final key = mediaCacheKey(url);
  unawaited(
    AppMediaCacheManager.instance.downloadFile(resolved, key: key),
  );
}
