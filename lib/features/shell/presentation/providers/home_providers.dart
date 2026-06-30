import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/viewer_location_coordinator.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../location/presentation/providers/active_location_provider.dart';

/// The city shown in the home header. Resolution order (each tier falls back to
/// the next, so the header is never blank):
///   0. the user's chosen active-location preference (first-launch city picker)
///   1. `CheckServiceability(lat,lng).city` for the device's last-known location
///   2. the backend `HomeConfig.default_city`
///   3. the hard-coded "Bengaluru"
///
/// Uses the cached last-known position (no new permission prompt); when none is
/// available it simply shows the configured default.
final headerCityProvider = FutureProvider.autoDispose<String>((ref) async {
  // Tier 0: the user's explicit choice from the first-launch picker / switcher.
  final active = ref.watch(activeLocationProvider).asData?.value.active;
  if (active != null) {
    final label = active.displayLabel.trim().isNotEmpty
        ? active.displayLabel.trim()
        : active.city.trim();
    if (label.isNotEmpty) return label;
  }

  // Fallback chain (config default → hard default).
  var fallback = 'Bengaluru';
  final cfgCity =
      ref.watch(homeBannersProvider).asData?.value.config.defaultCity ?? '';
  if (cfgCity.trim().isNotEmpty) fallback = cfgCity.trim();

  // Cached last-known position; getLastKnownPosition never prompts and returns
  // null when unavailable / permission not granted.
  final pos = await ref
      .read(viewerLocationDeviceClientProvider)
      .getLastKnownPosition()
      .catchError((_) => null);
  if (pos == null) return fallback;

  try {
    final res = await ref.read(
      serviceabilityProvider((
        lat: pos.latitude,
        lng: pos.longitude,
      )).future,
    );
    if (res.city.trim().isNotEmpty) return res.city.trim();
  } catch (_) {
    // Serviceability unavailable — fall through to the default.
  }
  return fallback;
});
