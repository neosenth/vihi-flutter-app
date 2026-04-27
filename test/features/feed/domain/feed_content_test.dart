import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/feed/domain/content_presentation_override.dart';
import 'package:vihi/features/interaction/presentation/content_interaction_overrides.dart';
import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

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

  test('mergePresentation updates caption and gig summary fields', () {
    const video = FeedContent(
      id: 'video-2',
      contentId: 'video-2',
      caption: 'Old caption',
      gigSummary: FeedGigSummary(
        gigId: 'gig-1',
        title: 'Old title',
        estimatedPrice: 900,
        currency: 'INR',
        gigType: 'regular',
        locationName: 'Old place',
        urgency: gigv1.GigUrgency.GIG_URGENCY_REGULAR,
      ),
    );
    const override = ContentPresentationOverride(
      caption: 'New caption',
      gigTitle: 'New title',
      estimatedPrice: 1500,
      currency: 'USD',
      gigType: 'hybrid',
      locationName: 'New place',
      urgency: gigv1.GigUrgency.GIG_URGENCY_URGENT,
    );

    final result = video.mergePresentation(override);

    expect(result.caption, 'New caption');
    expect(result.gigSummary?.title, 'New title');
    expect(result.gigSummary?.estimatedPrice, 1500);
    expect(result.gigSummary?.currency, 'USD');
    expect(result.gigSummary?.gigType, 'hybrid');
    expect(result.gigSummary?.locationName, 'New place');
    expect(result.gigSummary?.urgency, gigv1.GigUrgency.GIG_URGENCY_URGENT);
  });

  test('matchesPresentation returns true only for matching canonical data', () {
    const override = ContentPresentationOverride(
      caption: 'Updated caption',
      gigTitle: 'Updated title',
      estimatedPrice: 2000,
      currency: 'INR',
      gigType: 'onsite',
      locationName: 'Marathahalli',
      urgency: gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY,
    );
    const matchingVideo = FeedContent(
      id: 'video-3',
      contentId: 'video-3',
      caption: 'Updated caption',
      gigSummary: FeedGigSummary(
        gigId: 'gig-3',
        title: 'Updated title',
        estimatedPrice: 2000,
        currency: 'INR',
        gigType: 'onsite',
        locationName: 'Marathahalli',
        urgency: gigv1.GigUrgency.GIG_URGENCY_HIGH_PRIORITY,
      ),
    );
    const staleVideo = FeedContent(
      id: 'video-3',
      contentId: 'video-3',
      caption: 'Old caption',
      gigSummary: FeedGigSummary(
        gigId: 'gig-3',
        title: 'Old title',
        estimatedPrice: 900,
        currency: 'INR',
        gigType: 'onsite',
        locationName: 'Old place',
        urgency: gigv1.GigUrgency.GIG_URGENCY_REGULAR,
      ),
    );

    expect(matchingVideo.matchesPresentation(override), isTrue);
    expect(staleVideo.matchesPresentation(override), isFalse);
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
