import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../network/network_recovery_notifier.dart';
import 'hls_url_resolver.dart';

enum HlsPreloadMode { manifestOnly, manifestAndSegment }

class HlsPreloadStats {
  const HlsPreloadStats({
    this.enqueued = 0,
    this.deduped = 0,
    this.skippedInvalid = 0,
    this.manifestFetchOk = 0,
    this.manifestFetchFail = 0,
    this.segmentFetchOk = 0,
    this.segmentFetchFail = 0,
  });

  final int enqueued;
  final int deduped;
  final int skippedInvalid;
  final int manifestFetchOk;
  final int manifestFetchFail;
  final int segmentFetchOk;
  final int segmentFetchFail;

  HlsPreloadStats copyWith({
    int? enqueued,
    int? deduped,
    int? skippedInvalid,
    int? manifestFetchOk,
    int? manifestFetchFail,
    int? segmentFetchOk,
    int? segmentFetchFail,
  }) {
    return HlsPreloadStats(
      enqueued: enqueued ?? this.enqueued,
      deduped: deduped ?? this.deduped,
      skippedInvalid: skippedInvalid ?? this.skippedInvalid,
      manifestFetchOk: manifestFetchOk ?? this.manifestFetchOk,
      manifestFetchFail: manifestFetchFail ?? this.manifestFetchFail,
      segmentFetchOk: segmentFetchOk ?? this.segmentFetchOk,
      segmentFetchFail: segmentFetchFail ?? this.segmentFetchFail,
    );
  }

  Map<String, int> toJson() {
    return {
      'enqueued': enqueued,
      'deduped': deduped,
      'skippedInvalid': skippedInvalid,
      'manifestFetchOk': manifestFetchOk,
      'manifestFetchFail': manifestFetchFail,
      'segmentFetchOk': segmentFetchOk,
      'segmentFetchFail': segmentFetchFail,
    };
  }
}

class HlsPreloadCoordinator {
  HlsPreloadCoordinator({
    http.Client? client,
    Connectivity? connectivity,
    Stream<void>? onConnectivityRestored,
    this.maxConcurrent = 2,
    this.maxQueue = 64,
    this.maxRecentKeys = 256,
    this.rededupeInterval = const Duration(minutes: 3),
  }) : _client = client ?? http.Client(),
       _connectivity = connectivity ?? Connectivity() {
    _connectivityRestoredSub = onConnectivityRestored?.listen((_) {
      unawaited(_drain());
    });
  }

  final http.Client _client;
  final Connectivity _connectivity;
  StreamSubscription<void>? _connectivityRestoredSub;
  final int maxConcurrent;
  final int maxQueue;
  final int maxRecentKeys;
  final Duration rededupeInterval;

  final List<_PreloadTask> _queue = <_PreloadTask>[];
  final Set<String> _inFlight = <String>{};
  final Map<String, DateTime> _lastEnqueuedAt = <String, DateTime>{};
  bool _draining = false;
  HlsPreloadStats _stats = const HlsPreloadStats();

  HlsPreloadStats get stats => _stats;

  Future<void> enqueueResolvedUrl(String rawHlsUrl) async {
    final mode = await _currentMode();
    _enqueue(rawHlsUrl, mode: mode);
    unawaited(_drain());
  }

  Future<void> enqueueManyResolvedUrls(Iterable<String> rawHlsUrls) async {
    final mode = await _currentMode();
    for (final rawUrl in rawHlsUrls) {
      _enqueue(rawUrl, mode: mode);
    }
    unawaited(_drain());
  }

  Future<void> dispose() async {
    await _connectivityRestoredSub?.cancel();
    _connectivityRestoredSub = null;
    _client.close();
  }

  Future<HlsPreloadMode> _currentMode() async {
    try {
      final result = await _connectivity.checkConnectivity();
      final usesWifi =
          result.contains(ConnectivityResult.wifi) ||
          result.contains(ConnectivityResult.ethernet);
      return usesWifi
          ? HlsPreloadMode.manifestAndSegment
          : HlsPreloadMode.manifestOnly;
    } catch (_) {
      return HlsPreloadMode.manifestOnly;
    }
  }

  void _enqueue(String rawUrl, {required HlsPreloadMode mode}) {
    if (rawUrl.isEmpty) return;
    final key = '$rawUrl|${mode.name}';
    final now = DateTime.now();
    final last = _lastEnqueuedAt[key];
    if (last != null && now.difference(last) < rededupeInterval) {
      _stats = _stats.copyWith(deduped: _stats.deduped + 1);
      return;
    }
    if (_inFlight.contains(key) || _queue.any((t) => t.key == key)) {
      _stats = _stats.copyWith(deduped: _stats.deduped + 1);
      return;
    }
    _lastEnqueuedAt[key] = now;
    if (_lastEnqueuedAt.length > maxRecentKeys) {
      final sortedKeys = _lastEnqueuedAt.entries.toList(growable: false)
        ..sort((a, b) => a.value.compareTo(b.value));
      final removeCount = _lastEnqueuedAt.length - maxRecentKeys;
      for (var i = 0; i < removeCount; i++) {
        _lastEnqueuedAt.remove(sortedKeys[i].key);
      }
    }
    _queue.add(_PreloadTask(rawHlsUrl: rawUrl, mode: mode, key: key));
    _stats = _stats.copyWith(enqueued: _stats.enqueued + 1);
    if (_queue.length > maxQueue) {
      _queue.removeAt(0);
    }
  }

