import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/native/app_config_channel.dart';
import '../../../core/services/google_maps_location_service.dart';
import '../../../core/services/permission_service.dart';
import '../vihi_empty_state.dart';
import '../vihi_button.dart';
import 'shared_location_picker_types.dart';

class SharedLocationPickerScreen extends StatefulWidget {
  const SharedLocationPickerScreen({super.key, required this.args});

  final SharedLocationPickerArgs args;

  @override
  State<SharedLocationPickerScreen> createState() =>
      _SharedLocationPickerScreenState();
}

class _SharedLocationPickerScreenState
    extends State<SharedLocationPickerScreen> {
  static const LatLng _indiaFallback = LatLng(20.5937, 78.9629);
  static const Duration _initialLocationTimeout = Duration(milliseconds: 700);
  static const double _collapsedSheetSize = 0.12;
  static const double _defaultSheetSize = 0.35;
  static const double _expandedSheetSize = 0.85;
  static const double _collapsedThreshold = 0.16;

  GoogleMapController? _map;
  late final TextEditingController _searchController;
  late final GoogleMapsLocationService _googleMapsLocationService;
  late final String _sessionToken;
  late final DraggableScrollableController _sheetController;
  Timer? _searchDebounce;

  bool _mapsKeyOk = false;
  bool _placesKeyOk = false;
  bool _isInitializing = true;
  bool _isResolvingSelection = false;
  bool _isLoadingNearby = false;
  bool _isSearching = false;
  bool _isCompleting = false;
  bool _suppressNextCameraIdle = false;

  LatLng _initialTarget = _indiaFallback;
  double _initialZoom = 4;
  double _sheetExtent = _defaultSheetSize;

  LatLng? _selected;
  LatLng? _mapCenter;
  SharedLocationPickerResult? _selectedResult;
  String? _currentLocationAddress;
  String? _selectionError;

  List<GoogleMapsNearbyPlace> _nearbyPlaces = const [];
  List<GoogleMapsPlaceSuggestion> _searchSuggestions = const [];

  int _nearbyGeneration = 0;
  int _searchGeneration = 0;
  int _resolveGeneration = 0;

  bool get _isSearchActive => _searchController.text.trim().isNotEmpty;
  bool get _isSheetCollapsed => _sheetExtent <= _collapsedThreshold;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _googleMapsLocationService = GoogleMapsLocationService();
    _sessionToken = const Uuid().v4();
    _sheetController = DraggableScrollableController();
    _sheetController.addListener(_handleSheetExtentChanged);
    _bootstrap();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _sheetController.removeListener(_handleSheetExtentChanged);
    _searchController.dispose();
    _googleMapsLocationService.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    final mapsConfiguredFuture = AppConfigChannel.isMapsApiKeyConfigured();
    final placesConfiguredFuture = _googleMapsLocationService
        .isConfiguredAsync();
    final initialState = await _resolveInitialState();
    final mapsConfigured = await mapsConfiguredFuture;
    final placesConfigured = await placesConfiguredFuture;
    if (!mounted) return;

    setState(() {
      _mapsKeyOk = mapsConfigured;
      _placesKeyOk = placesConfigured || mapsConfigured;
      _initialTarget = initialState.target;
      _initialZoom = initialState.zoom;
      _selected = initialState.target;
      _mapCenter = initialState.target;
      _selectedResult = initialState.result;
      _currentLocationAddress = initialState.result?.preciseDisplayLabel;
      _isInitializing = false;
    });

    if (initialState.shouldPrefetch) {
      unawaited(_refreshSelectionAndNearby(initialState.target));
    }
  }

  Future<_InitialPickerState> _resolveInitialState() async {
    final initialSelection = widget.args.initialSelection;
    if (initialSelection != null) {
      return _InitialPickerState.fromSeed(
        initialSelection,
        mode: widget.args.mode,
        zoom: 16,
        shouldPrefetch: false,
      );
    }

    final initialCamera = widget.args.initialCameraLocation;
    if (initialCamera != null) {
      return _InitialPickerState.fromSeed(
        initialCamera,
        mode: widget.args.mode,
        zoom: 16,
        shouldPrefetch: initialCamera.resolvedDisplayLabel.isEmpty,
      );
    }

    try {
      final lastKnown = await Geolocator.getLastKnownPosition().timeout(
        _initialLocationTimeout,
        onTimeout: () => null,
      );
      if (lastKnown != null) {
        return _InitialPickerState(
          target: LatLng(lastKnown.latitude, lastKnown.longitude),
          zoom: 16,
          shouldPrefetch: true,
        );
      }
    } catch (_) {
      // Keep the fallback camera when no cached location is available.
    }

    return const _InitialPickerState(
      target: LatLng(20.5937, 78.9629),
      zoom: 4,
      shouldPrefetch: false,
    );
  }

  void _handleSheetExtentChanged() {
    if (!_sheetController.isAttached || !mounted) return;
    final nextExtent = _sheetController.size;
    if ((nextExtent - _sheetExtent).abs() < 0.005) return;
    setState(() {
      _sheetExtent = nextExtent;
    });
  }

  Future<void> _refreshSelectionAndNearby(LatLng target) async {
    await Future.wait<void>([
      _resolveSelectionForCenter(target),
      if (!_isSearchActive) _loadNearbyPlaces(target),
    ]);
  }

  void _onSearchChanged(String rawValue) {
    _searchDebounce?.cancel();
    if (mounted) {
      setState(() {});
    }
    final value = rawValue.trim();
    if (value.isEmpty) {
      setState(() {
        _searchSuggestions = const [];
        _isSearching = false;
      });
      final center = _mapCenter ?? _selected;
      if (center != null) {
        unawaited(_loadNearbyPlaces(center));
      }
      return;
    }

    _searchDebounce = Timer(const Duration(milliseconds: 300), () async {
      final generation = ++_searchGeneration;
      setState(() {
        _isSearching = true;
      });
      final center = _mapCenter ?? _selected;
      final suggestions = await _googleMapsLocationService.autocompletePlaces(
        value,
        sessionToken: _sessionToken,
        latitude: center?.latitude,
        longitude: center?.longitude,
      );
      if (!mounted || generation != _searchGeneration) return;
      setState(() {
        _searchSuggestions = suggestions;
        _isSearching = false;
      });
    });
  }

  Future<void> _loadNearbyPlaces(LatLng center) async {
    if (!_placesKeyOk) return;
    final generation = ++_nearbyGeneration;
    setState(() {
      _isLoadingNearby = true;
    });
    final places = await _googleMapsLocationService.nearbyPlaces(
      center.latitude,
      center.longitude,
    );
    if (!mounted || generation != _nearbyGeneration || _isSearchActive) return;
    final resolvedPlaces = places.isNotEmpty
        ? places
        : <GoogleMapsNearbyPlace>[_buildPinnedFallbackPlace(center)];
    setState(() {
      _nearbyPlaces = resolvedPlaces;
      _isLoadingNearby = false;
    });
  }

  Future<void> _resolveSelectionForCenter(
    LatLng center, {
    bool updateCurrentLocationAddress = false,
  }) async {
    if (!_placesKeyOk) return;
    final generation = ++_resolveGeneration;
    setState(() {
      _selected = center;
      _mapCenter = center;
      _isResolvingSelection = true;
      _selectionError = null;
    });

    final resolution = await _googleMapsLocationService.reverseGeocode(
      center.latitude,
      center.longitude,
    );
    if (!mounted || generation != _resolveGeneration) return;

    final result =
        _resultFromResolution(
          resolution,
          latitude: center.latitude,
          longitude: center.longitude,
        ) ??
        _buildFallbackResult(
          latitude: center.latitude,
          longitude: center.longitude,
        );

    setState(() {
      _selectedResult = result;
      _isResolvingSelection = false;
      _selectionError = null;
      if (updateCurrentLocationAddress ||
          (_currentLocationAddress?.trim().isEmpty ?? true)) {
        _currentLocationAddress = result.preciseDisplayLabel;
      }
    });
  }

  Future<void> _handleMapCurrentLocation() async {
    final outcome = await PermissionService.requestPermission(
      context,
      kind: AppPermissionKind.location,
    );
    if (!mounted || outcome != PermissionRequestOutcome.granted) {
      return;
    }
    await _updateFromCurrentLocation(completeSelection: false);
  }

  Future<void> _handleCurrentLocationAction() async {
    final outcome = await PermissionService.requestPermission(
      context,
      kind: AppPermissionKind.location,
    );
    if (!mounted || outcome != PermissionRequestOutcome.granted) {
      return;
    }
    await _updateFromCurrentLocation(completeSelection: true);
  }

  Future<void> _updateFromCurrentLocation({
    required bool completeSelection,
  }) async {
    if (_isCompleting) return;
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      final target = LatLng(position.latitude, position.longitude);
      await _animateCameraTo(target, zoom: 16, suppressNextIdle: true);
      await _resolveSelectionForCenter(
        target,
        updateCurrentLocationAddress: true,
      );
      if (!_isSearchActive) {
        unawaited(_loadNearbyPlaces(target));
      }
      final result = _selectedResult;
      if (completeSelection && result != null) {
        await _completeSelection(result);
      } else if (completeSelection && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'We could not resolve your current area yet. Try again.',
            ),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Location unavailable: $error')));
    }
  }

  Future<void> _selectSearchSuggestion(
    GoogleMapsPlaceSuggestion suggestion,
  ) async {
    if (_isCompleting) return;
    GoogleMapsPlaceResolution? details;
    final placeId = suggestion.placeId.trim();
    if (placeId.isNotEmpty) {
      details = await _googleMapsLocationService.getPlaceDetails(
        placeId,
        sessionToken: _sessionToken,
      );
    }
    if (details == null && suggestion.hasCoordinates) {
      details = await _googleMapsLocationService.reverseGeocode(
        suggestion.latitude!,
        suggestion.longitude!,
      );
    }
    details ??= await _googleMapsLocationService.resolveAddressQuery(
      _queryForSuggestion(suggestion),
    );

    final result =
        _resultFromResolution(
          details,
          latitude: details?.latitude ?? suggestion.latitude,
          longitude: details?.longitude ?? suggestion.longitude,
          fallbackLabel: suggestion.primaryText,
          fallbackFullAddress: _queryForSuggestion(suggestion),
        ) ??
        (suggestion.hasCoordinates
            ? _buildFallbackResult(
                latitude: suggestion.latitude!,
                longitude: suggestion.longitude!,
                fallbackLabel: suggestion.primaryText,
                fallbackFullAddress: _queryForSuggestion(suggestion),
                placeId: placeId.isNotEmpty ? placeId : null,
              )
            : null);

    if (result == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open that place. Try another result.'),
        ),
      );
      return;
    }

    setState(() {
      _selected = LatLng(result.latitude, result.longitude);
      _mapCenter = LatLng(result.latitude, result.longitude);
      _selectedResult = result;
      _currentLocationAddress ??= result.preciseDisplayLabel;
    });
    await _completeSelection(result);
  }

  Future<void> _selectNearbyPlace(GoogleMapsNearbyPlace place) async {
    if (_isCompleting) return;

    GoogleMapsPlaceResolution? details;
    if (place.placeId != null && place.placeId!.isNotEmpty) {
      details = await _googleMapsLocationService.getPlaceDetails(
        place.placeId!,
        sessionToken: _sessionToken,
      );
    }
    details ??= await _googleMapsLocationService.reverseGeocode(
      place.latitude,
      place.longitude,
    );

    final result =
        _resultFromResolution(
          details,
          latitude: details?.latitude ?? place.latitude,
          longitude: details?.longitude ?? place.longitude,
          fallbackLabel: place.summaryLabel,
          fallbackFullAddress: place.address,
        ) ??
        _buildFallbackResult(
          latitude: place.latitude,
          longitude: place.longitude,
          fallbackLabel: place.summaryLabel,
          fallbackFullAddress: place.address,
          placeId: place.placeId,
        );

    setState(() {
      _selected = LatLng(result.latitude, result.longitude);
      _mapCenter = LatLng(result.latitude, result.longitude);
      _selectedResult = result;
    });
    await _completeSelection(result);
  }

  Future<void> _completeManualSelection() async {
    final result = _selectedResult;
    if (result == null || _isResolvingSelection || _isCompleting) return;
    await _completeSelection(result);
  }

  Future<void> _completeSelection(SharedLocationPickerResult result) async {
    if (_isCompleting || result.displayLabel.trim().isEmpty) return;
    setState(() {
      _isCompleting = true;
    });

    try {
      final target = LatLng(result.latitude, result.longitude);
      await _animateCameraTo(target, zoom: 16, suppressNextIdle: true);
      String? snapshotPath;
      if (widget.args.mode == SharedLocationPickerMode.chat) {
        snapshotPath = await _createSnapshotJpegPath();
      }
      if (!mounted) return;
      Navigator.of(context).pop(result.copyWith(snapshotPath: snapshotPath));
    } finally {
      if (mounted) {
        setState(() {
          _isCompleting = false;
        });
      }
    }
  }

  Future<void> _animateCameraTo(
    LatLng target, {
    double zoom = 16,
    bool suppressNextIdle = false,
  }) async {
    _selected = target;
    _mapCenter = target;
    if (suppressNextIdle) {
      _suppressNextCameraIdle = true;
    }
    await _map?.animateCamera(CameraUpdate.newLatLngZoom(target, zoom));
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }

  Future<String?> _createSnapshotJpegPath() async {
    final map = _map;
    if (map == null) return null;
    try {
      final Uint8List? png = await map.takeSnapshot();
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
      final file = File(out.path);
      if (!file.existsSync()) return null;
      return file.path;
    } catch (_) {
      return null;
    }
  }

  SharedLocationPickerResult? _resultFromResolution(
    GoogleMapsPlaceResolution? resolution, {
    required double? latitude,
    required double? longitude,
    String? fallbackLabel,
    String? fallbackFullAddress,
  }) {
    if (latitude == null || longitude == null) return null;
    final locality = resolution?.localityLabel.trim() ?? '';
    final fullAddress = resolution?.fullAddress.trim() ?? '';
    final fallback = fallbackLabel?.trim() ?? '';
    final fullFallback = fallbackFullAddress?.trim() ?? '';
    final displayLabel = _preferredDisplayLabel(
      localityLabel: locality,
      fullAddress: fullAddress.isNotEmpty ? fullAddress : fullFallback,
      fallbackLabel: fallback,
      latitude: latitude,
      longitude: longitude,
    );
    if (displayLabel.isEmpty) return null;
    return SharedLocationPickerResult(
      latitude: latitude,
      longitude: longitude,
      displayLabel: displayLabel,
      placeId: resolution?.placeId?.trim().isNotEmpty == true
          ? resolution!.placeId!.trim()
          : null,
      localityLabel: locality.isNotEmpty ? locality : null,
      fullAddress: fullAddress.isNotEmpty
          ? fullAddress
          : (fullFallback.isNotEmpty ? fullFallback : null),
    );
  }

  SharedLocationPickerResult _buildFallbackResult({
    required double latitude,
    required double longitude,
    String? fallbackLabel,
    String? fallbackFullAddress,
    String? placeId,
  }) {
    final fullAddress = fallbackFullAddress?.trim() ?? '';
    final displayLabel = _preferredDisplayLabel(
      localityLabel: '',
      fullAddress: fullAddress,
      fallbackLabel: fallbackLabel?.trim() ?? '',
      latitude: latitude,
      longitude: longitude,
    );
    return SharedLocationPickerResult(
      latitude: latitude,
      longitude: longitude,
      displayLabel: displayLabel,
      placeId: placeId?.trim().isNotEmpty == true ? placeId!.trim() : null,
      fullAddress: fullAddress.isNotEmpty ? fullAddress : null,
    );
  }

  GoogleMapsNearbyPlace _buildPinnedFallbackPlace(LatLng center) {
    final fallback = _buildFallbackResult(
      latitude: center.latitude,
      longitude: center.longitude,
    );
    return GoogleMapsNearbyPlace(
      name: 'Pinned location',
      address: fallback.preciseDisplayLabel,
      latitude: center.latitude,
      longitude: center.longitude,
    );
  }

  String _preferredDisplayLabel({
    required String localityLabel,
    required String fullAddress,
    required String fallbackLabel,
    required double latitude,
    required double longitude,
  }) {
    if (widget.args.mode == SharedLocationPickerMode.chat) {
      if (fullAddress.isNotEmpty) return fullAddress;
      if (fallbackLabel.isNotEmpty) return fallbackLabel;
      if (localityLabel.isNotEmpty) return localityLabel;
      return _formatCoordinateLabel(latitude, longitude);
    }
    if (localityLabel.isNotEmpty) return localityLabel;
    if (fullAddress.isNotEmpty) return fullAddress;
    if (fallbackLabel.isNotEmpty) return fallbackLabel;
    return 'Dropped pin';
  }

  String _queryForSuggestion(GoogleMapsPlaceSuggestion suggestion) {
    return [
      suggestion.primaryText.trim(),
      suggestion.secondaryText.trim(),
    ].where((part) => part.isNotEmpty).join(', ');
  }

  String _formatCoordinateLabel(double latitude, double longitude) {
    return '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
  }

  _SheetSummary _buildCollapsedSummary() {
    if (_isSearchActive) {
      if (_isSearching) {
        return const _SheetSummary(
          title: 'Searching...',
          subtitle: 'Looking for matching places',
          icon: Iconsax.search_normal_1,
        );
      }
      if (_searchSuggestions.isNotEmpty) {
        final first = _searchSuggestions.first;
        return _SheetSummary(
          title: first.primaryText,
          subtitle: first.secondaryText.isNotEmpty
              ? first.secondaryText
              : 'Tap to select this result',
          icon: Iconsax.search_normal_1,
          onTap: () => _selectSearchSuggestion(first),
        );
      }
      return const _SheetSummary(
        title: 'No results found',
        subtitle: 'Try a different search term',
        icon: Iconsax.search_normal_1,
      );
    }

    if (_nearbyPlaces.isNotEmpty) {
      final first = _nearbyPlaces.first;
      return _SheetSummary(
        title: first.summaryLabel,
        subtitle: first.address.trim().isNotEmpty
            ? first.address
            : 'Tap to select this nearby place',
        icon: Iconsax.location,
        onTap: () => _selectNearbyPlace(first),
      );
    }

    if (_isLoadingNearby) {
      return const _SheetSummary(
        title: 'Loading nearby places',
        subtitle: 'Looking around this area',
        icon: Iconsax.location,
      );
    }

    return _SheetSummary(
      title: widget.args.currentLocationActionLabel,
      subtitle: (_currentLocationAddress?.trim().isNotEmpty ?? false)
          ? _currentLocationAddress!.trim()
          : 'Use your device location',
      icon: Iconsax.record,
      onTap: _handleCurrentLocationAction,
    );
  }

  List<Widget> _buildExpandedRows() {
    if (_isSearchActive) {
      if (_isSearching) {
        return const [
          SizedBox(height: 28),
          Center(child: CircularProgressIndicator(color: AppColors.primary)),
          SizedBox(height: 20),
        ];
      }
      if (_searchSuggestions.isEmpty) {
        return const [
          SizedBox(height: 24),
          Center(
            child: VihiEmptyState(
              title: 'No results found',
              message: 'Try a different search term.',
              icon: Iconsax.search_normal_1,
              contentPadding: EdgeInsets.symmetric(horizontal: 24),
            ),
          ),
          SizedBox(height: 12),
        ];
      }
      return [
        for (final suggestion in _searchSuggestions) ...[
          _buildListRow(
            title: suggestion.primaryText,
            subtitle: suggestion.secondaryText,
            icon: Iconsax.search_normal_1,
            onTap: () => _selectSearchSuggestion(suggestion),
          ),
          const Divider(height: 1),
        ],
      ];
    }

    return [
      _buildListRow(
        title: widget.args.currentLocationActionLabel,
        subtitle: (_currentLocationAddress?.trim().isNotEmpty ?? false)
            ? _currentLocationAddress!.trim()
            : 'Use your device location',
        icon: Iconsax.record,
        iconColor: AppColors.primary,
        onTap: _handleCurrentLocationAction,
      ),
      const Divider(height: 1),
      if (_isLoadingNearby)
        const Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        )
      else if (_nearbyPlaces.isEmpty)
        const Padding(
          padding: EdgeInsets.fromLTRB(0, 24, 0, 16),
          child: Center(
            child: VihiEmptyState(
              title: 'No nearby places found',
              message: 'Try moving the map or searching for a different area.',
              icon: Iconsax.location,
              contentPadding: EdgeInsets.symmetric(horizontal: 24),
            ),
          ),
        )
      else
        for (final place in _nearbyPlaces) ...[
          _buildListRow(
            title: place.summaryLabel,
            subtitle: place.address,
            icon: Iconsax.location,
            onTap: () => _selectNearbyPlace(place),
          ),
          const Divider(height: 1),
        ],
    ];
  }

  Widget _buildListRow({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    Color iconColor = AppColors.primary,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: iconColor),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: subtitle.trim().isNotEmpty
          ? Text(
              subtitle,
              style: const TextStyle(color: Colors.black45, fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            )
          : null,
      onTap: _isCompleting ? null : onTap,
    );
  }

  Widget _buildCollapsedPeek() {
    final summary = _buildCollapsedSummary();
    final row = ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(summary.icon, color: AppColors.primary, size: 20),
      title: Text(
        summary.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
      ),
      subtitle: Text(
        summary.subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 11, color: Colors.black45),
      ),
      onTap: _isCompleting ? null : summary.onTap,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _isSearchActive ? 'Search results' : 'Nearby places',
            style: const TextStyle(
              color: Colors.black54,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          row,
        ],
      ),
    );
  }

  Widget _buildExpandedSheet(ScrollController scrollController) {
    final selectedLabel =
        _selectedResult?.labelForMode(widget.args.mode).trim() ?? '';
    final helperText =
        _selectionError ??
        (_isResolvingSelection
            ? 'Resolving this location...'
            : (_selectedResult != null && !_selectedResult!.hasResolvedAddress)
            ? 'Address is still unavailable. We will use this pin with precise coordinates.'
            : selectedLabel.isNotEmpty
            ? selectedLabel
            : 'Move the map to choose a location');
    final rows = _buildExpandedRows();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _isSearchActive ? 'Search results' : 'Nearby places',
            style: const TextStyle(
              color: Colors.black54,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: CustomScrollView(
              controller: scrollController,
              slivers: [SliverToBoxAdapter(child: Column(children: rows))],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            helperText,
            style: TextStyle(
              color: _selectionError == null ? Colors.black54 : Colors.red,
              fontSize: 12,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          VihiButton(
            text: widget.args.confirmActionLabel,
            isLoading: _isCompleting,
            onPressed:
                (_selectedResult == null ||
                    _isResolvingSelection ||
                    _isCompleting)
                ? null
                : _completeManualSelection,
          ),
        ],
      ),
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
            'Android: set GOOGLE_MAPS_API_KEY in .env or android/local.properties.\n'
            'iOS: set GOOGLE_MAPS_API_KEY in ios/Runner/Info.plist.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2_copy, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.args.title,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: _isInitializing
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : Stack(
              children: [
                _mapsKeyOk
                    ? GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: _initialTarget,
                          zoom: _initialZoom,
                        ),
                        onMapCreated: (controller) {
                          _map = controller;
                        },
                        myLocationEnabled: true,
                        myLocationButtonEnabled: false,
                        markers: const {},
                        onTap: (_) {
                          FocusScope.of(context).unfocus();
                        },
                        onCameraMove: (position) {
                          _mapCenter = position.target;
                        },
                        onCameraIdle: () {
                          if (_suppressNextCameraIdle) {
                            _suppressNextCameraIdle = false;
                            return;
                          }
                          final center = _mapCenter ?? _selected;
                          if (center == null) return;
                          unawaited(_resolveSelectionForCenter(center));
                          if (!_isSearchActive) {
                            unawaited(_loadNearbyPlaces(center));
                          }
                        },
                      )
                    : _buildMapsNotConfigured(),
                if (_mapsKeyOk)
                  IgnorePointer(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 44),
                        child: Icon(
                          Iconsax.location,
                          color: AppColors.primary,
                          size: 40,
                        ),
                      ),
                    ),
                  ),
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
                      enabled: _placesKeyOk,
                      onChanged: _onSearchChanged,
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
                        suffixIcon: _isSearching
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
                            : (_searchController.text.trim().isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.close,
                                        color: Colors.black38,
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                        _onSearchChanged('');
                                        setState(() {});
                                      },
                                    )
                                  : null),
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
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 15,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_mapsKeyOk)
                  Positioned(
                    right: 16,
                    top: MediaQuery.of(context).size.height * 0.16,
                    child: GestureDetector(
                      onTap: _handleMapCurrentLocation,
                      child: Container(
                        padding: const EdgeInsets.all(10),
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
                        child: const Icon(
                          Iconsax.gps,
                          color: AppColors.primary,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                if (_mapsKeyOk)
                  DraggableScrollableSheet(
                    controller: _sheetController,
                    initialChildSize: _defaultSheetSize,
                    minChildSize: _collapsedSheetSize,
                    maxChildSize: _expandedSheetSize,
                    snap: true,
                    snapSizes: const [
                      _collapsedSheetSize,
                      _defaultSheetSize,
                      _expandedSheetSize,
                    ],
                    builder: (context, scrollController) {
                      return Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                              offset: Offset(0, -5),
                            ),
                          ],
                        ),
                        child: _isSheetCollapsed
                            ? CustomScrollView(
                                controller: scrollController,
                                slivers: [
                                  SliverToBoxAdapter(
                                    child: _buildCollapsedPeek(),
                                  ),
                                ],
                              )
                            : _buildExpandedSheet(scrollController),
                      );
                    },
                  ),
              ],
            ),
    );
  }
}

class _InitialPickerState {
  const _InitialPickerState({
    required this.target,
    required this.zoom,
    this.result,
    required this.shouldPrefetch,
  });

  _InitialPickerState.fromSeed(
    SharedLocationPickerSeed seed, {
    required SharedLocationPickerMode mode,
    required double zoom,
    required bool shouldPrefetch,
  }) : this(
         target: LatLng(seed.latitude, seed.longitude),
         zoom: zoom,
         result: seed.labelForMode(mode).isEmpty
             ? null
             : SharedLocationPickerResult(
                 latitude: seed.latitude,
                 longitude: seed.longitude,
                 displayLabel: seed.labelForMode(mode),
                 placeId: seed.placeId,
                 localityLabel: seed.localityLabel,
                 fullAddress: seed.fullAddress,
               ),
         shouldPrefetch: shouldPrefetch,
       );

  final LatLng target;
  final double zoom;
  final SharedLocationPickerResult? result;
  final bool shouldPrefetch;
}

class _SheetSummary {
  const _SheetSummary({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;
}
