/// App-wide media cache configuration.
///
/// Used by [AppMediaCacheManager] for images, thumbnails, and downloaded media
/// (chat, profile, discover, etc.). Limits and TTL apply to the single shared cache.
class AppMediaCacheConfig {
  AppMediaCacheConfig._();

  /// Cache key used for the app media cache directory and DB.
  static const String cacheKey = 'appMediaCache';

  /// Maximum number of cached files. LRU eviction when exceeded.
  static const int maxNrOfCacheObjects = 3000;

  /// How long cached files are considered fresh before revalidation.
  /// Keeps media available for offline use across sessions.
  static const Duration stalePeriod = Duration(days: 30);
}
