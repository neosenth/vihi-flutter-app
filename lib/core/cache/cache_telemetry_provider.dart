import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'hls_preload_coordinator.dart';
import 'sqlite_api_cache_service.dart';

final cacheTelemetryProvider = Provider<Map<String, Map<String, int>>>((ref) {
  final apiCache = ref.watch(sqliteApiCacheServiceProvider);
  final hlsPreload = ref.watch(hlsPreloadCoordinatorProvider);
  return {
    'apiCache': apiCache.stats.toJson(),
    'hlsPreload': hlsPreload.stats.toJson(),
  };
});
