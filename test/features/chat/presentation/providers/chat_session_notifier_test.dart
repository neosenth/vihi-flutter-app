import 'dart:async';

import 'package:connectrpc/connect.dart' as connect;
import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/data/repositories/chat_repository.dart';
import 'package:vihi/features/chat/domain/entities/chat_message.dart';
import 'package:vihi/features/chat/presentation/providers/chat_outbox_provider.dart';
import 'package:vihi/features/chat/presentation/providers/chat_providers.dart';
import 'package:vihi/features/chat/presentation/providers/chat_session_notifier.dart';
import 'package:vihi/features/gig/data/repositories/gig_repository.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigpb;
import 'package:vihi_api/user/v1/user.pb.dart';

chatpb.ConversationWorkflowView _activeWorkflowView(String workflowId) {
  return chatpb.ConversationWorkflowView(
    conversationId: 'conv-1',
    workflowInstanceId: workflowId,
    viewerId: 'viewer-1',
    workflowVersion: Int64(3),
    updatedAt: Int64(1700000000000),
    ribbonItem: gigpb.WorkflowRibbonItem(
      workflowInstanceId: workflowId,
      stateLabel: 'Awaiting worker start',
      title: 'MacBook repair',
      requiresAttention: true,
      isTerminal: false,
    ),
    detailCard: gigpb.WorkflowCard(
      workflowInstanceId: workflowId,
      title: 'Awaiting worker start',
      body: 'Worker can request start from the latest card.',
      stateLabel: 'Awaiting worker start',
      version: Int64(3),
      isTerminal: false,
      actions: [
        gigpb.WorkflowAction(
          actionType: gigpb
              .GigWorkflowActionType
              .GIG_WORKFLOW_ACTION_TYPE_REQUEST_START,
          label: 'Request Start',
        ),
      ],
    ),
  );
}

chatpb.ConversationWorkflowView _completedReviewPendingView(String workflowId) {
  return chatpb.ConversationWorkflowView(
    conversationId: 'conv-1',
    workflowInstanceId: workflowId,
    viewerId: 'viewer-1',
    workflowVersion: Int64(8),
    updatedAt: Int64(1700000005000),
    ribbonItem: gigpb.WorkflowRibbonItem(
      workflowInstanceId: workflowId,
      stateLabel: 'Completed',
      title: 'Balcony cleanup',
      requiresAttention: true,
      isTerminal: true,
      primaryAction: gigpb.WorkflowAction(
        actionType: gigpb
            .GigWorkflowActionType
            .GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW,
        label: 'Rate and Review',
      ),
    ),
    detailCard: gigpb.WorkflowCard(
      workflowInstanceId: workflowId,
      title: 'Gig completed',
      body: 'This gig was completed successfully. Add your rating and review.',
      stateLabel: 'Completed',
      version: Int64(8),
      isTerminal: true,
      actions: [
        gigpb.WorkflowAction(
          actionType: gigpb
              .GigWorkflowActionType
              .GIG_WORKFLOW_ACTION_TYPE_RATE_AND_REVIEW,
          label: 'Rate and Review',
        ),
      ],
    ),
  );
}

chatpb.ConversationWorkflowView _completedInformationalView(String workflowId) {
  return chatpb.ConversationWorkflowView(
    conversationId: 'conv-1',
    workflowInstanceId: workflowId,
    viewerId: 'viewer-1',
    workflowVersion: Int64(9),
    updatedAt: Int64(1700000006000),
    ribbonItem: gigpb.WorkflowRibbonItem(
      workflowInstanceId: workflowId,
      stateLabel: 'Completed',
      title: 'Finished job',
      isTerminal: true,
    ),
    detailCard: gigpb.WorkflowCard(
      workflowInstanceId: workflowId,
      title: 'Gig completed',
      stateLabel: 'Completed',
      version: Int64(9),
      isTerminal: true,
    ),
  );
}

chatpb.Message _workflowEventMessage(String workflowId) {
  return chatpb.Message(
    id: 'event-$workflowId',
    conversationId: 'conv-1',
    senderId: 'poster-1',
    messageType: chatpb.MessageType.MESSAGE_TYPE_WORKFLOW_EVENT,
    workflowInstanceId: workflowId,
    workflowEventId: 'evt-$workflowId',
    workflowVersion: Int64(3),
    workflowEventType: 'workflow.worker_hired',
    conversationSeq: Int64(11),
    visibleToUserId: 'viewer-1',
    createdAt: Int64(1700000004000),
    updatedAt: Int64(1700000004000),
    workflowCardSnapshot: gigpb.WorkflowCard(
      workflowInstanceId: workflowId,
      title: 'Worker hired',
      body: 'The poster hired this quoter for the gig.',
      stateLabel: 'Awaiting worker start',
      version: Int64(3),
      gigTitle: 'MacBook repair',
    ),
  );
}

