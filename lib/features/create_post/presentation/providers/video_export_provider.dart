import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:pro_video_editor/pro_video_editor.dart' as pve;

import '../../domain/entities/post_metadata.dart';

class VideoExportState {
  final bool isExporting;
  final double progress; // 0..1
  final String? taskId;
  final File? processedFile;
  final String? error;

  const VideoExportState({
    this.isExporting = false,
    this.progress = 0,
    this.taskId,
    this.processedFile,
    this.error,
  });

  VideoExportState copyWith({
    bool? isExporting,
    double? progress,
    String? taskId,
    File? processedFile,
    String? error,
  }) {
    return VideoExportState(
      isExporting: isExporting ?? this.isExporting,
      progress: progress ?? this.progress,
      taskId: taskId ?? this.taskId,
      processedFile: processedFile ?? this.processedFile,
      error: error,
    );
  }
}

class VideoExportNotifier extends Notifier<VideoExportState> {
  StreamSubscription<pve.ProgressModel>? _progressSub;
  int _exportGeneration = 0;

  static const int _targetWidth = 1080;
  static const int _targetHeight = 1920;

  @override
  VideoExportState build() {
    ref.onDispose(() {
      // Invalidate any in-flight export completion callbacks.
      _exportGeneration++;
      _progressSub?.cancel();
    });
    return const VideoExportState();
  }

  Future<void> startExport({
    required List<VideoSegmentData> segments,
    required CompleteParameters parameters,
    required double startValueSeconds,
    required double endValueSeconds,
    required int sourceWidth,
    required int sourceHeight,
    String? customAudioPath,
  }) async {
    final int generation = ++_exportGeneration;
    await _progressSub?.cancel();

    if (segments.isEmpty) {
      state = state.copyWith(
        isExporting: false,
        error: 'No video segments to export',
      );
      return;
    }

    final directory = await getTemporaryDirectory();
    final outputPath =
        '${directory.path}/edited_${DateTime.now().millisecondsSinceEpoch}.mp4';

    final exportTaskId = 'export_${DateTime.now().millisecondsSinceEpoch}';

    state = state.copyWith(
      isExporting: true,
      progress: 0,
      taskId: exportTaskId,
      processedFile: null,
      error: null,
    );

    // Validate audio path
    String? finalAudioPath = customAudioPath;
    if (finalAudioPath != null) {
      final audioFile = File(finalAudioPath);
      if (!audioFile.existsSync()) {
        finalAudioPath = null;
      } else {
        final audioSize = await audioFile.length();
        if (audioSize == 0) {
          finalAudioPath = null;
        }
      }
    }

    // Start progress subscription (best effort)
    _progressSub = pve.ProVideoEditor.instance
        .progressStreamById(exportTaskId)
        .listen((p) {
          if (generation != _exportGeneration) return;
          final v = (p.progress).clamp(0.0, 1.0);
          state = state.copyWith(progress: v);
        });

    // Force output to 9:16 1080x1920 (industry standard for reels/shorts).
    // Note: pro_video_editor's ExportTransform exposes output size + crop offsets.
    // We preserve the user's crop offsets when available, while enforcing output size.
    final int cropX = (parameters.cropX ?? 0).toInt();
    final int cropY = (parameters.cropY ?? 0).toInt();

    final exportModel = pve.VideoRenderData(
      id: exportTaskId,
      videoSegments: segments
          .map(
            (s) => pve.VideoSegment(
              video: pve.EditorVideo.file(s.file),
              startTime: s.startTime,
              endTime: s.endTime,
            ),
          )
          .toList(),
      outputFormat: pve.VideoOutputFormat.mp4,
      enableAudio: true,
      customAudioPath: finalAudioPath,
      customAudioVolume: finalAudioPath != null ? 1.0 : null,
      imageBytes: parameters.image,
      blur: parameters.blur,
      colorMatrixList: parameters.colorFilters,
      startTime: Duration(milliseconds: (startValueSeconds * 1000).toInt()),
      endTime: Duration(milliseconds: (endValueSeconds * 1000).toInt()),
      // Always apply a transform to guarantee output resolution/aspect.
      transform: pve.ExportTransform(
        width: _targetWidth,
        height: _targetHeight,
        rotateTurns: parameters.rotateTurns,
        x: cropX,
        y: cropY,
        flipX: parameters.flipX,
        flipY: parameters.flipY,
      ),
    );

    try {
      final resultPath = await pve.ProVideoEditor.instance.renderVideoToFile(
        outputPath,
        exportModel,
      );
      final resultFile = File(resultPath);
      if (!resultFile.existsSync()) {
        throw Exception(
          'Export reported success but file missing: $resultPath',
        );
      }
      final resultSize = await resultFile.length();
      if (resultSize == 0) {
        throw Exception('Exported video file is empty (0 bytes).');
      }

      // If user navigated back / cancelled, ignore completion and cleanup.
      if (generation != _exportGeneration) {
        try {
          await resultFile.delete();
        } catch (_) {}
        return;
      }

      state = state.copyWith(
        isExporting: false,
        progress: 1,
        processedFile: resultFile,
      );
    } catch (e) {
      if (generation != _exportGeneration) return;
      state = state.copyWith(isExporting: false, error: e.toString());
    }
  }

  void reset() {
    _exportGeneration++;
    _progressSub?.cancel();
    state = const VideoExportState();
  }
}

final videoExportProvider =
    NotifierProvider<VideoExportNotifier, VideoExportState>(
      VideoExportNotifier.new,
    );
