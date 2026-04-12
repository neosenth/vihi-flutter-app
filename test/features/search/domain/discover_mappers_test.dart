import 'package:flutter_test/flutter_test.dart';
import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:vihi/features/search/domain/discover_mappers.dart';
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import 'package:vihi_api/feed/v1/feed.pbenum.dart' as feedenum;

void main() {
  test('discoverHomeFromProto maps sections and notice', () {
    final response = feedv1.GetDiscoverHomeResponse(
      sections: [
        feedv1.DiscoverSection(
          type: feedenum.DiscoverSectionType.DISCOVER_SECTION_TYPE_RECOMMENDED,
          title: 'Recommended',
        ),
        feedv1.DiscoverSection(
          type: feedenum.DiscoverSectionType.DISCOVER_SECTION_TYPE_PEOPLE,
          title: 'People',
          creators: [
            feedv1.CreatorSummary(
              id: 'user-1',
              username: 'sarah_styles',
              displayName: 'Sarah Sharma',
              avatarUrl: 'https://example.com/avatar.png',
              isFollowing: true,
              followsViewer: true,
            ),
          ],
        ),
        feedv1.DiscoverSection(
          type: feedenum.DiscoverSectionType.DISCOVER_SECTION_TYPE_TOPICS,
          title: 'Topics',
          hashtags: [
            feedv1.HashtagSummary(
              id: 'tag-1',
              name: 'Tools',
              useCount: $fixnum.Int64(12),
            ),
          ],
          searchQueries: [
            feedv1.SearchQuerySummary(
              query: 'plumber near me',
              useCount: $fixnum.Int64(7),
            ),
          ],
        ),
      ],
      notice: feedv1.DiscoverHomeNotice(
        type: feedenum
            .DiscoverHomeNoticeType
            .DISCOVER_HOME_NOTICE_TYPE_LOCATION_STALE,
        title: 'Location stale',
        message: 'Refresh location for nearby jobs.',
      ),
    );

    final mapped = discoverHomeFromProto(response);

    expect(mapped.sections, hasLength(3));
    expect(mapped.notice?.title, 'Location stale');
    expect(
      mapped
          .sectionFor(
            feedenum.DiscoverSectionType.DISCOVER_SECTION_TYPE_RECOMMENDED,
          )
          ?.title,
      'Recommended',
    );
    expect(
      mapped
          .sectionFor(feedenum.DiscoverSectionType.DISCOVER_SECTION_TYPE_PEOPLE)
          ?.creators
          .first
          .displayName,
      'Sarah Sharma',
    );
    expect(
      mapped
          .sectionFor(feedenum.DiscoverSectionType.DISCOVER_SECTION_TYPE_PEOPLE)
          ?.creators
          .first
          .isFollowing,
      isTrue,
    );
    expect(
      mapped
          .sectionFor(feedenum.DiscoverSectionType.DISCOVER_SECTION_TYPE_PEOPLE)
          ?.creators
          .first
          .followsViewer,
      isTrue,
    );
    expect(
      mapped
          .sectionFor(feedenum.DiscoverSectionType.DISCOVER_SECTION_TYPE_TOPICS)
          ?.hashtags
          .first
          .name,
      'Tools',
    );
    expect(
      mapped
          .sectionFor(feedenum.DiscoverSectionType.DISCOVER_SECTION_TYPE_TOPICS)
          ?.searchQueries
          .first
          .query,
      'plumber near me',
    );
  });
}
