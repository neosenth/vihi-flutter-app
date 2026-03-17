import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/cache/hls_preload_coordinator.dart';
import '../../feed/data/feed_playback_resolver.dart';
import '../../feed/domain/feed_video.dart';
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

  /// Last index that triggered [preloadAhead] — prevents duplicate work on
  /// widget rebuilds that don't change the page index (e.g. like, bookmark).
  int _lastPreloadIndex = -1;

  /// Preload cache for [count] videos BEYOND the pool window.
  ///
  /// Skips indices already covered by the pool (`currentIndex ± poolHalfWindow`)
  /// to avoid double-fetching manifests. Called from [FullScreenVideoPlayer] on
  /// index change only.
  void preloadAhead(
    List<FeedVideo> videos,
    int currentIndex, {
    int poolHalfWindow = 2,
    int count = 4,
  }) {
    if (currentIndex == _lastPreloadIndex) return; // rebuild guard
    _lastPreloadIndex = currentIndex;

    // Start preloading AFTER pool window (pool already handles current ± halfWindow).
    final preloadStart = currentIndex + poolHalfWindow + 1;
    final preloadEnd = (preloadStart + count).clamp(0, videos.length);

    final urls = <String>[];
    for (int i = preloadStart; i < preloadEnd; i++) {
      final source = resolveVideoPlaybackSource(videos[i]);
      if (source != null && source.isNotEmpty) {
        urls.add(source);
      }
    }

    if (urls.isNotEmpty) {
      unawaited(_coordinator.enqueueManyResolvedUrls(urls));
    }

    // Cancel stale items behind the user.
    _cancelBehind(videos, currentIndex, poolHalfWindow);
  }

  /// Preload by video IDs — for grids, chat, alerts (where only IDs are known).
  Future<void> preloadByVideoIds(
    Iterable<String> videoIds, {
    int max = 4,
  }) async {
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
              final hls = (resolved.hlsUrl ?? '').trim();
              if (hls.isNotEmpty) {
                await _coordinator.enqueueResolvedUrl(hls);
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
  }) async {
    final subset = hlsUrls.where((url) => url.trim().isNotEmpty).take(max);
    await _coordinator.enqueueManyResolvedUrls(subset);
  }

  /// Remove queued preload tasks for videos the user has scrolled past.
  void _cancelBehind(
    List<FeedVideo> videos,
    int currentIndex,
    int poolHalfWindow,
  ) {
    final behindEnd =
        (currentIndex - poolHalfWindow - 1).clamp(0, videos.length);
    if (behindEnd <= 0) return;
    final staleUrls = <String>{};
    for (int i = 0; i < behindEnd; i++) {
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
  void reset() {
    _lastPreloadIndex = -1;
  }
}
