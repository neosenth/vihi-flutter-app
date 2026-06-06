import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../video_editor/data/native_export_config.dart';
import '../../../video_editor/data/video_export_native.dart';
import '../../../video_editor/data/video_export_service.dart';
import '../../../video_editor/domain/video_editor_composition.dart';

/// Export phase for progress display.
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

  // --- AI preview export (low-res 1x with audio, all video post flows) ---
  final bool aiPreviewExporting;
  final double aiPreviewProgress;
  final File? aiPreviewFile;
  final String? aiPreviewError;
  final Object? aiPreviewSessionToken;

  const VideoExportState({
    this.isExporting = false,
    this.progress = 0,
    this.phase = VideoExportPhase.none,
    this.taskId,
    this.exportSessionToken,
    this.processedFile,
    this.error,
    this.aiPreviewExporting = false,
    this.aiPreviewProgress = 0,
    this.aiPreviewFile,
    this.aiPreviewError,
    this.aiPreviewSessionToken,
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
    bool? aiPreviewExporting,
    double? aiPreviewProgress,
    File? aiPreviewFile,
    bool clearAiPreviewFile = false,
    String? aiPreviewError,
    bool clearAiPreviewError = false,
    Object? aiPreviewSessionToken,
    bool clearAiPreviewSessionToken = false,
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
      aiPreviewExporting: aiPreviewExporting ?? this.aiPreviewExporting,
      aiPreviewProgress: aiPreviewProgress ?? this.aiPreviewProgress,
      aiPreviewFile: clearAiPreviewFile
          ? null
          : (aiPreviewFile ?? this.aiPreviewFile),
      aiPreviewError: clearAiPreviewError
          ? null
          : (aiPreviewError ?? this.aiPreviewError),
      aiPreviewSessionToken: clearAiPreviewSessionToken
          ? null
          : (aiPreviewSessionToken ?? this.aiPreviewSessionToken),
    );
  }
}

class VideoExportNotifier extends Notifier<VideoExportState> {
  int _exportGeneration = 0;
  int _aiPreviewGeneration = 0;

  @override
  VideoExportState build() {
    ref.onDispose(() {
      _exportGeneration++;
      _aiPreviewGeneration++;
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

  /// Starts a native export using [NativeExportConfig] for full control over
  /// resolution, bitrate, fps, speed, and audio stripping.
  ///
  /// The [composition] and optional [overlayPngPath] are passed directly to
  /// [VideoExportService.exportWithConfig]. Progress and result are reflected
  /// in the provider state so downstream UI can react.
  Future<void> startNativeExport({
    required VideoEditorComposition composition,
    required NativeExportConfig config,
    String? overlayPngPath,
  }) async {
    final int generation = ++_exportGeneration;

    state = state.copyWith(
      isExporting: true,
      progress: 0,
      phase: VideoExportPhase.render,
      processedFile: null,
      error: null,
      clearExportSessionToken: true,
    );

    final service = VideoExportService();
    final (file, nativeError) = await service.exportWithConfig(
      composition,
      config: config,
      overlayPngPath: overlayPngPath,
      foregroundPhase: 'exporting',
      onSessionStarted: (sessionId) {
        if (generation != _exportGeneration) return;
        state = state.copyWith(exportSessionToken: sessionId);
      },
      onProgress: (progress) {
        if (generation != _exportGeneration) return;
        state = state.copyWith(progress: progress.clamp(0.0, 1.0));
      },
    );

    if (generation != _exportGeneration) {
      if (file != null) {
        try {
          await file.delete();
        } catch (_) {}
      }
      return;
    }

    if (file != null) {
      if (kDebugMode) {
        final size = await file.length();
        debugPrint(
          'VideoExportNotifier: native export OK config=$config size=$size',
        );
      }
      state = state.copyWith(
        isExporting: false,
        progress: 1,
        phase: VideoExportPhase.none,
        processedFile: file,
        error: null,
      );
    } else {
      final userMessage = nativeError != null
          ? VideoExportNative.mapExportError(nativeError)
          : 'Export failed. Please try again.';
      if (kDebugMode) {
        debugPrint(
          'VideoExportNotifier: native export FAILED error=$nativeError',
        );
      }
      state = state.copyWith(
        isExporting: false,
        phase: VideoExportPhase.none,
        error: userMessage,
      );
    }
  }

  /// Exports a low-resolution 1x audio-preserving preview for AI analysis.
  ///
  /// Runs before the final 1080p export so native export listeners do not
  /// replace each other while both exports are active.
  /// The result is stored in [aiPreviewFile] for upload to the AI service.
  Future<void> startAiPreviewExport({
    required VideoEditorComposition composition,
    String? overlayPngPath,
  }) async {
    final int generation = ++_aiPreviewGeneration;

    state = state.copyWith(
      aiPreviewExporting: true,
      aiPreviewProgress: 0,
      clearAiPreviewFile: true,
      clearAiPreviewError: true,
      clearAiPreviewSessionToken: true,
    );

    final service = VideoExportService();
    final (file, nativeError) = await service.exportWithConfig(
      composition,
      config: const NativeExportConfig.aiPreview(),
      overlayPngPath: overlayPngPath,
      foregroundPhase: 'ai_preview_export',
      onSessionStarted: (sessionId) {
        if (generation != _aiPreviewGeneration) return;
        state = state.copyWith(aiPreviewSessionToken: sessionId);
      },
      onProgress: (progress) {
        if (generation != _aiPreviewGeneration) return;
        state = state.copyWith(aiPreviewProgress: progress.clamp(0.0, 1.0));
      },
    );

    if (generation != _aiPreviewGeneration) {
      if (file != null) {
        try {
          await file.delete();
        } catch (_) {}
      }
      return;
    }

    if (file != null) {
      if (kDebugMode) {
        final size = await file.length();
        debugPrint('VideoExportNotifier: AI preview export OK size=$size');
      }
      state = state.copyWith(
        aiPreviewExporting: false,
        aiPreviewProgress: 1,
        aiPreviewFile: file,
        clearAiPreviewError: true,
      );
    } else {
      final userMessage = nativeError != null
          ? VideoExportNative.mapExportError(nativeError)
          : 'AI preview export failed.';
      if (kDebugMode) {
        debugPrint(
          'VideoExportNotifier: AI preview export FAILED error=$nativeError',
        );
      }
      state = state.copyWith(
        aiPreviewExporting: false,
        aiPreviewError: userMessage,
      );
    }
  }

  /// Cleans up the AI preview file from disk (call after AI analysis upload).
  Future<void> cleanupAiPreviewFile() async {
    final file = state.aiPreviewFile;
    if (file != null) {
      try {
        if (file.existsSync()) await file.delete();
      } catch (_) {}
    }
    state = state.copyWith(clearAiPreviewFile: true);
  }

  void reset() {
    final exportSessionToken = state.exportSessionToken;
    final aiPreviewSessionToken = state.aiPreviewSessionToken;
    _exportGeneration++;
    _aiPreviewGeneration++;
    state = const VideoExportState(phase: VideoExportPhase.none);
    if (exportSessionToken != null) {
      unawaited(VideoExportService.cancelExport(exportSessionToken));
    }
    if (aiPreviewSessionToken != null) {
      unawaited(VideoExportService.cancelExport(aiPreviewSessionToken));
    }
  }
}

final videoExportProvider =
    NotifierProvider<VideoExportNotifier, VideoExportState>(
      VideoExportNotifier.new,
    );
