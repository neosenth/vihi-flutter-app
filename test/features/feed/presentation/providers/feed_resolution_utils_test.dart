import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/domain/feed_video.dart';
import 'package:vihi/features/feed/presentation/providers/feed_resolution_utils.dart';

void main() {
  test(
    'collectFinalResolvedVideos returns the final resolver emission',
    () async {
      final finalVideos = await collectFinalResolvedVideos(
        Stream<List<FeedVideo>>.fromIterable([
          const [FeedVideo(id: 'video-1'), FeedVideo(id: 'video-2')],
          const [
            FeedVideo(
              id: 'video-1',
              hlsUrl: 'https://cdn/a.m3u8',
              isResolved: true,
            ),
            FeedVideo(id: 'video-2'),
          ],
          const [
            FeedVideo(
              id: 'video-1',
              hlsUrl: 'https://cdn/a.m3u8',
              isResolved: true,
            ),
            FeedVideo(
              id: 'video-2',
              hlsUrl: 'https://cdn/b.m3u8',
              isResolved: true,
            ),
          ],
        ]),
      );

      expect(finalVideos, hasLength(2));
      expect(finalVideos[0].isResolved, isTrue);
      expect(finalVideos[1].isResolved, isTrue);
      expect(finalVideos[1].hlsUrl, 'https://cdn/b.m3u8');
    },
  );

  test(
    'collectFinalResolvedVideos returns empty when the stream has no items',
    () async {
      final finalVideos = await collectFinalResolvedVideos(
        const Stream<List<FeedVideo>>.empty(),
      );

      expect(finalVideos, isEmpty);
    },
  );

  test('enrichFeedVideosWithCreators fills missing creator fields', () async {
    final enriched = await enrichFeedVideosWithCreators(
      [const FeedVideo(id: 'video-1', creatorId: 'creator-1', username: '')],
      (creatorIds) async {
        expect(creatorIds, ['creator-1']);
        return const {
          'creator-1': CreatorSummary(
            id: 'creator-1',
            username: 'alice',
            displayName: 'Alice',
            avatarUrl: 'https://cdn/avatar.jpg',
          ),
        };
      },
    );

    expect(enriched, hasLength(1));
    expect(enriched.first.username, 'alice');
    expect(enriched.first.displayName, 'Alice');
    expect(enriched.first.creatorAvatarUrl, 'https://cdn/avatar.jpg');
  });

  test(
    'enrichFeedVideosWithCreators preserves existing creator fields when resolver is empty',
    () async {
      final enriched = await enrichFeedVideosWithCreators([
        const FeedVideo(
          id: 'video-1',
          creatorId: 'creator-1',
          username: 'fallback-user',
        ),
      ], (_) async => const {});

      expect(enriched, hasLength(1));
      expect(enriched.first.username, 'fallback-user');
    },
  );

  test(
    'hydrateReadyFeedVideo resolves playback when feed video has no playable URL',
    () async {
      final hydrated = await hydrateReadyFeedVideo(
        const FeedVideo(
          id: 'video-1',
          creatorId: 'creator-1',
          isJob: true,
          jobSummary: FeedJobSummary(jobId: 'job-1'),
        ),
        resolveCreators: (_) async => const {
          'creator-1': CreatorSummary(id: 'creator-1', username: 'alice'),
        },
        resolvePlayback: (_) async => const FeedVideo(
          id: 'video-1',
          hlsUrl: 'https://cdn/video-1.m3u8',
          playbackUrlSource: 'resolver_fallback',
          isResolved: true,
        ),
      );

      expect(hydrated.username, 'alice');
      expect(hydrated.hlsUrl, 'https://cdn/video-1.m3u8');
      expect(hydrated.playbackUrlSource, 'resolver_fallback');
      expect(hydrated.isResolved, isTrue);
    },
  );

  test('isNetworkReadyFeedVideo requires complete network data', () {
    expect(
      isNetworkReadyFeedVideo(
        const FeedVideo(
          id: 'video-1',
          creatorId: 'creator-1',
          username: 'alice',
          hlsUrl: 'https://cdn/video-1.m3u8',
          isResolved: true,
        ),
      ),
      isTrue,
    );

    expect(
      isNetworkReadyFeedVideo(
        const FeedVideo(
          id: 'video-1',
          creatorId: 'creator-1',
          hlsUrl: 'https://cdn/video-1.m3u8',
          isResolved: true,
        ),
      ),
      isFalse,
    );
  });
}
