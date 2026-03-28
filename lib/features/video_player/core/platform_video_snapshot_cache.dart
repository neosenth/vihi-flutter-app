import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../../core/db/app_database.dart';
import '../../feed/domain/feed_content.dart';
import 'feed_content_snapshot_codec.dart';

/// Snapshot cache for platform-video surfaces outside main feed:
/// - profile creator-video list snapshots
/// - single shared-video snapshots
class PlatformVideoSnapshotCache {
  PlatformVideoSnapshotCache({
    this.ttl = const Duration(minutes: 20),
    AppDatabase? database,
  }) : _database = database ?? appDatabaseSingleton;

  final Duration ttl;
  final AppDatabase _database;

  static const _profilePrefix = 'platform_video_snapshot_v1_profile_';
  static const _sharedPrefix = 'platform_video_snapshot_v1_shared_';
  static const _namespace = 'platform_video_snapshot';
  static const _maxProfileDecodedVideos = 200;
  static int _profileHitCount = 0;
  static int _profileMissCount = 0;
  static int _profileStaleCount = 0;
  static int _sharedHitCount = 0;
  static int _sharedMissCount = 0;
  static int _sharedStaleCount = 0;

  static String debugStats() {
    return 'PlatformVideoSnapshotCache('
        'profileHits=$_profileHitCount, '
        'profileMisses=$_profileMissCount, '
        'profileStale=$_profileStaleCount, '
        'sharedHits=$_sharedHitCount, '
        'sharedMisses=$_sharedMissCount, '
        'sharedStale=$_sharedStaleCount'
        ')';
  }

  String _namespaceForViewer(String viewerId) {
    final normalizedViewerId = viewerId.trim();
    return '$_namespace|viewer:${Uri.encodeComponent(normalizedViewerId)}';
  }

  Future<List<feedv1.FeedItem>> getProfileVideos({
    required String viewerId,
    required String userId,
  }) async {
    final normalizedViewerId = viewerId.trim();
    if (normalizedViewerId.isEmpty || userId.isEmpty) return const [];
    final payload = await _readPayload(
      viewerId: normalizedViewerId,
      key: '$_profilePrefix$userId',
      onMiss: () => _profileMissCount++,
      onStale: () => _profileStaleCount++,
      debugLabel: 'profile:$userId',
    );
    if (payload == null) return const [];
    final encoded = payload['videos'] as List<dynamic>? ?? const [];
    final out = <feedv1.FeedItem>[];
    for (final item in encoded.take(_maxProfileDecodedVideos)) {
      if (item is! String || item.isEmpty) continue;
      try {
        final bytes = base64Decode(item);
        final decoded = feedv1.FeedItem.fromBuffer(bytes);
        if (!decoded.hasHeroMediaAssetId() ||
            decoded.heroMediaAssetId.isEmpty) {
          continue;
        }
        out.add(decoded);
      } catch (_) {
        // Ignore malformed entry, keep best-effort behavior.
      }
    }
    if (out.isNotEmpty) {
      _profileHitCount++;
      if (kDebugMode) {
        debugPrint(
          '[PlatformVideoSnapshotCache] profile hit userId=$userId count=${out.length}',
        );
      }
    } else {
      _profileMissCount++;
    }
    return out;
  }

  Future<void> putProfileVideos({
    required String viewerId,
    required String userId,
    required List<feedv1.FeedItem> videos,
  }) async {
    final normalizedViewerId = viewerId.trim();
    if (normalizedViewerId.isEmpty || userId.isEmpty) return;
    final encoded = videos.map((v) => base64Encode(v.writeToBuffer())).toList();
    await _writePayload(
      viewerId: normalizedViewerId,
      key: '$_profilePrefix$userId',
      payload: {'videos': encoded},
    );
  }

