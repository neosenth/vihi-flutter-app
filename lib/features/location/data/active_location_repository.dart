import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';

/// How the active location was chosen, for analytics + UX hints.
enum ActiveLocationSource { cityCard, currentLocation }

ActiveLocationSource _sourceFromString(String? v) {
  switch (v) {
    case 'current_location':
      return ActiveLocationSource.currentLocation;
    case 'city_card':
    default:
      return ActiveLocationSource.cityCard;
  }
}

String _sourceToString(ActiveLocationSource s) =>
    s == ActiveLocationSource.currentLocation ? 'current_location' : 'city_card';

/// The user's coarse "active location" — the city + approximate coordinates the
/// home header and discovery context use. This is a lightweight local
/// preference (NOT a saved booking address; those live in client_addresses and
/// are added at booking time). See the location-picker plan.
class ActiveLocation {
  const ActiveLocation({
    required this.city,
    required this.displayLabel,
    required this.lat,
    required this.lng,
    this.areaId = '',
    this.serviced = true,
    this.source = ActiveLocationSource.cityCard,
  });

  final String city;
  final String displayLabel; // shown in the header (city, or "Area, City")
  final double lat;
  final double lng;
  final String areaId;
  final bool serviced;
  final ActiveLocationSource source;

  Map<String, dynamic> toJson() => {
    'city': city,
    'displayLabel': displayLabel,
    'lat': lat,
    'lng': lng,
    'areaId': areaId,
    'serviced': serviced,
    'source': _sourceToString(source),
  };

  static ActiveLocation? fromJson(Map<String, dynamic> json) {
    final city = (json['city'] as String?)?.trim() ?? '';
    if (city.isEmpty) return null;
    return ActiveLocation(
      city: city,
      displayLabel: (json['displayLabel'] as String?)?.trim().isNotEmpty == true
          ? (json['displayLabel'] as String).trim()
          : city,
      lat: (json['lat'] as num?)?.toDouble() ?? 0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0,
      areaId: (json['areaId'] as String?) ?? '',
      serviced: json['serviced'] as bool? ?? true,
      source: _sourceFromString(json['source'] as String?),
    );
  }
}

/// Local state for the location gate: whether the first-launch choice has been
/// made + the chosen active location (if any).
class ActiveLocationState {
  const ActiveLocationState({required this.choiceSeen, required this.active});

  final bool choiceSeen;
  final ActiveLocation? active;

  /// The first-launch location gate is pending until a choice has been made.
  bool get isPending => !choiceSeen;

  static const initial = ActiveLocationState(choiceSeen: false, active: null);
}

class ActiveLocationRepository {
  const ActiveLocationRepository(this._database);

  static const _choiceSeenKey = 'location.v1.choice_seen';
  static const _activeKey = 'location.v1.active';

  final AppDatabase _database;

  Future<ActiveLocationState> load() async {
    final seenEntry = await _database.preferencesDao.getEntry(_choiceSeenKey);
    final activeEntry = await _database.preferencesDao.getEntry(_activeKey);
    ActiveLocation? active;
    final raw = activeEntry?.stringValue;
    if (raw != null && raw.isNotEmpty) {
      try {
        active = ActiveLocation.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
      } catch (_) {
        active = null;
      }
    }
    return ActiveLocationState(
      choiceSeen: seenEntry?.boolValue == 1,
      active: active,
    );
  }

  /// Persist the chosen location and mark the gate satisfied.
  Future<void> setActive(ActiveLocation location) async {
    await _database.preferencesDao.setString(
      _activeKey,
      jsonEncode(location.toJson()),
    );
    await _database.preferencesDao.setBool(_choiceSeenKey, true);
  }

  Future<void> clear() async {
    await _database.preferencesDao.remove(_choiceSeenKey);
    await _database.preferencesDao.remove(_activeKey);
  }
}

final activeLocationRepositoryProvider = Provider<ActiveLocationRepository>((
  ref,
) {
  return ActiveLocationRepository(ref.watch(appDatabaseProvider));
});
