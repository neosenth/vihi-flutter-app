import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/video_player/presentation/widgets/video_player_chrome.dart';

void main() {
  test('owner gig CTA resolves to View Details before quote actions', () {
    const video = FeedContent(
      id: 'video-1',
      contentId: 'content-1',
      creatorId: 'owner-1',
      username: 'owner_user',
      gigSummary: FeedGigSummary(
        gigId: 'gig-1',
        title: 'Gig Title',
        hasQuote: true,
        canQuote: true,
      ),
    );

    expect(
      resolveGigPlaybackCtaMode(
        video: video,
        hasGigTarget: true,
        viewerUserId: 'owner-1',
      ),
      GigPlaybackCtaMode.viewDetails,
    );
  });

  test('non-owner quoted gigs still resolve to quote history', () {
    const video = FeedContent(
      id: 'video-2',
      contentId: 'content-2',
      creatorId: 'owner-1',
      username: 'owner_user',
      gigSummary: FeedGigSummary(
        gigId: 'gig-2',
        title: 'Gig Title',
        hasQuote: true,
        canQuote: true,
      ),
    );

    expect(
      resolveGigPlaybackCtaMode(
        video: video,
        hasGigTarget: true,
        viewerUserId: 'viewer-2',
      ),
      GigPlaybackCtaMode.quoteHistory,
    );
  });

  test(
    'transparent CTA styling is used for view details and unavailable states',
    () {
      expect(
        gigPlaybackCtaUsesTransparentStyle(GigPlaybackCtaMode.viewDetails),
        isTrue,
      );
      expect(
        gigPlaybackCtaUsesTransparentStyle(GigPlaybackCtaMode.quoteHistory),
        isTrue,
      );
      expect(
        gigPlaybackCtaUsesTransparentStyle(GigPlaybackCtaMode.unavailable),
        isTrue,
      );
      expect(
        gigPlaybackCtaUsesTransparentStyle(GigPlaybackCtaMode.quote),
        isFalse,
      );
    },
  );
}
