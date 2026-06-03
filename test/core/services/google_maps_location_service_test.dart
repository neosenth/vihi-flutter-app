import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vihi/core/services/google_maps_location_service.dart';

class _FakePlatformGeocodingClient implements PlatformGeocodingClient {
  _FakePlatformGeocodingClient({
    this.placemarksByCoordinate = const {},
    this.locationsByAddress = const {},
  });

  final Map<String, List<PlatformGeocodingPlacemark>> placemarksByCoordinate;
  final Map<String, List<PlatformGeocodingLocation>> locationsByAddress;
  int placemarkCallCount = 0;

  @override
  Future<List<PlatformGeocodingPlacemark>> placemarkFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    placemarkCallCount += 1;
    final key =
        '${latitude.toStringAsFixed(5)},${longitude.toStringAsFixed(5)}';
    return placemarksByCoordinate[key] ?? const [];
  }

  @override
  Future<List<PlatformGeocodingLocation>> locationFromAddress(
    String address,
  ) async {
    return locationsByAddress[address] ?? const [];
  }
}

void main() {
  test(
    'autocomplete uses native api key fallback when dotenv key is absent',
    () async {
      late Uri capturedUri;
      final client = MockClient((request) async {
        capturedUri = request.url;
        return http.Response(
          jsonEncode({
            'status': 'OK',
            'predictions': [
              {
                'place_id': 'place_123',
                'structured_formatting': {
                  'main_text': 'Koramangala',
                  'secondary_text': 'Bengaluru',
                },
              },
            ],
          }),
          200,
        );
      });
      final service = GoogleMapsLocationService(
        httpClient: client,
        apiKey: '',
        nativeApiKeyLoader: () async => 'native-key',
      );

      final results = await service.autocompletePlaces('Koramangala');

      expect(results, hasLength(1));
      expect(results.first.primaryText, 'Koramangala');
      expect(capturedUri.queryParameters['key'], 'native-key');
    },
  );

  test('google requests include mobile platform restriction headers', () async {
    late Map<String, String> capturedHeaders;
    final client = MockClient((request) async {
      capturedHeaders = request.headers;
      return http.Response(
        jsonEncode({
          'status': 'OK',
          'predictions': [
            {
              'place_id': 'place_123',
              'structured_formatting': {'main_text': 'Cafe Example'},
            },
          ],
        }),
        200,
      );
    });
    final service = GoogleMapsLocationService(
      httpClient: client,
      apiKey: 'maps-key',
      platformHeadersLoader: () async => const {
        'X-Ios-Bundle-Identifier': 'com.neosenth.vihi',
      },
    );

    await service.autocompletePlaces('Cafe');

    expect(capturedHeaders['X-Ios-Bundle-Identifier'], 'com.neosenth.vihi');
  });

  test('reverseGeocode derives locality label and full address', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'status': 'OK',
          'results': [
            {
              'formatted_address':
                  '5th Block, Koramangala, Bengaluru, Karnataka, India',
              'place_id': 'geo_1',
              'geometry': {
                'location': {'lat': 12.9352, 'lng': 77.6245},
              },
              'address_components': [
                {
                  'long_name': '5th Block',
                  'short_name': '5th Block',
                  'types': ['sublocality_level_1', 'sublocality', 'political'],
                },
                {
                  'long_name': 'Koramangala',
                  'short_name': 'Koramangala',
                  'types': ['neighborhood', 'political'],
                },
                {
                  'long_name': 'Bengaluru',
                  'short_name': 'BLR',
                  'types': ['locality', 'political'],
                },
              ],
            },
          ],
        }),
        200,
      );
    });
    final service = GoogleMapsLocationService(
      httpClient: client,
      apiKey: 'maps-key',
    );

    final result = await service.reverseGeocode(12.9352, 77.6245);

    expect(result, isNotNull);
    expect(result!.localityLabel, '5th Block, Bengaluru');
    expect(
      result.fullAddress,
      '5th Block, Koramangala, Bengaluru, Karnataka, India',
    );
    expect(result.displayLabel, '5th Block, Bengaluru');
  });

  test('nearbyPlaces parses nearby search results', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'status': 'OK',
          'results': [
            {
              'name': 'Cafe Example',
              'vicinity': '12 Main Rd, Indiranagar',
              'place_id': 'near_1',
              'geometry': {
                'location': {'lat': 12.9716, 'lng': 77.6408},
              },
            },
          ],
        }),
        200,
      );
    });
    final service = GoogleMapsLocationService(
      httpClient: client,
      apiKey: 'maps-key',
    );

    final results = await service.nearbyPlaces(12.9716, 77.6408);

    expect(results, hasLength(1));
    expect(results.first.name, 'Cafe Example');
    expect(results.first.address, '12 Main Rd, Indiranagar');
    expect(results.first.placeId, 'near_1');
    expect(results.first.latitude, closeTo(12.9716, 0.0001));
    expect(results.first.longitude, closeTo(77.6408, 0.0001));
  });

  test(
    'nearbyPlaces does not fall back to platform reverse geocoding',
    () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'status': 'REQUEST_DENIED',
            'error_message': 'Places API is not enabled',
          }),
          200,
        );
      });
      final platform = _FakePlatformGeocodingClient(
        placemarksByCoordinate: {
          '12.97160,77.64080': const [
            PlatformGeocodingPlacemark(name: 'Synthetic place'),
          ],
        },
      );
      final service = GoogleMapsLocationService(
        httpClient: client,
        apiKey: 'maps-key',
        platformGeocodingClient: platform,
      );

      final results = await service.nearbyPlaces(12.9716, 77.6408);

      expect(results, isEmpty);
      expect(platform.placemarkCallCount, 0);
    },
  );

  test(
    'reverseGeocode falls back to platform placemark when Google fails',
    () async {
      final client = MockClient((request) async {
        return http.Response(jsonEncode({'status': 'REQUEST_DENIED'}), 200);
      });
      final service = GoogleMapsLocationService(
        httpClient: client,
        apiKey: 'maps-key',
        platformGeocodingClient: _FakePlatformGeocodingClient(
          placemarksByCoordinate: {
            '12.93520,77.62450': const [
              PlatformGeocodingPlacemark(
                subLocality: '5th Block',
                locality: 'Bengaluru',
                administrativeArea: 'Karnataka',
                country: 'India',
              ),
            ],
          },
        ),
      );

      final result = await service.reverseGeocode(12.9352, 77.6245);

      expect(result, isNotNull);
      expect(result!.localityLabel, '5th Block, Bengaluru');
      expect(result.fullAddress, '5th Block, Bengaluru, Karnataka, India');
    },
  );

  test(
    'resolveAddressQuery returns a resolution from platform geocoding',
    () async {
      final client = MockClient((request) async {
        return http.Response(jsonEncode({'status': 'REQUEST_DENIED'}), 200);
      });
      final service = GoogleMapsLocationService(
        httpClient: client,
        apiKey: 'maps-key',
        platformGeocodingClient: _FakePlatformGeocodingClient(
          locationsByAddress: {
            '2nd Main Rd, Bengaluru': const [
              PlatformGeocodingLocation(
                latitude: 12.96012,
                longitude: 77.60345,
              ),
            ],
          },
          placemarksByCoordinate: {
            '12.96012,77.60345': const [
              PlatformGeocodingPlacemark(
                subLocality: '2nd Main Rd',
                locality: 'Bengaluru',
                administrativeArea: 'Karnataka',
                country: 'India',
              ),
            ],
          },
        ),
      );

      final result = await service.resolveAddressQuery(
        '2nd Main Rd, Bengaluru',
      );

      expect(result, isNotNull);
      expect(result!.latitude, closeTo(12.96012, 0.00001));
      expect(result.longitude, closeTo(77.60345, 0.00001));
      expect(result.fullAddress, '2nd Main Rd, Bengaluru, Karnataka, India');
    },
  );
}
