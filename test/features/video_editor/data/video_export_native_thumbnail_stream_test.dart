import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_editor/data/video_export_native.dart';

void main() {
  test('NativeThumbnailExtractionEvent parses thumbnail stream payloads', () {
    final event = NativeThumbnailExtractionEvent.fromEvent({
      'type': 'thumbnail',
      'requestId': 'req-1',
      'index': 3,
      'path': '/tmp/thumb.jpg',
      'outputPath': '/tmp/thumb.jpg',
    });

    expect(event, isNotNull);
    expect(event!.requestId, 'req-1');
    expect(event.index, 3);
    expect(event.path, '/tmp/thumb.jpg');
    expect(event.outputPath, '/tmp/thumb.jpg');
    expect(event.done, isFalse);
  });

  test('NativeThumbnailExtractionEvent ignores unrelated native events', () {
    expect(
      NativeThumbnailExtractionEvent.fromEvent({
        'type': 'telemetry',
        'requestId': 'req-1',
      }),
      isNull,
    );
    expect(
      NativeThumbnailExtractionEvent.fromEvent({
        'type': 'thumbnail',
        'path': '/tmp/thumb.jpg',
      }),
      isNull,
    );
  });
}
