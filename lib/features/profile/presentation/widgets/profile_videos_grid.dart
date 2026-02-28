import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/cache/app_media_cache.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/util/safe_url.dart';
import '../providers/profile_video_player_pool_provider.dart';
import '../providers/user_videos_list_provider.dart';
import '../../../feed/presentation/providers/feed_providers.dart';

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (userId.isEmpty) {
      return const Center(child: Text('No user'));
    }
    ref.watch(profileVideoPlayerPoolProvider);
    final listState = ref.watch(userVideosListProvider(userId));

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
      return Center(
        child: Text('No videos yet', style: TextStyle(color: Colors.grey[600])),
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
        itemCount: listState.videos.length,
        itemBuilder: (context, index) {
          final video = listState.videos[index];
          final viewCount = video.hasViewCount() ? video.viewCount.toInt() : 0;
          final thumbnailUrl =
              video.hasThumbnailUrl() && video.thumbnailUrl.isNotEmpty
              ? video.thumbnailUrl
              : null;
          if (video.videoId.isNotEmpty) {
            unawaited(
              ref.read(videoHlsPreloadServiceProvider).preloadByVideoIds([
                video.videoId,
              ], max: 1),
            );
          }
          return _VideoGridCell(
            thumbnailUrl: thumbnailUrl != null && thumbnailUrl.isNotEmpty
                ? SafeUrl.sanitizeNetworkUrl(thumbnailUrl)
                : null,
            viewCountLabel: _formatViewCount(viewCount),
            onTap: () {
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
    required this.onTap,
  });

  /// Thumbnail URL from feed proto (GetCreatorFeed); null shows placeholder.
  final String? thumbnailUrl;
  final String viewCountLabel;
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
              CachedNetworkImage(
                imageUrl: thumbnailUrl!,
                cacheKey: mediaCacheKey(thumbnailUrl!),
                cacheManager: AppMediaCacheManager.instance,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  color: Colors.grey[300],
                  child: const Icon(
                    Iconsax.play_circle_copy,
                    size: 40,
                    color: Colors.white54,
                  ),
                ),
                errorWidget: (_, __, _) => Container(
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
