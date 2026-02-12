import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_media_cache_stats.dart';

/// Approximate size in bytes of the app media cache. Use in settings to show "Cache: X MB".
final appMediaCacheSizeProvider = FutureProvider<int>((ref) {
  return getAppMediaCacheSizeBytes();
});