  Future<FeedContent?> getSharedVideo({
    required String viewerId,
    required String contentId,
  }) async {
    final normalizedViewerId = viewerId.trim();
    if (normalizedViewerId.isEmpty || contentId.isEmpty) return null;
    final payload = await _readPayload(
      viewerId: normalizedViewerId,
      key: '$_sharedPrefix$contentId',
      onMiss: () => _sharedMissCount++,
      onStale: () => _sharedStaleCount++,
      debugLabel: 'shared:$contentId',
    );
    if (payload == null) return null;
    final rawJson = payload['video'];
    final json = rawJson is Map ? rawJson.cast<String, dynamic>() : null;
    if (json == null) return null;
    final video = decodeFeedContentSnapshot(json);
    if (video.id.isEmpty) {
      _sharedMissCount++;
      return null;
    }
    _sharedHitCount++;
    if (kDebugMode) {
      debugPrint(
        '[PlatformVideoSnapshotCache] shared hit contentId=$contentId',
      );
    }
    return video;
  }

  Future<void> putSharedVideo({
    required String viewerId,
    required String contentId,
    required FeedContent video,
  }) async {
    final normalizedViewerId = viewerId.trim();
    if (normalizedViewerId.isEmpty || contentId.isEmpty) return;
    await _writePayload(
      viewerId: normalizedViewerId,
      key: '$_sharedPrefix$contentId',
      payload: {'video': encodeFeedContentSnapshot(video)},
    );
  }

  Future<Map<String, dynamic>?> _readPayload({
    required String viewerId,
    required String key,
    required VoidCallback onMiss,
    required VoidCallback onStale,
    required String debugLabel,
  }) async {
    try {
      final row = await _database.featureCacheDao.getEntry(
        namespace: _namespaceForViewer(viewerId),
        entryKey: key,
      );
      final raw = row?.payload;
      if (raw == null || raw.isEmpty) {
        onMiss();
        return null;
      }
      final decoded = jsonDecode(raw) as Map<String, dynamic>?;
      if (decoded == null) {
        onMiss();
        return null;
      }
      final savedAt = (decoded['savedAt'] as num?)?.toInt() ?? 0;
      final ageMs = DateTime.now().millisecondsSinceEpoch - savedAt;
      if (savedAt <= 0 || ageMs > ttl.inMilliseconds) {
        await _database.featureCacheDao.deleteEntry(
          namespace: _namespaceForViewer(viewerId),
          entryKey: key,
        );
        onStale();
        if (kDebugMode) {
          debugPrint(
            '[PlatformVideoSnapshotCache] stale key=$debugLabel ageMs=$ageMs ttlMs=${ttl.inMilliseconds}',
          );
        }
        return null;
      }
      return decoded;
    } catch (_) {
      onMiss();
      return null;
    }
  }

  Future<void> _writePayload({
    required String viewerId,
    required String key,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final body = {
        'savedAt': DateTime.now().millisecondsSinceEpoch,
        ...payload,
      };
      await _database.featureCacheDao.putEntry(
        namespace: _namespaceForViewer(viewerId),
        entryKey: key,
        payload: jsonEncode(body),
        savedAtMs: DateTime.now().millisecondsSinceEpoch,
      );
    } catch (_) {
      // Best effort cache.
    }
  }

  static Future<void> clearPersisted() async {
    try {
      await appDatabaseSingleton.featureCacheDao.clearAll();
      if (kDebugMode) {
        debugPrint('[PlatformVideoSnapshotCache] cleared persisted snapshots');
      }
    } catch (_) {
      // Best effort clear.
    }
  }

  Future<void> clearForViewer(String viewerId) async {
    final normalizedViewerId = viewerId.trim();
    if (normalizedViewerId.isEmpty) return;
    try {
      await _database.featureCacheDao.clearNamespace(
        _namespaceForViewer(normalizedViewerId),
      );
    } catch (_) {
      // Best effort clear.
    }
  }

  Future<void> clearAll() async {
    try {
      await _database.featureCacheDao.clearAll();
    } catch (_) {
      // Best effort clear.
    }
  }
}

final platformVideoSnapshotCacheProvider = Provider<PlatformVideoSnapshotCache>(
  (ref) => PlatformVideoSnapshotCache(ttl: const Duration(minutes: 20)),
);
