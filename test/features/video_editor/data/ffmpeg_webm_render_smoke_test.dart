import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_editor/data/ffmpeg_webm_fallback_encoder.dart';
import 'package:vihi/features/video_editor/data/native_export_config.dart';
import 'package:vihi/features/video_editor/data/video_export_native.dart';
import 'package:vihi/features/video_editor/domain/video_editor_composition.dart';
import 'package:vihi/features/video_editor/domain/video_segment.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp(
      'vihi-webm-render-smoke-test-',
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'renders a nonblank portrait WebM with audio and letterboxed landscape input',
    () async {
      if (!await _hasTool('ffmpeg') || !await _hasTool('ffprobe')) {
        markTestSkipped(
          'ffmpeg and ffprobe are required for render smoke test',
        );
        return;
      }

      final portrait = File('${tempDir.path}/portrait.mp4');
      final landscape = File('${tempDir.path}/landscape.mp4');
      final music = File('${tempDir.path}/music.m4a');
      final overlay = File('${tempDir.path}/overlay.png');
      final output = '${tempDir.path}/fallback-render.webm';

      await _createSyntheticVideo(portrait, size: '320x568', frequency: 440);
      await _createSyntheticVideo(landscape, size: '640x360', frequency: 660);
      await _createSyntheticAudio(music, frequency: 880);
      await _createOverlay(overlay);

      const profile = FfmpegWebmExportProfile(
        name: 'webm-render-smoke',
        width: 360,
        height: 640,
        frameRate: 12,
        videoBitrate: 360000,
        audioBitrate: 64000,
        maxBytes: 5 * 1024 * 1024,
      );

      final result =
          await FfmpegWebmCommandBuilder(
            inspectMedia: _syntheticInspection,
            tempDirectory: () async => tempDir,
          ).build(
            composition: VideoEditorComposition(
              segments: [
                VideoSegment(
                  id: 'portrait',
                  videoPath: portrait.path,
                  trimStart: const Duration(milliseconds: 250),
                  trimEnd: const Duration(milliseconds: 1250),
                  originalDuration: const Duration(seconds: 2),
                ),
                VideoSegment(
                  id: 'landscape',
                  videoPath: landscape.path,
                  trimStart: Duration.zero,
                  trimEnd: const Duration(milliseconds: 1500),
                  originalDuration: const Duration(seconds: 2),
                ),
              ],
              musicPath: music.path,
              filterId: 'warm',
              brightness: 0.05,
              contrast: 1.1,
            ),
            config: const NativeExportConfig.safe(),
            profile: profile,
            outputPath: output,
            overlayPngPath: overlay.path,
          );

      expect(result.error, isNull);
      await _runTool('ffmpeg', result.arguments);

      final metadata = await _probeJson(output);
      final streams = (metadata['streams'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      final video = streams.firstWhere(
        (stream) => stream['codec_type'] == 'video',
      );
      final audio = streams.firstWhere(
        (stream) => stream['codec_type'] == 'audio',
      );

      expect(video['codec_name'], 'vp8');
      expect(video['width'], profile.width);
      expect(video['height'], profile.height);
      expect(video['pix_fmt'], 'yuv420p');
      expect(audio['codec_name'], 'opus');

      final duration = double.parse(
        (metadata['format'] as Map<String, dynamic>)['duration'].toString(),
      );
      expect(duration, closeTo(2.5, 0.35));

      final frameCount = await _videoFrameCount(output);
      expect(frameCount, greaterThanOrEqualTo(20));

      final firstFrame = await _rawRgbFrame(
        output,
        width: profile.width,
        height: profile.height,
        atSeconds: 0.4,
      );
      expect(
        _averageRowLuma(
          firstFrame,
          width: profile.width,
          row: profile.height ~/ 2,
        ),
        greaterThan(20),
        reason: 'first rendered frame should contain visible pixels',
      );

      final landscapeFrame = await _rawRgbFrame(
        output,
        width: profile.width,
        height: profile.height,
        atSeconds: 1.45,
      );
      expect(
        _averageRowLuma(landscapeFrame, width: profile.width, row: 10),
        lessThan(15),
        reason: 'landscape input should be padded, not stretched full-height',
      );
      expect(
        _averageRowLuma(
          landscapeFrame,
          width: profile.width,
          row: profile.height ~/ 2,
        ),
        greaterThan(20),
        reason: 'center of the landscape clip should contain visible pixels',
      );
    },
    timeout: const Timeout(Duration(seconds: 45)),
  );
}

