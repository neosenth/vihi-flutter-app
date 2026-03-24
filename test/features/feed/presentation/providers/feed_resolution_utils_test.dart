import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/domain/feed_video.dart';
import 'package:vihi/features/feed/presentation/providers/feed_resolution_utils.dart';

void main() {
  test('collectFinalResolvedVideos returns the final resolver emission', () async {
    final finalVideos = await collectFinalResolvedVideos(
      Stream<List<FeedVideo>>.fromIterable([
        const [
          FeedVideo(id: 'video-1'),
          FeedVideo(id: 'video-2'),
        ],
        const [
          FeedVideo(id: 'video-1', hlsUrl: 'https://cdn/a.m3u8', isResolved: true),
          FeedVideo(id: 'video-2'),
        ],
        const [
          FeedVideo(id: 'video-1', hlsUrl: 'https://cdn/a.m3u8', isResolved: true),
          FeedVideo(id: 'video-2', hlsUrl: 'https://cdn/b.m3u8', isResolved: true),
        ],
      ]),
    );

    expect(finalVideos, hasLength(2));
    expect(finalVideos[0].isResolved, isTrue);
    expect(finalVideos[1].isResolved, isTrue);
    expect(finalVideos[1].hlsUrl, 'https://cdn/b.m3u8');
  });

  test('collectFinalResolvedVideos returns empty when the stream has no items', () async {
    final finalVideos = await collectFinalResolvedVideos(
      const Stream<List<FeedVideo>>.empty(),
    );

    expect(finalVideos, isEmpty);
  });
}
