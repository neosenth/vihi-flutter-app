import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../network/media_cdn_config.dart';

/// Validates that a URI is HTTPS and from an allowlisted media CDN host.
bool isAllowedOriginUri(Uri uri) {
  if (!uri.hasScheme || !uri.hasAuthority) return false;
  if (uri.scheme.toLowerCase() != 'https') return false;
  final host = uri.host.toLowerCase();
  if (host.isEmpty) return false;
  return isAllowedMediaCdnHost(host);
}

/// HLS cache proxy. Runs its [HttpServer] and disk cache in a **background
/// isolate**, so all per-segment socket/file I/O happens off the root (UI)
/// isolate. The root keeps only a small mirror (port + ready + cached-origins)
/// so [getProxyUrl]/[isReady]/[isCached] stay synchronous.
///
/// path_provider needs platform channels (unavailable in a spawned isolate), so
/// the root resolves the cache directory and passes the path in; the worker uses
/// only dart:io. The media auth token is pushed across on every change.
class IsolateHlsProxy {
  IsolateHlsProxy._();
  static final IsolateHlsProxy instance = IsolateHlsProxy._();

  static const int _maxCacheSizeBytes = 1024 * 1024 * 1024; // 1GB

  Isolate? _isolate;
  ReceivePort? _fromWorker;
  SendPort? _toWorker;
  Future<void>? _spawnFuture;

  int? _port;
  bool _ready = false;
  String? _pendingToken;
  int _reqId = 0;
  final Map<int, Completer<void>> _pending = <int, Completer<void>>{};
  final Set<String> _cachedOrigins = <String>{};

  bool get isReady => _ready && _port != null;

  Future<void> _ensureSpawned() {
    final existing = _spawnFuture;
    if (existing != null) return existing;
    final future = _spawn();
    _spawnFuture = future;
    return future;
  }

  Future<void> _spawn() async {
    final String cacheDir;
    try {
      final baseDir = await getApplicationSupportDirectory();
      final dir = Directory('${baseDir.path}/hls_cache');
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      cacheDir = dir.path;
    } catch (e) {
      // No platform channels available (e.g. in unit tests) — leave the proxy
      // not-ready so callers fall back to the direct CDN URL.
      if (kDebugMode) debugPrint('[IsolateHlsProxy] spawn skipped: $e');
      return;
    }

    final fromWorker = ReceivePort();
    _fromWorker = fromWorker;
    final ready = Completer<void>();
    fromWorker.listen((dynamic message) {
      if (message is SendPort) {
        _toWorker = message;
        // Push the current token immediately so the first gated request is
        // authorized.
        message.send(<dynamic>['token', _pendingToken]);
        if (!ready.isCompleted) ready.complete();
        return;
      }
      _onWorkerMessage(message);
    });

    _isolate = await Isolate.spawn<List<dynamic>>(
      _hlsProxyWorkerMain,
      <dynamic>[fromWorker.sendPort, cacheDir, _maxCacheSizeBytes],
      debugName: 'hls-proxy',
    );
    await ready.future;
  }

  void _onWorkerMessage(dynamic message) {
    if (message is! List || message.isEmpty) return;
    switch (message[0]) {
      case 'ready':
        _port = message[1] as int;
        _ready = true;
        break;
      case 'notReady':
        _ready = false;
        _port = null;
        break;
      case 'cached':
        _cachedOrigins.add(message[1] as String);
        break;
      case 'ack':
        _pending.remove(message[1] as int)?.complete();
        break;
    }
  }

  Future<void> _send(String cmd, [Map<String, dynamic>? args]) async {
    await _ensureSpawned();
    final port = _toWorker;
    if (port == null) return;
    final id = _reqId++;
    final completer = Completer<void>();
    _pending[id] = completer;
    port.send(<dynamic>['cmd', cmd, id, args]);
    return completer.future;
  }

  Future<void> start() => _send('start');

  Future<void> stop() => _send('stop');

  Future<void> restart() => _send('restart');

  Future<void> reset({bool restart = true}) {
    _cachedOrigins.clear();
    return _send('reset', <String, dynamic>{'restart': restart});
  }

