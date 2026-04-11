import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:vihi/features/chat/domain/inbox_workflow_summary_logic.dart';
import 'package:vihi/features/chat/presentation/providers/inbox_state_notifier.dart';
import 'package:vihi/features/chat/presentation/screens/inbox_screen.dart';
import 'package:vihi/features/search/presentation/providers/user_search_provider.dart';
import 'package:vihi/features/search/presentation/screens/discover_screen.dart';
import 'package:vihi/features/search/domain/entities/discover_result_item.dart';
import 'package:vihi/features/search/domain/entities/user_search_result.dart';
import 'package:vihi/l10n/app_localizations.dart';

class _StaticUserSearchNotifier extends UserSearchNotifier {
  _StaticUserSearchNotifier(this._state);

  final UserSearchState _state;

  @override
  UserSearchState build() => _state;
}

Widget _wrap(Widget child, {List overrides = const []}) {
  return ProviderScope(
    overrides: overrides.cast(),
    child: MaterialApp(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    ),
  );
}

Widget _wrapInboxWithRouter({required List overrides}) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const InboxScreen()),
    ],
  );
  return ProviderScope(
    overrides: overrides.cast(),
    child: MaterialApp.router(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    ),
  );
}

void main() {
  setUp(() {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  testWidgets('inbox empty state shows placeholder icon and helper text', (
    tester,
  ) async {
    const merged = MergedInboxData(
      filter: InboxFilter.all,
      sortedConversations: [],
      unreadCounts: {},
      lastMessageOverrides: {},
      restoredListItems: [],
    );

    await tester.pumpWidget(
      _wrapInboxWithRouter(
        overrides: [
          inboxMergedProvider.overrideWith(
            (ref) => const AsyncValue.data(merged),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Iconsax.note_2_copy), findsOneWidget);
    expect(find.text('No chats yet'), findsOneWidget);
    expect(
      find.text(
        'When you connect with someone, your conversations will appear here.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('inbox visibility callbacks no-op after unmount', (tester) async {
    final merged = MergedInboxData(
      filter: InboxFilter.all,
      sortedConversations: const [],
      unreadCounts: const {'conv-1': 1},
      lastMessageOverrides: const {},
      restoredListItems: const [
        {
          'name': 'Alice',
          'message': 'Hey',
          'time': '1m',
          'avatarUrl': '',
          'otherUserId': 'user-2',
          'conversationId': 'conv-1',
          'unreadCount': 1,
        },
      ],
    );

    await tester.pumpWidget(
      _wrapInboxWithRouter(
        overrides: [
          inboxMergedProvider.overrideWith((ref) => AsyncValue.data(merged)),
        ],
      ),
    );
    await tester.pump();

    await tester.pumpWidget(const SizedBox.shrink());
    VisibilityDetectorController.instance.notifyNow();
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('discover visibility callbacks no-op after unmount', (
    tester,
  ) async {
    final searchState = UserSearchState(
      query: 'al',
      hasSearched: true,
      results: [
        DiscoverResultUser(
          UserSearchResult(
            id: 'user-2',
            username: 'alice',
            firstName: 'Alice',
            lastName: 'User',
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      _wrap(
        const DiscoverScreen(),
        overrides: [
          userSearchProvider.overrideWith(
            () => _StaticUserSearchNotifier(searchState),
          ),
        ],
      ),
    );
    await tester.pump();

    await tester.pumpWidget(const SizedBox.shrink());
    VisibilityDetectorController.instance.notifyNow();
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
