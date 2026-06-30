import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/theme_mode_provider.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/util/user_display_name.dart';
import '../../../../shared/providers/app_mode_provider.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../auth/presentation/widgets/guest_sign_in_panel.dart';
import '../../../cart/application/cart_controller.dart';
import '../../../../shared/widgets/language_picker.dart';
import '../../../../shared/widgets/logout_card.dart';
import '../../../../shared/widgets/theme_mode_picker.dart';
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
    // Guests get a logged-out state (D3) — a login prompt plus the preferences
    // that need no account (Appearance + Language persist locally). We return
    // BEFORE watching any auth-required provider (profile/provider-status), so a
    // guest never triggers a wasted authenticated fetch on this tab; the theme +
    // locale providers watched here are global and account-free.
    if (ref.watch(authStateProvider).asData?.value.status == AuthStatus.guest) {
      final currentThemeMode = ref.watch(currentThemeModeProvider);
      final currentLocale = ref.watch(currentLocaleProvider);
      final currentLanguage = getLanguageByCode(
        canonicalLocaleTag(currentLocale),
      ).displayName;
      return Scaffold(
        backgroundColor: context.colors.bg,
        appBar: AppBar(title: Text(l10n.clientAccountTitle)),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            children: [
              GuestSignInPanel(
                title: l10n.guestAccountTitle,
                message: l10n.guestAccountMessage,
              ),
              const SizedBox(height: 28),
              Padding(
                // Match GuestSignInPanel's page gutter so the card edges align
                // with the sign-in CTA above it.
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePaddingHorizontal,
                ),
                child: _AccountCard(
                  children: [
                    _AccountRow(
                      icon: Iconsax.brush_1_copy,
                      label: l10n.appearance,
                      trailingText: themeModeLabel(l10n, currentThemeMode),
                      onTap: () => showThemeModePicker(context, ref),
                    ),
                    const _RowDivider(),
                    _AccountRow(
                      icon: Iconsax.global_copy,
                      label: l10n.language,
                      trailingText: currentLanguage,
                      onTap: () => showLanguagePicker(context, ref),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    final user = ref.watch(currentUserProfileProvider).asData?.value;
    final isLiveProvider = ref.watch(isLiveProviderProvider);
    final currentThemeMode = ref.watch(currentThemeModeProvider);
    final currentLocale = ref.watch(currentLocaleProvider);
    final currentLanguage = getLanguageByCode(
      canonicalLocaleTag(currentLocale),
    ).displayName;
    final cartCount = ref.watch(cartItemCountProvider);
    final name = user == null
        ? ''
        : userFirstNameOrUsername(
            firstName: user.firstName,
            lastName: user.lastName,
            username: user.username,
            userId: user.id,
          );
    // The bottom tab bar floats over the body (extendBody), so reserve space
    // for it plus its top inset — otherwise the Logout card sits under the bar.
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final navClearance =
        (bottomInset > 0 ? bottomInset : 16) + AppSpacing.tabBarHeight;

    return Scaffold(
      backgroundColor: context.colors.bg,
      appBar: AppBar(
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
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 12, 16, navClearance + 28),
          children: [
            _IdentityHeader(name: name, avatarUrl: user?.avatarUrl ?? ''),
            const SizedBox(height: 20),
            // Profile & identity — Edit Profile sits next to identity rows.
            _AccountCard(
              children: [
                _AccountRow(
                  icon: Iconsax.edit_copy,
                  label: l10n.clientAccountEditProfile,
                  onTap: () => context.push(AppRoutes.editProfile),
                ),
                const _RowDivider(),
                _AccountRow(
                  icon: Icons.verified_user_outlined,
                  label: l10n.identityVerificationTitle,
                  onTap: () => context.push(AppRoutes.identityVerification),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Provider / role.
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
            // Activity / shopping.
            _AccountCard(
              children: [
                _AccountRow(
                  icon: Iconsax.shopping_cart_copy,
                  label: l10n.clientAccountMyCart,
                  trailingText: cartCount > 0 ? '$cartCount' : null,
                  onTap: () => context.push(AppRoutes.cart),
                ),
                const _RowDivider(),
                _AccountRow(
                  icon: Iconsax.calendar_1_copy,
                  label: l10n.clientAccountBookings,
                  onTap: () => context.go(AppRoutes.bookings),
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
            // Preferences.
            _AccountCard(
              children: [
                _AccountRow(
                  icon: Iconsax.brush_1_copy,
                  label: l10n.appearance,
                  trailingText: themeModeLabel(l10n, currentThemeMode),
                  onTap: () => showThemeModePicker(context, ref),
                ),
                const _RowDivider(),
                _AccountRow(
                  icon: Iconsax.global_copy,
                  label: l10n.language,
                  trailingText: currentLanguage,
                  onTap: () => showLanguagePicker(context, ref),
                ),
                const _RowDivider(),
                _AccountRow(
                  icon: Iconsax.notification_copy,
                  label: l10n.notification,
                  onTap: () => context.push(AppRoutes.notificationSettings),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Support.
            _AccountCard(
              children: [
                _AccountRow(
                  icon: Iconsax.message_question_copy,
                  label: l10n.helpSupport,
                  onTap: () => context.push(AppRoutes.helpAndSupport),
                ),
              ],
            ),
            LogoutCard(onTap: () => showLogoutConfirmation(context, ref)),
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
    final colors = context.colors;
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return Row(
      children: [
        ClipOval(
          child: SizedBox(
            width: 60,
            height: 60,
            child: avatarUrl.trim().isEmpty
                ? Container(
                    color: colors.gold.withValues(alpha: 0.14),
                    alignment: Alignment.center,
                    child: Text(
                      initial,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: colors.gold,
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
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.clientAccountSubtitle,
                style: TextStyle(fontSize: 13, color: colors.muted),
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
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.colors.line),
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
    this.trailingText,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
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
                color: colors.gold.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 19, color: colors.gold),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: colors.text,
                ),
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: colors.muted,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Icon(
              Iconsax.arrow_right_3_copy,
              size: 18,
              color: colors.iconSecondary,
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Divider(height: 1, thickness: 1, color: context.colors.line),
    );
  }
}
