import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

String feedVideoIdentity(feedv1.FeedItem video) {
  return video.contentId.trim();
}
