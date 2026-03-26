import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/db/app_database.dart';
import 'package:vihi/features/feed/data/feed_creator_cache.dart';
import 'package:vihi/features/feed/data/feed_playback_cache.dart';
import 'package:vihi/features/feed/data/feed_snapshot_cache.dart';
import 'package:vihi/features/feed/domain/feed_video.dart';
import 'package:vihi/features/video_player/core/platform_video_snapshot_cache.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  group('FeedSnapshotCache', () {
    test('scopes snapshots by viewer and ignores empty viewers', () async {
      final cache = FeedSnapshotCache(database: database);
      final videoA = FeedVideo(id: 'a', hlsUrl: 'https://a');
      final videoB = FeedVideo(id: 'b', hlsUrl: 'https://b');

      await cache.put(
        viewerId: 'viewer-a',
        modeKey: 'forYou',
        videos: [videoA],
      );
      await cache.put(
        viewerId: 'viewer-b',
        modeKey: 'forYou',
        videos: [videoB],
      );
      await cache.put(viewerId: '', modeKey: 'forYou', videos: [videoB]);

      expect(
        await cache.get(viewerId: 'viewer-a', modeKey: 'forYou'),
        hasLength(1),
      );
      expect(
        (await cache.get(viewerId: 'viewer-a', modeKey: 'forYou')).first.id,
        'a',
      );
      expect(
        (await cache.get(viewerId: 'viewer-b', modeKey: 'forYou')).first.id,
        'b',
      );
      expect(await cache.get(viewerId: '', modeKey: 'forYou'), isEmpty);
    });
  });

  group('FeedPlaybackCache', () {
    test('scopes playback rows by viewer and clears one viewer only', () async {
      final cache = FeedPlaybackCache(database: database);
      final resolvedA = FeedVideo(
        id: 'video-1',
        hlsUrl: 'https://cdn.example/a.m3u8',
        playbackUrlSource: 'resolver',
        thumbnailUrl: 'https://cdn.example/a.jpg',
        isResolved: true,
      );
      final resolvedB = FeedVideo(
        id: 'video-1',
        hlsUrl: 'https://cdn.example/b.m3u8',
        playbackUrlSource: 'resolver',
        thumbnailUrl: 'https://cdn.example/b.jpg',
        isResolved: true,
      );

      await cache.put(viewerId: 'viewer-a', video: resolvedA);
      await cache.put(viewerId: 'viewer-b', video: resolvedB);

      expect(
        (await cache.get(viewerId: 'viewer-a', videoId: 'video-1'))?.hlsUrl,
        'https://cdn.example/a.m3u8',
      );
      expect(
        (await cache.get(viewerId: 'viewer-b', videoId: 'video-1'))?.hlsUrl,
        'https://cdn.example/b.m3u8',
      );

      await cache.clearForViewer('viewer-a');
      expect(await cache.get(viewerId: 'viewer-a', videoId: 'video-1'), isNull);
      expect(
        (await cache.get(viewerId: 'viewer-b', videoId: 'video-1'))?.hlsUrl,
        'https://cdn.example/b.m3u8',
      );
    });
  });

  group('FeedCreatorCache', () {
    test('scopes creator summaries by viewer', () async {
      final cache = FeedCreatorCache(database: database);
      const summaryA = CreatorSummary(id: 'creator-1', username: 'alice');
      const summaryB = CreatorSummary(id: 'creator-1', username: 'bob');

      await cache.put(viewerId: 'viewer-a', summary: summaryA);
      await cache.put(viewerId: 'viewer-b', summary: summaryB);

      expect(
        (await cache.get(
          viewerId: 'viewer-a',
          creatorId: 'creator-1',
        ))?.username,
        'alice',
      );
      expect(
        (await cache.get(
          viewerId: 'viewer-b',
          creatorId: 'creator-1',
        ))?.username,
        'bob',
      );
    });
  });

  group('PlatformVideoSnapshotCache', () {
    test('scopes profile and shared snapshots by viewer', () async {
      final cache = PlatformVideoSnapshotCache(database: database);
      final profileVideoA = feedv1.FeedVideo()..videoId = 'profile-a-1';
      final profileVideoB = feedv1.FeedVideo()..videoId = 'profile-b-1';
      final sharedVideoA = FeedVideo(
        id: 'shared-1',
        hlsUrl: 'https://cdn.example/shared-a.m3u8',
      );
      final sharedVideoB = FeedVideo(
        id: 'shared-1',
        hlsUrl: 'https://cdn.example/shared-b.m3u8',
      );

      await cache.putProfileVideos(
        viewerId: 'viewer-a',
        userId: 'profile-user',
        videos: [profileVideoA],
      );
      await cache.putProfileVideos(
        viewerId: 'viewer-b',
        userId: 'profile-user',
        videos: [profileVideoB],
      );
      await cache.putSharedVideo(
        viewerId: 'viewer-a',
        videoId: 'shared-1',
        video: sharedVideoA,
      );
      await cache.putSharedVideo(
        viewerId: 'viewer-b',
        videoId: 'shared-1',
        video: sharedVideoB,
      );

      expect(
        (await cache.getProfileVideos(
          viewerId: 'viewer-a',
          userId: 'profile-user',
        )).single.videoId,
        'profile-a-1',
      );
      expect(
        (await cache.getProfileVideos(
          viewerId: 'viewer-b',
          userId: 'profile-user',
        )).single.videoId,
        'profile-b-1',
      );
      expect(
        (await cache.getSharedVideo(
          viewerId: 'viewer-a',
          videoId: 'shared-1',
        ))?.hlsUrl,
        'https://cdn.example/shared-a.m3u8',
      );
      expect(
        (await cache.getSharedVideo(
          viewerId: 'viewer-b',
          videoId: 'shared-1',
        ))?.hlsUrl,
        'https://cdn.example/shared-b.m3u8',
      );

      await cache.clearForViewer('viewer-a');
      expect(
        await cache.getProfileVideos(
          viewerId: 'viewer-a',
          userId: 'profile-user',
        ),
        isEmpty,
      );
      expect(
        (await cache.getProfileVideos(
          viewerId: 'viewer-b',
          userId: 'profile-user',
        )).single.videoId,
        'profile-b-1',
      );
    });
  });
}
