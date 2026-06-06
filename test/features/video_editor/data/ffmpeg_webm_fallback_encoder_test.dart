import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_editor/data/ffmpeg_webm_fallback_encoder.dart';
import 'package:vihi/features/video_editor/data/native_export_config.dart';
import 'package:vihi/features/video_editor/data/video_export_native.dart';
import 'package:vihi/features/video_editor/domain/audio_track.dart';
import 'package:vihi/features/video_editor/domain/video_editor_composition.dart';
import 'package:vihi/features/video_editor/domain/video_segment.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('vihi-webm-fallback-test-');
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

  NativeMediaInspection mediaFor(String path) {
    final lower = path.toLowerCase();
    final isVideo =
        lower.endsWith('.mp4') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.m4v') ||
        lower.endsWith('.webm');
    final isAudio =
        lower.endsWith('.m4a') ||
        lower.endsWith('.aac') ||
        lower.endsWith('.opus') ||
        lower.endsWith('.mp3');
    return NativeMediaInspection(
      path: path,
      fileExists: true,
      fileSizeBytes: 4,
      durationMs: 10000,
      videoTrackCount: isVideo ? 1 : 0,
      audioTrackCount: isVideo || isAudio ? 1 : 0,
      audioDurationMs: 10000,
    );
  }

  FfmpegWebmCommandBuilder builder() {
    return FfmpegWebmCommandBuilder(
      inspectMedia: (path) async => mediaFor(path),
      tempDirectory: () async => tempDir,
    );
  }

  test('builds VP8 Opus WebM command for edited composition', () async {
    final clip = await writeTempFile('clip one.mp4');
    final music = await writeTempFile('music.m4a');
    final overlay = await writeTempFile('overlay.png');
    final output = '${tempDir.path}/out.webm';

    final result = await builder().build(
      composition: VideoEditorComposition(
        segments: [
          VideoSegment(
            id: 's1',
            videoPath: clip.path,
            trimStart: const Duration(seconds: 1),
            trimEnd: const Duration(seconds: 6),
            originalDuration: const Duration(seconds: 10),
          ),
        ],
        musicPath: music.path,
        filterId: 'vivid',
        brightness: 0.2,
        contrast: 1.2,
      ),
      config: const NativeExportConfig.ultra(),
      profile: FfmpegWebmExportProfile.finalUpload,
      outputPath: output,
      overlayPngPath: overlay.path,
    );

    expect(result.error, isNull);
    expect(
      result.arguments,
      containsAll(['-c:v', 'libvpx', '-c:a', 'libopus']),
    );
    expect(result.arguments, containsAll(['-b:v', '2500000', '-b:a', '96000']));
    expect(result.arguments, contains(clip.path));
    expect(result.arguments, contains(music.path));
    expect(result.arguments, contains(overlay.path));
    expect(result.arguments.last, output);
    expect(
      result.filterComplex,
      contains('scale=720:1280:force_original_aspect_ratio=decrease'),
    );
    expect(
      result.filterComplex,
      contains('pad=720:1280:(ow-iw)/2:(oh-ih)/2:color=black'),
    );
    expect(result.filterComplex, contains('setsar=1'));
    expect(result.filterComplex, contains('overlay=0:0'));
    expect(
      result.filterComplex.indexOf('pad=720:1280'),
      lessThan(result.filterComplex.indexOf('overlay=0:0')),
    );
    expect(result.filterComplex, contains('eq=saturation=1.2'));
    expect(result.filterComplex, contains('amix=inputs=2'));
  });

  test(
    'concatenates multiple clips and mutes original audio when requested',
    () async {
      final first = await writeTempFile('first.mp4');
      final second = await writeTempFile('second.mp4');
      final voice = await writeTempFile('voice.m4a');

      final result = await builder().build(
        composition: VideoEditorComposition(
          segments: [
            VideoSegment(
              id: 's1',
              videoPath: first.path,
              trimEnd: const Duration(seconds: 2),
            ),
            VideoSegment(
              id: 's2',
              videoPath: second.path,
              trimStart: const Duration(seconds: 1),
              trimEnd: const Duration(seconds: 4),
            ),
          ],
          muteOriginal: true,
          audioTracks: [
            AudioTrack(
              id: 'voice',
              path: voice.path,
              startTime: const Duration(seconds: 1),
              endTime: const Duration(seconds: 3),
              type: AudioTrackType.voiceover,
            ),
          ],
        ),
        config: const NativeExportConfig.safe(),
        profile: FfmpegWebmExportProfile.safeUpload,
        outputPath: '${tempDir.path}/safe.webm',
      );

      expect(result.error, isNull);
      expect(result.filterComplex, contains('concat=n=2:v=1:a=0'));
      expect(
        result.filterComplex,
        isNot(contains('concat=n=2:v=0:a=1[aorig]')),
      );
      expect(result.filterComplex, contains('adelay=1000|1000'));
      expect(result.arguments, containsAll(['-c:a', 'libopus']));
    },
  );

  test('strips audio when config removes audio', () async {
    final clip = await writeTempFile('clip.mp4');

    final result = await builder().build(
      composition: VideoEditorComposition(
        segments: [
          VideoSegment(
            id: 's1',
            videoPath: clip.path,
            trimEnd: const Duration(seconds: 3),
          ),
        ],
      ),
      config: const NativeExportConfig(removeAudio: true),
      profile: FfmpegWebmExportProfile.aiPreview,
      outputPath: '${tempDir.path}/preview.webm',
    );

    expect(result.error, isNull);
    expect(result.arguments, contains('-an'));
    expect(result.arguments, isNot(contains('libopus')));
  });

  test(
    'rejects non-temp output paths and unsupported input extensions',
    () async {
      final clip = await writeTempFile('clip.txt');

      final result = await builder().build(
        composition: VideoEditorComposition(
          segments: [
            VideoSegment(
              id: 's1',
              videoPath: clip.path,
              trimEnd: const Duration(seconds: 3),
            ),
          ],
        ),
        config: const NativeExportConfig.safe(),
        profile: FfmpegWebmExportProfile.safeUpload,
        outputPath: '${tempDir.path}/bad.mp4',
      );

      expect(result.error, startsWith('E_PATH'));
    },
  );
}
