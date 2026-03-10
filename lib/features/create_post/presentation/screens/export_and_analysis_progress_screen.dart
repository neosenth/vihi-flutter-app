import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../ai_post_analysis/presentation/providers/ai_post_analysis_provider.dart';
import '../providers/create_post_draft_provider.dart';
import '../providers/video_export_provider.dart';

/// Shown after user taps Export: progress %, instruction text, phone frame with
/// cycling thumbnails and progress arc. When export finishes, navigates to description.
/// X stops export immediately (cancels native export) and pops back to editor.
class ExportAndAnalysisProgressScreen extends ConsumerStatefulWidget {
  final AssetEntity asset;
  final bool isTask;

  const ExportAndAnalysisProgressScreen({
    super.key,
    required this.asset,
    this.isTask = false,
  });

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

  @override
  void initState() {
    super.initState();
    _startThumbCycle();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_startAiIfReady(ref.read(videoExportProvider)));
    });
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
    _thumbTimer?.cancel();
    super.dispose();
  }

  void _onClose() {
    ref.read(aiPostAnalysisProvider.notifier).cancel();
    ref.read(videoExportProvider.notifier).reset();
    if (!mounted) return;
    context.pop();
  }

  Future<void> _retryAiAnalysis() async {
    final export = ref.read(videoExportProvider);
    final processed = export.processedFile;
    if (processed == null || !processed.existsSync()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('AI-ready video not found. Export again.'),
        ),
      );
      return;
    }
    final draft = ref.read(createPostDraftProvider);
    final location = draft.location;
    _startedAiAnalysis = false;
    await ref
        .read(aiPostAnalysisProvider.notifier)
        .retry(
          file: processed,
          latitude: location?.latitude,
          longitude: location?.longitude,
        );
  }

  void _continueManually() {
    if (!mounted) return;
    context.pushReplacement(
      AppRoutes.newJobPost,
      extra: {'asset': widget.asset, 'isTask': widget.isTask},
    );
  }

  Future<void> _startAiIfReady(VideoExportState export) async {
    if (_startedAiAnalysis) return;
    final processed = export.processedFile;
    if (processed == null || !processed.existsSync()) return;

    _startedAiAnalysis = true;
    final draft = ref.read(createPostDraftProvider);
    final location = draft.location;

    await ref
        .read(aiPostAnalysisProvider.notifier)
        .startAnalysis(
          file: processed,
          latitude: location?.latitude,
          longitude: location?.longitude,
        );
  }

  String _phaseText(VideoExportState export, AiPostAnalysisState ai) {
    if (export.isExporting) {
      return 'Phase 1/3: Exporting AI-ready video';
    }
    if (ai.phase == AiAnalysisPhase.uploading ||
        ai.phase == AiAnalysisPhase.submitting) {
      return 'Phase 2/3: Uploading AI-ready video';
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
      return 'AI analysis unavailable (manual entry enabled)';
    }
    return 'Preparing AI workflow';
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<VideoExportState>(videoExportProvider, (prev, next) {
      unawaited(_startAiIfReady(next));
    });

    ref.listen<AiPostAnalysisState>(aiPostAnalysisProvider, (prev, next) {
      if (_navigatedToDescription) return;
      if (next.phase == AiAnalysisPhase.succeeded) {
        _navigatedToDescription = true;
        if (!mounted) return;
        context.pushReplacement(
          AppRoutes.newJobPost,
          extra: {'asset': widget.asset, 'isTask': widget.isTask},
        );
      }
    });

    final export = ref.watch(videoExportProvider);
    final ai = ref.watch(aiPostAnalysisProvider);
    final draft = ref.watch(createPostDraftProvider);
    final thumbs = draft.compositionThumbnails ?? [];
    final progress = export.isExporting
        ? export.progress.clamp(0.0, 1.0)
        : ai.uploadProgress.clamp(0.0, 1.0);
    final progressPercent = (progress * 100).toStringAsFixed(1);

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
                    padding: const EdgeInsets.fromLTRB(
                      24,
                      12,
                      24,
                      12,
                    ), // Shrink the whole preview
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
                if (export.error != null || ai.error != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    export.error ?? ai.error ?? '',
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
                if (ai.error != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _retryAiAnalysis,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.white70),
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Retry AI'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _continueManually,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.white38),
                            foregroundColor: Colors.white70,
                          ),
                          child: const Text('Continue Manual'),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 24), // Bottom spacing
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
    return Image.file(file, fit: BoxFit.cover);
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
        // Calculate dimensions that respect aspect ratio and constraints
        double width = constraints.maxWidth;
        double height = constraints.maxHeight;

        if (width / height > _aspectRatio) {
          width = height * _aspectRatio;
        } else {
          height = width / _aspectRatio;
        }

        // Add padding for the progress stroke (so it doesn't get clipped)
        // Padding between the progress bar and the video preview
        const strokePadding = 16.0; // Increased to accommodate thicker stroke
        const gapPadding = 16.0; // Increased to make the preview smaller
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
                // The phone frame content
                SizedBox(
                  width: contentWidth,
                  height: contentHeight,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white24,
                        width: 1.5,
                      ), // Thin border
                    ),
                    // Use ClipRRect to ensure the image forces into the border radius
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        14.5,
                      ), // Slightly less than container radius
                      child: child,
                    ),
                  ),
                ),
                // The progress border
                SizedBox(
                  width:
                      width -
                      (strokePadding * 2), // Width of the progress circle
                  height: height - (strokePadding * 2),
                  child: CustomPaint(
                    painter: _ProgressBorderPainter(
                      progress: progress,
                      cornerRadius: 24,
                      strokeWidth: 16, // Thicker progress bar
                      color: AppColors.primary,
                      trackColor: Colors.grey.withValues(alpha: 0.3),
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

    // Define the full path of the rounded rectangle border, starting from top-center
    final path = Path();

    // Start at top center
    path.moveTo(w / 2, 0);

    // Top right line
    path.lineTo(w - r, 0);
    // Top right corner
    path.arcToPoint(Offset(w, r), radius: Radius.circular(r));

    // Right line
    path.lineTo(w, h - r);
    // Bottom right corner
    path.arcToPoint(Offset(w - r, h), radius: Radius.circular(r));

    // Bottom line
    path.lineTo(r, h);
    // Bottom left corner
    path.arcToPoint(Offset(0, h - r), radius: Radius.circular(r));

    // Left line
    path.lineTo(0, r);
    // Top left corner
    path.arcToPoint(Offset(r, 0), radius: Radius.circular(r));

    // Top left line back to center
    path.lineTo(w / 2, 0);

    // Draw track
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

    // Extract the portion of the path corresponding to progress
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
