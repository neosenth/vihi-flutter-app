import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/feed/v1/feed.pbenum.dart' as feedv1;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/viewer_location_coordinator.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../domain/entities/discover_home_data.dart';
import '../../presentation/discover_route_args.dart';
import '../providers/discover_section_provider.dart';
import '../widgets/discover_common_widgets.dart';

class DiscoverSectionScreen extends ConsumerWidget {
  const DiscoverSectionScreen({super.key, required this.args});

  final DiscoverSectionRouteArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sectionState = ref.watch(discoverSectionProvider(args.sectionType));
    final sectionNotifier = ref.read(
      discoverSectionProvider(args.sectionType).notifier,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text(args.title),
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2_copy),
          onPressed: () => context.pop(),
        ),
      ),
      body: Builder(
        builder: (context) {
          if (sectionState.isLoading && sectionState.section == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final effectiveNotice = _effectiveNotice(
            context,
            ref.watch(viewerLocationFeedStatusProvider).availability,
            sectionState.notice,
          );

          if (sectionState.error != null && sectionState.section == null) {
            return _SectionErrorState(
              message: sectionState.error!,
              onRetry: sectionNotifier.refresh,
            );
          }

          final section = sectionState.section;
          if (section == null || !section.hasContent) {
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                if (effectiveNotice != null) ...[
                  DiscoverNoticeCard(
                    title: effectiveNotice.title,
                    message: effectiveNotice.message,
                  ),
                  const SizedBox(height: 24),
                ],
                _SectionEmptyState(message: context.l10n.noResultsFoundLabel),
              ],
            );
          }

          final isRecommendedSection =
              args.sectionType ==
              feedv1.DiscoverSectionType.DISCOVER_SECTION_TYPE_RECOMMENDED;

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: sectionNotifier.refresh,
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification.metrics.pixels >=
                        notification.metrics.maxScrollExtent - 200 &&
                    sectionState.hasMore &&
                    !sectionState.isLoadingMore) {
                  sectionNotifier.loadMore();
                }
                return false;
              },
              child: ListView(
                padding: const EdgeInsets.only(top: 8, bottom: 24),
                children: [
                  if (effectiveNotice != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: DiscoverNoticeCard(
                        title: effectiveNotice.title,
                        message: effectiveNotice.message,
                      ),
                    ),
                  if (effectiveNotice != null) const SizedBox(height: 16),
                  if (section.feedItems.isNotEmpty)
                    ...section.feedItems.map(
                      (video) => DiscoverFeedVideoTile(
                        video: video,
                        showDistanceBadge: isRecommendedSection,
                        showEngagementStats: isRecommendedSection,
                        onTap: () => context.push(
                          AppRoutes.videoShareWith(video.contentId),
                        ),
                      ),
                    ),
                  if (section.creators.isNotEmpty)
                    ...section.creators.map(
                      (user) => DiscoverUserTile(
                        user: user,
                        onTap: () => context.push(
                          AppRoutes.viewProfileWithUser(user.id),
                        ),
                        onMessageTap: () => context.push(
                          AppRoutes.chat,
                          extra: {
                            'otherUserId': user.id,
                            'userName': user.displayName.trim().isNotEmpty
                                ? user.displayName.trim()
                                : user.username.trim(),
                          },
                        ),
                        onFollowToggle: () =>
                            sectionNotifier.toggleFollow(user.id),
                      ),
                    ),
                  if (section.hashtags.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Text(
                        'Trending Hashtags',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    ...section.hashtags.map(
                      (topic) => DiscoverHashtagTile(
                        hashtag: topic,
                        onTap: () => context.push(
                          AppRoutes.search,
                          extra: DiscoverSearchOverlayArgs(
                            initialQuery: '#${topic.name}',
                            initialTab: DiscoverTab.videos,
                            submitOnOpen: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (section.searchQueries.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Text(
                        'Trending Searches',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    ...section.searchQueries.map(
                      (query) => DiscoverTrendingSearchTile(
                        query: query,
                        onTap: () => context.push(
                          AppRoutes.search,
                          extra: DiscoverSearchOverlayArgs(
                            initialQuery: query.query,
                            initialTab: DiscoverTab.videos,
                            submitOnOpen: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (sectionState.isLoadingMore)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  DiscoverNoticeData? _effectiveNotice(
    BuildContext context,
    ViewerLocationAvailabilityState availability,
    DiscoverNoticeData? serverNotice,
  ) {
    if (availability == ViewerLocationAvailabilityState.permissionDenied) {
      return DiscoverNoticeData(
        type:
            serverNotice?.type ??
            feedv1
                .DiscoverHomeNoticeType
                .DISCOVER_HOME_NOTICE_TYPE_MISSING_LOCATION,
        title: context.l10n.locationPermissionNeededTitle,
        message: context.l10n.locationPermissionNeededMessage,
      );
    }
    if (availability == ViewerLocationAvailabilityState.servicesDisabled) {
      return DiscoverNoticeData(
        type:
            serverNotice?.type ??
            feedv1
                .DiscoverHomeNoticeType
                .DISCOVER_HOME_NOTICE_TYPE_MISSING_LOCATION,
        title: context.l10n.locationServiceOffTitle,
        message: context.l10n.locationServiceOffMessage,
      );
    }
    if (serverNotice?.type ==
        feedv1
            .DiscoverHomeNoticeType
            .DISCOVER_HOME_NOTICE_TYPE_MISSING_LOCATION) {
      return null;
    }
    return serverNotice;
  }
}

class _SectionEmptyState extends StatelessWidget {
  const _SectionEmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: VihiEmptyState(
          title: message,
          icon: Iconsax.search_normal_copy,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

class _SectionErrorState extends StatelessWidget {
  const _SectionErrorState({required this.message, required this.onRetry});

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
