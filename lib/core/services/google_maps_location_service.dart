import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:http/http.dart' as http;

import '../native/app_config_channel.dart';

class PlatformGeocodingLocation {
  const PlatformGeocodingLocation({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;
}

class PlatformGeocodingPlacemark {
  const PlatformGeocodingPlacemark({
    this.name,
    this.street,
    this.thoroughfare,
    this.subThoroughfare,
    this.subLocality,
    this.locality,
    this.administrativeArea,
    this.postalCode,
    this.country,
  });

  final String? name;
  final String? street;
  final String? thoroughfare;
  final String? subThoroughfare;
  final String? subLocality;
  final String? locality;
  final String? administrativeArea;
  final String? postalCode;
  final String? country;
}

abstract class PlatformGeocodingClient {
  Future<List<PlatformGeocodingPlacemark>> placemarkFromCoordinates(
    double latitude,
    double longitude,
  );

  Future<List<PlatformGeocodingLocation>> locationFromAddress(String address);
}

class GeocodingPlatformClient implements PlatformGeocodingClient {
  @override
  Future<List<PlatformGeocodingPlacemark>> placemarkFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    final placemarks = await geocoding.placemarkFromCoordinates(
      latitude,
      longitude,
    );
    return placemarks
        .map(
          (placemark) => PlatformGeocodingPlacemark(
            name: placemark.name,
            street: placemark.street,
            thoroughfare: placemark.thoroughfare,
            subThoroughfare: placemark.subThoroughfare,
            subLocality: placemark.subLocality,
            locality: placemark.locality,
            administrativeArea: placemark.administrativeArea,
            postalCode: placemark.postalCode,
            country: placemark.country,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<PlatformGeocodingLocation>> locationFromAddress(
    String address,
  ) async {
    final locations = await geocoding.locationFromAddress(address);
    return locations
        .map(
          (location) => PlatformGeocodingLocation(
            latitude: location.latitude,
            longitude: location.longitude,
          ),
        )
        .toList(growable: false);
  }
}

class GoogleMapsPlaceSuggestion {
  const GoogleMapsPlaceSuggestion({
    required this.placeId,
    required this.primaryText,
    required this.secondaryText,
    this.latitude,
    this.longitude,
    this.fullAddress,
  });

  final String placeId;
  final String primaryText;
  final String secondaryText;
  final double? latitude;
  final double? longitude;
  final String? fullAddress;

  bool get hasCoordinates => latitude != null && longitude != null;
}

class GoogleMapsNearbyPlace {
  const GoogleMapsNearbyPlace({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.placeId,
  });

  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String? placeId;

  String get summaryLabel =>
      name.trim().isNotEmpty ? name.trim() : address.trim();
}

class GoogleMapsPlaceResolution {
  const GoogleMapsPlaceResolution({
    required this.latitude,
    required this.longitude,
    required this.localityLabel,
    required this.fullAddress,
    this.placeId,
    this.name,
  });

  final double latitude;
  final double longitude;
  final String localityLabel;
  final String fullAddress;
  final String? placeId;
  final String? name;

  String get displayLabel {
    final locality = localityLabel.trim();
    if (locality.isNotEmpty) return locality;
    final full = fullAddress.trim();
    if (full.isNotEmpty) return full;
    return name?.trim() ?? '';
  }
}

class GoogleMapsLocationService {
  GoogleMapsLocationService({
    http.Client? httpClient,
    String? apiKey,
    Future<String> Function()? nativeApiKeyLoader,
    PlatformGeocodingClient? platformGeocodingClient,
  }) : _httpClient = httpClient ?? http.Client(),
       _configuredApiKey = _configuredMapsApiKey(apiKey),
       _nativeApiKeyLoader =
           nativeApiKeyLoader ?? AppConfigChannel.getMapsApiKey,
       _platformGeocodingClient =
           platformGeocodingClient ?? GeocodingPlatformClient();

  final http.Client _httpClient;
  final String _configuredApiKey;
  final Future<String> Function() _nativeApiKeyLoader;
  final PlatformGeocodingClient _platformGeocodingClient;
  String? _resolvedApiKey;
  Future<String>? _apiKeyFuture;

  bool get isConfigured =>
      _configuredApiKey.isNotEmpty || (_resolvedApiKey?.isNotEmpty ?? false);

  Future<bool> isConfiguredAsync() async {
    return (await _getApiKey()).isNotEmpty;
  }

  void dispose() {
    _httpClient.close();
  }

  Future<List<GoogleMapsPlaceSuggestion>> autocompletePlaces(
    String query, {
    String? sessionToken,
    double? latitude,
    double? longitude,
    int radiusMeters = 50000,
  }) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) return const [];

    final googleResults = await _autocompletePlacesWithGoogle(
      trimmedQuery,
      sessionToken: sessionToken,
      latitude: latitude,
      longitude: longitude,
      radiusMeters: radiusMeters,
    );
    if (googleResults.isNotEmpty) return googleResults;

    return _autocompletePlacesWithPlatform(trimmedQuery);
  }

  Future<GoogleMapsPlaceResolution?> getPlaceDetails(
    String placeId, {
    String? sessionToken,
  }) async {
    final apiKey = await _getApiKey();
    if (apiKey.isEmpty || placeId.trim().isEmpty) return null;
    final params = <String, String>{
      'place_id': placeId.trim(),
      'key': apiKey,
      'fields':
          'geometry/location,name,formatted_address,address_component,place_id',
    };
    if (sessionToken != null && sessionToken.isNotEmpty) {
      params['sessiontoken'] = sessionToken;
    }
    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/details/json',
      params,
    );
    final resp = await _httpClient.get(uri);
    if (resp.statusCode != 200) return null;
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    final status = json['status'] as String?;
    if (status != 'OK') return null;
    final result = json['result'] as Map<String, dynamic>? ?? const {};
    return _resolutionFromGoogleResult(result);
  }

  Future<GoogleMapsPlaceResolution?> reverseGeocode(
    double latitude,
    double longitude,
  ) async {
    final googleResult = await _reverseGeocodeWithGoogle(latitude, longitude);
    if (googleResult != null) return googleResult;
    return _reverseGeocodeWithPlatform(latitude, longitude);
  }

  Future<GoogleMapsPlaceResolution?> resolveAddressQuery(String query) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) return null;
    try {
      final locations = await _platformGeocodingClient.locationFromAddress(
        trimmedQuery,
      );
      for (final location in locations.take(3)) {
        final resolution = await reverseGeocode(
          location.latitude,
          location.longitude,
        );
        if (resolution != null) return resolution;
        return GoogleMapsPlaceResolution(
          latitude: location.latitude,
          longitude: location.longitude,
          localityLabel: '',
          fullAddress: trimmedQuery,
          name: trimmedQuery,
        );
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<List<GoogleMapsNearbyPlace>> nearbyPlaces(
    double latitude,
    double longitude, {
    int radiusMeters = 1000,
  }) async {
    final googlePlaces = await _nearbyPlacesWithGoogle(
      latitude,
      longitude,
      radiusMeters: radiusMeters,
    );
    if (googlePlaces.isNotEmpty) return googlePlaces;
    return _nearbyPlacesWithPlatform(latitude, longitude);
  }

  Future<List<GoogleMapsPlaceSuggestion>> _autocompletePlacesWithGoogle(
    String query, {
    String? sessionToken,
    double? latitude,
    double? longitude,
    int radiusMeters = 50000,
  }) async {
    final apiKey = await _getApiKey();
    if (apiKey.isEmpty) return const [];
    final params = <String, String>{'input': query, 'key': apiKey};
    if (sessionToken != null && sessionToken.isNotEmpty) {
      params['sessiontoken'] = sessionToken;
    }
    if (latitude != null && longitude != null) {
      params['location'] = '$latitude,$longitude';
      params['radius'] = '$radiusMeters';
    }
    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/autocomplete/json',
      params,
    );
    final resp = await _httpClient.get(uri);
    if (resp.statusCode != 200) return const [];
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    final status = json['status'] as String?;
    if (status != 'OK' && status != 'ZERO_RESULTS') {
      return const [];
    }
    final predictions = (json['predictions'] as List?) ?? const [];
    return predictions
        .whereType<Map<String, dynamic>>()
        .map((prediction) {
          final formatting =
              prediction['structured_formatting'] as Map<String, dynamic>? ??
              const {};
          final placeId = (prediction['place_id'] as String?)?.trim() ?? '';
          return GoogleMapsPlaceSuggestion(
            placeId: placeId,
            primaryText:
                (formatting['main_text'] as String?) ??
                (prediction['description'] as String?) ??
                '',
            secondaryText: (formatting['secondary_text'] as String?) ?? '',
          );
        })
        .where((suggestion) => suggestion.placeId.isNotEmpty)
        .toList(growable: false);
  }

  Future<List<GoogleMapsPlaceSuggestion>> _autocompletePlacesWithPlatform(
    String query,
  ) async {
    try {
      final locations = await _platformGeocodingClient.locationFromAddress(
        query,
      );
      if (locations.isEmpty) return const [];
      final suggestions = await Future.wait(
        locations.take(5).map((location) async {
          final resolution = await _reverseGeocodeWithPlatform(
            location.latitude,
            location.longitude,
          );
          final displayLabel =
              resolution?.displayLabel.trim().isNotEmpty == true
              ? resolution!.displayLabel.trim()
              : query;
          final secondary = resolution?.fullAddress.trim() ?? '';
          return GoogleMapsPlaceSuggestion(
            placeId: '',
            primaryText: displayLabel,
            secondaryText: secondary != displayLabel ? secondary : '',
            latitude: location.latitude,
            longitude: location.longitude,
            fullAddress: resolution?.fullAddress,
          );
        }),
      );
      final seen = <String>{};
      return suggestions
          .where((suggestion) {
            final key = [
              suggestion.primaryText.trim().toLowerCase(),
              suggestion.secondaryText.trim().toLowerCase(),
              suggestion.latitude?.toStringAsFixed(5) ?? '',
              suggestion.longitude?.toStringAsFixed(5) ?? '',
            ].join('|');
            if (seen.contains(key) || suggestion.primaryText.trim().isEmpty) {
              return false;
            }
            seen.add(key);
            return true;
          })
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<GoogleMapsPlaceResolution?> _reverseGeocodeWithGoogle(
    double latitude,
    double longitude,
  ) async {
    final apiKey = await _getApiKey();
    if (apiKey.isEmpty) return null;
    final uri = Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
      'latlng': '$latitude,$longitude',
      'key': apiKey,
    });
    final resp = await _httpClient.get(uri);
    if (resp.statusCode != 200) return null;
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    final status = json['status'] as String?;
    if (status != 'OK' && status != 'ZERO_RESULTS') return null;
    final results = (json['results'] as List?) ?? const [];
    if (results.isEmpty) return null;
    final first = results.first;
    if (first is! Map<String, dynamic>) return null;
    return _resolutionFromGoogleResult(first);
  }

  Future<GoogleMapsPlaceResolution?> _reverseGeocodeWithPlatform(
    double latitude,
    double longitude,
  ) async {
    try {
      final placemarks = await _platformGeocodingClient
          .placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isEmpty) return null;
      return _resolutionFromPlacemark(
        placemarks.first,
        latitude: latitude,
        longitude: longitude,
      );
    } catch (_) {
      return null;
    }
  }

