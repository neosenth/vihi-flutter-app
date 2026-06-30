import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/feed/v1/feed.pbenum.dart' as feedv1;

import '../../../../app.dart';
import '../../../../core/util/user_display_name.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/services/viewer_location_coordinator.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../feed/domain/feed_content.dart';
import '../../domain/entities/discover_home_data.dart';
import '../../domain/entities/hashtag_search_result.dart';
import '../../domain/entities/trending_search_query.dart';
import '../../domain/entities/user_search_result.dart';
import '../discover_route_args.dart';
import '../providers/discover_home_provider.dart';
import '../widgets/discover_common_widgets.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  DiscoverTab _activeTab = DiscoverTab.videos;

  // One-shot guard so we attempt the silent location resolve at most once per
  // location-notice episode (reset when the notice clears).
  bool _autoLocationResolveAttempted = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // When the backend asks for a better location (coarse/missing notice) and
    // the OS permission is ALREADY granted, silently resolve+sync precise
    // location once and refresh — so the banner self-heals instead of nagging a
    // user who already granted permission. This lives on the active UI surface
    // (not the passive feed/discover data providers, which must never init GPS).
    ref.listen<AsyncValue<DiscoverHomeData>>(
      discoverHomeProvider,
      (_, next) => _maybeAutoResolveLocation(next),
    );

    final homeAsync = ref.watch(discoverHomeProvider);
    // Defensive: GoRouter.of (used by context.canPop) throws when no router is
    // in the tree (e.g. widget tests that host this screen directly). In the
    // real app a router is always present, so this is behaviour-identical.
    final canPop = GoRouter.maybeOf(context)?.canPop() ?? false;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        automaticallyImplyLeading: false,
        leading: canPop
            ? Padding(
                padding: const EdgeInsets.only(top: 12),
                child: IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: Icon(
                    Iconsax.arrow_left_2_copy,
                    color: colors.iconPrimary,
                  ),
                  onPressed: () => context.pop(),
                ),
              )
            : null,
        titleSpacing: canPop ? 0 : AppSpacing.pagePaddingHorizontal,
        toolbarHeight: 76,
        title: Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 2),
          child: _DiscoverSearchTrigger(
            hintText: context.l10n.searchPeopleOrServices,
            onTap: _openSearchOverlay,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(top: 12, right: 4),
            child: IconButton(
              tooltip: context.l10n.categoryBrowseTitle,
              icon: Icon(
                Iconsax.category_copy,
                color: colors.iconPrimary,
              ),
              onPressed: () => context.push(AppRoutes.categoryBrowse),
            ),
          ),
        ],
      ),
      body: homeAsync.when(
        data: _buildLoadedBody,
        loading: () => _DiscoverHomeSkeleton(activeTab: _activeTab),
        error: (error, _) => _DiscoverErrorState(
          message: error.toString(),
          onRetry: () => ref.read(discoverHomeProvider.notifier).refresh(),
        ),
      ),
    );
  }

  Widget _buildLoadedBody(DiscoverHomeData home) {
    final colors = context.colors;
    final notice = _effectiveNotice(home);
    final recommendedSection = home.sectionFor(
      feedv1.DiscoverSectionType.DISCOVER_SECTION_TYPE_RECOMMENDED,
    );

    return RefreshIndicator(
      color: colors.primary,
      onRefresh: () => ref.read(discoverHomeProvider.notifier).refresh(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          if (notice != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: DiscoverNoticeCard(
                  title: notice.title,
                  message: notice.message,
                  onTap: _noticeTapFor(notice),
                ),
              ),
            ),
          if (recommendedSection != null &&
              recommendedSection.feedItems.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: _RecommendedRail(
                  title: recommendedSection.title.isNotEmpty
                      ? recommendedSection.title
                      : 'Recommended',
                  items: recommendedSection.feedItems,
                  onSeeAll: () => _openSection(
                    DiscoverSectionRouteArgs(
                      sectionType: recommendedSection.type,
                      title: recommendedSection.title.isNotEmpty
                          ? recommendedSection.title
                          : 'Recommended',
                    ),
                  ),
                ),
              ),
            ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _DiscoverTabsHeaderDelegate(
              minExtent: 52,
              maxExtent: 52,
              child: Container(
                color: colors.background,
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                child: _DiscoverTabs(
                  activeTab: _activeTab,
                  onChanged: (tab) => setState(() => _activeTab = tab),
                ),
              ),
            ),
          ),
          ..._buildTabSlivers(home),
        ],
      ),
    );
  }

  List<Widget> _buildTabSlivers(DiscoverHomeData home) {
    switch (_activeTab) {
      case DiscoverTab.videos:
        return _buildVideoSlivers(home);
      case DiscoverTab.people:
        return _buildPeopleSlivers(home);
      case DiscoverTab.topics:
        return _buildTopicSlivers(home);
    }
  }

  List<Widget> _buildVideoSlivers(DiscoverHomeData home) {
    final videosSection = home.sectionFor(
      feedv1.DiscoverSectionType.DISCOVER_SECTION_TYPE_VIDEOS,
    );
    final recommendedSection = home.sectionFor(
      feedv1.DiscoverSectionType.DISCOVER_SECTION_TYPE_RECOMMENDED,
    );
    final items = videosSection?.feedItems.isNotEmpty == true
        ? videosSection!.feedItems
        : recommendedSection?.feedItems ?? const <FeedContent>[];
    if (items.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _DiscoverEmptyState(
            message: context.l10n.discoverEmptyStateMessage,
            onAction: () => _openSearchOverlay(),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(2, 4, 2, 24),
        sliver: SliverGrid(
          delegate: SliverChildBuilderDelegate((context, index) {
            final video = items[index];
            return DiscoverGridVideoTile(
              video: video,
              onTap: () => _openVideo(context, video),
            );
          }, childCount: items.length),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: kDiscoverGridSpacing,
            crossAxisSpacing: kDiscoverGridSpacing,
            childAspectRatio: 3 / 4,
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildPeopleSlivers(DiscoverHomeData home) {
    final peopleSection = home.sectionFor(
      feedv1.DiscoverSectionType.DISCOVER_SECTION_TYPE_PEOPLE,
    );
    final people = peopleSection?.creators ?? const <UserSearchResult>[];
    if (people.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _DiscoverEmptyState(
            message: context.l10n.discoverPeopleEmptyMessage,
          ),
        ),
      ];
    }

    return [
      SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final user = people[index];
          return DiscoverUserTile(
            user: user,
            onTap: () => _openProfile(user),
            onMessageTap: () => _openChat(user),
            onFollowToggle: () =>
                ref.read(discoverHomeProvider.notifier).toggleFollow(user.id),
          );
        }, childCount: people.length),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 24)),
    ];
  }

  List<Widget> _buildTopicSlivers(DiscoverHomeData home) {
    final topicsSection = home.sectionFor(
      feedv1.DiscoverSectionType.DISCOVER_SECTION_TYPE_TOPICS,
    );
    final hashtags = topicsSection?.hashtags ?? const <HashtagSearchResult>[];
    final searches =
        topicsSection?.searchQueries ?? const <TrendingSearchQuery>[];

    if (hashtags.isEmpty && searches.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _DiscoverEmptyState(
            message: context.l10n.discoverTopicsEmptyMessage,
          ),
        ),
      ];
    }

    final children = <Widget>[
      if (hashtags.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: _InlineSectionLabel(label: context.l10n.trendingHashtags),
        ),
        ...hashtags.map(
          (topic) => DiscoverHashtagTile(
            hashtag: topic,
            onTap: () => _openTopic(topic),
          ),
        ),
      ],
      if (searches.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
          child: _InlineSectionLabel(label: context.l10n.trendingSearches),
        ),
        ...searches.map(
          (query) => DiscoverTrendingSearchTile(
            query: query,
            onTap: () => _openTrendingSearch(query.query),
          ),
        ),
      ],
      const SizedBox(height: 24),
    ];

    return [SliverList(delegate: SliverChildListDelegate(children))];
  }

  DiscoverNoticeData? _effectiveNotice(DiscoverHomeData home) {
    return home.notice;
  }

  VoidCallback? _noticeTapFor(DiscoverNoticeData notice) {
    return _isLocationActionableNotice(notice)
        ? () => unawaited(_handleLocationNoticeTap())
        : null;
  }

  bool _isLocationActionableNotice(DiscoverNoticeData notice) {
    switch (notice.type) {
      case feedv1
          .DiscoverHomeNoticeType
          .DISCOVER_HOME_NOTICE_TYPE_MISSING_LOCATION:
      case feedv1
          .DiscoverHomeNoticeType
          .DISCOVER_HOME_NOTICE_TYPE_LOCATION_STALE:
        return true;
      case feedv1.DiscoverHomeNoticeType.DISCOVER_HOME_NOTICE_TYPE_UNSPECIFIED:
        return false;
    }
    return false;
  }

  void _maybeAutoResolveLocation(AsyncValue<DiscoverHomeData> value) {
    final notice = value.value?.notice;
    if (notice == null || !_isLocationActionableNotice(notice)) {
      // No location banner showing → allow a fresh attempt next time one appears.
      _autoLocationResolveAttempted = false;
      return;
    }
    if (_autoLocationResolveAttempted) {
      return;
    }
    _autoLocationResolveAttempted = true;
    unawaited(_autoResolveLocationIfGranted());
  }

  /// Silently syncs precise location and refreshes discover, but only when the
  /// OS permission is already granted (never prompts). If permission is not
  /// granted — or anything fails — the actionable banner remains for a manual tap.
  Future<void> _autoResolveLocationIfGranted() async {
    try {
      if (PermissionService.isRequestInFlight) return;
      final status = await PermissionService.getStatus(
        AppPermissionKind.location,
      );
      if (!mounted || !status.hasAccess) return;

      await ref
          .read(viewerLocationCoordinatorProvider)
          .ensureFreshLocationForFeed(maxWait: const Duration(seconds: 2));
      if (!mounted) return;
      await ref.read(discoverHomeProvider.notifier).refresh();
    } catch (_) {
      // Best-effort: leave the banner actionable so the user can resolve it.
    }
  }

  Future<void> _handleLocationNoticeTap() async {
    if (PermissionService.isRequestInFlight) return;

    var status = await PermissionService.getStatus(AppPermissionKind.location);
    if (!mounted) return;

    if (!status.hasAccess) {
      await PermissionService.requestPermission(
        context,
        kind: AppPermissionKind.location,
        deniedRationale: PermissionService.defaultDeniedRationale(
          context,
          AppPermissionKind.location,
        ),
      );
      if (!mounted) return;
      status = await PermissionService.getStatus(AppPermissionKind.location);
      if (!mounted) return;
    }

    if (!status.hasAccess) return;

    await ref
        .read(viewerLocationCoordinatorProvider)
        .ensureFreshLocationForFeed(maxWait: const Duration(seconds: 2));
    if (!mounted) return;
    await ref.read(discoverHomeProvider.notifier).refresh();
  }

  void _openSearchOverlay({
    DiscoverSearchOverlayArgs args = const DiscoverSearchOverlayArgs(),
  }) {
    context.push(AppRoutes.search, extra: args);
  }

  void _openSection(DiscoverSectionRouteArgs args) {
    context.push(AppRoutes.discoverSection, extra: args);
  }

  void _openProfile(UserSearchResult user) {
    final userId = user.id.trim();
    if (userId.isEmpty) {
      return;
    }
    context.push(AppRoutes.viewProfileWithUser(userId));
  }

  void _openChat(UserSearchResult user) {
    final userId = user.id.trim();
    if (userId.isEmpty) {
      return;
    }
    final displayName = userFullNameOrUsername(
      displayName: user.displayName,
      username: user.username,
    );
    context.push(
      AppRoutes.chat,
      extra: {'otherUserId': userId, 'userName': displayName},
    );
  }

  void _openTopic(HashtagSearchResult hashtag) {
    _openSearchOverlay(
      args: DiscoverSearchOverlayArgs(
        initialQuery: '#${hashtag.name}',
        initialTab: DiscoverTab.videos,
        submitOnOpen: true,
      ),
    );
  }

  void _openTrendingSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _openSearchOverlay(
      args: DiscoverSearchOverlayArgs(
        initialQuery: trimmed,
        initialTab: DiscoverTab.videos,
        submitOnOpen: true,
      ),
    );
  }
}

