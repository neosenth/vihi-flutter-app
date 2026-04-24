import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/video_player/core/feed_content_snapshot_codec.dart';
import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;

void main() {
  test('snapshot codec round-trips distance and gig summary', () {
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
      gigSummary: FeedGigSummary(
        gigId: 'gig-1',
        title: 'काम',
        sourceTitle: 'Work',
        isTitleTranslated: true,
        titleSourceLocale: 'en-IN',
        titleDisplayLocale: 'hi-IN',
        titleAvailability: localizationv1
            .TranslationAvailability
            .TRANSLATION_AVAILABILITY_TRANSLATED,
        gigType: 'onsite',
        locationName: 'Dwarka',
      ),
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
    expect(decoded.gigSummary, isNotNull);
    expect(decoded.gigSummary!.title, 'काम');
    expect(decoded.gigSummary!.sourceTitle, 'Work');
    expect(decoded.gigSummary!.isTitleTranslated, isTrue);
    expect(decoded.gigSummary!.titleSourceLocale, 'en-IN');
    expect(decoded.gigSummary!.titleDisplayLocale, 'hi-IN');
    expect(
      decoded.gigSummary!.titleAvailability,
      localizationv1
          .TranslationAvailability
          .TRANSLATION_AVAILABILITY_TRANSLATED,
    );
    expect(decoded.gigSummary!.gigType, 'onsite');
    expect(decoded.gigSummary!.locationName, 'Dwarka');
  });
}
