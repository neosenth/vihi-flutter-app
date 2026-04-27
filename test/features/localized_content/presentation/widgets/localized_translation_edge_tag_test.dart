import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/localized_content/domain/localized_content_display_mode.dart';
import 'package:vihi/features/localized_content/presentation/providers/localized_content_display_mode_provider.dart';
import 'package:vihi/features/localized_content/presentation/widgets/localized_translation_edge_tag.dart';
import 'package:vihi/l10n/app_localizations.dart';

void main() {
  testWidgets('hides completely when translation is not available', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(const LocalizedTranslationEdgeTag(visible: false)),
    );

    expect(find.byType(LocalizedTranslationEdgeTag), findsOneWidget);
    expect(find.text('See original'), findsNothing);
    expect(find.text('See translated'), findsNothing);
  });

  testWidgets('shows compact light see-original tag in translated mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        const LocalizedTranslationEdgeTag(visible: true),
        store: _FakeDisplayModeStore(rawValue: 'translated'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('See original'), findsOneWidget);
    final box = _tagDecoration(tester);
    expect(box.color!.computeLuminance(), greaterThan(0.8));
  });

  testWidgets('tap toggles to dark see-translated tag and persists mode', (
    tester,
  ) async {
    final store = _FakeDisplayModeStore(rawValue: 'translated');
    await tester.pumpWidget(
      _harness(const LocalizedTranslationEdgeTag(visible: true), store: store),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('See original'));
    await tester.pumpAndSettle();

    expect(find.text('See translated'), findsOneWidget);
    expect(store.rawValue, 'original');
    final box = _tagDecoration(tester);
    expect(box.color!.computeLuminance(), lessThan(0.1));
  });
}

Widget _harness(Widget child, {_FakeDisplayModeStore? store}) {
  return ProviderScope(
    overrides: [
      localizedContentDisplayModeStoreProvider.overrideWithValue(
        store ?? _FakeDisplayModeStore(),
      ),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Stack(children: [Positioned(right: 0, child: child)]),
      ),
    ),
  );
}

BoxDecoration _tagDecoration(WidgetTester tester) {
  final decorations = tester.widgetList<DecoratedBox>(
    find.descendant(
      of: find.byType(LocalizedTranslationEdgeTag),
      matching: find.byType(DecoratedBox),
    ),
  );
  return decorations
      .map((box) => box.decoration)
      .whereType<BoxDecoration>()
      .firstWhere((decoration) => decoration.color != null);
}

class _FakeDisplayModeStore implements LocalizedContentDisplayModeStore {
  _FakeDisplayModeStore({this.rawValue});

  String? rawValue;

  @override
  Future<LocalizedContentDisplayMode> load() async {
    return LocalizedContentDisplayMode.fromStorageValue(rawValue);
  }

  @override
  Future<void> save(LocalizedContentDisplayMode mode) async {
    rawValue = mode.storageValue;
  }
}
