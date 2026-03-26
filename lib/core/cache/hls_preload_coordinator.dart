import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../network/network_recovery_notifier.dart';
import '../services/telemetry_service.dart';
import 'hls_url_resolver.dart';

enum HlsPreloadMode { manifestOnly, manifestAndSegment }

class HlsPreloadStats {
  const HlsPreloadStats({
    this.enqueued = 0,
    this.deduped = 0,
    this.skippedInvalid = 0,
    this.resolveOk = 0,
    this.resolveFail = 0,
    this.masterManifestFetchOk = 0,
    this.masterManifestFetchFail = 0,
    this.variantManifestFetchOk = 0,
    this.variantManifestFetchFail = 0,
    this.startupSegmentFetchOk = 0,
    this.startupSegmentFetchFail = 0,
    this.secondSegmentFetchOk = 0,
    this.secondSegmentFetchFail = 0,
    this.manifestFetchOk = 0,
    this.manifestFetchFail = 0,
    this.segmentFetchOk = 0,
    this.segmentFetchFail = 0,
  });

  final int enqueued;
  final int deduped;
  final int skippedInvalid;
  final int resolveOk;
  final int resolveFail;
  final int masterManifestFetchOk;
  final int masterManifestFetchFail;
  final int variantManifestFetchOk;
  final int variantManifestFetchFail;
  final int startupSegmentFetchOk;
  final int startupSegmentFetchFail;
  final int secondSegmentFetchOk;
  final int secondSegmentFetchFail;
  final int manifestFetchOk;
  final int manifestFetchFail;
  final int segmentFetchOk;
  final int segmentFetchFail;

