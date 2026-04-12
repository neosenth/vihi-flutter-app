import 'package:connectrpc/connect.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/config/app_config.dart';
import 'package:vihi/features/chat/presentation/providers/inbox_state_notifier.dart';
import 'package:vihi/features/chat/domain/inbox_workflow_summary_logic.dart';
import 'package:vihi/features/interaction/data/repositories/interaction_repository.dart';
import 'package:vihi/features/interaction/data/repositories/share_link_repository.dart';
import 'package:vihi/features/interaction/presentation/share/share_link_resolver.dart';
import 'package:vihi/features/interaction/presentation/share/share_targets_service.dart';
import 'package:vihi/features/interaction/presentation/widgets/unified_share_sheet.dart';
import 'package:vihi/features/search/data/repositories/search_repository.dart';
import 'package:vihi/features/search/domain/entities/discover_result_item.dart';
import 'package:vihi/features/search/domain/entities/user_search_result.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/search/v1/search.pb.dart' as searchv1;
import 'package:vihi_api/user/v1/user.pb.dart';

class _NoopTransport implements Transport {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StaticAuthNotifier extends AuthStateNotifier {
  @override
  Future<AuthState> build() async {
    return AuthState(
      status: AuthStatus.authenticated,
      user: User(id: 'viewer-1', username: 'viewer'),
      username: 'viewer',
      onboardingCompleted: true,
    );
  }
}

class _FakeShareTargetsService extends ShareTargetsService {
  _FakeShareTargetsService(this.targets);

  final List<NativeShareTarget> targets;

  @override
  Future<List<NativeShareTarget>> getShareTargets() async => targets;
}

class _FakeSearchRepository extends SearchRepository {
  _FakeSearchRepository() : super(_NoopTransport());

  List<UserSearchResult> results = const [];

  @override
  Future<SearchResult<SearchPage<List<DiscoverResultItem>>>> searchPage({
    required String query,
    int page = 1,
    int pageSize = 20,
    List<searchv1.SearchType> types = const [],
    bool includeAllTypeSummary = false,
    bool skipAnalytics = false,
  }) async {
    return SearchResult.success(
      SearchPage<List<DiscoverResultItem>>(
        items: results
            .map<DiscoverResultItem>((user) => DiscoverResultUser(user))
            .toList(growable: false),
      ),
    );
  }
}

class _FakeInteractionRepository extends InteractionRepository {
  _FakeInteractionRepository() : super(_NoopTransport());
}

class _FakeShareLinkRepository extends ShareLinkRepository {
  _FakeShareLinkRepository() : super(baseUrl: 'https://vihi.neosenth.com');
}

Widget _buildHarness({
  List<Map<String, dynamic>> restoredItems = const [],
  List<NativeShareTarget> nativeTargets = const [],
  _FakeSearchRepository? searchRepository,
}) {
  return ProviderScope(
    overrides: [
      authStateProvider.overrideWith(_StaticAuthNotifier.new),
      appConfigProvider.overrideWith((ref) => AppConfig.development),
      inboxMergedProvider.overrideWith(
        (ref) => AsyncValue.data(
          MergedInboxData(
            filter: InboxFilter.all,
            sortedConversations: const [],
            unreadCounts: const {},
            lastMessageOverrides: const {},
            restoredListItems: restoredItems,
          ),
        ),
      ),
      shareTargetsServiceProvider.overrideWith(
        (ref) => _FakeShareTargetsService(nativeTargets),
      ),
      searchRepositoryProvider.overrideWith(
        (ref) => searchRepository ?? _FakeSearchRepository(),
      ),
      interactionRepositoryProvider.overrideWith(
        (ref) => _FakeInteractionRepository(),
      ),
      shareLinkRepositoryProvider.overrideWith(
        (ref) => _FakeShareLinkRepository(),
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
      home: Scaffold(
        body: const UnifiedShareSheet(
          item: ShareableItem.content(contentId: 'content-1'),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('copy link stays first in external share row', (tester) async {
    await tester.pumpWidget(
      _buildHarness(
        nativeTargets: const [
          NativeShareTarget(
            packageName: 'com.whatsapp',
            label: 'WhatsApp',
            brandKey: 'whatsapp',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final copyX = tester.getTopLeft(find.text('Copy link')).dx;
    final whatsappX = tester.getTopLeft(find.text('WhatsApp')).dx;
    final moreX = tester.getTopLeft(find.text('More')).dx;

    expect(copyX, lessThan(whatsappX));
    expect(whatsappX, lessThan(moreX));
  });

  testWidgets('recent recipients render immediately from restored inbox snapshot', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildHarness(
        restoredItems: const [
          {
            'otherUserId': 'user-2',
            'name': 'Rahul Singh',
            'conversationId': 'conv-1',
          },
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Rahul Singh'), findsOneWidget);
    expect(find.text('Copy link'), findsOneWidget);
  });

  testWidgets('search merges recent matches with global user results without duplicates', (
    tester,
  ) async {
    final searchRepository = _FakeSearchRepository()
      ..results = const [
        UserSearchResult(
          id: 'user-2',
          username: 'rahul',
          displayName: 'Rahul Singh',
        ),
        UserSearchResult(
          id: 'user-3',
          username: 'rakesh',
          displayName: 'Rakesh Rao',
        ),
      ];

    await tester.pumpWidget(
      _buildHarness(
        restoredItems: const [
          {
            'otherUserId': 'user-2',
            'name': 'Rahul Singh',
            'conversationId': 'conv-1',
          },
        ],
        searchRepository: searchRepository,
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ra');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Rahul Singh'), findsOneWidget);
    expect(find.text('Rakesh Rao'), findsOneWidget);
  });
}
