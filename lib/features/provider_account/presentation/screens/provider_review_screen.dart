import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/vihi/vihi_pill_button.dart';
import '../../../profile/presentation/providers/current_user_profile_provider.dart';
import '../../../verification/presentation/providers/identity_verification_provider.dart';
import '../../data/repositories/provider_account_repository.dart';
import '../../domain/service_categories.dart';

/// The final review-and-submit step. Everything is already saved by the wizard
/// + verification flows; this just shows a summary with edit links and submits
/// the application for admin review.
class ProviderReviewScreen extends ConsumerStatefulWidget {
  const ProviderReviewScreen({super.key});

  @override
  ConsumerState<ProviderReviewScreen> createState() =>
      _ProviderReviewScreenState();
}

class _ProviderReviewScreenState extends ConsumerState<ProviderReviewScreen> {
  bool _submitting = false;

  String _categoryLabel(ServiceCategory c) => switch (c) {
        ServiceCategory.hair => context.l10n.categoryHair,
        ServiceCategory.salon => context.l10n.categorySalon,
        ServiceCategory.spa => context.l10n.categorySpa,
        ServiceCategory.makeup => context.l10n.categoryMakeup,
      };

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    final result =
        await ref.read(providerAccountRepositoryProvider).submitProviderApplication();
    if (!mounted) return;
    if (!result.isSuccess) {
      setState(() => _submitting = false);
      AppSnackbar.show(
        context,
        message: result.error ?? context.l10n.becomeProviderError,
      );
      return;
    }
    await refreshCurrentUserProfile(ref);
    if (!mounted) return;
    AppSnackbar.show(context, message: context.l10n.becomeProviderSubmitted);
    if (context.canPop()) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colors;
    final user = ref.watch(currentUserProfileProvider).asData?.value;
    final profile =
        (user != null && user.hasProviderProfile()) ? user.providerProfile : null;
    final verification = ref.watch(identityVerificationProvider);

    final categories = ServiceCategory.values
        .where((c) => profile?.categoryIds.contains(c.id) ?? false)
        .map(_categoryLabel)
        .toList();
    final headline = profile?.headline.trim() ?? '';
    final area = profile?.hasServiceArea() ?? false ? profile!.serviceArea : null;

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        backgroundColor: colors.bg,
        title: Text(l10n.providerReviewTitle),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text(
                    l10n.providerReviewHelp,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _ReviewCard(
                    label: l10n.providerReviewServices,
                    value: categories.isEmpty ? '—' : categories.join(' · '),
                    onEdit: () =>
                        context.push('${AppRoutes.becomeProviderDetails}?page=0'),
                  ),
                  _ReviewCard(
                    label: l10n.providerReviewHeadline,
                    value: headline.isEmpty ? '—' : headline,
                    onEdit: () =>
                        context.push('${AppRoutes.becomeProviderDetails}?page=1'),
                  ),
                  _ReviewCard(
                    label: l10n.providerReviewArea,
                    value: area == null
                        ? '—'
                        : '${area.city} · ${area.radiusKm} km',
                    onEdit: () =>
                        context.push('${AppRoutes.becomeProviderDetails}?page=2'),
                  ),
                  const SizedBox(height: 8),
                  _IdentityRow(
                    label: l10n.providerReviewSelfieDone,
                    done: verification.selfieVerified,
                  ),
                  _IdentityRow(
                    label: l10n.providerReviewAadhaarDone,
                    done: verification.governmentIdVerified,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: VihiPillButton(
                label: l10n.becomeProviderSubmitCta,
                icon: Iconsax.tick_circle_copy,
                full: true,
                loading: _submitting,
                onPressed: _submitting ? null : _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.label,
    required this.value,
    required this.onEdit,
  });

  final String label;
  final String value;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onEdit,
            style: TextButton.styleFrom(foregroundColor: colors.gold),
            child: Text(context.l10n.providerReviewEdit),
          ),
        ],
      ),
    );
  }
}

class _IdentityRow extends StatelessWidget {
  const _IdentityRow({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            size: 20,
            color: done ? colors.success : colors.textTertiary,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
