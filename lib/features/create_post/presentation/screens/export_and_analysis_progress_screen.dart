import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/background_media_queue.dart';
import '../../../../shared/widgets/location/shared_location_picker_types.dart';
import '../../../ai_post_analysis/presentation/providers/ai_post_analysis_provider.dart';
import '../../../video_editor/data/native_export_config.dart';
import '../../domain/entities/post_location.dart';
import '../../domain/entities/create_post_flow.dart';
import '../providers/create_post_draft_provider.dart';
import '../providers/post_location_capture_provider.dart';
import '../providers/video_export_provider.dart';
import '../widgets/post_location_confirmation_sheet.dart';

/// Shows export + AI analysis progress for normal and gig posts.
///
/// On entry the screen reads the [VideoEditorComposition] from the draft and
/// kicks off two native exports:
///   1. **AI preview** (low-res 1x with audio) via [startAiPreviewExport]
///   2. **Final 1080p** via [startNativeExport] (continues on description screen)
///
/// When the AI preview export finishes, the file is uploaded for AI analysis.
/// Only successful AI analysis can move the user to the description screen
/// because the analysis result carries required post/video metadata.
class ExportAndAnalysisProgressScreen extends ConsumerStatefulWidget {
  const ExportAndAnalysisProgressScreen({super.key, required this.args});

  final PostExportAndAnalysisRouteArgs args;

  AssetEntity get asset => args.asset;
  PostFlowKind get flowKind => args.flowKind;
  bool get isTask => flowKind.isGig;

  @override
  ConsumerState<ExportAndAnalysisProgressScreen> createState() =>
      _ExportAndAnalysisProgressScreenState();
}

