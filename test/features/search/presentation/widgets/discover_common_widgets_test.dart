import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/search/domain/entities/content_search_result.dart';
import 'package:vihi/features/search/presentation/widgets/discover_common_widgets.dart';
import 'package:vihi/l10n/app_localizations.dart';

void main() {
  Future<void> pumpLocalized(
    WidgetTester tester,
    Widget child,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: child),
      ),
    );
  }

  testWidgets('DiscoverSearchVideoTile renders remote badge', (tester) async {
    await pumpLocalized(
      tester,
      DiscoverSearchVideoTile(
        video: const ContentSearchResult(
          id: 'content-1',
          userId: 'user-1',
          caption: 'Remote plumbing help',
          creatorUsername: 'sarah_styles',
          gigType: 'GIG_TYPE_REMOTE',
        ),
        onTap: () {},
      ),
    );

    expect(find.text('Remote'), findsOneWidget);
  });

  testWidgets('DiscoverSearchVideoTile renders rounded distance badge', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      DiscoverSearchVideoTile(
        video: const ContentSearchResult(
          id: 'content-2',
          userId: 'user-2',
          caption: 'Nearby electrician',
          creatorUsername: 'r.rajesh',
          distanceKm: 2.4,
        ),
        onTap: () {},
      ),
    );

    expect(find.text('2 km away'), findsOneWidget);
  });
}
