import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/permission/subtle_permission_banner.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../../shared/widgets/vihi_gig_pill.dart';
import '../../../feed/domain/feed_content.dart';
import '../../../gig/domain/gig_type.dart';
import '../../../video_player/presentation/feed_distance_badge.dart';
import '../../domain/entities/content_search_result.dart';
import '../../domain/entities/hashtag_search_result.dart';
import '../../domain/entities/trending_search_query.dart';
import '../../domain/entities/user_search_result.dart';

String? discoverDistanceLabelForFeedContent(
  BuildContext context,
  FeedContent video,
) {
  final badge = buildFeedDistanceBadge(video);
  return _discoverDistanceLabel(context, badge);
}

String? discoverDistanceLabelForSearchResult(
  BuildContext context,
  ContentSearchResult video,
) {
  if (gigTypeIsRemote(video.gigType)) {
    return AppLocalizations.of(context)!.remoteLabel;
  }
  if (video.gigType.trim().isEmpty) {
    return null;
  }
  final distanceKm = video.distanceKm;
  if (distanceKm == null || distanceKm <= 0) {
    return null;
  }
  final rounded = distanceKm.round() <= 0 ? 1 : distanceKm.round();
  return AppLocalizations.of(context)!.kmAwayLabel(rounded);
}

String? _discoverDistanceLabel(BuildContext context, FeedDistanceBadge? badge) {
  if (badge == null) {
    return null;
  }
  final l10n = AppLocalizations.of(context)!;
  switch (badge.kind) {
    case FeedDistanceBadgeKind.remote:
      return l10n.remoteLabel;
    case FeedDistanceBadgeKind.distance:
      final roundedKm = badge.roundedKm;
      if (roundedKm == null) {
        return null;
      }
      return l10n.kmAwayLabel(roundedKm);
  }
}

String discoverCompactCount(num value) {
  return NumberFormat.compact().format(value);
}

class DiscoverSectionHeader extends StatelessWidget {
  const DiscoverSectionHeader({super.key, required this.title, this.onSeeAll});

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (onSeeAll != null)
          TextButton(onPressed: onSeeAll, child: Text(l10n.seeAllLabel)),
      ],
    );
  }
}

class DiscoverNoticeCard extends StatelessWidget {
  const DiscoverNoticeCard({
    super.key,
    required this.title,
    required this.message,
    this.onTap,
    this.leadingIcon = Iconsax.location_copy,
    this.trailingIcon = Iconsax.location_copy,
  });

  final String title;
  final String message;
  final VoidCallback? onTap;
  final IconData leadingIcon;
  final IconData trailingIcon;

  @override
  Widget build(BuildContext context) {
    return SubtlePermissionBanner(
      key: const ValueKey<String>('discover-notice-banner'),
      title: title,
      message: message,
      leadingIcon: leadingIcon,
      trailingIcon: trailingIcon,
      onTap: onTap,
    );
  }
}

class DiscoverUserTile extends StatelessWidget {
  const DiscoverUserTile({
    super.key,
    required this.user,
    required this.onTap,
    this.trailing,
    this.onFollowToggle,
    this.onMessageTap,
  });

  final UserSearchResult user;
  final VoidCallback onTap;
  final Widget? trailing;
  final VoidCallback? onFollowToggle;
  final VoidCallback? onMessageTap;

  @override
  Widget build(BuildContext context) {
    final fullName = user.displayName.trim().isNotEmpty
        ? user.displayName.trim()
        : [
            user.firstName,
            user.lastName,
          ].where((value) => value.trim().isNotEmpty).join(' ');
    final action = _discoverUserPrimaryAction(user);
    final actionHandler = switch (action) {
      _DiscoverUserPrimaryAction.follow ||
      _DiscoverUserPrimaryAction.followBack => onFollowToggle,
      _DiscoverUserPrimaryAction.message => onMessageTap,
    };

    return VihiPressable(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            _CircularAvatar(
              imageUrl: user.avatarUrl,
              fallbackIcon: Iconsax.user_copy,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fullName.isNotEmpty ? fullName : '@${user.username}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '@${user.username}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ] else if (actionHandler != null) ...[
              const SizedBox(width: 12),
              _DiscoverUserActionButton(
                action: action,
                isLoading: user.isFollowLoading,
                onPressed: actionHandler,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class DiscoverHashtagTile extends StatelessWidget {
  const DiscoverHashtagTile({
    super.key,
    required this.hashtag,
    required this.onTap,
  });

  final HashtagSearchResult hashtag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return VihiPressable(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 24,
              backgroundColor: Color(0xFF67737D),
              child: Icon(Iconsax.hashtag_copy, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '#${hashtag.name}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            _SoftStatPill(
              label: AppLocalizations.of(
                context,
              )!.postsCountLabel(discoverCompactCount(hashtag.useCount)),
            ),
          ],
        ),
      ),
    );
  }
}

class DiscoverTrendingSearchTile extends StatelessWidget {
  const DiscoverTrendingSearchTile({
    super.key,
    required this.query,
    required this.onTap,
  });

