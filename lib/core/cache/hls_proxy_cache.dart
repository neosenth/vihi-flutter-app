import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_cache_server/video_cache_server.dart';

import 'app_media_cache_manager.dart';

/// Process-wide HLS proxy cache. Persists manifests/segments to disk.
class HlsProxyCache {
  HlsProxyCache._();
  static final HlsProxyCache instance = HlsProxyCache._();

  VideoCacheServer? _server;
  bool _started = false;
  int _proxyUrlCount = 0;
  int _cachedUrlCount = 0;
  int _fallbackCount = 0;

  bool get isReady => _started && _server != null;

  Future<void> ensureInitialized() async {
    if (_started) return;
    try {
      final baseDir = await getApplicationSupportDirectory();
      final cacheDir = Directory('${baseDir.path}/hls_proxy_cache');
      if (!cacheDir.existsSync()) {
        cacheDir.createSync(recursive: true);
      }
      _server = await VideoCacheServer(
        cacheDir: cacheDir.path,
        maxCacheSize: 1024 * 1024 * 1024, // 1GB
      ).start();
      _server!.requestHeaderInterceptor = (headers) {
        final token = MediaTokenAccessor.currentToken;
        if (token != null && token.isNotEmpty) {
          headers['Cookie'] = 'vihi_media_token=$token';
        }
      };
      _started = true;
      if (kDebugMode) {
        debugPrint('[HlsProxyCache] started at ${cacheDir.path}');
      }
    } catch (_) {
      // Fail open: app can still play direct HLS URL.
      _server = null;
      _started = false;
      if (kDebugMode) {
        debugPrint('[HlsProxyCache] failed to start, using direct HLS');
      }
    }
  }

  String? proxyUrl(String rawUrl) {
    if (!_started || _server == null) {
      _fallbackCount++;
      return null;
    }
    try {
      if (_server!.isCached(rawUrl)) {
        _cachedUrlCount++;
      }
      _proxyUrlCount++;
      return _server!.getProxyUrl(rawUrl);
    } catch (_) {
      _fallbackCount++;
      return null;
    }
  }

  Future<void> clear() async {
    try {
      await _server?.clear();
      if (kDebugMode) debugPrint('[HlsProxyCache] cleared cache');
    } catch (_) {
      // Best effort
    }
  }

  String debugStats() {
    return 'HlsProxyCache(proxy=$_proxyUrlCount, cached=$_cachedUrlCount, fallback=$_fallbackCount, ready=$isReady)';
  }
}
