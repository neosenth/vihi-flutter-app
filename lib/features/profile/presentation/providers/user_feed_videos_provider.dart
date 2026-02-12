import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../feed/domain/feed_video.dart';
import 'user_videos_list_provider.dart';
import 'user_videos_resolved_provider.dart';

/// [AsyncValue] of [List<FeedVideo>] for the profile Videos tab: merges
/// [userVideosListProvider](userId) (GetCreatorFeed) with [userVideosResolvedProvider](userId)
/// playback so each item has engagement (likeCount, etc.) and resolved URLs.
final userFeedVideosProvider =
    Provider.autoDispose.family<AsyncValue<List<FeedVideo>>, String>(
  (ref, userId) {
    final listState = ref.watch(userVideosListProvider(userId));
    final resolvedAsync = ref.watch(userVideosResolvedProvider(userId));

    if (listState.isLoading && listState.videos.isEmpty) {
      return const AsyncValue.loading();
    }
    if (listState.error != null && listState.videos.isEmpty) {
      return AsyncValue.error(
        listState.error!,
        StackTrace.current,
      );
    }

    final protos = listState.videos;
    if (protos.isEmpty) {
      return const AsyncValue.data([]);
    }

    return resolvedAsync.when(
      data: (resolvedList) {
        final merged = <FeedVideo>[];
        for (var i = 0; i < protos.length; i++) {
          final p = protos[i];
          final r = i < resolvedList.length
              ? resolvedList[i]
              : FeedVideo(id: p.videoId);
          merged.add(_merge(p, r));
        }
        return AsyncValue.data(merged);
      },
      loading: () => const AsyncValue.loading(),
      error: (e, st) => AsyncValue.error(e, st),
    );
  },
);

FeedVideo _merge(feedv1.FeedVideo p, FeedVideo r) {
  final creator = p.creator;
  final username = creator.username.isNotEmpty ? creator.username : '';
  return r.copyWith(
    thumbnailUrl: r.thumbnailUrl,
    caption: '', // Feed API does not return description
    username: username,
    likeCount: p.likeCount.toInt(),
    commentCount: p.commentCount.toInt(),
    shareCount: p.shareCount.toInt(),
    saveCount: p.bookmarkCount.toInt(),
    // When vihi_api FeedVideo has optional visibility/videoStatus, add:
    // visibility: p.hasVisibility() ? p.visibility : null,
    // videoStatus: p.hasVideoStatus() ? p.videoStatus : null,
  );
}
