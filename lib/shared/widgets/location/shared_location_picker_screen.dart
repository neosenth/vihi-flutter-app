import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../app.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/native/app_config_channel.dart';
import '../../../core/services/google_maps_location_service.dart';
import '../../../core/services/image_compression_service.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/theme/vihi_colors.dart';
import '../vihi_empty_state.dart';
import '../vihi_button.dart';
import '../dialogs/app_alert_dialog.dart';
import '../skeletons.dart';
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
  static const double _defaultSheetSize = 0.38;
  static const double _expandedSheetSize = 0.85;
  static const double _selectionFooterReserveHeight = 176;
  static const Duration _mapLookupDebounceDuration = Duration(
    milliseconds: 550,
  );
  static const double _mapLookupMinDistanceMeters = 35;
  static const int _nearbySearchRadiusMeters = 2000;

  /// Dark map styling so the Google map matches the app's dark-luxury theme.
  static const String _darkMapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#212121"}]},
  {"elementType":"labels.icon","stylers":[{"visibility":"off"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#9e9e9e"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#212121"}]},
  {"featureType":"administrative","elementType":"geometry","stylers":[{"color":"#757575"}]},
  {"featureType":"administrative.country","elementType":"labels.text.fill","stylers":[{"color":"#9e9e9e"}]},
  {"featureType":"administrative.land_parcel","stylers":[{"visibility":"off"}]},
  {"featureType":"administrative.locality","elementType":"labels.text.fill","stylers":[{"color":"#bdbdbd"}]},
  {"featureType":"poi","elementType":"labels.text.fill","stylers":[{"color":"#757575"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"color":"#181818"}]},
  {"featureType":"poi.park","elementType":"labels.text.fill","stylers":[{"color":"#616161"}]},
  {"featureType":"poi.park","elementType":"labels.text.stroke","stylers":[{"color":"#1b1b1b"}]},
  {"featureType":"road","elementType":"geometry.fill","stylers":[{"color":"#2c2c2c"}]},
  {"featureType":"road","elementType":"labels.text.fill","stylers":[{"color":"#8a8a8a"}]},
  {"featureType":"road.arterial","elementType":"geometry","stylers":[{"color":"#373737"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#3c3c3c"}]},
  {"featureType":"road.highway.controlled_access","elementType":"geometry","stylers":[{"color":"#4e4e4e"}]},
  {"featureType":"road.local","elementType":"labels.text.fill","stylers":[{"color":"#616161"}]},
  {"featureType":"transit","elementType":"labels.text.fill","stylers":[{"color":"#757575"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#000000"}]},
  {"featureType":"water","elementType":"labels.text.fill","stylers":[{"color":"#3d3d3d"}]}
]
''';

  /// Light map styling that mirrors the dark style's structure with warm,
  /// ivory tones so the Google map matches the app's light theme.
  static const String _lightMapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#f5f3ee"}]},
  {"elementType":"labels.icon","stylers":[{"visibility":"off"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#6b6b6b"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#f5f3ee"}]},
  {"featureType":"administrative","elementType":"geometry","stylers":[{"color":"#cfcabd"}]},
  {"featureType":"administrative.country","elementType":"labels.text.fill","stylers":[{"color":"#8a8576"}]},
  {"featureType":"administrative.land_parcel","stylers":[{"visibility":"off"}]},
  {"featureType":"administrative.locality","elementType":"labels.text.fill","stylers":[{"color":"#7a7567"}]},
  {"featureType":"poi","elementType":"labels.text.fill","stylers":[{"color":"#9a9587"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"color":"#e3e7da"}]},
  {"featureType":"poi.park","elementType":"labels.text.fill","stylers":[{"color":"#8a9577"}]},
  {"featureType":"poi.park","elementType":"labels.text.stroke","stylers":[{"color":"#f5f3ee"}]},
  {"featureType":"road","elementType":"geometry.fill","stylers":[{"color":"#ffffff"}]},
  {"featureType":"road","elementType":"labels.text.fill","stylers":[{"color":"#8a8576"}]},
  {"featureType":"road.arterial","elementType":"geometry","stylers":[{"color":"#efece4"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#e9e2d2"}]},
  {"featureType":"road.highway.controlled_access","elementType":"geometry","stylers":[{"color":"#e1d8c2"}]},
  {"featureType":"road.local","elementType":"labels.text.fill","stylers":[{"color":"#9a9587"}]},
  {"featureType":"transit","elementType":"labels.text.fill","stylers":[{"color":"#9a9587"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#cdd9dd"}]},
  {"featureType":"water","elementType":"labels.text.fill","stylers":[{"color":"#8fa0a4"}]}
]
''';

  GoogleMapController? _map;
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;
  late final GoogleMapsLocationService _googleMapsLocationService;
  late final String _sessionToken;
  late final DraggableScrollableController _sheetController;
  Timer? _searchDebounce;
  Timer? _mapLookupDebounce;

  bool _mapsKeyOk = false;
  bool _placesKeyOk = false;
  bool _isInitializing = true;
  bool _isResolvingSelection = false;
  bool _isLoadingNearby = false;
  bool _isSearching = false;
  bool _isCompleting = false;
  bool _suppressNextCameraIdle = false;
  bool _sheetExpansionScheduled = false;
  bool _autoRequestedLocationPermission = false;
  bool _isRequestingLocationPermission = false;
  double _sheetPullDownOffset = 0;
  PermissionAccessStatus _locationPermissionStatus =
      PermissionAccessStatus.denied;

  LatLng _initialTarget = _indiaFallback;
  double _initialZoom = 4;

  LatLng? _selected;
  LatLng? _mapCenter;
  SharedLocationPickerResult? _selectedResult;
  String? _currentLocationAddress;
  String? _selectionError;

  List<GoogleMapsNearbyPlace> _nearbyPlaces = const [];
  List<GoogleMapsPlaceSuggestion> _searchSuggestions = const [];
  final Map<String, SharedLocationPickerResult> _selectionResultCache = {};
  final Map<String, List<GoogleMapsNearbyPlace>> _nearbyPlacesCache = {};

  int _nearbyGeneration = 0;
  int _searchGeneration = 0;
  int _resolveGeneration = 0;
  LatLng? _lastLookupCenter;
  LatLng? _lastResolvedCenter;
  LatLng? _lastNearbyCenter;

  bool get _isSearchActive => _searchController.text.trim().isNotEmpty;
  bool get _isSearchMode => _searchFocusNode.hasFocus || _isSearchActive;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
    _searchFocusNode.addListener(_handleSearchFocusChanged);
    _googleMapsLocationService = GoogleMapsLocationService();
    _sessionToken = const Uuid().v4();
    _sheetController = DraggableScrollableController();
    _bootstrap();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _mapLookupDebounce?.cancel();
    _searchFocusNode.removeListener(_handleSearchFocusChanged);
    _searchFocusNode.dispose();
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

    if (mapsConfigured &&
        widget.args.initialSelection == null &&
        widget.args.initialCameraLocation == null) {
      unawaited(_autoRequestCurrentLocation());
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

  void _handleSearchFocusChanged() {
    if (!mounted) return;
    if (_searchFocusNode.hasFocus) {
      _expandSheetForSearch();
    }
    setState(() {});
  }

  void _handleSheetDragUpdate(DragUpdateDetails details) {
    if (!_sheetController.isAttached) return;
    final height = MediaQuery.sizeOf(context).height;
    if (height <= 0) return;
    final delta = details.primaryDelta ?? details.delta.dy;

    final isPullingBelowNormal =
        _sheetPullDownOffset > 0 ||
        (delta > 0 && _sheetController.size <= _defaultSheetSize + 0.005);
    if (isPullingBelowNormal) {
      final nextOffset = (_sheetPullDownOffset + delta * 0.35).clamp(0.0, 28.0);
      if ((nextOffset - _sheetPullDownOffset).abs() > 0.2) {
        setState(() => _sheetPullDownOffset = nextOffset);
      }
      if (nextOffset > 0 || delta > 0) return;
    }

    final nextSize = (_sheetController.size - delta / height).clamp(
      _defaultSheetSize,
      _expandedSheetSize,
    );
    _sheetController.jumpTo(nextSize);
  }

  void _handleSheetDragEnd(DragEndDetails details) {
    if (!_sheetController.isAttached) return;
    if (_sheetPullDownOffset > 0) {
      setState(() => _sheetPullDownOffset = 0);
    }
    final velocity = details.primaryVelocity ?? 0;
    final currentSize = _sheetController.size;
    const snapSizes = <double>[_defaultSheetSize, _expandedSheetSize];

    double target = snapSizes.first;
    if (velocity < -500) {
      target = snapSizes.firstWhere(
        (size) => size > currentSize + 0.02,
        orElse: () => _expandedSheetSize,
      );
    } else if (velocity > 500) {
      target = snapSizes.lastWhere(
        (size) => size < currentSize - 0.02,
        orElse: () => _defaultSheetSize,
      );
    } else {
      target = snapSizes.reduce((best, size) {
        final bestDistance = (best - currentSize).abs();
        final sizeDistance = (size - currentSize).abs();
        return sizeDistance < bestDistance ? size : best;
      });
    }

    unawaited(
      _sheetController.animateTo(
        target,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  void _scheduleKeyboardSheetExpansion(bool keyboardVisible) {
    if (!keyboardVisible || !_isSearchMode) {
      _sheetExpansionScheduled = false;
      return;
    }
    _expandSheetForSearch();
  }

  void _expandSheetForSearch() {
    _scheduleSheetExpansion(_expandedSheetSize, requireSearchMode: true);
  }

  void _scheduleSheetExpansion(
    double targetSize, {
    bool requireSearchMode = false,
  }) {
    if (_sheetExpansionScheduled) return;
    _sheetExpansionScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sheetExpansionScheduled = false;
      if (!mounted || !_sheetController.isAttached) return;
      if (requireSearchMode && !_isSearchMode) return;
      final target = targetSize
          .clamp(_defaultSheetSize, _expandedSheetSize)
          .toDouble();
      if ((_sheetController.size - target).abs() < 0.01) return;
      unawaited(
        _sheetController.animateTo(
          target,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
        ),
      );
    });
  }

  void _scheduleMapLookup(LatLng center, {bool force = false}) {
    _mapLookupDebounce?.cancel();
    if (!force &&
        _lastLookupCenter != null &&
        _distanceMeters(_lastLookupCenter!, center) <
            _mapLookupMinDistanceMeters) {
      return;
    }
    _mapLookupDebounce = Timer(_mapLookupDebounceDuration, () {
      _lastLookupCenter = center;
      unawaited(_refreshSelectionAndNearby(center));
    });
  }

  Future<void> _refreshSelectionAndNearby(LatLng target) async {
    await Future.wait<void>([
      _resolveSelectionForCenter(target),
      if (!_isSearchActive) _loadNearbyPlaces(target),
    ]);
  }

  String _selectionCacheKey(LatLng center) {
    return '${center.latitude.toStringAsFixed(4)},'
        '${center.longitude.toStringAsFixed(4)}';
  }

  String _nearbyCacheKey(LatLng center) {
    return '${center.latitude.toStringAsFixed(3)},'
        '${center.longitude.toStringAsFixed(3)}';
  }

  double _distanceMeters(LatLng a, LatLng b) {
    const earthRadiusMeters = 6371000.0;
    final dLat = _degreesToRadians(b.latitude - a.latitude);
    final dLng = _degreesToRadians(b.longitude - a.longitude);
    final lat1 = _degreesToRadians(a.latitude);
    final lat2 = _degreesToRadians(b.latitude);
    final h =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1) *
            math.cos(lat2) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return earthRadiusMeters * 2 * math.atan2(math.sqrt(h), math.sqrt(1 - h));
  }

  double _degreesToRadians(double degrees) => degrees * math.pi / 180;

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
        _scheduleMapLookup(center, force: true);
      }
      return;
    }

    _expandSheetForSearch();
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
    if (_lastNearbyCenter != null &&
        _distanceMeters(_lastNearbyCenter!, center) <
            _mapLookupMinDistanceMeters &&
        _nearbyPlaces.isNotEmpty) {
      return;
    }
    final cacheKey = _nearbyCacheKey(center);
    final cachedPlaces = _nearbyPlacesCache[cacheKey];
    if (cachedPlaces != null) {
      _lastNearbyCenter = center;
      if (!mounted || _isSearchActive) return;
      setState(() {
        _nearbyPlaces = cachedPlaces;
        _isLoadingNearby = false;
      });
      return;
    }

    final generation = ++_nearbyGeneration;
    setState(() {
      _isLoadingNearby = true;
    });
    final places = await _googleMapsLocationService.nearbyPlaces(
      center.latitude,
      center.longitude,
      radiusMeters: _nearbySearchRadiusMeters,
    );
    if (!mounted || generation != _nearbyGeneration || _isSearchActive) return;
    _nearbyPlacesCache[cacheKey] = places;
    _lastNearbyCenter = center;
    setState(() {
      _nearbyPlaces = places;
      _isLoadingNearby = false;
    });
  }

  Future<void> _resolveSelectionForCenter(
    LatLng center, {
    bool updateCurrentLocationAddress = false,
  }) async {
    if (!_placesKeyOk) return;
    final cacheKey = _selectionCacheKey(center);
    final cachedResult = _selectionResultCache[cacheKey];
    if (cachedResult != null) {
      _lastResolvedCenter = center;
      setState(() {
        _selected = center;
        _mapCenter = center;
        _selectedResult = cachedResult;
        _isResolvingSelection = false;
        _selectionError = null;
        if (updateCurrentLocationAddress ||
            (_currentLocationAddress?.trim().isEmpty ?? true)) {
          _currentLocationAddress = cachedResult.preciseDisplayLabel;
        }
      });
      return;
    }

    if (_lastResolvedCenter != null &&
        _distanceMeters(_lastResolvedCenter!, center) <
            _mapLookupMinDistanceMeters &&
        _selectedResult != null) {
      setState(() {
        _selected = center;
        _mapCenter = center;
      });
      return;
    }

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
    _selectionResultCache[cacheKey] = result;
    _lastResolvedCenter = center;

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

  Future<void> _autoRequestCurrentLocation() async {
    if (_autoRequestedLocationPermission ||
        _isRequestingLocationPermission ||
        PermissionService.isRequestInFlight) {
      return;
    }
    final allowed = await _ensureLocationPermission(auto: true);
    if (!mounted || !allowed) return;
    await _updateFromCurrentLocation(completeSelection: false);
  }

  Future<void> _handleMapCurrentLocation() async {
    await _requestCurrentLocation(completeSelection: false);
  }

  Future<void> _handleCurrentLocationAction() async {
    await _requestCurrentLocation(completeSelection: true);
  }

  Future<void> _requestCurrentLocation({
    required bool completeSelection,
  }) async {
    final allowed = await _ensureLocationPermission(auto: false);
    if (!mounted || !allowed) return;
    await _updateFromCurrentLocation(completeSelection: completeSelection);
  }

  Future<bool> _ensureLocationPermission({required bool auto}) async {
    if (_isRequestingLocationPermission) return false;

    final currentStatus = await PermissionService.getStatus(
      AppPermissionKind.location,
    );
    if (!mounted) return false;

    setState(() {
      _locationPermissionStatus = currentStatus;
      if (!currentStatus.hasAccess) {
        _autoRequestedLocationPermission = true;
      }
    });

    if (currentStatus.hasAccess) return true;

    if (currentStatus.isBlocked) {
      if (!auto) {
        await _showLocationSettingsDialog();
        if (!mounted) return false;
        final latestStatus = await PermissionService.getStatus(
          AppPermissionKind.location,
        );
        if (!mounted) return false;
        setState(() => _locationPermissionStatus = latestStatus);
        return latestStatus.hasAccess;
      }
      return false;
    }

    if (PermissionService.isRequestInFlight) return false;

    setState(() => _isRequestingLocationPermission = true);
    PermissionRequestOutcome outcome = PermissionRequestOutcome.denied;
    try {
      outcome = await PermissionService.requestPermission(
        context,
        kind: AppPermissionKind.location,
        deniedRationale: null,
      );
    } finally {
      if (mounted) {
        setState(() => _isRequestingLocationPermission = false);
      }
    }

    if (!mounted) return false;
    final latestStatus = await PermissionService.getStatus(
      AppPermissionKind.location,
    );
    if (!mounted) return false;
    setState(() => _locationPermissionStatus = latestStatus);
    return outcome == PermissionRequestOutcome.granted ||
        latestStatus.hasAccess;
  }

  Future<void> _showLocationSettingsDialog() async {
    if (!mounted) return;
    final openSettings = await AppAlertDialog.show(
      context,
      title: context.l10n.locationAccessTitle,
      message: context.l10n.locationAccessMessage,
      confirmLabel: context.l10n.openSettings,
      cancelLabel: context.l10n.cancel,
      barrierDismissible: true,
    );
    if (!mounted || !openSettings) return;
    await PermissionService.openSettings();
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
          SnackBar(content: Text(context.l10n.locationResolveCurrentAreaError)),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.locationUnavailableWithError(error.toString()),
          ),
        ),
      );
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
        SnackBar(content: Text(context.l10n.locationOpenPlaceError)),
      );
      return;
    }

    await _previewSelection(result, clearSearch: true);
  }

  Future<void> _selectNearbyPlace(GoogleMapsNearbyPlace place) async {
    if (_isCompleting) return;

    final result = _buildFallbackResult(
      latitude: place.latitude,
      longitude: place.longitude,
      fallbackLabel: place.summaryLabel,
      fallbackFullAddress: place.address,
      placeId: place.placeId,
    );

    await _previewSelection(result);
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

  Future<void> _previewSelection(
    SharedLocationPickerResult result, {
    bool clearSearch = false,
  }) async {
    FocusScope.of(context).unfocus();
    _searchDebounce?.cancel();
    final target = LatLng(result.latitude, result.longitude);
    if (clearSearch) {
      _searchController.clear();
    }
    setState(() {
      if (clearSearch) {
        _searchSuggestions = const [];
        _isSearching = false;
      }
      _selected = target;
      _mapCenter = target;
      _selectedResult = result;
      _selectionError = null;
      _isResolvingSelection = false;
      _currentLocationAddress ??= result.preciseDisplayLabel;
    });
    await _animateCameraTo(target, zoom: 17, suppressNextIdle: true);
    if (!mounted) return;
    if (!_isSearchActive) {
      unawaited(_loadNearbyPlaces(target));
    }
    await _settleSheetAfterPreview();
  }

  Future<void> _settleSheetAfterPreview() async {
    if (!_sheetController.isAttached) return;
    if (_sheetController.size <= _defaultSheetSize + 0.02) return;
    await _sheetController.animateTo(
      _defaultSheetSize,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
    );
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
      final out = await ImageCompressionService.compressToJpegFile(
        pngPath,
        jpgPath,
        quality: 75,
        maxWidth: 480,
        maxHeight: 320,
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

  List<Widget> _buildExpandedRows() {
    final colors = context.colors;
    if (_isSearchActive) {
      if (_isSearching) {
        return [
          const SizedBox(height: 12),
          ...List.generate(3, (_) => const _LocationRowSkeleton()),
          const SizedBox(height: 12),
        ];
      }
      if (_searchSuggestions.isEmpty) {
        return [
          const SizedBox(height: 24),
          Center(
            child: VihiEmptyState(
              title: context.l10n.noResultsFoundLabel,
              message: context.l10n.tryDifferentSearchTerm,
              icon: Iconsax.search_normal_1,
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            ),
          ),
          const SizedBox(height: 12),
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
          Divider(height: 1, color: colors.line),
        ],
      ];
    }

    return [
      _buildListRow(
        title: widget.args.currentLocationActionLabel,
        subtitle: (_currentLocationAddress?.trim().isNotEmpty ?? false)
            ? _currentLocationAddress!.trim()
            : context.l10n.useDeviceLocation,
        icon: Iconsax.record,
        iconColor: colors.primary,
        onTap: _handleCurrentLocationAction,
      ),
      Divider(height: 1, color: colors.line),
      if (_isLoadingNearby)
        ...List.generate(3, (_) => const _LocationRowSkeleton())
      else if (_nearbyPlaces.isEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 24, 0, 16),
          child: Center(
            child: VihiEmptyState(
              title: context.l10n.noNearbyPlacesFound,
              message: context.l10n.tryMovingMapOrSearchArea,
              icon: Iconsax.location,
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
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
          Divider(height: 1, color: colors.line),
        ],
    ];
  }

  Widget _buildListRow({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    final colors = context.colors;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: iconColor ?? colors.primary),
      title: Text(
        title,
        style: TextStyle(
          color: colors.text,
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: subtitle.trim().isNotEmpty
          ? Text(
              subtitle,
              style: TextStyle(color: colors.muted, fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            )
          : null,
      onTap: _isCompleting ? null : onTap,
    );
  }

  Widget _buildExpandedSheet(
    ScrollController scrollController, {
    required bool isKeyboardVisible,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (isKeyboardVisible || constraints.maxHeight < 280) {
          return _buildScrollableExpandedSheet(
            scrollController,
            isKeyboardVisible: isKeyboardVisible,
          );
        }
        return _buildFixedExpandedSheet(
          scrollController,
          isKeyboardVisible: isKeyboardVisible,
        );
      },
    );
  }

  double _selectionFooterReserve({required bool isKeyboardVisible}) {
    if (isKeyboardVisible) return 0;
    return _selectionFooterReserveHeight +
        MediaQuery.viewPaddingOf(context).bottom;
  }

  Widget _buildScrollableExpandedSheet(
    ScrollController scrollController, {
    required bool isKeyboardVisible,
  }) {
    final bottomSafeInset = MediaQuery.viewPaddingOf(context).bottom;
    final bottomPadding =
        16.0 +
        (isKeyboardVisible ? bottomSafeInset : 0.0) +
        _selectionFooterReserve(isKeyboardVisible: isKeyboardVisible);
    final rows = _buildExpandedRows();

    return CustomScrollView(
      controller: scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 10, 16, bottomPadding),
          sliver: SliverList.list(
            children: [
              _buildSheetDragHandle(),
              const SizedBox(height: 6),
              Text(
                _isSearchActive ? 'Search results' : 'Nearby places',
                style: TextStyle(
                  color: context.colors.muted,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 10),
              ...rows,
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFixedExpandedSheet(
    ScrollController scrollController, {
    required bool isKeyboardVisible,
  }) {
    final bottomSafeInset = MediaQuery.viewPaddingOf(context).bottom;
    final listBottomPadding =
        8.0 + _selectionFooterReserve(isKeyboardVisible: isKeyboardVisible);
    final rows = _buildExpandedRows();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        16 + (isKeyboardVisible ? bottomSafeInset : 0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSheetDragHandle(),
          const SizedBox(height: 6),
          Text(
            _isSearchActive ? 'Search results' : 'Nearby places',
            style: TextStyle(
              color: context.colors.muted,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: CustomScrollView(
              controller: scrollController,
              slivers: [
                SliverToBoxAdapter(child: Column(children: rows)),
                SliverPadding(
                  padding: EdgeInsets.only(bottom: listBottomPadding),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSheetDragHandle() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragUpdate: _handleSheetDragUpdate,
      onVerticalDragEnd: _handleSheetDragEnd,
      child: SizedBox(
        height: 22,
        child: Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: context.colors.lineStrong,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionFooter() {
    final colors = context.colors;
    final result = _selectedResult;
    final selectedLabel = result?.labelForMode(widget.args.mode).trim() ?? '';
    final preciseLabel = result?.preciseDisplayLabel.trim() ?? '';
    final hasResolvedAddress = result?.hasResolvedAddress ?? false;

    final footerTitle = _selectionError != null
        ? 'Location needs attention'
        : _isResolvingSelection
        ? 'Resolving location...'
        : selectedLabel.isNotEmpty
        ? selectedLabel
        : 'Move the map to choose a location';

    final footerSubtitle =
        _selectionError ??
        (_isResolvingSelection
            ? 'Getting the address for this pin.'
            : result == null
            ? 'Search, use the map, or drop a pin manually.'
            : !hasResolvedAddress
            ? 'We will use this pin with precise coordinates.'
            : preciseLabel.isNotEmpty && preciseLabel != selectedLabel
            ? preciseLabel
            : 'Ready to use this pin.');

    final canConfirm =
        result != null && !_isResolvingSelection && !_isCompleting;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: Material(
        color: colors.surface,
        elevation: 18,
        shadowColor: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(
              color: colors.lineStrong.withValues(alpha: 0.85),
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Iconsax.location,
                        color: colors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.selected,
                            style: TextStyle(
                              color: colors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            footerTitle,
                            style: TextStyle(
                              color: _selectionError == null
                                  ? colors.textPrimary
                                  : colors.error,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            footerSubtitle,
                            style: TextStyle(
                              color: _selectionError == null
                                  ? colors.textSecondary
                                  : colors.error,
                              fontSize: 12,
                              height: 1.25,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: AppSpacing.buttonHeight,
                  child: VihiButton(
                    text: widget.args.confirmActionLabel,
                    isLoading: _isCompleting,
                    onPressed: canConfirm ? _completeManualSelection : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMapsNotConfigured() {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.map, size: 44, color: colors.muted),
          const SizedBox(height: 12),
          Text(
            context.l10n.googleMapsNotConfigured,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colors.text,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.googleMapsConfigInstructions,
            style: TextStyle(color: colors.muted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isKeyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    _scheduleKeyboardSheetExpansion(isKeyboardVisible);

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        backgroundColor: colors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Iconsax.arrow_left_2_copy, color: colors.text),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.args.title,
          style: context.appTypography.topBarTitle.copyWith(
            color: colors.text,
          ),
        ),
        centerTitle: true,
      ),
      body: _isInitializing
          ? const _LocationPickerSkeleton()
          : Stack(
              children: [
                _mapsKeyOk
                    ? GoogleMap(
                        style: colors.isDark ? _darkMapStyle : _lightMapStyle,
                        initialCameraPosition: CameraPosition(
                          target: _initialTarget,
                          zoom: _initialZoom,
                        ),
                        onMapCreated: (controller) {
                          _map = controller;
                        },
                        myLocationEnabled: _locationPermissionStatus.hasAccess,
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
                          _scheduleMapLookup(center);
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
                          color: colors.primary,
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
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.line),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      enabled: _placesKeyOk,
                      cursorColor: colors.gold,
                      style: TextStyle(
                        color: colors.text,
                        fontSize: 14,
                      ),
                      onTap: _expandSheetForSearch,
                      onChanged: _onSearchChanged,
                      decoration: InputDecoration(
                        hintText: context.l10n.searchAddressHint,
                        hintStyle: TextStyle(
                          color: colors.muted,
                          fontSize: 14,
                        ),
                        prefixIcon: Icon(
                          Iconsax.search_normal_1,
                          color: colors.primary,
                        ),
                        suffixIcon: _isSearching
                            ? Padding(
                                padding: const EdgeInsets.all(12),
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: colors.primary,
                                  ),
                                ),
                              )
                            : (_searchController.text.trim().isNotEmpty
                                  ? IconButton(
                                      icon: Icon(
                                        Icons.close,
                                        color: colors.muted,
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
                          borderSide: BorderSide(
                            color: colors.primary,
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
                          color: colors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.line),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Iconsax.gps,
                          color: colors.primary,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                if (_mapsKeyOk)
                  Positioned.fill(
                    child: AnimatedContainer(
                      duration: _sheetPullDownOffset == 0
                          ? const Duration(milliseconds: 220)
                          : Duration.zero,
                      curve: Curves.easeOutBack,
                      transform: Matrix4.translationValues(
                        0,
                        _sheetPullDownOffset,
                        0,
                      ),
                      child: DraggableScrollableSheet(
                        controller: _sheetController,
                        initialChildSize: _defaultSheetSize,
                        minChildSize: _defaultSheetSize,
                        maxChildSize: _expandedSheetSize,
                        snap: true,
                        snapSizes: const [
                          _defaultSheetSize,
                          _expandedSheetSize,
                        ],
                        builder: (context, scrollController) {
                          return Material(
                            color: colors.surface,
                            elevation: 10,
                            shadowColor: Colors.black54,
                            clipBehavior: Clip.antiAlias,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                            child: DecoratedBox(
                              decoration: const BoxDecoration(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(24),
                                ),
                              ),
                              child: _buildExpandedSheet(
                                scrollController,
                                isKeyboardVisible: isKeyboardVisible,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                if (_mapsKeyOk && !isKeyboardVisible)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: _buildSelectionFooter(),
                  ),
              ],
            ),
    );
  }
}

class _LocationPickerSkeleton extends StatelessWidget {
  const _LocationPickerSkeleton();

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonGroup(
      child: Stack(
        children: const [
          Positioned.fill(child: VihiSkeleton()),
          Positioned(
            left: 16,
            right: 16,
            top: 16,
            child: VihiSkeleton(
              height: 50,
              borderRadius: BorderRadius.all(
                Radius.circular(AppSpacing.radiusFull),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: VihiSkeletonCard(
              borderRadius: AppSpacing.radiusXl,
              padding: EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VihiSkeletonLine(widthFactor: 0.42, height: 18),
                  SizedBox(height: 18),
                  _LocationRowSkeleton(),
                  Divider(height: 22),
                  _LocationRowSkeleton(),
                  Divider(height: 22),
                  _LocationRowSkeleton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationRowSkeleton extends StatelessWidget {
  const _LocationRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          VihiSkeleton(width: 38, height: 38, shape: BoxShape.circle),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VihiSkeletonLine(widthFactor: 0.62, height: 14),
                SizedBox(height: 7),
                VihiSkeletonLine(widthFactor: 0.84, height: 12),
              ],
            ),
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
