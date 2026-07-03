import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../app.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/util/user_display_name.dart';
import '../../../profile/presentation/providers/profile_reviews_provider.dart';
import '../../../profile/presentation/widgets/profile_verification_badge.dart';
import '../../../profile/presentation/widgets/profile_videos_grid.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../profile/presentation/widgets/share_profile_bottom_sheet.dart';
import '../../domain/service_categories.dart';
import '../providers/provider_storefront_provider.dart';

/// Public, shareable Provider Storefront (§5A.4) — the pro's commercial surface
/// and conversion engine: portfolio, categories, service area, rating, and a
/// prominent Book CTA. Route /provider/:userId, reachable read-only without
/// login. Packages are a follow-up (no public packages read yet).
class ProviderStorefrontScreen extends ConsumerWidget {
  const ProviderStorefrontScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final storefront = ref.watch(providerStorefrontProvider(userId));
    final user = storefront.asData?.value;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        actions: [
          if (user != null)
            IconButton(
              icon: const Icon(Iconsax.share_copy),
              onPressed: () => ShareProfileBottomSheet.show(
                context,
                userId: user.id,
                username: user.username,
              ),
            ),
        ],
      ),
      body: storefront.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => _StorefrontMessage(
          icon: Iconsax.warning_2_copy,
          message: l10n.storefrontLoadError,
        ),
        data: (loaded) {
          if (loaded == null) {
            return _StorefrontMessage(
              icon: Iconsax.shop_copy,
              message: l10n.storefrontNotProvider,
            );
          }
          return _StorefrontBody(user: loaded);
        },
      ),
      bottomNavigationBar: user != null ? _BookBar(userId: userId) : null,
    );
  }
}

class _StorefrontBody extends ConsumerWidget {
  const _StorefrontBody({required this.user});

  final userv1.PublicUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final profile = user.providerProfile;
    final name = userFirstNameOrUsername(
      firstName: user.firstName,
      username: user.username,
      userId: user.id,
    );
    final summary = ref.watch(profileReviewSummaryProvider(user.id)).asData
        ?.value;
    final categories = profile.categoryIds
        .map(ServiceCategory.fromId)
        .whereType<ServiceCategory>()
        .toList(growable: false);

    // Pinned identity/header + a single scrolling portfolio pane (the grid owns
    // its own scroll + empty state, so it must not be nested in another
    // viewport).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Avatar(url: user.avatarUrl, name: name),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProfileVerifiedName(
                          userId: user.id,
                          name: name,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: colors.textPrimary,
                          ),
                        ),
                        if (summary != null && summary.totalReviews > 0) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: colors.warning,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                summary.averageRating.toStringAsFixed(1),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                l10n.storefrontReviewCount(
                                  summary.totalReviews,
                                ),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (profile.headline.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  profile.headline.trim(),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in categories)
                    _Pill(
                      icon: category.icon,
                      label: switch (category) {
                        ServiceCategory.hair => l10n.categoryHair,
                        ServiceCategory.salon => l10n.categorySalon,
                        ServiceCategory.spa => l10n.categorySpa,
                        ServiceCategory.makeup => l10n.categoryMakeup,
                      },
                    ),
                  if (profile.serviceArea.city.trim().isNotEmpty)
                    _Pill(
                      icon: Iconsax.location_copy,
                      label: profile.serviceArea.city.trim(),
                    ),
                ],
              ),
              if (profile.bioLong.trim().isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  profile.bioLong.trim(),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: colors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Text(
                l10n.storefrontPortfolio,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ProfileVideosGrid(userId: user.id, username: user.username),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, required this.name});
  final String url;
  final String name;

  @override
  Widget build(BuildContext context) {
    const size = 64.0;
    final colors = context.colors;
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: url.trim().isEmpty
            ? Container(
                color: colors.primary.withValues(alpha: 0.14),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: colors.primary,
                  ),
                ),
              )
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => Container(
                  color: colors.primary.withValues(alpha: 0.14),
                ),
              ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: colors.backgroundSecondary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _BookBar extends StatelessWidget {
  const _BookBar({required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: VihiButton(
          text: l10n.storefrontBookCta,
          icon: Iconsax.calendar_add_copy,
          onPressed: () => context.push(AppRoutes.chatWithUser(userId)),
        ),
      ),
    );
  }
}

class _StorefrontMessage extends StatelessWidget {
  const _StorefrontMessage({required this.icon, required this.message});
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: colors.textSecondary),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