  Future<List<GoogleMapsNearbyPlace>> _nearbyPlacesWithGoogle(
    double latitude,
    double longitude, {
    int radiusMeters = 1000,
  }) async {
    final apiKey = await _getApiKey();
    if (apiKey.isEmpty) return const [];
    final uri = Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/nearbysearch/json',
      {
        'location': '$latitude,$longitude',
        'radius': '$radiusMeters',
        'key': apiKey,
      },
    );
    final resp = await _httpClient.get(uri);
    if (resp.statusCode != 200) return const [];
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    final status = json['status'] as String?;
    if (status != 'OK' && status != 'ZERO_RESULTS') {
      return const [];
    }
    final results = (json['results'] as List?) ?? const [];
    return results
        .whereType<Map<String, dynamic>>()
        .map((result) {
          final geometry =
              result['geometry'] as Map<String, dynamic>? ?? const {};
          final location =
              geometry['location'] as Map<String, dynamic>? ?? const {};
          final lat = (location['lat'] as num?)?.toDouble();
          final lng = (location['lng'] as num?)?.toDouble();
          if (lat == null || lng == null) return null;
          final name = (result['name'] as String?)?.trim() ?? '';
          final address = (result['vicinity'] as String?)?.trim() ?? '';
          if (name.isEmpty && address.isEmpty) return null;
          return GoogleMapsNearbyPlace(
            name: name,
            address: address,
            latitude: lat,
            longitude: lng,
            placeId: (result['place_id'] as String?)?.trim(),
          );
        })
        .whereType<GoogleMapsNearbyPlace>()
        .toList(growable: false);
  }

  Future<List<GoogleMapsNearbyPlace>> _nearbyPlacesWithPlatform(
    double latitude,
    double longitude,
  ) async {
    try {
      final samples = _buildNearbyFallbackSamples(latitude, longitude);
      final placemarks = await Future.wait(
        samples.map(
          (sample) => _platformGeocodingClient
              .placemarkFromCoordinates(sample.latitude, sample.longitude)
              .then(
                (results) => (sample: sample, placemark: results.firstOrNull),
              ),
        ),
      );
      final seen = <String>{};
      final places = <GoogleMapsNearbyPlace>[];
      for (final item in placemarks) {
        final placemark = item.placemark;
        if (placemark == null) continue;
        final resolution = _resolutionFromPlacemark(
          placemark,
          latitude: item.sample.latitude,
          longitude: item.sample.longitude,
        );
        if (resolution == null) continue;
        final name = resolution.displayLabel.trim();
        final address = resolution.fullAddress.trim();
        if (name.isEmpty && address.isEmpty) continue;
        final key = '${name.toLowerCase()}|${address.toLowerCase()}';
        if (seen.contains(key)) continue;
        seen.add(key);
        places.add(
          GoogleMapsNearbyPlace(
            name: name,
            address: address,
            latitude: item.sample.latitude,
            longitude: item.sample.longitude,
          ),
        );
      }
      return places;
    } catch (_) {
      return const [];
    }
  }

  GoogleMapsPlaceResolution? _resolutionFromGoogleResult(
    Map<String, dynamic> result,
  ) {
    final geometry = result['geometry'] as Map<String, dynamic>? ?? const {};
    final location = geometry['location'] as Map<String, dynamic>? ?? const {};
    final lat = (location['lat'] as num?)?.toDouble();
    final lng = (location['lng'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;

    final components =
        (result['address_components'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .toList(growable: false) ??
        const [];
    final formattedAddress =
        (result['formatted_address'] as String?)?.trim() ?? '';
    final localityLabel = _buildLocalityLabel(
      components,
      fallback: formattedAddress,
    );
    return GoogleMapsPlaceResolution(
      latitude: lat,
      longitude: lng,
      localityLabel: localityLabel,
      fullAddress: formattedAddress.isNotEmpty
          ? formattedAddress
          : localityLabel,
      placeId: (result['place_id'] as String?)?.trim(),
      name: (result['name'] as String?)?.trim(),
    );
  }

  String _buildLocalityLabel(
    List<Map<String, dynamic>> components, {
    required String fallback,
  }) {
    String? find(List<String> wantedTypes) {
      for (final component in components) {
        final types =
            (component['types'] as List?)?.whereType<String>().toList(
              growable: false,
            ) ??
            const [];
        final shortName = (component['short_name'] as String?)?.trim();
        final longName = (component['long_name'] as String?)?.trim();
        if (shortName == null && longName == null) continue;
        if (types.any(wantedTypes.contains)) {
          return longName?.isNotEmpty == true ? longName : shortName;
        }
      }
      return null;
    }

    final area = find([
      'sublocality_level_1',
      'sublocality',
      'neighborhood',
      'administrative_area_level_3',
      'administrative_area_level_2',
    ]);
    final city = find([
      'locality',
      'postal_town',
      'administrative_area_level_2',
      'administrative_area_level_1',
    ]);

    if (area != null &&
        city != null &&
        area.isNotEmpty &&
        city.isNotEmpty &&
        area.toLowerCase() != city.toLowerCase()) {
      return '$area, $city';
    }
    if (area != null && area.isNotEmpty) return area;
    if (city != null && city.isNotEmpty) return city;

    final parts = fallback
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList(growable: false);
    return parts.isNotEmpty ? parts.first : fallback;
  }

  GoogleMapsPlaceResolution? _resolutionFromPlacemark(
    PlatformGeocodingPlacemark placemark, {
    required double latitude,
    required double longitude,
  }) {
    final localityLabel = _buildPlatformLocalityLabel(placemark).trim();
    final fullAddress = _buildPlatformFullAddress(placemark).trim();
    final displayLabel = localityLabel.isNotEmpty ? localityLabel : fullAddress;
    if (displayLabel.isEmpty) return null;
    return GoogleMapsPlaceResolution(
      latitude: latitude,
      longitude: longitude,
      localityLabel: displayLabel,
      fullAddress: fullAddress.isNotEmpty ? fullAddress : displayLabel,
      name: placemark.name?.trim(),
    );
  }

  String _buildPlatformLocalityLabel(PlatformGeocodingPlacemark placemark) {
    final area = _firstNonEmpty([
      placemark.subLocality,
      placemark.thoroughfare,
      placemark.street,
      placemark.name,
    ]);
    final city = _firstNonEmpty([
      placemark.locality,
      placemark.administrativeArea,
      placemark.country,
    ]);
    if (area.isNotEmpty &&
        city.isNotEmpty &&
        area.toLowerCase() != city.toLowerCase()) {
      return '$area, $city';
    }
    if (area.isNotEmpty) return area;
    return city;
  }

  String _buildPlatformFullAddress(PlatformGeocodingPlacemark placemark) {
    final parts = <String>[];
    void add(String? value) {
      final trimmed = value?.trim() ?? '';
      if (trimmed.isEmpty) return;
      if (parts.any((part) => part.toLowerCase() == trimmed.toLowerCase())) {
        return;
      }
      parts.add(trimmed);
    }

    add(placemark.name);
    add(placemark.street);
    add(_joinNonEmpty([placemark.subThoroughfare, placemark.thoroughfare]));
    add(placemark.subLocality);
    add(placemark.locality);
    add(placemark.administrativeArea);
    add(placemark.postalCode);
    add(placemark.country);
    return parts.join(', ');
  }

  List<PlatformGeocodingLocation> _buildNearbyFallbackSamples(
    double latitude,
    double longitude,
  ) {
    const offsetMeters = 180.0;
    final latOffset = offsetMeters / 111320.0;
    final lngOffset =
        offsetMeters /
        (111320.0 * math.cos(latitude * math.pi / 180).abs().clamp(0.2, 1.0));
    return [
      PlatformGeocodingLocation(latitude: latitude, longitude: longitude),
      PlatformGeocodingLocation(
        latitude: latitude + latOffset,
        longitude: longitude,
      ),
      PlatformGeocodingLocation(
        latitude: latitude - latOffset,
        longitude: longitude,
      ),
      PlatformGeocodingLocation(
        latitude: latitude,
        longitude: longitude + lngOffset,
      ),
      PlatformGeocodingLocation(
        latitude: latitude,
        longitude: longitude - lngOffset,
      ),
    ];
  }

  String _joinNonEmpty(List<String?> values) {
    return values
        .map((value) => value?.trim() ?? '')
        .where((value) => value.isNotEmpty)
        .join(' ')
        .trim();
  }

  String _firstNonEmpty(List<String?> values) {
    for (final value in values) {
      final trimmed = value?.trim() ?? '';
      if (trimmed.isNotEmpty) return trimmed;
    }
    return '';
  }

  Future<String> _getApiKey() {
    if (_resolvedApiKey != null) {
      return Future.value(_resolvedApiKey!);
    }
    if (_configuredApiKey.isNotEmpty) {
      _resolvedApiKey = _configuredApiKey;
      return Future.value(_configuredApiKey);
    }
    final pending = _apiKeyFuture;
    if (pending != null) return pending;
    final future = _nativeApiKeyLoader().then((value) {
      final trimmed = value.trim();
      _resolvedApiKey = trimmed;
      return trimmed;
    });
    _apiKeyFuture = future.whenComplete(() {
      _apiKeyFuture = null;
    });
    return _apiKeyFuture!;
  }
}

String _configuredMapsApiKey(String? explicitApiKey) {
  if (explicitApiKey != null) return explicitApiKey.trim();

  for (final key in _mapsApiKeyEnvCandidates()) {
    final value = dotenv.env[key]?.trim() ?? '';
    if (value.isNotEmpty) return value;
  }
  return '';
}

List<String> _mapsApiKeyEnvCandidates() {
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return const ['GOOGLE_MAPS_ANDROID_API_KEY', 'GOOGLE_MAPS_API_KEY'];
    case TargetPlatform.iOS:
      return const ['GOOGLE_MAPS_IOS_API_KEY', 'GOOGLE_MAPS_API_KEY'];
    case TargetPlatform.fuchsia:
    case TargetPlatform.linux:
    case TargetPlatform.macOS:
    case TargetPlatform.windows:
      return const ['GOOGLE_MAPS_API_KEY'];
  }
}

final googleMapsLocationServiceProvider = Provider<GoogleMapsLocationService>((
  ref,
) {
  final service = GoogleMapsLocationService();
  ref.onDispose(service.dispose);
  return service;
});
