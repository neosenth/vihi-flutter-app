import '../../feed/domain/feed_content.dart';

/// Shared hydration helpers to keep currently playing list stable while
/// appending cached/network updates with dedupe.
class VideoHydrationPolicy {
  /// Preserve [existing] order and append unseen videos from [incoming].
  static List<FeedContent> appendWithDedupe(
    List<FeedContent> existing,
    List<FeedContent> incoming,
  ) {
    if (existing.isEmpty) return incoming;
    final byId = <String, FeedContent>{};
    final ordered = <FeedContent>[];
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
