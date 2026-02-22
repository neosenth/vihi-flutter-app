import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_editor/data/video_export_service.dart';
import 'package:vihi/features/video_editor/domain/video_editor_composition.dart';
import 'package:vihi/features/video_editor/domain/video_segment.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('VideoExportService', () {
    late VideoExportService service;

    setUp(() {
      service = VideoExportService();
    });

    test('export with no segments returns (null, null)', () async {
      const composition = VideoEditorComposition();
      final (file, nativeError) = await service.export(composition);
      expect(file, isNull);
      expect(nativeError, isNull);
    });

    test('export with empty segment videoPath returns (null, null)', () async {
      const composition = VideoEditorComposition(
        segments: [
          VideoSegment(id: 's1', videoPath: '', trimEnd: Duration(seconds: 10)),
        ],
      );
      final (file, nativeError) = await service.export(composition);
      expect(file, isNull);
      expect(nativeError, isNull);
    });

    test(
      'export with non-existent video path returns null file',
      () async {
        const composition = VideoEditorComposition(
          segments: [
            VideoSegment(
              id: 's1',
              videoPath: '/nonexistent/video.mp4',
              trimEnd: Duration(seconds: 10),
            ),
          ],
        );
        final (file, nativeError) = await service.export(composition);
        expect(file, isNull);
      },
      skip: 'Requires platform channels (path_provider) in unit test',
    );

    test('export with zero trim duration returns (null, null)', () async {
      const composition = VideoEditorComposition(
        segments: [
          VideoSegment(
            id: 's1',
            videoPath: '/some/path.mp4',
            trimStart: Duration(seconds: 5),
            trimEnd: Duration(seconds: 5),
          ),
        ],
      );
      final (file, nativeError) = await service.export(composition);
      expect(file, isNull);
      expect(nativeError, isNull);
    });

    test(
      'export accepts optional overlayPngPath without throwing',
      () async {
        const composition = VideoEditorComposition(
          segments: [
            VideoSegment(
              id: 's1',
              videoPath: '/nonexistent.mp4',
              trimEnd: Duration(seconds: 10),
            ),
          ],
        );
        final (file, nativeError) = await service.export(
          composition,
          overlayPngPath: '/tmp/overlay.png',
        );
        expect(file, isNull);
      },
      skip: 'Requires platform channels (path_provider) in unit test',
    );
  });
}
