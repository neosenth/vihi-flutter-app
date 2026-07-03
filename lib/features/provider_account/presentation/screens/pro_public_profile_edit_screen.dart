import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../profile/presentation/providers/current_user_profile_provider.dart';
import '../../data/repositories/provider_account_repository.dart';
import '../../domain/service_categories.dart';

/// Edit-public-profile (pro Profile → Edit public profile): the provider-facet
/// fields clients see on the storefront — headline, About and specialties.
/// Photo + name edit stays on the shared Edit-profile screen (linked row).
class ProPublicProfileEditScreen extends ConsumerStatefulWidget {
  const ProPublicProfileEditScreen({super.key});

  @override
  ConsumerState<ProPublicProfileEditScreen> createState() =>
      _ProPublicProfileEditScreenState();
}

class _ProPublicProfileEditScreenState
    extends ConsumerState<ProPublicProfileEditScreen> {
  final _headline = TextEditingController();
  final _about = TextEditingController();
  final Set<ServiceCategory> _selected = {};
  bool _seeded = false;
  bool _saving = false;

  @override
  void dispose() {
    _headline.dispose();
    _about.dispose();
    super.dispose();
  }

  void _seed() {
    if (_seeded) return;
    final user = ref.read(currentUserProfileProvider).asData?.value;
    final p = (user != null && user.hasProviderProfile())
        ? user.providerProfile
        : null;
    if (p == null) return;
    _seeded = true;
    _headline.text = p.headline;
    _about.text = p.bioLong;
    for (final c in ServiceCategory.values) {
      if (p.categoryIds.contains(c.id)) _selected.add(c);
    }
  }

  String _categoryLabel(ServiceCategory c) => switch (c) {
        ServiceCategory.hair => context.l10n.categoryHair,
        ServiceCategory.salon => context.l10n.categorySalon,
        ServiceCategory.spa => context.l10n.categorySpa,
        ServiceCategory.makeup => context.l10n.categoryMakeup,
      };

  Future<void> _save() async {
    final user = ref.read(currentUserProfileProvider).asData?.value;
    final existing = (user != null && user.hasProviderProfile())
        ? user.providerProfile
        : null;
    if (existing == null) return;
    setState(() => _saving = true);
    final profile = userv1.ProviderProfile()
      ..mergeFromMessage(existing)
      ..headline = _headline.text.trim()
      ..bioLong = _about.text.trim();
    profile.categoryIds
      ..clear()
      ..addAll(_selected.map((c) => c.id));
    final r = await ref
        .read(providerAccountRepositoryProvider)
        .upsertProviderProfile(profile);
    if (!mounted) return;
    if (!r.isSuccess) {
      setState(() => _saving = false);
      AppSnackbar.show(
        context,
        message: r.error ?? context.l10n.proPublicProfileSaveFailed,
      );
      return;
    }
    await refreshCurrentUserProfile(ref);
    if (!mounted) return;
    setState(() => _saving = false);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    _seed();
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final l10n = context.l10n;
    final user = ref.watch(currentUserProfileProvider).asData?.value;

    InputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          borderSide: BorderSide(color: c, width: w),
        );

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        backgroundColor: colors.bg,
        elevation: 0,
        title: Text(l10n.proProfileEditPublicProfile),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          // Avatar + name live on the shared account edit screen — one source
          // of truth for identity fields across client and pro surfaces.
          Material(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            child: InkWell(
              onTap: () => context.push(AppRoutes.editProfile),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: colors.line, width: 1),
                ),
                child: Row(
                  children: [
                    VihiProAvatar(
                      name: user?.firstName ?? '',
                      imageUrl: user?.avatarUrl ?? '',
                      size: 44,
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Text(
                        l10n.proPublicProfilePhotoName,
                        style: TextStyle(
                          fontFamily: scheme.bodyFontFamily,
                          fontFamilyFallback: scheme.fontFamilyFallback,
                          fontWeight: FontWeight.w600,
                          fontSize: 14.5,
                          color: colors.text,
                        ),
                      ),
                    ),
                    Icon(Iconsax.edit_copy, size: 18, color: colors.muted),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          _Label(text: l10n.proPublicProfileHeadline),
          TextField(
            controller: _headline,
            enabled: !_saving,
            maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l10n.becomeProviderHeadlineHint,
              filled: true,
              fillColor: colors.surface,
              border: border(colors.line),
              enabledBorder: border(colors.line),
              focusedBorder: border(colors.gold, 1.5),
            ),
          ),
          const SizedBox(height: 14),
          _Label(text: l10n.proPublicProfileAbout),
          TextField(
            controller: _about,
            enabled: !_saving,
            maxLines: 5,
            maxLength: 600,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l10n.proPublicProfileAboutHint,
              filled: true,
              fillColor: colors.surface,
              border: border(colors.line),
              enabledBorder: border(colors.line),
              focusedBorder: border(colors.gold, 1.5),
            ),
          ),
          const SizedBox(height: 14),
          _Label(text: l10n.proPublicProfileSpecialties),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: [
              for (final c in ServiceCategory.values)
                VihiChip(
                  label: _categoryLabel(c),
                  active: _selected.contains(c),
                  onTap: _saving
                      ? null
                      : () => setState(() {
                            if (!_selected.add(c)) _selected.remove(c);
                          }),
                ),
            ],
          ),
          const SizedBox(height: 28),
          VihiPillButton(
            label: l10n.proPublicProfileSave,
            full: true,
            size: VihiPillButtonSize.lg,
            loading: _saving,
            onPressed:
                (_saving || _selected.isEmpty) ? null : _save,
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontFamily: scheme.bodyFontFamily,
          fontFamilyFallback: scheme.fontFamilyFallback,
          fontWeight: FontWeight.w700,
          fontSize: 12,
          letterSpacing: 1,
          color: context.colors.muted,
        ),
      ),
    );
  }
}
