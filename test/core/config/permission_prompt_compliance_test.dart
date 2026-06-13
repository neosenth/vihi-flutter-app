import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('permission prompt compliance', () {
    test('shared primer cannot defer the native permission request', () {
      final dialog = File(
        'lib/shared/widgets/permission/permission_primer_dialog.dart',
      ).readAsStringSync();
      final service = File(
        'lib/core/services/permission_service.dart',
      ).readAsStringSync();

      expect(dialog, isNot(contains('secondaryLabel')));
      expect(dialog, isNot(contains('Navigator.of(context).pop(false)')));
      expect(service, isNot(contains('l10n.allowAccess')));
      expect(service, isNot(contains('l10n.notNow')));
      expect(service, isNot(contains('PermissionPrimerDialog.show')));
      expect(service, contains('_requestSystemPermission(kind)'));
    });

    test('blocked permissions use app settings result', () {
      final service = File(
        'lib/core/services/permission_service.dart',
      ).readAsStringSync();

      expect(service, contains('currentStatus.isBlocked'));
      expect(service, contains('newStatus.isBlocked'));
      expect(service, contains('return openAppSettings();'));
      expect(service, contains('status.isPermanentlyDenied'));
    });

    test('fresh permission denials do not immediately open settings', () {
      final service = File(
        'lib/core/services/permission_service.dart',
      ).readAsStringSync();

      final denialStart = service.indexOf(
        'final newStatus = await getStatus(kind);',
      );
      final denialEnd = service.indexOf(
        'static PermissionDeniedRationale defaultDeniedRationale',
        denialStart,
      );
      expect(denialStart, isNonNegative);
      expect(denialEnd, isNonNegative);

      final freshDenialFlow = service.substring(denialStart, denialEnd);
      expect(freshDenialFlow, contains('PermissionRequestOutcome.blocked'));
      expect(freshDenialFlow, isNot(contains('_showDeniedRationale')));
      expect(freshDenialFlow, isNot(contains('showBlockedDialog')));
      expect(freshDenialFlow, isNot(contains('openAppSettings')));
    });

    test('proactive blocked permissions do not open settings', () {
      final service = File(
        'lib/core/services/permission_service.dart',
      ).readAsStringSync();

      final blockedStart = service.indexOf('if (currentStatus.isBlocked)');
      final blockedEnd = service.indexOf(
        'final granted = await _requestSystemPermission(kind);',
        blockedStart,
      );
      expect(blockedStart, isNonNegative);
      expect(blockedEnd, isNonNegative);

      final proactiveBlockedFlow = service.substring(blockedStart, blockedEnd);
      expect(proactiveBlockedFlow, contains('if (respectCooldown)'));
      expect(
        proactiveBlockedFlow,
        contains('trigger == PermissionRequestTrigger.userInitiated'),
      );
      expect(
        proactiveBlockedFlow,
        contains('PermissionRequestOutcome.blocked'),
      );
      expect(proactiveBlockedFlow, isNot(contains('showBlockedDialog')));
      expect(proactiveBlockedFlow, isNot(contains('openAppSettings')));
    });

    test('feed does not request permissions proactively', () {
      final feedScreen = File(
        'lib/features/feed/presentation/screens/feed_screen.dart',
      ).readAsStringSync();
      final settingsScreen = File(
        'lib/features/profile/presentation/screens/app_notifications_screen.dart',
      ).readAsStringSync();
      final notificationPermissionProvider = File(
        'lib/features/notifications/presentation/providers/notification_permission_provider.dart',
      ).readAsStringSync();

      expect(
        feedScreen,
        isNot(contains('PermissionService.requestPermission')),
      );
      expect(feedScreen, isNot(contains('AppPermissionKind.notification')));
      expect(feedScreen, isNot(contains('AppPermissionKind.location')));
      expect(
        settingsScreen,
        contains('notificationPermissionRequesterProvider'),
      );
      expect(
        notificationPermissionProvider,
        contains('kind: AppPermissionKind.notification'),
      );
      expect(
        notificationPermissionProvider,
        contains('notificationPermissionAutoPromptDelayProvider'),
      );
      expect(settingsScreen, contains('enablesPush: v'));
    });

    test(
      'app shell uses delayed native notification prompt without primer',
      () {
        final app = File('lib/app.dart').readAsStringSync();

        expect(app, contains('notificationPermissionAutoPromptDelayProvider'));
        expect(app, contains('notificationPermissionRequesterProvider'));
        expect(app, contains('PermissionRequestTrigger.proactive'));
        expect(app, isNot(contains('PermissionPrimerDialog.show')));
        expect(app, isNot(contains('PermissionPrimerDialogConfig')));
        expect(app, isNot(contains('defaultDeniedRationale')));
        expect(app, isNot(contains('notificationPermissionPrimer')));
      },
    );

    test('passive app/feed/discover paths do not initiate GPS', () {
      final app = File('lib/app.dart').readAsStringSync();
      final foregroundSync = File(
        'lib/core/services/foreground_sync_coordinator.dart',
      ).readAsStringSync();
      final feedProviders = File(
        'lib/features/feed/presentation/providers/feed_providers.dart',
      ).readAsStringSync();
      final discoverHomeProvider = File(
        'lib/features/search/presentation/providers/discover_home_provider.dart',
      ).readAsStringSync();
      final discoverSectionProvider = File(
        'lib/features/search/presentation/providers/discover_section_provider.dart',
      ).readAsStringSync();
      final service = File(
        'lib/core/services/permission_service.dart',
      ).readAsStringSync();

      expect(app, isNot(contains('kind: AppPermissionKind.location')));
      expect(foregroundSync, isNot(contains('viewer_location')));
      expect(
        foregroundSync,
        isNot(contains('viewerLocationCoordinatorProvider')),
      );
      for (final source in [
        feedProviders,
        discoverHomeProvider,
        discoverSectionProvider,
      ]) {
        expect(source, isNot(contains('ensureFreshLocationForFeed')));
        expect(source, isNot(contains('freshLocationProtoForFeed')));
        expect(source, isNot(contains('userLocation:')));
      }
      expect(service, contains('static bool get isRequestInFlight'));
      expect(service, contains('static int _requestDepth'));
    });

    test('create post chooser does not require location permission upfront', () {
      final createPostDialog = File(
        'lib/features/create_post/presentation/widgets/create_post_dialog.dart',
      ).readAsStringSync();
      final addPost = File(
        'lib/features/create_post/presentation/screens/add_post_screen.dart',
      ).readAsStringSync();

      expect(createPostDialog, isNot(contains('PermissionService')));
      for (final source in [createPostDialog, addPost]) {
        expect(source, isNot(contains('AppPermissionKind.location')));
        expect(source, isNot(contains('postLocationCaptureProvider')));
        expect(source, isNot(contains('ensureSession')));
        expect(source, isNot(contains('startSession')));
      }
    });

    test('requestable camera and photo states use Continue', () {
      final mediaPicker = File(
        'lib/shared/widgets/media_picker/media_picker_bottom_sheet.dart',
      ).readAsStringSync();
      final addPost = File(
        'lib/features/create_post/presentation/screens/add_post_screen.dart',
      ).readAsStringSync();
      final camera = File(
        'lib/features/chat/presentation/screens/camera_screen.dart',
      ).readAsStringSync();

      for (final source in [mediaPicker, addPost, camera]) {
        expect(source, contains('l10n.continueButton'));
        expect(source, isNot(contains('l10n.allowAccess')));
      }
      expect(mediaPicker, contains('l10n.openSettings'));
      expect(addPost, contains('l10n.openSettings'));
      expect(camera, contains('l10n.openSettings'));
      expect(camera, contains('_handleCameraPermissionAction'));
      expect(camera, contains('PermissionService.openSettings'));
      expect(camera, contains('deniedRationale: null'));
    });

    test('required picker surfaces auto-request before retry UI', () {
      final mediaPicker = File(
        'lib/shared/widgets/media_picker/media_picker_bottom_sheet.dart',
      ).readAsStringSync();
      final addPost = File(
        'lib/features/create_post/presentation/screens/add_post_screen.dart',
      ).readAsStringSync();
      final locationPicker = File(
        'lib/shared/widgets/location/shared_location_picker_screen.dart',
      ).readAsStringSync();

      expect(mediaPicker, contains('_requestPhotoAccess(auto: true)'));
      expect(addPost, contains('_requestMediaPermission(auto: true)'));
      expect(locationPicker, contains('_autoRequestCurrentLocation()'));
      expect(locationPicker, contains('_ensureLocationPermission(auto: true)'));

      for (final source in [mediaPicker, addPost, locationPicker]) {
        expect(source, contains('deniedRationale: null'));
        expect(source, contains('PermissionService.openSettings'));
        expect(source, isNot(contains('PermissionService.showBlockedDialog')));
      }
    });

    test('open settings is only shown for blocked permission states', () {
      final mediaPicker = File(
        'lib/shared/widgets/media_picker/media_picker_bottom_sheet.dart',
      ).readAsStringSync();
      final addPost = File(
        'lib/features/create_post/presentation/screens/add_post_screen.dart',
      ).readAsStringSync();
      final camera = File(
        'lib/features/chat/presentation/screens/camera_screen.dart',
      ).readAsStringSync();

      expect(
        mediaPicker,
        contains('final primaryLabel = _permissionStatus.isBlocked'),
      );
      expect(mediaPicker, contains('? l10n.openSettings'));
      expect(mediaPicker, contains('_permissionStatus.isBlocked && !auto'));
      expect(mediaPicker, contains(': l10n.continueButton'));

      expect(
        addPost,
        contains('final primaryLabel = _mediaPermissionStatus.isBlocked'),
      );
      expect(addPost, contains('? l10n.openSettings'));
      expect(addPost, contains('_mediaPermissionStatus.isBlocked && !auto'));
      expect(addPost, contains(': l10n.continueButton'));

      expect(
        camera,
        contains('final primaryLabel = _cameraPermissionStatus.isBlocked'),
      );
      expect(camera, contains('? l10n.openSettings'));
      expect(camera, contains('if (_cameraPermissionStatus.isBlocked)'));
      expect(camera, contains(': l10n.continueButton'));
    });

    test('blocked permission copy explains what to do after settings', () {
      final english = File('lib/l10n/app_en.arb').readAsStringSync();
      final englishIndia = File('lib/l10n/app_en.arb').readAsStringSync();

      for (final source in [english, englishIndia]) {
        expect(source, contains('allow Camera for ViHi, then return here'));
        expect(source, contains('allow Photos for ViHi, then return here'));
        expect(
          source,
          contains('allow Notifications for ViHi, then return here'),
        );
        expect(source, contains('allow Location for ViHi, then return here'));
        expect(source, contains('allow Microphone for ViHi, then return here'));
      }
    });

    test('location picker has no passive location settings banner', () {
      final locationPicker = File(
        'lib/shared/widgets/location/shared_location_picker_screen.dart',
      ).readAsStringSync();

      expect(locationPicker, isNot(contains('Open iPhone Settings')));
      expect(locationPicker, isNot(contains('Current location is off')));
      expect(locationPicker, isNot(contains('_buildLocationPermissionNudge')));
      expect(
        locationPicker,
        isNot(contains('_shouldShowLocationPermissionNudge')),
      );
      expect(locationPicker, contains('_showLocationSettingsDialog'));
    });

    test('location picker uses a scrollable keyboard fallback', () {
      final locationPicker = File(
        'lib/shared/widgets/location/shared_location_picker_screen.dart',
      ).readAsStringSync();

      expect(locationPicker, contains('MediaQuery.viewInsetsOf(context)'));
      expect(locationPicker, contains('_buildScrollableExpandedSheet'));
      expect(locationPicker, contains('constraints.maxHeight < 280'));
      expect(
        locationPicker,
        contains('keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior'),
      );
      expect(
        locationPicker,
        isNot(contains('_buildSelectionFooter(isKeyboardVisible: true)')),
      );
      expect(locationPicker, contains('if (_mapsKeyOk && !isKeyboardVisible)'));
    });

    test('location search expands the sheet and hides confirmation', () {
      final locationPicker = File(
        'lib/shared/widgets/location/shared_location_picker_screen.dart',
      ).readAsStringSync();

      expect(locationPicker, contains('late final FocusNode _searchFocusNode'));
      expect(locationPicker, contains('focusNode: _searchFocusNode'));
      expect(locationPicker, contains('onTap: _expandSheetForSearch'));
      expect(locationPicker, contains('_expandSheetForSearch()'));
      expect(locationPicker, contains('_scheduleSheetExpansion('));
      expect(locationPicker, contains('_expandedSheetSize'));
      expect(locationPicker, contains('requireSearchMode: true'));
      expect(locationPicker, isNot(contains('_keyboardSheetSize')));
    });

    test('location picker keeps confirmation footer pinned above sheet', () {
      final locationPicker = File(
        'lib/shared/widgets/location/shared_location_picker_screen.dart',
      ).readAsStringSync();

      expect(locationPicker, contains('_selectionFooterReserveHeight'));
      expect(locationPicker, contains('_selectionFooterReserve('));
      expect(locationPicker, contains('child: _buildSelectionFooter(),'));
      expect(locationPicker, contains('minChildSize: _defaultSheetSize'));
      expect(locationPicker, contains('snapSizes: const ['));
      expect(locationPicker, contains('_sheetPullDownOffset'));
      expect(locationPicker, contains('Curves.easeOutBack'));
      expect(locationPicker, isNot(contains('_collapsedSheetSize')));
      expect(locationPicker, isNot(contains('_buildCollapsedPeek')));
    });

    test('location picker debounces and caches map lookups', () {
      final locationPicker = File(
        'lib/shared/widgets/location/shared_location_picker_screen.dart',
      ).readAsStringSync();
      final locationService = File(
        'lib/core/services/google_maps_location_service.dart',
      ).readAsStringSync();

      expect(locationPicker, contains('_scheduleMapLookup(center)'));
      expect(locationPicker, contains('_mapLookupDebounceDuration'));
      expect(locationPicker, contains('_mapLookupMinDistanceMeters'));
      expect(locationPicker, contains('_selectionResultCache'));
      expect(locationPicker, contains('_nearbyPlacesCache'));
      expect(
        locationPicker,
        contains('radiusMeters: _nearbySearchRadiusMeters'),
      );
      expect(locationPicker, isNot(contains('_buildPinnedFallbackPlace')));
      expect(locationService, isNot(contains('_nearbyPlacesWithPlatform')));
    });

    test('nearby place taps preview the pin before final selection', () {
      final locationPicker = File(
        'lib/shared/widgets/location/shared_location_picker_screen.dart',
      ).readAsStringSync();

      final selectNearbyStart = locationPicker.indexOf(
        'Future<void> _selectNearbyPlace',
      );
      final manualCompleteStart = locationPicker.indexOf(
        'Future<void> _completeManualSelection',
        selectNearbyStart,
      );
      expect(selectNearbyStart, isNonNegative);
      expect(manualCompleteStart, isNonNegative);

      final selectNearbyBody = locationPicker.substring(
        selectNearbyStart,
        manualCompleteStart,
      );
      expect(selectNearbyBody, contains('_previewSelection(result)'));
      expect(selectNearbyBody, isNot(contains('_completeSelection')));

      final previewStart = locationPicker.indexOf(
        'Future<void> _previewSelection',
      );
      final settleStart = locationPicker.indexOf(
        'Future<void> _settleSheetAfterPreview',
        previewStart,
      );
      expect(previewStart, isNonNegative);
      expect(settleStart, isNonNegative);

      final previewBody = locationPicker.substring(previewStart, settleStart);
      expect(previewBody, contains('_animateCameraTo'));
      expect(previewBody, contains('_settleSheetAfterPreview'));
      expect(previewBody, contains('FocusScope.of(context).unfocus()'));
      expect(previewBody, isNot(contains('_completeSelection')));
    });

    test(
      'search result taps close search and preview before final selection',
      () {
        final locationPicker = File(
          'lib/shared/widgets/location/shared_location_picker_screen.dart',
        ).readAsStringSync();

        final selectSearchStart = locationPicker.indexOf(
          'Future<void> _selectSearchSuggestion',
        );
        final selectNearbyStart = locationPicker.indexOf(
          'Future<void> _selectNearbyPlace',
          selectSearchStart,
        );
        expect(selectSearchStart, isNonNegative);
        expect(selectNearbyStart, isNonNegative);

        final selectSearchBody = locationPicker.substring(
          selectSearchStart,
          selectNearbyStart,
        );
        expect(
          selectSearchBody,
          contains('_previewSelection(result, clearSearch: true)'),
        );
        expect(selectSearchBody, isNot(contains('_completeSelection')));
        expect(locationPicker, contains('_searchController.clear()'));
      },
    );

    test('video editor add track button guards narrow labels', () {
      final timeline = File(
        'lib/features/video_editor/presentation/widgets/timeline_tracks.dart',
      ).readAsStringSync();

      final buttonStart = timeline.indexOf('class TimelineAddTrackButton');
      expect(buttonStart, isNonNegative);

      final buttonBody = timeline.substring(buttonStart);
      expect(buttonBody, contains('Flexible('));
      expect(buttonBody, contains('overflow: TextOverflow.ellipsis'));
      expect(buttonBody, contains('fontSize: fullWidth ? 14 : 13'));
    });

    test('legacy allow permission strings are not generated', () {
      final localizations = File(
        'lib/l10n/app_localizations.dart',
      ).readAsStringSync();

      expect(localizations, isNot(contains('allowAccess')));
      expect(localizations, isNot(contains('allowVihiCameraGallery')));
      expect(localizations, isNot(contains('allowAllTheTime')));
      expect(localizations, isNot(contains('allowOnlyWhileUsing')));
    });
  });
}
