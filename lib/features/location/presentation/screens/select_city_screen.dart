import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../data/active_location_repository.dart';
import '../pick_location_flow.dart';
import '../providers/active_location_provider.dart';

/// Delivery-style location chooser (Swiggy/Zomato shape): precise location
/// first — "Use current location" + an address search field that open the map
/// picker (which owns permission/GPS) — with the served-city list demoted to
/// small "Cities we serve" chips. Reached via the router gate when no active
/// location has been chosen, or pushed with [isChange] to switch location later.
class SelectCityScreen extends ConsumerStatefulWidget {
  const SelectCityScreen({super.key, this.isChange = false});

  /// True when the user opened this deliberately to change their location (so we
  /// show a back affordance and pop instead of forcing a choice).
  final bool isChange;

  @override
  ConsumerState<SelectCityScreen> createState() => _SelectCityScreenState();
}

class _SelectCityScreenState extends ConsumerState<SelectCityScreen> {
  bool _locating = false;

  Future<void> _chooseCity(userv1.ServedArea area) async {
    final label = area.displayName.trim().isNotEmpty
        ? area.displayName.trim()
        : area.city.trim();
    await ref.read(activeLocationProvider.notifier).setActive(
          ActiveLocation(
            city: area.city.trim(),
            displayLabel: label,
            lat: area.centerLat,
            lng: area.centerLng,
            areaId: area.id,
            serviced: true,
            source: ActiveLocationSource.cityCard,
          ),
        );
    _leave();
  }

  /// Leave once a location is COMMITTED (a pick that called `setActive`).
  ///
  /// A successful pick always lands on Home with the new active location, so we
  /// navigate there deterministically for both entry points (first-launch gate
  /// and the home-header "change" push). This is intentionally NOT a `pop()`:
  /// the `setActive` that precedes every call here fires the router's
  /// `refreshListenable`, which re-resolves the pushed `/select-city?change=1`
  /// route and leaves an imperative `pop()` unable to close the screen (it stays
  /// put). A single `go` sidesteps that race entirely. Backing out WITHOUT
  /// committing still uses `pop()` (the AppBar back button) — that path fires no
  /// refresh, so the pop is reliable.
  void _leave() {
    if (!mounted) return;
    context.go(AppRoutes.home);
  }

  /// Open the shared map picker (it owns permission + GPS + Places search) and
  /// commit the precise result as the active location. The pick is always
  /// honored; an unserved area is reflected as state (home shows a banner), not
  /// refused here.
  Future<void> _openPicker() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final outcome = await pickLocationViaMap(context, ref);
      if (!mounted) return;
      if (outcome.isPicked) {
        await ref
            .read(activeLocationProvider.notifier)
            .setActive(outcome.location!);
        _leave();
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final areasAsync = ref.watch(servedAreasProvider);
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.pagePaddingHorizontal,
            widget.isChange ? 8 : 32,
            AppSpacing.pagePaddingHorizontal,
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.isChange) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go(AppRoutes.home),
                    icon: Icon(Icons.arrow_back_rounded,
                        color: colors.text),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                'Set your location',
                style: TextStyle(
                  fontSize: 30,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Find beauty pros who serve your exact address.',
                style: TextStyle(fontSize: 15, color: colors.muted),
              ),
              const SizedBox(height: 28),
              VihiButton(
                text: 'Use current location',
                icon: Icons.my_location_rounded,
                isLoading: _locating,
                onPressed: _openPicker,
              ),
              const SizedBox(height: 14),
              _SearchField(onTap: _locating ? null : _openPicker),
              const SizedBox(height: 28),
              areasAsync.maybeWhen(
                data: (areas) => areas.isEmpty
                    ? const SizedBox.shrink()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CITIES WE SERVE',
                            style: TextStyle(
                              fontSize: 11,
                              letterSpacing: 1.1,
                              fontWeight: FontWeight.w700,
                              color: colors.muted,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (final a in areas)
                                _CityChip(
                                  area: a,
                                  onTap: () => _chooseCity(a),
                                ),
                            ],
                          ),
                        ],
                      ),
                orElse: () => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A tappable, search-styled affordance that opens the full map picker.
class _SearchField extends StatelessWidget {
  const _SearchField({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return VihiPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: colors.line),
        ),
        child: Row(
          children: [
            Icon(Icons.search_rounded, size: 20, color: colors.gold),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Search for your area, street…',
                style: TextStyle(color: colors.muted, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A small served-city chip (demoted secondary path). Tapping sets a city-center
/// (coarse) active location.
class _CityChip extends StatelessWidget {
  const _CityChip({required this.area, required this.onTap});

  final userv1.ServedArea area;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = area.displayName.trim().isNotEmpty
        ? area.displayName.trim()
        : area.city.trim();
    return VihiPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          border: Border.all(color: colors.lineStrong),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_city_rounded,
                size: 16, color: colors.gold),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: colors.text,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
