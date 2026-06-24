import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/video_player/core/feed_content_snapshot_codec.dart';
import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;

void main() {
  test('snapshot codec round-trips caption translation and distance', () {
    const video = FeedContent(
      id: 'video-1',
      contentId: 'content-1',
      caption: 'नमस्ते',
      sourceCaption: 'Hello',
      isCaptionTranslated: true,
      captionSourceLocale: 'en-IN',
      captionDisplayLocale: 'hi-IN',
      captionAvailability: localizationv1
          .TranslationAvailability
          .TRANSLATION_AVAILABILITY_TRANSLATED,
      distanceKm: 4.2,
    );

    final snapshot = encodeFeedContentSnapshot(video);
    final decoded = decodeFeedContentSnapshot(snapshot);

    expect(decoded.id, 'video-1');
    expect(decoded.contentId, 'content-1');
    expect(decoded.caption, 'नमस्ते');
    expect(decoded.sourceCaption, 'Hello');
    expect(decoded.isCaptionTranslated, isTrue);
    expect(decoded.captionSourceLocale, 'en-IN');
    expect(decoded.captionDisplayLocale, 'hi-IN');
    expect(
      decoded.captionAvailability,
      localizationv1
          .TranslationAvailability
          .TRANSLATION_AVAILABILITY_TRANSLATED,
    );
    expect(decoded.distanceKm, 4.2);
  });
}
