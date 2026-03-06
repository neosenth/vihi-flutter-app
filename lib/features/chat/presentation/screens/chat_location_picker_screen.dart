import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/native/app_config_channel.dart';

class _NearbyPlace {
  final String name;
  final String address;
  final LatLng? latLng;
  final String? placeId;

  const _NearbyPlace({
    required this.name,
    required this.address,
    this.latLng,
    this.placeId,
  });
}

class ChatLocationPickerScreen extends StatefulWidget {
  const ChatLocationPickerScreen({super.key});

  @override
  State<ChatLocationPickerScreen> createState() =>
      _ChatLocationPickerScreenState();
}

class _ChatLocationPickerScreenState extends State<ChatLocationPickerScreen> {
  GoogleMapController? _map;
  late final TextEditingController _searchController;
  Timer? _debounce;

  bool _mapsKeyOk = false;

  late final String _mapsApiKey;
  late final String _sessionToken;
  List<_NearbyPlace> _nearbyPlaces = const [];
  bool _loadingNearby = false;

  LatLng? _selected;

  bool _sending = false;

  LatLng? _mapCenter;
  String? _currentAddress;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _mapsApiKey = (dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '').trim();
    _sessionToken = const Uuid().v4();
    _probeNativeMapsKey();
    // Seed map with an initial best-effort location.
    _initWithCurrentLocationBestEffort();
  }

  Future<void> _probeNativeMapsKey() async {
    final ok = await AppConfigChannel.isMapsApiKeyConfigured();
    if (!mounted) return;
    setState(() => _mapsKeyOk = ok);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initWithCurrentLocationBestEffort() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
      final latLng = LatLng(pos.latitude, pos.longitude);
      final address = await _reverseGeocode(latLng);
      setState(() {
        _selected = latLng;
        _mapCenter = latLng;
        _currentAddress = address;
      });
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
      _fetchNearbyPlaces(latLng);
    } catch (_) {
      // Ignore: user can still search.
    }
  }

  void _onSearchChanged(String q) {
    _debounce?.cancel();
    if (_mapsApiKey.isEmpty) return;
    final query = q.trim();
    if (query.isEmpty) {
      final center = _mapCenter ?? _selected;
      if (center != null) _fetchNearbyPlaces(center);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      _searchPlaces(query);
    });
  }

  Future<void> _searchPlaces(String query) async {
    if (_mapsApiKey.isEmpty) return;
    setState(() {
      _loadingNearby = true;
      _nearbyPlaces = const [];
    });
    try {
      final center = _mapCenter ?? _selected;
      final queryParams = {
        'input': query,
        'key': _mapsApiKey,
        'sessiontoken': _sessionToken,
      };
      if (center != null) {
        queryParams['location'] = '${center.latitude},${center.longitude}';
        queryParams['radius'] = '50000'; // Larger radius for city-wide search
      }

      final uri = Uri.https(
        'maps.googleapis.com',
        '/maps/api/place/autocomplete/json',
        queryParams,
      );
      final resp = await http.get(uri);
      if (resp.statusCode != 200) return;
      final json = jsonDecode(resp.body) as Map<String, dynamic>;
      final status = json['status'] as String?;
      if (status != 'OK' && status != 'ZERO_RESULTS') return;

      final results = (json['predictions'] as List?) ?? const [];
      final places = results
          .whereType<Map<String, dynamic>>()
          .map((p) {
            final fmt =
                p['structured_formatting'] as Map<String, dynamic>? ?? const {};
            return _NearbyPlace(
              name:
                  (fmt['main_text'] as String?) ??
                  (p['description'] as String?) ??
                  '',
              address: (fmt['secondary_text'] as String?) ?? '',
              placeId: (p['place_id'] as String?),
            );
          })
          .where((p) => p.name.isNotEmpty)
          .take(15)
          .toList();

      if (!mounted) return;
      setState(() => _nearbyPlaces = places);
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loadingNearby = false);
    }
  }

  Future<String?> _reverseGeocode(LatLng latLng) async {
    try {
      final uri = Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
        'latlng': '${latLng.latitude},${latLng.longitude}',
        'key': _mapsApiKey,
      });
      final resp = await http.get(uri);
      if (resp.statusCode != 200) return null;
      final json = jsonDecode(resp.body) as Map<String, dynamic>;
      final results = json['results'] as List?;
      if (results != null && results.isNotEmpty) {
        return (results[0]['formatted_address'] as String?) ?? '';
      }
    } catch (_) {}
    return null;
  }

  Future<LatLng?> _fetchLatLngFromPlaceId(String placeId) async {
    try {
      final uri =
          Uri.https('maps.googleapis.com', '/maps/api/place/details/json', {
            'place_id': placeId,
            'key': _mapsApiKey,
            'sessiontoken': _sessionToken,
            'fields': 'geometry/location',
          });
      final resp = await http.get(uri);
      if (resp.statusCode != 200) return null;
      final json = jsonDecode(resp.body) as Map<String, dynamic>;
      final result = json['result'] as Map<String, dynamic>? ?? const {};
      final geom = result['geometry'] as Map<String, dynamic>? ?? const {};
      final loc = geom['location'] as Map<String, dynamic>? ?? const {};
      final lat = (loc['lat'] as num?)?.toDouble();
      final lng = (loc['lng'] as num?)?.toDouble();
      if (lat == null || lng == null) return null;
      return LatLng(lat, lng);
    } catch (_) {
      return null;
    }
  }

  Future<void> _fetchNearbyPlaces(LatLng location) async {
    if (_mapsApiKey.isEmpty) return;
    setState(() => _loadingNearby = true);
    try {
      final uri = Uri.https(
        'maps.googleapis.com',
        '/maps/api/place/nearbysearch/json',
        {
          'location': '${location.latitude},${location.longitude}',
          'radius': '1000',
          'key': _mapsApiKey,
        },
      );
      final resp = await http.get(uri);
      if (resp.statusCode != 200) return;
      final json = jsonDecode(resp.body) as Map<String, dynamic>;
      final status = json['status'] as String?;
      if (status == 'ZERO_RESULTS') {
        if (mounted) setState(() => _nearbyPlaces = const []);
        return;
      }
      final results = (json['results'] as List?) ?? const [];
      final places = results
          .whereType<Map<String, dynamic>>()
          .map((p) {
            final loc = (p['geometry'] as Map?)?['location'] as Map? ?? {};
            return _NearbyPlace(
              name: (p['name'] as String?) ?? '',
              address: (p['vicinity'] as String?) ?? '',
              latLng: LatLng(
                (loc['lat'] as num?)?.toDouble() ?? 0.0,
                (loc['lng'] as num?)?.toDouble() ?? 0.0,
              ),
              placeId: (p['place_id'] as String?),
            );
          })
          .where((p) => p.name.isNotEmpty)
          .take(15)
          .toList();

      if (!mounted) return;
      setState(() => _nearbyPlaces = places);
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loadingNearby = false);
    }
  }

  Future<void> _useCurrentLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
      final latLng = LatLng(pos.latitude, pos.longitude);
      final address = await _reverseGeocode(latLng);
      setState(() {
        _selected = latLng;
        _mapCenter = latLng;
        _currentAddress = address;
      });
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
      _fetchNearbyPlaces(latLng);
    } catch (_) {}
  }

  Future<void> _sendCurrentLocation() async {
    setState(() => _loadingNearby = true);
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      final latLng = LatLng(pos.latitude, pos.longitude);
      final address = await _reverseGeocode(latLng);

      _send(
        _NearbyPlace(
          name: 'Current Location',
          address: address ?? 'Accurate to ${pos.accuracy.toInt()}m',
          latLng: latLng,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Location unavailable: $e')));
    } finally {
      if (mounted) setState(() => _loadingNearby = false);
    }
  }

  Future<String?> _createSnapshotJpegPath() async {
    final ctrl = _map;
    if (ctrl == null) return null;
    try {
      final Uint8List? png = await ctrl.takeSnapshot();
      if (png == null || png.isEmpty) return null;
      final dir = await getTemporaryDirectory();
      final base = 'loc_${DateTime.now().microsecondsSinceEpoch}';
      final pngPath = '${dir.path}/$base.png';
      final jpgPath = '${dir.path}/thumb_$base.jpg';
      await File(pngPath).writeAsBytes(png, flush: true);
      final out = await FlutterImageCompress.compressAndGetFile(
        pngPath,
        jpgPath,
        format: CompressFormat.jpeg,
        quality: 75,
        keepExif: false,
        minWidth: 480,
        minHeight: 320,
      );
      if (out == null) return null;
      final f = File(out.path);
      if (!f.existsSync()) return null;
      return f.path;
    } catch (_) {
      return null;
    }
  }

  Future<void> _send(_NearbyPlace place) async {
    if (_sending) return;

    LatLng? loc = place.latLng;
    if (loc == null && place.placeId != null) {
      setState(() => _loadingNearby = true);
      loc = await _fetchLatLngFromPlaceId(place.placeId!);
      if (mounted) setState(() => _loadingNearby = false);
    }

    if (loc == null) return;

    setState(() => _sending = true);
    try {
      // Move map to the selected location first to ensure snapshot is correct
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(loc, 16));
      // Give it a tiny moment to stabilize
      await Future<void>.delayed(const Duration(milliseconds: 300));

      final thumbPath = await _createSnapshotJpegPath();
      if (!mounted) return;
      Navigator.of(context).pop(<String, dynamic>{
        'lat': loc.latitude,
        'lng': loc.longitude,
        'name': place.name,
        'address': place.address,
        'placeId': place.placeId,
        'thumbPath': thumbPath,
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final hasPlacesKey = _mapsApiKey.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Cancel',
            style: TextStyle(color: Colors.black54, fontSize: 16),
          ),
        ),
        leadingWidth: 80,
        title: const Text(
          'Send Location',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Iconsax.refresh, color: Colors.black54),
            onPressed: _initWithCurrentLocationBestEffort,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Map
          _mapsKeyOk
              ? GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: selected ?? const LatLng(20.5937, 78.9629),
                    zoom: selected != null ? 16 : 4,
                  ),
                  onMapCreated: (c) => _map = c,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  markers: const {}, // Fixed center pin used instead
                  onCameraMove: (pos) {
                    _mapCenter = pos.target;
                    setState(() => _selected = pos.target);
                  },
                  onCameraIdle: () {
                    final center = _mapCenter;
                    if (center != null) {
                      setState(() => _selected = center);
                      if (_searchController.text.isEmpty) {
                        _fetchNearbyPlaces(center);
                      }
                    }
                  },
                  onTap: (p) => setState(() {
                    _mapCenter = p;
                    _map?.animateCamera(CameraUpdate.newLatLng(p));
                    _fetchNearbyPlaces(p);
                  }),
                )
              : _buildMapsNotConfigured(),

          // Fixed Center Pin (WhatsApp Style)
          if (_mapsKeyOk)
            IgnorePointer(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 35),
                  child: Icon(
                    Iconsax.location,
                    color: AppColors.primary,
                    size: 40,
                  ),
                ),
              ),
            ),

          // Search Bar
          Positioned(
            top: 10,
            left: 16,
            right: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                enabled: hasPlacesKey,
                decoration: InputDecoration(
                  hintText: 'Search or enter an address',
                  hintStyle: const TextStyle(
                    color: Colors.black38,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Iconsax.search_normal_1,
                    color: AppColors.primary,
                  ),
                  suffixIcon:
                      _loadingNearby && _searchController.text.isNotEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ),

          // Map Controls
          Positioned(
            right: 16,
            top: MediaQuery.of(context).size.height * 0.15,
            child: Column(
              children: [
                _buildMapControl(Iconsax.info_circle, () {}),
                const SizedBox(height: 12),
                _buildMapControl(
                  Iconsax.gps,
                  _useCurrentLocation,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),

          // Draggable Bottom Sheet
          DraggableScrollableSheet(
            initialChildSize: 0.35,
            minChildSize: 0.2,
            maxChildSize: 0.85,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Handle
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          Text(
                            _searchController.text.isEmpty
                                ? 'Nearby places'
                                : 'Search results',
                            style: const TextStyle(
                              color: Colors.black54,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Current location row (only if not searching)
                          if (_searchController.text.isEmpty) ...[
                            _buildNearbyItem(
                              'Send your current location',
                              _currentAddress ?? 'Fetching address...',
                              Iconsax.record,
                              onTap: _sendCurrentLocation,
                              iconColor: AppColors.primary,
                            ),
                            const Divider(height: 1),
                          ],
                          // Nearby places list
                          if (_loadingNearby)
                            const Padding(
                              padding: EdgeInsets.all(20),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                ),
                              ),
                            )
                          else if (_nearbyPlaces.isEmpty &&
                              _searchController.text.isNotEmpty)
                            const Padding(
                              padding: EdgeInsets.all(20),
                              child: Center(
                                child: Text(
                                  'No results found',
                                  style: TextStyle(color: Colors.black38),
                                ),
                              ),
                            )
                          else
                            ..._nearbyPlaces.map(
                              (p) => Column(
                                children: [
                                  _buildNearbyItem(
                                    p.name,
                                    p.address,
                                    Iconsax.location,
                                    onTap: () => _send(p),
                                  ),
                                  const Divider(height: 1),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMapControl(
    IconData icon,
    VoidCallback onTap, {
    Color color = Colors.black54,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }

  Widget _buildNearbyItem(
    String title,
    String subtitle,
    IconData icon, {
    required VoidCallback onTap,
    Color iconColor = AppColors.primary,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: iconColor),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: Colors.black38, fontSize: 12),
      ),
      onTap: onTap,
    );
  }

  Widget _buildMapsNotConfigured() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Iconsax.map, size: 44),
          const SizedBox(height: 12),
          const Text(
            'Google Maps is not configured.',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Add a Google Maps API key and rebuild the app.\n\n'
            'Android: set `GOOGLE_MAPS_API_KEY` in `.env` (or `MAPS_API_KEY` in `android/local.properties`).\n'
            'iOS: set `GOOGLE_MAPS_API_KEY` in `ios/Runner/Info.plist`.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
