import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/feed/domain/feed_video.dart';
import 'package:vihi/features/video_player/presentation/widgets/video_scrubber.dart';

void main() {
  test('scrubber progress is disabled for a stale previous video', () {
    const firstVideo = FeedVideo(id: 'first');
    const secondVideo = FeedVideo(id: 'second');

    expect(
      shouldUseScrubberProgress(
        videos: const <FeedVideo>[firstVideo, secondVideo],
        currentIndex: 0,
        activeOwnerId: 'feed',
        poolOwnerId: 'feed',
        video: secondVideo,
      ),
      isFalse,
    );
  });

  test(
    'scrubber progress is enabled for the active owner and current video',
    () {
      const firstVideo = FeedVideo(id: 'first');
      const secondVideo = FeedVideo(id: 'second');

      expect(
        shouldUseScrubberProgress(
          videos: const <FeedVideo>[firstVideo, secondVideo],
          currentIndex: 1,
          activeOwnerId: 'feed',
          poolOwnerId: 'feed',
          video: secondVideo,
        ),
        isTrue,
      );
    },
  );
}
