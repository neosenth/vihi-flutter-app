import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/profile/presentation/providers/user_videos_list_provider.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

void main() {
  group('UserVideosListState', () {
    test('uses backend total items for profile post count', () {
      final state = UserVideosListState(
        videos: [feedv1.FeedItem(), feedv1.FeedItem()],
        totalItems: 9,
      );

      expect(state.bestKnownTotalItems, 9);
    });

    test('falls back to hydrated videos while total is still loading', () {
      final state = UserVideosListState(
        videos: [feedv1.FeedItem(), feedv1.FeedItem(), feedv1.FeedItem()],
      );

      expect(state.bestKnownTotalItems, 3);
    });
  });
}
