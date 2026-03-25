import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/cache/hls_preload_coordinator.dart';
import 'package:vihi/features/create_post/data/repositories/video_repository.dart';
import 'package:vihi/features/feed/data/feed_playback_resolver.dart';
import 'package:vihi/features/feed/domain/feed_video.dart';
import 'package:vihi/features/video_player/core/video_playback_preload_service.dart';

class _NoopTransport implements connect.Transport {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeVideoRepository extends VideoRepository {
  _FakeVideoRepository() : super(_NoopTransport());
}

class _RecordingResolver extends FeedPlaybackResolver {
  _RecordingResolver() : super(_FakeVideoRepository());

  @override
  Future<FeedVideo> resolveOne(String videoId) async {
    return FeedVideo(id: videoId, hlsUrl: hlsUrl, isResolved: true);
  }

  static const String hlsUrl =
      'https://media.vihi.neosenth.com/hls/video/master.m3u8';
}

class _RecordingCoordinator extends HlsPreloadCoordinator {
  _RecordingCoordinator({required this.unmetered})
    : super(
        resolvePlaybackUrl: (raw) => raw,
        isUnmeteredNetworkOverride: () async => unmetered,
      );

  final bool unmetered;
  final List<String> calls = <String>[];

  @override
  Future<bool> isUnmeteredNetwork() async => unmetered;

  @override
  Future<void> enqueueCurrentVideo(
    String rawHlsUrl, {
    required bool unmetered,
  }) async {
    calls.add('current:$rawHlsUrl:$unmetered');
  }

  @override
  Future<void> enqueueNeighborVideo(
    String rawHlsUrl, {
    required bool unmetered,
  }) async {
    calls.add('neighbor:$rawHlsUrl:$unmetered');
  }

  @override
  Future<void> enqueueManyNeighborVideos(
    Iterable<String> rawHlsUrls, {
    required bool unmetered,
  }) async {
    calls.add('many:${rawHlsUrls.join(",")}:$unmetered');
  }
}

void main() {
  test('preloadAhead warms current first and then nearby neighbors', () async {
    final coordinator = _RecordingCoordinator(unmetered: true);
    final service = VideoPlaybackPreloadService(
      coordinator,
      _RecordingResolver(),
    );
    final videos = <FeedVideo>[
      const FeedVideo(id: 'a', localFilePath: '/tmp/a.mp4'),
      const FeedVideo(id: 'b', localFilePath: '/tmp/b.mp4'),
      const FeedVideo(id: 'c', localFilePath: '/tmp/c.mp4'),
    ];

    await service.preloadAhead(videos, 1, count: 4, isUnmeteredOverride: true);

    expect(coordinator.calls, <String>[
      'current:file:///tmp/b.mp4:true',
      'many:file:///tmp/c.mp4,file:///tmp/a.mp4:true',
    ]);
  });

  test('grid and direct-url preloads use the neighbor policy', () async {
    final coordinator = _RecordingCoordinator(unmetered: false);
    final service = VideoPlaybackPreloadService(
      coordinator,
      _RecordingResolver(),
    );

    await service.preloadByVideoIds(
      const ['video-1', 'video-2'],
      max: 2,
      isUnmeteredOverride: false,
    );
    await service.preloadResolvedUrls(const [
      'https://media.vihi.neosenth.com/hls/a.m3u8',
    ], isUnmeteredOverride: false);

    expect(coordinator.calls, <String>[
      'neighbor:https://media.vihi.neosenth.com/hls/video/master.m3u8:false',
      'neighbor:https://media.vihi.neosenth.com/hls/video/master.m3u8:false',
      'many:https://media.vihi.neosenth.com/hls/a.m3u8:false',
    ]);
  });
}