  Future<void> _drain() async {
    if (_draining) return;
    _draining = true;
    try {
      while (_queue.isNotEmpty || _inFlight.isNotEmpty) {
        while (_inFlight.length < maxConcurrent && _queue.isNotEmpty) {
          final task = _queue.removeAt(0);
          _inFlight.add(task.key);
          unawaited(
            _execute(task).whenComplete(() {
              _inFlight.remove(task.key);
            }),
          );
        }
        if (_inFlight.isNotEmpty) {
          await Future<void>.delayed(const Duration(milliseconds: 120));
        }
      }
    } finally {
      _draining = false;
    }
  }

  Future<void> _execute(_PreloadTask task) async {
    try {
      final resolved = resolveHlsPlaybackUrl(task.rawHlsUrl);
      if (resolved == null || resolved.isEmpty) {
        _stats = _stats.copyWith(skippedInvalid: _stats.skippedInvalid + 1);
        return;
      }
      final manifestUri = parseManifestFetchUri(resolved);
      if (manifestUri == null) {
        _stats = _stats.copyWith(skippedInvalid: _stats.skippedInvalid + 1);
        return;
      }

      final manifestResponse = await _client
          .get(manifestUri)
          .timeout(const Duration(seconds: 5));
      if (manifestResponse.statusCode < 200 ||
          manifestResponse.statusCode >= 300) {
        _stats = _stats.copyWith(
          manifestFetchFail: _stats.manifestFetchFail + 1,
        );
        return;
      }
      _stats = _stats.copyWith(manifestFetchOk: _stats.manifestFetchOk + 1);
      if (task.mode == HlsPreloadMode.manifestOnly) return;

      final segmentUri = _firstSegmentUri(
        manifestResponse.body,
        baseUri: manifestUri,
      );
      if (segmentUri == null) return;
      final segRes = await _client
          .get(segmentUri)
          .timeout(const Duration(seconds: 5));
      if (segRes.statusCode >= 200 && segRes.statusCode < 300) {
        _stats = _stats.copyWith(segmentFetchOk: _stats.segmentFetchOk + 1);
      } else {
        _stats = _stats.copyWith(segmentFetchFail: _stats.segmentFetchFail + 1);
      }
    } catch (_) {
      _stats = _stats.copyWith(manifestFetchFail: _stats.manifestFetchFail + 1);
      // Best effort preloading.
    }
  }

  Uri? _firstSegmentUri(String manifest, {required Uri baseUri}) {
    final lines = manifest
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList(growable: false);
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (!line.startsWith('#EXT-X-STREAM-INF')) continue;
      if (i + 1 >= lines.length) break;
      final nested = lines[i + 1];
      if (nested.startsWith('#')) continue;
      return _resolveRelative(baseUri, nested);
    }
    for (final line in lines) {
      if (line.startsWith('#')) continue;
      return _resolveRelative(baseUri, line);
    }
    return null;
  }

  Uri? _resolveRelative(Uri base, String value) {
    final parsed = Uri.tryParse(value);
    if (parsed == null) return null;
    if (parsed.hasScheme) {
      if (isProxyUri(parsed)) return parsed;
      return isAllowedHlsUri(parsed) ? parsed : null;
    }
    final resolved = base.resolveUri(parsed);
    if (isProxyUri(resolved)) return resolved;
    return isAllowedHlsUri(resolved) ? resolved : null;
  }

  /// Remove queued tasks whose raw URL matches any in [urls].
  /// Does not cancel in-flight tasks (they're almost done anyway).
  void removeFromQueue(Set<String> urls) {
    _queue.removeWhere((task) => urls.contains(task.rawHlsUrl));
  }

  String debugStats() {
    return 'HlsPreloadCoordinator(queue=${_queue.length}, inFlight=${_inFlight.length}, stats=${_stats.toJson()})';
  }
}

class _PreloadTask {
  const _PreloadTask({
    required this.rawHlsUrl,
    required this.mode,
    required this.key,
  });

  final String rawHlsUrl;
  final HlsPreloadMode mode;
  final String key;
}

final hlsPreloadCoordinatorProvider = Provider<HlsPreloadCoordinator>((ref) {
  final networkRecovery = ref.watch(networkRecoveryServiceProvider);
  final coordinator = HlsPreloadCoordinator(
    onConnectivityRestored: networkRecovery.onConnectivityRestored,
  );
  ref.onDispose(() {
    unawaited(coordinator.dispose());
  });
  return coordinator;
});
