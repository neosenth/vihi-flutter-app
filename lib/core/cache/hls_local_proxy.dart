import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../network/media_cdn_config.dart';
import 'app_media_cache_manager.dart';

/// Validates that a URI is HTTPS and from an allowlisted media CDN host.
bool _isAllowedOriginUri(Uri uri) {
  if (!uri.hasScheme || !uri.hasAuthority) return false;
  if (uri.scheme.toLowerCase() != 'https') return false;
  final host = uri.host.toLowerCase();
  if (host.isEmpty) return false;
  return isAllowedMediaCdnHost(host);
}

/// Disk cache for HLS manifests and segments with LRU eviction.
class _HlsDiskCache {
  _HlsDiskCache(this._dirPath, this._maxSizeBytes);

  final String _dirPath;
  final int _maxSizeBytes;
  final Map<String, _CacheEntry> _index = {};
  int _totalSize = 0;
  static const String _indexFileName = '_index.json';

  Future<void> _loadIndex() async {
    final file = File('$_dirPath/$_indexFileName');
    if (!await file.exists()) return;
    try {
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      _index.clear();
      _totalSize = 0;
      for (final e in decoded.entries) {
        final key = e.key;
        final val = e.value;
        if (val is! Map<String, dynamic>) continue;
        final size = (val['s'] as num?)?.toInt() ?? 0;
        final at = (val['at'] as num?)?.toInt() ?? 0;
        _index[key] = _CacheEntry(size: size, lastAccessMs: at);
        _totalSize += size;
      }
    } catch (_) {
      _index.clear();
      _totalSize = 0;
    }
  }

  Future<void> _saveIndex() async {
    final map = <String, dynamic>{};
    for (final e in _index.entries) {
      map[e.key] = {'s': e.value.size, 'at': e.value.lastAccessMs};
    }
    final file = File('$_dirPath/$_indexFileName');
    await file.writeAsString(jsonEncode(map));
  }

  String _cacheKey(String originUrl) {
    final bytes = utf8.encode(originUrl);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<Uint8List?> get(String originUrl) async {
    final key = _cacheKey(originUrl);
    final file = File('$_dirPath/$key');
    if (!await file.exists()) return null;
    try {
      final data = await file.readAsBytes();
      // Update index for LRU if loaded; skip if index not yet loaded (cold start)
      final entry = _index[key];
      if (entry != null) {
        entry.lastAccessMs = DateTime.now().millisecondsSinceEpoch;
        unawaited(_saveIndex());
      }
      return Uint8List.fromList(data);
    } catch (_) {
      final oldEntry = _index.remove(key);
      if (oldEntry != null) {
        _totalSize -= oldEntry.size;
      }
      unawaited(_saveIndex());
      return null;
    }
  }

  Future<void> put(String originUrl, Uint8List data) async {
    await _loadIndex();
    final key = _cacheKey(originUrl);
    final oldEntry = _index[key];
    if (oldEntry != null) {
      _totalSize -= oldEntry.size;
    }
    final file = File('$_dirPath/$key');
    await file.writeAsBytes(data);
    final size = data.length;
    _index[key] = _CacheEntry(
      size: size,
      lastAccessMs: DateTime.now().millisecondsSinceEpoch,
    );
    _totalSize += size;
    await _evictIfNeeded();
    await _saveIndex();
  }

  Future<void> _evictIfNeeded() async {
    if (_totalSize <= _maxSizeBytes) return;
    final sorted = _index.entries.toList()
      ..sort((a, b) => a.value.lastAccessMs.compareTo(b.value.lastAccessMs));
    for (final e in sorted) {
      if (_totalSize <= _maxSizeBytes) break;
      final file = File('$_dirPath/${e.key}');
      if (await file.exists()) {
        await file.delete();
      }
      _totalSize -= e.value.size;
      _index.remove(e.key);
    }
  }

  bool has(String originUrl) {
    final key = _cacheKey(originUrl);
    return _index.containsKey(key) || File('$_dirPath/$key').existsSync();
  }

  Future<void> clear() async {
    final dir = Directory(_dirPath);
    if (!await dir.exists()) return;
    await for (final entity in dir.list()) {
      if (entity is File) {
        await entity.delete();
      }
    }
    _index.clear();
    _totalSize = 0;
    await _saveIndex();
  }
}

class _CacheEntry {
  _CacheEntry({required this.size, required this.lastAccessMs});

  final int size;
  int lastAccessMs;
}

/// If manifest was cached with old proxy URLs, extract origin URLs for re-rewrite.
String _normalizeCachedManifest(String body) {
  final lines = body.split('\n');
  final result = <String>[];
  final proxyPattern = RegExp(r'^http://127\.0\.0\.1:\d+/proxy\?url=(.+)$');
  for (final line in lines) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) {
      result.add(line);
      continue;
    }
    final m = proxyPattern.firstMatch(trimmed);
    if (m != null) {
      result.add(Uri.decodeComponent(m.group(1)!));
    } else {
      result.add(line);
    }
  }
  return result.join('\n');
}

