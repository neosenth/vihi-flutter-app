import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/search/domain/entities/discover_home_data.dart';
import 'package:vihi/features/search/presentation/providers/discover_home_provider.dart';
import 'package:vihi/features/search/presentation/screens/discover_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';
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
}
