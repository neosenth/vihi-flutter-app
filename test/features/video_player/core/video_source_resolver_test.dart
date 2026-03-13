import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/domain/feed_video.dart';
import 'package:vihi/features/video_player/core/video_source_resolver.dart';

void main() {
  test('returns validated production HLS source first', () {
    final video = FeedVideo(
      id: 'v1',
      hlsUrl: 'https://media.vihi.neosenth.com/video/master.m3u8',
      localFilePath: '/tmp/video.mp4',
    );

    final source = resolveVideoPlaybackSource(video);
    expect(source, 'https://media.vihi.neosenth.com/video/master.m3u8');
  });

  test('returns validated development HLS source first', () {
    final video = FeedVideo(
      id: 'v1-dev',
      hlsUrl: 'https://media.dev.vihi.neosenth.com/video/master.m3u8',
      localFilePath: '/tmp/video.mp4',
    );

    final source = resolveVideoPlaybackSource(video);
    expect(source, 'https://media.dev.vihi.neosenth.com/video/master.m3u8');
  });

  test('rejects unsafe local file extension', () {
    final video = FeedVideo(id: 'v2', localFilePath: '/tmp/not-video.txt');
    expect(resolveVideoPlaybackSource(video), isNull);
  });

  test('accepts absolute local video file path', () {
    final video = FeedVideo(id: 'v3', localFilePath: '/tmp/video.mp4');

    final source = resolveVideoPlaybackSource(video);
    expect(source, 'file:///tmp/video.mp4');
  });
}
