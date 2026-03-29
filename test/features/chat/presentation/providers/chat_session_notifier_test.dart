import 'dart:async';

import 'package:connectrpc/connect.dart' as connect;
import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/data/repositories/chat_repository.dart';
import 'package:vihi/features/chat/domain/entities/chat_message.dart';
import 'package:vihi/features/chat/presentation/providers/chat_session_notifier.dart';
import 'package:vihi/features/chat/presentation/providers/chat_providers.dart';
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
      body: 'Worker can request start from the live bubble.',
      stateLabel: 'Awaiting worker start',
      version: Int64(3),
      isTerminal: false,
    ),
  );
}

chatpb.Message _workflowAnchorMessage(String workflowId) {
  return chatpb.Message(
    id: 'anchor-$workflowId',
    conversationId: 'conv-1',
    senderId: 'poster-1',
    messageType: chatpb.MessageType.MESSAGE_TYPE_WORKFLOW_LIVE_ANCHOR,
    workflowInstanceId: workflowId,
    workflowVersion: Int64(3),
    workflowAnchorKey: 'workflow:$workflowId:viewer:viewer-1:active',
    workflowAnchorKind: 'workflow_live_view',
    visibleToUserId: 'viewer-1',
    createdAt: Int64(1700000004000),
    updatedAt: Int64(1700000004000),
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

  test(
    'creates synthetic live anchors for active workflows without anchors',
    () {
      final state = ChatSessionState(
        messages: [
          ChatMessage(
            id: 'msg-1',
            text: 'Hello',
            isMe: false,
            time: DateTime.fromMillisecondsSinceEpoch(1700000001000),
          ),
        ],
        workflowViews: [_activeWorkflowView('wf-1')],
      );

      expect(state.activeWorkflowViews, hasLength(1));
      expect(state.syntheticWorkflowMessages, hasLength(1));
      expect(
        state.syntheticWorkflowMessages.single.workflowInstanceId,
        equals('wf-1'),
      );
      expect(
        state.syntheticWorkflowMessages.single.type,
        equals(MessageType.workflowLiveAnchor),
      );
      expect(state.syntheticWorkflowMessages.single.isPersisted, isFalse);
    },
  );

  test(
    'does not create synthetic anchors when a persisted live anchor exists',
    () {
      final state = ChatSessionState(
        messages: [
          ChatMessage(
            id: 'anchor-1',
            isMe: false,
            time: DateTime.fromMillisecondsSinceEpoch(1700000002000),
            type: MessageType.workflowLiveAnchor,
            workflowInstanceId: 'wf-1',
          ),
        ],
        workflowViews: [_activeWorkflowView('wf-1')],
      );

      expect(state.syntheticWorkflowMessages, isEmpty);
    },
  );

  test(
    'filters terminal workflow views out of active ribbon and synthetic rows',
    () {
      final terminalView = chatpb.ConversationWorkflowView(
        conversationId: 'conv-1',
        workflowInstanceId: 'wf-2',
        viewerId: 'viewer-1',
        workflowVersion: Int64(5),
        updatedAt: Int64(1700000003000),
        ribbonItem: gigpb.WorkflowRibbonItem(
          workflowInstanceId: 'wf-2',
          stateLabel: 'Completed',
          title: 'Finished job',
          isTerminal: true,
        ),
        detailCard: gigpb.WorkflowCard(
          workflowInstanceId: 'wf-2',
          title: 'Completed',
          stateLabel: 'Completed',
          version: Int64(5),
          isTerminal: true,
        ),
      );
      final state = ChatSessionState(workflowViews: [terminalView]);

      expect(state.activeWorkflowViews, isEmpty);
      expect(state.syntheticWorkflowMessages, isEmpty);
    },
  );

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
    'missing workflow views self-heal from workflow messages via snapshot fallback',
    () async {
      final chatRepository = _FakeChatRepository(
        messagesResult: ChatResult.success(
          chatpb.GetMessagesResponse(
            messages: [_workflowAnchorMessage('wf-1')],
          ),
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
}
