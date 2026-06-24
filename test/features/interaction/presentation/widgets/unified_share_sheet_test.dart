import 'package:connectrpc/connect.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi/core/config/app_config.dart';
import 'package:vihi/core/router/app_routes.dart';
import 'package:vihi/features/chat/data/repositories/chat_repository.dart';
import 'package:vihi/features/chat/presentation/providers/inbox_state_notifier.dart';
import 'package:vihi/features/chat/domain/inbox_filter.dart';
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
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatv1;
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

class _FakeChatRepository extends ChatRepository {
  _FakeChatRepository() : super(_NoopTransport());

  int sendCalls = 0;
  String? lastConversationId;
  String? lastContentShareId;

  @override
  Future<ChatResult<chatv1.GetOrCreateConversationResponse>> getOrCreateConversation(
    String otherUserId,
  ) async {
    return ChatResult.success(
      chatv1.GetOrCreateConversationResponse(
        conversation: chatv1.Conversation(id: 'conv-created'),
      ),
    );
  }

  @override
  Future<ChatResult<chatv1.SendMessageResponse>> sendMessage({
    required String conversationId,
    required String content,
    chatv1.MessageType messageType = chatv1.MessageType.MESSAGE_TYPE_TEXT,
    String? mediaUrl,
    String? mediaThumbnailUrl,
    String? contentShareId,
    String? profileShareUserId,
    Map<String, String>? mediaMetadata,
  }) async {
    sendCalls += 1;
    lastConversationId = conversationId;
    lastContentShareId = contentShareId;
    return ChatResult.success(
      chatv1.SendMessageResponse(
        message: chatv1.Message(
          id: 'message-1',
          conversationId: conversationId,
          contentShareId: contentShareId ?? '',
          profileShareUserId: profileShareUserId ?? '',
        ),
      ),
    );
  }
}

Widget _buildHarness({
  List<Map<String, dynamic>> restoredItems = const [],
  List<NativeShareTarget> nativeTargets = const [],
  _FakeSearchRepository? searchRepository,
  _FakeChatRepository? chatRepository,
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
      chatRepositoryProvider.overrideWith(
        (ref) => chatRepository ?? _FakeChatRepository(),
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

Widget _buildRouterHarness({
  List<Map<String, dynamic>> restoredItems = const [],
  _FakeChatRepository? chatRepository,
}) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  useRootNavigator: true,
                  builder: (_) => const UnifiedShareSheet(
                    item: ShareableItem.content(contentId: 'content-1'),
                  ),
                );
              },
              child: const Text('Open share'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.chat,
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Chat target')),
        ),
      ),
    ],
  );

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
        (ref) => _FakeShareTargetsService(const []),
      ),
      chatRepositoryProvider.overrideWith(
        (ref) => chatRepository ?? _FakeChatRepository(),
      ),
      searchRepositoryProvider.overrideWith((ref) => _FakeSearchRepository()),
      interactionRepositoryProvider.overrideWith(
        (ref) => _FakeInteractionRepository(),
      ),
      shareLinkRepositoryProvider.overrideWith(
        (ref) => _FakeShareLinkRepository(),
      ),
    ],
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

  testWidgets('search excludes the current user from share recipients', (
    tester,
  ) async {
    final searchRepository = _FakeSearchRepository()
      ..results = const [
        UserSearchResult(
          id: 'viewer-1',
          username: 'viewer',
          displayName: 'Viewer Self',
        ),
        UserSearchResult(
          id: 'user-3',
          username: 'rakesh',
          displayName: 'Rakesh Rao',
        ),
      ];

    await tester.pumpWidget(
      _buildHarness(searchRepository: searchRepository),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ra');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Viewer Self'), findsNothing);
    expect(find.text('Rakesh Rao'), findsOneWidget);
  });

  testWidgets('send button appears only after a recipient is selected', (
    tester,
  ) async {
    final chatRepository = _FakeChatRepository();
    await tester.pumpWidget(
      _buildRouterHarness(
        chatRepository: chatRepository,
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
    await tester.tap(find.text('Open share'));
    await tester.pumpAndSettle();

    // No recipient selected yet: the Send action bar is not shown at all,
    // so there is nothing to send.
    expect(find.widgetWithText(FilledButton, 'Send'), findsNothing);

    await tester.tap(find.text('Rahul Singh'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(chatRepository.sendCalls, 0);
    final sendButtonAfter = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Send'),
    );
    expect(sendButtonAfter.onPressed, isNotNull);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets('send button text changes for multiple recipients and sends separately', (
    tester,
  ) async {
    final chatRepository = _FakeChatRepository();
    await tester.pumpWidget(
      _buildRouterHarness(
        chatRepository: chatRepository,
        restoredItems: const [
          {
            'otherUserId': 'user-2',
            'name': 'Rahul Singh',
            'conversationId': 'conv-1',
          },
          {
            'otherUserId': 'user-3',
            'name': 'Rakesh Rao',
            'conversationId': 'conv-2',
          },
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open share'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rahul Singh'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Send'), findsOneWidget);

    await tester.tap(find.text('Rakesh Rao'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Send Separately'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Send Separately'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(chatRepository.sendCalls, 2);
    expect(find.text('Messages sent separately'), findsOneWidget);
    expect(find.text('Chat target'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('single selected recipient sends share and shows message sent toast', (
    tester,
  ) async {
    final chatRepository = _FakeChatRepository();
    await tester.pumpWidget(
      _buildRouterHarness(
        chatRepository: chatRepository,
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
    await tester.tap(find.text('Open share'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rahul Singh'));
    await tester.pump();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Send'));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(chatRepository.sendCalls, 1);
    expect(chatRepository.lastConversationId, 'conv-1');
    expect(chatRepository.lastContentShareId, 'content-1');
    expect(find.text('Message sent'), findsOneWidget);
    expect(find.text('Chat target'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