  Future<void> clear() {
    _cachedOrigins.clear();
    return _send('clear');
  }

  void setToken(String? token) {
    _pendingToken = token;
    _toWorker?.send(<dynamic>['token', token]);
  }

  String? getProxyUrl(String originUrl) {
    if (!isReady) return null;
    final parsed = Uri.tryParse(originUrl);
    if (parsed == null || !isAllowedOriginUri(parsed)) return null;
    return 'http://127.0.0.1:$_port/proxy?url=${Uri.encodeComponent(originUrl)}';
  }

  bool isCached(String originUrl) => _cachedOrigins.contains(originUrl);

  String debugStats() =>
      'IsolateHlsProxy(port=$_port, ready=$isReady, cached=${_cachedOrigins.length})';

  /// Tears the worker isolate down. Optional — the proxy normally lives for the
  /// whole app session; provided for completeness / teardown.
  void dispose() {
    _toWorker = null;
    _fromWorker?.close();
    _fromWorker = null;
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _ready = false;
    _port = null;
    _spawnFuture = null;
  }
}

// ---------------------------------------------------------------------------
// Worker isolate
// ---------------------------------------------------------------------------

void _hlsProxyWorkerMain(List<dynamic> init) {
  final toRoot = init[0] as SendPort;
  final cacheDir = init[1] as String;
  final maxBytes = init[2] as int;
  final worker = _ProxyWorker(toRoot, cacheDir, maxBytes);
  final commands = ReceivePort();
  toRoot.send(commands.sendPort);
  commands.listen(worker.handleMessage);
}

class _ProxyWorker {
  _ProxyWorker(this._toRoot, this._cacheDir, this._maxBytes);

  final SendPort _toRoot;
  final String _cacheDir;
  final int _maxBytes;

  HttpServer? _server;
  HttpClient? _client;
  _IsoDiskCache? _cache;
  int? _port;
  int _generation = 0;
  bool _accepting = false;
  String? _token;

  Future<void> handleMessage(dynamic message) async {
    if (message is! List || message.isEmpty) return;
    if (message[0] == 'token') {
      _token = message[1] as String?;
      return;
    }
    if (message[0] != 'cmd') return;
    final name = message[1] as String;
    final id = message[2] as int;
    final args = message[3] as Map?;
    try {
      switch (name) {
        case 'start':
          await _start();
          break;
        case 'stop':
          await _stop();
          break;
        case 'restart':
          _generation++;
          await _stop();
          await _start();
          break;
        case 'reset':
          _generation++;
          await _stop();
          await _clearDisk();
          _cache = null;
          if (args?['restart'] != false) {
            await _start();
          }
          break;
        case 'clear':
          await _clearDisk();
          break;
      }
    } catch (_) {
      // Best effort; ack regardless so the root future completes.
    }
    _toRoot.send(<dynamic>['ack', id]);
  }

  Future<void> _start() async {
    if (_server != null) return;
    try {
      _cache ??= _IsoDiskCache(_cacheDir, _maxBytes);
      unawaited(_cache!.loadIndex());
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      _server = server;
      _port = server.port;
      _client = HttpClient();
      _accepting = true;
      server.listen(
        _handleRequest,
        onError: (Object _, StackTrace _) => _onServerGone(server),
        onDone: () => _onServerGone(server),
        cancelOnError: false,
      );
      _toRoot.send(<dynamic>['ready', server.port]);
    } catch (_) {
      _server = null;
      _port = null;
      _client?.close();
      _client = null;
      _accepting = false;
      _toRoot.send(<dynamic>['notReady']);
    }
  }

  void _onServerGone(HttpServer server) {
    if (!identical(_server, server)) return;
    _accepting = false;
    _server = null;
    _port = null;
    _toRoot.send(<dynamic>['notReady']);
  }

  Future<void> _stop() async {
    _accepting = false;
    await _server?.close(force: true);
    _server = null;
    _port = null;
    _client?.close();
    _client = null;
    _toRoot.send(<dynamic>['notReady']);
  }

