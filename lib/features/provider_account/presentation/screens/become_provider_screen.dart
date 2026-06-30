import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/providers/app_mode_provider.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../../shared/widgets/location/shared_location_picker_screen.dart';
import '../../../../shared/widgets/location/shared_location_picker_types.dart';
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

  // Service area (drives discovery coverage + the per-provider booking gate).
  double? _centerLat;
  double? _centerLng;
  String _centerLabel = '';
  int _radiusKm = BangaloreServiceArea.defaultRadiusKm;

  @override
  void dispose() {
    _headlineController.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      _selected.isNotEmpty && _headlineController.text.trim().isNotEmpty;

  Future<void> _pickCenter() async {
    final seed = (_centerLat != null && _centerLng != null)
        ? SharedLocationPickerSeed(latitude: _centerLat!, longitude: _centerLng!)
        : null;
    final result = await Navigator.of(context).push<SharedLocationPickerResult>(
      MaterialPageRoute(
        builder: (_) => SharedLocationPickerScreen(
          args: SharedLocationPickerArgs.post(
            initialSelection: seed,
            titleOverride: 'Your base location',
            confirmActionLabelOverride: 'Use this as my base',
          ),
        ),
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _centerLat = result.latitude;
      _centerLng = result.longitude;
      _centerLabel = result.localityDisplayLabel.trim().isNotEmpty
          ? result.localityDisplayLabel.trim()
          : result.preciseDisplayLabel.trim();
    });
  }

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
          centerLat: _centerLat ?? BangaloreServiceArea.centerLat,
          centerLng: _centerLng ?? BangaloreServiceArea.centerLng,
          radiusKm: _radiusKm,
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
    final colors = context.colors;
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
                color: colors.textSecondary,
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
            const SizedBox(height: 24),
            _SectionLabel(text: 'Service area'),
            const SizedBox(height: 10),
            _ServiceAreaCard(
              label: _centerLabel,
              onTap: _submitting ? null : _pickCenter,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'Travel radius',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  '$_radiusKm km',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
            Slider(
              value: _radiusKm.toDouble().clamp(2, 30),
              min: 2,
              max: 30,
              divisions: 28,
              label: '$_radiusKm km',
              activeColor: colors.primary,
              onChanged: _submitting
                  ? null
                  : (v) => setState(() => _radiusKm = v.round()),
            ),
            const SizedBox(height: 8),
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
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: context.colors.textPrimary,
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
    final colors = context.colors;
    final color = selected ? colors.primary : colors.textSecondary;
    return Material(
      color: selected
          ? colors.primary.withValues(alpha: 0.12)
          : colors.backgroundSecondary,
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
                  ? colors.primary
                  : colors.primary.withValues(alpha: 0.0),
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
                  color: selected ? colors.primary : colors.textPrimary,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 6),
                Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: colors.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceAreaCard extends StatelessWidget {
  const _ServiceAreaCard({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasCenter = label.trim().isNotEmpty;
    return Material(
      color: colors.backgroundSecondary,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: colors.border, width: 1),
          ),
          child: Row(
            children: [
              Icon(Iconsax.location_copy,
                  size: 22, color: colors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasCenter ? 'Base location set' : 'Set your base location',
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasCenter
                          ? label
                          : 'Pros within your travel radius see your services.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: colors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: colors.textSecondary),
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
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: colors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              color: colors.textSecondary,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
