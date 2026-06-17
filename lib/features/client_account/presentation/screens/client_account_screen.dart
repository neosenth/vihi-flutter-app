import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/util/user_display_name.dart';
import '../../../../shared/providers/app_mode_provider.dart';
import '../../../profile/presentation/providers/current_user_profile_provider.dart';
import '../../../profile/presentation/screens/ratings_reviews_screen.dart';

/// Private Client Account (§5A.4) — replaces the old combined social profile on
/// the 4th tab for client-mode users. A management hub (bookings, saved
/// providers, reviews, settings), not a public profile: clients are not shopped
/// and have no storefront.
class ClientAccountScreen extends ConsumerWidget {
  const ClientAccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProfileProvider).asData?.value;
    final isLiveProvider = ref.watch(isLiveProviderProvider);
    final name = user == null
        ? ''
        : userFirstNameOrUsername(
            firstName: user.firstName,
            lastName: user.lastName,
            username: user.username,
            userId: user.id,
          );

    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(l10n.clientAccountTitle),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.setting_2_copy),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _IdentityHeader(name: name, avatarUrl: user?.avatarUrl ?? ''),
            const SizedBox(height: 20),
            _AccountCard(
              children: [
                if (isLiveProvider)
                  _AccountRow(
                    icon: Iconsax.shop_copy,
                    label: l10n.clientAccountMyStorefront,
                    onTap: () => context.push(
                      AppRoutes.providerStorefrontWith(user?.id ?? ''),
                    ),
                  )
                else
                  _AccountRow(
                    icon: Iconsax.briefcase_copy,
                    label: l10n.becomeProviderTitle,
                    onTap: () => context.push(AppRoutes.becomeProvider),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _AccountCard(
              children: [
                _AccountRow(
                  icon: Iconsax.calendar_1_copy,
                  label: l10n.clientAccountBookings,
                  onTap: () => context.push(AppRoutes.gigHistory),
                ),
                const _RowDivider(),
                _AccountRow(
                  icon: Iconsax.heart_copy,
                  label: l10n.clientAccountSavedProviders,
                  onTap: () => context.push(AppRoutes.savedProviders),
                ),
                const _RowDivider(),
                _AccountRow(
                  icon: Iconsax.star_1_copy,
                  label: l10n.clientAccountMyReviews,
                  onTap: () => context.push(
                    AppRoutes.ratingsReviews,
                    extra: RatingsReviewsRouteArgs(
                      userId: user?.id ?? '',
                      returnTo: RatingsReviewsReturnTo.profile,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _AccountCard(
              children: [
                _AccountRow(
                  icon: Iconsax.edit_copy,
                  label: l10n.clientAccountEditProfile,
                  onTap: () => context.push(AppRoutes.editProfile),
                ),
                const _RowDivider(),
                _AccountRow(
                  icon: Iconsax.message_question_copy,
                  label: l10n.helpSupport,
                  onTap: () => context.push(AppRoutes.helpAndSupport),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _IdentityHeader extends StatelessWidget {
  const _IdentityHeader({required this.name, required this.avatarUrl});

  final String name;
  final String avatarUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return Row(
      children: [
        ClipOval(
          child: SizedBox(
            width: 60,
            height: 60,
            child: avatarUrl.trim().isEmpty
                ? Container(
                    color: AppColors.primary.withValues(alpha: 0.14),
                    alignment: Alignment.center,
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  )
                : CachedNetworkImage(imageUrl: avatarUrl, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isEmpty ? l10n.clientAccountTitle : name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.clientAccountSubtitle,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 19, color: AppColors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Icon(
              Iconsax.arrow_right_3_copy,
              size: 18,
              color: AppColors.iconSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 14),
      child: Divider(height: 1, thickness: 1, color: Color(0xFFEDEFF2)),
    );
  }
}
