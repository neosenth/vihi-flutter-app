import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;

import '../../../../core/db/app_database.dart';
import '../../../../core/db/daos/chat_outbox_dao.dart';
import '../../../../core/network/network_recovery_notifier.dart';
import '../../../../core/services/background_media_queue.dart';
import '../../../../core/services/image_compression_service.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../video_editor/data/native_export_config.dart';
import '../../../video_editor/data/video_export_service.dart';
import '../../../video_editor/domain/video_editor_composition.dart';
import '../../../video_editor/domain/video_segment.dart';
import '../../data/repositories/chat_repository.dart';
import '../../domain/direct_conversation_dedupe.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/media_export_tracker.dart';
import 'in_app_chat_notification_provider.dart';
import 'inbox_state_notifier.dart';

const String _outboxStatusQueued = 'queued';
const String _outboxStatusActive = 'active';
const String _outboxStatusRetryWaiting = 'retry_waiting';
const String _outboxStatusFailed = 'failed';

const String _outboxStageResolveConversation = 'resolve_conversation';
const String _outboxStageUploadMedia = 'upload_media';
const String _outboxStageUploadThumbnail = 'upload_thumbnail';
const String _outboxStageSend = 'send';

class ChatOutboxSendEvent {
  const ChatOutboxSendEvent({
    required this.localMessageId,
    required this.serverMessage,
    this.conversationId,
    this.otherUserId,
  });

  final String localMessageId;
  final String? conversationId;
  final String? otherUserId;
  final chatpb.Message serverMessage;
}

class ChatOutboxService {
  ChatOutboxService({
    required Ref ref,
    required String ownerUserId,
    required AppDatabase database,
    required ChatRepository repository,
    required Stream<void> onConnectivityRestored,
  }) : _ref = ref,
       _ownerUserId = ownerUserId.trim(),
       _dao = database.chatOutboxDao,
       _repository = repository {
    _connectivitySub = onConnectivityRestored.listen((_) {
      kick();
    });
    unawaited(_bootstrap());
  }

  final Ref _ref;
  final String _ownerUserId;
  final ChatOutboxDao _dao;
  final ChatRepository _repository;
  final Uuid _uuid = const Uuid();

  final StreamController<ChatOutboxSendEvent> _sendEventsController =
      StreamController<ChatOutboxSendEvent>.broadcast();

  StreamSubscription<void>? _connectivitySub;
  Timer? _retryTimer;
  bool _disposed = false;
  bool _processing = false;
  bool _bootstrapped = false;

  Stream<ChatOutboxSendEvent> get sendEvents => _sendEventsController.stream;

  Stream<List<ChatOutboxEntry>> watchEntries() {
    return _dao.watchEntriesForOwner(_ownerUserId);
  }

  Stream<List<ChatMessage>> watchProjectedMessagesForFamilyKey(String familyKey) {
    final parts = _parseSessionKey(familyKey);
    return watchEntries().map((entries) {
      final filtered = entries.where((entry) {
        if (parts.conversationId != null) {
          return (entry.conversationId ?? '').trim() == parts.conversationId;
        }
        return (entry.otherUserId ?? '').trim() == (parts.otherUserId ?? '');
      }).toList(growable: false)
        ..sort((a, b) {
          final createdAtCompare = a.createdAt.compareTo(b.createdAt);
          if (createdAtCompare != 0) return createdAtCompare;
          return a.id.compareTo(b.id);
        });
      return filtered.map(_projectEntryToMessage).toList(growable: false);
    });
  }

