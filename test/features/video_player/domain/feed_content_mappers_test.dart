import 'package:flutter_test/flutter_test.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi/features/video_player/domain/feed_content_mappers.dart';
import 'package:vihi_api/common/v1/localization.pb.dart' as localizationv1;
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

void main() {
  test(
    'feedProtoToDomain keeps unresolved videos eligible for playback hydration',
    () {
      final proto = feedv1.FeedItem(
        contentId: 'content-1',
        heroMediaAssetId: 'video-1',
        creatorId: 'creator-1',
        body: localizationv1.LocalizedText(
          sourceLocale: 'en',
          displayLocale: 'en',
          sourceText: 'Caption present',
          displayText: 'Caption present',
          availability: localizationv1
              .TranslationAvailability
              .TRANSLATION_AVAILABILITY_SOURCE,
        ),
        thumbnailUrl: 'https://cdn.example.com/thumb.jpg',
        viewCount: Int64(17),
      );

      final video = feedProtoToDomain(proto);

      expect(video.id, 'content-1');
      expect(video.contentId, 'content-1');
      expect(video.heroMediaAssetId, 'video-1');
      expect(video.viewCount, 17);
      expect(video.hlsUrl, isNull);
      expect(video.playbackUrlSource, isNull);
      expect(video.thumbnailUrl, isNotNull);
      expect(video.isResolved, isFalse);
      expect(video.captionSourceLocale, 'en-IN');
      expect(video.captionDisplayLocale, 'en-IN');
      expect(
        video.captionAvailability,
        localizationv1.TranslationAvailability.TRANSLATION_AVAILABILITY_SOURCE,
      );
    },
  );

  test('feedProtoToDomain tags inline HLS URLs as primary playback', () {
    final proto = feedv1.FeedItem(
      contentId: 'content-inline',
      heroMediaAssetId: 'video-inline',
      creatorId: 'creator-inline',
      hlsUrl: 'https://media.vihi.neosenth.com/video/master.m3u8',
    );

    final video = feedProtoToDomain(proto);

    expect(video.id, 'content-inline');
    expect(video.heroMediaAssetId, 'video-inline');
    expect(video.hlsUrl, isNotNull);
    expect(video.playbackUrlSource, 'inline_hls');
    expect(video.isResolved, isTrue);
  });

  test('feedProtoToDomain preserves pending localized text metadata', () {
    final proto = feedv1.FeedItem(
      contentId: 'content-pending',
      heroMediaAssetId: 'video-pending',
      body: localizationv1.LocalizedText(
        sourceLocale: 'en',
        displayLocale: 'hi',
        sourceText: 'Original',
        displayText: 'Original',
        isTranslated: false,
        availability: localizationv1
            .TranslationAvailability
            .TRANSLATION_AVAILABILITY_PENDING,
      ),
    );

    final video = feedProtoToDomain(proto);

    expect(video.caption, 'Original');
    expect(video.sourceCaption, 'Original');
    expect(video.isCaptionTranslated, isFalse);
    expect(video.captionSourceLocale, 'en-IN');
    expect(video.captionDisplayLocale, 'hi-IN');
    expect(
      video.captionAvailability,
      localizationv1.TranslationAvailability.TRANSLATION_AVAILABILITY_PENDING,
    );
    expect(video.needsTextLocalizationRefresh('hi-IN'), isTrue);
  });

  test('feedProtoToDomain drops normal post distance', () {
    final proto = feedv1.FeedItem(
      contentId: 'content-distance',
      heroMediaAssetId: 'video-distance',
      contentType: 'video_post',
      distanceKm: 4.2,
    );

    final video = feedProtoToDomain(proto);

    expect(video.distanceKm, isNull);
  });

  test('feedProtoToDomain preserves gig distance', () {
    final proto = feedv1.FeedItem(
      contentId: 'gig-distance',
      heroMediaAssetId: 'video-gig-distance',
      contentType: 'gig_post',
      distanceKm: 4.2,
      gig: feedv1.GigSummary(gigId: 'gig-1'),
    );

    final video = feedProtoToDomain(proto);

    expect(video.distanceKm, 4.2);
  });
}
