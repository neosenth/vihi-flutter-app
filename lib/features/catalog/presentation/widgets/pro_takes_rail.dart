import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../profile/presentation/providers/user_videos_list_provider.dart';
import '../../../video_player/presentation/providers/video_playback_preload_provider.dart';
import '../providers/catalog_providers.dart';

/// Horizontal rail of a pro's Takes (service videos), reused by the storefront
/// Featured tab and the Pro · Service teaser. Tapping a card opens the
/// full-screen player. Shoppable Takes (linked to a package) get a badge and,
/// when [subcategoryId] is set, surface first ("intelligent mix"); the player
/// index is always the item's position in the recency-ordered list so taps land
/// on the right video. Renders nothing when the pro has no Takes.
class ProTakesRail extends ConsumerWidget {
  const ProTakesRail({
    super.key,
    required this.providerId,
    required this.username,
    required this.title,
    this.subcategoryId,
    this.shoppableFirst = false,
    this.max = 9,
    this.onSeeAll,
  });

  final String providerId;
  final String username;
  final String title;

  /// When set, Takes whose linked package is in this subcategory surface first.
  final String? subcategoryId;

  /// When true (storefront Featured), shoppable Takes surface first.
  final bool shoppableFirst;
  final int max;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(userVideosListProvider(providerId));
    final videos = state.videos;

    if (videos.isEmpty) {
      if (state.isLoading) {
        return _RailFrame(title: title, child: const _RailSkeleton());
      }
      return const SizedBox.shrink();
    }

    // Package ids in the chosen subcategory (for the intelligent mix).
    Set<String> scopedPackageIds = const {};
    if (subcategoryId != null && subcategoryId!.isNotEmpty) {
      scopedPackageIds = ref.watch(proStorefrontProvider(providerId)).maybeWhen(
            data: (res) => {
              for (final p in res.packages)
                if (p.subcategoryId == subcategoryId) p.id,
            },
            orElse: () => const <String>{},
          );
    }

    // Partition while preserving recency within each group (stable), keeping the
    // original index so the player opens the tapped video.
    final primary = <(int, feedv1.FeedItem)>[];
    final rest = <(int, feedv1.FeedItem)>[];
    for (var i = 0; i < videos.length; i++) {
      final v = videos[i];
      final isPrimary = (subcategoryId != null &&
              scopedPackageIds.contains(v.linkedPackageId)) ||
          (shoppableFirst && v.linkedPackageId.isNotEmpty);
      (isPrimary ? primary : rest).add((i, v));
    }
    final ordered = [...primary, ...rest].take(max).toList();

    return _RailFrame(
      title: title,
      onSeeAll: onSeeAll,
      child: SizedBox(
        height: 188,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.zero,
          physics: const BouncingScrollPhysics(),
          itemCount: ordered.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (context, i) {
            final (origIndex, v) = ordered[i];
            final thumb = v.thumbnailUrl;
            return _TakeCard(
              thumbnailUrl: thumb.isNotEmpty
                  ? SafeUrl.sanitizeNetworkUrl(thumb)
                  : null,
              shoppable: v.linkedPackageId.isNotEmpty,
              viewLabel: _views(v.viewCount.toInt()),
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
                  extra: {'initialIndex': origIndex, 'username': username},
                );
              },
            );
          },
        ),
      ),
    );
  }

  static String _views(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }
}

class _RailFrame extends StatelessWidget {
  const _RailFrame({required this.title, required this.child, this.onSeeAll});

  final String title;
  final Widget child;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: scheme.headingFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w600,
                  fontSize: 17,
                  color: colors.text,
                ),
              ),
            ),
            if (onSeeAll != null)
              GestureDetector(
                onTap: onSeeAll,
                child: Text(
                  'See all',
                  style: TextStyle(
                    fontFamily: scheme.bodyFontFamily,
                    fontFamilyFallback: scheme.fontFamilyFallback,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colors.gold,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

class _TakeCard extends StatelessWidget {
  const _TakeCard({
    required this.thumbnailUrl,
    required this.shoppable,
    required this.viewLabel,
    required this.onTap,
  });

  final String? thumbnailUrl;
  final bool shoppable;
  final String viewLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 112,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (thumbnailUrl != null)
                VihiImage(
                  url: thumbnailUrl!,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => ColoredBox(color: colors.surface2),
                  errorWidget: (_, _, _) =>
                      ColoredBox(color: colors.surface2),
                )
              else
                ColoredBox(
                  color: colors.surface2,
                  child: Center(
                    child: Icon(Icons.play_circle_outline_rounded,
                        size: 34, color: colors.muted),
                  ),
                ),
              // Scrim for legibility.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.center,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0x99000000)],
                  ),
                ),
              ),
              Positioned(
                left: 8,
                bottom: 8,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.play_arrow_rounded,
                        size: 15, color: Colors.white),
                    const SizedBox(width: 2),
                    Text(
                      viewLabel,
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ],
                ),
              ),
              if (shoppable)
                Positioned(
                  top: 8,
                  right: 8,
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
            ],
          ),
        ),
      ),
    );
  }
}

class _RailSkeleton extends StatelessWidget {
  const _RailSkeleton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 188,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, _) => Container(
          width: 112,
          decoration: BoxDecoration(
            color: context.colors.surface2,
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
