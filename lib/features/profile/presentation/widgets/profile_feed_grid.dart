import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../video_player/presentation/providers/video_playback_preload_provider.dart';
import '../providers/profile_feed_list_providers.dart';
import '../providers/user_feed_contents_provider.dart';
import 'profile_videos_grid.dart';

/// Type of profile feed tab (Saved).
enum ProfileFeedGridType { bookmark }

/// Grid of videos for the profile Saved tab. Uses GetBookmarkFeed.
/// [userId] = current user for own profile, or viewed user for viewer.
/// Tapping a cell opens the full-screen profile video player for that feed.
class ProfileFeedGrid extends ConsumerWidget {
  const ProfileFeedGrid({
    super.key,
    required this.userId,
    required this.feedType,
    this.username = '',
  });

  final String userId;
  final ProfileFeedGridType feedType;
  final String username;

  static String _formatViewCount(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }

  ProfileFeedType get _profileFeedType => switch (feedType) {
    ProfileFeedGridType.bookmark => ProfileFeedType.bookmark,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (userId.isEmpty) {
      return Center(child: Text(context.l10n.noUserFound));
    }
    Future<void> refresh() async {
      await ref.read(bookmarkFeedListProvider(userId).notifier).loadInitial();
    }

    final (emptyTitle, emptyMessage) = (
      context.l10n.profileNoSavedVideosTitle,
      context.l10n.profileNoSavedVideosSubtitle,
    );

    final listState = ref.watch(bookmarkFeedListProvider(userId));
    final videosAsync = ref.watch(
      profileFeedContentsProvider((userId: userId, feedType: _profileFeedType)),
    );
    final videos = videosAsync.asData?.value ?? const [];

    // While loading first page, show a spinner instead of the empty state text.
    if (listState.isLoading && listState.videos.isEmpty) {
      return const VihiSkeletonVideoGrid();
    }

    if (listState.error != null && listState.videos.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              listState.error!,
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                ref
                    .read(bookmarkFeedListProvider(userId).notifier)
                    .loadInitial();
              },
              child: Text(context.l10n.retry),
            ),
          ],
        ),
      );
    }
    if (listState.videos.isEmpty) {
      return RefreshIndicator(
        onRefresh: refresh,
        child: VihiScrollableEmptyState(
          title: emptyTitle,
          message: emptyMessage,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: refresh,
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 130 / 201,
        ),
        itemCount: videos.length,
        itemBuilder: (context, index) {
          final video = videos[index];
          final thumbnailUrl = video.thumbnailUrl;
          return ProfileVideosGrid.buildVideoGridCell(
            thumbnailUrl: thumbnailUrl != null && thumbnailUrl.isNotEmpty
                ? SafeUrl.sanitizeNetworkUrl(thumbnailUrl)
                : null,
            viewCountLabel: _formatViewCount(video.viewCount),
            onTap: () {
              if (video.hlsUrl != null && video.hlsUrl!.isNotEmpty) {
                unawaited(
                  ref
                      .read(videoPlaybackPreloadServiceProvider)
                      .preloadResolvedUrls([video.hlsUrl!], max: 1),
                );
              } else if (video.heroMediaAssetId.isNotEmpty) {
                unawaited(
                  ref
                      .read(videoPlaybackPreloadServiceProvider)
                      .preloadByVideoIds([video.heroMediaAssetId], max: 1),
                );
              }
              context.push(
                AppRoutes.userVideosWith(userId),
                extra: {
                  'initialIndex': index,
                  'username': username,
                  'feedType': _profileFeedType,
                },
              );
            },
          );
        },
      ),
    );
  }
}
