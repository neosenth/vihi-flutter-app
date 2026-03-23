import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/native/app_config_channel.dart';
import '../../../../core/services/openstreetmap_service.dart';
import '../../../../shared/widgets/vihi_button.dart';
import '../../../../shared/widgets/vihi_search_field.dart';
import '../../domain/entities/post_location.dart';

class _Prediction {
  final String placeId;
  final String primaryText;
  final String secondaryText;
  final String displayName;
  final double latitude;
  final double longitude;

  const _Prediction({
    required this.placeId,
    required this.primaryText,
    required this.secondaryText,
    required this.displayName,
    required this.latitude,
    required this.longitude,
  });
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

  List<_Prediction> _predictions = const [];
  bool _loadingPredictions = false;
  bool _resolvingAddress = false;
  int _reverseGeocodeGeneration = 0;
  int _predictionGeneration = 0;

  LatLng? _selected;
  String? _selectedName;
  String? _selectedAddress;
  String? _selectedPlaceId;

  bool _selecting = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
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
    final query = q.trim();
    if (query.isEmpty) {
      setState(() => _predictions = const []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      final int generation = ++_predictionGeneration;
      setState(() => _loadingPredictions = true);
      try {
        final preds = await _placesAutocomplete(query);
        if (!mounted) return;
        if (generation != _predictionGeneration) return;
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
    final results = await OpenStreetMapService.getLocationSuggestions(
      input,
      limit: 10,
    );
    return results
        .map(
          (result) => _Prediction(
            placeId: (result['place_id'] ?? '').toString(),
            primaryText:
                (result['primary_text'] ?? result['display_name'] ?? '')
                    .toString(),
            secondaryText: (result['secondary_text'] ?? '').toString(),
            displayName: (result['display_name'] ?? '').toString(),
            latitude: (result['latitude'] as num?)?.toDouble() ?? 0,
            longitude: (result['longitude'] as num?)?.toDouble() ?? 0,
          ),
        )
        .where((prediction) => prediction.displayName.isNotEmpty)
        .toList(growable: false);
  }

  Future<Map<String, dynamic>?> _reverseGeocode(LatLng latLng) async {
    return OpenStreetMapService.reverseGeocode(
      latLng.latitude,
      latLng.longitude,
    );
  }

  Future<void> _resolveAddressForSelection(LatLng latLng) async {
    final int gen = ++_reverseGeocodeGeneration;
    if (!mounted) return;
    setState(() => _resolvingAddress = true);
    try {
      final r = await _reverseGeocode(latLng);
      if (!mounted) return;
      if (gen != _reverseGeocodeGeneration) return;
      final addr = (r?['formatted_address'] ?? r?['display_name'])
          ?.toString()
          .trim();
      final pid = r?['place_id']?.toString().trim();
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
    FocusScope.of(context).unfocus();
    setState(() {
      _predictions = const [];
      _loadingPredictions = true;
    });
    try {
      final latLng = LatLng(p.latitude, p.longitude);
      setState(() {
        _selected = latLng;
        _selectedName = p.primaryText;
        _selectedAddress = p.displayName;
        _selectedPlaceId = p.placeId.isEmpty ? null : p.placeId;
        _searchController.text = p.primaryText;
      });
      if (_mapsKeyOk) {
        await _map?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16));
      }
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
      onDragEnd: (p) async {
        setState(() {
          _selected = p;
          _selectedName = null;
          _selectedAddress = null;
          _selectedPlaceId = null;
        });
        await _resolveAddressForSelection(p);
      },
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
    return Scaffold(
      appBar: AppBar(title: const Text('Select location')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: VihiSearchBar(
              controller: _searchController,
              onChanged: _onSearchChanged,
              hintText: 'Search for a place',
              enabled: true,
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
                          'Map preview unavailable.',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'You can still search and select a location. '
                          'Only the map preview is unavailable on this build.',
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
                    child: VihiButton(
                      text: 'Current location',
                      variant: VihiButtonVariant.outlined,
                      onPressed: _selecting ? null : _useCurrentLocation,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: VihiButton(
                      text: 'Select',
                      isLoading: _selecting,
                      onPressed:
                          (_selected == null || _selecting || _resolvingAddress)
                          ? null
                          : _select,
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