gigpb.GetWorkflowSnapshotResponse _workflowSnapshotResponse(String workflowId) {
  return gigpb.GetWorkflowSnapshotResponse(
    snapshot: gigpb.WorkflowSnapshot(
      ribbonItem: gigpb.WorkflowRibbonItem(
        workflowInstanceId: workflowId,
        conversationId: 'conv-1',
        gigId: 'gig-1',
        quoteId: 'quote-1',
        viewerRole: gigpb.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_WORKER,
        workflowState:
            gigpb.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_WORKER_START,
        version: Int64(3),
        title: 'MacBook repair',
        stateLabel: 'Awaiting worker start',
        requiresAttention: true,
      ),
      cards: [
        gigpb.WorkflowCard(
          workflowInstanceId: workflowId,
          conversationId: 'conv-1',
          gigId: 'gig-1',
          quoteId: 'quote-1',
          viewerRole:
              gigpb.GigWorkflowViewerRole.GIG_WORKFLOW_VIEWER_ROLE_WORKER,
          workflowState:
              gigpb.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_WORKER_START,
          version: Int64(3),
          title: 'MacBook repair',
          body: 'Request start when you are ready.',
          stateLabel: 'Awaiting worker start',
          actions: [
            gigpb.WorkflowAction(
              actionType: gigpb
                  .GigWorkflowActionType
                  .GIG_WORKFLOW_ACTION_TYPE_REQUEST_START,
              label: 'Request Start',
            ),
          ],
          isTerminal: false,
        ),
      ],
    ),
    conversationId: 'conv-1',
  );
}

class _FakeTransport implements connect.Transport {
  @override
  Future<connect.StreamResponse<I, O>> stream<
    I extends Object,
    O extends Object
  >(connect.Spec<I, O> spec, Stream<I> input, [connect.CallOptions? options]) {
    throw UnimplementedError();
  }

  @override
  Future<connect.UnaryResponse<I, O>> unary<I extends Object, O extends Object>(
    connect.Spec<I, O> spec,
    I input, [
    connect.CallOptions? options,
  ]) {
    throw UnimplementedError();
  }
}

class _FakeChatRepository extends ChatRepository {
  _FakeChatRepository({
    ChatResult<chatpb.GetConversationWorkflowViewsResponse>?
    workflowViewsResult,
    ChatResult<chatpb.GetMessagesResponse>? messagesResult,
  }) : _workflowViewsResult =
           workflowViewsResult ??
           ChatResult.success(chatpb.GetConversationWorkflowViewsResponse()),
       _messagesResult =
           messagesResult ?? ChatResult.success(chatpb.GetMessagesResponse()),
       super(_FakeTransport());

  int workflowViewsCalls = 0;
  int getMessagesCalls = 0;
  final ChatResult<chatpb.GetConversationWorkflowViewsResponse>
  _workflowViewsResult;
  final ChatResult<chatpb.GetMessagesResponse> _messagesResult;

  @override
  Future<ChatResult<chatpb.GetConversationWorkflowViewsResponse>>
  getConversationWorkflowViews(String conversationId) async {
    workflowViewsCalls++;
    return _workflowViewsResult;
  }

  @override
  Future<ChatResult<chatpb.GetMessagesResponse>> getMessages(
    String conversationId, {
    int page = 1,
    int pageSize = 50,
  }) async {
    getMessagesCalls++;
    return _messagesResult;
  }
}

class _FakeGigRepository extends GigRepository {
  _FakeGigRepository({
    GigResult<gigpb.GetWorkflowSnapshotResponse>? snapshotResult,
  }) : _snapshotResult =
           snapshotResult ??
           GigResult.success(gigpb.GetWorkflowSnapshotResponse()),
       super(_FakeTransport());

  final List<String> snapshotRequests = <String>[];
  final GigResult<gigpb.GetWorkflowSnapshotResponse> _snapshotResult;

  @override
  Future<GigResult<gigpb.GetWorkflowSnapshotResponse>> getWorkflowSnapshot(
    String workflowInstanceId,
  ) async {
    snapshotRequests.add(workflowInstanceId);
    return _snapshotResult;
  }
}

class _StaticAuthNotifier extends AuthStateNotifier {
  _StaticAuthNotifier(this._state);

  final AuthState _state;

  @override
  Future<AuthState> build() async => _state;
}

