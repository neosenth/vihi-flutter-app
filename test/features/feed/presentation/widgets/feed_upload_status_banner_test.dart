import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi/features/feed/presentation/providers/feed_providers.dart';
import 'package:vihi/features/feed/presentation/widgets/feed_upload_status_banner.dart';
import 'package:vihi/features/gig/presentation/providers/gig_providers.dart';
import 'package:vihi/l10n/app_localizations.dart';

void main() {
  test('buildFeedStatusBanner helpers map to friendlier copy', () {
    expect(
      buildFeedStatusBannerTitle(username: 'rahul_singh', isCompleted: false),
      'Getting your post ready',
    );
    expect(
      buildFeedStatusBannerTitle(username: 'rahul_singh', isCompleted: true),
      'Posted to @rahul_singh',
    );
    expect(
      buildFeedStatusBannerMessage(
        isUploading: true,
        isProcessing: false,
        isCompleted: false,
        stage: 'Uploading cover',
      ),
      'Adding your cover...',
    );
    expect(
      buildFeedStatusBannerMessage(
        isUploading: true,
        isProcessing: false,
        isCompleted: false,
        stage: 'Upload complete',
      ),
      'Almost there. We are getting it ready to watch.',
    );
    expect(
      buildFeedStatusBannerMessage(
        isUploading: false,
        isProcessing: true,
        isCompleted: false,
        stage: 'Syncing your gig...',
      ),
      'Almost there. Your post will show up in a moment.',
    );
    expect(
      buildFeedStatusBannerMessage(
        isUploading: false,
        isProcessing: false,
        isCompleted: true,
      ),
      'Your video is live and ready to watch.',
    );
  });

  testWidgets(
    'FeedHeaderOverlay places a rounded upload card below the header',
    (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          child: const FeedHeaderOverlay(
            showStatusBanner: true,
            isUploading: true,
            isProcessing: false,
            username: 'rahul_singh',
            stage: 'Uploading cover',
            progress: 0.42,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final headerFinder = find.byKey(const ValueKey('feed-top-header'));
      final bannerFinder = find.byKey(
        const ValueKey('feed-status-banner-surface'),
      );

      final headerRect = tester.getRect(headerFinder);
      final bannerRect = tester.getRect(bannerFinder);
      final scaffoldRect = tester.getRect(find.byType(Scaffold));
      final bannerContainer = tester.widget<Container>(bannerFinder);
      final decoration = bannerContainer.decoration as BoxDecoration;

      expect(find.text('Getting your post ready'), findsOneWidget);
      expect(find.text('Adding your cover...'), findsOneWidget);
      expect(headerRect.top, 56);
      expect(bannerRect.top, greaterThan(headerRect.bottom));
      expect(bannerRect.left, greaterThan(0));
      expect(bannerRect.right, lessThan(scaffoldRect.right));
      expect(bannerRect.height, greaterThan(64));
      expect(decoration.borderRadius, BorderRadius.circular(18));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    },
  );

  testWidgets('FeedHeaderOverlay preserves larger notch top spacing', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        mediaQueryData: const MediaQueryData(
          size: Size(390, 844),
          padding: EdgeInsets.only(top: 59),
          viewPadding: EdgeInsets.only(top: 59),
        ),
        child: const FeedHeaderOverlay(
          showStatusBanner: false,
          isUploading: false,
          isProcessing: false,
          username: null,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final headerRect = tester.getRect(
      find.byKey(const ValueKey('feed-top-header')),
    );
    expect(headerRect.top, 67);
  });

  testWidgets('FeedHeaderOverlay exposes coach targets for feed icons', (
    tester,
  ) async {
    final quotesKey = GlobalKey(debugLabel: 'quotesCoach');
    final inboxKey = GlobalKey(debugLabel: 'inboxCoach');

    await tester.pumpWidget(
      _buildTestApp(
        child: FeedHeaderOverlay(
          showStatusBanner: false,
          isUploading: false,
          isProcessing: false,
          username: null,
          quotesCoachKey: quotesKey,
          inboxCoachKey: inboxKey,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final quotesRect = tester.getRect(find.byKey(quotesKey));
    final inboxRect = tester.getRect(find.byKey(inboxKey));

    expect(quotesRect.width, greaterThan(0));
    expect(quotesRect.height, greaterThan(0));
    expect(inboxRect.width, greaterThan(0));
    expect(inboxRect.height, greaterThan(0));
  });

  testWidgets('FeedUploadStatusBanner shows completed success state', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        child: const Center(
          child: FeedUploadStatusBanner(
            title: 'Posted to @rahul_singh',
            message: 'Your video is live and ready to watch.',
            isCompleted: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Posted to @rahul_singh'), findsOneWidget);
    expect(find.text('Your video is live and ready to watch.'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Iconsax.tick_circle_copy), findsOneWidget);
  });
}

Widget _buildTestApp({required Widget child, MediaQueryData? mediaQueryData}) {
  return ProviderScope(
    overrides: [
      inboxTotalUnreadProvider.overrideWith((ref) => 0),
      quoteQuotaProvider.overrideWith((ref) async => null),
    ],
    child: MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data:
            mediaQueryData ??
            const MediaQueryData(
              size: Size(390, 844),
              padding: EdgeInsets.only(top: 24),
              viewPadding: EdgeInsets.only(top: 24),
            ),
        child: Scaffold(body: child),
      ),
    ),
  );
}
