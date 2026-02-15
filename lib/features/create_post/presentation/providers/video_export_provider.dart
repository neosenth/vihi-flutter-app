import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:pro_video_editor/pro_video_editor.dart' as pve;

import '../../../video_editor/data/video_export_native.dart';
import '../../domain/entities/post_metadata.dart';

/// Export phase for progress display (single phase: pro_video_editor render only).
enum VideoExportPhase { none, render }

class VideoExportState {
  final bool isExporting;
  final double progress; // 0..1 across both phases
  final VideoExportPhase phase;
  final String? taskId;

  /// Session token for custom editor export; used to cancel via [VideoExportNative.cancelExport].
  final Object? exportSessionToken;
  final File? processedFile;
  final String? error;

  const VideoExportState({
    this.isExporting = false,
    this.progress = 0,
    this.phase = VideoExportPhase.none,
    this.taskId,
    this.exportSessionToken,
    this.processedFile,
    this.error,
  });

  VideoExportState copyWith({
    bool? isExporting,
    double? progress,
    VideoExportPhase? phase,
    String? taskId,
    Object? exportSessionToken,
    bool clearExportSessionToken = false,
    File? processedFile,
    String? error,
  }) {
    return VideoExportState(
      isExporting: isExporting ?? this.isExporting,
      progress: progress ?? this.progress,
      phase: phase ?? this.phase,
      taskId: taskId ?? this.taskId,
      exportSessionToken: clearExportSessionToken
          ? null
          : (exportSessionToken ?? this.exportSessionToken),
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

  /// Sets the processed file when using the custom video editor (export on device).
  /// Call after the custom editor exports; downstream screens use [processedFile] as before.
  void setProcessedFile(File file) {
    state = state.copyWith(
      isExporting: false,
      progress: 1,
      processedFile: file,
      error: null,
      taskId: null,
    );
  }

  /// Marks export as started (e.g. when custom editor begins background export).
  void setExportStarted() {
    state = state.copyWith(
      isExporting: true,
      progress: 0,
      error: null,
      processedFile: null,
      clearExportSessionToken: true,
    );
  }

  /// Registers the export session token so [reset] can cancel it when user taps X.
  void setExportSessionToken(Object sessionToken) {
    state = state.copyWith(exportSessionToken: sessionToken);
  }

  /// Updates progress (0..1) during native export for the progress screen.
  void setExportProgress(double progress) {
    state = state.copyWith(progress: progress.clamp(0.0, 1.0));
  }

  /// Reports export failure (e.g. background export from custom editor).
  void setExportFailed(String error) {
    state = state.copyWith(isExporting: false, error: error);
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
      phase: VideoExportPhase.render,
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

    _progressSub = pve.ProVideoEditor.instance
        .progressStreamById(exportTaskId)
        .listen((p) {
          if (generation != _exportGeneration) return;
          final v = (p.progress).clamp(0.0, 1.0);
          state = state.copyWith(progress: v);
        });

    // Render the whole video (no crop): use full frame, scale to fit 1080x1920 so nothing is cut off.
    final int srcW = sourceWidth.round().clamp(1, 0x7fffffff);
    final int srcH = sourceHeight.round().clamp(1, 0x7fffffff);
    final int cropX = 0;
    final int cropY = 0;
    final int cropW = srcW;
    final int cropH = srcH;

    // Scale to fit inside 1080x1920 (preserve aspect, no cropping of content).
    final double scaleW = cropW > 0 ? _targetWidth / cropW : 1.0;
    final double scaleH = cropH > 0 ? _targetHeight / cropH : 1.0;
    final double scaleFit = scaleW < scaleH ? scaleW : scaleH;
    final double scaleX = scaleFit;
    final double scaleY = scaleFit;

    // High bitrate so we do not downgrade input quality (platform may cap).
    const int exportBitrate = 12000000; // 12 Mbps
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
      bitrate: exportBitrate,
      enableAudio: true,
      customAudioPath: finalAudioPath,
      customAudioVolume: finalAudioPath != null ? 1.0 : null,
      imageBytes: parameters.image,
      blur: parameters.blur,
      colorMatrixList: parameters.colorFilters,
      startTime: Duration(milliseconds: (startValueSeconds * 1000).toInt()),
      endTime: Duration(milliseconds: (endValueSeconds * 1000).toInt()),
      transform: pve.ExportTransform(
        width: cropW,
        height: cropH,
        rotateTurns: parameters.rotateTurns,
        x: cropX,
        y: cropY,
        flipX: parameters.flipX,
        flipY: parameters.flipY,
        scaleX: scaleX,
        scaleY: scaleY,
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
        phase: VideoExportPhase.none,
        processedFile: resultFile,
      );
    } on pve.RenderCanceledException {
      // User went back to editor; cancel() was called. Do not set error.
      if (generation != _exportGeneration) return;
      state = state.copyWith(isExporting: false, phase: VideoExportPhase.none);
    } catch (e) {
      if (generation != _exportGeneration) return;
      state = state.copyWith(
        isExporting: false,
        phase: VideoExportPhase.none,
        error: e.toString(),
      );
    }
  }

  /// Stops any running native export immediately (Android, iOS, macOS only).
  /// Safe to call on other platforms; cancel is no-op there.
  /// [taskId] must be passed in because reset() clears state before this runs.
  Future<void> _cancelNativeExport(String? taskId) async {
    if (taskId == null || taskId.isEmpty) return;
    if (!Platform.isAndroid && !Platform.isIOS && !Platform.isMacOS) return;
    try {
      await pve.ProVideoEditor.instance.cancel(taskId);
    } catch (_) {
      // PlatformException / UnimplementedError on unsupported platforms; ignore.
    }
  }

  void reset() {
    final taskId = state.taskId;
    final exportSessionToken = state.exportSessionToken;
    final wasExporting = state.isExporting;
    _exportGeneration++;
    _progressSub?.cancel();
    state = const VideoExportState(phase: VideoExportPhase.none);
    if (wasExporting && taskId != null) {
      unawaited(_cancelNativeExport(taskId));
    }
    if (exportSessionToken != null) {
      unawaited(VideoExportNative.cancelExport(exportSessionToken));
    }
  }
}

final videoExportProvider =
    NotifierProvider<VideoExportNotifier, VideoExportState>(
      VideoExportNotifier.new,
    );
