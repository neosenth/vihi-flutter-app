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

  @override
  VideoExportState build() {
    ref.onDispose(() {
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
          final v = (p.progress).clamp(0.0, 1.0);
          state = state.copyWith(progress: v);
        });

    // Force even dimensions for H.264 compatibility
    int renderWidth = (parameters.cropWidth ?? sourceWidth.toDouble()).toInt();
    int renderHeight = (parameters.cropHeight ?? sourceHeight.toDouble())
        .toInt();
    if (renderWidth % 2 != 0) renderWidth--;
    if (renderHeight % 2 != 0) renderHeight--;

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
      transform:
          (parameters.isTransformed && renderWidth > 0 && renderHeight > 0)
          ? pve.ExportTransform(
              width: renderWidth,
              height: renderHeight,
              rotateTurns: parameters.rotateTurns,
              x: parameters.cropX?.toInt() ?? 0,
              y: parameters.cropY?.toInt() ?? 0,
              flipX: parameters.flipX,
              flipY: parameters.flipY,
            )
          : null,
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

      state = state.copyWith(
        isExporting: false,
        progress: 1,
        processedFile: resultFile,
      );
    } catch (e) {
      state = state.copyWith(isExporting: false, error: e.toString());
    }
  }

  void reset() {
    state = const VideoExportState();
  }
}

final videoExportProvider =
    NotifierProvider<VideoExportNotifier, VideoExportState>(
      VideoExportNotifier.new,
    );
