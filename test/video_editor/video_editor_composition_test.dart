import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_editor/domain/video_editor_composition.dart';
import 'package:vihi/features/video_editor/domain/video_segment.dart';

void main() {
  group('VideoEditorComposition', () {
    test('default composition has no segments and zero duration', () {
      const c = VideoEditorComposition();
      expect(c.segments, isEmpty);
      expect(c.trimDuration, Duration.zero);
      expect(c.layers, isEmpty);
      expect(c.brightness, 0.0);
      expect(c.contrast, 0.0);
    });

    test('trimDuration is sum of segment durations', () {
      const c = VideoEditorComposition(
        segments: [
          VideoSegment(
            id: 's1',
            videoPath: '/a.mp4',
            trimStart: Duration(seconds: 2),
            trimEnd: Duration(seconds: 10),
          ),
        ],
      );
      expect(c.trimDuration, const Duration(seconds: 8));
    });

    test('trimDuration is zero when segment trimEnd <= trimStart', () {
      const c = VideoEditorComposition(
        segments: [
          VideoSegment(
            id: 's1',
            videoPath: '/a.mp4',
            trimStart: Duration(seconds: 10),
            trimEnd: Duration(seconds: 2),
          ),
        ],
      );
      expect(c.trimDuration, Duration.zero);
    });

    test('copyWith preserves unspecified fields', () {
      const c = VideoEditorComposition(
        segments: [
          VideoSegment(
            id: 's1',
            videoPath: '/path',
            trimStart: Duration(seconds: 1),
            trimEnd: Duration(seconds: 5),
          ),
        ],
        brightness: 0.2,
      );
      final c2 = c.copyWith(contrast: 1.5);
      expect(c2.segments, c.segments);
      expect(c2.brightness, c.brightness);
      expect(c2.contrast, 1.5);
    });

    test('copyWith clearSegments empties segments', () {
      const c = VideoEditorComposition(
        segments: [
          VideoSegment(
            id: 's1',
            videoPath: '/path',
            trimEnd: Duration(seconds: 3),
          ),
        ],
      );
      final c2 = c.copyWith(clearSegments: true);
      expect(c2.segments, isEmpty);
    });

    test('copyWith clearMusicPath sets musicPath to null', () {
      const c = VideoEditorComposition(musicPath: '/music');
      final c2 = c.copyWith(clearMusicPath: true);
      expect(c2.musicPath, isNull);
    });
  });
}
