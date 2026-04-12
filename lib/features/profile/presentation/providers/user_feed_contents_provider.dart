import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../feed/domain/feed_content.dart';
import '../../../feed/presentation/providers/content_presentation_overrides.dart';
import '../../../interaction/presentation/content_interaction_overrides.dart';
import '../../../video_player/domain/feed_content_mappers.dart';
import 'profile_feed_list_providers.dart';
import 'user_bookmark_videos_list_provider.dart';
import 'user_gig_done_videos_list_provider.dart';
import 'user_gig_posted_videos_list_provider.dart';
import 'user_videos_list_provider.dart';

/// Profile tab feed type: null = Videos (creator feed), or Gigs Posted / Gigs Done / Saved.
enum ProfileFeedType { gigPosted, gigDone, bookmark }

/// [AsyncValue] of [List<FeedContent>] for the profile Saved tab.
final userBookmarkFeedContentsProvider =
    Provider.autoDispose<AsyncValue<List<FeedContent>>>((ref) {
      final listState = ref.watch(userBookmarkVideosListProvider);
      final overrides = ref.watch(contentInteractionOverridesProvider);
      final presentationOverrides = ref.watch(
        contentPresentationOverridesProvider,
      );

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

      final merged = <FeedContent>[];
      for (var i = 0; i < protos.length; i++) {
        final p = protos[i];
        final video = feedProtoToDomain(p);
        merged.add(
          video
              .mergeWith(overrides[video.contentId])
              .mergePresentation(presentationOverrides[video.contentId]),
        );
      }
      return AsyncValue.data(merged);
    });

/// [AsyncValue] of [List<FeedContent>] for the profile Gigs Posted tab.
final userGigPostedFeedContentsProvider = Provider.autoDispose
    .family<AsyncValue<List<FeedContent>>, String>((ref, creatorId) {
      final listState = ref.watch(userGigPostedVideosListProvider(creatorId));
      final overrides = ref.watch(contentInteractionOverridesProvider);
      final presentationOverrides = ref.watch(
        contentPresentationOverridesProvider,
      );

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

      final merged = <FeedContent>[];
      for (var i = 0; i < protos.length; i++) {
        final p = protos[i];
        final video = feedProtoToDomain(p);
        merged.add(
          video
              .mergeWith(overrides[video.contentId])
              .mergePresentation(presentationOverrides[video.contentId]),
        );
      }
      return AsyncValue.data(merged);
    });

/// [AsyncValue] of [List<FeedContent>] for the profile Gigs Done tab.
final userGigDoneFeedContentsProvider = Provider.autoDispose
    .family<AsyncValue<List<FeedContent>>, String>((ref, userId) {
      final listState = ref.watch(userGigDoneVideosListProvider(userId));
      final overrides = ref.watch(contentInteractionOverridesProvider);
      final presentationOverrides = ref.watch(
        contentPresentationOverridesProvider,
      );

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

      final merged = <FeedContent>[];
      for (var i = 0; i < protos.length; i++) {
        final p = protos[i];
        final video = feedProtoToDomain(p);
        merged.add(
          video
              .mergeWith(overrides[video.contentId])
              .mergePresentation(presentationOverrides[video.contentId]),
        );
      }
      return AsyncValue.data(merged);
    });

/// [AsyncValue] of [List<FeedContent>] for the profile Videos tab. Uses only
/// [userVideosListProvider](userId) (GetCreatorFeed); feed response has all
/// required URLs and creator data. No GetPlaybackURLs or creator summaries.
final userFeedContentsProvider = Provider.autoDispose
    .family<AsyncValue<List<FeedContent>>, String>((ref, userId) {
      final listState = ref.watch(userVideosListProvider(userId));
      final overrides = ref.watch(contentInteractionOverridesProvider);
      final presentationOverrides = ref.watch(
        contentPresentationOverridesProvider,
      );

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

      final merged = <FeedContent>[];
      for (var i = 0; i < protos.length; i++) {
        final p = protos[i];
        final video = feedProtoToDomain(p);
        merged.add(
          video
              .mergeWith(overrides[video.contentId])
              .mergePresentation(presentationOverrides[video.contentId]),
        );
      }
      return AsyncValue.data(merged);
    });

/// [AsyncValue] of [List<FeedContent>] for profile tabs. When [feedType] is null,
/// uses creator feed (Videos tab). Otherwise uses Gigs Posted / Gigs Done / Saved feed.
final profileFeedContentsProvider = Provider.autoDispose
    .family<
      AsyncValue<List<FeedContent>>,
      ({String userId, ProfileFeedType? feedType})
    >((ref, key) {
      final userId = key.userId;
      final feedType = key.feedType;
      if (feedType == null) {
        return ref.watch(userFeedContentsProvider(userId));
      }
      final listProvider = switch (feedType) {
        ProfileFeedType.gigPosted => gigPostedFeedListProvider(userId),
        ProfileFeedType.gigDone => gigDoneFeedListProvider(userId),
        ProfileFeedType.bookmark => bookmarkFeedListProvider(userId),
      };
      final listState = ref.watch(listProvider);
      final overrides = ref.watch(contentInteractionOverridesProvider);
      final presentationOverrides = ref.watch(
        contentPresentationOverridesProvider,
      );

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
      final merged = <FeedContent>[];
      for (var i = 0; i < protos.length; i++) {
        final p = protos[i];
        final video = feedProtoToDomain(p);
        merged.add(
          video
              .mergeWith(overrides[video.contentId])
              .mergePresentation(presentationOverrides[video.contentId]),
        );
      }
      return AsyncValue.data(merged);
    });
