import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/providers/app_mode_provider.dart';
import '../../../../shared/widgets/vihi_button.dart';

/// One-time celebratory welcome shown the first time an approved provider
/// switches into pro mode. Its CTA marks the welcome seen, flips the account
/// into provider mode (the shell swaps to the pro dashboard), and dismisses.
/// Later switches skip this and go straight to the dashboard.
class ProviderWelcomeScreen extends ConsumerWidget {
  const ProviderWelcomeScreen({super.key});

  Future<void> _enterProMode(BuildContext context, WidgetRef ref) async {
    await ref.read(proWelcomeSeenProvider.notifier).markSeen();
    await ref.read(appModeProvider.notifier).setMode(AppMode.provider);
    if (!context.mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Container(
                width: 84,
                height: 84,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.gold,
                  boxShadow: [
                    BoxShadow(
                      color: colors.goldGlow.withValues(alpha: 0.5),
                      blurRadius: 32,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(Iconsax.crown_1_copy, size: 40, color: colors.onGold),
              ),
              const SizedBox(height: 28),
              Text(
                l10n.providerWelcomeEyebrow,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: colors.gold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.providerWelcomeTitle,
                style: TextStyle(
                  fontSize: 30,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.providerWelcomeBody,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.45,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              _NextStep(
                icon: Iconsax.calendar_copy,
                text: l10n.providerWelcomeStepAvailability,
              ),
              const SizedBox(height: 12),
              _NextStep(
                icon: Iconsax.box_copy,
                text: l10n.providerWelcomeStepPackages,
              ),
              const SizedBox(height: 12),
              _NextStep(
                icon: Iconsax.shop_copy,
                text: l10n.providerWelcomeStepStorefront,
              ),
              const Spacer(),
              VihiButton(
                text: l10n.providerWelcomeCta,
                icon: Iconsax.arrow_right_3_copy,
                onPressed: () => _enterProMode(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NextStep extends StatelessWidget {
  const _NextStep({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.gold.withValues(alpha: 0.12),
          ),
          child: Icon(icon, size: 18, color: colors.gold),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
