import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/services/viewer_location_coordinator.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/search/domain/entities/discover_home_data.dart';
import 'package:vihi/features/search/presentation/providers/discover_home_provider.dart';
import 'package:vihi/features/search/presentation/screens/discover_screen.dart';
import 'package:vihi/features/search/presentation/widgets/discover_common_widgets.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi/shared/widgets/vihi_empty_state.dart';
import 'package:vihi_api/feed/v1/feed.pbenum.dart' as feedv1;

class _StaticDiscoverHomeNotifier extends DiscoverHomeNotifier {
  _StaticDiscoverHomeNotifier(this._home);

  final DiscoverHomeData _home;

  @override
  FutureOr<DiscoverHomeData> build() => _home;
}

class _StaticViewerLocationFeedStatusNotifier
    extends ViewerLocationFeedStatusNotifier {
  _StaticViewerLocationFeedStatusNotifier(this._status);

  final ViewerLocationFeedStatus _status;

  @override
  ViewerLocationFeedStatus build() => _status;
}

Widget _wrapDiscover({
  required DiscoverHomeData home,
  ViewerLocationFeedStatus locationStatus = const ViewerLocationFeedStatus(),
}) {
  return ProviderScope(
    overrides: [
      discoverHomeProvider.overrideWith(
        () => _StaticDiscoverHomeNotifier(home),
      ),
      viewerLocationFeedStatusProvider.overrideWith(
        () => _StaticViewerLocationFeedStatusNotifier(locationStatus),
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
    'suppresses backend missing-location notice when local location is available',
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

      await tester.pumpWidget(
        _wrapDiscover(
          home: home,
          locationStatus: const ViewerLocationFeedStatus(
            availability: ViewerLocationAvailabilityState.available,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Enable location'), findsNothing);
      expect(find.text('Turn on location access.'), findsNothing);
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

    await tester.pumpWidget(
      _wrapDiscover(
        home: home,
        locationStatus: const ViewerLocationFeedStatus(
          availability: ViewerLocationAvailabilityState.available,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DiscoverGridVideoTile), findsOneWidget);
    expect(find.byType(VihiEmptyState), findsNothing);
  });
}
