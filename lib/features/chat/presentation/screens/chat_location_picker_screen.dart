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

import '../../../../core/constants/app_colors.dart';
import '../../../../core/native/app_config_channel.dart';

class _Prediction {
  final String placeId;
  final String primaryText;
  final String secondaryText;

  const _Prediction({
    required this.placeId,
    required this.primaryText,
    required this.secondaryText,
  });
}

class _PlaceDetails {
  final LatLng latLng;
  final String? name;
  final String? address;

  const _PlaceDetails({required this.latLng, this.name, this.address});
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

  bool _mapsKeyOk = true;

  late final String _mapsApiKey;
  late final String _sessionToken;
  List<_Prediction> _predictions = const [];
  bool _loadingPredictions = false;

  LatLng? _selected;
  String? _selectedName;
  String? _selectedAddress;
  String? _selectedPlaceId;

  bool _sending = false;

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
      final pos = await Geolocator.getCurrentPosition();
      final latLng = LatLng(pos.latitude, pos.longitude);
      setState(() {
        _selected = latLng;
        _selectedName = 'Current Location';
        _selectedAddress = null;
        _selectedPlaceId = null;
      });
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
    } catch (_) {
      // Ignore: user can still search.
    }
  }

  void _onSearchChanged(String q) {
    _debounce?.cancel();
    if (_mapsApiKey.isEmpty) return;
    final query = q.trim();
    if (query.isEmpty) {
      setState(() => _predictions = const []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      setState(() => _loadingPredictions = true);
      try {
        final preds = await _placesAutocomplete(query);
        if (!mounted) return;
        setState(() => _predictions = preds);
      } catch (_) {
        if (!mounted) return;
        setState(() => _predictions = const []);
      } finally {
        if (mounted) setState(() => _loadingPredictions = false);
      }
    });
  }

  Future<void> _selectPrediction(_Prediction p) async {
    if (_mapsApiKey.isEmpty) return;
    final pid = p.placeId;
    if (pid.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _predictions = const [];
      _loadingPredictions = true;
    });
    try {
      final details = await _placesDetails(pid);
      final latLng = details.latLng;
      setState(() {
        _selected = latLng;
        _selectedName = details.name;
        _selectedAddress = details.address;
        _selectedPlaceId = pid;
        _searchController.text = details.name ?? _searchController.text;
      });
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
    } finally {
      if (mounted) setState(() => _loadingPredictions = false);
    }
  }

  Future<List<_Prediction>> _placesAutocomplete(String input) async {
    final uri =
        Uri.https('maps.googleapis.com', '/maps/api/place/autocomplete/json', {
          'input': input,
          'key': _mapsApiKey,
          'sessiontoken': _sessionToken,
          'types': 'geocode',
        });
    final resp = await http.get(uri);
    if (resp.statusCode != 200) throw Exception('places autocomplete failed');
    final Map<String, dynamic> json =
        jsonDecode(resp.body) as Map<String, dynamic>;
    final status = (json['status'] as String?) ?? 'UNKNOWN';
    if (status != 'OK' && status != 'ZERO_RESULTS') {
      throw Exception('places autocomplete: $status');
    }
    final results = (json['predictions'] as List?) ?? const [];
    return results
        .whereType<Map<String, dynamic>>()
        .map((p) {
          final placeId = (p['place_id'] as String?) ?? '';
          final fmt =
              p['structured_formatting'] as Map<String, dynamic>? ?? const {};
          final primary =
              (fmt['main_text'] as String?) ??
              (p['description'] as String?) ??
              '';
          final secondary = (fmt['secondary_text'] as String?) ?? '';
          return _Prediction(
            placeId: placeId,
            primaryText: primary,
            secondaryText: secondary,
          );
        })
        .where((p) => p.placeId.isNotEmpty)
        .take(10)
        .toList(growable: false);
  }

  Future<_PlaceDetails> _placesDetails(String placeId) async {
    final uri =
        Uri.https('maps.googleapis.com', '/maps/api/place/details/json', {
          'place_id': placeId,
          'key': _mapsApiKey,
          'sessiontoken': _sessionToken,
          'fields': 'geometry/location,name,formatted_address',
        });
    final resp = await http.get(uri);
    if (resp.statusCode != 200) throw Exception('places details failed');
    final Map<String, dynamic> json =
        jsonDecode(resp.body) as Map<String, dynamic>;
    final status = (json['status'] as String?) ?? 'UNKNOWN';
    if (status != 'OK') throw Exception('places details: $status');
    final result = json['result'] as Map<String, dynamic>? ?? const {};
    final geom = result['geometry'] as Map<String, dynamic>? ?? const {};
    final loc = geom['location'] as Map<String, dynamic>? ?? const {};
    final lat = (loc['lat'] as num?)?.toDouble();
    final lng = (loc['lng'] as num?)?.toDouble();
    if (lat == null || lng == null)
      throw Exception('places details missing location');
    return _PlaceDetails(
      latLng: LatLng(lat, lng),
      name: result['name'] as String?,
      address: result['formatted_address'] as String?,
    );
  }

  Future<void> _useCurrentLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      final latLng = LatLng(pos.latitude, pos.longitude);
      setState(() {
        _selected = latLng;
        _selectedName = 'Current Location';
        _selectedAddress = null;
        _selectedPlaceId = null;
        _predictions = const [];
      });
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Location unavailable: $e')));
    }
  }

  Marker? _marker() {
    final s = _selected;
    if (s == null) return null;
    return Marker(
      markerId: const MarkerId('picked'),
      position: s,
      draggable: true,
      onDragEnd: (p) => setState(() => _selected = p),
      infoWindow: InfoWindow(title: _selectedName ?? 'Selected location'),
    );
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

  Future<void> _send() async {
    if (_sending) return;
    final s = _selected;
    if (s == null) return;
    setState(() => _sending = true);
    try {
      final thumbPath = await _createSnapshotJpegPath();
      if (!mounted) return;
      Navigator.of(context).pop(<String, dynamic>{
        'lat': s.latitude,
        'lng': s.longitude,
        'name': _selectedName,
        'address': _selectedAddress,
        'placeId': _selectedPlaceId,
        'thumbPath': thumbPath,
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final marker = _marker();
    final markers = <Marker>{
      ...?(marker == null ? null : {marker}),
    };
    final hasPlacesKey = _mapsApiKey.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Share location')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              enabled: hasPlacesKey,
              decoration: InputDecoration(
                hintText: hasPlacesKey
                    ? 'Search for a place'
                    : 'Set GOOGLE_MAPS_API_KEY to enable search',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _loadingPredictions
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : null,
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          if (_predictions.isNotEmpty)
            Container(
              constraints: const BoxConstraints(maxHeight: 220),
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: ListView.builder(
                itemCount: _predictions.length,
                itemBuilder: (context, i) {
                  final p = _predictions[i];
                  final primary = p.primaryText;
                  final secondary = p.secondaryText;
                  return ListTile(
                    title: Text(
                      primary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: secondary.isNotEmpty
                        ? Text(
                            secondary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : null,
                    onTap: () => _selectPrediction(p),
                  );
                },
              ),
            ),
          Expanded(
            child: _mapsKeyOk
                ? GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target:
                          selected ??
                          const LatLng(20.5937, 78.9629), // India default
                      zoom: selected != null ? 16 : 4,
                    ),
                    onMapCreated: (c) => _map = c,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    markers: markers,
                    onTap: (p) => setState(() {
                      _selected = p;
                      _selectedName = null;
                      _selectedAddress = null;
                      _selectedPlaceId = null;
                    }),
                  )
                : Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.map_outlined, size: 44),
                        const SizedBox(height: 12),
                        const Text(
                          'Google Maps is not configured.',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Add a Google Maps API key and rebuild the app.\n\n'
                          'Android: set `GOOGLE_MAPS_API_KEY` in `.env` (or `MAPS_API_KEY` in `android/local.properties`).\n'
                          'iOS: set `GOOGLE_MAPS_API_KEY` in `ios/Flutter/Secrets.xcconfig`.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _sending ? null : _useCurrentLocation,
                      child: const Text('Use current location'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: (_selected == null || _sending) ? null : _send,
                      child: _sending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Send'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
