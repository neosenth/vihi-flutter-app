import '../../domain/feed_content.dart';

Future<List<FeedContent>> collectFinalResolvedVideos(
  Stream<List<FeedContent>> stream,
) async {
  List<FeedContent> latest = const [];
  await for (final resolved in stream) {
    latest = resolved;
  }
  return latest;
}

Future<List<FeedContent>> enrichFeedContentsWithCreators(
  List<FeedContent> videos,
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

bool _needsCreatorEnrichment(FeedContent video) {
  if (video.creatorId.isEmpty) {
    return false;
  }
  return video.username.isEmpty ||
      (video.creatorAvatarUrl ?? '').isEmpty ||
      (video.displayName ?? '').isEmpty;
}

Future<FeedContent> hydrateReadyFeedContent(
  FeedContent video, {
  required Future<Map<String, CreatorSummary>> Function(List<String>)
  resolveCreators,
  required Future<FeedContent> Function(String mediaAssetId) resolvePlayback,
}) async {
  final enriched = (await enrichFeedContentsWithCreators([
    video,
  ], resolveCreators)).first;
  if (enriched.hasPlayableUrl) {
    return enriched.copyWith(isResolved: true, error: null);
  }

  final playback = await resolvePlayback(enriched.playbackIdentity);
  return enriched.copyWith(
    hlsUrl: playback.hlsUrl ?? enriched.hlsUrl,
    playbackUrlSource: playback.playbackUrlSource ?? enriched.playbackUrlSource,
    thumbnailUrl: playback.thumbnailUrl ?? enriched.thumbnailUrl,
    captionTracks: playback.captionTracks.isNotEmpty
        ? playback.captionTracks
        : enriched.captionTracks,
    isResolved: playback.isResolved || enriched.isResolved,
    error: playback.error,
  );
}

bool isNetworkReadyFeedContent(FeedContent video) {
  if (video.id.isEmpty || video.creatorId.isEmpty) {
    return false;
  }
  if (video.username.isEmpty) {
    return false;
  }
  if (!video.hasPlayableUrl) {
    return false;
  }
  if (video.isGigPost && video.gigSummary == null) {
    return false;
  }
  return true;
}
