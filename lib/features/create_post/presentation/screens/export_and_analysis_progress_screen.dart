import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/background_media_queue.dart';
import '../../../../l10n/app_localizations.dart';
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
    extends ConsumerState<ExportAndAnalysisProgressScreen>
    with SingleTickerProviderStateMixin {
  Timer? _thumbTimer;
  Timer? _messageTimer;
  int _currentThumbIndex = 0;
  int _currentMessageIndex = 0;
  bool _navigatedToDescription = false;
  bool _startedAiAnalysis = false;
  bool _startedExports = false;
  bool _holdAcquired = false;
  String? _acquireError;
  late final AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _startThumbCycle();
    _startMessageCycle();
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
    _thumbTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      final draft = ref.read(createPostDraftProvider);
      final thumbs = draft.compositionThumbnails;
      if (thumbs == null || thumbs.isEmpty) return;
      setState(() {
        _currentThumbIndex = (_currentThumbIndex + 1) % thumbs.length;
      });
    });
  }

  void _startMessageCycle() {
    _messageTimer?.cancel();
    _messageTimer = Timer.periodic(const Duration(milliseconds: 2200), (_) {
      if (!mounted) return;
      setState(() => _currentMessageIndex++);
    });
  }

  @override
  void dispose() {
    _releaseHold();
    _thumbTimer?.cancel();
    _messageTimer?.cancel();
    _glowController.dispose();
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
          setState(() => _acquireError = context.l10n.couldNotStartKeepAppOpen);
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
        SnackBar(content: Text(context.l10n.preparedVideoNotFound)),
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
        SnackBar(content: Text(context.l10n.couldNotPrepareVideoRetry)),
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
        SnackBar(content: Text(context.l10n.locationDetectAreaAdjustOnMap)),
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

    final l10n = context.l10n;
    final locationLabel = location.displayLabel.isNotEmpty
        ? location.displayLabel
        : l10n.detectedAreaLabel;
    final decision = await PostLocationConfirmationSheet.show(
      context,
      isDismissible: false,
      locationLabel: locationLabel,
      accuracyMeters: location.accuracyMeters,
      isApproximatePermission: _isApproximatePermission(captureState),
      title: location.quality == PostLocationQuality.stale
          ? l10n.detectedAreaOldTitle
          : l10n.locationMayBeBroadTitle,
      message: location.quality == PostLocationQuality.stale
          ? l10n.detectedAreaOldMessage(locationLabel)
          : l10n.locationMayBeBroadMessage(locationLabel),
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

    final hasError =
        _acquireError != null ||
        export.aiPreviewError != null ||
        ai.error != null;
    final errorText = _friendlyErrorText(
      _acquireError ?? export.aiPreviewError ?? ai.error ?? '',
      l10n: context.l10n,
    );
    final copy = aiAnalysisScreenCopyFor(
      widget.flowKind,
      export: export,
      ai: ai,
      hasError: hasError,
      l10n: context.l10n,
    );
    final overlayMessages = copy.overlayMessages;
    final overlayIndex = _currentMessageIndex % overlayMessages.length;
    final overlayText = overlayMessages[overlayIndex];
    final overlayIcon = copy.overlayIconAt(overlayIndex);
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    final layoutMetrics = aiAnalysisLayoutMetricsFor(
      MediaQuery.sizeOf(context),
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _onClose();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF090B12),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: layoutMetrics.toolbarHeight,
          leadingWidth: layoutMetrics.leadingWidth,
          leading: IconButton(
            icon: Icon(
              Icons.close,
              color: Colors.white,
              size: layoutMetrics.closeIconSize,
            ),
            onPressed: _onClose,
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              layoutMetrics.horizontalPadding,
              0,
              layoutMetrics.horizontalPadding,
              layoutMetrics.bottomPadding,
            ),
            child: Column(
              children: [
                _AiAnalysisHeader(copy: copy, metrics: layoutMetrics),
                SizedBox(height: layoutMetrics.headerNoticeGap),
                _KeepOpenNotice(metrics: layoutMetrics),
                SizedBox(height: layoutMetrics.noticeMediaGap),
                Expanded(
                  child: _AiAnalysisMediaCard(
                    metrics: layoutMetrics,
                    glowController: _glowController,
                    overlayIcon: overlayIcon,
                    overlayTitle: overlayText,
                    overlaySubtitle: copy.overlaySubtitle,
                    disableAnimations: disableAnimations,
                    child: thumbs.isEmpty
                        ? const _VideoPlaceholder()
                        : _thumbWidget(thumbs),
                  ),
                ),
                SizedBox(height: layoutMetrics.mediaTipGap),
                _AiTipCard(copy: copy, metrics: layoutMetrics),
                if (hasError) ...[
                  SizedBox(height: layoutMetrics.errorGap),
                  Text(
                    errorText,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: layoutMetrics.errorFontSize,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (ai.warning != null) ...[
                  SizedBox(height: layoutMetrics.warningGap),
                  Text(
                    ai.warning!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.primaryLight.withValues(alpha: 0.9),
                      fontSize: layoutMetrics.errorFontSize,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (_acquireError != null ||
                    ai.error != null ||
                    export.aiPreviewError != null) ...[
                  SizedBox(height: layoutMetrics.actionsGap),
                  Row(
                    children: [
                      if (_acquireError == null) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _retryRequiredAiWorkflow,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.primary),
                              foregroundColor: Colors.white,
                            ),
                            child: Text(context.l10n.tryAgain),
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
                          child: Text(context.l10n.goBack),
                        ),
                      ),
                    ],
                  ),
                ],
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
      duration: const Duration(milliseconds: 700),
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

@visibleForTesting
class AiAnalysisScreenCopy {
  const AiAnalysisScreenCopy({
    required this.title,
    required this.subtitle,
    required this.overlayMessages,
    required this.overlayIcons,
    required this.overlaySubtitle,
    required this.tipTitle,
    required this.tipBody,
  });

  final String title;
  final String subtitle;
  final List<String> overlayMessages;
  final List<IconData> overlayIcons;
  final String overlaySubtitle;
  final String tipTitle;
  final String tipBody;

  IconData overlayIconAt(int index) {
    if (overlayIcons.isEmpty) return Icons.auto_awesome_rounded;
    return overlayIcons[index % overlayIcons.length];
  }
}

@visibleForTesting
AiAnalysisScreenCopy aiAnalysisScreenCopyFor(
  PostFlowKind flowKind, {
  required VideoExportState export,
  required AiPostAnalysisState ai,
  required bool hasError,
  AppLocalizations? l10n,
}) {
  if (hasError || ai.phase == AiAnalysisPhase.failed) {
    return AiAnalysisScreenCopy(
      title: l10n?.aiErrorTitle ?? 'We hit a bump',
      subtitle:
          l10n?.aiErrorSubtitle ??
          'Your video is safe. Try again when you are ready.',
      overlayMessages: [l10n?.aiErrorOverlayReady ?? 'Ready when you are'],
      overlayIcons: const [Icons.refresh_rounded],
      overlaySubtitle:
          l10n?.aiErrorOverlaySubtitle ?? 'We can continue from here.',
      tipTitle: l10n?.aiErrorTipTitle ?? 'Nothing has been posted yet.',
      tipBody:
          l10n?.aiErrorTipBody ??
          'You can retry or go back to edit your video.',
    );
  }

  if (ai.phase == AiAnalysisPhase.retrying) {
    return AiAnalysisScreenCopy(
      title: l10n?.aiRetryingTitle ?? 'Finding a clear moment',
      subtitle: l10n?.aiRetryingSubtitle ?? "We'll keep going automatically.",
      overlayMessages: [
        l10n?.aiRetryOverlayFinding ?? 'Finding a clear moment...',
        l10n?.aiRetryOverlayKeepingReady ?? 'Keeping your video ready...',
        l10n?.aiRetryOverlayAlmostBack ?? 'Almost back on track...',
      ],
      overlayIcons: const [
        Icons.wifi_tethering_rounded,
        Icons.hourglass_empty_rounded,
        Icons.restart_alt_rounded,
      ],
      overlaySubtitle:
          l10n?.aiRetryOverlaySubtitle ??
          'This usually clears in a few seconds.',
      tipTitle: l10n?.aiRetryTipTitle ?? 'No need to restart.',
      tipBody:
          l10n?.aiRetryTipBody ??
          "Keep the app open and we'll continue for you.",
    );
  }

  if (flowKind.isGig) {
    return AiAnalysisScreenCopy(
      title: l10n?.aiGigTitle ?? 'Understanding your task',
      subtitle: export.aiPreviewExporting
          ? l10n?.aiGigSubtitleExporting ??
                "We're preparing your video so we can understand the job clearly."
          : l10n?.aiGigSubtitleAnalysing ??
                "We're looking at the details so your gig is easier to describe.",
      overlayMessages: [
        l10n?.aiGigOverlayUnderstanding ?? 'Understanding your task...',
        l10n?.aiGigOverlaySpottingDetails ?? 'Spotting service details...',
        l10n?.aiGigOverlayPreparingDraft ?? 'Preparing a clear gig draft...',
        l10n?.aiGigOverlayCheckingContext ??
            'Checking useful service context...',
      ],
      overlayIcons: const [
        Icons.manage_search_rounded,
        Icons.construction_rounded,
        Icons.description_rounded,
        Icons.lightbulb_outline_rounded,
      ],
      overlaySubtitle:
          l10n?.aiAnalysisMayTakeMoments ?? 'This may take a few moments.',
      tipTitle: l10n?.aiGigTipTitle ?? 'Tip: Clear details help.',
      tipBody:
          l10n?.aiGigTipBody ??
          "We'll suggest a title, description, and useful service info.",
    );
  }

  return AiAnalysisScreenCopy(
    title: l10n?.aiPostTitle ?? 'Getting your post ready',
    subtitle: export.aiPreviewExporting
        ? l10n?.aiPostSubtitleExporting ??
              "We're preparing your video for smart suggestions."
        : l10n?.aiPostSubtitleAnalysing ??
              "We're reading your video to suggest a caption, topics, and audio details.",
    overlayMessages: [
      l10n?.aiPostOverlayReadingScene ?? 'Reading the scene...',
      l10n?.aiPostOverlayCaptionIdeas ?? 'Finding caption ideas...',
      l10n?.aiPostOverlayListeningSpeech ?? 'Listening for speech...',
      l10n?.aiPostOverlayPickingTags ?? 'Picking useful tags...',
    ],
    overlayIcons: const [
      Icons.visibility_rounded,
      Icons.edit_note_rounded,
      Icons.graphic_eq_rounded,
      Icons.tag_rounded,
    ],
    overlaySubtitle:
        l10n?.aiAnalysisMayTakeMoments ?? 'This may take a few moments.',
    tipTitle: l10n?.aiPostTipTitle ?? 'Tip: Better context, better post.',
    tipBody:
        l10n?.aiPostTipBody ??
        "We'll help with caption ideas, topics, and language hints.",
  );
}

String _friendlyErrorText(String message, {AppLocalizations? l10n}) {
  final lower = message.toLowerCase();
  if (lower.contains('resource_exhausted') ||
      lower.contains('resource exhausted') ||
      lower.contains('unavailable') ||
      lower.contains('deadline') ||
      lower.contains('capacity') ||
      lower.contains('api') ||
      lower.contains('ai preview') ||
      lower.contains('ai analysis')) {
    return l10n?.couldNotFinishPreparingVideoTryAgain ??
        'We could not finish preparing your video. Please try again.';
  }
  return message;
}

@visibleForTesting
class AiAnalysisLayoutMetrics {
  const AiAnalysisLayoutMetrics({
    required this.compact,
    required this.tight,
    required this.toolbarHeight,
    required this.leadingWidth,
    required this.closeIconSize,
    required this.horizontalPadding,
    required this.bottomPadding,
    required this.headerIconSize,
    required this.headerIconRadius,
    required this.headerIconSymbolSize,
    required this.headerGlowBlur,
    required this.headerTitleGap,
    required this.titleSubtitleGap,
    required this.titleFontSize,
    required this.subtitleFontSize,
    required this.headerNoticeGap,
    required this.noticeHorizontalPadding,
    required this.noticeVerticalPadding,
    required this.noticeIconSize,
    required this.noticeIconRadius,
    required this.noticeIconSymbolSize,
    required this.noticeTextGap,
    required this.noticeTitleFontSize,
    required this.noticeBodyFontSize,
    required this.noticeMediaGap,
    required this.mediaMinHeight,
    required this.mediaBorderRadius,
    required this.mediaClipRadius,
    required this.mediaBorderWidth,
    required this.mediaOverlayHorizontalPadding,
    required this.mediaGlowSize,
    required this.mediaGlowInnerSize,
    required this.mediaGlowInnerRadius,
    required this.mediaGlowIconSize,
    required this.mediaOverlayIconGap,
    required this.mediaOverlayTitleFontSize,
    required this.mediaOverlaySubtitleGap,
    required this.mediaOverlaySubtitleFontSize,
    required this.mediaTipGap,
    required this.tipHorizontalPadding,
    required this.tipVerticalPadding,
    required this.tipIconSize,
    required this.tipIconSymbolSize,
    required this.tipTextGap,
    required this.tipTitleFontSize,
    required this.tipBodyFontSize,
    required this.errorGap,
    required this.warningGap,
    required this.actionsGap,
    required this.errorFontSize,
  });

  final bool compact;
  final bool tight;
  final double toolbarHeight;
  final double leadingWidth;
  final double closeIconSize;
  final double horizontalPadding;
  final double bottomPadding;
  final double headerIconSize;
  final double headerIconRadius;
  final double headerIconSymbolSize;
  final double headerGlowBlur;
  final double headerTitleGap;
  final double titleSubtitleGap;
  final double titleFontSize;
  final double subtitleFontSize;
  final double headerNoticeGap;
  final double noticeHorizontalPadding;
  final double noticeVerticalPadding;
  final double noticeIconSize;
  final double noticeIconRadius;
  final double noticeIconSymbolSize;
  final double noticeTextGap;
  final double noticeTitleFontSize;
  final double noticeBodyFontSize;
  final double noticeMediaGap;
  final double mediaMinHeight;
  final double mediaBorderRadius;
  final double mediaClipRadius;
  final double mediaBorderWidth;
  final double mediaOverlayHorizontalPadding;
  final double mediaGlowSize;
  final double mediaGlowInnerSize;
  final double mediaGlowInnerRadius;
  final double mediaGlowIconSize;
  final double mediaOverlayIconGap;
  final double mediaOverlayTitleFontSize;
  final double mediaOverlaySubtitleGap;
  final double mediaOverlaySubtitleFontSize;
  final double mediaTipGap;
  final double tipHorizontalPadding;
  final double tipVerticalPadding;
  final double tipIconSize;
  final double tipIconSymbolSize;
  final double tipTextGap;
  final double tipTitleFontSize;
  final double tipBodyFontSize;
  final double errorGap;
  final double warningGap;
  final double actionsGap;
  final double errorFontSize;
}

@visibleForTesting
AiAnalysisLayoutMetrics aiAnalysisLayoutMetricsFor(Size size) {
  final compact = size.width < 390 || size.height < 780;
  final tight = size.width < 360 || size.height < 700;

  return AiAnalysisLayoutMetrics(
    compact: compact,
    tight: tight,
    toolbarHeight: tight ? 44 : (compact ? 48 : 56),
    leadingWidth: tight ? 48 : 56,
    closeIconSize: tight ? 26 : 28,
    horizontalPadding: tight ? 16 : (compact ? 20 : 24),
    bottomPadding: tight ? 12 : (compact ? 14 : 18),
    headerIconSize: tight ? 42 : (compact ? 48 : 56),
    headerIconRadius: tight ? 14 : (compact ? 16 : 18),
    headerIconSymbolSize: tight ? 21 : (compact ? 24 : 28),
    headerGlowBlur: tight ? 18 : (compact ? 21 : 24),
    headerTitleGap: tight ? 12 : (compact ? 14 : 18),
    titleSubtitleGap: tight ? 8 : (compact ? 10 : 12),
    titleFontSize: tight ? 23 : (compact ? 26 : 30),
    subtitleFontSize: tight ? 14 : (compact ? 15 : 16),
    headerNoticeGap: tight ? 12 : (compact ? 14 : 18),
    noticeHorizontalPadding: tight ? 14 : (compact ? 16 : 18),
    noticeVerticalPadding: tight ? 11 : (compact ? 12 : 14),
    noticeIconSize: tight ? 34 : (compact ? 36 : 38),
    noticeIconRadius: tight ? 11 : 12,
    noticeIconSymbolSize: tight ? 19 : (compact ? 20 : 22),
    noticeTextGap: tight ? 12 : 14,
    noticeTitleFontSize: tight ? 13.5 : (compact ? 14 : 15),
    noticeBodyFontSize: tight ? 12 : (compact ? 12.5 : 13),
    noticeMediaGap: tight ? 14 : (compact ? 16 : 20),
    mediaMinHeight: tight ? 220 : (compact ? 250 : 280),
    mediaBorderRadius: tight ? 22 : (compact ? 24 : 26),
    mediaClipRadius: tight ? 20 : (compact ? 22 : 24),
    mediaBorderWidth: compact ? 1.4 : 1.6,
    mediaOverlayHorizontalPadding: tight ? 18 : (compact ? 22 : 24),
    mediaGlowSize: tight ? 72 : (compact ? 82 : 92),
    mediaGlowInnerSize: tight ? 38 : (compact ? 42 : 46),
    mediaGlowInnerRadius: tight ? 13 : (compact ? 15 : 16),
    mediaGlowIconSize: tight ? 20 : (compact ? 22 : 24),
    mediaOverlayIconGap: tight ? 14 : (compact ? 16 : 20),
    mediaOverlayTitleFontSize: tight ? 18 : (compact ? 20 : 22),
    mediaOverlaySubtitleGap: tight ? 6 : 8,
    mediaOverlaySubtitleFontSize: tight ? 13 : (compact ? 14 : 15),
    mediaTipGap: tight ? 14 : (compact ? 16 : 18),
    tipHorizontalPadding: tight ? 14 : (compact ? 16 : 18),
    tipVerticalPadding: tight ? 12 : (compact ? 14 : 16),
    tipIconSize: tight ? 36 : (compact ? 38 : 42),
    tipIconSymbolSize: tight ? 20 : (compact ? 22 : 24),
    tipTextGap: tight ? 12 : 14,
    tipTitleFontSize: tight ? 13 : (compact ? 13.5 : 14),
    tipBodyFontSize: tight ? 12 : (compact ? 12.5 : 13),
    errorGap: tight ? 12 : 16,
    warningGap: tight ? 10 : 12,
    actionsGap: tight ? 10 : 12,
    errorFontSize: tight ? 11.5 : 12,
  );
}

class _AiAnalysisHeader extends StatelessWidget {
  const _AiAnalysisHeader({required this.copy, required this.metrics});

  final AiAnalysisScreenCopy copy;
  final AiAnalysisLayoutMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: metrics.headerIconSize,
          height: metrics.headerIconSize,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(metrics.headerIconRadius),
            border: Border.all(color: AppColors.primaryLight, width: 1.4),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.22),
                blurRadius: metrics.headerGlowBlur,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Icon(
            Icons.auto_awesome_rounded,
            color: AppColors.primaryLight,
            size: metrics.headerIconSymbolSize,
          ),
        ),
        SizedBox(height: metrics.headerTitleGap),
        Text(
          copy.title,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white,
            fontSize: metrics.titleFontSize,
            fontWeight: FontWeight.w800,
            height: 1.08,
            letterSpacing: 0,
          ),
        ),
        SizedBox(height: metrics.titleSubtitleGap),
        Text(
          copy.subtitle,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.72),
            fontSize: metrics.subtitleFontSize,
            fontWeight: FontWeight.w500,
            height: 1.45,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}

class _KeepOpenNotice extends StatelessWidget {
  const _KeepOpenNotice({required this.metrics});

  final AiAnalysisLayoutMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: metrics.noticeHorizontalPadding,
        vertical: metrics.noticeVerticalPadding,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF111522),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Container(
            width: metrics.noticeIconSize,
            height: metrics.noticeIconSize,
            decoration: BoxDecoration(
              color: const Color(0xFF192844),
              borderRadius: BorderRadius.circular(metrics.noticeIconRadius),
            ),
            child: Icon(
              Icons.lock_outline_rounded,
              color: const Color(0xFF77A7FF),
              size: metrics.noticeIconSymbolSize,
            ),
          ),
          SizedBox(width: metrics.noticeTextGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.doNotCloseAppTitle,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: metrics.noticeTitleFontSize,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.doNotCloseAppSubtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.64),
                    fontSize: metrics.noticeBodyFontSize,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AiAnalysisMediaCard extends StatelessWidget {
  const _AiAnalysisMediaCard({
    required this.metrics,
    required this.glowController,
    required this.overlayIcon,
    required this.child,
    required this.overlayTitle,
    required this.overlaySubtitle,
    required this.disableAnimations,
  });

  final AiAnalysisLayoutMetrics metrics;
  final AnimationController glowController;
  final IconData overlayIcon;
  final Widget child;
  final String overlayTitle;
  final String overlaySubtitle;
  final bool disableAnimations;

  static const double _aspectRatio = 0.82;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth;
        final cardHeight = constraints.maxHeight;
        if (cardWidth <= 0 || cardHeight <= 0) {
          return const SizedBox.shrink();
        }
        final fittedWidth = cardWidth / cardHeight > _aspectRatio
            ? cardHeight * _aspectRatio
            : cardWidth;
        final fittedHeight = fittedWidth / _aspectRatio;
        final minHeight = cardHeight < metrics.mediaMinHeight
            ? cardHeight
            : metrics.mediaMinHeight;
        final overlayWidth =
            fittedWidth - metrics.mediaOverlayHorizontalPadding * 2;
        final safeOverlayWidth = overlayWidth > 0 ? overlayWidth : fittedWidth;

        return Center(
          child: SizedBox(
            width: fittedWidth,
            height: fittedHeight.clamp(minHeight, cardHeight).toDouble(),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(metrics.mediaBorderRadius),
                border: Border.all(
                  color: AppColors.primaryLight,
                  width: metrics.mediaBorderWidth,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.28),
                    blurRadius: 34,
                    spreadRadius: -8,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(metrics.mediaClipRadius),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    child,
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.16),
                            Colors.black.withValues(alpha: 0.48),
                            Colors.black.withValues(alpha: 0.70),
                          ],
                        ),
                      ),
                    ),
                    Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: metrics.mediaOverlayHorizontalPadding,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: safeOverlayWidth,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedSwitcher(
                                  duration: disableAnimations
                                      ? Duration.zero
                                      : const Duration(milliseconds: 380),
                                  transitionBuilder: (child, animation) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: ScaleTransition(
                                        scale: Tween<double>(
                                          begin: 0.88,
                                          end: 1,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: _AiGlowIndicator(
                                    key: ValueKey(
                                      'overlay-icon-${overlayIcon.codePoint}-$overlayTitle',
                                    ),
                                    metrics: metrics,
                                    controller: glowController,
                                    icon: overlayIcon,
                                    disableAnimations: disableAnimations,
                                  ),
                                ),
                                SizedBox(height: metrics.mediaOverlayIconGap),
                                AnimatedSwitcher(
                                  duration: disableAnimations
                                      ? Duration.zero
                                      : const Duration(milliseconds: 380),
                                  transitionBuilder: (child, animation) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(
                                        position: Tween<Offset>(
                                          begin: const Offset(0, 0.08),
                                          end: Offset.zero,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: Text(
                                    overlayTitle,
                                    key: ValueKey(overlayTitle),
                                    textAlign: TextAlign.center,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize:
                                          metrics.mediaOverlayTitleFontSize,
                                      fontWeight: FontWeight.w800,
                                      height: 1.15,
                                      letterSpacing: 0,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: metrics.mediaOverlaySubtitleGap,
                                ),
                                Text(
                                  overlaySubtitle,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.72),
                                    fontSize:
                                        metrics.mediaOverlaySubtitleFontSize,
                                    fontWeight: FontWeight.w500,
                                    height: 1.35,
                                    letterSpacing: 0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AiGlowIndicator extends StatelessWidget {
  const _AiGlowIndicator({
    super.key,
    required this.metrics,
    required this.controller,
    required this.icon,
    required this.disableAnimations,
  });

  final AiAnalysisLayoutMetrics metrics;
  final AnimationController controller;
  final IconData icon;
  final bool disableAnimations;

  @override
  Widget build(BuildContext context) {
    if (disableAnimations) {
      return _indicator(1);
    }
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => Transform.scale(
        scale: 0.96 + (controller.value * 0.08),
        child: _indicator(controller.value),
      ),
    );
  }

  Widget _indicator(double value) {
    return Container(
      width: metrics.mediaGlowSize,
      height: metrics.mediaGlowSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.black.withValues(alpha: 0.46),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryLight.withValues(
              alpha: 0.26 + value * 0.24,
            ),
            blurRadius: 22 + (value * 18),
            spreadRadius: 1 + (value * 4),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: metrics.mediaGlowInnerSize,
          height: metrics.mediaGlowInnerSize,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(metrics.mediaGlowInnerRadius),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.38),
                blurRadius: 18,
              ),
            ],
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
            size: metrics.mediaGlowIconSize,
          ),
        ),
      ),
    );
  }
}

class _AiTipCard extends StatelessWidget {
  const _AiTipCard({required this.copy, required this.metrics});

  final AiAnalysisScreenCopy copy;
  final AiAnalysisLayoutMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: metrics.tipHorizontalPadding,
        vertical: metrics.tipVerticalPadding,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF17223A),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: metrics.tipIconSize,
            height: metrics.tipIconSize,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.lightbulb_outline_rounded,
              color: const Color(0xFF9DBBFF),
              size: metrics.tipIconSymbolSize,
            ),
          ),
          SizedBox(width: metrics.tipTextGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  copy.tipTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: metrics.tipTitleFontSize,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  copy.tipBody,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.66),
                    fontSize: metrics.tipBodyFontSize,
                    fontWeight: FontWeight.w500,
                    height: 1.32,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoPlaceholder extends StatelessWidget {
  const _VideoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF111522),
      child: Center(
        child: Icon(
          Icons.movie_creation_outlined,
          color: Colors.white.withValues(alpha: 0.28),
          size: 48,
        ),
      ),
    );
  }
}
