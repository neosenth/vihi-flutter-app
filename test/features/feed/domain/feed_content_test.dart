import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/interaction/presentation/content_interaction_overrides.dart';
import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;

void main() {
  test(
    'caption track labels show native language names and canonical codes',
    () {
      const hindiTrack = VideoCaptionTrack(
        locale: 'hi-IN',
        url: 'https://cdn.example.com/hi-IN.vtt',
      );
      const englishSourceTrack = VideoCaptionTrack(
        locale: 'en-IN',
        url: 'https://cdn.example.com/en-IN.vtt',
        isSource: true,
      );

      expect(hindiTrack.label, 'हिन्दी (hi-IN)');
      expect(hindiTrack.detailLabel, 'Hindi');
      expect(englishSourceTrack.label, 'English (en-IN)');
      expect(englishSourceTrack.detailLabel, 'English • Original captions');
    },
  );

  test('mergeWith applies local view count overrides', () {
    const video = FeedContent(
      id: 'video-1',
      contentId: 'video-1',
      viewCount: 5,
      likeCount: 2,
    );

    const merged = ContentInteractionState(viewCount: 6);
    final result = video.mergeWith(merged);

    expect(result.viewCount, 6);
    expect(result.likeCount, 2);
  });

  test('pending translation falls back to source and requests refresh', () {
    const video = FeedContent(
      id: 'video-4',
      contentId: 'content-4',
      caption: 'Hello',
      sourceCaption: 'Hello',
      captionSourceLocale: 'en-IN',
      captionDisplayLocale: 'hi-IN',
      captionAvailability: localizationv1
          .TranslationAvailability
          .TRANSLATION_AVAILABILITY_PENDING,
    );

    expect(video.hasTranslatedContent, isFalse);
    expect(video.captionFor(showOriginal: false), 'Hello');
    expect(video.needsTextLocalizationRefresh('hi-IN'), isTrue);
    expect(video.needsTextLocalizationRefresh('en-IN'), isFalse);
  });

  test('ready translation enables original toggle without refresh', () {
    const video = FeedContent(
      id: 'video-5',
      contentId: 'content-5',
      caption: 'नमस्ते',
      sourceCaption: 'Hello',
      isCaptionTranslated: true,
      captionSourceLocale: 'en-IN',
      captionDisplayLocale: 'hi-IN',
      captionAvailability: localizationv1
          .TranslationAvailability
          .TRANSLATION_AVAILABILITY_TRANSLATED,
    );

    expect(video.hasTranslatedContent, isTrue);
    expect(video.captionFor(showOriginal: false), 'नमस्ते');
    expect(video.captionFor(showOriginal: true), 'Hello');
    expect(video.needsTextLocalizationRefresh('hi-IN'), isFalse);
  });
}
