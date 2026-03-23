import 'dart:io';
import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;

import '../domain/video_editor_composition.dart';
import 'native_export_config.dart';
import 'video_export_native.dart';

/// Service that runs native (Android MediaCodec / iOS AVFoundation) export.
/// On Web, returns null. No FFmpeg.
class VideoExportService {
  static bool _didInitialTempCleanup = false;

  static void _ensureTempCleanup() {
    if (!_didInitialTempCleanup) {
      _didInitialTempCleanup = true;
      unawaited(VideoExportNative.clearStaleExportTempFiles());
    }
  }

  /// Exports [composition] using an explicit [NativeExportConfig] for full
  /// control over resolution, bitrate, fps, speed, and audio stripping.
  ///
  /// When [config] is ultra resolution (1080p+) and export fails with a
  /// retriable error, automatically retries with balanced (720p) then safe
  /// (540p). Native code always honors the requested config and never renders
  /// at a different resolution than requested.
  Future<(File?, String?)> exportWithConfig(
    VideoEditorComposition composition, {
    required NativeExportConfig config,
    String? overlayPngPath,
    String foregroundPhase = 'exporting',
    void Function(Object sessionId)? onSessionStarted,
    void Function(double progress)? onProgress,
  }) async {
    if (kIsWeb) return (null, null);
    _ensureTempCleanup();

    var (file, nativeError) = await VideoExportNative.exportWithConfig(
      composition,
      config: config,
      overlayPngPath: overlayPngPath,
      foregroundPhase: foregroundPhase,
      onSessionStarted: onSessionStarted,
      onProgress: onProgress,
    );

    if (file != null) return (file, null);
    if (nativeError == null) return (null, null);

    if (!config.isUltraResolution ||
        !VideoExportNative.isRetriableError(nativeError)) {
      return (null, nativeError);
    }

    final fallbackConfigs = [
      const NativeExportConfig.balanced(),
      const NativeExportConfig.safe(),
    ];

    for (final fallback in fallbackConfigs) {
      final result = await VideoExportNative.exportWithConfig(
        composition,
        config: fallback,
        overlayPngPath: overlayPngPath,
        foregroundPhase: foregroundPhase,
        onSessionStarted: onSessionStarted,
        onProgress: onProgress,
      );
      if (result.$1 != null) return result;
      nativeError = result.$2;
      if (nativeError == null ||
          !VideoExportNative.isRetriableError(nativeError)) {
        break;
      }
    }

    return (null, nativeError);
  }
}
