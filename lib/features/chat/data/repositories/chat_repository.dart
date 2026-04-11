import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fixnum/fixnum.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart';
import 'package:vihi_api/chat/v1/chat.connect.client.dart';
import 'package:vihi_api/common/v1/pagination.pb.dart' as common;

import '../../../../core/network/api_client.dart';

/// Result wrapper for chat operations
class ChatResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  ChatResult.success(this.data) : error = null, isSuccess = true;
  ChatResult.failure(this.error) : data = null, isSuccess = false;
}

/// Repository for chat conversations and messages (chat.v1.ChatService).
/// Requires vihi_api to export chat/v1 (see vihi-gen-dart).
class ChatRepository {
  final Transport _transport;
  final Map<String, Future<ChatResult<GetOrCreateConversationResponse>>>
  _inFlightDirectConversationRequests = {};

  ChatRepository(this._transport);

  ChatServiceClient get _client => ChatServiceClient(_transport);

  /// Fetch conversations for the current user (gateway sets X-User-ID from JWT).
  Future<ChatResult<GetConversationsResponse>> getConversations({
    int page = 1,
    int pageSize = 20,
    bool unreadOnly = false,
    ConversationListScope scope =
        ConversationListScope.CONVERSATION_LIST_SCOPE_ALL,
  }) async {
    try {
      final req = GetConversationsRequest(
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
        unreadOnly: unreadOnly,
        scope: scope,
      );
      final response = await _client.getConversations(req);
      return ChatResult.success(response);
    } on ConnectException catch (e) {
      return ChatResult.failure(e.message);
    } catch (e) {
      return ChatResult.failure(e.toString());
    }
  }

  /// Get a single conversation by its ID.
  Future<ChatResult<GetConversationResponse>> getConversation(
    String conversationId,
  ) async {
    try {
      final req = GetConversationRequest(conversationId: conversationId);
      final response = await _client.getConversation(req);
      return ChatResult.success(response);
    } on ConnectException catch (e) {
      return ChatResult.failure(e.message);
    } catch (e) {
      return ChatResult.failure(e.toString());
    }
  }

  /// Get or create a direct conversation with [otherUserId].
  Future<ChatResult<GetOrCreateConversationResponse>> getOrCreateConversation(
    String otherUserId,
  ) async {
    final normalizedOtherUserId = otherUserId.trim();
    if (normalizedOtherUserId.isEmpty) {
      return ChatResult<GetOrCreateConversationResponse>.failure(
        'otherUserId is required',
      );
    }

    final inFlight = _inFlightDirectConversationRequests[normalizedOtherUserId];
    if (inFlight != null) {
      return inFlight;
    }

    final Future<ChatResult<GetOrCreateConversationResponse>>
    request = () async {
      try {
        final req = GetOrCreateConversationRequest(
          otherUserId: normalizedOtherUserId,
        );
        final response = await _client.getOrCreateConversation(req);
        return ChatResult<GetOrCreateConversationResponse>.success(response);
      } on ConnectException catch (e) {
        return ChatResult<GetOrCreateConversationResponse>.failure(e.message);
      } catch (e) {
        return ChatResult<GetOrCreateConversationResponse>.failure(
          e.toString(),
        );
      }
    }();

    _inFlightDirectConversationRequests[normalizedOtherUserId] = request;
    try {
      return await request;
    } finally {
      _inFlightDirectConversationRequests.remove(normalizedOtherUserId);
    }
  }

  /// Load messages for a conversation.
  Future<ChatResult<GetMessagesResponse>> getMessages(
    String conversationId, {
    int page = 1,
    int pageSize = 50,
  }) async {
    try {
      final req = GetMessagesRequest(
        conversationId: conversationId,
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
      );
      final response = await _client.getMessages(req);
      return ChatResult.success(response);
    } on ConnectException catch (e) {
      return ChatResult.failure(e.message);
    } catch (e) {
      return ChatResult.failure(e.toString());
    }
  }

  /// Load the chat-owned workflow views for a conversation.
  Future<ChatResult<GetConversationWorkflowViewsResponse>>
  getConversationWorkflowViews(String conversationId) async {
    try {
      final req = GetConversationWorkflowViewsRequest(
        conversationId: conversationId,
      );
      final response = await _client.getConversationWorkflowViews(req);
      return ChatResult.success(response);
    } on ConnectException catch (e) {
      return ChatResult.failure(e.message);
    } catch (e) {
      return ChatResult.failure(e.toString());
    }
  }

  /// List deduplicated shared content items in a conversation.
  Future<ChatResult<ListConversationSharedContentsResponse>>
  listConversationSharedContents({
    required String conversationId,
    int page = 1,
    int pageSize = 20,
    String? pivotContentId,
  }) async {
    try {
      final req = ListConversationSharedContentsRequest(
        conversationId: conversationId,
        pagination: common.PaginationRequest(page: page, pageSize: pageSize),
        pivotContentId: pivotContentId ?? '',
      );
      final response = await _client.listConversationSharedContents(req);
      return ChatResult.success(response);
    } on ConnectException catch (e) {
      return ChatResult.failure(e.message);
    } catch (e) {
      return ChatResult.failure(e.toString());
    }
  }

