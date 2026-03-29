import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/presentation/widgets/feed_upload_status_banner.dart';
import 'package:vihi/features/feed/presentation/providers/feed_providers.dart';
import 'package:vihi/features/gig/presentation/providers/gig_providers.dart';
import 'package:vihi/l10n/app_localizations.dart';

void main() {
  test(
    'buildFeedStatusBannerMessage maps upload stages to user-facing copy',
    () {
      expect(
        buildFeedStatusBannerMessage(
          isUploading: true,
          isProcessing: false,
          stage: 'Uploading cover',
        ),
        'Uploading your cover image...',
      );
      expect(
        buildFeedStatusBannerMessage(
          isUploading: true,
          isProcessing: false,
          stage: 'Upload complete',
        ),
        'Upload complete. Processing your video...',
      );
      expect(
        buildFeedStatusBannerMessage(
          isUploading: false,
          isProcessing: true,
          stage: 'Syncing your gig...',
        ),
        'We\'re getting your post ready...',
      );
    },
  );

  testWidgets(
    'FeedHeaderOverlay places a slim full-width upload banner below the header',
    (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          child: const FeedHeaderOverlay(
            showStatusBanner: true,
            isUploading: true,
            isProcessing: false,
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

      expect(find.text('Uploading your cover image...'), findsOneWidget);
      expect(bannerRect.top, greaterThan(headerRect.bottom));
      expect(bannerRect.left, 0);
      expect(bannerRect.right, scaffoldRect.right);
      expect(bannerRect.height, lessThan(44));
      expect(decoration.borderRadius, isNull);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    },
  );

  testWidgets(
    'FeedHeaderOverlay keeps processing banner slim without a progress bar',
    (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          child: const FeedHeaderOverlay(
            showStatusBanner: true,
            isUploading: false,
            isProcessing: true,
            stage: 'Files uploaded! Processing your video...',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final bannerRect = tester.getRect(
        find.byKey(const ValueKey('feed-status-banner-surface')),
      );

      expect(find.text('We\'re getting your post ready...'), findsOneWidget);
      expect(bannerRect.height, lessThan(44));
      expect(find.byType(LinearProgressIndicator), findsNothing);
    },
  );
}

Widget _buildTestApp({required Widget child}) {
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
        data: const MediaQueryData(
          size: Size(390, 844),
          padding: EdgeInsets.only(top: 24),
        ),
        child: Scaffold(body: child),
      ),
    ),
  );
}
