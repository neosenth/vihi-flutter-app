import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/vihi_progress_indicator.dart';
import '../../../../shared/widgets/vihi/vihi_pill_button.dart';
import '../../../../shared/widgets/location/shared_location_picker_screen.dart';
import '../../../../shared/widgets/location/shared_location_picker_types.dart';
import '../../../profile/presentation/providers/current_user_profile_provider.dart';
import '../../../verification/presentation/providers/identity_verification_provider.dart';
import '../../data/repositories/provider_account_repository.dart';
import '../../domain/service_categories.dart';

/// The 3-page "your details" flow (Services → Headline → Work area). One focused
/// screen per page with a progress bar and a single Continue button; each page
/// saves its field incrementally to the server draft so the journey resumes
/// where the user left off. Opens at [initialPage] (0 services / 1 headline /
/// 2 area). The last page pops back to the journey hub.
class BecomeProDetailsFlow extends ConsumerStatefulWidget {
  const BecomeProDetailsFlow({super.key, this.initialPage = 0});

  /// 0 = services, 1 = headline, 2 = work area.
  final int initialPage;

  @override
  ConsumerState<BecomeProDetailsFlow> createState() =>
      _BecomeProDetailsFlowState();
}

class _BecomeProDetailsFlowState extends ConsumerState<BecomeProDetailsFlow> {
  static const _pageCount = 3;

  late final PageController _controller;
  late int _page;
  bool _saving = false;

  // Latest saved draft — chained between page saves so each Upsert merges onto
  // the freshest server profile without racing the cache invalidation.
  userv1.ProviderProfile? _draft;

