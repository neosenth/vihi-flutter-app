import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;

import '../domain/video_editor_composition.dart';
import 'ffmpeg_webm_fallback_encoder.dart';
import 'native_export_config.dart';
import 'video_export_native.dart';

typedef NativeVideoExportRunner =
    Future<(File?, String?)> Function(
      VideoEditorComposition composition, {
      required NativeExportConfig config,
      String? overlayPngPath,
      String foregroundPhase,
      void Function(Object sessionId)? onSessionStarted,
      void Function(double progress)? onProgress,
    });

typedef WebmFallbackExportRunner =
    Future<(File?, String?)> Function(
      VideoEditorComposition composition, {
      required NativeExportConfig config,
      required FfmpegWebmExportProfile profile,
      String? overlayPngPath,
      String foregroundPhase,
      void Function(Object sessionId)? onSessionStarted,
      void Function(double progress)? onProgress,
    });

const bool _forceWebmExportFallback = bool.fromEnvironment(
  'VIHI_FORCE_WEBM_EXPORT_FALLBACK',
);

/// App-level video export entrypoint.
///
/// It prefers native Android/iOS export and uses LGPL FFmpeg WebM only as an
/// upload-only fallback when native export cannot complete on a device.
class VideoExportService {
  VideoExportService({
    NativeVideoExportRunner? nativeExport,
    WebmFallbackExportRunner? webmFallbackExport,
    bool enableInitialTempCleanup = true,
    bool? forceWebmFallback,
  }) : _nativeExport = nativeExport ?? VideoExportNative.exportWithConfig,
       _webmFallbackExport = webmFallbackExport,
       _enableInitialTempCleanup = enableInitialTempCleanup,
       _forceWebmFallback = forceWebmFallback ?? _forceWebmExportFallback;

  final NativeVideoExportRunner _nativeExport;
  final WebmFallbackExportRunner? _webmFallbackExport;
  final bool _enableInitialTempCleanup;
  final bool _forceWebmFallback;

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
    if (_enableInitialTempCleanup) {
      _ensureTempCleanup();
    }

    if (_forceWebmFallback) {
      return _exportWebmFallback(
        composition,
        config: config,
        overlayPngPath: overlayPngPath,
        foregroundPhase: foregroundPhase,
        onSessionStarted: onSessionStarted,
        onProgress: onProgress,
        nativeError: 'E_FORCE_WEBM_FALLBACK|forced by dart define',
      );
    }

    var (file, nativeError) = await _nativeExport(
      composition,
      config: config,
      overlayPngPath: overlayPngPath,
      foregroundPhase: foregroundPhase,
      onSessionStarted: onSessionStarted,
      onProgress: onProgress,
    );

    if (file != null) return (file, null);
    if (nativeError == null) {
      return _exportWebmFallback(
        composition,
        config: config,
        overlayPngPath: overlayPngPath,
        foregroundPhase: foregroundPhase,
        onSessionStarted: onSessionStarted,
        onProgress: onProgress,
        nativeError: null,
      );
    }

    if (!config.isUltraResolution ||
        !VideoExportNative.isRetriableError(nativeError)) {
      return _exportWebmFallback(
        composition,
        config: config,
        overlayPngPath: overlayPngPath,
        foregroundPhase: foregroundPhase,
        onSessionStarted: onSessionStarted,
        onProgress: onProgress,
        nativeError: nativeError,
      );
    }

    final fallbackConfigs = [
      const NativeExportConfig.balanced(),
      const NativeExportConfig.safe(),
    ];

    for (final fallback in fallbackConfigs) {
      final result = await _nativeExport(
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

    return _exportWebmFallback(
      composition,
      config: config,
      overlayPngPath: overlayPngPath,
      foregroundPhase: foregroundPhase,
      onSessionStarted: onSessionStarted,
      onProgress: onProgress,
      nativeError: nativeError,
    );
  }

  Future<(File?, String?)> _exportWebmFallback(
    VideoEditorComposition composition, {
    required NativeExportConfig config,
    required String? overlayPngPath,
    required String foregroundPhase,
    required void Function(Object sessionId)? onSessionStarted,
    required void Function(double progress)? onProgress,
    required String? nativeError,
  }) async {
    final fallback = _webmFallbackExport == null
        ? FfmpegWebmFallbackEncoder()
        : null;
    final profiles = foregroundPhase == 'ai_preview_export'
        ? const [FfmpegWebmExportProfile.aiPreview]
        : const [
            FfmpegWebmExportProfile.finalUpload,
            FfmpegWebmExportProfile.safeUpload,
          ];

    String? fallbackError;
    for (final profile in profiles) {
      final (file, error) = await (_webmFallbackExport ?? fallback!.export)(
        composition,
        config: config,
        profile: profile,
        overlayPngPath: overlayPngPath,
        foregroundPhase: foregroundPhase,
        onSessionStarted: onSessionStarted,
        onProgress: onProgress,
      );
      if (file != null) return (file, null);
      fallbackError = error;
      if (error == null || !error.startsWith('E_FFMPEG_SIZE|')) {
        break;
      }
    }

    return (null, fallbackError ?? nativeError ?? 'E_FFMPEG|fallback failed');
  }

  static Future<void> cancelExport(Object sessionId) =>
      FfmpegWebmFallbackEncoder.cancelToken(sessionId);
}
