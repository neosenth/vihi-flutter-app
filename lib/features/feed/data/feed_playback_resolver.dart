import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:vihi_api/video/v1/video.pb.dart' as videov1;

import '../domain/feed_content.dart';
import '../../create_post/data/repositories/video_repository.dart';
import 'feed_playback_cache.dart';

/// Resolves a list of hero media asset IDs to playback-ready [FeedContent] patches
/// by calling [VideoRepository.getPlaybackURLs].
/// Uses [FeedPlaybackCache] when provided so returning to the same video does not refetch.
/// Updates incrementally; per-item failure yields a [FeedContent] with [FeedContent.error] set.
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

  List<VideoCaptionTrack> _captionTracksFromProto(
    Iterable<videov1.CaptionTrack> tracks,
  ) {
    return tracks
        .where((track) => track.url.trim().isNotEmpty)
        .map(
          (track) => VideoCaptionTrack(
            locale: track.locale,
            url: track.url,
            format: track.format,
            status: track.status,
            isSource: track.isSource,
          ),
        )
        .toList(growable: false);
  }

  /// Resolves [mediaAssetIds] to [FeedContent] list. Emits the current list after each
  /// resolution (success or failure) so the UI can update incrementally.
  /// First emission is prefilled from cache when available so reopening is instant.
  Stream<List<FeedContent>> resolve(List<String> mediaAssetIds) async* {
    if (mediaAssetIds.isEmpty) {
      yield [];
      return;
    }

    final results = <String, FeedContent>{};
    for (final id in mediaAssetIds) {
      results[id] = FeedContent(id: '', contentId: '', heroMediaAssetId: id);
    }

    // Prefill from cache first so the first emission has URLs when cached (instant replay).
    if (_cache != null && _canUseCache) {
      final cachedList = await Future.wait(
        mediaAssetIds.map(
          (id) => _cache.get(viewerId: _viewerId, mediaAssetId: id),
        ),
      );
      for (var i = 0; i < mediaAssetIds.length; i++) {
        final cached = cachedList[i];
        if (cached != null) {
          final id = mediaAssetIds[i];
          results[id] = results[id]!.copyWith(
            hlsUrl: cached.hlsUrl,
            playbackUrlSource: cached.playbackUrlSource,
            thumbnailUrl: cached.thumbnailUrl,
            captionTracks: cached.captionTracks,
            isResolved: true,
            error: null,
          );
        }
      }
      yield mediaAssetIds.map((id) => results[id]!).toList();
    } else {
      yield mediaAssetIds.map((id) => results[id]!).toList();
    }

    final queue = mediaAssetIds
        .where((id) => !(results[id]!.isResolved))
        .toList();
    final active = <Future<void>>{};

    Future<void> processOne(String mediaAssetId) async {
      final existing = results[mediaAssetId]!;
      if (_cache != null && _canUseCache) {
        final cached = await _cache.get(
          viewerId: _viewerId,
          mediaAssetId: mediaAssetId,
        );
        if (cached != null) {
          results[mediaAssetId] = existing.copyWith(
            hlsUrl: cached.hlsUrl,
            playbackUrlSource: cached.playbackUrlSource,
            thumbnailUrl: cached.thumbnailUrl,
            captionTracks: cached.captionTracks,
            isResolved: true,
            error: null,
          );
          return;
        }
      }
      final result = await _repository.getPlaybackURLs(mediaAssetId);
      if (!results.containsKey(mediaAssetId)) return;
      final current = results[mediaAssetId]!;
      if (result.isSuccess && result.data != null) {
        final d = result.data!;
        final resolved = current.copyWith(
          hlsUrl: d.hlsUrl.isNotEmpty ? d.hlsUrl : null,
          playbackUrlSource: d.hlsUrl.isNotEmpty ? 'resolver_fallback' : null,
          thumbnailUrl: d.thumbnailUrl.isNotEmpty ? d.thumbnailUrl : null,
          captionTracks: _captionTracksFromProto(d.captionTracks),
          isResolved: true,
          error: null,
        );
        results[mediaAssetId] = resolved;
        if (_canUseCache) {
          await _cache?.put(viewerId: _viewerId, video: resolved);
        }
      } else {
        if (kDebugMode) {
          debugPrint(
            '[FeedPlaybackResolver] getPlaybackURLs failed for $mediaAssetId: '
            '${result.error ?? "unknown"}',
          );
        }
        results[mediaAssetId] = current.copyWith(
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
      yield mediaAssetIds.map((id) => results[id]!).toList();
    }
  }

  /// One-shot resolve for a single hero media asset ID.
  Future<FeedContent> resolveOne(String mediaAssetId) async {
    if (_cache != null && _canUseCache) {
      final cached = await _cache.get(
        viewerId: _viewerId,
        mediaAssetId: mediaAssetId,
      );
      if (cached != null) return cached;
    }
    final result = await _repository.getPlaybackURLs(mediaAssetId);
    if (result.isSuccess && result.data != null) {
      final d = result.data!;
      final resolved = FeedContent(
        id: '',
        contentId: '',
        heroMediaAssetId: mediaAssetId,
        hlsUrl: d.hlsUrl.isNotEmpty ? d.hlsUrl : null,
        playbackUrlSource: d.hlsUrl.isNotEmpty ? 'resolver_fallback' : null,
        thumbnailUrl: d.thumbnailUrl.isNotEmpty ? d.thumbnailUrl : null,
        captionTracks: _captionTracksFromProto(d.captionTracks),
        isResolved: true,
      );
      if (_canUseCache) {
        await _cache?.put(viewerId: _viewerId, video: resolved);
      }
      return resolved;
    }
    return FeedContent(
      id: '',
      contentId: '',
      heroMediaAssetId: mediaAssetId,
      isResolved: true,
      error: result.error ?? 'Failed to load',
    );
  }
}
