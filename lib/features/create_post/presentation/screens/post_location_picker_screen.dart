import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/native/app_config_channel.dart';
import '../../domain/entities/post_location.dart';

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

class PostLocationPickerScreen extends StatefulWidget {
  const PostLocationPickerScreen({super.key});

  @override
  State<PostLocationPickerScreen> createState() =>
      _PostLocationPickerScreenState();
}

class _PostLocationPickerScreenState extends State<PostLocationPickerScreen> {
  GoogleMapController? _map;
  late final TextEditingController _searchController;
  Timer? _debounce;

  bool _mapsKeyOk = true;

  late final String _mapsApiKey;
  late final String _sessionToken;
  List<_Prediction> _predictions = const [];
  bool _loadingPredictions = false;
  bool _resolvingAddress = false;
  int _reverseGeocodeGeneration = 0;

  LatLng? _selected;
  String? _selectedName;
  String? _selectedAddress;
  String? _selectedPlaceId;

  bool _selecting = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _mapsApiKey = (dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '').trim();
    _sessionToken = const Uuid().v4();
    _probeNativeMapsKey();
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
        _selectedName = null;
        _selectedAddress = null;
        _selectedPlaceId = null;
      });
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
      // Best-effort reverse geocode so user sees an address.
      await _resolveAddressForSelection(latLng);
    } catch (_) {
      // Ignore: user can still search / tap on map.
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
    if (lat == null || lng == null) {
      throw Exception('places details missing location');
    }
    return _PlaceDetails(
      latLng: LatLng(lat, lng),
      name: result['name'] as String?,
      address: result['formatted_address'] as String?,
    );
  }

  Future<Map<String, dynamic>?> _reverseGeocode(LatLng latLng) async {
    if (_mapsApiKey.isEmpty) return null;
    final uri = Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
      'latlng': '${latLng.latitude},${latLng.longitude}',
      'key': _mapsApiKey,
    });
    final resp = await http.get(uri);
    if (resp.statusCode != 200) return null;
    final Map<String, dynamic> json =
        jsonDecode(resp.body) as Map<String, dynamic>;
    final status = (json['status'] as String?) ?? 'UNKNOWN';
    if (status != 'OK' && status != 'ZERO_RESULTS') return null;
    final results = (json['results'] as List?) ?? const [];
    if (results.isEmpty) return null;
    final top = results.first as Map<String, dynamic>;
    return {
      'formatted_address': (top['formatted_address'] as String?) ?? '',
      'place_id': (top['place_id'] as String?) ?? '',
    };
  }

  Future<void> _resolveAddressForSelection(LatLng latLng) async {
    final int gen = ++_reverseGeocodeGeneration;
    if (!mounted) return;
    setState(() => _resolvingAddress = true);
    try {
      final r = await _reverseGeocode(latLng);
      if (!mounted) return;
      if (gen != _reverseGeocodeGeneration) return;
      final addr = (r?['formatted_address'] as String?)?.trim();
      final pid = (r?['place_id'] as String?)?.trim();
      if (addr != null && addr.isNotEmpty) {
        setState(() {
          _selectedAddress = addr;
          // Prefer address for display for a "dropped pin" selection.
          _selectedName = addr;
          _selectedPlaceId = pid?.isEmpty == true ? null : pid;
        });
      }
    } finally {
      if (mounted && gen == _reverseGeocodeGeneration) {
        setState(() => _resolvingAddress = false);
      }
    }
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
        _selectedName = details.name ?? p.primaryText;
        _selectedAddress = details.address;
        _selectedPlaceId = pid;
        _searchController.text = details.name ?? _searchController.text;
      });
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
    } finally {
      if (mounted) setState(() => _loadingPredictions = false);
    }
  }

  Marker? _marker() {
    final s = _selected;
    if (s == null) return null;
    return Marker(
      markerId: const MarkerId('picked'),
      position: s,
      draggable: true,
      onDragEnd: (p) => setState(() {
        _selected = p;
        _selectedName = _selectedName; // keep
        _selectedAddress = _selectedAddress;
      }),
      infoWindow: InfoWindow(title: _selectedName ?? 'Selected location'),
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
        _selectedName = null;
        _selectedAddress = null;
        _selectedPlaceId = null;
        _predictions = const [];
      });
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
      await _resolveAddressForSelection(latLng);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Location unavailable: $e')));
    }
  }

  Future<void> _select() async {
    if (_selecting) return;
    final s = _selected;
    if (s == null) return;
    setState(() => _selecting = true);
    try {
      final name = (_selectedAddress ?? _selectedName ?? 'Selected location')
          .trim();
      Navigator.of(context).pop(
        PostLocation(
          placeName: name,
          latitude: s.latitude,
          longitude: s.longitude,
          placeId: _selectedPlaceId?.trim().isEmpty == true
              ? null
              : _selectedPlaceId,
        ),
      );
    } finally {
      if (mounted) setState(() => _selecting = false);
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
      appBar: AppBar(title: const Text('Select location')),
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
                          selected ?? const LatLng(20.5937, 78.9629), // India
                      zoom: selected != null ? 16 : 4,
                    ),
                    onMapCreated: (c) => _map = c,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    markers: markers,
                    onTap: (p) async {
                      setState(() {
                        _selected = p;
                        _selectedName = null;
                        _selectedAddress = null;
                        _selectedPlaceId = null;
                        // Clear predictions on tap.
                        _predictions = const [];
                      });
                      await _resolveAddressForSelection(p);
                    },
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
                          'Set `GOOGLE_MAPS_API_KEY` in `.env`.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
          ),
          if (_resolvingAddress)
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: LinearProgressIndicator(
                minHeight: 3,
                color: AppColors.primary,
                backgroundColor: Colors.black12,
              ),
            ),
          if (_selectedAddress != null && _selectedAddress!.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  _selectedAddress!,
                  style: const TextStyle(fontSize: 14),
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
                      onPressed: _selecting ? null : _useCurrentLocation,
                      child: const Text('Use current location'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed:
                          (_selected == null || _selecting || _resolvingAddress)
                          ? null
                          : _select,
                      child: _selecting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Select'),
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
