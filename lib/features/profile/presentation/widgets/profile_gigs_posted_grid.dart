import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/util/safe_url.dart';
import '../../../video_player/presentation/providers/video_playback_preload_provider.dart';
import '../providers/profile_video_player_pool_provider.dart';
import '../providers/user_gig_posted_videos_list_provider.dart';
import 'profile_videos_grid.dart';

/// Grid of gigs posted by [creatorId]. For own and viewer profiles.
/// Tapping opens the full-screen gigs posted video player.
class ProfileGigsPostedGrid extends ConsumerWidget {
  const ProfileGigsPostedGrid({
    super.key,
    required this.creatorId,
    this.username = '',
  });

  final String creatorId;
  final String username;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (creatorId.isEmpty) {
      return const Center(child: Text('No user'));
    }
    ref.watch(profileVideoPlayerPoolProvider);
    final listState = ref.watch(userGigPostedVideosListProvider(creatorId));

    if (listState.isLoading && listState.videos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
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
                    .read(userGigPostedVideosListProvider(creatorId).notifier)
                    .loadInitial();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (listState.videos.isEmpty) {
      return Center(
        child: Text(
          'No gigs posted yet',
          style: TextStyle(color: Colors.grey[600]),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref
          .read(userGigPostedVideosListProvider(creatorId).notifier)
          .loadInitial(),
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 130 / 201,
        ),
        itemCount: listState.videos.length,
        itemBuilder: (context, index) {
          final video = listState.videos[index];
          final viewCount = video.hasViewCount() ? video.viewCount.toInt() : 0;
          final thumbnailUrl =
              video.hasThumbnailUrl() && video.thumbnailUrl.isNotEmpty
              ? video.thumbnailUrl
              : null;
          return ProfileVideosGrid.buildVideoGridCell(
            thumbnailUrl: thumbnailUrl != null && thumbnailUrl.isNotEmpty
                ? SafeUrl.sanitizeNetworkUrl(thumbnailUrl)
                : null,
            viewCountLabel: ProfileVideosGrid.formatViewCount(viewCount),
            onTap: () {
              if (video.hasHlsUrl() && video.hlsUrl.isNotEmpty) {
                unawaited(
                  ref
                      .read(videoPlaybackPreloadServiceProvider)
                      .preloadResolvedUrls([video.hlsUrl], max: 1),
                );
              } else if (video.heroMediaAssetId.isNotEmpty) {
                unawaited(
                  ref
                      .read(videoPlaybackPreloadServiceProvider)
                      .preloadByVideoIds([video.heroMediaAssetId], max: 1),
                );
              }
              context.push(
                AppRoutes.gigsPostedVideosWith(creatorId),
                extra: {'initialIndex': index, 'username': username},
              );
            },
          );
        },
      ),
    );
  }
}
