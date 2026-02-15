import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../feed/domain/feed_video.dart';
import '../../../interaction/presentation/video_interaction_overrides.dart';
import 'user_videos_list_provider.dart';

/// [AsyncValue] of [List<FeedVideo>] for the profile Videos tab. Uses only
/// [userVideosListProvider](userId) (GetCreatorFeed); feed response has all
/// required URLs and creator data. No GetPlaybackURLs or creator summaries.
final userFeedVideosProvider = Provider.autoDispose
    .family<AsyncValue<List<FeedVideo>>, String>((ref, userId) {
      final listState = ref.watch(userVideosListProvider(userId));
      final overrides = ref.watch(videoInteractionOverridesProvider);

      if (listState.isLoading && listState.videos.isEmpty) {
        return const AsyncValue.loading();
      }
      if (listState.error != null && listState.videos.isEmpty) {
        return AsyncValue.error(listState.error!, StackTrace.current);
      }

      final protos = listState.videos;
      if (protos.isEmpty) {
        return const AsyncValue.data([]);
      }

      final merged = <FeedVideo>[];
      for (var i = 0; i < protos.length; i++) {
        final p = protos[i];
        final r = FeedVideo(id: p.videoId, creatorId: p.creatorId);
        final video = _merge(p, r);
        merged.add(video.mergeWith(overrides[video.id]));
      }
      return AsyncValue.data(merged);
    });

FeedVideo _merge(feedv1.FeedVideo p, FeedVideo r) {
  // Creator and URLs from feed proto only (GetCreatorFeed has all required data).
  final creator = p.hasCreator() ? p.creator : null;
  final summary = creator != null
      ? CreatorSummary(
          id: creator.id,
          username: creator.username,
          displayName: creator.displayName,
          avatarUrl: creator.avatarUrl,
          isVerified: creator.isVerified,
        )
      : null;
  // Flattened FeedVideo (v0.0.60): optional hlsUrl, thumbnailUrl, vttUrl, caption on FeedVideo.
  final pCaption = p.hasCaption() && p.caption.isNotEmpty ? p.caption : null;
  final pHlsUrl = p.hasHlsUrl() && p.hlsUrl.isNotEmpty ? p.hlsUrl : null;
  final pThumbnailUrl = p.hasThumbnailUrl() && p.thumbnailUrl.isNotEmpty
      ? p.thumbnailUrl
      : null;
  final pVttUrl = p.hasVttUrl() && p.vttUrl.isNotEmpty ? p.vttUrl : null;
  return r.copyWith(
    creatorId: p.creatorId,
    username: summary?.username ?? '',
    displayName: summary?.displayName,
    creatorAvatarUrl: summary?.avatarUrl,
    caption: pCaption ?? r.caption,
    hlsUrl: pHlsUrl ?? r.hlsUrl,
    thumbnailUrl: pThumbnailUrl ?? r.thumbnailUrl,
    vttUrl: pVttUrl ?? r.vttUrl,
    isResolved:
        (pHlsUrl != null || pCaption != null || pThumbnailUrl != null) ||
        r.isResolved,
    likeCount: p.likeCount.toInt(),
    commentCount: p.commentCount.toInt(),
    shareCount: p.shareCount.toInt(),
    saveCount: p.bookmarkCount.toInt(),
    isLiked: p.hasIsLiked() ? p.isLiked : null,
    isBookmarked: p.hasIsBookmarked() ? p.isBookmarked : null,
    isCommented: p.hasIsCommented() ? p.isCommented : null,
    visibility: p.hasVisibility() ? p.visibility : r.visibility,
    videoStatus: p.hasVideoStatus() ? p.videoStatus : r.videoStatus,
  );
}
