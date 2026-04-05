import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_editor/domain/video_duration_limit.dart';
import 'package:vihi/features/video_editor/domain/video_editor_composition.dart';
import 'package:vihi/features/video_editor/domain/video_segment.dart';

void main() {
  group('VideoDurationLimit', () {
    test('allows duration just below the cap', () {
      final limit = VideoDurationLimit.fromDuration(
        const Duration(milliseconds: 59999),
        maxDuration: const Duration(seconds: 60),
      );

      expect(limit.isWithinLimit, isTrue);
      expect(limit.isOverLimit, isFalse);
      expect(limit.remainingDuration, const Duration(milliseconds: 1));
      expect(limit.overflowDuration, Duration.zero);
    });

    test('allows duration exactly at the cap', () {
      final limit = VideoDurationLimit.fromDuration(
        const Duration(seconds: 60),
        maxDuration: const Duration(seconds: 60),
      );

      expect(limit.isWithinLimit, isTrue);
      expect(limit.isOverLimit, isFalse);
      expect(limit.remainingDuration, Duration.zero);
      expect(limit.overflowDuration, Duration.zero);
    });

    test('blocks duration above the cap', () {
      final limit = VideoDurationLimit.fromDuration(
        const Duration(milliseconds: 60001),
        maxDuration: const Duration(seconds: 60),
      );

      expect(limit.isWithinLimit, isFalse);
      expect(limit.isOverLimit, isTrue);
      expect(limit.remainingDuration, Duration.zero);
      expect(limit.overflowDuration, const Duration(milliseconds: 1));
    });

    test('uses combined composition duration across clips', () {
      final composition = VideoEditorComposition(
        segments: const [
          VideoSegment(
            id: 'clip_1',
            videoPath: '/tmp/clip_1.mp4',
            trimStart: Duration.zero,
            trimEnd: Duration(seconds: 20),
            originalDuration: Duration(seconds: 20),
          ),
          VideoSegment(
            id: 'clip_2',
            videoPath: '/tmp/clip_2.mp4',
            trimStart: Duration.zero,
            trimEnd: Duration(seconds: 25),
            originalDuration: Duration(seconds: 25),
          ),
          VideoSegment(
            id: 'clip_3',
            videoPath: '/tmp/clip_3.mp4',
            trimStart: Duration.zero,
            trimEnd: Duration(seconds: 20),
            originalDuration: Duration(seconds: 20),
          ),
        ],
      );

      final limit = VideoDurationLimit.fromComposition(
        composition,
        maxDuration: const Duration(seconds: 60),
      );

      expect(composition.totalDuration, const Duration(seconds: 65));
      expect(limit.isOverLimit, isTrue);
      expect(limit.overflowDuration, const Duration(seconds: 5));
    });
  });
}