/// Rewrites HLS manifest so segment/variant URLs point to the proxy.
String _rewriteManifest(String body, Uri manifestOrigin, String proxyBase) {
  final lines = body.split('\n');
  final result = <String>[];
  for (final line in lines) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) {
      result.add(line);
      continue;
    }
    if (trimmed.startsWith('#')) {
      result.add(line);
      continue;
    }
    final resolved = manifestOrigin.resolve(trimmed);
    if (!_isAllowedOriginUri(resolved)) {
      result.add(line);
      continue;
    }
    final proxyUrl =
        '$proxyBase?url=${Uri.encodeComponent(resolved.toString())}';
    result.add(proxyUrl);
  }
  return result.join('\n');
}

/// Custom HLS cache proxy. Runs a local HTTP server that caches manifests
/// and segments to disk, enabling instant playback and offline support.
class HlsLocalProxy {
  HlsLocalProxy._();

  static final HlsLocalProxy instance = HlsLocalProxy._();

  HttpServer? _server;
  _HlsDiskCache? _cache;
  String? _cacheDirPath;
  int? _port;
  HttpClient? _client;
  int _proxyUrlCount = 0;
  int _cachedUrlCount = 0;
  int _fallbackCount = 0;
  int _generation = 0;
  bool _acceptingRequests = true;
  Future<void>? _restartInFlight;

  static const int _maxCacheSizeBytes = 1024 * 1024 * 1024; // 1GB

  bool get isReady => _server != null && _port != null && _acceptingRequests;

  /// Starts the proxy server. Idempotent.
  Future<void> start() async {
    if (_server != null) return;
    try {
      final baseDir = await getApplicationSupportDirectory();
      final cacheDir = Directory('${baseDir.path}/hls_cache');
      if (!await cacheDir.exists()) {
        await cacheDir.create(recursive: true);
      }
      _cacheDirPath = cacheDir.path;
      _cache = _HlsDiskCache(cacheDir.path, _maxCacheSizeBytes);
      // Load index in background so app starts fast; get() serves from disk without index
      unawaited(_cache!._loadIndex());

      _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      _port = _server!.port;
      _client = HttpClient();
      _acceptingRequests = true;

      _server!.listen(_handleRequest);

      if (kDebugMode) {
        debugPrint(
          '[HlsLocalProxy] started on port $_port cache=${cacheDir.path}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[HlsLocalProxy] failed to start: $e');
      }
      _server = null;
      _port = null;
      _cache = null;
      _cacheDirPath = null;
      _client?.close();
      _client = null;
      _acceptingRequests = false;
    }
  }

  /// Stops the proxy server.
  Future<void> stop() async {
    _acceptingRequests = false;
    await _server?.close(force: true);
    _server = null;
    _port = null;
    _client?.close();
    _client = null;
  }

  /// Rebinds a fresh listening socket WITHOUT clearing the disk cache.
  ///
  /// iOS closes the proxy's loopback socket while the app is suspended, but the
  /// [HttpServer] object survives in memory — so [isReady] keeps returning true
  /// and every playback URL points at a now-dead port. Call this on foreground
  /// to revive the server. It binds a NEW port, so callers must re-resolve
  /// playback URLs (see [VideoPlayerPool.rebuildForResume]). Concurrent calls
  /// are coalesced into a single restart.
  Future<void> restart() {
    final inFlight = _restartInFlight;
    if (inFlight != null) return inFlight;
    final future = _doRestart();
    _restartInFlight = future;
    return future.whenComplete(() {
      if (identical(_restartInFlight, future)) {
        _restartInFlight = null;
      }
    });
  }

  Future<void> _doRestart() async {
    _generation++;
    await stop();
    await start();
  }

  /// Returns the proxy URL for the given origin URL, or null if not ready
  /// or origin is not allowlisted.
  String? getProxyUrl(String originUrl) {
    if (!isReady || _port == null) {
      _fallbackCount++;
      return null;
    }
    final parsed = Uri.tryParse(originUrl);
    if (parsed == null || !_isAllowedOriginUri(parsed)) {
      _fallbackCount++;
      return null;
    }
    _proxyUrlCount++;
    if (_cache != null && _cache!.has(originUrl)) {
      _cachedUrlCount++;
    }
    return 'http://127.0.0.1:$_port/proxy?url=${Uri.encodeComponent(originUrl)}';
  }

  /// Returns true if the origin URL is cached.
  bool isCached(String originUrl) {
    return _cache?.has(originUrl) ?? false;
  }

  /// Clears all cached data.
  Future<void> clear() async {
    await _clearDiskCache();
    if (kDebugMode) debugPrint('[HlsLocalProxy] cache cleared');
  }

  /// Clears the proxy cache, stops the proxy, and optionally restarts it.
  Future<void> reset({bool restart = true}) async {
    _generation++;
    await stop();
    await _clearDiskCache();
    _cache = null;
    if (restart) {
      await start();
    }
  }

  String debugStats() {
    return 'HlsLocalProxy(port=$_port, proxy=$_proxyUrlCount, cached=$_cachedUrlCount, fallback=$_fallbackCount, ready=$isReady)';
  }

