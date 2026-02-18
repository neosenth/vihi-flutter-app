import '../../feed/domain/feed_video.dart';

/// Shared hydration helpers to keep currently playing list stable while
/// appending cached/network updates with dedupe.
class VideoHydrationPolicy {
  /// Preserve [existing] order and append unseen videos from [incoming].
  static List<FeedVideo> appendWithDedupe(
    List<FeedVideo> existing,
    List<FeedVideo> incoming,
  ) {
    if (existing.isEmpty) return incoming;
    final byId = <String, FeedVideo>{};
    final ordered = <FeedVideo>[];
    for (final v in existing) {
      if (v.id.isEmpty || byId.containsKey(v.id)) continue;
      byId[v.id] = v;
      ordered.add(v);
    }
    for (final v in incoming) {
      if (v.id.isEmpty || byId.containsKey(v.id)) continue;
      byId[v.id] = v;
      ordered.add(v);
    }
    return ordered;
  }
}