  Future<void> _clearDisk() async {
    final cache = _cache;
    if (cache != null) {
      await cache.clear();
      return;
    }
    final dir = Directory(_cacheDir);
    if (!await dir.exists()) return;
    await for (final entity in dir.list()) {
      if (entity is File) await entity.delete();
    }
  }

  bool _isCurrent(int generation) =>
      _accepting &&
      generation == _generation &&
      _server != null &&
      _port != null &&
      _client != null;

  Future<void> _handleRequest(HttpRequest request) async {
    final generation = _generation;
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
    final originUrl = Uri.decodeComponent(uri.queryParameters['url']!);
    final originUri = Uri.tryParse(originUrl);
    if (originUri == null || !isAllowedOriginUri(originUri)) {
      request.response.statusCode = 403;
      await request.response.close();
      return;
    }

    final proxyBase = 'http://127.0.0.1:$_port/proxy';
    final cache = _cache;
    final client = _client;
    if (!_isCurrent(generation) || cache == null || client == null) {
      request.response.statusCode = 503;
      await request.response.close();
      return;
    }

    try {
      final isM3u8 = originUrl.toLowerCase().contains('.m3u8');

      if (!isM3u8) {
        final hitFile = cache.hitFile(originUrl);
        if (hitFile != null) {
          if (!_isCurrent(generation)) {
            request.response.statusCode = 503;
            await request.response.close();
            return;
          }
          request.response.headers.contentType = ContentType('video', 'MP2T');
          try {
            request.response.contentLength = await hitFile.length();
            await hitFile.openRead().pipe(request.response);
          } catch (_) {
            try {
              await request.response.close();
            } catch (_) {}
          }
          return;
        }
      } else {
        final cached = await cache.get(originUrl);
        if (!_isCurrent(generation)) {
          request.response.statusCode = 503;
          await request.response.close();
          return;
        }
        if (cached != null) {
          final body = utf8.decode(cached);
          final rewritten =
              _rewriteManifest(_normalizeCachedManifest(body), originUri, proxyBase);
          final data = Uint8List.fromList(utf8.encode(rewritten));
          request.response.headers.contentType =
              ContentType('application', 'vnd.apple.mpegurl');
          request.response.contentLength = data.length;
          request.response.add(data);
          await request.response.close();
          return;
        }
      }

      final req = await client.getUrl(originUri);
      if (!_isCurrent(generation)) {
        request.response.statusCode = 503;
        await request.response.close();
        return;
      }
      if (isAllowedMediaCdnHost(originUri.host)) {
        final token = _token;
        if (token != null && token.isNotEmpty) {
          req.headers.set('Cookie', 'vihi_media_token=$token');
        }
      }
      final response = await req.close();
      if (!_isCurrent(generation)) {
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
      await cache.put(originUrl, data);
      _toRoot.send(<dynamic>['cached', originUrl]);
      if (!_isCurrent(generation)) {
        request.response.statusCode = 503;
        await request.response.close();
        return;
      }
      if (isM3u8) {
        data = Uint8List.fromList(
          utf8.encode(_rewriteManifest(utf8.decode(data), originUri, proxyBase)),
        );
      }
      request.response.headers.contentType = ContentType(
        isM3u8 ? 'application' : 'video',
        isM3u8 ? 'vnd.apple.mpegurl' : 'MP2T',
      );
      request.response.contentLength = data.length;
      request.response.add(data);
      await request.response.close();
    } catch (_) {
      try {
        request.response.statusCode = 502;
        await request.response.close();
      } catch (_) {}
    }
  }
}

// ---------------------------------------------------------------------------
// Disk cache (LRU) + manifest rewrite helpers — run inside the worker isolate.
// ---------------------------------------------------------------------------

class _IsoCacheEntry {
  _IsoCacheEntry({required this.size, required this.lastAccessMs});
  final int size;
  int lastAccessMs;
}

class _IsoDiskCache {
  _IsoDiskCache(this._dirPath, this._maxSizeBytes);