  static const int maxMessageContentLength = 4000;

  /// Send a message. For shared content use [messageType] MESSAGE_TYPE_CONTENT_SHARE and [contentShareId].
  Future<ChatResult<SendMessageResponse>> sendMessage({
    required String conversationId,
    required String content,
    MessageType messageType = MessageType.MESSAGE_TYPE_TEXT,
    String? mediaUrl,
    String? mediaThumbnailUrl,
    String? contentShareId,
    String? profileShareUserId,
    Map<String, String>? mediaMetadata,
  }) async {
    try {
      final safeContent = content.length > maxMessageContentLength
          ? content.substring(0, maxMessageContentLength)
          : content;
      final req = SendMessageRequest(
        conversationId: conversationId,
        content: safeContent,
        messageType: messageType,
        mediaUrl: mediaUrl ?? '',
        mediaThumbnailUrl: mediaThumbnailUrl ?? '',
        mediaMetadata: mediaMetadata ?? const {},
        contentShareId: contentShareId ?? '',
        profileShareUserId: profileShareUserId ?? '',
      );
      final response = await _client.sendMessage(req);
      return ChatResult.success(response);
    } on ConnectException catch (e) {
      return ChatResult.failure(e.message);
    } catch (e) {
      return ChatResult.failure(e.toString());
    }
  }

  /// Mark messages as read.
  Future<ChatResult<MarkAsReadResponse>> markAsRead({
    required String conversationId,
    String? messageId,
  }) async {
    try {
      final req = MarkAsReadRequest(
        conversationId: conversationId,
        messageId: messageId ?? '',
      );
      final response = await _client.markAsRead(req);
      return ChatResult.success(response);
    } on ConnectException catch (e) {
      return ChatResult.failure(e.message);
    } catch (e) {
      return ChatResult.failure(e.toString());
    }
  }

  /// Unread counts per conversation.
  Future<ChatResult<GetUnreadCountsResponse>> getUnreadCounts() async {
    try {
      final req = GetUnreadCountsRequest();
      final response = await _client.getUnreadCounts(req);
      return ChatResult.success(response);
    } on ConnectException catch (e) {
      return ChatResult.failure(e.message);
    } catch (e) {
      return ChatResult.failure(e.toString());
    }
  }

  /// Delete a conversation for the current user.
  Future<ChatResult<DeleteConversationResponse>> deleteConversation(
    String conversationId,
  ) async {
    try {
      final req = DeleteConversationRequest(conversationId: conversationId);
      final response = await _client.deleteConversation(req);
      return ChatResult.success(response);
    } on ConnectException catch (e) {
      return ChatResult.failure(e.message);
    } catch (e) {
      return ChatResult.failure(e.toString());
    }
  }

  /// Opens the bidirectional MessageStream. Pass an input stream (e.g. empty or broadcast for receive-only).
  /// Returns the server stream of ChatEvents. Caller must listen and handle reconnection.
  Stream<ChatEvent> openMessageStream(
    Stream<ChatEvent> request, {
    AbortSignal? signal,
  }) {
    return _client.messageStream(request, signal: signal);
  }

  /// Request a presigned URL for uploading chat media (image, video, file).
  /// Returns upload_id, upload_url, headers, and expires_at. Call [confirmMediaUpload] after PUT.
  Future<ChatResult<InitiateMediaUploadResponse>> initiateMediaUpload({
    required String filename,
    required int fileSize,
    required String contentType,
    required MessageType messageType,
  }) async {
    try {
      final req = InitiateMediaUploadRequest(
        filename: filename,
        fileSize: Int64(fileSize),
        contentType: contentType,
        messageType: messageType,
      );
      final response = await _client.initiateMediaUpload(req);
      return ChatResult.success(response);
    } on ConnectException catch (e) {
      return ChatResult.failure(e.message);
    } catch (e) {
      return ChatResult.failure(e.toString());
    }
  }

  /// Confirm a completed upload and get the public media URL. Call after PUT to presigned URL.
  Future<ChatResult<ConfirmMediaUploadResponse>> confirmMediaUpload({
    required String uploadId,
    required String etag,
  }) async {
    try {
      final req = ConfirmMediaUploadRequest(uploadId: uploadId, etag: etag);
      final response = await _client.confirmMediaUpload(req);
      return ChatResult.success(response);
    } on ConnectException catch (e) {
      return ChatResult.failure(e.message);
    } catch (e) {
      return ChatResult.failure(e.toString());
    }
  }
}

/// Provider for ChatRepository
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final transport = ref.watch(transportProvider);
  return ChatRepository(transport);
});
