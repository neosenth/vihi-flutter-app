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
  Future<(File?, String?)> exportWithConfig(
    VideoEditorComposition composition, {
    required NativeExportConfig config,
    String? overlayPngPath,
    void Function(Object sessionId)? onSessionStarted,
    void Function(double progress)? onProgress,
  }) async {
    if (kIsWeb) return (null, null);
    _ensureTempCleanup();
    return VideoExportNative.exportWithConfig(
      composition,
      config: config,
      overlayPngPath: overlayPngPath,
      onSessionStarted: onSessionStarted,
      onProgress: onProgress,
    );
  }
}
