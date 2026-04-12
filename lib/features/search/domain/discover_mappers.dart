import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;

import '../../video_player/domain/feed_content_mappers.dart';
import 'entities/discover_home_data.dart';
import 'entities/hashtag_search_result.dart';
import 'entities/trending_search_query.dart';
import 'entities/user_search_result.dart';

DiscoverHomeData discoverHomeFromProto(
  feedv1.GetDiscoverHomeResponse response,
) {
  return DiscoverHomeData(
    sections: response.sections.map(discoverSectionFromProto).toList(),
    notice: response.hasNotice()
        ? discoverNoticeFromProto(response.notice)
        : null,
  );
}

DiscoverSectionPageData discoverSectionPageFromProto(
  feedv1.GetDiscoverSectionResponse response,
) {
  return DiscoverSectionPageData(
    section: discoverSectionFromProto(response.section),
    page: response.pagination.page.toInt(),
    hasMore: response.pagination.hasNext,
    notice: response.hasNotice()
        ? discoverNoticeFromProto(response.notice)
        : null,
  );
}

DiscoverHomeSectionData discoverSectionFromProto(
  feedv1.DiscoverSection section,
) {
  return DiscoverHomeSectionData(
    type: section.type,
    title: section.title,
    hasMore: section.hasMore,
    feedItems: section.feedItems.map(feedProtoToDomain).toList(),
    creators: section.creators.map(discoverCreatorFromProto).toList(),
    hashtags: section.hashtags.map(discoverHashtagFromProto).toList(),
    searchQueries: section.searchQueries
        .map(discoverSearchQueryFromProto)
        .toList(),
  );
}

DiscoverNoticeData discoverNoticeFromProto(feedv1.DiscoverHomeNotice notice) {
  return DiscoverNoticeData(
    type: notice.type,
    title: notice.title,
    message: notice.message,
  );
}

UserSearchResult discoverCreatorFromProto(feedv1.CreatorSummary creator) {
  return UserSearchResult(
    id: creator.id,
    username: creator.username,
    displayName: creator.displayName,
    firstName: creator.displayName,
    avatarUrl: creator.avatarUrl.isNotEmpty ? creator.avatarUrl : null,
    isFollowing: creator.isFollowing,
    followsViewer: creator.followsViewer,
  );
}

HashtagSearchResult discoverHashtagFromProto(feedv1.HashtagSummary hashtag) {
  return HashtagSearchResult(
    id: hashtag.id,
    name: hashtag.name,
    useCount: hashtag.useCount.toInt(),
  );
}

TrendingSearchQuery discoverSearchQueryFromProto(
  feedv1.SearchQuerySummary query,
) {
  return TrendingSearchQuery(
    query: query.query,
    useCount: query.useCount.toInt(),
  );
}