Future<bool> _hasTool(String tool) async {
  final result = await Process.run('which', [tool]);
  return result.exitCode == 0 && result.stdout.toString().trim().isNotEmpty;
}

Future<void> _createSyntheticVideo(
  File output, {
  required String size,
  required int frequency,
}) {
  return _runTool('ffmpeg', [
    '-y',
    '-f',
    'lavfi',
    '-i',
    'testsrc2=size=$size:rate=24:duration=2',
    '-f',
    'lavfi',
    '-i',
    'sine=frequency=$frequency:sample_rate=48000:duration=2',
    '-shortest',
    '-c:v',
    'mpeg4',
    '-q:v',
    '4',
    '-pix_fmt',
    'yuv420p',
    '-c:a',
    'aac',
    '-b:a',
    '96k',
    output.path,
  ]);
}

Future<void> _createSyntheticAudio(File output, {required int frequency}) {
  return _runTool('ffmpeg', [
    '-y',
    '-f',
    'lavfi',
    '-i',
    'sine=frequency=$frequency:sample_rate=48000:duration=3',
    '-c:a',
    'aac',
    '-b:a',
    '64k',
    output.path,
  ]);
}

Future<void> _createOverlay(File output) {
  return _runTool('ffmpeg', [
    '-y',
    '-f',
    'lavfi',
    '-i',
    'color=c=black:s=360x640:d=0.1',
    '-vf',
    'format=rgba,colorchannelmixer=aa=0',
    '-frames:v',
    '1',
    '-update',
    '1',
    output.path,
  ]);
}

Future<NativeMediaInspection?> _syntheticInspection(String path) async {
  final file = File(path);
  final stat = await file.stat();
  final lower = path.toLowerCase();
  final isVideo = lower.endsWith('.mp4');
  final isAudio = lower.endsWith('.m4a') || lower.endsWith('.aac');
  return NativeMediaInspection(
    path: path,
    fileExists: true,
    fileSizeBytes: stat.size,
    durationMs: isVideo ? 2000 : 3000,
    videoTrackCount: isVideo ? 1 : 0,
    audioTrackCount: isVideo || isAudio ? 1 : 0,
    audioDurationMs: isVideo ? 2000 : 3000,
  );
}

Future<Map<String, dynamic>> _probeJson(String path) async {
  final result = await _runTool('ffprobe', [
    '-v',
    'error',
    '-print_format',
    'json',
    '-show_streams',
    '-show_format',
    path,
  ]);
  return jsonDecode(result.stdout.toString()) as Map<String, dynamic>;
}

Future<int> _videoFrameCount(String path) async {
  final result = await _runTool('ffprobe', [
    '-v',
    'error',
    '-count_frames',
    '-select_streams',
    'v:0',
    '-show_entries',
    'stream=nb_read_frames',
    '-of',
    'default=nokey=1:noprint_wrappers=1',
    path,
  ]);
  return int.parse(result.stdout.toString().trim());
}

Future<List<int>> _rawRgbFrame(
  String path, {
  required int width,
  required int height,
  required double atSeconds,
}) async {
  final result = await _runTool('ffmpeg', [
    '-v',
    'error',
    '-ss',
    atSeconds.toStringAsFixed(3),
    '-i',
    path,
    '-frames:v',
    '1',
    '-f',
    'rawvideo',
    '-pix_fmt',
    'rgb24',
    'pipe:1',
  ], stdoutEncoding: null);
  final bytes = result.stdout as List<int>;
  expect(bytes.length, width * height * 3);
  return bytes;
}

double _averageRowLuma(List<int> rgb, {required int width, required int row}) {
  final start = row * width * 3;
  var total = 0.0;
  for (var x = 0; x < width; x++) {
    final offset = start + x * 3;
    total += (rgb[offset] + rgb[offset + 1] + rgb[offset + 2]) / 3.0;
  }
  return total / width;
}

Future<ProcessResult> _runTool(
  String executable,
  List<String> args, {
  Encoding? stdoutEncoding = utf8,
}) async {
  final result = await Process.run(
    executable,
    args,
    stdoutEncoding: stdoutEncoding,
    stderrEncoding: utf8,
  );
  if (result.exitCode != 0) {
    fail(
      '$executable ${args.join(' ')} failed with exit ${result.exitCode}\n'
      '${result.stderr}',
    );
  }
  return result;
}
