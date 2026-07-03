import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/util/user_display_name.dart';
import '../../../../shared/providers/app_mode_provider.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../profile/presentation/providers/app_version_provider.dart';
import '../../../profile/presentation/providers/current_user_profile_provider.dart';
import '../../../reviews/presentation/providers/reviews_providers.dart';

/// Pro Profile tab — the pro's own card (rating, jobs, verified), a link to
/// their public storefront, and the provider settings list (edit public
/// profile / working hours / service area / notifications / help), plus the
/// way back to client mode. No payout row in v1 (no in-app bank linking yet).
class ProProfileScreen extends ConsumerWidget {
  const ProProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = context.l10n;
    final user = ref.watch(currentUserProfileProvider).asData?.value;
    final profile = user?.isProvider == true ? user!.providerProfile : null;
    final name = user == null
        ? ''
        : userFullNameOrUsername(
            firstName: user.firstName,
            lastName: user.lastName,
            username: user.username,
            userId: user.id,
          );
    final rating = user == null
        ? null
        : ref.watch(reviewSummaryProvider(user.id)).asData?.value;
    final version = ref.watch(appVersionProvider).asData?.value ?? '';

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 130),
          children: [
            Text(
              l10n.proProfileTitle,
              style: TextStyle(
                fontFamily: scheme.headingFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w600,
                fontSize: 32,
                color: colors.text,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                border: Border.all(color: colors.line, width: 1),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      VihiProAvatar(
                        name: name,
                        imageUrl: user?.avatarUrl ?? '',
                        size: 64,
                        ring: true,
                        verified: profile?.verified ?? false,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: scheme.headingFontFamily,
                                fontFamilyFallback: scheme.fontFamilyFallback,
                                fontWeight: FontWeight.w600,
                                fontSize: 22,
                                color: colors.text,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                VihiStars(
                                  value: rating?.averageRating ?? 0,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  l10n.proProfileJobsCount(
                                    profile?.completedBookingsCount.toInt() ??
                                        0,
                                  ),
                                  style: TextStyle(
                                    fontFamily: scheme.bodyFontFamily,
                                    fontFamilyFallback:
                                        scheme.fontFamilyFallback,
                                    fontSize: 12.5,
                                    color: colors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  VihiPillButton(
                    label: l10n.proProfileViewPublic,
                    variant: VihiPillButtonVariant.ghost,
                    full: true,
                    icon: Iconsax.shop_copy,
                    onPressed: user == null
                        ? null
                        : () => context.push(
                              AppRoutes.providerStorefrontWith(user.id),
                            ),
                  ),
                ],
              ),
            ),
            if (profile?.verified ?? false) ...[
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: colors.goldTint,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: colors.gold, width: 1),
                ),
                child: Row(
                  children: [
                    Icon(Icons.verified_rounded, size: 22, color: colors.gold),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.proProfileVerifiedTitle,
                            style: TextStyle(
                              fontFamily: scheme.bodyFontFamily,
                              fontFamilyFallback: scheme.fontFamilyFallback,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: colors.text,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            l10n.proProfileVerifiedSub,
                            style: TextStyle(
                              fontFamily: scheme.bodyFontFamily,
                              fontFamilyFallback: scheme.fontFamilyFallback,
                              fontSize: 12,
                              color: colors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                border: Border.all(color: colors.line, width: 1),
              ),
              child: Column(
                children: [
                  _SettingRow(
                    icon: Iconsax.user_edit_copy,
                    label: l10n.proProfileEditPublicProfile,
                    first: true,
                    onTap: () => context.push(AppRoutes.proEditPublicProfile),
                  ),
                  _SettingRow(
                    icon: Iconsax.clock_copy,
                    label: l10n.proProfileWorkingHours,
                    onTap: () => context.push(AppRoutes.proWorkingHours),
                  ),
                  _SettingRow(
                    icon: Iconsax.location_copy,
                    label: l10n.proProfileServiceArea,
                    onTap: () => context.push(AppRoutes.proServiceArea),
                  ),
                  _SettingRow(
                    icon: Iconsax.notification_copy,
                    label: l10n.proProfileNotifications,
                    onTap: () => context.push(AppRoutes.notificationSettings),
                  ),
                  _SettingRow(
                    icon: Iconsax.message_question_copy,
                    label: l10n.proProfileHelp,
                    onTap: () => context.push(AppRoutes.helpAndSupport),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            VihiPillButton(
              label: l10n.proProfileSwitchToClient,
              variant: VihiPillButtonVariant.outline,
              full: true,
              size: VihiPillButtonSize.lg,
              icon: Iconsax.arrow_swap_horizontal_copy,
              onPressed: () => _switchToClient(context, ref),
            ),
            const SizedBox(height: 18),
            Center(
              child: Text(
                version.isEmpty
                    ? l10n.proProfileFooter
                    : '${l10n.proProfileFooter} $version',
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontSize: 12.5,
                  color: colors.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _switchToClient(BuildContext context, WidgetRef ref) async {
    await ref.read(appModeProvider.notifier).setMode(AppMode.client);
    if (!context.mounted) return;
    context.go(AppRoutes.feed);
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.first = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          border: first
              ? null
              : Border(top: BorderSide(color: colors.line, width: 1)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 19, color: colors.gold),
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: scheme.bodyFontFamily,
                  fontFamilyFallback: scheme.fontFamilyFallback,
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                  color: colors.text,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: colors.muted),
          ],
        ),
      ),
    );
  }
}
