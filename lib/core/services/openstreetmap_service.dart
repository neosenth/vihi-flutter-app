import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// OpenStreetMap Nominatim API service for geocoding
class OpenStreetMapService {
  static const String _baseUrl = 'https://nominatim.openstreetmap.org';

  /// Search for a location and get coordinates
  /// Returns a Map with 'latitude', 'longitude', 'display_name', and 'place_id'
  static Future<Map<String, dynamic>?> searchLocation(String query) async {
    final suggestions = await getLocationSuggestions(query, limit: 1);
    if (suggestions.isEmpty) return null;
    return suggestions.first;
  }

  /// Get location suggestions for autocomplete
  /// Returns a list of location suggestions with display_name, latitude, longitude
  static Future<List<Map<String, dynamic>>> getLocationSuggestions(
    String query, {
    int limit = 5,
  }) async {
    if (query.trim().isEmpty) return [];

    try {
      final uri = Uri.parse('$_baseUrl/search').replace(
        queryParameters: {
          'q': query,
          'format': 'json',
          'limit': '$limit',
          'addressdetails': '1',
        },
      );

      final response = await _makeHttpRequest(uri);

      if (response == null) return [];

      final List<dynamic> results = jsonDecode(response);

      return results
          .whereType<Map>()
          .map(
            (result) => _normalizeSearchResult(result.cast<String, dynamic>()),
          )
          .where(
            (result) =>
                result['latitude'] != null && result['longitude'] != null,
          )
          .toList(growable: false);
    } catch (e) {
      debugPrint('Error getting location suggestions: $e');
      return [];
    }
  }

  /// Reverse geocode coordinates into a displayable place.
  static Future<Map<String, dynamic>?> reverseGeocode(
    double latitude,
    double longitude,
  ) async {
    try {
      final uri = Uri.parse('$_baseUrl/reverse').replace(
        queryParameters: {
          'lat': latitude.toString(),
          'lon': longitude.toString(),
          'format': 'jsonv2',
          'addressdetails': '1',
        },
      );

      final response = await _makeHttpRequest(uri);
      if (response == null) return null;

      final decoded = jsonDecode(response);
      if (decoded is! Map) return null;
      return _normalizeReverseResult(
        decoded.cast<String, dynamic>(),
        latitude: latitude,
        longitude: longitude,
      );
    } catch (e) {
      debugPrint('Error reverse geocoding location: $e');
      return null;
    }
  }

  static Map<String, dynamic> _normalizeSearchResult(Map<String, dynamic> raw) {
    final latitude = double.tryParse(raw['lat']?.toString() ?? '');
    final longitude = double.tryParse(raw['lon']?.toString() ?? '');
    final displayName = (raw['display_name'] as String? ?? '').trim();
    final parts = displayName
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList(growable: false);
    final primaryText = parts.isNotEmpty ? parts.first : displayName;
    final secondaryText = parts.length > 1 ? parts.skip(1).join(', ') : '';

    return {
      'latitude': latitude,
      'longitude': longitude,
      'display_name': displayName,
      'formatted_address': displayName,
      'place_id': raw['place_id']?.toString() ?? '',
      'primary_text': primaryText,
      'secondary_text': secondaryText,
    };
  }

  static Map<String, dynamic> _normalizeReverseResult(
    Map<String, dynamic> raw, {
    required double latitude,
    required double longitude,
  }) {
    final displayName = (raw['display_name'] as String? ?? '').trim();
    final placeId = raw['place_id']?.toString() ?? '';
    return {
      'latitude': latitude,
      'longitude': longitude,
      'display_name': displayName,
      'formatted_address': displayName,
      'place_id': placeId,
      'primary_text': displayName,
      'secondary_text': '',
    };
  }

  /// Make HTTP request using HttpClient (dart:io)
  static Future<String?> _makeHttpRequest(Uri uri) async {
    final httpClient = HttpClient();
    try {
      final request = await httpClient.getUrl(uri);
      request.headers.set('User-Agent', 'ViHi-Flutter-App/1.0');

      final response = await request.close();

      if (response.statusCode == 200) {
        return await response.transform(utf8.decoder).join();
      }
      return null;
    } catch (e) {
      debugPrint('HTTP request error: $e');
      return null;
    } finally {
      httpClient.close(force: true);
    }
  }
}
