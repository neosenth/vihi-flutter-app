import 'package:flutter/foundation.dart';

import 'app_media_cache_manager.dart';
import 'hls_proxy_isolate.dart';

/// Process-wide HLS proxy cache. Persists manifests/segments to disk and serves
/// them to the video players from a background isolate (see [IsolateHlsProxy]),
/// keeping all segment I/O off the UI thread.
///
/// Call [ensureInitialized] at app startup. Call [clear] on logout.
class HlsProxyCache {
  HlsProxyCache._();
  static final HlsProxyCache instance = HlsProxyCache._();

  IsolateHlsProxy get _proxy => IsolateHlsProxy.instance;

  bool get isReady => _proxy.isReady;

  Future<void> ensureInitialized() async {
    // Keep the proxy isolate's token in sync with the root isolate.
    MediaTokenAccessor.onTokenChanged = _proxy.setToken;
    _proxy.setToken(MediaTokenAccessor.currentToken);
    await _proxy.start();
  }

  String? proxyUrl(String rawUrl) => _proxy.getProxyUrl(rawUrl);

  /// Returns true if the origin URL is cached.
  bool isCached(String originUrl) => _proxy.isCached(originUrl);

  Future<void> clear() async {
    try {
      await _proxy.clear();
      if (kDebugMode) debugPrint('[HlsProxyCache] cleared cache');
    } catch (_) {
      // Best effort
    }
  }

  Future<void> reset({bool restart = true}) async {
    try {
      await _proxy.reset(restart: restart);
      if (kDebugMode) debugPrint('[HlsProxyCache] reset restart=$restart');
    } catch (_) {
      // Best effort
    }
  }

  /// Rebinds the proxy's listening socket without clearing the disk cache.
  /// Used on iOS foreground, where the OS kills the socket during suspension.
  Future<void> restart() async {
    try {
      await _proxy.restart();
      if (kDebugMode) {
        debugPrint('[HlsProxyCache] restarted (disk cache preserved)');
      }
    } catch (_) {
      // Best effort
    }
  }

  String debugStats() => _proxy.debugStats();
}
