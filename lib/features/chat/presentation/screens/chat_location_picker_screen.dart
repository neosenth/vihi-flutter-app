import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart' as places;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/constants/app_colors.dart';

class ChatLocationPickerScreen extends StatefulWidget {
  const ChatLocationPickerScreen({super.key});

  @override
  State<ChatLocationPickerScreen> createState() => _ChatLocationPickerScreenState();
}

class _ChatLocationPickerScreenState extends State<ChatLocationPickerScreen> {
  GoogleMapController? _map;
  late final TextEditingController _searchController;
  Timer? _debounce;

  places.FlutterGooglePlacesSdk? _places;
  List<places.AutocompletePrediction> _predictions = const [];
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
    final key = dotenv.env['GOOGLE_MAPS_API_KEY']?.trim() ?? '';
    if (key.isNotEmpty) {
      _places = places.FlutterGooglePlacesSdk(key);
    }
    // Seed map with an initial best-effort location.
    _initWithCurrentLocationBestEffort();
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
    if (_places == null) return;
    final query = q.trim();
    if (query.isEmpty) {
      setState(() => _predictions = const []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      setState(() => _loadingPredictions = true);
      try {
        final resp = await _places!.findAutocompletePredictions(query);
        if (!mounted) return;
        setState(() => _predictions = resp.predictions);
      } catch (_) {
        if (!mounted) return;
        setState(() => _predictions = const []);
      } finally {
        if (mounted) setState(() => _loadingPredictions = false);
      }
    });
  }

  Future<void> _selectPrediction(places.AutocompletePrediction p) async {
    if (_places == null) return;
    final pid = p.placeId;
    if (pid.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _predictions = const [];
      _loadingPredictions = true;
    });
    try {
      final details = await _places!.fetchPlace(
        pid,
        fields: const [
          places.PlaceField.Location,
          places.PlaceField.Name,
          places.PlaceField.Address,
        ],
      );
      final place = details.place;
      final loc = place?.latLng;
      if (loc == null) return;
      final latLng = LatLng(loc.lat, loc.lng);
      setState(() {
        _selected = latLng;
        _selectedName = place?.name;
        _selectedAddress = place?.address;
        _selectedPlaceId = pid;
        _searchController.text = place?.name ?? _searchController.text;
      });
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
    } finally {
      if (mounted) setState(() => _loadingPredictions = false);
    }
  }

  Future<void> _useCurrentLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Location unavailable: $e')),
      );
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
    final markers = <Marker>{...? (marker == null ? null : {marker})};
    final hasPlacesKey = _places != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Share location'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              enabled: hasPlacesKey,
              decoration: InputDecoration(
                hintText: hasPlacesKey ? 'Search for a place' : 'Set GOOGLE_MAPS_API_KEY to enable search',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _loadingPredictions ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                ) : null,
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
                    title: Text(primary, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: secondary.isNotEmpty ? Text(secondary, maxLines: 1, overflow: TextOverflow.ellipsis) : null,
                    onTap: () => _selectPrediction(p),
                  );
                },
              ),
            ),
          Expanded(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: selected ?? const LatLng(20.5937, 78.9629), // India default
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
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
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

