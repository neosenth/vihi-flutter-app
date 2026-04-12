import 'package:vihi_api/feed/v1/feed.pbenum.dart' as feedv1;

import '../../../feed/domain/feed_content.dart';
import 'hashtag_search_result.dart';
import 'trending_search_query.dart';
import 'user_search_result.dart';

enum DiscoverTab { videos, people, topics }

enum DiscoverSearchMode { suggestions, results }

class DiscoverNoticeData {
  const DiscoverNoticeData({
    required this.type,
    this.title = '',
    this.message = '',
  });

  final feedv1.DiscoverHomeNoticeType type;
  final String title;
  final String message;
}

class DiscoverHomeSectionData {
  const DiscoverHomeSectionData({
    required this.type,
    this.title = '',
    this.hasMore = false,
    this.feedItems = const [],
    this.creators = const [],
    this.hashtags = const [],
    this.searchQueries = const [],
  });

  final feedv1.DiscoverSectionType type;
  final String title;
  final bool hasMore;
  final List<FeedContent> feedItems;
  final List<UserSearchResult> creators;
  final List<HashtagSearchResult> hashtags;
  final List<TrendingSearchQuery> searchQueries;

  bool get hasContent =>
      feedItems.isNotEmpty ||
      creators.isNotEmpty ||
      hashtags.isNotEmpty ||
      searchQueries.isNotEmpty;

  DiscoverHomeSectionData copyWith({
    feedv1.DiscoverSectionType? type,
    String? title,
    bool? hasMore,
    List<FeedContent>? feedItems,
    List<UserSearchResult>? creators,
    List<HashtagSearchResult>? hashtags,
    List<TrendingSearchQuery>? searchQueries,
  }) {
    return DiscoverHomeSectionData(
      type: type ?? this.type,
      title: title ?? this.title,
      hasMore: hasMore ?? this.hasMore,
      feedItems: feedItems ?? this.feedItems,
      creators: creators ?? this.creators,
      hashtags: hashtags ?? this.hashtags,
      searchQueries: searchQueries ?? this.searchQueries,
    );
  }
}

class DiscoverHomeData {
  const DiscoverHomeData({this.sections = const [], this.notice});

  final List<DiscoverHomeSectionData> sections;
  final DiscoverNoticeData? notice;

  DiscoverHomeData copyWith({
    List<DiscoverHomeSectionData>? sections,
    DiscoverNoticeData? notice,
  }) {
    return DiscoverHomeData(
      sections: sections ?? this.sections,
      notice: notice ?? this.notice,
    );
  }

  DiscoverHomeSectionData? sectionFor(feedv1.DiscoverSectionType type) {
    for (final section in sections) {
      if (section.type == type) {
        return section;
      }
    }
    return null;
  }
}

class DiscoverSectionPageData {
  const DiscoverSectionPageData({
    required this.section,
    this.page = 1,
    this.hasMore = false,
    this.notice,
  });

  final DiscoverHomeSectionData section;
  final int page;
  final bool hasMore;
  final DiscoverNoticeData? notice;
}
