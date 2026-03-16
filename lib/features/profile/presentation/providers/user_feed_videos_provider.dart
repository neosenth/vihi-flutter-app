import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../feed/domain/feed_video.dart';
import '../../../interaction/presentation/video_interaction_overrides.dart';
import '../../../video_player/domain/feed_video_mappers.dart';
import 'profile_feed_list_providers.dart';
import 'user_bookmark_videos_list_provider.dart';
import 'user_job_done_videos_list_provider.dart';
import 'user_job_posted_videos_list_provider.dart';
import 'user_videos_list_provider.dart';

/// Profile tab feed type: null = Videos (creator feed), or Jobs Posted / Jobs Done / Saved.
enum ProfileFeedType {
  jobPosted,
  jobDone,
  bookmark,
}

/// [AsyncValue] of [List<FeedVideo>] for the profile Saved tab.
final userBookmarkFeedVideosProvider = Provider.autoDispose<AsyncValue<List<FeedVideo>>>((ref) {
  final listState = ref.watch(userBookmarkVideosListProvider);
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
    final video = feedProtoToDomain(p);
    merged.add(video.mergeWith(overrides[video.id]));
  }
  return AsyncValue.data(merged);
});

/// [AsyncValue] of [List<FeedVideo>] for the profile Jobs Posted tab.
final userJobPostedFeedVideosProvider = Provider.autoDispose
    .family<AsyncValue<List<FeedVideo>>, String>((ref, creatorId) {
  final listState = ref.watch(userJobPostedVideosListProvider(creatorId));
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
    final video = feedProtoToDomain(p);
    merged.add(video.mergeWith(overrides[video.id]));
  }
  return AsyncValue.data(merged);
});

/// [AsyncValue] of [List<FeedVideo>] for the profile Jobs Done tab.
final userJobDoneFeedVideosProvider = Provider.autoDispose
    .family<AsyncValue<List<FeedVideo>>, String>((ref, userId) {
  final listState = ref.watch(userJobDoneVideosListProvider(userId));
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
    final video = feedProtoToDomain(p);
    merged.add(video.mergeWith(overrides[video.id]));
  }
  return AsyncValue.data(merged);
});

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
        final video = feedProtoToDomain(p);
        merged.add(video.mergeWith(overrides[video.id]));
      }
      return AsyncValue.data(merged);
    });

/// [AsyncValue] of [List<FeedVideo>] for profile tabs. When [feedType] is null,
/// uses creator feed (Videos tab). Otherwise uses Jobs Posted / Jobs Done / Saved feed.
final profileFeedVideosProvider = Provider.autoDispose
    .family<AsyncValue<List<FeedVideo>>, ({String userId, ProfileFeedType? feedType})>(
  (ref, key) {
    final userId = key.userId;
    final feedType = key.feedType;
    if (feedType == null) {
      return ref.watch(userFeedVideosProvider(userId));
    }
    final listProvider = switch (feedType) {
      ProfileFeedType.jobPosted => jobPostedFeedListProvider(userId),
      ProfileFeedType.jobDone => jobDoneFeedListProvider(userId),
      ProfileFeedType.bookmark => bookmarkFeedListProvider(userId),
    };
    final listState = ref.watch(listProvider);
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
      final video = feedProtoToDomain(p);
      merged.add(video.mergeWith(overrides[video.id]));
    }
    return AsyncValue.data(merged);
  },
);
