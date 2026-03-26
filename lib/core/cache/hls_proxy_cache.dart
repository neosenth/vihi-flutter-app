import 'package:flutter/foundation.dart';

import 'hls_local_proxy.dart';

/// Process-wide HLS proxy cache. Persists manifests/segments to disk.
///
/// Delegates to [HlsLocalProxy] (custom implementation). Call [ensureInitialized]
/// at app startup. Call [clearHlsCache] on logout.
class HlsProxyCache {
  HlsProxyCache._();
  static final HlsProxyCache instance = HlsProxyCache._();

  bool get isReady => HlsLocalProxy.instance.isReady;

  Future<void> ensureInitialized() async {
    await HlsLocalProxy.instance.start();
  }

  String? proxyUrl(String rawUrl) {
    return HlsLocalProxy.instance.getProxyUrl(rawUrl);
  }

  /// Returns true if the origin URL is cached.
  bool isCached(String originUrl) {
    return HlsLocalProxy.instance.isCached(originUrl);
  }

  Future<void> clear() async {
    try {
      await HlsLocalProxy.instance.clear();
      if (kDebugMode) debugPrint('[HlsProxyCache] cleared cache');
    } catch (_) {
      // Best effort
    }
  }

  Future<void> reset({bool restart = true}) async {
    try {
      await HlsLocalProxy.instance.reset(restart: restart);
      if (kDebugMode) debugPrint('[HlsProxyCache] reset restart=$restart');
    } catch (_) {
      // Best effort
    }
  }

  String debugStats() {
    return HlsLocalProxy.instance.debugStats();
  }
}
