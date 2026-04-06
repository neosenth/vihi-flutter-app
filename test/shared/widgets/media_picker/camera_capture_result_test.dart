import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vihi/shared/widgets/media_picker/camera_capture_result.dart';

void main() {
  group('CameraCaptureResult.tryParsePreviewResult', () {
    test('parses preview map payloads', () {
      final file = XFile('/tmp/captured.mp4');

      final result = CameraCaptureResult.tryParsePreviewResult({
        'files': [file],
        'captions': ['hello'],
        'videoThumbnails': {0: '/tmp/thumb.jpg'},
      });

      expect(result, isNotNull);
      expect(result!.files, hasLength(1));
      expect(result.files.single.path, file.path);
      expect(result.captions, ['hello']);
      expect(result.videoThumbnails, {0: '/tmp/thumb.jpg'});
    });

    test('parses raw file lists', () {
      final files = [XFile('/tmp/one.jpg'), XFile('/tmp/two.mp4')];

      final result = CameraCaptureResult.tryParsePreviewResult(files);

      expect(result, isNotNull);
      expect(result!.files.map((file) => file.path), [
        '/tmp/one.jpg',
        '/tmp/two.mp4',
      ]);
      expect(result.captions, isNull);
      expect(result.videoThumbnails, isNull);
    });

    test('returns null for unsupported payloads', () {
      expect(CameraCaptureResult.tryParsePreviewResult('oops'), isNull);
    });
  });
}
