import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../app.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/util/user_display_name.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/providers/app_mode_provider.dart';
import '../../../create_post/presentation/widgets/create_post_dialog.dart';
import '../../../profile/presentation/providers/current_user_profile_provider.dart';

/// Provider-mode home (§5A.3). A dashboard surfacing the pro's status and the
/// entry points into their work — browse requests and their bookings — plus a
/// clear way back to client mode. Portfolio / package management lives in the
/// storefront (B5).
class ProviderDashboardScreen extends ConsumerWidget {
  const ProviderDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final user = ref.watch(currentUserProfileProvider).asData?.value;
    final profile = user?.isProvider == true ? user!.providerProfile : null;
    final firstName = user == null
        ? ''
        : userFirstNameOrUsername(
            firstName: user.firstName,
            lastName: user.lastName,
            username: user.username,
            userId: user.id,
          );

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        title: Text(l10n.providerDashboardTitle),
        actions: [
          TextButton.icon(
            onPressed: () => _switchToClient(context, ref),
            icon: const Icon(Iconsax.arrow_swap_horizontal_copy, size: 18),
            label: Text(l10n.modeSwitchToClient),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _GreetingCard(firstName: firstName, profile: profile, l10n: l10n),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    icon: Iconsax.tick_circle_copy,
                    value: '${profile?.completedBookingsCount.toInt() ?? 0}',
                    label: l10n.providerDashboardCompletedBookings,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatTile(
                    icon: Iconsax.category_copy,
                    value: '${profile?.categoryIds.length ?? 0}',
                    label: l10n.providerDashboardCategories,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              l10n.providerDashboardYourWork,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _ActionCard(
              icon: Iconsax.video_add_copy,
              title: 'Post a Take',
              subtitle: 'Share a video of your work — link a service to sell it',
              onTap: () => CreatePostDialog.show(context),
            ),
            const SizedBox(height: 10),
            _ActionCard(
              icon: Iconsax.discover_1_copy,
              title: l10n.providerDashboardBrowseRequests,
              subtitle: l10n.providerDashboardBrowseRequestsHint,
              onTap: () => context.go(AppRoutes.discover),
            ),
            const SizedBox(height: 10),
            _ActionCard(
              icon: Iconsax.briefcase_copy,
              title: l10n.providerDashboardMyJobs,
              subtitle: l10n.providerDashboardMyJobsHint,
              onTap: () => context.go(AppRoutes.bookings),
            ),
            const SizedBox(height: 10),
            if (user != null)
              _ActionCard(
                icon: Iconsax.shop_copy,
                title: l10n.providerDashboardMyStorefront,
                subtitle: l10n.providerDashboardMyStorefrontHint,
                onTap: () =>
                    context.push(AppRoutes.providerStorefrontWith(user.id)),
              ),
            if (user != null) const SizedBox(height: 10),
            _ActionCard(
              icon: Iconsax.edit_copy,
              title: l10n.providerDashboardEditProfile,
              subtitle: l10n.providerDashboardEditProfileHint,
              onTap: () => context.push(AppRoutes.editProfile),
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

class _GreetingCard extends StatelessWidget {
  const _GreetingCard({
    required this.firstName,
    required this.profile,
    required this.l10n,
  });

  final String firstName;
  final userv1.ProviderProfile? profile;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final headline = profile?.headline.trim() ?? '';
    final status = profile?.status;
    final isLive = status == userv1.ProviderStatus.PROVIDER_STATUS_LIVE;
    final isPendingReview =
        status == userv1.ProviderStatus.PROVIDER_STATUS_PENDING_REVIEW;
    // Status pill: live (green), under review (amber), still setting up (amber).
    final IconData statusIcon = isLive
        ? Icons.circle
        : isPendingReview
            ? Icons.verified_outlined
            : Icons.hourglass_top_rounded;
    final Color statusColor = isLive ? colors.success : colors.warning;
    final String statusLabel = isLive
        ? l10n.providerStatusLive
        : isPendingReview
            ? l10n.providerStatusPendingReview
            : l10n.providerStatusOnboarding;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primary, colors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            firstName.isEmpty
                ? l10n.providerDashboardGreetingPlain
                : l10n.providerDashboardGreeting(firstName),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (headline.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              headline,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  statusIcon,
                  size: 10,
                  color: statusColor,
                ),
                const SizedBox(width: 6),
                Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: colors.primaryDark,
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

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.backgroundSecondary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: colors.primary),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.backgroundSecondary,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: colors.primary, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
