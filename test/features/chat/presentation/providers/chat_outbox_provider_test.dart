import 'dart:async';
import 'dart:io';

import 'package:connectrpc/connect.dart' as connect;
import 'package:drift/native.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/core/services/background_media_queue.dart';
import 'package:vihi/features/chat/data/repositories/chat_repository.dart';
import 'package:vihi/features/chat/domain/entities/chat_message.dart';
import 'package:vihi/features/chat/presentation/providers/chat_outbox_provider.dart';
import 'package:vihi/features/chat/presentation/providers/inbox_state_notifier.dart';
import 'package:vihi/shared/providers/auth_state_provider.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;
import 'package:vihi_api/user/v1/user.pb.dart';

class _NoopTransport implements connect.Transport {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StaticAuthNotifier extends AuthStateNotifier {
  _StaticAuthNotifier(this._state);

  final AuthState _state;

  @override
  Future<AuthState> build() async => _state;
}

class _StubInboxStateNotifier extends InboxStateNotifier {
  @override
  Future<InboxState> build() async => const InboxState();
}

class _SendCall {
  const _SendCall({
    required this.conversationId,
    required this.content,
    required this.messageType,
    this.mediaUrl,
    this.mediaThumbnailUrl,
    this.contentShareId,
    this.profileShareUserId,
    this.mediaMetadata,
  });

  final String conversationId;
  final String content;
  final chatpb.MessageType messageType;
  final String? mediaUrl;
  final String? mediaThumbnailUrl;
  final String? contentShareId;
  final String? profileShareUserId;
  final Map<String, String>? mediaMetadata;
}

class _FakeChatRepository extends ChatRepository {
  _FakeChatRepository() : super(_NoopTransport());

  final List<String> resolvedOtherUserIds = <String>[];
  final List<_SendCall> sendCalls = <_SendCall>[];
  final List<String> initiatedUploadFilenames = <String>[];
  final List<String> confirmedUploadIds = <String>[];

  Completer<void>? sendHold;
  int sendFailuresRemaining = 0;
  String sendFailureMessage = 'network timeout';
  Uri? uploadUri;
  String uploadId = 'upload-1';
  String confirmedMediaUrl = 'https://cdn.example.com/file.pdf';
  String confirmedThumbnailUrl = '';

  @override
  Future<ChatResult<chatpb.GetConversationsResponse>> getConversations({
    int page = 1,
    int pageSize = 20,
    bool unreadOnly = false,
    chatpb.ConversationListScope scope =
        chatpb.ConversationListScope.CONVERSATION_LIST_SCOPE_ALL,
  }) async {
    return ChatResult.success(chatpb.GetConversationsResponse());
  }

  @override
  Future<ChatResult<chatpb.GetUnreadCountsResponse>> getUnreadCounts() async {
    return ChatResult.success(chatpb.GetUnreadCountsResponse());
  }

  @override
  Future<ChatResult<chatpb.GetOrCreateConversationResponse>>
  getOrCreateConversation(String otherUserId) async {
    resolvedOtherUserIds.add(otherUserId);
    return ChatResult.success(
      chatpb.GetOrCreateConversationResponse(
        conversation: chatpb.Conversation(id: 'conv-$otherUserId'),
      ),
    );
  }

  @override
  Future<ChatResult<chatpb.InitiateMediaUploadResponse>> initiateMediaUpload({
    required String filename,
    required int fileSize,
    required String contentType,
    required chatpb.MessageType messageType,
  }) async {
    initiatedUploadFilenames.add(filename);
    return ChatResult.success(
      chatpb.InitiateMediaUploadResponse(
        uploadId: uploadId,
        uploadUrl: uploadUri.toString(),
        headers: const <String, String>{},
      ),
    );
  }

  @override
  Future<ChatResult<chatpb.ConfirmMediaUploadResponse>> confirmMediaUpload({
    required String uploadId,
    required String etag,
  }) async {
    confirmedUploadIds.add(uploadId);
    return ChatResult.success(
      chatpb.ConfirmMediaUploadResponse(
        mediaUrl: confirmedMediaUrl,
        thumbnailUrl: confirmedThumbnailUrl,
      ),
    );
  }