const double _kRailGap = 12;

// Horizontal "Recommended" rail. Finite and manually scrolled: the cards are
// shown in order and capped by a single "See more" card at the end. Card size
// scales with the available width so the layout stays balanced from small
// phones to tablets.
class _RecommendedRail extends StatelessWidget {
  const _RecommendedRail({
    required this.title,
    required this.items,
    required this.onSeeAll,
  });

  final String title;
  final List<FeedContent> items;
  final VoidCallback onSeeAll;

  // Keep the card's portrait proportions constant while the width flexes.
  static const double _cardAspect =
      DiscoverRailCard.cardWidth / DiscoverRailCard.cardHeight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DiscoverSectionHeader(title: title, onSeeAll: onSeeAll),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final metrics = _railMetrics(constraints.maxWidth);
            return SizedBox(
              height: metrics.cardHeight,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.zero,
                physics: const BouncingScrollPhysics(),
                // Real cards plus one trailing "See more" card.
                itemCount: items.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: _kRailGap),
                itemBuilder: (context, index) {
                  if (index == items.length) {
                    return _RailSeeMoreCard(
                      width: metrics.cardWidth,
                      height: metrics.cardHeight,
                      onTap: onSeeAll,
                    );
                  }
                  final video = items[index];
                  return DiscoverRailCard(
                    video: video,
                    width: metrics.cardWidth,
                    height: metrics.cardHeight,
                    onTap: () => _openVideo(context, video),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  // Aim for ~1.8 cards across so one large card shows with the next peeking,
  // then clamp so cards never get cramped on small screens or oversized on
  // tablets.
  _RailMetrics _railMetrics(double availableWidth) {
    final raw = (availableWidth - _kRailGap) / 1.8;
    final cardWidth = raw.clamp(190.0, 250.0);
    final cardHeight = cardWidth / _cardAspect;
    return _RailMetrics(cardWidth: cardWidth, cardHeight: cardHeight);
  }
}

class _RailMetrics {
  const _RailMetrics({required this.cardWidth, required this.cardHeight});

  final double cardWidth;
  final double cardHeight;
}

// Terminal card for the rail: tapping it opens the full "Recommended" section.
class _RailSeeMoreCard extends StatelessWidget {
  const _RailSeeMoreCard({
    required this.width,
    required this.height,
    required this.onTap,
  });

  final double width;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      width: width,
      height: height,
      child: VihiPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.backgroundSecondary,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.border.withValues(alpha: 0.8)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.background,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Iconsax.arrow_right_3_copy,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.seeAllLabel,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiscoverSearchTrigger extends StatelessWidget {
  const _DiscoverSearchTrigger({required this.hintText, required this.onTap});

  final String hintText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: colors.surface2,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colors.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                hintText,
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: 15,
                ),
              ),
            ),
            Icon(
              Iconsax.search_normal_copy,
              color: colors.textPrimary,
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscoverTabs extends StatelessWidget {
  const _DiscoverTabs({required this.activeTab, required this.onChanged});

  final DiscoverTab activeTab;
  final ValueChanged<DiscoverTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _DiscoverTabButton(
            label: context.l10n.videosTabLabel,
            isSelected: activeTab == DiscoverTab.videos,
            onTap: () => onChanged(DiscoverTab.videos),
          ),
        ),
        Expanded(
          child: _DiscoverTabButton(
            label: context.l10n.peopleTabLabel,
            isSelected: activeTab == DiscoverTab.people,
            onTap: () => onChanged(DiscoverTab.people),
          ),
        ),
        Expanded(
          child: _DiscoverTabButton(
            label: context.l10n.topicsTabLabel,
            isSelected: activeTab == DiscoverTab.topics,
            onTap: () => onChanged(DiscoverTab.topics),
          ),
        ),
      ],
    );
  }
}

