import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../../shared/widgets/vihi_gig_pill.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../providers/profile_video_player_pool_provider.dart';
import '../providers/user_feed_contents_provider.dart';
import '../providers/user_videos_list_provider.dart';
import '../../../video_player/presentation/providers/video_playback_preload_provider.dart';

/// Shared grid of user videos for profile (own and viewer). Tapping a cell
/// opens the full-screen profile video player at that index.
/// [username] is optional; when provided it is shown in the player overlay.
class ProfileVideosGrid extends ConsumerWidget {
  const ProfileVideosGrid({
    super.key,
    required this.userId,
    this.username = '',
  });

  final String userId;
  final String username;

  static String _formatViewCount(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }

  /// Shared formatter for view count. Used by profile grids.
  static String formatViewCount(int n) => _formatViewCount(n);

  /// Shared video grid cell. Used by ProfileSavedGrid, ProfileGigsPostedGrid, ProfileGigsDoneGrid.
  static Widget buildVideoGridCell({
    required String? thumbnailUrl,
    required String viewCountLabel,
    bool showGigPill = false,
    required VoidCallback onTap,
  }) {
    return _VideoGridCell(
      thumbnailUrl: thumbnailUrl,
      viewCountLabel: viewCountLabel,
      showGigPill: showGigPill,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (userId.isEmpty) {
      return const Center(child: Text('No user'));
    }
    ref.watch(profileVideoPlayerPoolProvider);
    final listState = ref.watch(userVideosListProvider(userId));
    final videos =
        ref.watch(userFeedContentsProvider(userId)).asData?.value ?? const [];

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
                ref.read(userVideosListProvider(userId).notifier).loadInitial();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (listState.videos.isEmpty) {
      return RefreshIndicator(
        onRefresh: () =>
            ref.read(userVideosListProvider(userId).notifier).loadInitial(),
        child: const VihiScrollableEmptyState(
          title: 'No videos yet',
          message: 'Videos will show up here once they are posted.',
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(userVideosListProvider(userId).notifier).loadInitial(),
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
          return _VideoGridCell(
            thumbnailUrl: thumbnailUrl != null && thumbnailUrl.isNotEmpty
                ? SafeUrl.sanitizeNetworkUrl(thumbnailUrl)
                : null,
            viewCountLabel: _formatViewCount(video.viewCount),
            showGigPill: video.isGigPost,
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
                extra: {'initialIndex': index, 'username': username},
              );
            },
          );
        },
      ),
    );
  }
}

class _VideoGridCell extends StatelessWidget {
  const _VideoGridCell({
    required this.thumbnailUrl,
    required this.viewCountLabel,
    required this.showGigPill,
    required this.onTap,
  });

  /// Thumbnail URL from feed proto (GetCreatorFeed); null shows placeholder.
  final String? thumbnailUrl;
  final String viewCountLabel;
  final bool showGigPill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (thumbnailUrl != null)
              VihiImage(
                url: thumbnailUrl!,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(
                  color: Colors.grey[300],
                  child: const Icon(
                    Iconsax.play_circle_copy,
                    size: 40,
                    color: Colors.white54,
                  ),
                ),
                errorWidget: (_, _, _) => Container(
                  color: Colors.grey[300],
                  child: const Icon(
                    Iconsax.play_circle_copy,
                    size: 40,
                    color: Colors.white54,
                  ),
                ),
              )
            else
              Container(
                color: Colors.grey[300],
                child: const Icon(
                  Iconsax.play_circle_copy,
                  size: 40,
                  color: Colors.white54,
                ),
              ),
            if (showGigPill) const Positioned.fill(child: VihiGigPillOverlay()),
            Positioned(
              bottom: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Iconsax.play_circle_copy,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      viewCountLabel,
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
