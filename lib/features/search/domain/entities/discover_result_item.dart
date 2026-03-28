import 'user_search_result.dart';
import 'content_search_result.dart';
import 'hashtag_search_result.dart';

/// Union type for a single discover search result (user, video, or hashtag).
sealed class DiscoverResultItem {
  const DiscoverResultItem();
}

final class DiscoverResultUser extends DiscoverResultItem {
  final UserSearchResult user;

  const DiscoverResultUser(this.user);
}

final class DiscoverResultVideo extends DiscoverResultItem {
  final ContentSearchResult video;

  const DiscoverResultVideo(this.video);
}

final class DiscoverResultHashtag extends DiscoverResultItem {
  final HashtagSearchResult hashtag;

  const DiscoverResultHashtag(this.hashtag);
}