  final Set<ServiceCategory> _selected = {};
  final TextEditingController _headline = TextEditingController();
  double? _centerLat;
  double? _centerLng;
  String _centerLabel = '';
  int _radiusKm = BangaloreServiceArea.defaultRadiusKm;

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage.clamp(0, _pageCount - 1);
    _controller = PageController(initialPage: _page);
    _seedFromDraft();
  }

  void _seedFromDraft() {
    final user = ref.read(currentUserProfileProvider).asData?.value;
    final p = (user != null && user.hasProviderProfile())
        ? user.providerProfile
        : null;
    if (p == null) return;
    _draft = p;
    _headline.text = p.headline;
    for (final c in ServiceCategory.values) {
      if (p.categoryIds.contains(c.id)) _selected.add(c);
    }
    if (p.hasServiceArea() &&
        (p.serviceArea.centerLat != 0 || p.serviceArea.centerLng != 0)) {
      _centerLat = p.serviceArea.centerLat;
      _centerLng = p.serviceArea.centerLng;
      _centerLabel = p.serviceArea.city;
      if (p.serviceArea.radiusKm > 0) _radiusKm = p.serviceArea.radiusKm;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _headline.dispose();
    super.dispose();
  }

  bool get _canContinue => switch (_page) {
        0 => _selected.isNotEmpty,
        1 => _headline.text.trim().isNotEmpty,
        _ => true, // area always has a sensible default
      };

  String _categoryLabel(ServiceCategory c) => switch (c) {
        ServiceCategory.hair => context.l10n.categoryHair,
        ServiceCategory.salon => context.l10n.categorySalon,
        ServiceCategory.spa => context.l10n.categorySpa,
        ServiceCategory.makeup => context.l10n.categoryMakeup,
      };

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

  /// Saves the current page's field, then advances (or pops on the last page).
  Future<void> _continue() async {
    if (_saving || !_canContinue) return;
    setState(() => _saving = true);
    final repo = ref.read(providerAccountRepositoryProvider);

    final ProviderAccountResult<userv1.ProviderProfile> result;
    switch (_page) {
      case 0:
        result = await repo.saveDraft(
          existing: _draft,
          categoryIds: _selected.map((c) => c.id).toList(growable: false),
        );
      case 1:
        result = await repo.saveDraft(
          existing: _draft,
          headline: _headline.text.trim(),
        );
      default:
        result = await repo.saveDraft(
          existing: _draft,
          serviceArea: (
            city: BangaloreServiceArea.city,
            centerLat: _centerLat ?? BangaloreServiceArea.centerLat,
            centerLng: _centerLng ?? BangaloreServiceArea.centerLng,
            radiusKm: _radiusKm,
          ),
        );
    }
    if (!mounted) return;
    if (!result.isSuccess) {
      setState(() => _saving = false);
      AppSnackbar.show(
        context,
        message: result.error ?? context.l10n.providerStepSaveError,
      );
      return;
    }
    _draft = result.data;
    // Keep the hub + journey provider in sync with the saved progress (bust the
    // cache so the change surfaces immediately, not after the 20-min TTL).
    await refreshCurrentUserProfile(ref);
    if (!mounted) return;
    setState(() => _saving = false);

    if (_page >= _pageCount - 1) {
      // Details done — flow straight into identity verification (the natural
      // next step), replacing this wizard so Back returns to the journey hub.
      final v = ref.read(identityVerificationProvider);
      if (!v.selfieVerified) {
        context.pushReplacement(AppRoutes.selfieVerification);
      } else if (!v.governmentIdVerified) {
        context.pushReplacement(AppRoutes.governmentIdVerification);
      } else if (context.canPop()) {
        context.pop();
      }
      return;
    }
    setState(() => _page += 1);
    _controller.animateToPage(
      _page,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    if (_saving) return;
    if (_page > 0) {
      setState(() => _page -= 1);
      _controller.animateToPage(
        _page,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    } else if (context.canPop()) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 20, 6),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: _saving ? null : _back,
                  ),
                  Expanded(
                    child: VihiProgressIndicator(
                      totalSteps: _pageCount,
                      currentStep: _page,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _servicesPage(),
                  _headlinePage(),
                  _areaPage(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: VihiPillButton(
                label: context.l10n.providerStepContinue,
                full: true,
                loading: _saving,
                onPressed: _canContinue ? _continue : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepBody({
    required String title,
    required String help,
    required Widget child,
  }) {
    final colors = context.colors;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      children: [
        Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          help,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 24),
        child,
      ],
    );
  }

  Widget _servicesPage() {
    return _stepBody(
      title: context.l10n.providerStepServicesTitle,
      help: context.l10n.providerStepServicesHelp,
      child: Column(
        children: [
          for (final c in ServiceCategory.values) ...[
            _CategoryCard(
              label: _categoryLabel(c),
              icon: c.icon,
              selected: _selected.contains(c),
              onTap: () => setState(() {
                if (!_selected.add(c)) _selected.remove(c);
              }),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _headlinePage() {
    final colors = context.colors;
    return _stepBody(
      title: context.l10n.providerStepHeadlineTitle,
      help: context.l10n.providerStepHeadlineHelp,
      child: TextField(
        controller: _headline,
        enabled: !_saving,
        maxLength: 80,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: context.l10n.becomeProviderHeadlineHint,
          filled: true,
          fillColor: colors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            borderSide: BorderSide(color: colors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            borderSide: BorderSide(color: colors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            borderSide: BorderSide(color: colors.primary, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _areaPage() {
    final colors = context.colors;
    return _stepBody(
      title: context.l10n.providerStepAreaTitle,
      help: context.l10n.providerStepAreaHelp,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ServiceAreaCard(label: _centerLabel, onTap: _saving ? null : _pickCenter),
          const SizedBox(height: 20),
          Text(
            context.l10n.providerStepAreaWithin(_radiusKm),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colors.primary,
            ),
          ),
          Slider(
            value: _radiusKm.toDouble().clamp(2, 30),
            min: 2,
            max: 30,
            divisions: 28,
            label: '$_radiusKm km',
            activeColor: colors.primary,
            onChanged: _saving
                ? null
                : (v) => setState(() => _radiusKm = v.round()),
          ),
        ],
      ),
    );
  }
}

/// A full-width tappable service card (Services step).
class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected
          ? colors.primary.withValues(alpha: 0.12)
          : colors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(
              color: selected ? colors.primary : colors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 24, color: selected ? colors.primary : colors.textSecondary),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? colors.primary : colors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tappable base-location card (Work-area step). Salvaged from the old form.
class _ServiceAreaCard extends StatelessWidget {
  const _ServiceAreaCard({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasCenter = label.trim().isNotEmpty;
    return Material(
      color: colors.surface,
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
              Icon(Iconsax.location_copy, size: 22, color: colors.primary),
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
                          : 'Tap to drop a pin where you’re based.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: colors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
