import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/util/safe_url.dart';
import '../../../video_player/presentation/providers/video_playback_preload_provider.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../providers/profile_feed_list_providers.dart';
import '../providers/user_feed_contents_provider.dart';

/// Type of profile feed tab (Gigs Posted, Gigs Done, Saved).
enum ProfileFeedGridType { gigPosted, gigDone, bookmark }

/// Grid of videos for profile Gigs Posted / Gigs Done / Saved tabs. Uses
/// GetGigPostedFeed, GetGigDoneFeed, or GetBookmarkFeed per [feedType].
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
    ProfileFeedGridType.gigPosted => ProfileFeedType.gigPosted,
    ProfileFeedGridType.gigDone => ProfileFeedType.gigDone,
    ProfileFeedGridType.bookmark => ProfileFeedType.bookmark,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (userId.isEmpty) {
      return const Center(child: Text('No user'));
    }
    final listState = switch (feedType) {
      ProfileFeedGridType.gigPosted => ref.watch(
        gigPostedFeedListProvider(userId),
      ),
      ProfileFeedGridType.gigDone => ref.watch(gigDoneFeedListProvider(userId)),
      ProfileFeedGridType.bookmark => ref.watch(
        bookmarkFeedListProvider(userId),
      ),
    };

    // While loading first page, show a spinner instead of the empty state text.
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
                switch (feedType) {
                  case ProfileFeedGridType.gigPosted:
                    ref
                        .read(gigPostedFeedListProvider(userId).notifier)
                        .loadInitial();
                    break;
                  case ProfileFeedGridType.gigDone:
                    ref
                        .read(gigDoneFeedListProvider(userId).notifier)
                        .loadInitial();
                    break;
                  case ProfileFeedGridType.bookmark:
                    ref
                        .read(bookmarkFeedListProvider(userId).notifier)
                        .loadInitial();
                    break;
                }
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (listState.videos.isEmpty) {
      return Center(
        child: Text('No items yet', style: TextStyle(color: Colors.grey[600])),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        switch (feedType) {
          case ProfileFeedGridType.gigPosted:
            await ref
                .read(gigPostedFeedListProvider(userId).notifier)
                .loadInitial();
            break;
          case ProfileFeedGridType.gigDone:
            await ref
                .read(gigDoneFeedListProvider(userId).notifier)
                .loadInitial();
            break;
          case ProfileFeedGridType.bookmark:
            await ref
                .read(bookmarkFeedListProvider(userId).notifier)
                .loadInitial();
            break;
        }
      },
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
          return _VideoGridCell(
            thumbnailUrl: thumbnailUrl != null && thumbnailUrl.isNotEmpty
                ? SafeUrl.sanitizeNetworkUrl(thumbnailUrl)
                : null,
            viewCountLabel: _formatViewCount(viewCount),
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

class _VideoGridCell extends StatelessWidget {
  const _VideoGridCell({
    required this.thumbnailUrl,
    required this.viewCountLabel,
    required this.onTap,
  });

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
