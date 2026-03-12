import 'dart:async';

import 'app_media_cache_keys.dart';
import 'app_media_cache_manager.dart';

/// Prefetches a media URL into the app cache (fire-and-forget).
///
/// Use for warming the cache before the user opens a screen (e.g. next feed
/// item). CDN auth is handled transparently by [AuthenticatedFileService].
void prefetchMedia(String url) {
  if (url.isEmpty) return;
  final key = mediaCacheKey(url);
  unawaited(AppMediaCacheManager.instance.downloadFile(url, key: key));
}