class _DiscoverTabButton extends StatelessWidget {
  const _DiscoverTabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? colors.primary : colors.textSecondary,
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            height: 2.5,
            width: isSelected ? 44 : 0,
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscoverTabsHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _DiscoverTabsHeaderDelegate({
    required this.minExtent,
    required this.maxExtent,
    required this.child,
  });

  @override
  final double minExtent;

  @override
  final double maxExtent;

  final Widget child;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    // Always fill the declared extent so the painted height matches
    // layoutExtent — a shorter child (e.g. the skeleton tabs) would otherwise
    // produce paintExtent < layoutExtent and trip a SliverGeometry assertion.
    final colors = context.colors;
    return SizedBox(
      height: maxExtent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.background,
          border: Border(
            bottom: BorderSide(color: colors.border.withValues(alpha: 0.8)),
          ),
        ),
        child: child,
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _DiscoverTabsHeaderDelegate oldDelegate) {
    return oldDelegate.minExtent != minExtent ||
        oldDelegate.maxExtent != maxExtent ||
        oldDelegate.child != child;
  }
}

class _InlineSectionLabel extends StatelessWidget {
  const _InlineSectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: context.colors.textSecondary,
      ),
    );
  }
}

class _DiscoverEmptyState extends StatelessWidget {
  const _DiscoverEmptyState({required this.message, this.onAction});