  HlsPreloadStats copyWith({
    int? enqueued,
    int? deduped,
    int? skippedInvalid,
    int? resolveOk,
    int? resolveFail,
    int? masterManifestFetchOk,
    int? masterManifestFetchFail,
    int? variantManifestFetchOk,
    int? variantManifestFetchFail,
    int? startupSegmentFetchOk,
    int? startupSegmentFetchFail,
    int? secondSegmentFetchOk,
    int? secondSegmentFetchFail,
    int? manifestFetchOk,
    int? manifestFetchFail,
    int? segmentFetchOk,
    int? segmentFetchFail,
  }) {
    return HlsPreloadStats(
      enqueued: enqueued ?? this.enqueued,
      deduped: deduped ?? this.deduped,
      skippedInvalid: skippedInvalid ?? this.skippedInvalid,
      resolveOk: resolveOk ?? this.resolveOk,
      resolveFail: resolveFail ?? this.resolveFail,
      masterManifestFetchOk:
          masterManifestFetchOk ?? this.masterManifestFetchOk,
      masterManifestFetchFail:
          masterManifestFetchFail ?? this.masterManifestFetchFail,
      variantManifestFetchOk:
          variantManifestFetchOk ?? this.variantManifestFetchOk,
      variantManifestFetchFail:
          variantManifestFetchFail ?? this.variantManifestFetchFail,
      startupSegmentFetchOk:
          startupSegmentFetchOk ?? this.startupSegmentFetchOk,
      startupSegmentFetchFail:
          startupSegmentFetchFail ?? this.startupSegmentFetchFail,
      secondSegmentFetchOk: secondSegmentFetchOk ?? this.secondSegmentFetchOk,
      secondSegmentFetchFail:
          secondSegmentFetchFail ?? this.secondSegmentFetchFail,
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
      'resolveOk': resolveOk,
      'resolveFail': resolveFail,
      'masterManifestFetchOk': masterManifestFetchOk,
      'masterManifestFetchFail': masterManifestFetchFail,
      'variantManifestFetchOk': variantManifestFetchOk,
      'variantManifestFetchFail': variantManifestFetchFail,
      'startupSegmentFetchOk': startupSegmentFetchOk,
      'startupSegmentFetchFail': startupSegmentFetchFail,
      'secondSegmentFetchOk': secondSegmentFetchOk,
      'secondSegmentFetchFail': secondSegmentFetchFail,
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
    this.maxConcurrent = 4,
    this.maxQueue = 64,
    this.maxRecentKeys = 256,
    this.rededupeInterval = const Duration(minutes: 3),
    String? Function(String rawHlsUrl)? resolvePlaybackUrl,
    Future<bool> Function()? isUnmeteredNetworkOverride,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _connectivity = connectivity ?? Connectivity(),
       _resolvePlaybackUrl = resolvePlaybackUrl ?? resolveHlsPlaybackUrl,
       _isUnmeteredNetworkOverride = isUnmeteredNetworkOverride {
    _connectivityRestoredSub = onConnectivityRestored?.listen((_) {
      unawaited(_drain(generation: _generation));
    });
  }

  http.Client _client;
  final bool _ownsClient;
  final Connectivity _connectivity;
  final String? Function(String rawHlsUrl) _resolvePlaybackUrl;
  final Future<bool> Function()? _isUnmeteredNetworkOverride;
  StreamSubscription<void>? _connectivityRestoredSub;
  final int maxConcurrent;
  final int maxQueue;
  final int maxRecentKeys;
  final Duration rededupeInterval;

  final List<_PreloadTask> _queue = <_PreloadTask>[];
  final Set<String> _inFlight = <String>{};
  final Map<String, DateTime> _lastEnqueuedAt = <String, DateTime>{};
  bool _draining = false;
  int _generation = 0;
  HlsPreloadStats _stats = const HlsPreloadStats();

  HlsPreloadStats get stats => _stats;

  Future<bool> isUnmeteredNetwork() async {
    return _isUnmeteredNetwork();
  }

  Future<void> enqueueCurrentVideo(
    String rawHlsUrl, {
    required bool unmetered,
  }) async {
    final generation = _generation;
    _enqueue(
      rawHlsUrl,
      task: _PreloadTask(
        rawHlsUrl: rawHlsUrl,
        taskKind: 'current',
        includeFirstSegment: true,
        includeSecondSegment: unmetered,
      ),
    );
    unawaited(_drain(generation: generation));
  }

  Future<void> enqueueNeighborVideo(
    String rawHlsUrl, {
    required bool unmetered,
  }) async {
    final generation = _generation;
    _enqueue(
      rawHlsUrl,
      task: _PreloadTask(
        rawHlsUrl: rawHlsUrl,
        taskKind: 'neighbor',
        includeFirstSegment: unmetered,
        includeSecondSegment: false,
      ),
    );
    unawaited(_drain(generation: generation));
  }

  Future<void> enqueueManyCurrentVideos(
    Iterable<String> rawHlsUrls, {
    required bool unmetered,
  }) async {
    final generation = _generation;
    for (final rawUrl in rawHlsUrls) {
      _enqueue(
        rawUrl,
        task: _PreloadTask(
          rawHlsUrl: rawUrl,
          taskKind: 'current',
          includeFirstSegment: true,
          includeSecondSegment: unmetered,
        ),
      );
    }
    unawaited(_drain(generation: generation));
  }

  Future<void> enqueueManyNeighborVideos(
    Iterable<String> rawHlsUrls, {
    required bool unmetered,
  }) async {
    final generation = _generation;
    for (final rawUrl in rawHlsUrls) {
      _enqueue(
        rawUrl,
        task: _PreloadTask(
          rawHlsUrl: rawUrl,
          taskKind: 'neighbor',
          includeFirstSegment: unmetered,
          includeSecondSegment: false,
        ),
      );
    }
    unawaited(_drain(generation: generation));
  }

  Future<void> enqueueResolvedUrl(String rawHlsUrl) async {
    await enqueueCurrentVideo(
      rawHlsUrl,
      unmetered: await _isUnmeteredNetwork(),
    );
  }

  Future<void> enqueueResolvedUrlWithMode(
    String rawHlsUrl, {
    HlsPreloadMode? mode,
  }) async {
    final unmetered = await _isUnmeteredNetwork();
    if ((mode ?? HlsPreloadMode.manifestAndSegment) ==
        HlsPreloadMode.manifestOnly) {
      await enqueueNeighborVideo(rawHlsUrl, unmetered: unmetered);
      return;
    }
    await enqueueCurrentVideo(rawHlsUrl, unmetered: unmetered);
  }

  Future<void> enqueueManyResolvedUrls(Iterable<String> rawHlsUrls) async {
    await enqueueManyNeighborVideos(
      rawHlsUrls,
      unmetered: await _isUnmeteredNetwork(),
    );
  }

  Future<void> enqueueManyResolvedUrlsWithMode(
    Iterable<String> rawHlsUrls, {
    HlsPreloadMode? mode,
  }) async {
    final unmetered = await _isUnmeteredNetwork();
    if ((mode ?? HlsPreloadMode.manifestAndSegment) ==
        HlsPreloadMode.manifestOnly) {
      await enqueueManyNeighborVideos(rawHlsUrls, unmetered: unmetered);
      return;
    }
    await enqueueManyCurrentVideos(rawHlsUrls, unmetered: unmetered);
  }

  Future<void> dispose() async {
    await _connectivityRestoredSub?.cancel();
    _connectivityRestoredSub = null;
    _client.close();
  }

  Future<void> reset({bool cancelInFlight = true}) async {
    _generation++;
    _queue.clear();
    _inFlight.clear();
    _lastEnqueuedAt.clear();
    _stats = const HlsPreloadStats();
    _draining = false;

    if (cancelInFlight) {
      final oldClient = _client;
      if (_ownsClient) {
        _client = http.Client();
      }
      try {
        oldClient.close();
      } catch (_) {}
    }
  }

  Future<bool> _isUnmeteredNetwork() async {
    final override = _isUnmeteredNetworkOverride;
    if (override != null) {
      return override();
    }
    try {
      final result = await _connectivity.checkConnectivity();
      final usesWifi =
          result.contains(ConnectivityResult.wifi) ||
          result.contains(ConnectivityResult.ethernet);
      return usesWifi;
    } catch (_) {
      return false;
    }
  }

  Future<int> _currentConcurrencyLimit() async {
    final unmetered = await _isUnmeteredNetwork();
    final upperBound = maxConcurrent < 1 ? 1 : maxConcurrent;
    final meteredLimit = upperBound < 2 ? upperBound : 2;
    final unmeteredLimit = upperBound < 4 ? upperBound : 4;
    return unmetered ? unmeteredLimit : meteredLimit;
  }

  void _enqueue(String rawUrl, {required _PreloadTask task}) {
    if (rawUrl.isEmpty) return;
    final key = task.key;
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
    _queue.add(task);
    _stats = _stats.copyWith(enqueued: _stats.enqueued + 1);
    if (_queue.length > maxQueue) {
      _queue.removeAt(0);
    }
  }

  Future<void> _drain({required int generation}) async {
    if (_draining) return;
    _draining = true;
    try {
      while (generation == _generation &&
          (_queue.isNotEmpty || _inFlight.isNotEmpty)) {
        final currentLimit = await _currentConcurrencyLimit();
        if (generation != _generation) return;
        while (_inFlight.length < currentLimit && _queue.isNotEmpty) {
          final task = _queue.removeAt(0);
          _inFlight.add(task.key);
          unawaited(
            _execute(task, generation: generation).whenComplete(() {
              _inFlight.remove(task.key);
            }),
          );
        }
        if (_inFlight.isNotEmpty) {
          await Future<void>.delayed(const Duration(milliseconds: 120));
        }
      }
    } finally {
      if (generation == _generation) {
        _draining = false;
      }
    }
  }

  Future<void> _execute(_PreloadTask task, {required int generation}) async {
    try {
      if (generation != _generation) return;
      final resolved = _resolvePlaybackUrl(task.rawHlsUrl);
      if (resolved == null || resolved.isEmpty) {
        _stats = _stats.copyWith(
          skippedInvalid: _stats.skippedInvalid + 1,
          resolveFail: _stats.resolveFail + 1,
        );
        unawaited(
          TelemetryService.instance.logHlsPreloadEvent(
            stage: 'resolve',
            status: 'miss',
            parameters: {'task_kind': task.taskKind},
          ),
        );
        return;
      }
      if (generation != _generation) return;
      final resolvedUri = Uri.tryParse(resolved);
      final sourcePath = resolvedUri != null && isProxyUri(resolvedUri)
          ? 'proxy_hit'
          : 'direct';
      _stats = _stats.copyWith(resolveOk: _stats.resolveOk + 1);
      unawaited(
        TelemetryService.instance.logHlsPreloadEvent(
          stage: 'resolve',
          status: 'ok',
          parameters: {'task_kind': task.taskKind, 'source_path': sourcePath},
        ),
      );
      final manifestUri = parseManifestFetchUri(resolved);
      if (manifestUri == null) {
        _stats = _stats.copyWith(
          skippedInvalid: _stats.skippedInvalid + 1,
          resolveFail: _stats.resolveFail + 1,
        );
        return;
      }
      if (generation != _generation) return;

      final manifestResponse = await _client
          .get(manifestUri)
          .timeout(const Duration(seconds: 5));
      if (generation != _generation) return;
      if (manifestResponse.statusCode < 200 ||
          manifestResponse.statusCode >= 300) {
        _stats = _stats.copyWith(
          manifestFetchFail: _stats.manifestFetchFail + 1,
          masterManifestFetchFail: _stats.masterManifestFetchFail + 1,
        );
        unawaited(
          TelemetryService.instance.logHlsPreloadEvent(
            stage: 'master_manifest',
            status: 'fail',
            parameters: {
              'task_kind': task.taskKind,
              'status_code': manifestResponse.statusCode,
            },
          ),
        );
        return;
      }
      _stats = _stats.copyWith(
        manifestFetchOk: _stats.manifestFetchOk + 1,
        masterManifestFetchOk: _stats.masterManifestFetchOk + 1,
      );
      unawaited(
        TelemetryService.instance.logHlsPreloadEvent(
          stage: 'master_manifest',
          status: 'ok',
          parameters: {'task_kind': task.taskKind},
        ),
      );

      final masterManifestBody = manifestResponse.body;
      final variantUri = _selectStartupVariantManifestUri(
        masterManifestBody,
        baseUri: manifestUri,
      );
      Uri mediaManifestUri = manifestUri;
      String mediaManifestBody = masterManifestBody;
      if (variantUri != null) {
        if (generation != _generation) return;
        final variantResponse = await _client
            .get(variantUri)
            .timeout(const Duration(seconds: 5));
        if (generation != _generation) return;
        if (variantResponse.statusCode < 200 ||
            variantResponse.statusCode >= 300) {
          _stats = _stats.copyWith(
            manifestFetchFail: _stats.manifestFetchFail + 1,
            variantManifestFetchFail: _stats.variantManifestFetchFail + 1,
          );
          unawaited(
            TelemetryService.instance.logHlsPreloadEvent(
              stage: 'variant_manifest',
              status: 'fail',
              parameters: {
                'task_kind': task.taskKind,
                'status_code': variantResponse.statusCode,
              },
            ),
          );
          return;
        }
        _stats = _stats.copyWith(
          manifestFetchOk: _stats.manifestFetchOk + 1,
          variantManifestFetchOk: _stats.variantManifestFetchOk + 1,
        );
        mediaManifestUri = variantUri;
        mediaManifestBody = variantResponse.body;
        unawaited(
          TelemetryService.instance.logHlsPreloadEvent(
            stage: 'variant_manifest',
            status: 'ok',
            parameters: {'task_kind': task.taskKind},
          ),
        );
      }

      if (!task.includeFirstSegment && !task.includeSecondSegment) {
        return;
      }

      final segmentUris = _startupSegmentUris(
        mediaManifestBody,
        baseUri: mediaManifestUri,
        count: task.includeSecondSegment ? 2 : 1,
      );
      for (var i = 0; i < segmentUris.length; i++) {
        if (generation != _generation) return;
        final segRes = await _client
            .get(segmentUris[i])
            .timeout(const Duration(seconds: 5));
        if (generation != _generation) return;
        if (segRes.statusCode >= 200 && segRes.statusCode < 300) {
          final isSecond = i == 1;
          _stats = _stats.copyWith(
            segmentFetchOk: _stats.segmentFetchOk + 1,
            startupSegmentFetchOk:
                _stats.startupSegmentFetchOk + (isSecond ? 0 : 1),
            secondSegmentFetchOk:
                _stats.secondSegmentFetchOk + (isSecond ? 1 : 0),
          );
          unawaited(
            TelemetryService.instance.logHlsPreloadEvent(
              stage: isSecond ? 'second_segment' : 'startup_segment',
              status: 'ok',
              parameters: {'task_kind': task.taskKind},
            ),
          );
        } else {
          final isSecond = i == 1;
          _stats = _stats.copyWith(
            segmentFetchFail: _stats.segmentFetchFail + 1,
            startupSegmentFetchFail:
                _stats.startupSegmentFetchFail + (isSecond ? 0 : 1),
            secondSegmentFetchFail:
                _stats.secondSegmentFetchFail + (isSecond ? 1 : 0),
          );
          unawaited(
            TelemetryService.instance.logHlsPreloadEvent(
              stage: isSecond ? 'second_segment' : 'startup_segment',
              status: 'fail',
              parameters: {
                'task_kind': task.taskKind,
                'status_code': segRes.statusCode,
              },
            ),
          );
        }
      }
    } catch (_) {
      _stats = _stats.copyWith(
        manifestFetchFail: _stats.manifestFetchFail + 1,
        masterManifestFetchFail: _stats.masterManifestFetchFail + 1,
      );
      // Best effort preloading.
    }
  }

  Uri? _selectStartupVariantManifestUri(
    String manifest, {
    required Uri baseUri,
  }) {
    final lines = manifest
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList(growable: false);
    final candidates = <_VariantCandidate>[];
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (!line.startsWith('#EXT-X-STREAM-INF')) continue;
      if (i + 1 >= lines.length) break;
      final nested = lines[i + 1];
      if (nested.startsWith('#')) continue;
      final attrs = _parseAttributeList(line.split(':').skip(1).join(':'));
      final uri = _resolveRelative(baseUri, nested);
      if (uri == null) continue;
      final bandwidth =
          int.tryParse(
            attrs['AVERAGE-BANDWIDTH'] ?? attrs['BANDWIDTH'] ?? '',
          ) ??
          0x7fffffff;
      candidates.add(_VariantCandidate(uri: uri, bandwidth: bandwidth));
    }
    if (candidates.isEmpty) return null;
    candidates.sort((a, b) {
      final cmp = a.bandwidth.compareTo(b.bandwidth);
      if (cmp != 0) return cmp;
      return a.uri.toString().compareTo(b.uri.toString());
    });
    return candidates.first.uri;
  }

  List<Uri> _startupSegmentUris(
    String manifest, {
    required Uri baseUri,
    required int count,
  }) {
    final lines = manifest
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList(growable: false);
    final segments = <Uri>[];
    for (final line in lines) {
      if (line.startsWith('#')) continue;
      final uri = _resolveRelative(baseUri, line);
      if (uri == null) continue;
      segments.add(uri);
      if (segments.length >= count) break;
    }
    return segments;
  }

  Map<String, String> _parseAttributeList(String attributeList) {
    final out = <String, String>{};
    for (final part in attributeList.split(',')) {
      final idx = part.indexOf('=');
      if (idx <= 0) continue;
      final key = part.substring(0, idx).trim();
      var value = part.substring(idx + 1).trim();
      if (value.startsWith('"') && value.endsWith('"') && value.length >= 2) {
        value = value.substring(1, value.length - 1);
      }
      if (key.isNotEmpty && value.isNotEmpty) {
        out[key] = value;
      }
    }
    return out;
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
    required this.taskKind,
    required this.includeFirstSegment,
    required this.includeSecondSegment,
  });

  final String rawHlsUrl;
  final String taskKind;
  final bool includeFirstSegment;
  final bool includeSecondSegment;

  String get key =>
      '$rawHlsUrl|$taskKind|${includeFirstSegment ? 1 : 0}|${includeSecondSegment ? 1 : 0}';
}

class _VariantCandidate {
  const _VariantCandidate({required this.uri, required this.bandwidth});

  final Uri uri;
  final int bandwidth;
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
