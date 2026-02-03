import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

/// OpenStreetMap Nominatim API service for geocoding
class OpenStreetMapService {
  static const String _baseUrl = 'https://nominatim.openstreetmap.org';

  /// Search for a location and get coordinates
  /// Returns a Map with 'latitude', 'longitude', 'display_name', and 'place_id'
  static Future<Map<String, dynamic>?> searchLocation(String query) async {
    if (query.trim().isEmpty) return null;

    try {
      final uri = Uri.parse('$_baseUrl/search').replace(
        queryParameters: {
          'q': query,
          'format': 'json',
          'limit': '1',
          'addressdetails': '1',
        },
      );

      // Using a simple HTTP GET without external package
      final response = await _makeHttpRequest(uri);

      if (response == null) return null;

      final List<dynamic> results = jsonDecode(response);

      if (results.isEmpty) return null;

      final result = results[0];

      return {
        'latitude': double.tryParse(result['lat']?.toString() ?? '0') ?? 0.0,
        'longitude': double.tryParse(result['lon']?.toString() ?? '0') ?? 0.0,
        'display_name': result['display_name'] ?? query,
        'place_id': result['place_id']?.toString() ?? '',
      };
    } catch (e) {
      debugPrint('Error geocoding location: $e');
      return null;
    }
  }

  /// Get location suggestions for autocomplete
  /// Returns a list of location suggestions with display_name, latitude, longitude
  static Future<List<Map<String, dynamic>>> getLocationSuggestions(
    String query,
  ) async {
    if (query.trim().isEmpty) return [];

    try {
      final uri = Uri.parse('$_baseUrl/search').replace(
        queryParameters: {
          'q': query,
          'format': 'json',
          'limit': '5', // Get top 5 suggestions
          'addressdetails': '1',
        },
      );

      final response = await _makeHttpRequest(uri);

      if (response == null) return [];

      final List<dynamic> results = jsonDecode(response);

      return results.map((result) {
        return {
          'latitude': double.tryParse(result['lat']?.toString() ?? '0') ?? 0.0,
          'longitude': double.tryParse(result['lon']?.toString() ?? '0') ?? 0.0,
          'display_name': result['display_name'] ?? '',
          'place_id': result['place_id']?.toString() ?? '',
        };
      }).toList();
    } catch (e) {
      debugPrint('Error getting location suggestions: $e');
      return [];
    }
  }

  /// Make HTTP request using HttpClient (dart:io)
  static Future<String?> _makeHttpRequest(Uri uri) async {
    try {
      final httpClient = HttpClient();
      final request = await httpClient.getUrl(uri);
      request.headers.set('User-Agent', 'ViHi-Flutter-App/1.0');

      final response = await request.close();

      if (response.statusCode == 200) {
        final responseBody = await response.transform(utf8.decoder).join();
        httpClient.close();
        return responseBody;
      }

      httpClient.close();
      return null;
    } catch (e) {
      debugPrint('HTTP request error: $e');
      return null;
    }
  }
}
