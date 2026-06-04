import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/location/shared_location_picker_types.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../ai_post_analysis/presentation/providers/ai_post_analysis_provider.dart';
import '../../data/create_post_audio_provider.dart';
import '../../domain/create_post_constraints.dart';
import '../../domain/entities/create_post_flow.dart';
import '../../domain/entities/post_location.dart';
import '../../../video_editor/domain/video_editor_callbacks.dart';
import '../../../video_editor/domain/video_editor_composition.dart';
import '../../../video_editor/domain/video_editor_config.dart';
import '../../../video_editor/data/video_source_materializer.dart';
import '../../../video_editor/presentation/screens/video_editor_screen.dart';
import '../../../video_editor/presentation/utils/composition_thumbnails.dart';
import '../providers/create_post_draft_provider.dart';
import '../providers/post_location_capture_provider.dart';
import '../providers/video_export_provider.dart';
import '../widgets/post_location_confirmation_sheet.dart';

/// Wraps the custom [VideoEditorScreen] for the create-post flow.
///
/// On export:
/// - Saves composition to draft, then navigates to
///   [ExportAndAnalysisProgressScreen] for both normal and gig posts.
/// - The progress screen triggers the low-res AI analysis export first, then
///   starts the final 1080p export before moving to details.
///
/// Using `context.go()` unmounts this screen, which prevents the editor's
/// internal export from running (the editor checks `mounted` after
/// `onExportRequested` returns).
class CreatePostVideoEditorScreen extends ConsumerStatefulWidget {
  const CreatePostVideoEditorScreen({super.key, required this.args});

  final PostEditorRouteArgs args;

  AssetEntity get asset => args.asset;
  PostFlowKind get flowKind => args.flowKind;
  bool get isTask => flowKind.isGig;

  @override
  ConsumerState<CreatePostVideoEditorScreen> createState() =>
      _CreatePostVideoEditorScreenState();
}