  Future<String?> queueMessage({
    required MessageType type,
    String? conversationId,
    String? otherUserId,
    String content = '',
    Map<String, dynamic>? payload,
    Map<String, String>? mediaMetadata,
    String? localFilePath,
    String? localThumbnailPath,
    String? uploadFilename,
    String? uploadContentType,
  }) async {
    final normalizedConversationId = _normalizeNullable(conversationId);
    final normalizedOtherUserId = _normalizeNullable(otherUserId);
    final trimmedContent = content.trim();
    final normalizedPayload = _normalizedPayload(payload);
    final normalizedMediaMetadata = _normalizedMediaMetadata(mediaMetadata);
    final normalizedLocalFilePath = _normalizeNullable(localFilePath);
    final normalizedLocalThumbnailPath = _normalizeNullable(localThumbnailPath);
    final normalizedUploadFilename = _normalizeNullable(uploadFilename);
    final normalizedUploadContentType = _normalizeNullable(uploadContentType);

    final hasAttachment =
        normalizedLocalFilePath != null ||
        normalizedPayload.containsKey('content_share_id') ||
        normalizedPayload.containsKey('profile_share_user_id') ||
        normalizedPayload.containsKey('geo') ||
        normalizedPayload.containsKey('lat');
    if (trimmedContent.isEmpty && !hasAttachment) {
      return null;
    }

    final knownConversationId =
        normalizedConversationId ?? _lookupExistingConversationId(normalizedOtherUserId);
    final now = DateTime.now();
    final localMessageId = _uuid.v4();

    await _dao.insertEntry(
      ChatOutboxEntriesCompanion.insert(
        ownerUserId: _ownerUserId,
        localMessageId: localMessageId,
        conversationId: Value(knownConversationId),
        otherUserId: Value(normalizedOtherUserId),
        messageType: _messageTypeKey(type),
        content: Value(trimmedContent),
        payloadJson: Value(
          normalizedPayload.isEmpty ? null : jsonEncode(normalizedPayload),
        ),
        mediaMetadataJson: Value(
          normalizedMediaMetadata == null
              ? null
              : jsonEncode(normalizedMediaMetadata),
        ),
        localFilePath: Value(normalizedLocalFilePath),
        localThumbnailPath: Value(normalizedLocalThumbnailPath),
        uploadFilename: Value(normalizedUploadFilename),
        uploadContentType: Value(normalizedUploadContentType),
        status: const Value(_outboxStatusQueued),
        processingStage: Value(
          _initialStageForDraft(
            type: type,
            localFilePath: normalizedLocalFilePath,
            localThumbnailPath: normalizedLocalThumbnailPath,
          ),
        ),
        attemptCount: const Value(0),
        progress: const Value(0.0),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );

    if (knownConversationId != null) {
      _applyLocalInboxDelta(
        conversationId: knownConversationId,
        type: type,
        content: trimmedContent,
        payload: normalizedPayload,
        createdAt: now.millisecondsSinceEpoch,
      );
    }

    kick();
    return localMessageId;
  }

  Future<void> retryLocalMessage(String localMessageId) async {
    final entry = await _dao.findByLocalMessageId(_ownerUserId, localMessageId);
    if (entry == null) return;
    await _dao.updateEntryById(
      entry.id,
      ChatOutboxEntriesCompanion(
        status: const Value(_outboxStatusQueued),
        nextRetryAt: const Value(null),
        lastError: const Value(null),
        progress: const Value(0.0),
        updatedAt: Value(DateTime.now()),
      ),
    );
    kick();
  }

  Future<void> removeLocalMessage(String localMessageId) async {
    final entry = await _dao.findByLocalMessageId(_ownerUserId, localMessageId);
    if (entry == null) return;
    await _dao.deleteEntryById(entry.id);
  }

  void onAppResumed() {
    kick();
  }

  void kick() {
    if (_disposed) return;
    _retryTimer?.cancel();
    _retryTimer = null;
    if (_processing) return;
    _processing = true;
    unawaited(_processLoop());
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _retryTimer?.cancel();
    _retryTimer = null;
    await _connectivitySub?.cancel();
    await _sendEventsController.close();
  }

  Future<void> _bootstrap() async {
    if (_bootstrapped || _disposed) return;
    _bootstrapped = true;
    await _dao.recoverInterruptedEntries(_ownerUserId);
    kick();
  }

  Future<void> _processLoop() async {
    try {
      while (!_disposed) {
        final dueEntries = await _dao.getDueEntriesForOwner(
          _ownerUserId,
          DateTime.now(),
        );
        if (dueEntries.isEmpty) {
          await _scheduleNextRetryWake();
          return;
        }
        final entry = dueEntries.first;
        await _processEntry(entry);
      }
    } finally {
      _processing = false;
      if (!_disposed) {
        final dueEntries = await _dao.getDueEntriesForOwner(
          _ownerUserId,
          DateTime.now(),
        );
        if (dueEntries.isNotEmpty) {
          kick();
        } else {
          await _scheduleNextRetryWake();
        }
      }
    }
  }

  Future<void> _processEntry(ChatOutboxEntry entry) async {
    var current = entry;

    if (_needsConversationResolution(current)) {
      final resolved = await _resolveConversation(current);
      if (resolved == null) return;
      current = resolved;
    }

    if (_needsMediaUpload(current)) {
      final uploaded = await _uploadPrimaryMedia(current);
      if (uploaded == null) return;
      current = uploaded;
    }

    if (_needsThumbnailUpload(current)) {
      final uploadedThumb = await _uploadThumbnail(current);
      if (uploadedThumb == null) return;
      current = uploadedThumb;
    }

    await _sendQueuedMessage(current);
  }

  bool _needsConversationResolution(ChatOutboxEntry entry) {
    final conversationId = (entry.conversationId ?? '').trim();
    final otherUserId = (entry.otherUserId ?? '').trim();
    return conversationId.isEmpty && otherUserId.isNotEmpty;
  }

  bool _needsMediaUpload(ChatOutboxEntry entry) {
    final localFilePath = (entry.localFilePath ?? '').trim();
    if (localFilePath.isEmpty) return false;
    return (entry.remoteMediaUrl ?? '').trim().isEmpty;
  }

  bool _needsThumbnailUpload(ChatOutboxEntry entry) {
    final type = _messageTypeFromKey(entry.messageType);
    if (type != MessageType.image &&
        type != MessageType.video &&
        type != MessageType.location) {
      return false;
    }
    final localThumbnailPath = (entry.localThumbnailPath ?? '').trim();
    if (localThumbnailPath.isEmpty) return false;
    return (entry.remoteThumbnailUrl ?? '').trim().isEmpty;
  }

  Future<ChatOutboxEntry?> _resolveConversation(ChatOutboxEntry entry) async {
    final otherUserId = (entry.otherUserId ?? '').trim();
    if (otherUserId.isEmpty) return entry;

    final knownConversationId = _lookupExistingConversationId(otherUserId);
    if (knownConversationId != null) {
      await _dao.updateEntryById(
        entry.id,
        ChatOutboxEntriesCompanion(
          conversationId: Value(knownConversationId),
          processingStage: const Value(_outboxStageSend),
          updatedAt: Value(DateTime.now()),
        ),
      );
      final updated = await _dao.getEntryById(entry.id);
      if (updated != null) {
        _applyLocalInboxDelta(
          conversationId: knownConversationId,
          type: _messageTypeFromKey(updated.messageType),
          content: updated.content,
          payload: _decodeMap(updated.payloadJson),
          createdAt: updated.createdAt.millisecondsSinceEpoch,
        );
      }
      return updated;
    }

    await _markActive(entry, stage: _outboxStageResolveConversation);

    final result = await _repository.getOrCreateConversation(otherUserId);
    if (!result.isSuccess || result.data == null) {
      await _handleProcessingFailure(
        entry: entry,
        error: result.error ?? 'Could not start conversation',
        failureStage: _outboxStageResolveConversation,
      );
      return null;
    }

    final conversationId = result.data!.conversation.id.trim();
    if (conversationId.isEmpty) {
      await _handleProcessingFailure(
        entry: entry,
        error: 'Could not start conversation',
        failureStage: _outboxStageResolveConversation,
      );
      return null;
    }

    await _dao.updateEntryById(
      entry.id,
      ChatOutboxEntriesCompanion(
        conversationId: Value(conversationId),
        status: const Value(_outboxStatusQueued),
        processingStage: Value(
          _needsMediaUpload(entry)
              ? _outboxStageUploadMedia
              : (_needsThumbnailUpload(entry)
                    ? _outboxStageUploadThumbnail
                    : _outboxStageSend),
        ),
        lastFailureStage: const Value(null),
        lastError: const Value(null),
        nextRetryAt: const Value(null),
        updatedAt: Value(DateTime.now()),
      ),
    );
    final updated = await _dao.getEntryById(entry.id);
    if (updated != null) {
      _applyLocalInboxDelta(
        conversationId: conversationId,
        type: _messageTypeFromKey(updated.messageType),
        content: updated.content,
        payload: _decodeMap(updated.payloadJson),
        createdAt: updated.createdAt.millisecondsSinceEpoch,
      );
    }
    return updated;
  }

  Future<ChatOutboxEntry?> _uploadPrimaryMedia(ChatOutboxEntry entry) async {
    final localFilePath = (entry.localFilePath ?? '').trim();
    if (localFilePath.isEmpty) return entry;
    final file = File(localFilePath);
    if (!file.existsSync()) {
      await _handleProcessingFailure(
        entry: entry,
        error: 'local-file-missing',
        failureStage: _outboxStageUploadMedia,
        retryable: false,
      );
      return null;
    }

    await _markActive(entry, stage: _outboxStageUploadMedia);

    final prepared = await _prepareUploadAsset(entry);
    final uploadResult = await _uploadAsset(
      entry: entry,
      filePath: prepared.filePath,
      filename: prepared.filename,
      contentType: prepared.contentType,
      messageType: prepared.messageType,
      onProgress: (progress) {
        unawaited(
          _dao.updateEntryById(
            entry.id,
            ChatOutboxEntriesCompanion(
              progress: Value(progress),
              updatedAt: Value(DateTime.now()),
            ),
          ),
        );
      },
    );

    if (uploadResult.error != null || uploadResult.mediaUrl == null) {
      await _handleProcessingFailure(
        entry: entry,
        error: uploadResult.error ?? 'Upload failed',
        failureStage: _outboxStageUploadMedia,
      );
      return null;
    }

    String? resolvedThumbnailUrl = _normalizeMediaUrl(uploadResult.thumbnailUrl);
    final type = _messageTypeFromKey(entry.messageType);
    if ((resolvedThumbnailUrl == null || resolvedThumbnailUrl.isEmpty) &&
        type == MessageType.image) {
      resolvedThumbnailUrl = _normalizeMediaUrl(uploadResult.mediaUrl);
    }

    await _dao.updateEntryById(
      entry.id,
      ChatOutboxEntriesCompanion(
        remoteMediaUrl: Value(_normalizeMediaUrl(uploadResult.mediaUrl)),
        remoteThumbnailUrl: Value(resolvedThumbnailUrl),
        localThumbnailPath: Value(
          prepared.generatedThumbnailPath ??
              _normalizeNullable(entry.localThumbnailPath),
        ),
        status: const Value(_outboxStatusQueued),
        processingStage: Value(
          _shouldUploadLocalThumbnailAfterMedia(entry, resolvedThumbnailUrl)
              ? _outboxStageUploadThumbnail
              : _outboxStageSend,
        ),
        progress: const Value(0.0),
        lastError: const Value(null),
        nextRetryAt: const Value(null),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return _dao.getEntryById(entry.id);
  }

  bool _shouldUploadLocalThumbnailAfterMedia(
    ChatOutboxEntry entry,
    String? currentRemoteThumbnailUrl,
  ) {
    final type = _messageTypeFromKey(entry.messageType);
    if (type != MessageType.image &&
        type != MessageType.video &&
        type != MessageType.location) {
      return false;
    }
    final localThumbnailPath = (entry.localThumbnailPath ?? '').trim();
    if (localThumbnailPath.isEmpty) return false;
    return (currentRemoteThumbnailUrl ?? '').trim().isEmpty;
  }

  Future<ChatOutboxEntry?> _uploadThumbnail(ChatOutboxEntry entry) async {
    final localThumbnailPath = (entry.localThumbnailPath ?? '').trim();
    if (localThumbnailPath.isEmpty) return entry;
    final thumbFile = File(localThumbnailPath);
    if (!thumbFile.existsSync()) {
      final type = _messageTypeFromKey(entry.messageType);
      if (type == MessageType.image &&
          (entry.remoteMediaUrl ?? '').trim().isNotEmpty) {
        await _dao.updateEntryById(
          entry.id,
          ChatOutboxEntriesCompanion(
            remoteThumbnailUrl: Value(entry.remoteMediaUrl),
            status: const Value(_outboxStatusQueued),
            processingStage: const Value(_outboxStageSend),
            updatedAt: Value(DateTime.now()),
          ),
        );
        return _dao.getEntryById(entry.id);
      }
      await _handleProcessingFailure(
        entry: entry,
        error: 'local-file-missing',
        failureStage: _outboxStageUploadThumbnail,
        retryable: false,
      );
      return null;
    }

    await _markActive(entry, stage: _outboxStageUploadThumbnail);

    final uploadResult = await _uploadAsset(
      entry: entry,
      filePath: localThumbnailPath,
      filename:
          p.basename(localThumbnailPath).trim().isNotEmpty
              ? p.basename(localThumbnailPath)
              : 'thumb_${DateTime.now().microsecondsSinceEpoch}.jpg',
      contentType: 'image/jpeg',
      messageType: chatpb.MessageType.MESSAGE_TYPE_IMAGE,
      onProgress: (progress) {
        unawaited(
          _dao.updateEntryById(
            entry.id,
            ChatOutboxEntriesCompanion(
              progress: Value(progress),
              updatedAt: Value(DateTime.now()),
            ),
          ),
        );
      },
    );

    if (uploadResult.error != null || uploadResult.mediaUrl == null) {
      await _handleProcessingFailure(
        entry: entry,
        error: uploadResult.error ?? 'Thumbnail upload failed',
        failureStage: _outboxStageUploadThumbnail,
      );
      return null;
    }

    await _dao.updateEntryById(
      entry.id,
      ChatOutboxEntriesCompanion(
        remoteThumbnailUrl: Value(_normalizeMediaUrl(uploadResult.mediaUrl)),
        status: const Value(_outboxStatusQueued),
        processingStage: const Value(_outboxStageSend),
        progress: const Value(0.0),
        lastError: const Value(null),
        nextRetryAt: const Value(null),
        updatedAt: Value(DateTime.now()),
      ),
    );
    return _dao.getEntryById(entry.id);
  }

  Future<void> _sendQueuedMessage(ChatOutboxEntry entry) async {
    final conversationId = (entry.conversationId ?? '').trim();
    if (conversationId.isEmpty) {
      await _handleProcessingFailure(
        entry: entry,
        error: 'Missing conversation',
        failureStage: _outboxStageResolveConversation,
      );
      return;
    }

    await _markActive(entry, stage: _outboxStageSend);

    final type = _messageTypeFromKey(entry.messageType);
    final payload = _decodeMap(entry.payloadJson);
    final result = await _repository.sendMessage(
      conversationId: conversationId,
      content: entry.content,
      messageType: _toProtoMessageType(type),
      mediaUrl: _mediaUrlForSend(entry, payload),
      mediaThumbnailUrl: _thumbnailUrlForSend(entry, payload),
      contentShareId: _nullablePayloadString(payload['content_share_id']),
      profileShareUserId: _nullablePayloadString(payload['profile_share_user_id']),
      mediaMetadata: _decodeStringMap(entry.mediaMetadataJson),
    );

    if (!result.isSuccess || result.data == null || !result.data!.hasMessage()) {
      await _handleProcessingFailure(
        entry: entry,
        error: result.error ?? 'Message failed to send',
        failureStage: _outboxStageSend,
      );
      return;
    }

    if (!_sendEventsController.isClosed) {
      _sendEventsController.add(
        ChatOutboxSendEvent(
          localMessageId: entry.localMessageId,
          serverMessage: result.data!.message,
          conversationId: conversationId,
          otherUserId: _normalizeNullable(entry.otherUserId),
        ),
      );
    }
    await _dao.deleteEntryById(entry.id);
  }

  Future<void> _markActive(
    ChatOutboxEntry entry, {
    required String stage,
  }) {
    return _dao.updateEntryById(
      entry.id,
      ChatOutboxEntriesCompanion(
        status: const Value(_outboxStatusActive),
        processingStage: Value(stage),
        lastFailureStage: const Value(null),
        lastError: const Value(null),
        nextRetryAt: const Value(null),
        progress: const Value(0.0),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> _handleProcessingFailure({
    required ChatOutboxEntry entry,
    required String error,
    required String failureStage,
    bool? retryable,
  }) async {
    final shouldRetry = retryable ?? _isRetryableFailure(error);
    if (!shouldRetry) {
      await _dao.updateEntryById(
        entry.id,
        ChatOutboxEntriesCompanion(
          status: const Value(_outboxStatusFailed),
          lastFailureStage: Value(failureStage),
          lastError: Value(error),
          progress: const Value(0.0),
          nextRetryAt: const Value(null),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return;
    }

    final nextAttemptCount = entry.attemptCount + 1;
    await _dao.updateEntryById(
      entry.id,
      ChatOutboxEntriesCompanion(
        status: const Value(_outboxStatusRetryWaiting),
        lastFailureStage: Value(failureStage),
        lastError: Value(error),
        attemptCount: Value(nextAttemptCount),
        progress: const Value(0.0),
        nextRetryAt: Value(
          DateTime.now().add(_retryDelayForAttempt(nextAttemptCount)),
        ),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> _scheduleNextRetryWake() async {
    _retryTimer?.cancel();
    final nextRetryAt = await _dao.getNextRetryAtForOwner(_ownerUserId);
    if (_disposed || nextRetryAt == null) return;
    final delay = nextRetryAt.difference(DateTime.now());
    _retryTimer = Timer(delay.isNegative ? Duration.zero : delay, kick);
  }

  bool _isRetryableFailure(String error) {
    final normalized = error.toLowerCase();
    if (normalized.contains('permission denied') ||
        normalized.contains('blocked') ||
        normalized.contains('upload not allowed') ||
        normalized.contains('local-file-missing') ||
        normalized.contains('not found') ||
        normalized.contains('unauthenticated') ||
        normalized.contains('invalid') ||
        normalized.contains('failed_precondition')) {
      return false;
    }
    return normalized.contains('timeout') ||
        normalized.contains('deadline') ||
        normalized.contains('eof') ||
        normalized.contains('socket') ||
        normalized.contains('network') ||
        normalized.contains('unavailable') ||
        normalized.contains('temporarily') ||
        normalized.contains('internal') ||
        normalized.contains('503') ||
        normalized.contains('502') ||
        normalized.contains('500') ||
        normalized.contains('resource exhausted') ||
        normalized.contains('connection');
  }

  Duration _retryDelayForAttempt(int attempt) {
    const delays = <Duration>[
      Duration(seconds: 2),
      Duration(seconds: 5),
      Duration(seconds: 10),
      Duration(seconds: 30),
      Duration(minutes: 1),
      Duration(minutes: 5),
    ];
    return delays[(attempt - 1).clamp(0, delays.length - 1)];
  }

  Future<
    ({
      String filePath,
      String filename,
      String contentType,
      chatpb.MessageType messageType,
      String? generatedThumbnailPath,
    })
  > _prepareUploadAsset(ChatOutboxEntry entry) async {
    final type = _messageTypeFromKey(entry.messageType);
    final localFilePath = (entry.localFilePath ?? '').trim();
    final payload = _decodeMap(entry.payloadJson);
    final isHd = payload['isHd'] == true;

    var uploadPath = localFilePath;
    var uploadContentType =
        _normalizeNullable(entry.uploadContentType) ??
        _contentTypeFromPath(
          _normalizeNullable(entry.uploadFilename) ?? localFilePath,
          isVideo: type == MessageType.video,
        );
    var generatedThumbnailPath = _normalizeNullable(entry.localThumbnailPath);

    await MediaExportTracker.waitFor(localFilePath);

    if (type == MessageType.image) {
      try {
        final queue = BackgroundMediaQueue.instance;
        String? compressedPath;
        final task = await queue.enqueueProcessing(
          tag: 'chat_outbox_compress',
          execute: (onProgress) async {
            final result = await ImageCompressionService.compressForChat(
              localFilePath,
              isHd: isHd,
            );
            compressedPath = result.path;
            return ProcessingResult(outputPath: result.path);
          },
        );
        final completed = await queue.awaitTask(task.id);
        if (completed.status == MediaTaskStatus.completed &&
            compressedPath != null) {
          uploadPath = compressedPath!;
        }
      } catch (error) {
        debugPrint('[ChatOutbox] image compression failed: $error');
      }
      if (uploadContentType == 'image/heic' ||
          uploadContentType == 'image/heif') {
        uploadContentType = 'image/jpeg';
      }
      if (generatedThumbnailPath == null || generatedThumbnailPath.isEmpty) {
        generatedThumbnailPath = await _generateImageThumbnailJpeg(localFilePath);
      }
    } else if (type == MessageType.video &&
        !MediaExportTracker.wasProcessed(localFilePath)) {
      try {
        final videoFile = File(localFilePath);
        final videoSize = await videoFile.length();
        const maxSkipSize = 5 * 1024 * 1024;
        if (isHd || videoSize >= maxSkipSize) {
          final queue = BackgroundMediaQueue.instance;
          String? compressedPath;
          final task = await queue.enqueueProcessing(
            tag: 'chat_outbox_compress',
            execute: (onProgress) async {
              final composition = VideoEditorComposition(
                segments: [
                  VideoSegment(id: 'chat_outbox_seg', videoPath: localFilePath),
                ],
              );
              final service = VideoExportService();
              final (file, error) = await service.exportWithConfig(
                composition,
                config: isHd
                    ? const NativeExportConfig.ultra()
                    : const NativeExportConfig.balanced(),
                onProgress: onProgress,
              );
              if (error != null) {
                return ProcessingResult(error: error);
              }
              compressedPath = file?.path;
              return ProcessingResult(outputPath: file?.path);
            },
          );
          final completed = await queue.awaitTask(task.id);
          if (completed.status == MediaTaskStatus.completed &&
              compressedPath != null) {
            uploadPath = compressedPath!;
          }
        }
      } catch (error) {
        debugPrint('[ChatOutbox] video compression failed: $error');
      }
      if (generatedThumbnailPath == null || generatedThumbnailPath.isEmpty) {
        generatedThumbnailPath = await _generateVideoThumbnailJpeg(localFilePath);
      }
    }

    return (
      filePath: uploadPath,
      filename:
          _normalizeNullable(entry.uploadFilename) ??
          p.basename(uploadPath.isNotEmpty ? uploadPath : localFilePath),
      contentType: uploadContentType,
      messageType: _toProtoMessageType(type),
      generatedThumbnailPath: generatedThumbnailPath,
    );
  }

  Future<({String? mediaUrl, String? thumbnailUrl, String? error})> _uploadAsset({
    required ChatOutboxEntry entry,
    required String filePath,
    required String filename,
    required String contentType,
    required chatpb.MessageType messageType,
    void Function(double progress)? onProgress,
  }) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      return (mediaUrl: null, thumbnailUrl: null, error: 'local-file-missing');
    }

    final fileSize = await file.length();
    final initResult = await _repository.initiateMediaUpload(
      filename: filename,
      fileSize: fileSize,
      contentType: contentType,
      messageType: messageType,
    );
    if (!initResult.isSuccess || initResult.data == null) {
      return (
        mediaUrl: null,
        thumbnailUrl: null,
        error: initResult.error ?? 'Upload not allowed',
      );
    }

    final uploadUrl = initResult.data!.uploadUrl;
    if (uploadUrl.trim().isEmpty) {
      return (mediaUrl: null, thumbnailUrl: null, error: 'No upload URL');
    }

    try {
      final queue = BackgroundMediaQueue.instance;
      final task = await queue.enqueueUpload(
        filePath: filePath,
        uploadUrl: uploadUrl,
        headers: Map<String, String>.from(initResult.data!.headers),
        fileSize: fileSize,
        tag: 'chat_outbox_upload',
      );
      StreamSubscription<MediaTask>? progressSub;
      if (onProgress != null) {
        progressSub = queue.watchTask(task.id).listen((update) {
          onProgress(update.progress);
        });
      }
      try {
        final completed = await queue.awaitTask(task.id);
        if (completed.status != MediaTaskStatus.completed) {
          return (
            mediaUrl: null,
            thumbnailUrl: null,
            error: completed.error ?? 'Upload failed',
          );
        }
        final uploadTask = completed as UploadTask;
        final etag = (uploadTask.etag ?? '').replaceAll('"', '');
        if (etag.isEmpty) {
          return (
            mediaUrl: null,
            thumbnailUrl: null,
            error: 'Upload response invalid',
          );
        }
        final confirmResult = await _repository.confirmMediaUpload(
          uploadId: initResult.data!.uploadId,
          etag: etag,
        );
        if (!confirmResult.isSuccess || confirmResult.data == null) {
          return (
            mediaUrl: null,
            thumbnailUrl: null,
            error: confirmResult.error ?? 'Confirm failed',
          );
        }
        return (
          mediaUrl: confirmResult.data!.mediaUrl,
          thumbnailUrl: confirmResult.data!.thumbnailUrl,
          error: null,
        );
      } finally {
        await progressSub?.cancel();
      }
    } catch (error) {
      return (mediaUrl: null, thumbnailUrl: null, error: error.toString());
    }
  }

  void _applyLocalInboxDelta({
    required String conversationId,
    required MessageType type,
    required String content,
    required Map<String, dynamic> payload,
    required int createdAt,
  }) {
    final normalizedConversationId = conversationId.trim();
    if (normalizedConversationId.isEmpty) return;
    _ref.read(inboxStateNotifierProvider.notifier).applyMessageSent(
      conversationId: normalizedConversationId,
      content: _queuedPreviewFor(
        type: type,
        content: content,
        payload: payload,
      ),
      createdAt: createdAt,
      isFromMe: true,
      senderId: _ownerUserId,
    );
  }

  String _queuedPreviewFor({
    required MessageType type,
    required String content,
    required Map<String, dynamic> payload,
  }) {
    final trimmedContent = content.trim();
    if (trimmedContent.isNotEmpty) return trimmedContent;
    switch (type) {
      case MessageType.image:
        return 'sent a photo';
      case MessageType.video:
      case MessageType.contentShare:
        return 'sent a video';
      case MessageType.profileShare:
        return 'shared a profile';
      case MessageType.file:
        return 'sent a document';
      case MessageType.location:
        return 'shared a location';
      default:
        return 'sent a message';
    }
  }

  ChatMessage _projectEntryToMessage(ChatOutboxEntry entry) {
    final type = _messageTypeFromKey(entry.messageType);
    final payload = _decodeMap(entry.payloadJson);
    final isUploading =
        entry.status == _outboxStatusActive &&
        (entry.processingStage == _outboxStageUploadMedia ||
            entry.processingStage == _outboxStageUploadThumbnail);
    final hasFailure =
        entry.status == _outboxStatusFailed ||
        entry.status == _outboxStatusRetryWaiting;
    final isUploadFailure =
        hasFailure &&
        (entry.lastFailureStage == _outboxStageUploadMedia ||
            entry.lastFailureStage == _outboxStageUploadThumbnail);
    final data = <String, dynamic>{
      'localMessageId': entry.localMessageId,
      'uploadKey': entry.localMessageId,
      'lastError': entry.lastError,
    };

    switch (type) {
      case MessageType.contentShare:
        data['content_share_id'] = _nullablePayloadString(payload['content_share_id']);
        break;
      case MessageType.profileShare:
        data['profile_share_user_id'] =
            _nullablePayloadString(payload['profile_share_user_id']);
        break;
      case MessageType.location:
        data['lat'] = payload['lat'];
        data['lon'] = payload['lon'];
        data['name'] = payload['name'];
        data['address'] = payload['address'];
        data['placeId'] = payload['placeId'];
        data['geo'] =
            _normalizeMediaUrl(entry.remoteMediaUrl) ??
            _nullablePayloadString(payload['geo']);
        data['thumbnail'] =
            _normalizeMediaUrl(entry.remoteThumbnailUrl) ??
            _normalizeNullable(entry.localThumbnailPath);
        break;
      case MessageType.image:
      case MessageType.video:
      case MessageType.file:
        data['path'] =
            _normalizeMediaUrl(entry.remoteMediaUrl) ??
            _normalizeNullable(entry.localFilePath);
        data['thumbnail'] =
            _normalizeMediaUrl(entry.remoteThumbnailUrl) ??
            _normalizeNullable(entry.localThumbnailPath);
        break;
      default:
        break;
    }

    if (isUploading) {
      data['uploading'] = true;
      data['uploadProgress'] = entry.progress;
    }
    if (isUploadFailure) {
      data['uploadFailed'] = true;
      data['uploadError'] = entry.lastError;
      if ((entry.uploadFilename ?? '').trim().isNotEmpty) {
        data['uploadFilename'] = entry.uploadFilename;
      }
      if ((entry.uploadContentType ?? '').trim().isNotEmpty) {
        data['uploadContentType'] = entry.uploadContentType;
      }
    } else if (hasFailure) {
      data['sendFailed'] = true;
    }

    return ChatMessage(
      text: entry.content,
      isMe: true,
      time: entry.createdAt,
      type: type,
      data: data,
      mediaMetadata: _decodeStringMap(entry.mediaMetadataJson),
    );
  }

  String? _mediaUrlForSend(ChatOutboxEntry entry, Map<String, dynamic> payload) {
    final type = _messageTypeFromKey(entry.messageType);
    if (type == MessageType.location) {
      return _nullablePayloadString(payload['geo']);
    }
    return _normalizeMediaUrl(entry.remoteMediaUrl);
  }

  String? _thumbnailUrlForSend(
    ChatOutboxEntry entry,
    Map<String, dynamic> payload,
  ) {
    final type = _messageTypeFromKey(entry.messageType);
    if (type == MessageType.location) {
      return _normalizeMediaUrl(entry.remoteThumbnailUrl);
    }
    return _normalizeMediaUrl(entry.remoteThumbnailUrl);
  }

  String? _lookupExistingConversationId(String? otherUserId) {
    final normalizedOtherUserId = _normalizeNullable(otherUserId);
    if (normalizedOtherUserId == null) return null;
    final inboxState = _ref
        .read(inboxStateNotifierProvider)
        .whenOrNull(data: (value) => value);
    if (inboxState == null) return null;
    final existing = findExistingDirectConversationForUser(
      currentUserId: _ownerUserId,
      otherUserId: normalizedOtherUserId,
      conversations: [
        ...?inboxState.baseConversations,
        ...inboxState.streamDiscoveredConversations.values,
      ],
    );
    final conversationId = existing?.id.trim() ?? '';
    return conversationId.isEmpty ? null : conversationId;
  }

  Map<String, dynamic> _normalizedPayload(Map<String, dynamic>? payload) {
    if (payload == null || payload.isEmpty) return <String, dynamic>{};
    final normalized = <String, dynamic>{};
    for (final entry in payload.entries) {
      final key = entry.key.trim();
      if (key.isEmpty) continue;
      final value = entry.value;
      if (value is String) {
        normalized[key] = value.trim();
        continue;
      }
      normalized[key] = value;
    }
    return normalized;
  }

  Map<String, String>? _normalizedMediaMetadata(Map<String, String>? metadata) {
    if (metadata == null || metadata.isEmpty) return null;
    final normalized = <String, String>{};
    for (final entry in metadata.entries) {
      final key = entry.key.trim();
      if (key.isEmpty) continue;
      normalized[key] = entry.value.trim();
    }
    return normalized.isEmpty ? null : normalized;
  }

  Map<String, dynamic> _decodeMap(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) {
      return <String, dynamic>{};
    }
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map) return <String, dynamic>{};
    return decoded.map(
      (key, value) => MapEntry(key.toString(), value),
    );
  }

  Map<String, String>? _decodeStringMap(String? rawJson) {
    final decoded = _decodeMap(rawJson);
    if (decoded.isEmpty) return null;
    return decoded.map(
      (key, value) => MapEntry(key, value.toString()),
    );
  }

  static ({String? conversationId, String? otherUserId}) _parseSessionKey(
    String key,
  ) {
    if (key.startsWith('c:')) {
      return (conversationId: key.substring(2), otherUserId: null);
    }
    if (key.startsWith('u:')) {
      return (conversationId: null, otherUserId: key.substring(2));
    }
    return (conversationId: null, otherUserId: null);
  }

  static String _messageTypeKey(MessageType type) {
    switch (type) {
      case MessageType.image:
        return 'image';
      case MessageType.video:
        return 'video';
      case MessageType.contentShare:
        return 'content_share';
      case MessageType.profileShare:
        return 'profile_share';
      case MessageType.location:
        return 'location';
      case MessageType.file:
        return 'file';
      default:
        return 'text';
    }
  }

  static MessageType _messageTypeFromKey(String value) {
    switch (value) {
      case 'image':
        return MessageType.image;
      case 'video':
        return MessageType.video;
      case 'content_share':
        return MessageType.contentShare;
      case 'profile_share':
        return MessageType.profileShare;
      case 'location':
        return MessageType.location;
      case 'file':
        return MessageType.file;
      default:
        return MessageType.text;
    }
  }

  static chatpb.MessageType _toProtoMessageType(MessageType type) {
    switch (type) {
      case MessageType.image:
        return chatpb.MessageType.MESSAGE_TYPE_IMAGE;
      case MessageType.video:
        return chatpb.MessageType.MESSAGE_TYPE_VIDEO;
      case MessageType.contentShare:
        return chatpb.MessageType.MESSAGE_TYPE_CONTENT_SHARE;
      case MessageType.profileShare:
        return chatpb.MessageType.MESSAGE_TYPE_PROFILE_SHARE;
      case MessageType.location:
        return chatpb.MessageType.MESSAGE_TYPE_LOCATION;
      case MessageType.file:
        return chatpb.MessageType.MESSAGE_TYPE_DOCUMENT;
      default:
        return chatpb.MessageType.MESSAGE_TYPE_TEXT;
    }
  }

  static String _initialStageForDraft({
    required MessageType type,
    required String? localFilePath,
    required String? localThumbnailPath,
  }) {
    if ((localFilePath ?? '').trim().isNotEmpty) {
      return _outboxStageUploadMedia;
    }
    if (type == MessageType.location &&
        (localThumbnailPath ?? '').trim().isNotEmpty) {
      return _outboxStageUploadThumbnail;
    }
    return _outboxStageSend;
  }

  static String? _normalizeNullable(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  static String? _nullablePayloadString(Object? value) {
    final stringValue = value?.toString().trim() ?? '';
    return stringValue.isEmpty ? null : stringValue;
  }

  static String? _normalizeMediaUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('https://https://')) {
      return 'https://${url.substring('https://https://'.length)}';
    }
    if (url.startsWith('http://http://')) {
      return 'http://${url.substring('http://http://'.length)}';
    }
    return url;
  }

  static String _contentTypeFromPath(
    String pathOrName, {
    required bool isVideo,
  }) {
    if (!isVideo) return 'image/jpeg';
    final value = pathOrName.toLowerCase();
    if (value.endsWith('.mov')) return 'video/quicktime';
    if (value.endsWith('.webm')) return 'video/webm';
    return 'video/mp4';
  }

  Future<String?> _generateVideoThumbnailJpeg(String videoPath) async {
    try {
      final dir = await getTemporaryDirectory();
      final filename =
          '${dir.path}/thumb_${DateTime.now().microsecondsSinceEpoch}.jpg';
      final task = await BackgroundMediaQueue.instance.enqueueProcessing(
        tag: 'chat_outbox_thumb',
        execute: (_) async {
          final thumbnailBytes = await VideoThumbnail.thumbnailData(
            video: videoPath,
            imageFormat: ImageFormat.JPEG,
            maxWidth: 480,
            quality: 75,
          );
          if (thumbnailBytes == null || thumbnailBytes.isEmpty) {
            return const ProcessingResult(error: 'thumbnail generation failed');
          }
          final file = File(filename);
          await file.writeAsBytes(thumbnailBytes, flush: true);
          return ProcessingResult(outputPath: file.path);
        },
      );
      final completed = await BackgroundMediaQueue.instance.awaitTask(task.id);
      if (completed.status != MediaTaskStatus.completed) return null;
      return filename;
    } catch (_) {
      return null;
    }
  }

  Future<String?> _generateImageThumbnailJpeg(String imagePath) async {
    try {
      final dir = await getTemporaryDirectory();
      final target =
          '${dir.path}/thumb_${DateTime.now().microsecondsSinceEpoch}.jpg';
      final task = await BackgroundMediaQueue.instance.enqueueProcessing(
        tag: 'chat_outbox_thumb',
        execute: (_) async {
          final file = await FlutterImageCompress.compressAndGetFile(
            imagePath,
            target,
            format: CompressFormat.jpeg,
            quality: 75,
            minWidth: 480,
            minHeight: 480,
            keepExif: false,
          );
          return ProcessingResult(outputPath: file?.path);
        },
      );
      final completed = await BackgroundMediaQueue.instance.awaitTask(task.id);
      if (completed.status != MediaTaskStatus.completed) return null;
      final file = File(target);
      return file.existsSync() ? file.path : null;
    } catch (_) {
      return null;
    }
  }
}

final chatOutboxServiceProvider = Provider<ChatOutboxService?>((ref) {
  final authState = ref.watch(authStateProvider).value;
  final ownerUserId = authState?.user?.id.trim() ?? '';
  if (ownerUserId.isEmpty) return null;

  final service = ChatOutboxService(
    ref: ref,
    ownerUserId: ownerUserId,
    database: ref.watch(appDatabaseProvider),
    repository: ref.watch(chatRepositoryProvider),
    onConnectivityRestored: ref.watch(networkRecoveryServiceProvider).onConnectivityRestored,
  );

  ref.listen<AppLifecycleState>(appLifecycleStateProvider, (previous, next) {
    if (next == AppLifecycleState.resumed) {
      service.onAppResumed();
    }
  });

  ref.onDispose(() {
    unawaited(service.dispose());
  });

  return service;
});

final chatOutboxProjectedMessagesProvider =
    StreamProvider.autoDispose.family<List<ChatMessage>, String>((
      ref,
      familyKey,
    ) {
      final service = ref.watch(chatOutboxServiceProvider);
      if (service == null) {
        return Stream<List<ChatMessage>>.value(const <ChatMessage>[]);
      }
      return service.watchProjectedMessagesForFamilyKey(familyKey);
    });

final chatOutboxSendEventsProvider =
    StreamProvider.autoDispose<ChatOutboxSendEvent>((ref) {
      final service = ref.watch(chatOutboxServiceProvider);
      if (service == null) {
        return const Stream<ChatOutboxSendEvent>.empty();
      }
      return service.sendEvents;
    });
