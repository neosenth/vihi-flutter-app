import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'app_media_cache_config.dart';

/// Returns the total size in bytes of the app media cache directory.
///
/// The cache lives in the app's temporary directory under [AppMediaCacheConfig.cacheKey].
/// Use for displaying "Cache size" in settings; may be 0 if the cache has been cleared.
Future<int> getAppMediaCacheSizeBytes() async {
  final base = await getTemporaryDirectory();
  final dir = Directory('${base.path}/${AppMediaCacheConfig.cacheKey}');
  if (!await dir.exists()) return 0;
  int total = 0;
  await for (final entity in dir.list(recursive: true)) {
    if (entity is File) {
      total += await entity.length();
    }
  }
  return total;
}