class _ExportAndAnalysisProgressScreenState
    extends ConsumerState<ExportAndAnalysisProgressScreen> {
  Timer? _thumbTimer;
  int _currentThumbIndex = 0;
  bool _navigatedToDescription = false;
  bool _startedAiAnalysis = false;
  bool _startedExports = false;
  bool _holdAcquired = false;
  String? _acquireError;

  @override
  void initState() {
    super.initState();
    _startThumbCycle();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _kickOffExports();
    });
  }

  void _releaseHold() {
    if (!_holdAcquired) return;
    _holdAcquired = false;
    BackgroundMediaQueue.instance.releaseServerProcessingHold();
  }

  void _startThumbCycle() {
    _thumbTimer?.cancel();
    _thumbTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final draft = ref.read(createPostDraftProvider);
      final thumbs = draft.compositionThumbnails;
      if (thumbs == null || thumbs.isEmpty) return;
      setState(() {
        _currentThumbIndex = (_currentThumbIndex + 1) % thumbs.length;
      });
    });
  }

  @override
  void dispose() {
    _releaseHold();
    _thumbTimer?.cancel();
    super.dispose();
  }

  /// Reads composition from draft and runs exports sequentially.
  ///
  /// The native EventChannel supports only one active listener at a time, so
  /// running two exports in parallel causes the first listener to be replaced
  /// and its progress/completion events to be lost. We therefore run the fast
  /// AI preview (480p@1x with audio) first, then kick off the final 1080p export.
  void _kickOffExports() {
    if (_startedExports) return;
    _startedExports = true;

    final draft = ref.read(createPostDraftProvider);
    final composition = draft.composition;
    if (composition == null || !composition.hasSegments) {
      setState(() {});
      return;
    }

    final overlayPath = draft.overlayPngPath;
    final exportNotifier = ref.read(videoExportProvider.notifier);

    unawaited(() async {
      try {
        await BackgroundMediaQueue.instance.acquireServerProcessingHold(
          phase: 'processing_with_ai',
        );
      } catch (e) {
        debugPrint(
          'ExportAndAnalysisProgressScreen: failed to acquire hold: $e',
        );
        if (mounted) {
          setState(
            () => _acquireError =
                'Could not start. Please keep the app open and try again.',
          );
        }
        return;
      }
      if (!mounted) return;
      _holdAcquired = true;

      // 1. AI preview export (low-res 1x with audio) must finish before 1080p.
      await exportNotifier.startAiPreviewExport(
        composition: composition,
        overlayPngPath: overlayPath,
      );

      // 2. Final 1080p export (continues in background; description screen tracks it)
      if (!mounted) return;
      final latestExport = ref.read(videoExportProvider);
      if (latestExport.aiPreviewFile == null ||
          latestExport.aiPreviewError != null) {
        return;
      }
      unawaited(
        exportNotifier.startNativeExport(
          composition: composition,
          config: const NativeExportConfig.ultra(),
          overlayPngPath: overlayPath,
        ),
      );
    }());
  }

  void _onClose() {
    _releaseHold();
    ref.read(aiPostAnalysisProvider.notifier).cancel();
    // Clean up AI preview file before resetting export state.
    unawaited(ref.read(videoExportProvider.notifier).cleanupAiPreviewFile());
    ref.read(videoExportProvider.notifier).reset();
    if (!mounted) return;
    context.pushReplacement(
      AppRoutes.editPost,
      extra: PostEditorRouteArgs(
        asset: widget.asset,
        flowKind: widget.flowKind,
      ),
    );
  }

  Future<void> _retryAiAnalysis() async {
    final export = ref.read(videoExportProvider);
    final aiPreview = export.aiPreviewFile;
    if (aiPreview == null || !aiPreview.existsSync()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('AI-ready video not found. Please try again.'),
        ),
      );
      return;
    }
    final location = await _locationForAiAnalysis();
    if (!mounted) return;
    _startedAiAnalysis = false;
    await ref
        .read(aiPostAnalysisProvider.notifier)
        .retry(
          file: aiPreview,
          flowKind: widget.flowKind,
          latitude: location?.latitude,
          longitude: location?.longitude,
        );
  }

  Future<void> _retryRequiredAiWorkflow() async {
    final export = ref.read(videoExportProvider);
    if (export.aiPreviewFile == null || export.aiPreviewError != null) {
      await _retryAiPreviewExport();
      return;
    }
    await _retryAiAnalysis();
  }

  Future<void> _retryAiPreviewExport() async {
    final draft = ref.read(createPostDraftProvider);
    final composition = draft.composition;
    if (composition == null || !composition.hasSegments) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not prepare AI video. Please go back and retry.',
          ),
        ),
      );
      return;
    }

    _startedAiAnalysis = false;
    ref.read(aiPostAnalysisProvider.notifier).markWaitingForExport();
    final exportNotifier = ref.read(videoExportProvider.notifier);
    await exportNotifier.startAiPreviewExport(
      composition: composition,
      overlayPngPath: draft.overlayPngPath,
    );

    if (!mounted) return;
    final latestExport = ref.read(videoExportProvider);
    if (latestExport.aiPreviewFile == null ||
        latestExport.aiPreviewError != null ||
        latestExport.isExporting ||
        latestExport.processedFile != null) {
      return;
    }
    unawaited(
      exportNotifier.startNativeExport(
        composition: composition,
        config: const NativeExportConfig.ultra(),
        overlayPngPath: draft.overlayPngPath,
      ),
    );
  }

  /// Starts AI analysis when the AI preview file becomes available.
  Future<void> _startAiIfReady(VideoExportState export) async {
    if (_startedAiAnalysis) return;
    final aiPreview = export.aiPreviewFile;
    if (aiPreview == null || !aiPreview.existsSync()) return;

    _startedAiAnalysis = true;
    final location = await _locationForAiAnalysis();
    if (!mounted) return;

    await ref
        .read(aiPostAnalysisProvider.notifier)
        .startAnalysis(
          file: aiPreview,
          flowKind: widget.flowKind,
          latitude: location?.latitude,
          longitude: location?.longitude,
        );
  }

  Future<PostLocation?> _locationForAiAnalysis() {
    if (widget.flowKind.isGig) {
      return _ensureLocationReadyForAi();
    }
    return _bestEffortLocationForNormalPostAi();
  }

  Future<PostLocation?> _bestEffortLocationForNormalPostAi() async {
    final notifier = ref.read(postLocationCaptureProvider.notifier);
    await notifier.refreshIfNeeded();
    if (!mounted) return null;
    final captureState = ref.read(postLocationCaptureProvider);
    if (!captureState.isReadyForAutomaticUse) {
      return null;
    }
    return captureState.location;
  }

  bool _isApproximatePermission(PostLocationCaptureState captureState) {
    return captureState.permissionAccuracyStatus ==
        LocationAccuracyStatus.reduced;
  }

  Future<PostLocation?> _ensureLocationReadyForAi() async {
    final notifier = ref.read(postLocationCaptureProvider.notifier);
    await notifier.refreshIfNeeded();
    if (!mounted) return null;

    final captureState = ref.read(postLocationCaptureProvider);
    final location = captureState.location;
    if (captureState.isReadyForAutomaticUse) {
      return location;
    }
    if (location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'We could not detect your area for AI analysis. Please adjust it on the map.',
          ),
        ),
      );
      final picked = await context.push<SharedLocationPickerResult>(
        AppRoutes.postLocationPicker,
        extra: SharedLocationPickerArgs.post(
          initialSelection: _toPickerSeed(location),
          initialCameraLocation: _toPickerSeed(captureState.location),
        ),
      );
      if (picked == null) return null;
      notifier.setManualLocation(_toPostLocation(picked));
      return ref.read(postLocationCaptureProvider).location;
    }

    final decision = await PostLocationConfirmationSheet.show(
      context,
      isDismissible: false,
      locationLabel: location.displayLabel.isNotEmpty
          ? location.displayLabel
          : 'Detected area',
      accuracyMeters: location.accuracyMeters,
      isApproximatePermission: _isApproximatePermission(captureState),
      title: location.quality == PostLocationQuality.stale
          ? 'Detected area is a little old'
          : 'Location may be broad',
      message: location.quality == PostLocationQuality.stale
          ? 'We found ${location.displayLabel}, but the fix is a little old. You can keep it or refine it on the map before AI analysis.'
          : 'We detected ${location.displayLabel}, but the location is still a little broad. You can keep this area or refine it on the map before AI analysis.',
    );
    if (!mounted) return null;
    if (decision == PostLocationConfirmationDecision.useDetectedArea) {
      notifier.confirmCurrentLocation();
      return ref.read(postLocationCaptureProvider).location;
    }
    if (decision == PostLocationConfirmationDecision.adjustOnMap) {
      final picked = await context.push<SharedLocationPickerResult>(
        AppRoutes.postLocationPicker,
        extra: SharedLocationPickerArgs.post(
          initialSelection: _toPickerSeed(location),
          initialCameraLocation: _toPickerSeed(location),
        ),
      );
      if (picked == null) return null;
      notifier.setManualLocation(_toPostLocation(picked));
      return ref.read(postLocationCaptureProvider).location;
    }
    return null;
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

  /// Best-effort cleanup of the AI preview file after upload.
  void _cleanupAiPreview() {
    unawaited(ref.read(videoExportProvider.notifier).cleanupAiPreviewFile());
  }

  String _phaseText(VideoExportState export, AiPostAnalysisState ai) {
    if (export.aiPreviewExporting) {
      return 'Phase 1/3: Preparing AI-ready video';
    }
    if (ai.phase == AiAnalysisPhase.uploading ||
        ai.phase == AiAnalysisPhase.submitting) {
      return 'Phase 2/3: Uploading for AI analysis';
    }
    if (ai.phase == AiAnalysisPhase.polling ||
        ai.phase == AiAnalysisPhase.waitingForExport) {
      return 'Phase 3/3: Running AI analysis';
    }
    if (ai.phase == AiAnalysisPhase.succeeded) {
      return 'AI analysis complete';
    }
    if (ai.phase == AiAnalysisPhase.failed ||
        ai.phase == AiAnalysisPhase.cancelled) {
      return 'AI analysis required before posting';
    }
    return 'Preparing AI workflow';
  }

  @override
  Widget build(BuildContext context) {
    // Watch AI preview export completion -> kick off AI analysis.
    ref.listen<VideoExportState>(videoExportProvider, (prev, next) {
      final wasExporting = prev?.aiPreviewExporting ?? true;
      if (wasExporting &&
          !next.aiPreviewExporting &&
          next.aiPreviewFile != null) {
        unawaited(_startAiIfReady(next));
      }
    });

    // Watch AI analysis completion -> navigate to description.
    ref.listen<AiPostAnalysisState>(aiPostAnalysisProvider, (prev, next) {
      if (_navigatedToDescription) return;
      if (next.phase == AiAnalysisPhase.succeeded) {
        final data = next.data;
        if (data != null) {
          ref
              .read(createPostDraftProvider.notifier)
              .setAnalysisMetadata(
                analysisJobId: data.analysisJobId,
                audioLocaleHint: data.audioPrimaryLocale,
                audioLocaleConfidence: data.audioLanguageConfidence,
                audioSpeechPresent: data.speechPresent,
                audioIsMixedLanguage: data.isMixedLanguage,
                audioLocaleAlternatives: data.audioAlternatives,
              );
        }
        _navigatedToDescription = true;
        _releaseHold();
        _cleanupAiPreview();
        if (!mounted) return;
        context.pushReplacement(
          AppRoutes.newGigPost,
          extra: PostDescriptionRouteArgs.descriptionFirst(
            asset: widget.asset,
            flowKind: widget.flowKind,
          ),
        );
      }
    });

    final export = ref.watch(videoExportProvider);
    final ai = ref.watch(aiPostAnalysisProvider);
    final draft = ref.watch(createPostDraftProvider);
    final thumbs = draft.compositionThumbnails ?? [];

    // Progress: AI preview export progress -> AI upload progress.
    final progress = export.aiPreviewExporting
        ? export.aiPreviewProgress.clamp(0.0, 1.0)
        : ai.uploadProgress.clamp(0.0, 1.0);
    final progressPercent = (progress * 100).toStringAsFixed(1);

    final hasError =
        _acquireError != null ||
        export.aiPreviewError != null ||
        ai.error != null;
    final errorText = _acquireError ?? export.aiPreviewError ?? ai.error ?? '';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _onClose();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: _onClose,
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ai.phase == AiAnalysisPhase.succeeded
                      ? '100%'
                      : '$progressPercent%',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _phaseText(export, ai),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.85),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 40),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                    child: _PhoneFrameWithArc(
                      progress: progress,
                      child: thumbs.isEmpty
                          ? Container(
                              color: Colors.grey[900],
                              child: const Center(
                                child: Icon(
                                  Icons.videocam_off_outlined,
                                  color: Colors.white38,
                                  size: 48,
                                ),
                              ),
                            )
                          : _thumbWidget(thumbs),
                    ),
                  ),
                ),
                if (hasError) ...[
                  const SizedBox(height: 16),
                  Text(
                    errorText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (ai.warning != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    ai.warning!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.orange, fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (_acquireError != null ||
                    ai.error != null ||
                    export.aiPreviewError != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (_acquireError == null) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _retryRequiredAiWorkflow,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.white70),
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Retry AI'),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _onClose,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.white38),
                            foregroundColor: Colors.white70,
                          ),
                          child: const Text('Go back'),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _thumbWidget(List<File> thumbs) {
    final file = thumbs[_currentThumbIndex % thumbs.length];
    if (!file.existsSync()) {
      return Container(color: Colors.grey[900]);
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      child: Image.file(
        file,
        key: ValueKey(file.path),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }
}

class _PhoneFrameWithArc extends StatelessWidget {
  final double progress;
  final Widget child;

  const _PhoneFrameWithArc({required this.progress, required this.child});

  static const double _aspectRatio = 9 / 16;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double width = constraints.maxWidth;
        double height = constraints.maxHeight;

        if (width / height > _aspectRatio) {
          width = height * _aspectRatio;
        } else {
          height = width / _aspectRatio;
        }

        const strokePadding = 16.0;
        const gapPadding = 16.0;
        final totalPadding = strokePadding + gapPadding;

        final contentWidth = width - (totalPadding * 2);
        final contentHeight = height - (totalPadding * 2);

        return Center(
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: contentWidth,
                  height: contentHeight,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white24, width: 1.5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14.5),
                      child: child,
                    ),
                  ),
                ),
                SizedBox(
                  width: width - (strokePadding * 2),
                  height: height - (strokePadding * 2),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => CustomPaint(
                      painter: _ProgressBorderPainter(
                        progress: value,
                        cornerRadius: 24,
                        strokeWidth: 16,
                        color: AppColors.primary,
                        trackColor: Colors.grey.withValues(alpha: 0.3),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProgressBorderPainter extends CustomPainter {
  final double progress;
  final double cornerRadius;
  final double strokeWidth;
  final Color color;
  final Color trackColor;

  _ProgressBorderPainter({
    required this.progress,
    required this.cornerRadius,
    required this.strokeWidth,
    required this.color,
    this.trackColor = Colors.transparent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final r = cornerRadius;
    final w = size.width;
    final h = size.height;

    final path = Path();
    path.moveTo(w / 2, 0);
    path.lineTo(w - r, 0);
    path.arcToPoint(Offset(w, r), radius: Radius.circular(r));
    path.lineTo(w, h - r);
    path.arcToPoint(Offset(w - r, h), radius: Radius.circular(r));
    path.lineTo(r, h);
    path.arcToPoint(Offset(0, h - r), radius: Radius.circular(r));
    path.lineTo(0, r);
    path.arcToPoint(Offset(r, 0), radius: Radius.circular(r));
    path.lineTo(w / 2, 0);

    if (trackColor != Colors.transparent) {
      final trackPaint = Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, trackPaint);
    }

    if (progress <= 0) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final pathMetric = path.computeMetrics().first;
    final extractPath = pathMetric.extractPath(
      0.0,
      pathMetric.length * progress,
    );

    canvas.drawPath(extractPath, paint);
  }

  @override
  bool shouldRepaint(covariant _ProgressBorderPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
