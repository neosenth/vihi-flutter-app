import 'dart:io';
import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;

import '../domain/video_editor_composition.dart';
import 'video_export_native.dart';

/// Service that runs native (Android MediaCodec / iOS AVFoundation) export.
/// On Web, returns null. No FFmpeg.
class VideoExportService {
  static bool _didInitialTempCleanup = false;

  /// Exports [composition] to a video file using native APIs.
  /// [overlayPngPath] is the rasterized overlay (null if no layers).
  /// [onSessionStarted] is called with an opaque session token for cancellation.
  /// [onProgress] is called with 0..1 during encode.
  /// Returns (file, null) on success or (null, nativeError) on failure. Use [VideoExportNative.mapExportError] for UI.
  Future<(File?, String?)> export(
    VideoEditorComposition composition, {
    String? overlayPngPath,
    void Function(Object sessionId)? onSessionStarted,
    void Function(double progress)? onProgress,
  }) async {
    if (kIsWeb) return (null, null);
    if (!_didInitialTempCleanup) {
      _didInitialTempCleanup = true;
      unawaited(VideoExportNative.clearStaleExportTempFiles());
    }
    return VideoExportNative.export(
      composition,
      overlayPngPath: overlayPngPath,
      onSessionStarted: onSessionStarted,
      onProgress: onProgress,
    );
  }
}
