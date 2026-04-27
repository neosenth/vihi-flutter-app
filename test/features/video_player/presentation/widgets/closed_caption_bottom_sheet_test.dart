import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/core/l10n/locale_provider.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/video_player/presentation/providers/video_captions_provider.dart';
import 'package:vihi/features/video_player/presentation/widgets/closed_caption_bottom_sheet.dart';
import 'package:vihi/l10n/app_localizations.dart';

void main() {
  testWidgets('tapping a language selects it and closes the sheet', (
    tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        currentLocaleProvider.overrideWith((ref) => const Locale('en', 'IN')),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              return TextButton(
                onPressed: () => showClosedCaptionBottomSheet(context, const [
                  VideoCaptionTrack(
                    locale: 'en-IN',
                    url: 'https://cdn.example.com/en-IN.vtt',
                  ),
                  VideoCaptionTrack(
                    locale: 'hi-IN',
                    url: 'https://cdn.example.com/hi-IN.vtt',
                  ),
                ]),
                child: const Text('Open captions'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open captions'));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is FractionallySizedBox && widget.heightFactor == 0.75,
      ),
      findsOneWidget,
    );
    expect(find.text('हिन्दी (hi-IN)'), findsOneWidget);
    expect(find.text('CAPTION SIZE'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Small'), findsOneWidget);
    expect(find.text('Extra Large'), findsOneWidget);
    expect(find.text('18 px'), findsNothing);

    await tester.tap(find.text('हिन्दी (hi-IN)'));
    await tester.pumpAndSettle();

    expect(container.read(videoCaptionsProvider).selectedLocale, 'hi-IN');
    expect(find.text('हिन्दी (hi-IN)'), findsNothing);
  });

  testWidgets('dragging caption size slider shows preview overlay', (
    tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        currentLocaleProvider.overrideWith((ref) => const Locale('en', 'IN')),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              return TextButton(
                onPressed: () => showClosedCaptionBottomSheet(context, const [
                  VideoCaptionTrack(
                    locale: 'en-IN',
                    url: 'https://cdn.example.com/en-IN.vtt',
                  ),
                ]),
                child: const Text('Open captions'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open captions'));
    await tester.pumpAndSettle();

    final slider = find.byType(Slider);
    expect(slider, findsOneWidget);

    final gesture = await tester.startGesture(tester.getCenter(slider));
    await gesture.moveBy(const Offset(80, 0));
    await tester.pump();

    expect(find.text('Caption preview'), findsOneWidget);

    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.text('Caption preview'), findsNothing);
    expect(container.read(videoCaptionsProvider).fontSize, greaterThan(18));
  });

  testWidgets('shows caption skeleton while tracks are loading', (
    tester,
  ) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final readiness = Completer<List<VideoCaptionTrack>>();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        currentLocaleProvider.overrideWith((ref) => const Locale('en', 'IN')),
        captionTrackReadinessProvider(
          'video-1',
        ).overrideWith((ref) => readiness.future),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              return TextButton(
                onPressed: () => showClosedCaptionBottomSheet(
                  context,
                  const [],
                  videoId: 'video-1',
                ),
                child: const Text('Open captions'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open captions'));
    await tester.pump();

    expect(
      find.byKey(const ValueKey('caption_track_skeleton_list')),
      findsOneWidget,
    );

    readiness.complete(const [
      VideoCaptionTrack(
        locale: 'hi-IN',
        url: 'https://cdn.example.com/hi-IN.vtt',
      ),
    ]);
    await tester.pumpAndSettle();

    expect(find.text('हिन्दी (hi-IN)'), findsOneWidget);
    expect(
      container.read(captionTrackOverridesProvider)['video-1']?.single.locale,
      'hi-IN',
    );
  });
}