class _CreatePostVideoEditorScreenState
    extends ConsumerState<CreatePostVideoEditorScreen> {
  String? _videoPath;
  bool _loading = true;
  String? _error;
  bool _didRequestExportNavigation = false;
  bool _cancelInProgress = false;
  bool _disposed = false;
  bool _locationPreflightInProgress = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> _init() async {
    ref.read(videoExportProvider.notifier).reset();
    ref.read(aiPostAnalysisProvider.notifier).reset();
    ref
        .read(createPostDraftProvider.notifier)
        .ensureDraft(asset: widget.asset, flowKind: widget.flowKind);

    final file = await widget.asset.file;
    if (!mounted) return;
    if (file == null) {
      setState(() {
        _loading = false;
        _error = 'Could not load video file';
      });
      return;
    }
    final path = file.path;
    if (path.isEmpty) {
      setState(() {
        _loading = false;
        _error = 'Could not get video path';
      });
      return;
    }
    if (!File(path).existsSync()) {
      setState(() {
        _loading = false;
        _error = 'Video file not found';
      });
      return;
    }
    final materializedPath =
        await VideoSourceMaterializer.materializeForEditing(
          path,
          assetId: widget.asset.id,
          registerTempFile: (file) {
            ref.read(createPostDraftProvider.notifier).registerTempFile(file);
          },
        );
    if (!mounted) return;
    if (materializedPath == null || materializedPath.isEmpty) {
      setState(() {
        _loading = false;
        _error = 'Could not prepare video for editing';
      });
      return;
    }
    setState(() {
      _videoPath = materializedPath;
      _loading = false;
    });
  }

  /// Stores composition + thumbnails in the draft, then navigates to the
  /// appropriate next screen based on whether this is a gig or normal post.
  /// Using `context.go()` removes this screen from the stack so the editor's
  /// internal export is skipped (it checks `mounted` after this returns).
  Future<void> _onExportRequested(
    VideoEditorComposition composition, {
    String? overlayPngPath,
  }) async {
    if (_didRequestExportNavigation) return;
    _didRequestExportNavigation = true;
    try {
      final thumbnails = await getThumbnailsFromComposition(
        context,
        composition,
        count: 6,
        isMounted: () => mounted,
      );
      if (!mounted) return;
      if (thumbnails.isNotEmpty) {
        ref
            .read(createPostDraftProvider.notifier)
            .setCompositionThumbnails(thumbnails);
      }

      ref
          .read(createPostDraftProvider.notifier)
          .setComposition(composition, overlayPngPath: overlayPngPath);

      ref.read(aiPostAnalysisProvider.notifier).markWaitingForExport();
      context.pushReplacement(
        AppRoutes.exportAndAnalysisProgress,
        extra: PostExportAndAnalysisRouteArgs(
          asset: widget.asset,
          flowKind: widget.flowKind,
        ),
      );
    } catch (_) {
      _didRequestExportNavigation = false;
    }
  }

  Future<bool> _onBeforeExportRequested(
    VideoEditorComposition composition,
  ) async {
    if (_didRequestExportNavigation) return false;
    if (composition.segments.isEmpty) return false;
    if (!widget.flowKind.isGig) return true;
    return _ensureGigLocationReadyForExport();
  }

  Future<bool> _ensureGigLocationReadyForExport() async {
    if (_locationPreflightInProgress) return false;
    _locationPreflightInProgress = true;
    try {
      final notifier = ref.read(postLocationCaptureProvider.notifier);
      await notifier.refreshIfNeeded();
      if (!mounted) return false;

      final captureState = ref.read(postLocationCaptureProvider);
      final location = captureState.location;
      if (captureState.isReadyForAutomaticUse) {
        return true;
      }

      if (location == null) {
        return _pickGigTaskLocation(
          initialSelection: null,
          initialCameraLocation: null,
        );
      }

      final decision = await PostLocationConfirmationSheet.show(
        context,
        isDismissible: false,
        locationLabel: location.displayLabel.isNotEmpty
            ? location.displayLabel
            : 'Detected area',
        accuracyMeters: location.accuracyMeters,
        isApproximatePermission:
            captureState.permissionAccuracyStatus ==
            LocationAccuracyStatus.reduced,
        title: location.quality == PostLocationQuality.stale
            ? 'Detected area is a little old'
            : 'Confirm task location',
        message: location.quality == PostLocationQuality.stale
            ? 'We found ${location.displayLabel}, but the fix is a little old. You can keep it or refine it on the map before preparing your task.'
            : 'We detected ${location.displayLabel}. Confirm this area or refine it on the map before preparing your task.',
      );
      if (!mounted) return false;
      if (decision == PostLocationConfirmationDecision.useDetectedArea) {
        notifier.confirmCurrentLocation();
        return true;
      }
      if (decision == PostLocationConfirmationDecision.adjustOnMap) {
        return _pickGigTaskLocation(
          initialSelection: location,
          initialCameraLocation: location,
        );
      }
      return false;
    } finally {
      _locationPreflightInProgress = false;
    }
  }

  Future<bool> _pickGigTaskLocation({
    required PostLocation? initialSelection,
    required PostLocation? initialCameraLocation,
  }) async {
    final picked = await context.push<SharedLocationPickerResult>(
      AppRoutes.postLocationPicker,
      extra: SharedLocationPickerArgs.post(
        initialSelection: _toPickerSeed(initialSelection),
        initialCameraLocation: _toPickerSeed(initialCameraLocation),
        titleOverride: 'Where is this task?',
        confirmActionLabelOverride: 'Use This Task Location',
      ),
    );
    if (!mounted || picked == null) return false;
    ref
        .read(postLocationCaptureProvider.notifier)
        .setManualLocation(_toPostLocation(picked));
    return true;
  }

  SharedLocationPickerSeed? _toPickerSeed(PostLocation? location) {
    if (location == null) return null;
    return SharedLocationPickerSeed(
      latitude: location.latitude,
      longitude: location.longitude,
      placeId: location.placeId,
      localityLabel: location.localityLabel,
      fullAddress: location.fullAddress,
      displayLabel: location.displayLabel,
    );
  }

  PostLocation _toPostLocation(SharedLocationPickerResult result) {
    return PostLocation(
      placeName: result.displayLabel,
      latitude: result.latitude,
      longitude: result.longitude,
      placeId: result.placeId,
      fullAddress: result.fullAddress,
      localityLabel: result.localityLabel,
      capturedAt: DateTime.now(),
      source: PostLocationSource.manualPick,
      quality: PostLocationQuality.goodEnough,
    );
  }

  /// Called when user taps "Next" on the swipe-up preview without editing.
  /// No overlay is passed because the user hasn't added text/sticker layers.
  void _onSkipToNext(VideoEditorComposition composition) {
    if (!mounted || _didRequestExportNavigation) return;
    _didRequestExportNavigation = true;

    ref.read(createPostDraftProvider.notifier).setComposition(composition);

    ref.read(aiPostAnalysisProvider.notifier).markWaitingForExport();
    context.pushReplacement(
      AppRoutes.exportAndAnalysisProgress,
      extra: PostExportAndAnalysisRouteArgs(
        asset: widget.asset,
        flowKind: widget.flowKind,
      ),
    );
  }

  void _onCancel() async {
    if (_cancelInProgress) return;
    _cancelInProgress = true;
    await ref
        .read(createPostDraftProvider.notifier)
        .discardDraftAndCleanupEverything();
    ref.read(aiPostAnalysisProvider.notifier).cancel();
    if (!mounted) return;
    _returnToPreviousRouteOrFeed();
  }

  void _returnToPreviousRouteOrFeed() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.feed);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: VihiSkeletonFullscreenVideo(),
      );
    }
    if (_error != null || _videoPath == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: _returnToPreviousRouteOrFeed,
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _error ?? 'No video',
              style: const TextStyle(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final config = VideoEditorConfig(
      initialVideoPath: _videoPath,
      initialAssetId: widget.asset.id,
      maxDuration: CreatePostConstraints.maxVideoDuration,
      showSwipeUpPreviewFirst: true,
      audioProvider: CreatePostEditorAudioProvider(),
      allowedTools: const {
        VideoEditorTool.edit,
        VideoEditorTool.addClip,
        VideoEditorTool.text,
        VideoEditorTool.sticker,
        VideoEditorTool.voice,
        VideoEditorTool.reorder,
        VideoEditorTool.filters,
        VideoEditorTool.drawing,
        VideoEditorTool.adj,
      },
    );

    // The editor's built-in export callbacks below are kept as no-ops / minimal
    // because `context.go()` in `_onExportRequested` unmounts this screen,
    // preventing the editor from reaching onExportStarted / onExport.
    // They remain wired for the edge case where the editor somehow stays alive.
    final callbacks = VideoEditorCallbacksImpl(
      onExport: (file) {
        if (_disposed || !file.existsSync()) return;
        ref.read(videoExportProvider.notifier).setProcessedFile(file);
      },
      onCancel: _onCancel,
      onBeforeExportRequested: _onBeforeExportRequested,
      onExportRequested: _onExportRequested,
      onExportStarted: () {
        if (_disposed) return;
        ref.read(videoExportProvider.notifier).setExportStarted();
      },
      onExportSessionStarted: (sessionToken) {
        if (_disposed) return;
        ref
            .read(videoExportProvider.notifier)
            .setExportSessionToken(sessionToken);
      },
      onExportProgress: (progress) {
        if (_disposed) return;
        ref.read(videoExportProvider.notifier).setExportProgress(progress);
      },
      onExportFailed: (error) {
        if (_disposed) return;
        ref.read(videoExportProvider.notifier).setExportFailed(error);
      },
      onSkipToNext: _onSkipToNext,
    );

    return VideoEditorScreen(config: config, callbacks: callbacks);
  }
}