  @override
  Future<ChatResult<chatpb.SendMessageResponse>> sendMessage({
    required String conversationId,
    required String content,
    chatpb.MessageType messageType = chatpb.MessageType.MESSAGE_TYPE_TEXT,
    String? mediaUrl,
    String? mediaThumbnailUrl,
    String? contentShareId,
    String? profileShareUserId,
    Map<String, String>? mediaMetadata,
  }) async {
    sendCalls.add(
      _SendCall(
        conversationId: conversationId,
        content: content,
        messageType: messageType,
        mediaUrl: mediaUrl,
        mediaThumbnailUrl: mediaThumbnailUrl,
        contentShareId: contentShareId,
        profileShareUserId: profileShareUserId,
        mediaMetadata: mediaMetadata,
      ),
    );
    await sendHold?.future;
    if (sendFailuresRemaining > 0) {
      sendFailuresRemaining--;
      return ChatResult.failure(sendFailureMessage);
    }
    return ChatResult.success(
      chatpb.SendMessageResponse(
        message: chatpb.Message(
          id: 'srv-${sendCalls.length}',
          conversationId: conversationId,
          senderId: 'viewer-1',
          content: content,
          messageType: messageType,
          mediaUrl: mediaUrl ?? '',
          mediaThumbnailUrl: mediaThumbnailUrl ?? '',
          contentShareId: contentShareId ?? '',
          profileShareUserId: profileShareUserId ?? '',
          mediaMetadata: mediaMetadata ?? const <String, String>{},
          createdAt: Int64(DateTime.now().millisecondsSinceEpoch),
          updatedAt: Int64(DateTime.now().millisecondsSinceEpoch),
          conversationSeq: Int64(sendCalls.length),
        ),
      ),
    );
  }
}

class _UploadServer {
  _UploadServer._(this._server);

  final HttpServer _server;
  int requestCount = 0;

  Uri get uri => Uri.parse('http://127.0.0.1:${_server.port}/upload');

  static Future<_UploadServer> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final uploadServer = _UploadServer._(server);
    server.listen((request) async {
      uploadServer.requestCount++;
      await request.drain<void>();
      request.response.headers.set('etag', 'unit-test-etag');
      request.response.statusCode = HttpStatus.ok;
      await request.response.close();
    });
    return uploadServer;
  }

  Future<void> close() => _server.close(force: true);
}

ProviderContainer _buildContainer({
  required AppDatabase database,
  required _FakeChatRepository repository,
  required Stream<void> connectivityRestored,
}) {
  return ProviderContainer(
    overrides: [
      authStateProvider.overrideWith(
        () => _StaticAuthNotifier(
          AuthState(
            status: AuthStatus.authenticated,
            user: User(id: 'viewer-1', username: 'viewer'),
          ),
        ),
      ),
      inboxStateNotifierProvider.overrideWith(() => _StubInboxStateNotifier()),
      chatRepositoryProvider.overrideWith((ref) => repository),
      chatOutboxServiceProvider.overrideWith((ref) {
        final service = ChatOutboxService(
          ref: ref,
          ownerUserId: 'viewer-1',
          database: database,
          repository: repository,
          onConnectivityRestored: connectivityRestored,
        );
        ref.onDispose(() => service.dispose());
        return service;
      }),
    ],
  );
}

