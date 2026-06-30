import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi/vihi_sheet.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../data/active_location_repository.dart';
import '../pick_location_flow.dart';
import '../providers/active_location_provider.dart';

/// Opens the home-header location switcher: active city, saved addresses,
/// "use current location", "add new address", and "change city".
///
/// [context] is the caller's (home) context — it outlives the sheet, so we use
/// it for any GoRouter navigation that happens AFTER the sheet is dismissed.
Future<void> showLocationSwitcher(BuildContext context) {
  return showVihiSheet<void>(
    context: context,
    title: 'Your location',
    builder: (_) => _LocationSwitcher(rootContext: context),
  );
}

class _LocationSwitcher extends ConsumerStatefulWidget {
  const _LocationSwitcher({required this.rootContext});

  /// The home context — valid after this sheet pops (used for navigation).
  final BuildContext rootContext;

  @override
  ConsumerState<_LocationSwitcher> createState() => _LocationSwitcherState();
}

class _LocationSwitcherState extends ConsumerState<_LocationSwitcher> {
  bool _locating = false;

  void _dismiss() => Navigator.of(context).pop();

  /// Close the sheet, then navigate on the still-mounted home context.
  void _dismissThen(String route) {
    _dismiss();
    widget.rootContext.push(route);
  }

  Future<void> _useCurrentLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      // The map picker (pushed over this sheet) owns the permission + GPS flow.
      // The pick is always honored; if we don't serve it yet, Home shows a
      // "not in your area" banner rather than refusing the choice.
      final outcome = await pickLocationViaMap(context, ref);
      if (!mounted) return;
      if (outcome.isPicked) {
        await ref
            .read(activeLocationProvider.notifier)
            .setActive(outcome.location!);
        if (mounted) _dismiss();
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _selectAddress(userv1.ClientAddress a) async {
    final label = a.label.trim().isNotEmpty
        ? a.label.trim()
        : [a.area, a.city].where((s) => s.trim().isNotEmpty).join(', ');
    await ref.read(activeLocationProvider.notifier).setActive(
          ActiveLocation(
            city: a.city.trim(),
            displayLabel: label.isNotEmpty ? label : a.city.trim(),
            lat: a.lat,
            lng: a.lng,
            areaId: '',
            serviced: true,
            // A saved address is a precise point, not a coarse city centroid.
            source: ActiveLocationSource.currentLocation,
          ),
        );
    if (mounted) _dismiss();
  }

  @override
  Widget build(BuildContext context) {
    final addresses =
        ref.watch(clientAddressesProvider).asData?.value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActionTile(
          icon: Icons.my_location_rounded,
          label: 'Use current location',
          loading: _locating,
          onTap: _useCurrentLocation,
        ),
        _ActionTile(
          icon: Icons.search_rounded,
          label: 'Search a different area',
          onTap: () => _dismissThen('${AppRoutes.selectCity}?change=1'),
        ),
        if (addresses.isNotEmpty) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Text(
              'SAVED ADDRESSES',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700,
                color: context.colors.muted,
              ),
            ),
          ),
          ...addresses.map(
            (a) => _ActionTile(
              icon: Icons.place_outlined,
              label: a.label.trim().isNotEmpty ? a.label.trim() : a.city,
              subtitle:
                  [a.line1, a.area].where((s) => s.trim().isNotEmpty).join(', '),
              onTap: () => _selectAddress(a),
            ),
          ),
        ],
        const SizedBox(height: 8),
        _ActionTile(
          icon: Icons.add_location_alt_outlined,
          label: 'Add new address',
          onTap: () => _dismissThen(AppRoutes.addressEdit),
        ),
        if (addresses.isNotEmpty)
          _ActionTile(
            icon: Icons.bookmark_outline_rounded,
            label: 'Manage addresses',
            onTap: () => _dismissThen(AppRoutes.addresses),
          ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.loading = false,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: loading ? null : onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
          child: Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: loading
                    ? CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.gold,
                      )
                    : Icon(icon, size: 22, color: colors.gold),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: colors.muted, fontSize: 13),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