  final String message;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: VihiEmptyState(
        title: message,
        icon: Iconsax.search_normal_copy,
        contentPadding: EdgeInsets.zero,
        action: onAction == null
            ? null
            : ElevatedButton(
                onPressed: onAction,
                child: Text(context.l10n.searchActionLabel),
              ),
      ),
    );
  }
}

class _DiscoverHomeSkeleton extends StatelessWidget {
  const _DiscoverHomeSkeleton({required this.activeTab});

  final DiscoverTab activeTab;

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonGroup(
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const VihiSkeletonLine(width: 140, height: 18),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 214,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 3,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        return const SizedBox(
                          width: 132,
                          child: VihiSkeletonVideoTile(),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _DiscoverTabsHeaderDelegate(
              minExtent: 52,
              maxExtent: 52,
              child: Container(
                color: context.colors.background,
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                child: const _DiscoverTabsSkeleton(),
              ),
            ),
          ),
          if (activeTab == DiscoverTab.people)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => const VihiSkeletonUserRow(),
                childCount: 6,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(2, 4, 2, 24),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => const VihiSkeletonVideoTile(),
                  childCount: 12,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: kDiscoverGridSpacing,
                  crossAxisSpacing: kDiscoverGridSpacing,
                  childAspectRatio: 3 / 4,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DiscoverTabsSkeleton extends StatelessWidget {
  const _DiscoverTabsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: VihiSkeleton(
            height: 36,
            borderRadius: BorderRadius.all(Radius.circular(999)),
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: VihiSkeleton(
            height: 36,
            borderRadius: BorderRadius.all(Radius.circular(999)),
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: VihiSkeleton(
            height: 36,
            borderRadius: BorderRadius.all(Radius.circular(999)),
          ),
        ),
      ],
    );
  }
}

class _DiscoverErrorState extends StatelessWidget {
  const _DiscoverErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: context.colors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              child: Text(context.l10n.retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}

void _openVideo(BuildContext context, FeedContent video) {
  final contentId = video.contentId.trim();
  if (contentId.isEmpty) {
    return;
  }
  context.push(AppRoutes.videoShareWith(contentId));
}
