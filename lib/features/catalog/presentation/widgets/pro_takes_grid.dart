import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../profile/presentation/widgets/profile_videos_grid.dart';
import '../../../profile/presentation/providers/user_videos_list_provider.dart';
import '../../../video_player/presentation/providers/video_playback_preload_provider.dart';

/// Non-scrolling grid of a pro's Takes for the storefront Takes tab — sized to
/// its content so it sits inside the storefront's outer scroll view. Tapping a
/// cell opens the full-screen player; shoppable Takes get a badge.
class ProTakesGrid extends ConsumerWidget {
  const ProTakesGrid({
    super.key,
    required this.providerId,
    required this.username,
  });

  final String providerId;
  final String username;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(userVideosListProvider(providerId));
    final videos = state.videos;

    if (state.isLoading && videos.isEmpty) {
      return GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 130 / 201,
        children: [
          for (var i = 0; i < 6; i++)
            DecoratedBox(
              decoration: BoxDecoration(
                color: context.colors.surface2,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
        ],
      );
    }
    if (videos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: VihiPlaceholder(
          icon: Icons.play_circle_outline_rounded,
          title: 'No Takes yet',
          message: 'This pro hasn\'t posted any service videos yet.',
        ),
      );
    }

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 130 / 201,
      children: [
        for (var i = 0; i < videos.length; i++)
          _cell(context, ref, i),
      ],
    );
  }

  Widget _cell(BuildContext context, WidgetRef ref, int index) {
    final colors = context.colors;
    final videos = ref.read(userVideosListProvider(providerId)).videos;
    final v = videos[index];
    final cell = ProfileVideosGrid.buildVideoGridCell(
      thumbnailUrl:
          v.thumbnailUrl.isNotEmpty ? SafeUrl.sanitizeNetworkUrl(v.thumbnailUrl) : null,
      viewCountLabel: _views(v.viewCount.toInt()),
      onTap: () {
        if (v.hlsUrl.isNotEmpty) {
          unawaited(
            ref
                .read(videoPlaybackPreloadServiceProvider)
                .preloadResolvedUrls([v.hlsUrl], max: 1),
          );
        } else if (v.heroMediaAssetId.isNotEmpty) {
          unawaited(
            ref
                .read(videoPlaybackPreloadServiceProvider)
                .preloadByVideoIds([v.heroMediaAssetId], max: 1),
          );
        }
        context.push(
          AppRoutes.userVideosWith(providerId),
          extra: {'initialIndex': index, 'username': username},
        );
      },
    );
    if (v.linkedPackageId.isEmpty) return cell;
    return Stack(
      children: [
        Positioned.fill(child: cell),
        Positioned(
          top: 6,
          right: 6,
          child: IgnorePointer(
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: colors.gold,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.shopping_bag_outlined,
                  size: 13, color: colors.onGold),
            ),
          ),
        ),
      ],
    );
  }

  static String _views(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }
}