  Future<void> _handleRequest(HttpRequest request) async {
    final requestGeneration = _generation;
    if (request.method != 'GET') {
      request.response.statusCode = 405;
      await request.response.close();
      return;
    }
    final uri = request.uri;
    if (uri.path != '/proxy' || !uri.queryParameters.containsKey('url')) {
      request.response.statusCode = 400;
      await request.response.close();
      return;
    }
    final encoded = uri.queryParameters['url']!;
    final originUrl = Uri.decodeComponent(encoded);
    final originUri = Uri.tryParse(originUrl);
    if (originUri == null || !_isAllowedOriginUri(originUri)) {
      request.response.statusCode = 403;
      await request.response.close();
      return;
    }

    final proxyBase = 'http://127.0.0.1:$_port/proxy';
    final cache = _cache;
    final client = _client;

    if (!_isCurrentRequest(requestGeneration) ||
        cache == null ||
        client == null) {
      request.response.statusCode = 503;
      await request.response.close();
      return;
    }

    try {
      final cached = await cache.get(originUrl);
      if (!_isCurrentRequest(requestGeneration)) {
        request.response.statusCode = 503;
        await request.response.close();
        return;
      }
      if (cached != null) {
        if (kDebugMode) {
          final short = originUrl.length > 60
              ? '${originUrl.substring(0, 50)}...${originUrl.substring(originUrl.length - 10)}'
              : originUrl;
          debugPrint(
            '[HlsLocalProxy] cache HIT $short (${cached.length} bytes)',
          );
        }
        final isM3u8 = originUrl.toLowerCase().contains('.m3u8');
        Uint8List toServe = cached;
        if (isM3u8) {
          // Always rewrite with current port. Cached manifest may have origin URLs
          // (new) or old proxy URLs (from before fix); normalize then rewrite.
          final body = utf8.decode(cached);
          final normalized = _normalizeCachedManifest(body);
          final rewritten = _rewriteManifest(normalized, originUri, proxyBase);
          toServe = Uint8List.fromList(utf8.encode(rewritten));
        }
        request.response.headers.contentType = ContentType(
          isM3u8 ? 'application' : 'video',
          isM3u8 ? 'vnd.apple.mpegurl' : 'MP2T',
        );
        request.response.contentLength = toServe.length;
        request.response.add(toServe);
        await request.response.close();
        return;
      }

      final req = await client.getUrl(originUri);
      if (!_isCurrentRequest(requestGeneration)) {
        request.response.statusCode = 503;
        await request.response.close();
        return;
      }
      if (isAllowedMediaCdnHost(originUri.host)) {
        final token = MediaTokenAccessor.currentToken;
        if (token != null && token.isNotEmpty) {
          req.headers.set('Cookie', 'vihi_media_token=$token');
        }
      }

      if (kDebugMode) {
        final short = originUrl.length > 60
            ? '${originUrl.substring(0, 50)}...${originUrl.substring(originUrl.length - 10)}'
            : originUrl;
        debugPrint('[HlsLocalProxy] cache MISS (fetching) $short');
      }
      final response = await req.close();
      if (!_isCurrentRequest(requestGeneration)) {
        request.response.statusCode = 503;
        await request.response.close();
        return;
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        request.response.statusCode = response.statusCode;
        await request.response.close();
        return;
      }

      final bytes = await response.toList();
      var data = Uint8List.fromList(bytes.expand((b) => b).toList());

      final isM3u8 = originUrl.toLowerCase().contains('.m3u8');
      // Store ORIGINAL manifest so cache survives app reopen (port changes each run).
      // Rewrite only when serving.
      await cache.put(originUrl, data);
      if (!_isCurrentRequest(requestGeneration)) {
        request.response.statusCode = 503;
        await request.response.close();
        return;
      }

      if (isM3u8) {
        final body = utf8.decode(data);
        data = Uint8List.fromList(
          utf8.encode(_rewriteManifest(body, originUri, proxyBase)),
        );
      }

      request.response.headers.contentType = ContentType(
        isM3u8 ? 'application' : 'video',
        isM3u8 ? 'vnd.apple.mpegurl' : 'MP2T',
      );
      request.response.contentLength = data.length;
      request.response.add(data);
      await request.response.close();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[HlsLocalProxy] request error: $e');
      }
      try {
        request.response.statusCode = 502;
        await request.response.close();
      } catch (_) {}
    }
  }

  bool _isCurrentRequest(int requestGeneration) {
    return _acceptingRequests &&
        requestGeneration == _generation &&
        _server != null &&
        _port != null &&
        _client != null;
  }

  Future<void> _clearDiskCache() async {
    final cache = _cache;
    if (cache != null) {
      await cache.clear();
      return;
    }
    final dirPath = _cacheDirPath;
    if (dirPath == null) return;
    final dir = Directory(dirPath);
    if (!await dir.exists()) return;
    await for (final entity in dir.list()) {
      if (entity is File) {
        await entity.delete();
      }
    }
  }
}