Future<void> _waitFor(
  bool Function() predicate, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!predicate()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('Timed out waiting for predicate.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  group('ChatOutboxService', () {
    late AppDatabase database;
    late _FakeChatRepository repository;
    late StreamController<void> connectivityRestored;
    late ProviderContainer container;

    setUp(() async {
      database = AppDatabase.forTesting(NativeDatabase.memory());
      repository = _FakeChatRepository();
      connectivityRestored = StreamController<void>.broadcast();
      container = _buildContainer(
        database: database,
        repository: repository,
        connectivityRestored: connectivityRestored.stream,
      );
      await BackgroundMediaQueue.instance.reset(cancelActive: true);
    });

    tearDown(() async {
      container.dispose();
      await connectivityRestored.close();
      await BackgroundMediaQueue.instance.reset(cancelActive: true);
      await database.close();
    });

    test('trims text and drops whitespace-only messages', () async {
      final service = container.read(chatOutboxServiceProvider)!;

      final blank = await service.queueMessage(
        type: MessageType.text,
        conversationId: 'conv-1',
        content: '   ',
      );
      expect(blank, isNull);
      expect(repository.sendCalls, isEmpty);

      final localMessageId = await service.queueMessage(
        type: MessageType.text,
        conversationId: 'conv-1',
        content: '  hello world  ',
      );
      expect(localMessageId, isNotNull);

      await _waitFor(() => repository.sendCalls.length == 1);
      expect(repository.sendCalls.single.content, 'hello world');
    });

    test(
      'resolves direct chats by otherUserId and projects pending messages',
      () async {
        final service = container.read(chatOutboxServiceProvider)!;
        repository.sendHold = Completer<void>();
        final projectedSub = container.listen(
          chatOutboxProjectedMessagesProvider('u:peer-2'),
          (_, _) {},
          fireImmediately: true,
        );
        addTearDown(projectedSub.close);

        await service.queueMessage(
          type: MessageType.text,
          otherUserId: 'peer-2',
          content: '  hey there  ',
        );

        await _waitFor(
          () => repository.resolvedOtherUserIds.contains('peer-2'),
        );
        await _waitFor(
          () =>
              projectedSub.read().whenOrNull(data: (value) => value.length) ==
              1,
        );
        final projected = projectedSub.read().whenOrNull(
          data: (value) => value,
        );
        expect(projected?.single.text, 'hey there');

        repository.sendHold?.complete();
        await _waitFor(() => repository.sendCalls.length == 1);
        expect(repository.sendCalls.single.conversationId, 'conv-peer-2');
        expect(repository.sendCalls.single.content, 'hey there');
      },
    );

    test('retryLocalMessage requeues retryable send failures', () async {
      final service = container.read(chatOutboxServiceProvider)!;
      repository.sendFailuresRemaining = 1;

      final localMessageId = await service.queueMessage(
        type: MessageType.text,
        conversationId: 'conv-retry',
        content: '  retry me  ',
      );
      expect(localMessageId, isNotNull);
      final localId = localMessageId!;

      await _waitFor(() => repository.sendCalls.length == 1);
      await _waitFor(() => repository.sendCalls.length == 1);
      while (true) {
        final entry = await database.chatOutboxDao.findByLocalMessageId(
          'viewer-1',
          localId,
        );
        if (entry?.status == 'retry_waiting') {
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }

      await service.retryLocalMessage(localId);
      await _waitFor(() => repository.sendCalls.length == 2);
      final entry = await database.chatOutboxDao.findByLocalMessageId(
        'viewer-1',
        localId,
      );
      expect(entry, isNull);
      expect(repository.sendCalls.last.content, 'retry me');
    });

    test('uploads files before sending trimmed caption', () async {
      final uploadServer = await _UploadServer.start();
      addTearDown(uploadServer.close);
      repository.uploadUri = uploadServer.uri;
      repository.confirmedMediaUrl =
          'https://cdn.example.com/contracts/doc.pdf';

      final tempDir = await Directory.systemTemp.createTemp('chat-outbox-test');
      addTearDown(() => tempDir.delete(recursive: true));
      final file = File('${tempDir.path}/doc.pdf');
      await file.writeAsString('contract-data');

      final service = container.read(chatOutboxServiceProvider)!;
      await service.queueMessage(
        type: MessageType.file,
        conversationId: 'conv-file',
        content: '  contract attached  ',
        localFilePath: file.path,
        uploadFilename: 'doc.pdf',
        uploadContentType: 'application/pdf',
        mediaMetadata: const <String, String>{
          'original_filename': 'doc.pdf',
          'content_type': 'application/pdf',
          'file_size': '13',
        },
      );

      await _waitFor(() => repository.sendCalls.length == 1);
      expect(uploadServer.requestCount, 1);
      expect(repository.initiatedUploadFilenames, ['doc.pdf']);
      expect(repository.confirmedUploadIds, ['upload-1']);
      expect(repository.sendCalls.single.content, 'contract attached');
      expect(
        repository.sendCalls.single.mediaUrl,
        'https://cdn.example.com/contracts/doc.pdf',
      );
    });
  });
}
