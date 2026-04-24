import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:vihi/core/theme/app_theme.dart';
import 'package:vihi/features/chat/domain/inbox_workflow_summary_logic.dart';
import 'package:vihi/features/chat/presentation/providers/inbox_state_notifier.dart';
import 'package:vihi/features/chat/presentation/screens/inbox_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigpb;
import 'package:vihi_api/user/v1/user.pb.dart';

class _StaticAuthNotifier extends AuthStateNotifier {
  _StaticAuthNotifier(this._state);

  final AuthState _state;

  @override
  Future<AuthState> build() async => _state;
}

class _TestInboxStateNotifier extends InboxStateNotifier {
  _TestInboxStateNotifier(this.initialState);

  final InboxState initialState;

  @override
  Future<InboxState> build() async => initialState;

  @override
  Future<void> refresh() async {}

  @override
  Future<void> setFilter(InboxFilter filter) async {
    final current = state.whenOrNull(data: (value) => value) ?? initialState;
    state = AsyncValue.data(
      current.copyWith(filter: filter, clearRestoredSnapshot: true),
    );
  }
}

chatpb.Participant _participant({
  required String userId,
  required String firstName,
}) {
  return chatpb.Participant(
    userId: userId,
    firstName: firstName,
    username: firstName.toLowerCase(),
  );
}

chatpb.Conversation _conversation({
  required String id,
  required String otherUserId,
  required String otherFirstName,
  required String message,
  required int createdAtMs,
  int unreadCount = 0,
  chatpb.ConversationWorkflowSummary? workflowSummary,
}) {
  return chatpb.Conversation(
    id: id,
    participants: [
      _participant(userId: otherUserId, firstName: otherFirstName),
    ],
    unreadCount: unreadCount,
    updatedAt: Int64(createdAtMs),
    createdAt: Int64(createdAtMs - 1000),
    lastMessage: chatpb.Message(
      content: message,
      createdAt: Int64(createdAtMs),
    ),
    workflowSummary: workflowSummary,
  );
}

chatpb.ConversationWorkflowSummary _workflowSummary({
  required int liveCount,
  required int ongoingCount,
  required int attentionCount,
  required gigpb.GigWorkflowState state,
  required bool requiresAttention,
  required int updatedAtMs,
}) {
  return chatpb.ConversationWorkflowSummary(
    liveWorkflowCount: liveCount,
    ongoingWorkflowCount: ongoingCount,
    attentionWorkflowCount: attentionCount,
    topWorkflowState: state,
    topRequiresAttention: requiresAttention,
    topUpdatedAt: Int64(updatedAtMs),
  );
}

Widget _wrapInbox({
  required _TestInboxStateNotifier notifier,
  required AuthState authState,
}) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const InboxScreen()),
    ],
  );

  return ProviderScope(
    overrides: [
      inboxStateNotifierProvider.overrideWith(() => notifier),
      authStateProvider.overrideWith(() => _StaticAuthNotifier(authState)),
    ],
    child: MaterialApp.router(
      theme: AppTheme.lightTheme(const Locale('en', 'IN')),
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

  testWidgets('renders inbox filters and workflow pills', (tester) async {
    final notifier = _TestInboxStateNotifier(
      InboxState(
        filter: InboxFilter.all,
        baseConversations: [
          _conversation(
            id: 'conv-unread',
            otherUserId: 'user-2',
            otherFirstName: 'Alice',
            message: 'Unread thread',
            createdAtMs: 4000,
            unreadCount: 3,
          ),
          _conversation(
            id: 'conv-gigs-aggregate',
            otherUserId: 'user-3',
            otherFirstName: 'Bella',
            message: 'Two gigs live',
            createdAtMs: 3000,
            workflowSummary: _workflowSummary(
              liveCount: 2,
              ongoingCount: 2,
              attentionCount: 1,
              state: gigpb
                  .GigWorkflowState
                  .GIG_WORKFLOW_STATE_COMPLETION_REQUESTED,
              requiresAttention: true,
              updatedAtMs: 3000,
            ),
          ),
          _conversation(
            id: 'conv-gigs-single',
            otherUserId: 'user-4',
            otherFirstName: 'Cara',
            message: 'Single gig live',
            createdAtMs: 2000,
            workflowSummary: _workflowSummary(
              liveCount: 1,
              ongoingCount: 1,
              attentionCount: 0,
              state: gigpb.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS,
              requiresAttention: false,
              updatedAtMs: 2000,
            ),
          ),
        ],
        baseUnreadCounts: const {
          'conv-unread': 3,
          'conv-gigs-aggregate': 0,
          'conv-gigs-single': 0,
        },
      ),
    );

    final authState = AuthState(
      status: AuthStatus.authenticated,
      user: User(id: 'viewer-1'),
      onboardingCompleted: true,
    );

    await tester.pumpWidget(
      _wrapInbox(notifier: notifier, authState: authState),
    );
    await tester.pumpAndSettle();

    expect(find.text('All'), findsOneWidget);
    expect(find.text('Unread'), findsOneWidget);
    expect(find.text('Gigs'), findsOneWidget);

    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Bella'), findsOneWidget);
    expect(find.text('Cara'), findsOneWidget);
    expect(find.text('2 active gigs'), findsOneWidget);
    expect(find.text('In progress'), findsOneWidget);

    await tester.tap(find.text('Unread'));
    await tester.pump();

    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Bella'), findsNothing);
    expect(find.text('Cara'), findsNothing);

    await tester.tap(find.text('Gigs'));
    await tester.pump();

    expect(find.text('Alice'), findsNothing);
    expect(find.text('Bella'), findsOneWidget);
    expect(find.text('Cara'), findsOneWidget);
    expect(find.text('2 active gigs'), findsOneWidget);
    expect(find.text('In progress'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    VisibilityDetectorController.instance.notifyNow();
    await tester.pump();
  });
}
