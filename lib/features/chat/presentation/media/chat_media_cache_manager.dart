import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Dedicated cache manager for chat media (images + video thumbnails).
///
/// Key design: callers should provide a stable `cacheKey` that does NOT include
/// ephemeral auth query params (e.g. `token=`) so cached files survive token rotation.
class ChatMediaCacheManager extends CacheManager {
  static const String cacheKey = 'chatMediaCache';

  static final ChatMediaCacheManager instance = ChatMediaCacheManager._();

  ChatMediaCacheManager._()
      : super(
          Config(
            cacheKey,
            // Keep long enough for offline chat usage.
            stalePeriod: const Duration(days: 30),
            // Bound disk usage. CacheManager evicts least-recently-used entries.
            maxNrOfCacheObjects: 2000,
          ),
        );
}

