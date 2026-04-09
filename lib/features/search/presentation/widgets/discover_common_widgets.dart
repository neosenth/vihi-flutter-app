import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../feed/domain/feed_content.dart';
import '../../../video_player/presentation/feed_distance_badge.dart';
import '../../domain/entities/content_search_result.dart';
import '../../domain/entities/hashtag_search_result.dart';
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
  final normalizedGigType = video.gigType.trim().toUpperCase();
  if (normalizedGigType == 'GIG_TYPE_REMOTE') {
    return AppLocalizations.of(context)!.remoteLabel;
  }
  final distanceKm = video.distanceKm;
  if (distanceKm == null || distanceKm <= 0) {
    return null;
  }
  final rounded = distanceKm.round() <= 0 ? 1 : distanceKm.round();
  return AppLocalizations.of(context)!.kmAwayLabel(rounded);
}

String? _discoverDistanceLabel(
  BuildContext context,
  FeedDistanceBadge? badge,
) {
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
  const DiscoverSectionHeader({
    super.key,
    required this.title,
    this.onSeeAll,
  });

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
          TextButton(
            onPressed: onSeeAll,
            child: Text(l10n.seeAllLabel),
          ),
      ],
    );
  }
}

class DiscoverNoticeCard extends StatelessWidget {
  const DiscoverNoticeCard({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4EC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFFD4BA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          if (message.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class DiscoverUserTile extends StatelessWidget {
  const DiscoverUserTile({
    super.key,
    required this.user,
    required this.onTap,
    this.trailing,
  });

  final UserSearchResult user;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final fullName = user.displayName.trim().isNotEmpty
        ? user.displayName.trim()
        : [user.firstName, user.lastName]
              .where((value) => value.trim().isNotEmpty)
              .join(' ');

    return VihiPressable(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          _CircularAvatar(imageUrl: user.avatarUrl, fallbackIcon: Iconsax.user_copy),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        fullName.isNotEmpty ? fullName : '@${user.username}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (user.isVerified)
                      const Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: Icon(
                          Icons.verified_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ),
                  ],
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
          ],
        ],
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 24,
            backgroundColor: Color(0xFF67737D),
            child: Icon(Iconsax.hashtag_copy, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '#${hashtag.name}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context)!.postsCountLabel(
                    discoverCompactCount(hashtag.useCount),
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DiscoverSearchVideoTile extends StatelessWidget {
  const DiscoverSearchVideoTile({
    super.key,
    required this.video,
    required this.onTap,
  });

  final ContentSearchResult video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badgeText = discoverDistanceLabelForSearchResult(context, video);
    final thumbUrl = SafeUrl.sanitizeNetworkUrl(video.thumbnailUrl);
    return VihiPressable(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: thumbUrl != null
                ? VihiImage(
                    url: thumbUrl,
                    width: 92,
                    height: 110,
                    fit: BoxFit.cover,
                  )
                : Container(
                    width: 92,
                    height: 110,
                    color: AppColors.backgroundSecondary,
                    child: const Icon(
                      Iconsax.video_circle_copy,
                      color: AppColors.textSecondary,
                    ),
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
                const SizedBox(height: 8),
                Text(
                  [
                    AppLocalizations.of(context)!.viewsCountLabel(
                      discoverCompactCount(video.viewCount),
                    ),
                    AppLocalizations.of(context)!.likesCountLabel(
                      discoverCompactCount(video.likeCount),
                    ),
                  ].join(' • '),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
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
  });

  final FeedContent video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badgeText = discoverDistanceLabelForFeedContent(context, video);
    final thumbUrl = SafeUrl.sanitizeNetworkUrl(video.thumbnailUrl);
    return VihiPressable(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: thumbUrl != null
                ? VihiImage(
                    url: thumbUrl,
                    width: 92,
                    height: 110,
                    fit: BoxFit.cover,
                  )
                : Container(
                    width: 92,
                    height: 110,
                    color: AppColors.backgroundSecondary,
                    child: const Icon(
                      Iconsax.video_circle_copy,
                      color: AppColors.textSecondary,
                    ),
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
                const SizedBox(height: 8),
                Text(
                  [
                    AppLocalizations.of(context)!.viewsCountLabel(
                      discoverCompactCount(video.viewCount),
                    ),
                    AppLocalizations.of(context)!.likesCountLabel(
                      discoverCompactCount(video.likeCount),
                    ),
                  ].join(' • '),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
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
  });

  final FeedContent video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badgeText = discoverDistanceLabelForFeedContent(context, video);
    final thumbUrl = SafeUrl.sanitizeNetworkUrl(video.thumbnailUrl);
    return SizedBox(
      width: 170,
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
                      height: 210,
                      width: 170,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 210,
                      width: 170,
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
            if (badgeText != null)
              Positioned(
                top: 10,
                left: 10,
                child: _BadgePill(
                  label: badgeText,
                  icon: badgeText == AppLocalizations.of(context)!.remoteLabel
                      ? Iconsax.global_copy
                      : Iconsax.location_copy,
                ),
              ),
            const Positioned.fill(
              child: Center(
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: AppColors.textPrimary,
                    size: 26,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Text(
                video.gigSummary?.title.trim().isNotEmpty == true
                    ? video.gigSummary!.title
                    : (video.caption.trim().isNotEmpty
                          ? video.caption
                          : video.username),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DiscoverGridVideoTile extends StatelessWidget {
  const DiscoverGridVideoTile({
    super.key,
    required this.video,
    required this.onTap,
  });

  final FeedContent video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final thumbUrl = SafeUrl.sanitizeNetworkUrl(video.thumbnailUrl);
    final badgeText = discoverDistanceLabelForFeedContent(context, video);
    return VihiPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: thumbUrl != null
                  ? VihiImage(url: thumbUrl, fit: BoxFit.cover)
                  : Container(color: AppColors.backgroundSecondary),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.05),
                    Colors.black.withValues(alpha: 0.6),
                  ],
                ),
              ),
            ),
          ),
          if (video.isGigPost)
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  AppLocalizations.of(context)!.gigLabel,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          if (badgeText != null)
            Positioned(
              top: 10,
              left: 10,
              child: _BadgePill(
                label: badgeText,
                icon: badgeText == AppLocalizations.of(context)!.remoteLabel
                    ? Iconsax.global_copy
                    : Iconsax.location_copy,
              ),
            ),
          Positioned(
            left: 10,
            right: 10,
            bottom: 10,
            child: Row(
              children: [
                const Icon(
                  Iconsax.eye_copy,
                  size: 16,
                  color: Colors.white,
                ),
                const SizedBox(width: 6),
                Text(
                  discoverCompactCount(video.viewCount),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircularAvatar extends StatelessWidget {
  const _CircularAvatar({
    required this.imageUrl,
    required this.fallbackIcon,
  });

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
  const _BadgePill({
    required this.label,
    required this.icon,
  });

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
