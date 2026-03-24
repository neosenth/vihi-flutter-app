import '../../domain/feed_video.dart';

Future<List<FeedVideo>> collectFinalResolvedVideos(
  Stream<List<FeedVideo>> stream,
) async {
  List<FeedVideo> latest = const [];
  await for (final resolved in stream) {
    latest = resolved;
  }
  return latest;
}

Future<List<FeedVideo>> enrichFeedVideosWithCreators(
  List<FeedVideo> videos,
  Future<Map<String, CreatorSummary>> Function(List<String>) resolveCreators,
) async {
  final needCreatorIds = videos
      .where(_needsCreatorEnrichment)
      .map((v) => v.creatorId)
      .toSet()
      .toList(growable: false);
  if (needCreatorIds.isEmpty) {
    return videos;
  }

  final creatorMap = await resolveCreators(needCreatorIds);
  if (creatorMap.isEmpty) {
    return videos;
  }

  return videos
      .map((video) {
        final summary = creatorMap[video.creatorId];
        if (summary == null) {
          return video;
        }
        return video.copyWith(
          username: summary.username.isNotEmpty
              ? summary.username
              : video.username,
          displayName: summary.displayName ?? video.displayName,
          creatorAvatarUrl: (summary.avatarUrl?.isNotEmpty ?? false)
              ? summary.avatarUrl
              : video.creatorAvatarUrl,
        );
      })
      .toList(growable: false);
}

bool _needsCreatorEnrichment(FeedVideo video) {
  if (video.creatorId.isEmpty) {
    return false;
  }
  return video.username.isEmpty ||
      (video.creatorAvatarUrl ?? '').isEmpty ||
      (video.displayName ?? '').isEmpty;
}

Future<FeedVideo> hydrateReadyFeedVideo(
  FeedVideo video, {
  required Future<Map<String, CreatorSummary>> Function(List<String>)
  resolveCreators,
  required Future<FeedVideo> Function(String videoId) resolvePlayback,
}) async {
  final enriched = (await enrichFeedVideosWithCreators([
    video,
  ], resolveCreators)).first;
  if (enriched.hasPlayableUrl) {
    return enriched.copyWith(isResolved: true, error: null);
  }

  final playback = await resolvePlayback(enriched.id);
  return enriched.copyWith(
    hlsUrl: playback.hlsUrl ?? enriched.hlsUrl,
    playbackUrlSource: playback.playbackUrlSource ?? enriched.playbackUrlSource,
    thumbnailUrl: playback.thumbnailUrl ?? enriched.thumbnailUrl,
    isResolved: playback.isResolved || enriched.isResolved,
    error: playback.error,
  );
}

bool isNetworkReadyFeedVideo(FeedVideo video) {
  if (video.id.isEmpty || video.creatorId.isEmpty) {
    return false;
  }
  if (video.username.isEmpty) {
    return false;
  }
  if (!video.hasPlayableUrl) {
    return false;
  }
  if (video.isJob && video.jobSummary == null) {
    return false;
  }
  return true;
}
