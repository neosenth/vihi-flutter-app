import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/search/domain/entities/discover_home_data.dart';
import 'package:vihi/features/search/presentation/providers/discover_home_provider.dart';
import 'package:vihi/features/search/presentation/screens/discover_screen.dart';
import 'package:vihi/features/search/presentation/widgets/discover_common_widgets.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi/shared/widgets/permission/subtle_permission_banner.dart';
import 'package:vihi/shared/widgets/vihi_empty_state.dart';
import 'package:vihi_api/feed/v1/feed.pbenum.dart' as feedv1;

class _StaticDiscoverHomeNotifier extends DiscoverHomeNotifier {
  _StaticDiscoverHomeNotifier(this._home);

  final DiscoverHomeData _home;

  @override
  FutureOr<DiscoverHomeData> build() => _home;
}

Widget _wrapDiscover({required DiscoverHomeData home}) {
  return ProviderScope(
    overrides: [
      discoverHomeProvider.overrideWith(
        () => _StaticDiscoverHomeNotifier(home),
      ),
    ],
    child: MaterialApp(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const DiscoverScreen(),
    ),
  );
}

void main() {
  testWidgets('switching to empty topics tab does not throw', (tester) async {
    const home = DiscoverHomeData(
      sections: [
        DiscoverHomeSectionData(
          type: feedv1.DiscoverSectionType.DISCOVER_SECTION_TYPE_RECOMMENDED,
          title: 'Recommended',
        ),
      ],
    );

    await tester.pumpWidget(_wrapDiscover(home: home));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Topics'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(VihiEmptyState), findsOneWidget);
  });

  testWidgets(
    'shows backend missing-location notice without local permission override',
    (tester) async {
      const home = DiscoverHomeData(
        notice: DiscoverNoticeData(
          type: feedv1
              .DiscoverHomeNoticeType
              .DISCOVER_HOME_NOTICE_TYPE_MISSING_LOCATION,
          title: 'Enable location',
          message: 'Turn on location access.',
        ),
      );

      await tester.pumpWidget(_wrapDiscover(home: home));
      await tester.pumpAndSettle();

      expect(find.text('Enable location'), findsOneWidget);
      expect(find.text('Turn on location access.'), findsOneWidget);
      final banner = tester.widget<SubtlePermissionBanner>(
        find.byKey(const ValueKey<String>('discover-notice-banner')),
      );
      expect(banner.onTap, isNotNull);
    },
  );

  testWidgets('videos tab falls back to recommended media items', (
    tester,
  ) async {
    const home = DiscoverHomeData(
      sections: [
        DiscoverHomeSectionData(
          type: feedv1.DiscoverSectionType.DISCOVER_SECTION_TYPE_RECOMMENDED,
          title: 'Recommended',
          feedItems: [
            FeedContent(
              id: 'video-1',
              contentId: 'content-1',
              contentType: 'video_post',
              caption: 'Fallback video',
            ),
          ],
        ),
        DiscoverHomeSectionData(
          type: feedv1.DiscoverSectionType.DISCOVER_SECTION_TYPE_VIDEOS,
          title: 'Videos',
        ),
      ],
    );

    await tester.pumpWidget(_wrapDiscover(home: home));
    await tester.pumpAndSettle();

    expect(find.byType(DiscoverGridVideoTile), findsOneWidget);
    expect(find.byType(VihiEmptyState), findsNothing);
  });
}
