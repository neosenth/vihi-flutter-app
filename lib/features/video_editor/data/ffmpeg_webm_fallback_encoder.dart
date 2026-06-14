import 'dart:io';

import '../domain/video_editor_composition.dart';
import 'native_export_config.dart';
import 'video_export_native.dart';

/// WebM/FFmpeg fallback — DISABLED.
///
/// `ffmpeg_kit_flutter_new_full` was removed: its native `libffmpegkit_abidetect.so`
/// fails `JNI_OnLoad` during plugin registration on newer Android (API 35/36),
/// crashing the app at launch (SIGSEGV) before any UI renders. The FFmpeg WebM
/// path was only ever an upload-only *fallback* for the rare case the native
/// MediaCodec exporter (`VideoExportPlugin`) couldn't complete.
///
/// This file keeps the original public surface so [VideoExportService] is
/// unchanged, but the encoder now returns a clean failure instead of running
/// FFmpeg. Native export remains the sole, primary export path.
class FfmpegWebmExportProfile {
  final String name;
  final int width;
  final int height;
  final int frameRate;
  final int videoBitrate;
  final int audioBitrate;
  final int? maxBytes;

  const FfmpegWebmExportProfile({
    required this.name,
    required this.width,
    required this.height,
    required this.frameRate,
    required this.videoBitrate,
    required this.audioBitrate,
    this.maxBytes,
  });

  static const FfmpegWebmExportProfile finalUpload = FfmpegWebmExportProfile(
    name: 'webm-final-720p',
    width: 720,
    height: 1280,
    frameRate: 30,
    videoBitrate: 2500000,
    audioBitrate: 96000,
    maxBytes: 26 * 1024 * 1024,
  );

  static const FfmpegWebmExportProfile safeUpload = FfmpegWebmExportProfile(
    name: 'webm-safe-540p',
    width: 540,
    height: 960,
    frameRate: 24,
    videoBitrate: 1500000,
    audioBitrate: 80000,
    maxBytes: 18 * 1024 * 1024,
  );

  static const FfmpegWebmExportProfile aiPreview = FfmpegWebmExportProfile(
    name: 'webm-ai-preview',
    width: 480,
    height: 854,
    frameRate: 1,
    videoBitrate: 220000,
    audioBitrate: 48000,
    maxBytes: 20 * 1024 * 1024,
  );
}

/// Stub for the removed FFmpeg WebM fallback. `export` is a no-op that reports a
/// clean failure so the caller surfaces the underlying native export error.
class FfmpegWebmFallbackEncoder {
  FfmpegWebmFallbackEncoder();

  Future<(File?, String?)> export(
    VideoEditorComposition composition, {
    required NativeExportConfig config,
    required FfmpegWebmExportProfile profile,
    String? overlayPngPath,
    String foregroundPhase = 'exporting',
    void Function(Object sessionId)? onSessionStarted,
    void Function(double progress)? onProgress,
  }) async {
    // FFmpeg removed — no WebM fallback. Native MediaCodec export is the only
    // path; signal a clean error so the caller returns the native failure.
    return (null, 'E_WEBM_FALLBACK_DISABLED|ffmpeg removed');
  }

  /// Cancellation still flows through to native export sessions.
  static Future<void> cancelToken(Object token) async {
    await VideoExportNative.cancelExport(token);
  }
}
