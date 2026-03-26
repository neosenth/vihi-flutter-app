import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/feed_video.dart';
import '../../create_post/data/repositories/video_repository.dart';
import 'feed_playback_cache.dart';

/// Resolves a list of video IDs to [FeedVideo] by calling [VideoRepository.getPlaybackURLs].
/// Uses [FeedPlaybackCache] when provided so returning to the same video does not refetch.
/// Updates incrementally; per-item failure yields a [FeedVideo] with [FeedVideo.error] set.
class FeedPlaybackResolver {
  FeedPlaybackResolver(
    this._repository,
    this._viewerId, [
    this._cache,
    bool Function(String viewerId)? isSessionActive,
  ]) : _isSessionActive = isSessionActive;

  final VideoRepository _repository;
  final String _viewerId;
  final FeedPlaybackCache? _cache;
  final bool Function(String viewerId)? _isSessionActive;

  static const int maxConcurrent = 4;

  bool get _canUseCache {
    final viewerId = _viewerId.trim();
    if (viewerId.isEmpty) return false;
    final isSessionActive = _isSessionActive;
    return isSessionActive == null ? true : isSessionActive(viewerId);
  }

  /// Resolves [videoIds] to [FeedVideo] list. Emits the current list after each
  /// resolution (success or failure) so the UI can update incrementally.
  /// First emission is prefilled from cache when available so reopening is instant.
  Stream<List<FeedVideo>> resolve(List<String> videoIds) async* {
    if (videoIds.isEmpty) {
      yield [];
      return;
    }

    final results = <String, FeedVideo>{};
    for (final id in videoIds) {
      results[id] = FeedVideo(id: id);
    }

    // Prefill from cache first so the first emission has URLs when cached (instant replay).
    if (_cache != null && _canUseCache) {
      final cachedList = await Future.wait(
        videoIds.map((id) => _cache.get(viewerId: _viewerId, videoId: id)),
      );
      for (var i = 0; i < videoIds.length; i++) {
        final cached = cachedList[i];
        if (cached != null) {
          final id = videoIds[i];
          results[id] = results[id]!.copyWith(
            hlsUrl: cached.hlsUrl,
            playbackUrlSource: cached.playbackUrlSource,
            thumbnailUrl: cached.thumbnailUrl,
            isResolved: true,
            error: null,
          );
        }
      }
      yield videoIds.map((id) => results[id]!).toList();
    } else {
      yield videoIds.map((id) => results[id]!).toList();
    }

    final queue = videoIds.where((id) => !(results[id]!.isResolved)).toList();
    final active = <Future<void>>{};

    Future<void> processOne(String videoId) async {
      final existing = results[videoId]!;
      if (_cache != null && _canUseCache) {
        final cached = await _cache.get(viewerId: _viewerId, videoId: videoId);
        if (cached != null) {
          results[videoId] = existing.copyWith(
            hlsUrl: cached.hlsUrl,
            playbackUrlSource: cached.playbackUrlSource,
            thumbnailUrl: cached.thumbnailUrl,
            isResolved: true,
            error: null,
          );
          return;
        }
      }
      final result = await _repository.getPlaybackURLs(videoId);
      if (!results.containsKey(videoId)) return;
      final current = results[videoId]!;
      if (result.isSuccess && result.data != null) {
        final d = result.data!;
        final resolved = current.copyWith(
          hlsUrl: d.hlsUrl.isNotEmpty ? d.hlsUrl : null,
          playbackUrlSource: d.hlsUrl.isNotEmpty ? 'resolver_fallback' : null,
          thumbnailUrl: d.thumbnailUrl.isNotEmpty ? d.thumbnailUrl : null,
          isResolved: true,
          error: null,
        );
        results[videoId] = resolved;
        if (_canUseCache) {
          await _cache?.put(viewerId: _viewerId, video: resolved);
        }
      } else {
        if (kDebugMode) {
          debugPrint(
            '[FeedPlaybackResolver] getPlaybackURLs failed for $videoId: '
            '${result.error ?? "unknown"}',
          );
        }
        results[videoId] = current.copyWith(
          isResolved: true,
          error: result.error ?? 'Failed to load',
        );
      }
    }

    while (queue.isNotEmpty || active.isNotEmpty) {
      while (active.length < maxConcurrent && queue.isNotEmpty) {
        final id = queue.removeAt(0);
        final f = processOne(id);
        active.add(f);
        f.whenComplete(() => active.remove(f));
      }
      if (active.isNotEmpty) {
        await Future.any(active);
      }
      yield videoIds.map((id) => results[id]!).toList();
    }
  }

  /// One-shot resolve for a single ID (e.g. for a single placeholder).
  Future<FeedVideo> resolveOne(String videoId) async {
    if (_cache != null && _canUseCache) {
      final cached = await _cache.get(viewerId: _viewerId, videoId: videoId);
      if (cached != null) return cached;
    }
    final result = await _repository.getPlaybackURLs(videoId);
    if (result.isSuccess && result.data != null) {
      final d = result.data!;
      final resolved = FeedVideo(
        id: videoId,
        hlsUrl: d.hlsUrl.isNotEmpty ? d.hlsUrl : null,
        playbackUrlSource: d.hlsUrl.isNotEmpty ? 'resolver_fallback' : null,
        thumbnailUrl: d.thumbnailUrl.isNotEmpty ? d.thumbnailUrl : null,
        isResolved: true,
      );
      if (_canUseCache) {
        await _cache?.put(viewerId: _viewerId, video: resolved);
      }
      return resolved;
    }
    return FeedVideo(
      id: videoId,
      isResolved: true,
      error: result.error ?? 'Failed to load',
    );
  }
}
