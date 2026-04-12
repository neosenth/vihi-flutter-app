import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

import '../../../core/cache/proto_cache_codec.dart';
import '../../../core/db/app_database.dart';
import '../domain/entities/chat_message.dart';

class ChatSnapshotCache {
  ChatSnapshotCache(this._database);

  static const recentMessagesNamespace = 'chat.recent_messages';
  static const workflowViewsNamespace = 'chat.workflow_views';
  static const Duration _messagesTtl = Duration(hours: 12);
  static const Duration _workflowViewsTtl = Duration(hours: 12);
  static const int _maxMessageEntries = 120;
  static const int _maxConversationEntries = 48;

  final AppDatabase _database;

  Future<List<ChatMessage>> getRecentMessages({
    required String viewerId,
    required String cacheKey,
  }) async {
    final row = await _getFreshEntry(
      namespace: recentMessagesNamespace,
      entryKey: _entryKey(viewerId, cacheKey),
    );
    if (row == null) {
      return const [];
    }
    try {
      final payload = jsonDecode(row.payload) as Map<String, dynamic>;
      return (payload['messages'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((entry) => _decodeChatMessage(entry.cast<String, dynamic>()))
          .whereType<ChatMessage>()
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> putRecentMessages({
    required String viewerId,
    required String cacheKey,
    required List<ChatMessage> messages,
  }) async {
    final entryKey = _entryKey(viewerId, cacheKey);
    if (entryKey.isEmpty) {
      return;
    }
    final trimmed = messages.length > _maxMessageEntries
        ? messages.sublist(messages.length - _maxMessageEntries)
        : List<ChatMessage>.from(messages);
    await _database.featureCacheDao.putEntry(
      namespace: recentMessagesNamespace,
      entryKey: entryKey,
      payload: jsonEncode({
        'messages': trimmed.map(_encodeChatMessage).toList(growable: false),
      }),
      savedAtMs: DateTime.now().millisecondsSinceEpoch,
      ttlMs: _messagesTtl.inMilliseconds,
    );
    await _database.featureCacheDao.pruneNamespace(
      namespace: recentMessagesNamespace,
      maxEntries: _maxConversationEntries,
    );
  }

  Future<void> copyRecentMessages({
    required String viewerId,
    required String fromCacheKey,
    required String toCacheKey,
  }) async {
    final messages = await getRecentMessages(
      viewerId: viewerId,
      cacheKey: fromCacheKey,
    );
    if (messages.isEmpty) {
      return;
    }
    await putRecentMessages(
      viewerId: viewerId,
      cacheKey: toCacheKey,
      messages: messages,
    );
  }

  Future<void> deleteRecentMessages({
    required String viewerId,
    required String cacheKey,
  }) async {
    final entryKey = _entryKey(viewerId, cacheKey);
    if (entryKey.isEmpty) {
      return;
    }
    await _database.featureCacheDao.deleteEntry(
      namespace: recentMessagesNamespace,
      entryKey: entryKey,
    );
  }

  Future<List<chatpb.ConversationWorkflowView>> getWorkflowViews({
    required String viewerId,
    required String conversationId,
  }) async {
    final row = await _getFreshEntry(
      namespace: workflowViewsNamespace,
      entryKey: _entryKey(viewerId, conversationId),
    );
    if (row == null) {
      return const [];
    }
    try {
      final payload = jsonDecode(row.payload) as Map<String, dynamic>;
      return decodeProtoMessageListFromCache(
        payload['views'] as List<dynamic>? ?? const <dynamic>[],
        chatpb.ConversationWorkflowView.new,
      );
    } catch (_) {
      return const [];
    }
  }

  Future<void> putWorkflowViews({
    required String viewerId,
    required String conversationId,
    required List<chatpb.ConversationWorkflowView> views,
  }) async {
    final entryKey = _entryKey(viewerId, conversationId);
    if (entryKey.isEmpty) {
      return;
    }
    await _database.featureCacheDao.putEntry(
      namespace: workflowViewsNamespace,
      entryKey: entryKey,
      payload: jsonEncode({'views': encodeProtoMessageListForCache(views)}),
      savedAtMs: DateTime.now().millisecondsSinceEpoch,
      ttlMs: _workflowViewsTtl.inMilliseconds,
    );
    await _database.featureCacheDao.pruneNamespace(
      namespace: workflowViewsNamespace,
      maxEntries: _maxConversationEntries,
    );
  }

  Future<void> deleteWorkflowViews({
    required String viewerId,
    required String conversationId,
  }) async {
    final entryKey = _entryKey(viewerId, conversationId);
    if (entryKey.isEmpty) {
      return;
    }
    await _database.featureCacheDao.deleteEntry(
      namespace: workflowViewsNamespace,
      entryKey: entryKey,
    );
  }

  Future<FeatureCacheEntry?> _getFreshEntry({
    required String namespace,
    required String entryKey,
  }) async {
    if (entryKey.isEmpty) {
      return null;
    }
    final row = await _database.featureCacheDao.getEntry(
      namespace: namespace,
      entryKey: entryKey,
    );
    if (row == null) {
      return null;
    }
    final ttlMs = row.ttlMs;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (ttlMs != null && ttlMs > 0 && (nowMs - row.savedAtMs) > ttlMs) {
      await _database.featureCacheDao.deleteEntry(
        namespace: namespace,
        entryKey: entryKey,
      );
      return null;
    }
    await _database.featureCacheDao.touch(
      namespace: namespace,
      entryKey: entryKey,
      nowMs: nowMs,
    );
    return row;
  }

  String _entryKey(String viewerId, String cacheKey) {
    final normalizedViewerId = viewerId.trim();
    final normalizedCacheKey = cacheKey.trim();
    if (normalizedViewerId.isEmpty || normalizedCacheKey.isEmpty) {
      return '';
    }
    return '$normalizedViewerId::$normalizedCacheKey';
  }
}

Map<String, dynamic> _encodeChatMessage(ChatMessage message) {
  return {
    'id': message.id,
    'text': message.text,
    'isMe': message.isMe,
    'timeMs': message.time.millisecondsSinceEpoch,
    'type': message.type.name,
    'data': _jsonSafeValue(message.data),
    'mediaMetadata': message.mediaMetadata,
    'readByMe': message.readByMe,
    'readByUserIds': message.readByUserIds,
    'deliveredByUserIds': message.deliveredByUserIds,
    'workflowCardSnapshot': message.workflowCardSnapshot == null
        ? null
        : encodeProtoMessageForCache(message.workflowCardSnapshot!),
    'workflowInstanceId': message.workflowInstanceId,
    'workflowEventId': message.workflowEventId,
    'workflowVersion': message.workflowVersion,
    'workflowEventType': message.workflowEventType,
    'conversationSeq': message.conversationSeq,
  };
}

ChatMessage? _decodeChatMessage(Map<String, dynamic> payload) {
  final type = _messageTypeFromCache(payload['type'] as String?);
  final data = payload['data'];
  final mediaMetadata = payload['mediaMetadata'];
  return ChatMessage(
    id: payload['id'] as String?,
    text: payload['text'] as String?,
    isMe: payload['isMe'] as bool? ?? false,
    time: DateTime.fromMillisecondsSinceEpoch(
      (payload['timeMs'] as num?)?.toInt() ?? 0,
    ),
    type: type,
    data: data is Map ? data.cast<String, dynamic>() : null,
    mediaMetadata: mediaMetadata is Map
        ? mediaMetadata.map(
            (key, value) => MapEntry(key.toString(), value.toString()),
          )
        : null,
    readByMe: payload['readByMe'] as bool? ?? false,
    readByUserIds: (payload['readByUserIds'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toList(growable: false),
    deliveredByUserIds:
        (payload['deliveredByUserIds'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .toList(growable: false),
    workflowCardSnapshot: decodeProtoMessageFromCache(
      payload['workflowCardSnapshot'] as String?,
      gigv1.WorkflowCard.new,
    ),
    workflowInstanceId: payload['workflowInstanceId'] as String?,
    workflowEventId: payload['workflowEventId'] as String?,
    workflowVersion: (payload['workflowVersion'] as num?)?.toInt(),
    workflowEventType: payload['workflowEventType'] as String?,
    conversationSeq: (payload['conversationSeq'] as num?)?.toInt(),
  );
}

Object? _jsonSafeValue(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is String || value is num || value is bool) {
    return value;
  }
  if (value is Map) {
    return {
      for (final entry in value.entries)
        entry.key.toString(): _jsonSafeValue(entry.value),
    };
  }
  if (value is Iterable) {
    return value.map(_jsonSafeValue).toList(growable: false);
  }
  return value.toString();
}

MessageType _messageTypeFromCache(String? raw) {
  switch (raw) {
    case 'image':
      return MessageType.image;
    case 'video':
      return MessageType.video;
    case 'contentShare':
      return MessageType.contentShare;
    case 'profileShare':
      return MessageType.profileShare;
    case 'location':
      return MessageType.location;
    case 'file':
      return MessageType.file;
    case 'schedule':
      return MessageType.schedule;
    case 'connectionRequest':
      return MessageType.connectionRequest;
    case 'workflowEvent':
      return MessageType.workflowEvent;
    default:
      return MessageType.text;
  }
}

final chatSnapshotCacheProvider = Provider<ChatSnapshotCache>((ref) {
  return ChatSnapshotCache(ref.read(appDatabaseProvider));
});
