import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/domain/feed_content.dart';
import 'package:vihi/features/video_player/core/video_source_resolver.dart';

void main() {
  test('falls back to local file when production HLS proxy is unavailable', () {
    final video = FeedContent(
      id: 'v1',
      hlsUrl: 'https://media.vihi.neosenth.com/video/master.m3u8',
      localFilePath: '/tmp/video.mp4',
    );

    final source = resolveVideoPlaybackSource(video);
    expect(source, 'file:///tmp/video.mp4');
  });

  test(
    'falls back to local file when development HLS proxy is unavailable',
    () {
      final video = FeedContent(
        id: 'v1-dev',
        hlsUrl: 'https://media.dev.vihi.neosenth.com/video/master.m3u8',
        localFilePath: '/tmp/video.mp4',
      );

      final source = resolveVideoPlaybackSource(video);
      expect(source, 'file:///tmp/video.mp4');
    },
  );

  test(
    'returns null when authenticated HLS proxy is unavailable and no local file exists',
    () {
      final video = FeedContent(
        id: 'v1-remote-only',
        hlsUrl: 'https://media.vihi.neosenth.com/video/master.m3u8',
      );

      final source = resolveVideoPlaybackSource(video);
      expect(source, isNull);
    },
  );

  test('rejects unsafe local file extension', () {
    final video = FeedContent(id: 'v2', localFilePath: '/tmp/not-video.txt');
    expect(resolveVideoPlaybackSource(video), isNull);
  });

  test('accepts absolute local video file path', () {
    final video = FeedContent(id: 'v3', localFilePath: '/tmp/video.mp4');

    final source = resolveVideoPlaybackSource(video);
    expect(source, 'file:///tmp/video.mp4');
  });
}
