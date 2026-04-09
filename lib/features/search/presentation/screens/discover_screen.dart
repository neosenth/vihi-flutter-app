import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/feed/v1/feed.pbenum.dart' as feedv1;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/viewer_location_coordinator.dart';
import '../../../feed/domain/feed_content.dart';
import '../../domain/entities/discover_home_data.dart';
import '../../domain/entities/hashtag_search_result.dart';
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

  @override
  Widget build(BuildContext context) {
    final homeAsync = ref.watch(discoverHomeProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        automaticallyImplyLeading: false,
        titleSpacing: AppSpacing.pagePaddingHorizontal,
        toolbarHeight: 78,
        title: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _DiscoverSearchTrigger(
            hintText: context.l10n.searchGigsPeopleOrServices,
            onTap: _openSearchOverlay,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _DiscoverTabs(
              activeTab: _activeTab,
              onChanged: (tab) => setState(() {
                _activeTab = tab;
              }),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: homeAsync.when(
              data: _buildLoadedBody,
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (error, _) => _DiscoverErrorState(
                message: error.toString(),
                onRetry: () => ref.read(discoverHomeProvider.notifier).refresh(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadedBody(DiscoverHomeData home) {
    switch (_activeTab) {
      case DiscoverTab.videos:
        return _DiscoverVideosTab(
          home: home,
          notice: _effectiveNotice(home),
          onRefresh: () => ref.read(discoverHomeProvider.notifier).refresh(),
          onSearchTap: _openSearchOverlay,
        );
      case DiscoverTab.people:
        return _DiscoverPeopleTab(
          home: home,
          onRefresh: () => ref.read(discoverHomeProvider.notifier).refresh(),
          onTapUser: _openProfile,
          onSeeAll: () => _openSection(
            DiscoverSectionRouteArgs(
              sectionType: feedv1
                  .DiscoverSectionType.DISCOVER_SECTION_TYPE_PEOPLE,
              title: context.l10n.peopleTabLabel,
            ),
          ),
        );
      case DiscoverTab.topics:
        return _DiscoverTopicsTab(
          home: home,
          onRefresh: () => ref.read(discoverHomeProvider.notifier).refresh(),
          onTapTopic: _openTopic,
          onSeeAll: () => _openSection(
            DiscoverSectionRouteArgs(
              sectionType: feedv1
                  .DiscoverSectionType.DISCOVER_SECTION_TYPE_TOPICS,
              title: context.l10n.topicsTabLabel,
            ),
          ),
        );
    }
  }

  DiscoverNoticeData? _effectiveNotice(DiscoverHomeData home) {
    final availability = ref.read(viewerLocationCoordinatorProvider).availabilityState;
    if (availability == ViewerLocationAvailabilityState.permissionDenied) {
      return DiscoverNoticeData(
        type: feedv1
            .DiscoverHomeNoticeType.DISCOVER_HOME_NOTICE_TYPE_MISSING_LOCATION,
        title: context.l10n.locationPermissionNeededTitle,
        message: context.l10n.locationPermissionNeededMessage,
      );
    }
    if (availability == ViewerLocationAvailabilityState.servicesDisabled) {
      return DiscoverNoticeData(
        type: feedv1
            .DiscoverHomeNoticeType.DISCOVER_HOME_NOTICE_TYPE_MISSING_LOCATION,
        title: context.l10n.locationServiceOffTitle,
        message: context.l10n.locationServiceOffMessage,
      );
    }
    return home.notice;
  }

  void _openSearchOverlay({
    DiscoverSearchOverlayArgs args = const DiscoverSearchOverlayArgs(),
  }) {
    context.push(AppRoutes.discoverSearchOverlay, extra: args);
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

  void _openTopic(HashtagSearchResult hashtag) {
    _openSearchOverlay(
      args: DiscoverSearchOverlayArgs(
        initialQuery: '#${hashtag.name}',
        initialTab: DiscoverTab.videos,
        submitOnOpen: true,
      ),
    );
  }
}

class _DiscoverVideosTab extends StatelessWidget {
  const _DiscoverVideosTab({
    required this.home,
    required this.notice,
    required this.onRefresh,
    required this.onSearchTap,
  });

  final DiscoverHomeData home;
  final DiscoverNoticeData? notice;
  final Future<void> Function() onRefresh;
  final void Function({DiscoverSearchOverlayArgs args}) onSearchTap;

  @override
  Widget build(BuildContext context) {
    final urgentSection = home.sectionFor(
      feedv1.DiscoverSectionType.DISCOVER_SECTION_TYPE_URGENT_GIGS,
    );
    final nearbySection = home.sectionFor(
      feedv1.DiscoverSectionType.DISCOVER_SECTION_TYPE_NEARBY_GIGS,
    );
    final remoteHybridSection = home.sectionFor(
      feedv1.DiscoverSectionType.DISCOVER_SECTION_TYPE_REMOTE_AND_HYBRID_GIGS,
    );
    final videosSection = home.sectionFor(
      feedv1.DiscoverSectionType.DISCOVER_SECTION_TYPE_VIDEOS,
    );

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (notice != null) ...[
            DiscoverNoticeCard(title: notice!.title, message: notice!.message),
            const SizedBox(height: 20),
          ],
          if (urgentSection != null && urgentSection.feedItems.isNotEmpty) ...[
            _ContentRailSection(
              title: urgentSection.title.isNotEmpty
                  ? urgentSection.title
                  : context.l10n.urgentJobsTitle,
              sectionArgs: DiscoverSectionRouteArgs(
                sectionType: urgentSection.type,
                title: urgentSection.title.isNotEmpty
                    ? urgentSection.title
                    : context.l10n.urgentJobsTitle,
              ),
              items: urgentSection.feedItems,
            ),
            const SizedBox(height: 24),
          ],
          if (nearbySection != null && nearbySection.feedItems.isNotEmpty) ...[
            _ContentRailSection(
              title: nearbySection.title.isNotEmpty
                  ? nearbySection.title
                  : context.l10n.nearbyJobsTitle,
              sectionArgs: DiscoverSectionRouteArgs(
                sectionType: nearbySection.type,
                title: nearbySection.title.isNotEmpty
                    ? nearbySection.title
                    : context.l10n.nearbyJobsTitle,
              ),
              items: nearbySection.feedItems,
            ),
            const SizedBox(height: 24),
          ],
          if (remoteHybridSection != null &&
              remoteHybridSection.feedItems.isNotEmpty) ...[
            _ContentRailSection(
              title: remoteHybridSection.title.isNotEmpty
                  ? remoteHybridSection.title
                  : context.l10n.remoteHybridJobsTitle,
              sectionArgs: DiscoverSectionRouteArgs(
                sectionType: remoteHybridSection.type,
                title: remoteHybridSection.title.isNotEmpty
                    ? remoteHybridSection.title
                    : context.l10n.remoteHybridJobsTitle,
              ),
              items: remoteHybridSection.feedItems,
            ),
            const SizedBox(height: 24),
          ],
          if (videosSection != null && videosSection.feedItems.isNotEmpty) ...[
            DiscoverSectionHeader(
              title: videosSection.title.isNotEmpty
                  ? videosSection.title
                  : context.l10n.videosTabLabel,
              onSeeAll: () => context.push(
                AppRoutes.discoverSection,
                extra: DiscoverSectionRouteArgs(
                  sectionType: videosSection.type,
                  title: videosSection.title.isNotEmpty
                      ? videosSection.title
                      : context.l10n.videosTabLabel,
                ),
              ),
            ),
            const SizedBox(height: 12),
            _VideoGridSection(items: videosSection.feedItems),
          ],
          if ((urgentSection?.feedItems.isEmpty ?? true) &&
              (nearbySection?.feedItems.isEmpty ?? true) &&
              (remoteHybridSection?.feedItems.isEmpty ?? true) &&
              (videosSection?.feedItems.isEmpty ?? true))
            _DiscoverEmptyState(
              message: context.l10n.discoverEmptyStateMessage,
              onAction: () => onSearchTap(),
            ),
        ],
      ),
    );
  }
}

class _ContentRailSection extends StatelessWidget {
  const _ContentRailSection({
    required this.title,
    required this.sectionArgs,
    required this.items,
  });

  final String title;
  final DiscoverSectionRouteArgs sectionArgs;
  final List<FeedContent> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DiscoverSectionHeader(
          title: title,
          onSeeAll: () => context.push(AppRoutes.discoverSection, extra: sectionArgs),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 210,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final video = items[index];
              return DiscoverRailCard(
                video: video,
                onTap: () => _openVideo(context, video),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _VideoGridSection extends StatelessWidget {
  const _VideoGridSection({
    required this.items,
  });

  final List<FeedContent> items;

  @override
  Widget build(BuildContext context) {
    final previewItems = items.take(18).toList(growable: false);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: previewItems.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (context, index) {
        final video = previewItems[index];
        return DiscoverGridVideoTile(
          video: video,
          onTap: () => _openVideo(context, video),
        );
      },
    );
  }
}

class _DiscoverPeopleTab extends StatelessWidget {
  const _DiscoverPeopleTab({
    required this.home,
    required this.onRefresh,
    required this.onTapUser,
    required this.onSeeAll,
  });

  final DiscoverHomeData home;
  final Future<void> Function() onRefresh;
  final ValueChanged<UserSearchResult> onTapUser;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final peopleSection = home.sectionFor(
      feedv1.DiscoverSectionType.DISCOVER_SECTION_TYPE_PEOPLE,
    );
    final people = peopleSection?.creators ?? const <UserSearchResult>[];
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: people.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(24),
              children: [
                _DiscoverEmptyState(
                  message: context.l10n.discoverPeopleEmptyMessage,
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.only(top: 4, bottom: 24),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: DiscoverSectionHeader(
                    title: peopleSection?.title.isNotEmpty == true
                        ? peopleSection!.title
                        : context.l10n.peopleTabLabel,
                    onSeeAll: onSeeAll,
                  ),
                ),
                const SizedBox(height: 8),
                ...people.map(
                  (user) => DiscoverUserTile(
                    user: user,
                    onTap: () => onTapUser(user),
                  ),
                ),
              ],
            ),
    );
  }
}

class _DiscoverTopicsTab extends StatelessWidget {
  const _DiscoverTopicsTab({
    required this.home,
    required this.onRefresh,
    required this.onTapTopic,
    required this.onSeeAll,
  });

  final DiscoverHomeData home;
  final Future<void> Function() onRefresh;
  final ValueChanged<HashtagSearchResult> onTapTopic;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final topicsSection = home.sectionFor(
      feedv1.DiscoverSectionType.DISCOVER_SECTION_TYPE_TOPICS,
    );
    final topics = topicsSection?.hashtags ?? const <HashtagSearchResult>[];
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: topics.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(24),
              children: [
                _DiscoverEmptyState(
                  message: context.l10n.discoverTopicsEmptyMessage,
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.only(top: 4, bottom: 24),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: DiscoverSectionHeader(
                    title: topicsSection?.title.isNotEmpty == true
                        ? topicsSection!.title
                        : context.l10n.topicsTabLabel,
                    onSeeAll: onSeeAll,
                  ),
                ),
                const SizedBox(height: 8),
                ...topics.map(
                  (topic) => DiscoverHashtagTile(
                    hashtag: topic,
                    onTap: () => onTapTopic(topic),
                  ),
                ),
              ],
            ),
    );
  }
}

class _DiscoverSearchTrigger extends StatelessWidget {
  const _DiscoverSearchTrigger({
    required this.hintText,
    required this.onTap,
  });

  final String hintText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                hintText,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                ),
              ),
            ),
            const Icon(Iconsax.search_normal_copy, color: AppColors.textPrimary),
          ],
        ),
      ),
    );
  }
}

class _DiscoverTabs extends StatelessWidget {
  const _DiscoverTabs({
    required this.activeTab,
    required this.onChanged,
  });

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
                color: isSelected
                    ? AppColors.primary
                    : AppColors.textSecondary,
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            height: 2.5,
            width: isSelected ? 44 : 0,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscoverEmptyState extends StatelessWidget {
  const _DiscoverEmptyState({
    required this.message,
    this.onAction,
  });

  final String message;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          if (onAction != null) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onAction,
              child: Text(context.l10n.searchActionLabel),
            ),
          ],
        ],
      ),
    );
  }
}

class _DiscoverErrorState extends StatelessWidget {
  const _DiscoverErrorState({
    required this.message,
    required this.onRetry,
  });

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
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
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
