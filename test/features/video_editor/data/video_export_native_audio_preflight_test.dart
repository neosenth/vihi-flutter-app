import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_editor/data/native_export_config.dart';
import 'package:vihi/features/video_editor/data/video_export_native.dart';
import 'package:vihi/features/video_editor/domain/audio_track.dart';
import 'package:vihi/features/video_editor/domain/video_editor_composition.dart';
import 'package:vihi/features/video_editor/domain/video_segment.dart';

void main() {
  NativeMediaInspection media({
    required String path,
    int audioTrackCount = 0,
    int? audioDurationMs,
    int durationMs = 10000,
  }) {
    return NativeMediaInspection(
      path: path,
      fileExists: true,
      fileSizeBytes: 1024,
      durationMs: durationMs,
      videoTrackCount: path.endsWith('.mp4') || path.endsWith('.mov') ? 1 : 0,
      audioTrackCount: audioTrackCount,
      audioDurationMs: audioDurationMs,
    );
  }

  MediaInspectionLoader loader(Map<String, NativeMediaInspection> values) {
    return (path) async => values[path] ?? media(path: path);
  }

  VideoEditorComposition composition({
    String videoPath = '/clip.mp4',
    Duration trimStart = Duration.zero,
    Duration trimEnd = const Duration(seconds: 10),
    bool muteOriginal = false,
    bool muteMusic = false,
    bool muteVoiceover = false,
    String? musicPath,
    String? voiceoverPath,
    List<AudioTrack> audioTracks = const [],
  }) {
    return VideoEditorComposition(
      segments: [
        VideoSegment(
          id: 's1',
          videoPath: videoPath,
          trimStart: trimStart,
          trimEnd: trimEnd,
          originalDuration: const Duration(seconds: 10),
        ),
      ],
      muteOriginal: muteOriginal,
      muteMusic: muteMusic,
      muteVoiceover: muteVoiceover,
      musicPath: musicPath,
      voiceoverPath: voiceoverPath,
      audioTracks: audioTracks,
    );
  }

  group('export audio preservation detection', () {
    test('does not expect audio for naturally silent exports', () async {
      final expectAudio =
          await VideoExportNative.audioExpectedForExportForTesting(
            composition: composition(),
            config: const NativeExportConfig.aiPreview(),
            inspect: loader({'/clip.mp4': media(path: '/clip.mp4')}),
          );

      expect(expectAudio, isFalse);
    });

    test('does not expect audio when export config removes audio', () async {
      final expectAudio =
          await VideoExportNative.audioExpectedForExportForTesting(
            composition: composition(),
            config: const NativeExportConfig(removeAudio: true),
            inspect: loader({
              '/clip.mp4': media(path: '/clip.mp4', audioTrackCount: 1),
            }),
          );

      expect(expectAudio, isFalse);
    });

    test('expects audio when unmuted original audio overlaps trim', () async {
      final expectAudio =
          await VideoExportNative.audioExpectedForExportForTesting(
            composition: composition(
              trimStart: const Duration(seconds: 2),
              trimEnd: const Duration(seconds: 6),
            ),
            config: const NativeExportConfig.aiPreview(),
            inspect: loader({
              '/clip.mp4': media(
                path: '/clip.mp4',
                audioTrackCount: 1,
                audioDurationMs: 8000,
              ),
            }),
          );

      expect(expectAudio, isTrue);
    });

    test('does not expect original audio after audio range ends', () async {
      final expectAudio =
          await VideoExportNative.audioExpectedForExportForTesting(
            composition: composition(
              trimStart: const Duration(seconds: 5),
              trimEnd: const Duration(seconds: 8),
            ),
            config: const NativeExportConfig.aiPreview(),
            inspect: loader({
              '/clip.mp4': media(
                path: '/clip.mp4',
                audioTrackCount: 1,
                audioDurationMs: 4000,
              ),
            }),
          );

      expect(expectAudio, isFalse);
    });

    test(
      'expects audio when original is muted but voiceover has audio',
      () async {
        final expectAudio =
            await VideoExportNative.audioExpectedForExportForTesting(
              composition: composition(
                muteOriginal: true,
                voiceoverPath: '/voice.m4a',
              ),
              config: const NativeExportConfig.aiPreview(),
              inspect: loader({
                '/clip.mp4': media(path: '/clip.mp4'),
                '/voice.m4a': media(path: '/voice.m4a', audioTrackCount: 1),
              }),
            );

        expect(expectAudio, isTrue);
      },
    );

    test('ignores muted and inactive timeline audio tracks', () async {
      final expectAudio =
          await VideoExportNative.audioExpectedForExportForTesting(
            composition: composition(
              muteOriginal: true,
              audioTracks: const [
                AudioTrack(
                  id: 'muted',
                  path: '/muted.m4a',
                  endTime: Duration(seconds: 2),
                  muted: true,
                ),
                AudioTrack(
                  id: 'late',
                  path: '/late.m4a',
                  startTime: Duration(seconds: 11),
                  endTime: Duration(seconds: 12),
                ),
              ],
            ),
            config: const NativeExportConfig.aiPreview(),
            inspect: loader({
              '/muted.m4a': media(path: '/muted.m4a', audioTrackCount: 1),
              '/late.m4a': media(path: '/late.m4a', audioTrackCount: 1),
            }),
          );

      expect(expectAudio, isFalse);
    });

    test('expects audio when active timeline audio has audio', () async {
      final expectAudio =
          await VideoExportNative.audioExpectedForExportForTesting(
            composition: composition(
              muteOriginal: true,
              audioTracks: const [
                AudioTrack(
                  id: 'voice',
                  path: '/voice.m4a',
                  startTime: Duration(seconds: 1),
                  endTime: Duration(seconds: 4),
                ),
              ],
            ),
            config: const NativeExportConfig.aiPreview(),
            inspect: loader({
              '/voice.m4a': media(path: '/voice.m4a', audioTrackCount: 1),
            }),
          );

      expect(expectAudio, isTrue);
    });

    test('maps audio-dropped errors to an actionable message', () {
      expect(
        VideoExportNative.mapExportError('E_AUDIO_DROPPED|missing'),
        contains('preserved'),
      );
    });
  });
}
