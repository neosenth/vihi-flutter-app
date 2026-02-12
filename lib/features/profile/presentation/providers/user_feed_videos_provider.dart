import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/video/v1/video.pb.dart' as videov1;

import '../../../feed/domain/feed_video.dart';
import 'user_videos_list_provider.dart';
import 'user_videos_resolved_provider.dart';

/// [AsyncValue] of [List<FeedVideo>] for the profile Videos tab: merges
/// [userVideosListProvider](userId) protos with [userVideosResolvedProvider](userId)
/// playback so each item has metadata (likeCount, caption, etc.) and resolved URLs.
/// Use with [FullScreenVideoPlayer]. Username can be shown in overlay via
/// [FullScreenVideoPlayer.bottomLeadingOverlayBuilder].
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
          final r = i < resolvedList.length ? resolvedList[i] : FeedVideo(id: p.id);
          merged.add(_merge(p, r));
        }
        return AsyncValue.data(merged);
      },
      loading: () => const AsyncValue.loading(),
      error: (e, st) => AsyncValue.error(e, st),
    );
  },
);

FeedVideo _merge(videov1.Video p, FeedVideo r) {
  final likeCount = p.hasLikeCount() ? p.likeCount.toInt() : 0;
  final commentCount = p.hasCommentCount() ? p.commentCount.toInt() : 0;
  final shareCount = p.hasShareCount() ? p.shareCount.toInt() : 0;
  final saveCount = p.hasSaveCount() ? p.saveCount.toInt() : 0;
  return r.copyWith(
    thumbnailUrl: r.thumbnailUrl ?? (p.thumbnailUrl.isNotEmpty ? p.thumbnailUrl : null),
    caption: p.description,
    username: '',
    likeCount: likeCount,
    commentCount: commentCount,
    shareCount: shareCount,
    saveCount: saveCount,
  );
}
