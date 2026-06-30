import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_button.dart';

/// Logged-out empty state for guest-mode tabs (Bookings / Account). Renders a
/// short message + a "Log in or sign up" CTA that routes to the auth flow. Used
/// so guest tabs never eagerly watch auth-required providers (decision D3).
class GuestSignInPanel extends StatelessWidget {
  const GuestSignInPanel({
    super.key,
    required this.title,
    required this.message,
    this.icon = Iconsax.user,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.pagePaddingHorizontal,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: colors.muted),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.text,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.muted,
                height: 1.45,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            VihiButton(
              text: context.l10n.logInOrSignUp,
              onPressed: () => context.push(AppRoutes.phone),
            ),
          ],
        ),
      ),
    );
  }
}
