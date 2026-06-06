import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_editor/data/ffmpeg_webm_fallback_encoder.dart';
import 'package:vihi/features/video_editor/data/native_export_config.dart';
import 'package:vihi/features/video_editor/data/video_export_service.dart';
import 'package:vihi/features/video_editor/domain/video_editor_composition.dart';
import 'package:vihi/features/video_editor/domain/video_segment.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp(
      'vihi-export-service-fallback-test-',
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<File> writeTempFile(String name) async {
    final file = File('${tempDir.path}/$name');
    await file.writeAsBytes([1, 2, 3, 4]);
    return file;
  }

  VideoEditorComposition compositionFor(File clip) {
    return VideoEditorComposition(
      segments: [
        VideoSegment(
          id: 's1',
          videoPath: clip.path,
          trimEnd: const Duration(seconds: 2),
          originalDuration: const Duration(seconds: 2),
        ),
      ],
    );
  }

  test(
    'keeps native export first and uses WebM fallback after failure',
    () async {
      final clip = await writeTempFile('clip.mp4');
      final output = await writeTempFile('fallback.webm');
      final nativeProfiles = <String?>[];
      final fallbackProfiles = <String>[];

      final service = VideoExportService(
        enableInitialTempCleanup: false,
        nativeExport:
            (
              VideoEditorComposition composition, {
              required NativeExportConfig config,
              String? overlayPngPath,
              String foregroundPhase = 'exporting',
              void Function(Object sessionId)? onSessionStarted,
              void Function(double progress)? onProgress,
            }) async {
              nativeProfiles.add(config.legacyProfileName);
              return (null, 'E_CODEC|native encoder failed');
            },
        webmFallbackExport:
            (
              VideoEditorComposition composition, {
              required NativeExportConfig config,
              required FfmpegWebmExportProfile profile,
              String? overlayPngPath,
              String foregroundPhase = 'exporting',
              void Function(Object sessionId)? onSessionStarted,
              void Function(double progress)? onProgress,
            }) async {
              fallbackProfiles.add(profile.name);
              return (output, null);
            },
      );

      final (file, error) = await service.exportWithConfig(
        compositionFor(clip),
        config: const NativeExportConfig.safe(),
      );

      expect(error, isNull);
      expect(file?.path, output.path);
      expect(nativeProfiles, ['safe']);
      expect(fallbackProfiles, [FfmpegWebmExportProfile.finalUpload.name]);
    },
  );

  test('tries native ultra, balanced, and safe before WebM fallback', () async {
    final clip = await writeTempFile('clip.mp4');
    final output = await writeTempFile('fallback-safe.webm');
    final nativeProfiles = <String?>[];
    final fallbackProfiles = <String>[];

    final service = VideoExportService(
      enableInitialTempCleanup: false,
      nativeExport:
          (
            VideoEditorComposition composition, {
            required NativeExportConfig config,
            String? overlayPngPath,
            String foregroundPhase = 'exporting',
            void Function(Object sessionId)? onSessionStarted,
            void Function(double progress)? onProgress,
          }) async {
            nativeProfiles.add(config.legacyProfileName);
            return (null, 'E_CODEC|native encoder failed');
          },
      webmFallbackExport:
          (
            VideoEditorComposition composition, {
            required NativeExportConfig config,
            required FfmpegWebmExportProfile profile,
            String? overlayPngPath,
            String foregroundPhase = 'exporting',
            void Function(Object sessionId)? onSessionStarted,
            void Function(double progress)? onProgress,
          }) async {
            fallbackProfiles.add(profile.name);
            if (profile == FfmpegWebmExportProfile.finalUpload) {
              return (null, 'E_FFMPEG_SIZE|too large');
            }
            return (output, null);
          },
    );

    final (file, error) = await service.exportWithConfig(
      compositionFor(clip),
      config: const NativeExportConfig.ultra(),
    );

    expect(error, isNull);
    expect(file?.path, output.path);
    expect(nativeProfiles, ['ultra', 'balanced', 'safe']);
    expect(fallbackProfiles, [
      FfmpegWebmExportProfile.finalUpload.name,
      FfmpegWebmExportProfile.safeUpload.name,
    ]);
  });

  test('uses only the AI preview profile for AI preview fallback', () async {
    final clip = await writeTempFile('clip.mp4');
    final output = await writeTempFile('preview.webm');
    final fallbackProfiles = <String>[];

    final service = VideoExportService(
      enableInitialTempCleanup: false,
      nativeExport:
          (
            VideoEditorComposition composition, {
            required NativeExportConfig config,
            String? overlayPngPath,
            String foregroundPhase = 'exporting',
            void Function(Object sessionId)? onSessionStarted,
            void Function(double progress)? onProgress,
          }) async => (null, 'E_CODEC|native encoder failed'),
      webmFallbackExport:
          (
            VideoEditorComposition composition, {
            required NativeExportConfig config,
            required FfmpegWebmExportProfile profile,
            String? overlayPngPath,
            String foregroundPhase = 'exporting',
            void Function(Object sessionId)? onSessionStarted,
            void Function(double progress)? onProgress,
          }) async {
            fallbackProfiles.add(profile.name);
            return (output, null);
          },
    );

    final (file, error) = await service.exportWithConfig(
      compositionFor(clip),
      config: const NativeExportConfig.aiPreview(),
      foregroundPhase: 'ai_preview_export',
    );

    expect(error, isNull);
    expect(file?.path, output.path);
    expect(fallbackProfiles, [FfmpegWebmExportProfile.aiPreview.name]);
  });

  test('can force WebM fallback for device QA without native export', () async {
    final clip = await writeTempFile('clip.mp4');
    final output = await writeTempFile('forced.webm');
    var nativeCallCount = 0;
    final fallbackProfiles = <String>[];

    final service = VideoExportService(
      enableInitialTempCleanup: false,
      forceWebmFallback: true,
      nativeExport:
          (
            VideoEditorComposition composition, {
            required NativeExportConfig config,
            String? overlayPngPath,
            String foregroundPhase = 'exporting',
            void Function(Object sessionId)? onSessionStarted,
            void Function(double progress)? onProgress,
          }) async {
            nativeCallCount++;
            return (null, 'native should not run');
          },
      webmFallbackExport:
          (
            VideoEditorComposition composition, {
            required NativeExportConfig config,
            required FfmpegWebmExportProfile profile,
            String? overlayPngPath,
            String foregroundPhase = 'exporting',
            void Function(Object sessionId)? onSessionStarted,
            void Function(double progress)? onProgress,
          }) async {
            fallbackProfiles.add(profile.name);
            return (output, null);
          },
    );

    final (file, error) = await service.exportWithConfig(
      compositionFor(clip),
      config: const NativeExportConfig.safe(),
    );

    expect(error, isNull);
    expect(file?.path, output.path);
    expect(nativeCallCount, 0);
    expect(fallbackProfiles, [FfmpegWebmExportProfile.finalUpload.name]);
  });
}