  final TrendingSearchQuery query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return VihiPressable(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 24,
              backgroundColor: Color(0xFFF3F4F6),
              child: Icon(
                Iconsax.search_normal_copy,
                color: AppColors.textPrimary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                query.query,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (query.useCount > 0)
              _SoftStatPill(label: discoverCompactCount(query.useCount)),
          ],
        ),
      ),
    );
  }
}

class DiscoverSearchVideoTile extends StatelessWidget {
  const DiscoverSearchVideoTile({
    super.key,
    required this.video,
    required this.onTap,
    this.showDistanceBadge = true,
    this.showEngagementStats = false,
  });

  static const double _thumbnailWidth = 84;
  static const double _thumbnailHeight = 112;

  final ContentSearchResult video;
  final VoidCallback onTap;
  final bool showDistanceBadge;
  final bool showEngagementStats;

  @override
  Widget build(BuildContext context) {
    final badgeText = showDistanceBadge
        ? discoverDistanceLabelForSearchResult(context, video)
        : null;
    final thumbUrl = SafeUrl.sanitizeNetworkUrl(video.thumbnailUrl);
    return VihiPressable(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: _thumbnailWidth,
            height: _thumbnailHeight,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: thumbUrl != null
                        ? VihiImage(
                            url: thumbUrl,
                            width: _thumbnailWidth,
                            height: _thumbnailHeight,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: _thumbnailWidth,
                            height: _thumbnailHeight,
                            color: AppColors.backgroundSecondary,
                            child: const Icon(
                              Iconsax.video_circle_copy,
                              color: AppColors.textSecondary,
                            ),
                          ),
                  ),
                ),
                if (_isGigContentType(video.contentType))
                  const Positioned.fill(
                    child: VihiGigPillOverlay(
                      thumbnailWidth: _thumbnailWidth,
                      thumbnailHeight: _thumbnailHeight,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (badgeText != null)
                  _BadgePill(
                    label: badgeText,
                    icon: badgeText == AppLocalizations.of(context)!.remoteLabel
                        ? Iconsax.global_copy
                        : Iconsax.location_copy,
                  ),
                if (badgeText != null) const SizedBox(height: 8),
                Text(
                  video.caption.trim().isNotEmpty
                      ? video.caption.trim()
                      : video.creatorUsername,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                if (video.creatorUsername.trim().isNotEmpty)
                  Text(
                    '@${video.creatorUsername.replaceFirst(RegExp(r'^@'), '')}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                if (showEngagementStats) ...[
                  const SizedBox(height: 8),
                  Text(
                    [
                      AppLocalizations.of(
                        context,
                      )!.viewsCountLabel(discoverCompactCount(video.viewCount)),
                      AppLocalizations.of(
                        context,
                      )!.likesCountLabel(discoverCompactCount(video.likeCount)),
                    ].join(' • '),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DiscoverFeedVideoTile extends StatelessWidget {
  const DiscoverFeedVideoTile({
    super.key,
    required this.video,
    required this.onTap,
    this.showDistanceBadge = false,
    this.showEngagementStats = false,
  });

  static const double _thumbnailWidth = 84;
  static const double _thumbnailHeight = 112;

  final FeedContent video;
  final VoidCallback onTap;
  final bool showDistanceBadge;
  final bool showEngagementStats;

  @override
  Widget build(BuildContext context) {
    final badgeText = showDistanceBadge
        ? discoverDistanceLabelForFeedContent(context, video)
        : null;
    final thumbUrl = SafeUrl.sanitizeNetworkUrl(video.thumbnailUrl);
    return VihiPressable(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: _thumbnailWidth,
            height: _thumbnailHeight,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: thumbUrl != null
                        ? VihiImage(
                            url: thumbUrl,
                            width: _thumbnailWidth,
                            height: _thumbnailHeight,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: _thumbnailWidth,
                            height: _thumbnailHeight,
                            color: AppColors.backgroundSecondary,
                            child: const Icon(
                              Iconsax.video_circle_copy,
                              color: AppColors.textSecondary,
                            ),
                          ),
                  ),
                ),
                if (video.isGigPost)
                  const Positioned.fill(
                    child: VihiGigPillOverlay(
                      thumbnailWidth: _thumbnailWidth,
                      thumbnailHeight: _thumbnailHeight,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (badgeText != null)
                  _BadgePill(
                    label: badgeText,
                    icon: badgeText == AppLocalizations.of(context)!.remoteLabel
                        ? Iconsax.global_copy
                        : Iconsax.location_copy,
                  ),
                if (badgeText != null) const SizedBox(height: 8),
                Text(
                  video.gigSummary?.title.trim().isNotEmpty == true
                      ? video.gigSummary!.title
                      : (video.caption.trim().isNotEmpty
                            ? video.caption
                            : video.username),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                if (video.username.trim().isNotEmpty)
                  Text(
                    '@${video.username.replaceFirst(RegExp(r'^@'), '')}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                if (showEngagementStats) ...[
                  const SizedBox(height: 8),
                  Text(
                    [
                      AppLocalizations.of(
                        context,
                      )!.viewsCountLabel(discoverCompactCount(video.viewCount)),
                      AppLocalizations.of(
                        context,
                      )!.likesCountLabel(discoverCompactCount(video.likeCount)),
                    ].join(' • '),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DiscoverRailCard extends StatelessWidget {
  const DiscoverRailCard({
    super.key,
    required this.video,
    required this.onTap,
    this.width = cardWidth,
    this.height = cardHeight,
  });

  // Default/reference size; also defines the card's aspect ratio. Rails may
  // pass responsive [width]/[height] so cards scale across screen sizes.
  static const double cardWidth = 174;
  static const double cardHeight = 232;

  final FeedContent video;
  final VoidCallback onTap;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final badgeText = discoverDistanceLabelForFeedContent(context, video);
    final thumbUrl = SafeUrl.sanitizeNetworkUrl(video.thumbnailUrl);
    return SizedBox(
      width: width,
      child: VihiPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: thumbUrl != null
                  ? VihiImage(
                      url: thumbUrl,
                      height: height,
                      width: width,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: height,
                      width: width,
                      color: AppColors.backgroundSecondary,
                    ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.05),
                      Colors.black.withValues(alpha: 0.65),
                    ],
                  ),
                ),
              ),
            ),
            if (video.isGigPost)
              Positioned.fill(
                child: VihiGigPillOverlay(
                  thumbnailWidth: width,
                  thumbnailHeight: height,
                ),
              ),
            // Distance badge sits with the title at the bottom-left so it can
            // never collide with the top-right "Gig" pill, regardless of how
            // long the distance label is or how narrow the card gets.
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (badgeText != null) ...[
                    _BadgePill(
                      label: badgeText,
                      icon:
                          badgeText ==
                              AppLocalizations.of(context)!.remoteLabel
                          ? Iconsax.global_copy
                          : Iconsax.location_copy,
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    video.gigSummary?.title.trim().isNotEmpty == true
                        ? video.gigSummary!.title
                        : (video.caption.trim().isNotEmpty
                              ? video.caption
                              : video.username),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Outer corner rounding used by the tight video grid (Discover + search).
/// Kept small so the grid reads as a dense thumbnail wall.
const double kDiscoverGridTileRadius = 6;

/// Inter-thumbnail gap for the tight video grid.
const double kDiscoverGridSpacing = 2;

/// Shared grid thumbnail look: cover image + bottom gradient, optional gig pill
/// and distance badge, with the view count pinned bottom-left. Low corner
/// rounding for a dense grid. Backs both [DiscoverGridVideoTile] (Discover home)
/// and [DiscoverSearchGridVideoTile] (search results) so the look stays in sync.
class _DiscoverVideoThumb extends StatelessWidget {
  const _DiscoverVideoThumb({
    required this.thumbnailUrl,
    required this.viewCount,
    this.isGigPost = false,
    this.distanceLabel,
  });

  final String? thumbnailUrl;
  final int viewCount;
  final bool isGigPost;
  final String? distanceLabel;

  @override
  Widget build(BuildContext context) {
    final thumbUrl = SafeUrl.sanitizeNetworkUrl(thumbnailUrl);
    final radius = BorderRadius.circular(kDiscoverGridTileRadius);
    return Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: radius,
            child: thumbUrl != null
                ? VihiImage(url: thumbUrl, fit: BoxFit.cover)
                : Container(color: AppColors.backgroundSecondary),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.0),
                  Colors.black.withValues(alpha: 0.55),
                ],
                stops: const [0.5, 1.0],
              ),
            ),
          ),
        ),
        if (isGigPost) const Positioned.fill(child: VihiGigPillOverlay()),
        if (distanceLabel != null)
          Positioned(
            top: 6,
            left: 6,
            child: _BadgePill(
              label: distanceLabel!,
              icon: distanceLabel == AppLocalizations.of(context)!.remoteLabel
                  ? Iconsax.global_copy
                  : Iconsax.location_copy,
            ),
          ),
        Positioned(
          left: 7,
          bottom: 6,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Iconsax.play, size: 12, color: Colors.white),
              const SizedBox(width: 3),
              Text(
                discoverCompactCount(viewCount),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 3)],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DiscoverGridVideoTile extends StatelessWidget {
  const DiscoverGridVideoTile({
    super.key,
    required this.video,
    required this.onTap,
    this.showDistanceBadge = false,
  });

  final FeedContent video;
  final VoidCallback onTap;
  final bool showDistanceBadge;

  @override
  Widget build(BuildContext context) {
    return VihiPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(kDiscoverGridTileRadius),
      child: _DiscoverVideoThumb(
        thumbnailUrl: video.thumbnailUrl,
        viewCount: video.viewCount,
        isGigPost: video.isGigPost,
        distanceLabel: showDistanceBadge
            ? discoverDistanceLabelForFeedContent(context, video)
            : null,
      ),
    );
  }
}

/// Search-results variant of [DiscoverGridVideoTile] (backed by
/// [ContentSearchResult]). Same dense thumbnail look as the Discover grid.
class DiscoverSearchGridVideoTile extends StatelessWidget {
  const DiscoverSearchGridVideoTile({
    super.key,
    required this.video,
    required this.onTap,
  });

  final ContentSearchResult video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return VihiPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(kDiscoverGridTileRadius),
      child: _DiscoverVideoThumb(
        thumbnailUrl: video.thumbnailUrl,
        viewCount: video.viewCount,
        isGigPost: _isGigContentType(video.contentType),
        distanceLabel: discoverDistanceLabelForSearchResult(context, video),
      ),
    );
  }
}

class _CircularAvatar extends StatelessWidget {
  const _CircularAvatar({required this.imageUrl, required this.fallbackIcon});

  final String? imageUrl;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final safeUrl = SafeUrl.sanitizeNetworkUrl(imageUrl);
    if (safeUrl == null) {
      return CircleAvatar(
        radius: 24,
        backgroundColor: AppColors.backgroundSecondary,
        child: Icon(fallbackIcon, color: AppColors.textSecondary),
      );
    }
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: VihiImage(url: safeUrl, fit: BoxFit.cover),
    );
  }
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SoftStatPill extends StatelessWidget {
  const _SoftStatPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1E8),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

enum _DiscoverUserPrimaryAction { follow, followBack, message }

_DiscoverUserPrimaryAction _discoverUserPrimaryAction(UserSearchResult user) {
  if (user.isFollowing) {
    return _DiscoverUserPrimaryAction.message;
  }
  if (user.followsViewer) {
    return _DiscoverUserPrimaryAction.followBack;
  }
  return _DiscoverUserPrimaryAction.follow;
}

class _DiscoverUserActionButton extends StatelessWidget {
  const _DiscoverUserActionButton({
    required this.action,
    required this.isLoading,
    required this.onPressed,
  });

  final _DiscoverUserPrimaryAction action;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = switch (action) {
      _DiscoverUserPrimaryAction.follow => AppLocalizations.of(context)!.follow,
      _DiscoverUserPrimaryAction.followBack => AppLocalizations.of(
        context,
      )!.alertActionFollowBack,
      _DiscoverUserPrimaryAction.message => 'Message',
    };
    final filled =
        action == _DiscoverUserPrimaryAction.follow ||
        action == _DiscoverUserPrimaryAction.followBack;

    return SizedBox(
      height: 40,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: filled ? Colors.white : AppColors.textPrimary,
          backgroundColor: filled ? AppColors.primary : Colors.white,
          side: BorderSide(
            color: filled
                ? AppColors.primary
                : AppColors.border.withValues(alpha: 0.9),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18),
        ),
        child: isLoading
            ? SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    filled ? Colors.white : AppColors.primary,
                  ),
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}

bool _isGigContentType(String contentType) {
  return contentType.trim().toLowerCase() == 'gig_post';
}
