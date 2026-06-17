import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/providers/app_mode_provider.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../profile/presentation/providers/current_user_profile_provider.dart';
import '../../data/repositories/provider_account_repository.dart';
import '../../domain/service_categories.dart';

/// Become-a-provider onboarding (§B3). Collects the launch essentials — service
/// categories, a headline, and the (Bengaluru) service area — and registers the
/// provider facet via BecomeProvider. On success the account flips to a live
/// provider and switches into provider mode, landing on the dashboard home.
/// Portfolio, packages, and bio are edited later from the storefront.
class BecomeProviderScreen extends ConsumerStatefulWidget {
  const BecomeProviderScreen({super.key});

  @override
  ConsumerState<BecomeProviderScreen> createState() =>
      _BecomeProviderScreenState();
}

class _BecomeProviderScreenState extends ConsumerState<BecomeProviderScreen> {
  final Set<ServiceCategory> _selected = {};
  final TextEditingController _headlineController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _headlineController.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      _selected.isNotEmpty && _headlineController.text.trim().isNotEmpty;

  String _categoryLabel(ServiceCategory category) {
    final l10n = context.l10n;
    return switch (category) {
      ServiceCategory.makeup => l10n.categoryMakeup,
      ServiceCategory.decor => l10n.categoryDecor,
    };
  }

  Future<void> _submit() async {
    if (_submitting || !_canSubmit) return;
    setState(() => _submitting = true);
    final result = await ref
        .read(providerAccountRepositoryProvider)
        .becomeProvider(
          categoryIds: _selected.map((c) => c.id).toList(growable: false),
          headline: _headlineController.text.trim(),
        );
    if (!mounted) return;
    if (!result.isSuccess) {
      setState(() => _submitting = false);
      AppSnackbar.show(
        context,
        message: result.error ?? context.l10n.becomeProviderError,
      );
      return;
    }
    // The account now holds a live provider facet — refresh the cached user so
    // is_provider flips, then switch into provider mode and land on the
    // dashboard home.
    ref.invalidate(currentUserProfileProvider);
    await ref.read(appModeProvider.notifier).setMode(AppMode.provider);
    if (!mounted) return;
    AppSnackbar.show(context, message: context.l10n.becomeProviderSuccess);
    context.go(AppRoutes.feed);
  }

  void _cancel() {
    // Entered via push (settings) → pop back; via go (onboarding flow) → home.
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.feed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.becomeProviderTitle),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: _submitting ? null : _cancel,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Text(
              l10n.becomeProviderSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            _SectionLabel(text: l10n.becomeProviderCategoriesLabel),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final category in ServiceCategory.values)
                  _CategoryChip(
                    label: _categoryLabel(category),
                    icon: category.icon,
                    selected: _selected.contains(category),
                    onTap: _submitting
                        ? null
                        : () => setState(() {
                            if (!_selected.add(category)) {
                              _selected.remove(category);
                            }
                          }),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            _SectionLabel(text: l10n.becomeProviderHeadlineLabel),
            const SizedBox(height: 10),
            TextField(
              controller: _headlineController,
              enabled: !_submitting,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l10n.becomeProviderHeadlineHint,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            _InfoRow(
              icon: Iconsax.location_copy,
              text: l10n.becomeProviderServiceAreaNote(
                BangaloreServiceArea.city,
              ),
            ),
            const SizedBox(height: 10),
            _InfoRow(
              icon: Iconsax.shield_tick_copy,
              text: l10n.becomeProviderKycNote,
            ),
            const SizedBox(height: 28),
            VihiButton(
              text: l10n.becomeProviderCta,
              icon: Iconsax.briefcase_copy,
              isLoading: _submitting,
              onPressed: _canSubmit && !_submitting ? _submit : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return Material(
      color: selected
          ? AppColors.primary.withValues(alpha: 0.12)
          : AppColors.backgroundSecondary,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : AppColors.primary.withValues(alpha: 0.0),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 6),
                const Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
