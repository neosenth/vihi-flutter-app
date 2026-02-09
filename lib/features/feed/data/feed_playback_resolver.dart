import 'dart:async';

import '../domain/feed_video.dart';
import '../../create_post/data/repositories/video_repository.dart';

/// Resolves a list of video IDs to [FeedVideo] by calling [VideoRepository.getPlaybackURLs].
/// Updates incrementally; per-item failure yields a [FeedVideo] with [FeedVideo.error] set.
class FeedPlaybackResolver {
  FeedPlaybackResolver(this._repository);

  final VideoRepository _repository;

  static const int maxConcurrent = 4;

  /// Resolves [videoIds] to [FeedVideo] list. Emits the current list after each
  /// resolution (success or failure) so the UI can update incrementally.
  Stream<List<FeedVideo>> resolve(List<String> videoIds) async* {
    if (videoIds.isEmpty) {
      yield [];
      return;
    }

    final results = <String, FeedVideo>{};
    for (final id in videoIds) {
      results[id] = FeedVideo(id: id);
    }

    // Initial state: all unresolved
    yield videoIds.map((id) => results[id]!).toList();

    final queue = List<String>.from(videoIds);
    final active = <Future<void>>{};

    Future<void> processOne(String videoId) async {
      final result = await _repository.getPlaybackURLs(videoId);
      if (!results.containsKey(videoId)) return;
      final existing = results[videoId]!;
      if (result.isSuccess && result.data != null) {
        final d = result.data!;
        results[videoId] = existing.copyWith(
          hlsUrl: d.hlsUrl.isNotEmpty ? d.hlsUrl : null,
          thumbnailUrl: d.thumbnailUrl.isNotEmpty ? d.thumbnailUrl : null,
          vttUrl: d.vttUrl.isNotEmpty ? d.vttUrl : null,
          isResolved: true,
          error: null,
        );
      } else {
        results[videoId] = existing.copyWith(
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
    final result = await _repository.getPlaybackURLs(videoId);
    if (result.isSuccess && result.data != null) {
      final d = result.data!;
      return FeedVideo(
        id: videoId,
        hlsUrl: d.hlsUrl.isNotEmpty ? d.hlsUrl : null,
        thumbnailUrl: d.thumbnailUrl.isNotEmpty ? d.thumbnailUrl : null,
        vttUrl: d.vttUrl.isNotEmpty ? d.vttUrl : null,
        isResolved: true,
      );
    }
    return FeedVideo(
      id: videoId,
      isResolved: true,
      error: result.error ?? 'Failed to load',
    );
  }
}
