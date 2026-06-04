import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/core/theme/app_theme.dart';
import 'package:vihi/features/first_use_assistance/data/first_use_assistance_repository.dart';
import 'package:vihi/features/first_use_assistance/domain/feed_first_use_coach_steps.dart';
import 'package:vihi/features/first_use_assistance/domain/first_use_intent.dart';
import 'package:vihi/features/first_use_assistance/presentation/widgets/first_use_nudge.dart';
import 'package:vihi/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'repository persists first-use choices and surface flags locally',
    () async {
      final repository = FirstUseAssistanceRepository(database);

      expect((await repository.load()).isPending, isTrue);

      await repository.selectIntent(FirstUseIntent.findWork);
      await repository.markProIntroSeen();
      await repository.markSurfaceSeen('Profile Pro Trust');

      final state = await repository.load();
      expect(state.roleChoiceSeen, isTrue);
      expect(state.selectedIntent, FirstUseIntent.findWork);
      expect(state.proIntroSeen, isTrue);
      expect(await repository.hasSeenSurface('profile_pro_trust'), isTrue);
    },
  );

  test('repository can return from an intro to the role choice', () async {
    final repository = FirstUseAssistanceRepository(database);

    await repository.selectIntent(FirstUseIntent.getHelp);
    await repository.markProIntroSeen();
    await repository.markSurfaceSeen('feed_pro_coach_v2');

    await repository.returnToRoleChoice();

    final state = await repository.load();
    expect(state.roleChoiceSeen, isFalse);
    expect(state.selectedIntent, FirstUseIntent.none);
    expect(state.proIntroSeen, isTrue);
    expect(await repository.hasSeenSurface('feed_pro_coach_v2'), isTrue);
  });

  test('repository reset clears only first-use assistance state', () async {
    final repository = FirstUseAssistanceRepository(database);
    await database.preferencesDao.setString('unrelated.setting', 'keep');

    await repository.selectIntent(FirstUseIntent.getHelp);
    await repository.markClientIntroSeen();
    await repository.markProIntroSeen();
    await repository.markSurfaceSeen('Create Gig Dialog');

    await repository.reset();

    final state = await repository.load();
    expect(state.roleChoiceSeen, isFalse);
    expect(state.selectedIntent, FirstUseIntent.none);
    expect(state.clientIntroSeen, isFalse);
    expect(state.proIntroSeen, isFalse);
    expect(await repository.hasSeenSurface('create_gig_dialog'), isFalse);
    expect(
      (await database.preferencesDao.getEntry(
        'unrelated.setting',
      ))?.stringValue,
      'keep',
    );
  });

  test('feed coach step builder returns the client walkthrough targets', () {
    final steps = buildFeedFirstUseCoachStepSpecs(
      intent: FirstUseIntent.getHelp,
      hasBottomNavAdd: true,
      hasFeedInbox: true,
      hasFeedQuotes: true,
      hasGigQuoteCta: false,
      hasTranslationToggle: false,
      hasCcButton: false,
    );

    expect(steps.map((step) => step.target), [
      FirstUseFeedCoachTarget.bottomNavAdd,
      FirstUseFeedCoachTarget.feedInbox,
      FirstUseFeedCoachTarget.feedQuotes,
    ]);
    expect(
      feedFirstUseCoachSurfaceIdForIntent(FirstUseIntent.getHelp),
      feedClientCoachSurfaceId,
    );
  });

  test('feed coach step builder prefers translation before CC for pros', () {
    final translatedSteps = buildFeedFirstUseCoachStepSpecs(
      intent: FirstUseIntent.findWork,
      hasBottomNavAdd: true,
      hasFeedInbox: true,
      hasFeedQuotes: true,
      hasGigQuoteCta: true,
      hasTranslationToggle: true,
      hasCcButton: true,
    );
    final captionSteps = buildFeedFirstUseCoachStepSpecs(
      intent: FirstUseIntent.findWork,
      hasBottomNavAdd: true,
      hasFeedInbox: true,
      hasFeedQuotes: true,
      hasGigQuoteCta: true,
      hasTranslationToggle: false,
      hasCcButton: true,
    );
    final noLanguageSteps = buildFeedFirstUseCoachStepSpecs(
      intent: FirstUseIntent.findWork,
      hasBottomNavAdd: true,
      hasFeedInbox: true,
      hasFeedQuotes: true,
      hasGigQuoteCta: true,
      hasTranslationToggle: false,
      hasCcButton: false,
    );

    expect(
      translatedSteps[1].target,
      FirstUseFeedCoachTarget.translationToggle,
    );
    expect(captionSteps[1].target, FirstUseFeedCoachTarget.ccButton);
    expect(noLanguageSteps.map((step) => step.target), [
      FirstUseFeedCoachTarget.gigQuoteCta,
      FirstUseFeedCoachTarget.feedInbox,
      FirstUseFeedCoachTarget.feedQuotes,
    ]);
    expect(
      feedFirstUseCoachSurfaceIdForIntent(FirstUseIntent.findWork),
      feedProCoachSurfaceId,
    );
  });

  test('feed coach step builder waits when required targets are missing', () {
    expect(
      buildFeedFirstUseCoachStepSpecs(
        intent: FirstUseIntent.getHelp,
        hasBottomNavAdd: false,
        hasFeedInbox: true,
        hasFeedQuotes: true,
        hasGigQuoteCta: false,
        hasTranslationToggle: false,
        hasCcButton: false,
      ),
      isEmpty,
    );
    expect(
      buildFeedFirstUseCoachStepSpecs(
        intent: FirstUseIntent.findWork,
        hasBottomNavAdd: true,
        hasFeedInbox: true,
        hasFeedQuotes: true,
        hasGigQuoteCta: false,
        hasTranslationToggle: true,
        hasCcButton: true,
      ),
      isEmpty,
    );
  });

  testWidgets('nudge shows once and persists dismissal', (tester) async {
    final repository = FirstUseAssistanceRepository(database);
    await repository.selectIntent(FirstUseIntent.getHelp);

    await tester.pumpWidget(
      _buildHarness(
        database,
        const FirstUseNudge(
          surfaceId: 'test_surface',
          icon: Iconsax.info_circle_copy,
          title: 'Helpful title',
          body: 'Helpful body',
          onlyForIntent: FirstUseIntent.getHelp,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Helpful title'), findsOneWidget);
    expect(find.text('Helpful body'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(find.text('Helpful title'), findsNothing);
    expect(await repository.hasSeenSurface('test_surface'), isTrue);

    await tester.pumpWidget(
      _buildHarness(
        database,
        const FirstUseNudge(
          surfaceId: 'test_surface',
          icon: Iconsax.info_circle_copy,
          title: 'Helpful title',
          body: 'Helpful body',
          onlyForIntent: FirstUseIntent.getHelp,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Helpful title'), findsNothing);
  });

  testWidgets('nudge stays readable with narrow width and long CTA', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(300, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = FirstUseAssistanceRepository(database);
    await repository.selectIntent(FirstUseIntent.getHelp);

    await tester.pumpWidget(
      _buildHarness(
        database,
        Padding(
          padding: const EdgeInsets.all(12),
          child: FirstUseNudge(
            surfaceId: 'narrow_surface',
            icon: Iconsax.info_circle_copy,
            title: 'Keep work chats together',
            body:
                'Questions, offers, and accepted jobs stay in one place so both sides can follow the work.',
            primaryLabel: 'Open the conversation inbox',
            onPrimaryPressed: () {},
            onlyForIntent: FirstUseIntent.getHelp,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Keep work chats together'), findsOneWidget);
    expect(find.text('Open the conversation inbox'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _buildHarness(AppDatabase database, Widget child) {
  return ProviderScope(
    overrides: [appDatabaseProvider.overrideWithValue(database)],
    child: MaterialApp(
      theme: AppTheme.lightTheme(const Locale('en', 'IN')),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}
