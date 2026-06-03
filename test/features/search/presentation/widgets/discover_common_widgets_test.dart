import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/search/domain/entities/content_search_result.dart';
import 'package:vihi/features/search/domain/entities/user_search_result.dart';
import 'package:vihi/features/search/presentation/widgets/discover_common_widgets.dart';
import 'package:vihi/l10n/app_localizations.dart';

void main() {
  Future<void> pumpLocalized(WidgetTester tester, Widget child) async {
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
          gigType: 'remote',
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
          gigType: 'onsite',
        ),
        onTap: () {},
      ),
    );

    expect(find.text('2 km away'), findsOneWidget);
  });

  testWidgets('DiscoverSearchVideoTile hides distance for normal posts', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      DiscoverSearchVideoTile(
        video: const ContentSearchResult(
          id: 'content-3',
          userId: 'user-3',
          caption: 'Neighborhood clip',
          creatorUsername: 'rita',
          distanceKm: 2.4,
        ),
        onTap: () {},
      ),
    );

    expect(find.text('2 km away'), findsNothing);
  });

  testWidgets('DiscoverUserTile does not render a verified badge', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      DiscoverUserTile(
        user: const UserSearchResult(
          id: 'user-1',
          username: 'sacred_banda',
          displayName: 'Anuj Upadhyay',
        ),
        onTap: () {},
      ),
    );

    expect(find.text('Anuj Upadhyay'), findsOneWidget);
    expect(find.byIcon(Icons.verified_rounded), findsNothing);
  });

  testWidgets(
    'DiscoverUserTile shows Follow back for reverse-only follow state',
    (tester) async {
      await pumpLocalized(
        tester,
        DiscoverUserTile(
          user: const UserSearchResult(
            id: 'user-2',
            username: 'rachel.plu',
            displayName: 'Rachel',
            followsViewer: true,
          ),
          onTap: () {},
          onFollowToggle: () {},
        ),
      );

      expect(find.text('Follow back'), findsOneWidget);
      expect(find.text('Message'), findsNothing);
    },
  );

  testWidgets('DiscoverUserTile shows Message when already following', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      DiscoverUserTile(
        user: const UserSearchResult(
          id: 'user-3',
          username: 'soham.singh',
          displayName: 'Soham',
          isFollowing: true,
        ),
        onTap: () {},
        onMessageTap: _noop,
      ),
    );

    expect(find.text('Message'), findsOneWidget);
    expect(find.text('Follow back'), findsNothing);
  });
}

void _noop() {}