ProviderContainer _buildContainer({
  required _FakeChatRepository chatRepository,
  _FakeGigRepository? gigRepository,
}) {
  return ProviderContainer(
    overrides: [
      chatRepositoryProvider.overrideWith((ref) => chatRepository),
      chatOutboxServiceProvider.overrideWith((ref) => null),
      gigRepositoryProvider.overrideWith(
        (ref) => gigRepository ?? _FakeGigRepository(),
      ),
      chatStreamConnectionProvider.overrideWith((ref) => null),
      authStateProvider.overrideWith(
        () => _StaticAuthNotifier(
          AuthState(
            status: AuthStatus.authenticated,
            user: User(id: 'viewer-1', username: 'viewer'),
          ),
        ),
      ),
    ],
  );
}

Future<void> _drainAsyncWork() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(const Duration(milliseconds: 10));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('keeps active and review-pending workflow views in ribbon state', () {
    final state = ChatSessionState(
      workflowViews: [
        _activeWorkflowView('wf-1'),
        _completedReviewPendingView('wf-2'),
        _completedInformationalView('wf-3'),
      ],
    );

    expect(
      state.activeWorkflowViews.map((view) => view.workflowInstanceId),
      unorderedEquals(['wf-1', 'wf-2']),
    );
  });

  test(
    'loadWorkflowViews keeps locally recovered workflow views when revalidation is empty',
    () async {
      final chatRepository = _FakeChatRepository(
        workflowViewsResult: ChatResult.success(
          chatpb.GetConversationWorkflowViewsResponse(),
        ),
      );
      final container = _buildContainer(chatRepository: chatRepository);
      addTearDown(container.dispose);
      final provider = chatSessionNotifierProvider('c:conv-1');
      final subscription = container.listen(provider, (previous, next) {});
      addTearDown(subscription.close);

      final notifier = container.read(provider.notifier);
      notifier.mergeWorkflowView(_activeWorkflowView('wf-1'));

      await notifier.loadWorkflowViews(force: true);

      final state = container.read(provider);
      expect(state.workflowViews, hasLength(1));
      expect(state.workflowViews.single.workflowInstanceId, equals('wf-1'));
      expect(
        container.read(chatWorkflowViewsCacheProvider)['conv-1'],
        hasLength(1),
      );
      expect(chatRepository.workflowViewsCalls, equals(1));
    },
  );

  test(
    'missing workflow views self-heal from workflow event messages via snapshot fallback',
    () async {
      final chatRepository = _FakeChatRepository(
        messagesResult: ChatResult.success(
          chatpb.GetMessagesResponse(messages: [_workflowEventMessage('wf-1')]),
        ),
      );
      final gigRepository = _FakeGigRepository(
        snapshotResult: GigResult.success(_workflowSnapshotResponse('wf-1')),
      );
      final container = _buildContainer(
        chatRepository: chatRepository,
        gigRepository: gigRepository,
      );
      addTearDown(container.dispose);
      final provider = chatSessionNotifierProvider('c:conv-1');
      final subscription = container.listen(provider, (previous, next) {});
      addTearDown(subscription.close);

      final notifier = container.read(provider.notifier);
      notifier.loadMessagesFromApi();
      await _drainAsyncWork();

      final state = container.read(provider);
      expect(chatRepository.getMessagesCalls, equals(1));
      expect(gigRepository.snapshotRequests, equals(['wf-1']));
      expect(state.workflowViews, hasLength(1));
      expect(state.workflowViews.single.workflowInstanceId, equals('wf-1'));
    },
  );

  test(
    'reconcileOutgoingMessageWithServerMessage replaces optimistic outgoing message with persisted server message',
    () async {
      final chatRepository = _FakeChatRepository();
      final container = _buildContainer(chatRepository: chatRepository);
      addTearDown(container.dispose);
      final provider = chatSessionNotifierProvider('c:conv-1');
      final subscription = container.listen(provider, (previous, next) {});
      addTearDown(subscription.close);

      final notifier = container.read(provider.notifier);
      final optimistic = ChatMessage(
        text: 'hello there',
        isMe: true,
        time: DateTime.fromMillisecondsSinceEpoch(1700000000000),
        type: MessageType.text,
      );
      notifier.appendOutgoingMessage(optimistic);

      notifier.reconcileOutgoingMessageWithServerMessage(
        optimistic: optimistic,
        serverMessage: chatpb.Message(
          id: 'msg-1',
          conversationId: 'conv-1',
          senderId: 'viewer-1',
          content: 'hello there',
          messageType: chatpb.MessageType.MESSAGE_TYPE_TEXT,
          createdAt: Int64(1700000000100),
          updatedAt: Int64(1700000000100),
          conversationSeq: Int64(42),
        ),
      );

      final state = container.read(provider);
      expect(state.messages, hasLength(1));
      expect(state.messages.single.id, equals('msg-1'));
      expect(state.messages.single.isPersisted, isTrue);
      expect(state.messages.single.conversationSeq, equals(42));
    },
  );
}
