import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../../shared/widgets/location/shared_location_picker_screen.dart';
import '../../../../shared/widgets/location/shared_location_picker_types.dart';
import '../../../profile/presentation/providers/current_user_profile_provider.dart';
import '../../data/repositories/provider_account_repository.dart';

/// Service-area editor (pro Profile → Service area): base-location pin +
/// travel-radius slider, saved onto the provider profile. Same coverage model
/// as become-a-pro authoring — discovery + booking respect this radius.
class ProServiceAreaScreen extends ConsumerStatefulWidget {
  const ProServiceAreaScreen({super.key});

  @override
  ConsumerState<ProServiceAreaScreen> createState() =>
      _ProServiceAreaScreenState();
}

class _ProServiceAreaScreenState extends ConsumerState<ProServiceAreaScreen> {
  double? _centerLat;
  double? _centerLng;
  String _centerLabel = '';
  String _city = BangaloreServiceArea.city;
  int _radiusKm = BangaloreServiceArea.defaultRadiusKm;
  bool _seeded = false;
  bool _saving = false;

  void _seed() {
    if (_seeded) return;
    final user = ref.read(currentUserProfileProvider).asData?.value;
    final p = (user != null && user.hasProviderProfile())
        ? user.providerProfile
        : null;
    if (p == null || !p.hasServiceArea()) return;
    _seeded = true;
    final area = p.serviceArea;
    if (area.city.isNotEmpty) _city = area.city;
    if (area.centerLat != 0 || area.centerLng != 0) {
      _centerLat = area.centerLat;
      _centerLng = area.centerLng;
      _centerLabel = area.city;
    }
    if (area.radiusKm > 0) _radiusKm = area.radiusKm;
  }

  Future<void> _pickCenter() async {
    final seed = (_centerLat != null && _centerLng != null)
        ? SharedLocationPickerSeed(latitude: _centerLat!, longitude: _centerLng!)
        : null;
    final result = await Navigator.of(context).push<SharedLocationPickerResult>(
      MaterialPageRoute(
        builder: (_) => SharedLocationPickerScreen(
          args: SharedLocationPickerArgs.post(
            initialSelection: seed,
            titleOverride: context.l10n.proServiceAreaPickerTitle,
            confirmActionLabelOverride: context.l10n.proServiceAreaPickerCta,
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

  Future<void> _save() async {
    setState(() => _saving = true);
    final user = ref.read(currentUserProfileProvider).asData?.value;
    final existing = (user != null && user.hasProviderProfile())
        ? user.providerProfile
        : null;
    final r = await ref.read(providerAccountRepositoryProvider).saveDraft(
          existing: existing,
          serviceArea: (
            city: _city,
            centerLat: _centerLat ?? BangaloreServiceArea.centerLat,
            centerLng: _centerLng ?? BangaloreServiceArea.centerLng,
            radiusKm: _radiusKm,
          ),
        );
    if (!mounted) return;
    if (!r.isSuccess) {
      setState(() => _saving = false);
      AppSnackbar.show(
        context,
        message: r.error ?? context.l10n.proServiceAreaSaveFailed,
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
    final colors = context.colors;
    final l10n = context.l10n;
    final hasCenter = _centerLabel.trim().isNotEmpty;
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        backgroundColor: colors.bg,
        elevation: 0,
        title: Text(l10n.proProfileServiceArea),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Text(
            l10n.proServiceAreaSubtitle,
            style: TextStyle(fontSize: 12.5, color: colors.muted),
          ),
          const SizedBox(height: 16),
          Material(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            child: InkWell(
              onTap: _saving ? null : _pickCenter,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: colors.line, width: 1),
                ),
                child: Row(
                  children: [
                    Icon(Iconsax.location_copy, size: 22, color: colors.gold),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hasCenter
                                ? l10n.proServiceAreaBaseSet
                                : l10n.proServiceAreaBaseUnset,
                            style: TextStyle(
                              color: colors.text,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            hasCenter ? _centerLabel : l10n.proServiceAreaBaseHint,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                TextStyle(color: colors.muted, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: colors.muted),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            l10n.proServiceAreaRadius(_radiusKm),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colors.gold,
            ),
          ),
          Slider(
            value: _radiusKm.toDouble().clamp(2, 30),
            min: 2,
            max: 30,
            divisions: 28,
            label: '$_radiusKm km',
            activeColor: colors.gold,
            onChanged:
                _saving ? null : (v) => setState(() => _radiusKm = v.round()),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.proServiceAreaRadiusHint,
            style: TextStyle(fontSize: 12.5, color: colors.muted, height: 1.4),
          ),
          const SizedBox(height: 26),
          VihiPillButton(
            label: l10n.proServiceAreaSave,
            full: true,
            size: VihiPillButtonSize.lg,
            loading: _saving,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
