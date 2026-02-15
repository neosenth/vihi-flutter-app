import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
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

  @override
  void initState() {
    super.initState();
    _startThumbCycle();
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
    ref.read(videoExportProvider.notifier).reset();
    if (!mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<VideoExportState>(videoExportProvider, (prev, next) {
      if (_navigatedToDescription) return;
      if (next.processedFile != null && !next.isExporting) {
        _navigatedToDescription = true;
        if (!mounted) return;
        context.push(
          AppRoutes.newJobPost,
          extra: {'asset': widget.asset, 'isTask': widget.isTask},
        );
      }
    });

    final export = ref.watch(videoExportProvider);
    final draft = ref.watch(createPostDraftProvider);
    final thumbs = draft.compositionThumbnails ?? [];
    final progress = export.progress.clamp(0.0, 1.0);
    final progressPercent = (progress * 100).toStringAsFixed(1);

    return Scaffold(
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
                '$progressPercent%',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Please don\'t close the app or lock your screen. '
                'You can choose where to share your video next.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.85),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 40),
              Expanded(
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
              if (export.error != null) ...[
                const SizedBox(height: 16),
                Text(
                  export.error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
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

  static const double _aspectRatio = 1080 / 1920;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth.clamp(0.0, 320.0);
        final maxH = constraints.maxHeight;
        final width = (maxH.isFinite && maxH > 0)
            ? (maxW < maxH * _aspectRatio ? maxW : maxH * _aspectRatio)
            : maxW;
        final height = width / _aspectRatio;
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade600, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: child,
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _ProgressArcPainter(
                    progress: progress,
                    cornerRadius: 24,
                    strokeWidth: 4,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ProgressArcPainter extends CustomPainter {
  final double progress;
  final double cornerRadius;
  final double strokeWidth;
  final Color color;

  _ProgressArcPainter({
    required this.progress,
    required this.cornerRadius,
    required this.strokeWidth,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final r = cornerRadius;

    final path = Path()
      ..moveTo(size.width - r, 0)
      ..arcToPoint(
        Offset(size.width, r),
        radius: Radius.circular(r),
        clockwise: false,
      );

    final pathMetric = path.computeMetrics().first;
    final length = pathMetric.length;
    final progressLength = progress * length;
    final extractPath = pathMetric.extractPath(
      0.0,
      progressLength.clamp(0.0, length),
    );

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(extractPath, paint);
  }

  @override
  bool shouldRepaint(covariant _ProgressArcPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