  final String _dirPath;
  final int _maxSizeBytes;
  final Map<String, _IsoCacheEntry> _index = <String, _IsoCacheEntry>{};
  int _totalSize = 0;
  static const String _indexFileName = '_index.json';
  // Monotonic counter stands in for wall-clock LRU ordering (Date.now is fine
  // in the app runtime, but a counter avoids any clock dependence).
  int _tick = 0;

  String _cacheKey(String originUrl) =>
      sha256.convert(utf8.encode(originUrl)).toString();

  Future<void> loadIndex() async {
    final file = File('$_dirPath/$_indexFileName');
    if (!await file.exists()) return;
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) return;
      _index.clear();
      _totalSize = 0;
      for (final e in decoded.entries) {
        final val = e.value;
        if (val is! Map<String, dynamic>) continue;
        final size = (val['s'] as num?)?.toInt() ?? 0;
        final at = (val['at'] as num?)?.toInt() ?? 0;
        _index[e.key] = _IsoCacheEntry(size: size, lastAccessMs: at);
        _totalSize += size;
        if (at > _tick) _tick = at;
      }
    } catch (_) {
      _index.clear();
      _totalSize = 0;
    }
  }

  Future<void> _saveIndex() async {
    final map = <String, dynamic>{};
    for (final e in _index.entries) {
      map[e.key] = <String, dynamic>{'s': e.value.size, 'at': e.value.lastAccessMs};
    }
    await File('$_dirPath/$_indexFileName').writeAsString(jsonEncode(map));
  }

  File? hitFile(String originUrl) {
    final key = _cacheKey(originUrl);
    final file = File('$_dirPath/$key');
    if (!file.existsSync()) return null;
    final entry = _index[key];
    if (entry != null) {
      entry.lastAccessMs = ++_tick;
      unawaited(_saveIndex());
    }
    return file;
  }

  Future<Uint8List?> get(String originUrl) async {
    final key = _cacheKey(originUrl);
    final file = File('$_dirPath/$key');
    if (!await file.exists()) return null;
    try {
      final data = await file.readAsBytes();
      final entry = _index[key];
      if (entry != null) {
        entry.lastAccessMs = ++_tick;
        unawaited(_saveIndex());
      }
      return data;
    } catch (_) {
      final old = _index.remove(key);
      if (old != null) _totalSize -= old.size;
      unawaited(_saveIndex());
      return null;
    }
  }

  Future<void> put(String originUrl, Uint8List data) async {
    final key = _cacheKey(originUrl);
    final old = _index[key];
    if (old != null) _totalSize -= old.size;
    await File('$_dirPath/$key').writeAsBytes(data);
    _index[key] = _IsoCacheEntry(size: data.length, lastAccessMs: ++_tick);
    _totalSize += data.length;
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
      if (await file.exists()) await file.delete();
      _totalSize -= e.value.size;
      _index.remove(e.key);
    }
  }

  Future<void> clear() async {
    final dir = Directory(_dirPath);
    if (await dir.exists()) {
      await for (final entity in dir.list()) {
        if (entity is File) await entity.delete();
      }
    }
    _index.clear();
    _totalSize = 0;
    await _saveIndex();
  }
}

String _normalizeCachedManifest(String body) {
  final proxyPattern = RegExp(r'^http://127\.0\.0\.1:\d+/proxy\?url=(.+)$');
  final result = <String>[];
  for (final line in body.split('\n')) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) {
      result.add(line);
      continue;
    }
    final m = proxyPattern.firstMatch(trimmed);
    result.add(m != null ? Uri.decodeComponent(m.group(1)!) : line);
  }
  return result.join('\n');
}

String _rewriteManifest(String body, Uri manifestOrigin, String proxyBase) {
  final result = <String>[];
  for (final line in body.split('\n')) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) {
      result.add(line);
      continue;
    }
    final resolved = manifestOrigin.resolve(trimmed);
    if (!isAllowedOriginUri(resolved)) {
      result.add(line);
      continue;
    }
    result.add('$proxyBase?url=${Uri.encodeComponent(resolved.toString())}');
  }
  return result.join('\n');
}
