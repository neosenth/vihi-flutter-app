import '../../domain/feed_video.dart';

Future<List<FeedVideo>> collectFinalResolvedVideos(
  Stream<List<FeedVideo>> stream,
) async {
  List<FeedVideo> latest = const [];
  await for (final resolved in stream) {
    latest = resolved;
  }
  return latest;
}
