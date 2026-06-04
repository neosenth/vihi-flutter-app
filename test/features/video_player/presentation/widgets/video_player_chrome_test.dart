import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/video_player/presentation/controllers/video_player_pool.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/video_player/presentation/widgets/video_player_chrome.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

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

  testWidgets('VideoPlayerChrome exposes coach keys when feed passes them', (
    tester,
  ) async {
    final quoteKey = GlobalKey(debugLabel: 'quoteCoach');
    final translationKey = GlobalKey(debugLabel: 'translationCoach');
    final ccKey = GlobalKey(debugLabel: 'ccCoach');
    final pool = VideoPlayerPool();
    addTearDown(pool.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authStateProvider.overrideWith(_TestAuthNotifier.new)],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SizedBox.expand(
              child: VideoPlayerChrome(
                video: const FeedContent(
                  id: 'video-4',
                  contentId: 'content-4',
                  contentType: 'gig_post',
                  creatorId: 'poster-1',
                  username: 'poster_user',
                  hlsUrl: 'https://example.com/video.m3u8',
                  heroMediaAssetId: 'asset-4',
                  caption: 'Translated caption',
                  sourceCaption: 'Original caption',
                  isCaptionTranslated: true,
                  gigSummary: FeedGigSummary(
                    gigId: 'gig-4',
                    title: 'Gig Title',
                    canQuote: true,
                  ),
                  captionTracks: [
                    VideoCaptionTrack(
                      locale: 'en',
                      url: 'https://example.com/captions.vtt',
                    ),
                  ],
                ),
                pool: pool,
                poolOwnerId: 'feed',
                showOverlay: true,
                showScrubber: false,
                includeBottomSafeAreaPadding: false,
                coachQuoteCtaKey: quoteKey,
                coachTranslationToggleKey: translationKey,
                coachCcButtonKey: ccKey,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(quoteKey), findsOneWidget);
    expect(find.byKey(translationKey), findsOneWidget);
    expect(find.byKey(ccKey), findsOneWidget);
  });
}

class _TestAuthNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async {
    return AuthState(
      status: AuthStatus.authenticated,
      user: userv1.User(id: 'viewer-1'),
    );
  }
}
