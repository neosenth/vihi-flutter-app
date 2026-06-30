import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/location/shared_location_picker_screen.dart';
import '../../../shared/widgets/location/shared_location_picker_types.dart';
import '../../booking/presentation/providers/booking_providers.dart';
import '../data/active_location_repository.dart';

/// The result of [pickLocationViaMap].
class PickLocationOutcome {
  const PickLocationOutcome._({this.location});

  /// The user backed out of the picker without choosing.
  const PickLocationOutcome.cancelled() : this._();

  /// The user chose a point. The location is ALWAYS honored — whether or not we
  /// serve it yet is carried on [ActiveLocation.serviced], not refused here.
  const PickLocationOutcome.picked(ActiveLocation location)
      : this._(location: location);

  final ActiveLocation? location;

  bool get isPicked => location != null;
}

/// Opens the shared map picker — which owns the location-permission + GPS flow
/// entirely — then resolves the chosen point into an [ActiveLocation].
///
/// Serviceability is recorded on the returned location (`serviced`), NOT used to
/// reject the pick: a delivery-style app always honors the location the user
/// chose and surfaces "we're not here yet" as UI state. The backend still
/// re-checks authoritatively at booking time.
Future<PickLocationOutcome> pickLocationViaMap(
  BuildContext context,
  WidgetRef ref,
) async {
  final result = await Navigator.of(context, rootNavigator: true)
      .push<SharedLocationPickerResult>(
    MaterialPageRoute(
      builder: (_) => const SharedLocationPickerScreen(
        args: SharedLocationPickerArgs.post(
          titleOverride: 'Set your location',
          confirmActionLabelOverride: 'Use this location',
        ),
      ),
    ),
  );
  if (result == null) return const PickLocationOutcome.cancelled();

  final serv = await ref.read(
    serviceabilityProvider((lat: result.latitude, lng: result.longitude)).future,
  );

  final locality = result.localityDisplayLabel.trim();
  final servicedCity = serv.city.trim();
  final label = locality.isNotEmpty
      ? locality
      : (servicedCity.isNotEmpty ? servicedCity : 'Selected location');
  // When serviced, the matched served-area city is authoritative; otherwise the
  // serviceability city is just the NEAREST served city, so derive the display
  // city from the geocoded locality instead.
  final city = serv.serviced && servicedCity.isNotEmpty
      ? servicedCity
      : _cityFromLocality(locality, fallback: label);

  return PickLocationOutcome.picked(
    ActiveLocation(
      city: city,
      displayLabel: label,
      lat: result.latitude,
      lng: result.longitude,
      areaId: serv.serviced ? serv.areaId : '',
      serviced: serv.serviced,
      source: ActiveLocationSource.currentLocation,
    ),
  );
}

/// Pulls the city out of a "Area, City" locality label.
String _cityFromLocality(String locality, {required String fallback}) {
  final i = locality.lastIndexOf(',');
  if (i >= 0 && i < locality.length - 1) {
    final city = locality.substring(i + 1).trim();
    if (city.isNotEmpty) return city;
  }
  return locality.isNotEmpty ? locality : fallback;
}
