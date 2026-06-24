import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/cache/hls_preload_coordinator.dart';
import '../../feed/data/feed_playback_resolver.dart';
import '../../feed/domain/feed_content.dart';
import 'video_source_resolver.dart';

/// Centralized cache-preload service for all video playback surfaces.
///
/// Warms the HTTP cache (manifest + optional first segment) for videos the user
/// is likely to scroll to next. Wraps [HlsPreloadCoordinator] for the actual
/// fetch work and [FeedPlaybackResolver] for video-ID → HLS-URL resolution.
///
/// This service does NOT open [Player] instances — that is the pool's job.
/// The two layers are intentionally separated:
/// • Pool: opens 5 players in a sliding window around the current video.
/// • This service: does lightweight HTTP preloads BEYOND the pool window.
class VideoPlaybackPreloadService {
  VideoPlaybackPreloadService(this._coordinator, this._resolver);

  final HlsPreloadCoordinator _coordinator;
  final FeedPlaybackResolver _resolver;

  final Set<String> _inFlightIds = <String>{};
  int _generation = 0;

  /// Last index that triggered [preloadAhead] — prevents duplicate work on
  /// widget rebuilds that don't change the page index (e.g. like, bookmark).
  int _lastPreloadIndex = -1;

  /// Preload the currently focused video first, then nearby neighbors.
  ///
  /// The focused/current video always gets the full startup ladder.
  /// Neighbors use the coordinator's balanced network policy.
  Future<void> preloadAhead(
    List<FeedContent> videos,
    int currentIndex, {
    int count = 4,
    bool? isUnmeteredOverride,
  }) async {
    final generation = _generation;
    if (currentIndex == _lastPreloadIndex) return; // rebuild guard
    _lastPreloadIndex = currentIndex;

    if (videos.isEmpty || currentIndex < 0 || currentIndex >= videos.length) {
      return;
    }

    final unmetered =
        isUnmeteredOverride ?? await _coordinator.isUnmeteredNetwork();
    if (generation != _generation) return;

    final currentSource = resolveVideoPlaybackSource(videos[currentIndex]);
    if (currentSource != null && currentSource.isNotEmpty) {
      if (generation != _generation) return;
      unawaited(
        _coordinator.enqueueCurrentVideo(currentSource, unmetered: unmetered),
      );
    }

    final neighborUrls = <String>[];
    final seen = <String>{};
    if (currentSource != null) {
      seen.add(currentSource);
    }
    for (var offset = 1; neighborUrls.length < count; offset++) {
      final nextIndex = currentIndex + offset;
      if (nextIndex < videos.length) {
        final source = resolveVideoPlaybackSource(videos[nextIndex]);
        if (source != null && source.isNotEmpty && seen.add(source)) {
          neighborUrls.add(source);
        }
      }
      if (neighborUrls.length >= count) break;
      final previousIndex = currentIndex - offset;
      if (previousIndex >= 0) {
        final source = resolveVideoPlaybackSource(videos[previousIndex]);
        if (source != null && source.isNotEmpty && seen.add(source)) {
          neighborUrls.add(source);
        }
      }
      if (nextIndex >= videos.length && previousIndex < 0) break;
    }

    if (neighborUrls.isNotEmpty) {
      if (generation != _generation) return;
      unawaited(
        _coordinator.enqueueManyNeighborVideos(
          neighborUrls,
          unmetered: unmetered,
        ),
      );
    }

    _cancelOutsideFocus(videos, currentIndex, keepAheadCount: count);
  }

  /// Preload by video IDs — for grids, chat, alerts (where only IDs are known).
  Future<void> preloadByVideoIds(
    Iterable<String> videoIds, {
    int max = 4,
    bool? isUnmeteredOverride,
  }) async {
    final generation = _generation;
    final unmetered =
        isUnmeteredOverride ?? await _coordinator.isUnmeteredNetwork();
    if (generation != _generation) return;
    var count = 0;
    for (final id in videoIds) {
      if (id.isEmpty || _inFlightIds.contains(id)) continue;
      if (count >= max) break;
      count++;
      _inFlightIds.add(id);
      unawaited(
        _resolver
            .resolveOne(id)
            .then((resolved) async {
              if (generation != _generation) return;
              final hls = (resolved.hlsUrl ?? '').trim();
              if (generation != _generation) return;
              if (hls.isNotEmpty) {
                await _coordinator.enqueueNeighborVideo(
                  hls,
                  unmetered: unmetered,
                );
              }
            })
            .whenComplete(() => _inFlightIds.remove(id)),
      );
    }
  }

  /// Preload already-resolved HLS URLs — for chat messages with direct paths.
  Future<void> preloadResolvedUrls(
    Iterable<String> hlsUrls, {
    int max = 6,
    bool? isUnmeteredOverride,
  }) async {
    final generation = _generation;
    final unmetered =
        isUnmeteredOverride ?? await _coordinator.isUnmeteredNetwork();
    if (generation != _generation) return;
    final subset = hlsUrls.where((url) => url.trim().isNotEmpty).take(max);
    await _coordinator.enqueueManyNeighborVideos(subset, unmetered: unmetered);
  }

  /// Remove queued preload tasks for videos well outside the current focus area.
  void _cancelOutsideFocus(
    List<FeedContent> videos,
    int currentIndex, {
    int keepAheadCount = 4,
  }) {
    final staleUrls = <String>{};
    final keepStart = (currentIndex - keepAheadCount).clamp(0, videos.length);
    final keepEnd = (currentIndex + keepAheadCount + 1).clamp(0, videos.length);
    for (int i = 0; i < videos.length; i++) {
      if (i >= keepStart && i < keepEnd) continue;
      final source = resolveVideoPlaybackSource(videos[i]);
      if (source != null && source.isNotEmpty) {
        staleUrls.add(source);
      }
    }
    if (staleUrls.isNotEmpty) {
      _coordinator.removeFromQueue(staleUrls);
      if (kDebugMode) {
        debugPrint(
          '[VideoPreload] cancelBehind removed ${staleUrls.length} stale URLs',
        );
      }
    }
  }

  /// Reset state (e.g. when navigating away from playback surfaces).
  Future<void> reset({bool cancelCoordinator = true}) async {
    _generation++;
    _lastPreloadIndex = -1;
    _inFlightIds.clear();
    if (cancelCoordinator) {
      await _coordinator.reset(cancelInFlight: true);
    }
  }
}
