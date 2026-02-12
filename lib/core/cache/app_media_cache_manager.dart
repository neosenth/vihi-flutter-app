import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import 'app_media_cache_config.dart';

/// App-wide cache manager for all media (images, thumbnails, downloaded files).
///
/// Use this instead of [CacheManager] or feature-specific cache managers so that
/// limits and eviction are consistent. Callers should use [mediaCacheKey] from
/// [app_media_cache_keys.dart] for cache keys when fetching files.
///
/// Cleared on logout; optionally clearable from settings.
final class AppMediaCacheManager extends CacheManager {
  AppMediaCacheManager._()
      : super(
          Config(
            AppMediaCacheConfig.cacheKey,
            stalePeriod: AppMediaCacheConfig.stalePeriod,
            maxNrOfCacheObjects: AppMediaCacheConfig.maxNrOfCacheObjects,
          ),
        );

  static final AppMediaCacheManager instance = AppMediaCacheManager._();
}
