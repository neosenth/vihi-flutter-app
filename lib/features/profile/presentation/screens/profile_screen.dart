import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userpb;

import '../../../../app.dart';
import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/util/user_display_name.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_avatar.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../data/repositories/profile_repository.dart';
import '../../domain/entities/viewer_profile_data.dart';
import '../../domain/entities/profile_review.dart';
import '../../../chat/domain/presence_state.dart';
import '../../../chat/presentation/providers/presence_store.dart';
import '../../../first_use_assistance/domain/first_use_intent.dart';
import '../../../first_use_assistance/presentation/widgets/first_use_nudge.dart';
import '../../../presence/presentation/providers/global_presence_providers.dart';
import '../../../reviews/presentation/widgets/review_rating_stars.dart';
import '../providers/current_user_profile_provider.dart';
import '../providers/profile_reviews_provider.dart';
import '../providers/user_bookmark_videos_list_provider.dart';
import '../providers/user_gig_done_videos_list_provider.dart';
import '../providers/user_gig_posted_videos_list_provider.dart';
import '../providers/user_videos_list_provider.dart';
import '../providers/viewer_profile_provider.dart';
import '../../../chat/presentation/widgets/dialogs/report_block_dialogs.dart';
import '../providers/followers_following_provider.dart';
import '../widgets/profile_gigs_done_grid.dart';
import '../widgets/profile_gigs_posted_grid.dart';
import '../widgets/profile_saved_grid.dart';
import '../widgets/profile_verification_badge.dart';
import '../widgets/profile_videos_grid.dart';
import '../widgets/remove_follower_bottom_sheet.dart';
import '../widgets/report_user_bottom_sheet.dart';
import '../widgets/share_profile_bottom_sheet.dart';
import 'ratings_reviews_screen.dart';

String _formatCount(int n) {
  if (n >= 1000000) {
    return '${(n / 1000000).toStringAsFixed(1)}M';
  }
  if (n >= 1000) {
    return '${(n / 1000).toStringAsFixed(1)}k';
  }
  return n.toString();
}

bool _profileRefreshNotificationPredicate(ScrollNotification notification) {
  return notification.metrics.axis == Axis.vertical &&
      notification.metrics.extentBefore == 0;
}

Future<void> _ignoreRefreshError(Future<dynamic> task) async {
  try {
    await task;
  } catch (_) {
    // Refreshed providers expose their own error state in the UI.
  }
}

Future<void> _refreshOwnProfile(WidgetRef ref, String userId) async {
  final trimmedUserId = userId.trim();
  if (trimmedUserId.isEmpty) return;

  final cache = ref.read(sqliteApiCacheServiceProvider);
  await cache.invalidate(
    namespace: ApiCachePolicies.currentUserProfile.namespace,
    userScope: trimmedUserId,
  );

  ref.invalidate(currentUserProfileProvider);
  ref.invalidate(profileReviewSummaryProvider(trimmedUserId));
  ref.invalidate(profileReviewStripProvider(trimmedUserId));
  ref.invalidate(profileGigSummaryProvider(trimmedUserId));

  final tasks = <Future<dynamic>>[
    ref.read(currentUserProfileProvider.future),
    ref.read(profileReviewSummaryProvider(trimmedUserId).future),
    ref.read(profileReviewStripProvider(trimmedUserId).future),
    ref.read(profileGigSummaryProvider(trimmedUserId).future),
    ref.read(userVideosListProvider(trimmedUserId).notifier).loadInitial(),
    ref
        .read(userGigPostedVideosListProvider(trimmedUserId).notifier)
        .loadInitial(),
    ref
        .read(userGigDoneVideosListProvider(trimmedUserId).notifier)
        .loadInitial(),
    ref.read(userBookmarkVideosListProvider.notifier).loadInitial(),
  ];

  await Future.wait(tasks.map(_ignoreRefreshError));
}

Future<void> _refreshViewedProfile(WidgetRef ref, String userId) async {
  final trimmedUserId = userId.trim();
  if (trimmedUserId.isEmpty) return;

  final currentViewerId =
      ref.read(authStateProvider).value?.user?.id.trim() ?? '';
  if (currentViewerId.isNotEmpty) {
    final cache = ref.read(sqliteApiCacheServiceProvider);
    await cache.invalidate(
      namespace: ApiCachePolicies.viewerProfile.namespace,
      userScope: '$currentViewerId::$trimmedUserId',
    );
  }

  _ProfileScreenState._followStateCache.remove(trimmedUserId);
  _ProfileScreenState._followersCountCache.remove(trimmedUserId);

  ref.invalidate(viewerProfileProvider(trimmedUserId));
  ref.invalidate(profileReviewSummaryProvider(trimmedUserId));
  ref.invalidate(profileReviewStripProvider(trimmedUserId));
  ref.invalidate(profileGigSummaryProvider(trimmedUserId));

  final tasks = <Future<dynamic>>[
    ref.read(viewerProfileProvider(trimmedUserId).future),
    ref.read(profileReviewSummaryProvider(trimmedUserId).future),
    ref.read(profileReviewStripProvider(trimmedUserId).future),
    ref.read(profileGigSummaryProvider(trimmedUserId).future),
    ref.read(userVideosListProvider(trimmedUserId).notifier).loadInitial(),
    ref
        .read(userGigPostedVideosListProvider(trimmedUserId).notifier)
        .loadInitial(),
    ref
        .read(userGigDoneVideosListProvider(trimmedUserId).notifier)
        .loadInitial(),
  ];

  await Future.wait(tasks.map(_ignoreRefreshError));
}

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, this.userId});

  /// Null = current user's own profile (with bottom nav when used in shell).
  /// Non-null = view another user's profile (used by /viewProfile/:userId route).
  final String? userId;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  // Cache follow state & follower counts for viewed profiles in this app session.
  static final Map<String, bool> _followStateCache = {};
  static final Map<String, int> _followersCountCache = {};

  bool _followLoading = false;
  int? _viewerFollowersCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewingUserId = widget.userId;

    // Own profile (tab in bottom nav)
    if (viewingUserId == null) {
      final userAsync = ref.watch(currentUserProfileProvider);
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: userAsync.when(
            data: (user) {
              if (user == null) {
                return Center(
                  child: Text(
                    context.l10n.errorGeneric,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                );
              }
              return _OwnProfileContent(user: user);
            },
            loading: () => const _ProfileScreenSkeleton(),
            error: (err, _) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.errorGeneric,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => ref.invalidate(currentUserProfileProvider),
                    child: Text(context.l10n.retry),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Viewing someone else's profile (full-screen, bottom nav hidden)
    final profileAsync = ref.watch(viewerProfileProvider(viewingUserId));
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: profileAsync.when(
          loading: () => const _ProfileScreenSkeleton(),
          error: (err, _) => _buildViewerErrorContent(context, theme),
          data: (data) {
            if (data == null) {
              return _buildViewerErrorContent(context, theme);
            }
            ref.watch(
              presenceStaticDemandProvider(
                PresenceStaticDemandArgs(
                  scopeId: 'profile:${data.userId}',
                  userIds: [data.userId],
                ),
              ),
            );
            final presence = ref.watch(presenceForUserProvider(data.userId));
            // Follow state and follower count are per viewed profile only (do not affect others).
            _followStateCache[viewingUserId] ??= data.isFollowing;
            final isFollowing =
                _followStateCache[viewingUserId] ?? data.isFollowing;
            // Always use this profile's follower count so switching profiles shows correct count.
            // Important: initialize the cache from API count so unfollow decrements correctly.
            final apiFollowersCount = int.tryParse(data.followersCount) ?? 0;
            _followersCountCache[viewingUserId] ??= apiFollowersCount;
            _viewerFollowersCount = _followersCountCache[viewingUserId] ?? 0;
            return _ViewerProfileContent(
              profile: data,
              presence: presence,
              isFollowing: isFollowing,
              followLoading: _followLoading,
              followersCount: _viewerFollowersCount ?? 0,
              onToggleFollow: () => _toggleFollow(data.userId, isFollowing),
              onConfirmUnfollow: () => _toggleFollow(
                data.userId,
                true,
              ), // unfollow API → button "Follow"
            );
          },
        ),
      ),
    );
  }

  /// Calls follow API when [currentIsFollowing] is false (button shows "Follow") and
  /// unfollow API when true (button shows "Following"). On success, updates button state
  /// for this profile only: follow → "Following", unfollow → "Follow".
  Future<void> _toggleFollow(String userId, bool currentIsFollowing) async {
    if (_followLoading || userId.isEmpty) return;
    setState(() => _followLoading = true);
    final repo = ref.read(profileRepositoryProvider);
    final result = currentIsFollowing
        ? await repo.unfollowUser(userId)
        : await repo.followUser(userId);
    if (!mounted) return;
    setState(() => _followLoading = false);
    if (result.isSuccess) {
      // Update this profile's button: follow → Following, unfollow → Follow.
      final newIsFollowing = !currentIsFollowing;
      setState(() {
        _followStateCache[userId] = newIsFollowing;
        final delta = newIsFollowing ? 1 : -1;
        _followersCountCache[userId] =
            ((_followersCountCache[userId] ?? 0) + delta).clamp(0, 1 << 30);
        // Update on-screen count only when the toggled user is the one we're viewing.
        if (widget.userId == userId && _viewerFollowersCount != null) {
          _viewerFollowersCount = (_viewerFollowersCount! + delta).clamp(
            0,
            1 << 30,
          );
        }
      });
      final currentUserId = ref.read(authStateProvider).value?.user?.id ?? '';
      if (currentUserId.isNotEmpty) {
        final cache = ref.read(sqliteApiCacheServiceProvider);
        await cache.invalidate(
          namespace: ApiCachePolicies.viewerProfile.namespace,
          userScope: '$currentUserId::$userId',
        );
        await cache.invalidate(
          namespace: ApiCachePolicies.currentUserProfile.namespace,
          userScope: currentUserId,
        );
        await invalidateFollowersFollowingListCaches(
          cache: cache,
          currentViewerId: currentUserId,
        );

        // Refresh followers/following lists and current user profile counts.

        ref.invalidate(followersProvider(userId));
        ref.invalidate(followingProvider(currentUserId));
        ref.invalidate(currentUserProfileProvider);
        ref.invalidate(viewerProfileProvider(userId));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? context.l10n.errorGeneric)),
      );
    }
  }

  Widget _buildViewerErrorContent(BuildContext context, ThemeData theme) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Iconsax.arrow_left_2_copy),
                onPressed: () => context.pop(),
              ),
            ],
          ),
        ),
        Expanded(child: Center(child: Text(context.l10n.userNotFound))),
      ],
    );
  }
}

class _OwnProfileContent extends ConsumerWidget {
  final userpb.User user;

  const _OwnProfileContent({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewSummaryAsync = ref.watch(profileReviewSummaryProvider(user.id));
    final reviewSummary = reviewSummaryAsync.asData?.value;
    final gigSummaryAsync = ref.watch(profileGigSummaryProvider(user.id));
    final gigSummary = gigSummaryAsync.asData?.value;
    final postsCount = ref.watch(
      userVideosListProvider(
        user.id,
      ).select((state) => state.bestKnownTotalItems),
    );
    final name = userFullNameOrUsername(
      firstName: user.firstName,
      lastName: user.lastName,
      username: user.username,
    );
    final bio = user.bio.isNotEmpty ? user.bio : null;
    final avatarUrl = SafeUrl.sanitizeNetworkUrl(
      user.avatarUrl.isNotEmpty ? user.avatarUrl : null,
    );
    final followers = user.followerCount;
    final ratingValue = reviewSummary == null
        ? '0'
        : (reviewSummary.averageRating == 0
              ? '0'
              : reviewSummary.averageRating.toStringAsFixed(1));
    final gigsCountValue = gigSummary?.gigsCount.toString() ?? '0';

    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          _PinnedOwnProfileIdentity(
            user: user,
            name: name,
            bio: bio,
            avatarUrl: avatarUrl,
          ),
          Expanded(
            child: RefreshIndicator(
              notificationPredicate: _profileRefreshNotificationPredicate,
              onRefresh: () => _refreshOwnProfile(ref, user.id),
              child: NestedScrollView(
                physics: const ClampingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                headerSliverBuilder: (context, innerBoxIsScrolled) => [
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Column(
                            children: [
                              SizedBox(height: AppSpacing.lg),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Expanded(
                                    child: _ProfileStat(
                                      value: _formatCount(postsCount),
                                      label: context.l10n.profilePosts,
                                      showStar: false,
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => context.push(
                                        AppRoutes.followersFollowing,
                                        extra: {
                                          'username': user.username,
                                          'initialTab': 'followers',
                                        },
                                      ),
                                      child: _ProfileStat(
                                        value: _formatCount(followers.toInt()),
                                        label: context.l10n.profileFollowers,
                                        showStar: false,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => context.push(
                                        AppRoutes.ratingsReviews,
                                        extra: RatingsReviewsRouteArgs(
                                          userId: user.id,
                                          returnTo:
                                              RatingsReviewsReturnTo.profile,
                                        ),
                                      ),
                                      child: _ProfileStat(
                                        value: ratingValue,
                                        label: context.l10n.profileRatings,
                                        showStar: true,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: _ProfileStat(
                                      value: gigsCountValue,
                                      label: context.l10n.profileGigs,
                                      showStar: false,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Column(
                            children: [
                              SizedBox(height: AppSpacing.lg),
                              Row(
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      height: 34,
                                      child: OutlinedButton(
                                        onPressed: () =>
                                            context.push(AppRoutes.editProfile),
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFE9ECEF,
                                          ),
                                          side: BorderSide.none,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              24,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Iconsax.edit_copy,
                                              size: 18,
                                              color: Colors.black,
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                context.l10n.editProfile,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 14,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: SizedBox(
                                      height: 34,
                                      child: OutlinedButton(
                                        onPressed: () {
                                          ShareProfileBottomSheet.show(
                                            context,
                                            userId: user.id,
                                            username: user.username,
                                          );
                                        },
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFE9ECEF,
                                          ),
                                          side: BorderSide.none,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              24,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Iconsax.share_copy,
                                              size: 18,
                                              color: Colors.black,
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                context.l10n.shareProfile,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 14,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              FirstUseNudge(
                                surfaceId: 'profile_pro_trust',
                                icon: Iconsax.shield_tick_copy,
                                title:
                                    context.l10n.firstUseProfileTrustNudgeTitle,
                                body:
                                    context.l10n.firstUseProfileTrustNudgeBody,
                                primaryLabel:
                                    context.l10n.firstUseProfileTrustNudgeCta,
                                onlyForIntent: FirstUseIntent.findWork,
                                showWhenSkipped: false,
                                onPrimaryPressed: () =>
                                    context.push(AppRoutes.editProfile),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              _ProfileReviewsStrip(
                                userId: user.id,
                                returnTo: RatingsReviewsReturnTo.profile,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _PinnedTabBarDelegate(
                      child: _ProfileScreenTabBar(
                        labels: [
                          context.l10n.profileTabVideos,
                          context.l10n.profileTabGigsPosted,
                          context.l10n.profileTabGigsDone,
                          context.l10n.profileTabSaved,
                        ],
                      ),
                    ),
                  ),
                ],
                body: TabBarView(
                  children: [
                    ProfileVideosGrid(userId: user.id, username: user.username),
                    ProfileGigsPostedGrid(
                      creatorId: user.id,
                      username: user.username,
                    ),
                    ProfileGigsDoneGrid(
                      userId: user.id,
                      username: user.username,
                    ),
                    const ProfileSavedGrid(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewerProfileContent extends ConsumerWidget {
  const _ViewerProfileContent({
    required this.profile,
    required this.presence,
    required this.isFollowing,
    required this.followLoading,
    required this.followersCount,
    required this.onToggleFollow,
    required this.onConfirmUnfollow,
  });

  final ViewerProfileData profile;
  final PresenceState presence;
  final bool isFollowing;
  final bool followLoading;
  final int followersCount;
  final VoidCallback onToggleFollow;

  /// Called when user confirms unfollow in the bottom sheet. Runs unfollow API and updates state so button shows Follow.
  final Future<void> Function() onConfirmUnfollow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final headerUsername = profile.username.isNotEmpty
        ? profile.username
        : profile.displayName;
    final fallbackPostsCount = int.tryParse(profile.postsCount) ?? 0;
    final postsCount = ref.watch(
      userVideosListProvider(profile.userId).select((state) {
        if (state.totalItems != null) return state.totalItems!;
        if (state.videos.isNotEmpty) return state.videos.length;
        return fallbackPostsCount;
      }),
    );

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          _ViewerPinnedProfileIdentity(
            profile: profile,
            presence: presence,
            headerUsername: headerUsername,
            onMore: () => _showProfileActionsSheet(context),
          ),
          Expanded(
            child: RefreshIndicator(
              notificationPredicate: _profileRefreshNotificationPredicate,
              onRefresh: () => _refreshViewedProfile(ref, profile.userId),
              child: NestedScrollView(
                physics: const ClampingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                headerSliverBuilder: (context, innerBoxIsScrolled) => [
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Column(
                            children: [
                              SizedBox(height: AppSpacing.lg),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Expanded(
                                    child: _ProfileStat(
                                      value: _formatCount(postsCount),
                                      label: context.l10n.profilePosts,
                                      showStar: false,
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => context.push(
                                        AppRoutes.followersFollowing,
                                        extra: {
                                          'username':
                                              profile.username.isNotEmpty
                                              ? profile.username
                                              : profile.displayName,
                                          'userId': profile.userId,
                                          'initialTab': 'followers',
                                        },
                                      ),
                                      child: _ProfileStat(
                                        value: _formatCount(
                                          followersCount.clamp(0, 1 << 30),
                                        ),
                                        label: context.l10n.profileFollowers,
                                        showStar: false,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => context.push(
                                        AppRoutes.ratingsReviews,
                                        extra: RatingsReviewsRouteArgs(
                                          userId: profile.userId,
                                          returnTo: RatingsReviewsReturnTo
                                              .viewProfile,
                                        ),
                                      ),
                                      child: _ProfileStat(
                                        value: profile.rating,
                                        label: context.l10n.profileRatings,
                                        showStar: true,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: _ProfileStat(
                                      value: profile.gigsCount,
                                      label: context.l10n.profileGigs,
                                      showStar: false,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Column(
                            children: [
                              SizedBox(height: AppSpacing.lg),
                              Row(
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      height: 34,
                                      child: OutlinedButton(
                                        onPressed: followLoading
                                            ? null
                                            : () {
                                                if (isFollowing) {
                                                  RemoveFollowerBottomSheet.show(
                                                    context,
                                                    username: profile.username,
                                                    displayName:
                                                        profile.displayName,
                                                    avatarUrl:
                                                        profile.avatarUrl,
                                                    isFollowing: true,
                                                    onRemove: onConfirmUnfollow,
                                                  );
                                                } else {
                                                  onToggleFollow();
                                                }
                                              },
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFE9ECEF,
                                          ),
                                          side: BorderSide.none,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              24,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                        ),
                                        child: followLoading
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: Colors.black54,
                                                    ),
                                              )
                                            : Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    isFollowing
                                                        ? Iconsax
                                                              .tick_circle_copy
                                                        : Iconsax.user_add_copy,
                                                    size: 18,
                                                    color: Colors.black,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Flexible(
                                                    child: Text(
                                                      isFollowing
                                                          ? context
                                                                .l10n
                                                                .following
                                                          : context.l10n.follow,
                                                      style: TextStyle(
                                                        color: Colors.black,
                                                        fontSize: 14,
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: SizedBox(
                                      height: 34,
                                      child: OutlinedButton(
                                        onPressed: () {
                                          final queryParams = <String, String>{
                                            'userName': profile.displayName,
                                          };
                                          if (profile.avatarUrl != null &&
                                              (profile.avatarUrl as String)
                                                  .isNotEmpty) {
                                            queryParams['userAvatar'] =
                                                profile.avatarUrl as String;
                                          }
                                          context.push(
                                            Uri(
                                              path: AppRoutes.chatWithUser(
                                                profile.userId,
                                              ),
                                              queryParameters: queryParams,
                                            ).toString(),
                                          );
                                        },
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFFE9ECEF,
                                          ),
                                          side: BorderSide.none,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              24,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Iconsax.message_copy,
                                              size: 18,
                                              color: Colors.black,
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                context.l10n.messageAction,
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 14,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              _ProfileReviewsStrip(
                                userId: profile.userId,
                                returnTo: RatingsReviewsReturnTo.viewProfile,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _PinnedTabBarDelegate(
                      child: _ProfileScreenTabBar(
                        labels: [
                          context.l10n.profileTabVideos,
                          context.l10n.profileTabGigsPosted,
                          context.l10n.profileTabGigsDone,
                        ],
                      ),
                    ),
                  ),
                ],
                body: TabBarView(
                  children: [
                    ProfileVideosGrid(
                      userId: profile.userId,
                      username: profile.displayName,
                    ),
                    ProfileGigsPostedGrid(
                      creatorId: profile.userId,
                      username: profile.displayName,
                    ),
                    ProfileGigsDoneGrid(
                      userId: profile.userId,
                      username: profile.displayName,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showProfileActionsSheet(BuildContext context) {
    final container = ProviderScope.containerOf(context, listen: false);
    final repo = container.read(profileRepositoryProvider);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (ctx) {
        return Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(AppSpacing.radiusXl),
              topRight: Radius.circular(AppSpacing.radiusXl),
            ),
            boxShadow: [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.15),
                offset: Offset(0, -2),
                blurRadius: 12,
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProfileActionItem(
                    label: context.l10n.report,
                    isDestructive: true,
                    onTap: () {
                      Navigator.of(ctx).pop();
                      ReportUserBottomSheet.show(
                        context,
                        reportedUsername: profile.username.isNotEmpty
                            ? profile.username
                            : profile.displayName,
                        onReport: (reason, otherText) async {
                          final result = await repo.reportUser(
                            profile.userId,
                            reason: reason,
                            details: otherText,
                          );
                          if (!context.mounted) return false;
                          final isAlreadyReported =
                              result.error?.contains('already reported') ??
                              false;
                          if (!result.isSuccess && !isAlreadyReported) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  result.error ?? context.l10n.errorGeneric,
                                ),
                              ),
                            );
                            return false;
                          }
                          return true;
                        },
                        onBlock: () async {
                          final result = await repo.blockUser(profile.userId);
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                result.isSuccess
                                    ? context.l10n.blockUserMessage
                                    : (result.error ??
                                          context.l10n.errorGeneric),
                              ),
                            ),
                          );

                          if (result.isSuccess) {
                            context.pop(); // close report sheet
                            context.pop(); // leave blocked user's profile
                          }
                        },
                      );
                    },
                  ),
                  SizedBox(height: AppSpacing.sm),
                  const Divider(color: Color(0xFFE9ECEF), thickness: 1),
                  SizedBox(height: AppSpacing.sm),
                  _ProfileActionItem(
                    label: context.l10n.block,
                    isDestructive: true,
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      await BlockDialog.show(
                        context,
                        onBlock: () async {
                          final result = await repo.blockUser(profile.userId);
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                result.isSuccess
                                    ? context.l10n.blockUserMessage
                                    : (result.error ??
                                          context.l10n.errorGeneric),
                              ),
                            ),
                          );

                          if (result.isSuccess) {
                            // Leave the blocked user's profile screen.
                            context.pop();
                          }
                        },
                      );
                    },
                  ),
                  SizedBox(height: AppSpacing.sm),
                  const Divider(color: Color(0xFFE9ECEF), thickness: 1),
                  SizedBox(height: AppSpacing.sm),
                  _ProfileActionItem(
                    label: context.l10n.shareProfile,
                    onTap: () {
                      Navigator.of(ctx).pop();
                      ShareProfileBottomSheet.show(
                        context,
                        userId: profile.userId,
                        username: profile.username.isNotEmpty
                            ? profile.username
                            : profile.displayName,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PinnedOwnProfileIdentity extends StatelessWidget {
  const _PinnedOwnProfileIdentity({
    required this.user,
    required this.name,
    required this.bio,
    required this.avatarUrl,
  });

  final userpb.User user;
  final String name;
  final String? bio;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    return _PinnedProfileIdentitySurface(
      topBar: _PinnedProfileTopBar(
        leading: const SizedBox.shrink(),
        title: Text(
          user.username,
          style: context.appTypography.topBarTitle,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          icon: const Icon(Iconsax.menu_1_copy),
          onPressed: () => context.push(AppRoutes.settings),
        ),
      ),
      identity: _PinnedProfileIdentityRow(
        userId: user.id,
        name: name,
        bio: bio,
        avatarUrl: avatarUrl,
        showOnlineDot: false,
      ),
    );
  }
}

class _PinnedProfileTopBar extends StatelessWidget {
  const _PinnedProfileTopBar({
    required this.leading,
    required this.title,
    required this.trailing,
  });

  final Widget leading;
  final Widget title;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSpacing.topBarHeight,
      child: Row(
        children: [
          SizedBox(
            width: AppSpacing.topBarSideWidth,
            child: Center(child: leading),
          ),
          Expanded(child: Center(child: title)),
          SizedBox(
            width: AppSpacing.topBarSideWidth,
            child: Center(child: trailing),
          ),
        ],
      ),
    );
  }
}

class _ViewerPinnedProfileIdentity extends StatelessWidget {
  const _ViewerPinnedProfileIdentity({
    required this.profile,
    required this.presence,
    required this.headerUsername,
    required this.onMore,
  });

  final ViewerProfileData profile;
  final PresenceState presence;
  final String headerUsername;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return _PinnedProfileIdentitySurface(
      topBar: _PinnedProfileTopBar(
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2_copy),
          onPressed: () => context.pop(),
        ),
        title: Text(
          headerUsername,
          style: context.appTypography.topBarTitle,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          icon: const Icon(Icons.more_vert, size: 20),
          onPressed: onMore,
        ),
      ),
      identity: _PinnedProfileIdentityRow(
        userId: profile.userId,
        name: profile.displayName,
        bio: profile.bio?.isNotEmpty == true ? profile.bio : null,
        avatarUrl: SafeUrl.sanitizeNetworkUrl(profile.avatarUrl),
        showOnlineDot: presence is PresenceOnline,
      ),
    );
  }
}

class _PinnedProfileIdentitySurface extends StatelessWidget {
  const _PinnedProfileIdentitySurface({
    required this.topBar,
    required this.identity,
  });

  final Widget topBar;
  final Widget identity;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          topBar,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: identity,
          ),
        ],
      ),
    );
  }
}

class _PinnedProfileIdentityRow extends StatelessWidget {
  const _PinnedProfileIdentityRow({
    required this.userId,
    required this.name,
    required this.bio,
    required this.avatarUrl,
    required this.showOnlineDot,
  });

  final String userId;
  final String name;
  final String? bio;
  final String? avatarUrl;
  final bool showOnlineDot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _PinnedProfileAvatar(
          avatarUrl: avatarUrl,
          showOnlineDot: showOnlineDot,
        ),
        SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ProfileVerifiedName(
                userId: userId,
                name: name,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (bio != null) ...[
                const SizedBox(height: 4),
                Text(
                  bio!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PinnedProfileAvatar extends StatelessWidget {
  const _PinnedProfileAvatar({
    required this.avatarUrl,
    required this.showOnlineDot,
  });

  final String? avatarUrl;
  final bool showOnlineDot;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        VihiAvatar(
          radius: 40,
          url: avatarUrl,
          backgroundColor: const Color(0xFFE0E0E0),
          fallback: const Icon(Iconsax.user_copy, size: 40, color: Colors.white),
        ),
        if (showOnlineDot)
          Positioned(
            right: 2,
            bottom: 2,
            child: Container(
              width: 17,
              height: 17,
              decoration: BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
            ),
          ),
      ],
    );
  }
}

class _ProfileReviewsStrip extends ConsumerStatefulWidget {
  const _ProfileReviewsStrip({required this.userId, required this.returnTo});

  final String userId;
  final RatingsReviewsReturnTo returnTo;

  @override
  ConsumerState<_ProfileReviewsStrip> createState() =>
      _ProfileReviewsStripState();
}

const double _kReviewStripBaseHeight = 112.0;

double _reviewStripHeight(BuildContext context) {
  final textScale = MediaQuery.textScalerOf(context).scale(1);
  if (textScale >= 1.3) return 148;
  if (textScale >= 1.15) return 128;
  return _kReviewStripBaseHeight;
}

// Autoscroll carousel tuning.
const Duration _kReviewAutoplayInterval = Duration(milliseconds: 4500);
const Duration _kReviewAutoplayTransition = Duration(milliseconds: 520);
// Delay before autoplay resumes after the user stops interacting.
const Duration _kReviewAutoplayResumeDelay = Duration(milliseconds: 3500);
// Large multiple so the infinite PageView can scroll far in both directions
// while keeping the initial logical page at 0 (base % count == 0).
const int _kReviewLoopMultiplier = 1000;

class _ProfileReviewsStripState extends ConsumerState<_ProfileReviewsStrip>
    with WidgetsBindingObserver {
  PageController? _pageController;
  int _loopCount = 0;
  int _currentPage = 0;

  Timer? _autoplayTimer;
  Timer? _resumeTimer;

  bool _isInteracting = false;
  bool _isVisible = false;
  bool _appResumed = true;
  // Whether autoplay is allowed by content + accessibility settings. Recomputed
  // in build() because it depends on MediaQuery.
  bool _autoplayAllowed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autoplayTimer?.cancel();
    _resumeTimer?.cancel();
    _pageController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appResumed = state == AppLifecycleState.resumed;
    _syncAutoplay();
  }

  // Build (or rebuild) the controller for the current review count. The
  // initial page is a high multiple of the count so logical page 0 is shown
  // first while leaving room to swipe backwards.
  PageController _ensureController(int count) {
    if (_pageController != null && _loopCount == count) {
      return _pageController!;
    }
    _pageController?.dispose();
    _loopCount = count;
    final initialPage = count * _kReviewLoopMultiplier;
    _currentPage = initialPage;
    _pageController = PageController(
      viewportFraction: 0.84,
      initialPage: initialPage,
    );
    return _pageController!;
  }

  void _openAllReviews() {
    if (widget.userId.isEmpty) return;
    context.push(
      AppRoutes.ratingsReviews,
      extra: RatingsReviewsRouteArgs(
        userId: widget.userId,
        returnTo: widget.returnTo,
      ),
    );
  }

  void _retry() {
    ref.invalidate(profileReviewStripProvider(widget.userId));
  }

  // Starts autoplay only when every condition is favourable; otherwise stops
  // it. This is the single funnel all pause/resume triggers flow through.
  void _syncAutoplay() {
    final canPlay =
        _autoplayAllowed &&
        _isVisible &&
        _appResumed &&
        !_isInteracting &&
        _loopCount > 1 &&
        (_pageController?.hasClients ?? false);
    if (canPlay) {
      _autoplayTimer ??= Timer.periodic(
        _kReviewAutoplayInterval,
        (_) => _advance(),
      );
    } else {
      _autoplayTimer?.cancel();
      _autoplayTimer = null;
    }
  }

  void _advance() {
    final controller = _pageController;
    if (controller == null || !controller.hasClients || _loopCount <= 1) {
      return;
    }
    controller.nextPage(
      duration: _kReviewAutoplayTransition,
      curve: Curves.easeInOutCubic,
    );
  }

  void _onInteractionStart() {
    _isInteracting = true;
    _resumeTimer?.cancel();
    _resumeTimer = null;
    _syncAutoplay();
  }

  void _onInteractionEnd() {
    _resumeTimer?.cancel();
    _resumeTimer = Timer(_kReviewAutoplayResumeDelay, () {
      _isInteracting = false;
      _syncAutoplay();
    });
  }

  void _onVisibilityChanged(double visibleFraction) {
    final nextVisible = visibleFraction > 0.4;
    if (nextVisible == _isVisible) return;
    _isVisible = nextVisible;
    _syncAutoplay();
  }

  @override
  Widget build(BuildContext context) {
    final reviewsAsync = ref.watch(profileReviewStripProvider(widget.userId));
    // Respect the OS "reduce motion" / screen-reader navigation settings.
    final mediaQuery = MediaQuery.of(context);
    final reduceMotion =
        mediaQuery.disableAnimations || mediaQuery.accessibleNavigation;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Text(
                context.l10n.profileReviewsTitle,
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: Theme.of(
                    context,
                  ).textTheme.titleLarge?.fontFamily,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              const Spacer(),
              if (reviewsAsync.asData?.value.isNotEmpty == true)
                TextButton(
                  onPressed: _openAllReviews,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    context.l10n.seeAllLabel,
                    style: TextStyle(
                      color: const Color(0xFFF16D34),
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.fontFamily,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        reviewsAsync.when(
          data: (reviews) {
            if (reviews.isEmpty) {
              return const _EmptyReviewStrip();
            }
            return _buildCarousel(reviews, reduceMotion: reduceMotion);
          },
          loading: () => const _ReviewStripLoadingState(),
          error: (_, _) => _ReviewStripError(onRetry: _retry),
        ),
      ],
    );
  }

  Widget _buildCarousel(
    List<ProfileReview> reviews, {
    required bool reduceMotion,
  }) {
    final stripHeight = _reviewStripHeight(context);

    // A single review needs no carousel, loop, autoplay, or indicator.
    if (reviews.length == 1) {
      _autoplayAllowed = false;
      _autoplayTimer?.cancel();
      _autoplayTimer = null;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SizedBox(
          height: stripHeight,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _openAllReviews,
            child: _StripReviewCard(review: reviews.first),
          ),
        ),
      );
    }

    final controller = _ensureController(reviews.length);
    _autoplayAllowed = !reduceMotion;
    // Re-evaluate autoplay after this frame is laid out (controller may not
    // have clients yet on first build).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncAutoplay();
    });

    return VisibilityDetector(
      key: ValueKey('profile-reviews-strip-${widget.userId}'),
      onVisibilityChanged: (info) => _onVisibilityChanged(info.visibleFraction),
      child: Column(
        children: [
          SizedBox(
            height: stripHeight,
            child: Listener(
              onPointerDown: (_) => _onInteractionStart(),
              onPointerUp: (_) => _onInteractionEnd(),
              onPointerCancel: (_) => _onInteractionEnd(),
              child: PageView.builder(
                controller: controller,
                clipBehavior: Clip.none,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  final review = reviews[index % reviews.length];
                  return _CarouselItem(
                    controller: controller,
                    index: index,
                    fallbackPage: _currentPage,
                    reduceMotion: reduceMotion,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _openAllReviews,
                      child: _StripReviewCard(review: review),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          _CarouselDots(
            count: reviews.length,
            activeIndex: _currentPage % reviews.length,
          ),
        ],
      ),
    );
  }
}

// Applies a depth effect (scale + opacity falloff from the centered page) so
// the active review stands out and neighbours recede.
class _CarouselItem extends StatelessWidget {
  const _CarouselItem({
    required this.controller,
    required this.index,
    required this.fallbackPage,
    required this.reduceMotion,
    required this.child,
  });

  final PageController controller;
  final int index;
  final int fallbackPage;
  final bool reduceMotion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        double page;
        if (controller.hasClients && controller.position.haveDimensions) {
          page = controller.page ?? fallbackPage.toDouble();
        } else {
          page = fallbackPage.toDouble();
        }
        final distance = (page - index).abs();
        // Neighbours shrink to 0.9 and fade to 0.55; the centered card is full.
        final scale = reduceMotion
            ? 1.0
            : (1 - (distance * 0.1)).clamp(0.9, 1.0).toDouble();
        final opacity = reduceMotion
            ? 1.0
            : (1 - (distance * 0.45)).clamp(0.55, 1.0).toDouble();
        // Transform.scale scales around the centre without affecting layout, so
        // neighbours recede visually while the page slot stays full height.
        return Transform.scale(
          scale: scale,
          child: Opacity(opacity: opacity, child: child),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: child,
      ),
    );
  }
}

// Expanding "pill" page indicator: the active dot stretches into a rounded bar.
class _CarouselDots extends StatelessWidget {
  const _CarouselDots({required this.count, required this.activeIndex});

  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: isActive ? 18 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: isActive
                ? const Color(0xFFF16D34)
                : const Color(0xFFDADDE2),
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}

class _ReviewStripLoadingState extends StatelessWidget {
  const _ReviewStripLoadingState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        height: _reviewStripHeight(context),
        child: const VihiSkeletonGroup(
          child: VihiSkeletonCard(
            borderRadius: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                VihiSkeletonLine(width: 92, height: 18),
                SizedBox(height: 12),
                VihiSkeletonLine(widthFactor: 0.82, height: 13),
                SizedBox(height: 8),
                VihiSkeletonLine(widthFactor: 0.58, height: 13),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileScreenSkeleton extends StatelessWidget {
  const _ProfileScreenSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        VihiSkeletonProfileHeader(),
        Divider(height: 1, color: Color(0xFFE9ECEF)),
        Expanded(
          child: VihiSkeletonVideoGrid(
            itemCount: 9,
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          ),
        ),
      ],
    );
  }
}

class _ReviewStripError extends StatelessWidget {
  const _ReviewStripError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: _reviewStripHeight(context),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE9ECEF)),
        ),
        child: Row(
          children: [
            const Icon(
              Iconsax.warning_2_copy,
              size: 18,
              color: Color(0xFFF16D34),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.l10n.profileReviewsLoadError,
                style: TextStyle(
                  fontSize: 13,
                  fontFamily: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.fontFamily,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
          ],
        ),
      ),
    );
  }
}

class _EmptyReviewStrip extends StatelessWidget {
  const _EmptyReviewStrip();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        height: _reviewStripHeight(context),
        width: double.infinity,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE9ECEF)),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF3ED),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Iconsax.star_copy,
                  size: 19,
                  color: Color(0xFFF16D34),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.profileNoReviewsTitle,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      context.l10n.profileNoReviewsSubtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StripReviewCard extends StatelessWidget {
  const _StripReviewCard({required this.review});

  final ProfileReview review;

  @override
  Widget build(BuildContext context) {
    final reviewBody = review.reviewText.trim().isNotEmpty
        ? review.reviewText.trim()
        : (review.hasMedia
              ? context.l10n.reviewFallbackMedia
              : context.l10n.reviewFallbackRatingOnly);
    final media = review.primaryMedia;
    final theme = Theme.of(context);
    final reviewerUserId = review.reviewerUserId.trim();
    final canOpenReviewerProfile = reviewerUserId.isNotEmpty;
    void openReviewerProfile() {
      if (!canOpenReviewerProfile) {
        return;
      }
      context.push(AppRoutes.viewProfileWithUser(reviewerUserId));
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9ECEF)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(15, 23, 42, 0.045),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: canOpenReviewerProfile ? openReviewerProfile : null,
                child: _StripReviewAvatar(review: review),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: canOpenReviewerProfile
                                ? openReviewerProfile
                                : null,
                            child: Text(
                              review.reviewerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        ReviewRatingStars(
                          score: review.score,
                          size: 14,
                          spacing: 1,
                        ),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(
                      DateFormat('dd MMM yyyy').format(review.createdAt),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  reviewBody,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    height: 1.25,
                    color: const Color(0xFF343A40),
                  ),
                ),
              ),
              if (media != null) ...[
                const SizedBox(width: 9),
                _StripReviewMediaPreview(
                  media: media,
                  extraCount: math.max(0, review.media.length - 1),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _StripReviewMediaPreview extends StatelessWidget {
  const _StripReviewMediaPreview({
    required this.media,
    required this.extraCount,
  });

  final ProfileReviewMedia media;
  final int extraCount;

  @override
  Widget build(BuildContext context) {
    final previewUrl = SafeUrl.sanitizeNetworkUrl(media.previewUrl);
    return Container(
      width: 44,
      height: 44,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFFF3F4F6),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (previewUrl != null)
            VihiImage(url: previewUrl, fit: BoxFit.cover)
          else
            const ColoredBox(color: Color(0xFFE9ECEF)),
          if (media.isVideo)
            Center(
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Iconsax.play_copy,
                  size: 13,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          if (extraCount > 0)
            Positioned(
              right: 5,
              top: 5,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '+$extraCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StripReviewAvatar extends StatelessWidget {
  const _StripReviewAvatar({required this.review});

  final ProfileReview review;

  String get _fallbackInitial {
    final trimmed = review.reviewerName.trim();
    if (trimmed.isEmpty) return 'U';
    return trimmed.substring(0, 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final avatarUrl = SafeUrl.sanitizeNetworkUrl(review.reviewerAvatarUrl);
    return Container(
      width: 34,
      height: 34,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Color(0xFF9DBBE8), Color(0xFFF6B11E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: avatarUrl != null
          ? ClipOval(
              child: VihiImage(url: avatarUrl, fit: BoxFit.cover),
            )
          : Center(
              child: Text(
                _fallbackInitial,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: Theme.of(
                    context,
                  ).textTheme.titleLarge?.fontFamily,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;
  final bool showStar;

  const _ProfileStat({
    required this.value,
    required this.label,
    this.showStar = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 20,
                color: Colors.black,
                height: 1.5,
              ),
            ),
            if (showStar) ...[
              SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.star_rounded,
                size: AppSpacing.iconMd,
                color: const Color(0xFFFFB800),
              ),
            ],
          ],
        ),
        SizedBox(height: AppSpacing.xs),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
            fontSize: 12,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _ProfileActionItem extends StatelessWidget {
  final String label;
  final bool isDestructive;
  final VoidCallback onTap;

  const _ProfileActionItem({
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return VihiPressable(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: 16,
            fontWeight: isDestructive ? FontWeight.w600 : FontWeight.w500,
            color: isDestructive
                ? const Color(0xFFDC3545) // red for Report / Block
                : Colors.black, // black for Share profile
          ),
        ),
      ),
    );
  }
}

class _PinnedTabBarDelegate extends SliverPersistentHeaderDelegate {
  const _PinnedTabBarDelegate({required this.child});

  final Widget child;

  @override
  double get minExtent => kTextTabBarHeight;

  @override
  double get maxExtent => kTextTabBarHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  bool shouldRebuild(covariant _PinnedTabBarDelegate oldDelegate) {
    return oldDelegate.child != child;
  }
}

class _ProfileScreenTabBar extends StatelessWidget {
  const _ProfileScreenTabBar({required this.labels});

  static const EdgeInsets _scrollLabelPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
  );
  static const double _minimumTabWidth = 72;

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle =
        theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500) ??
        const TextStyle(fontSize: 14, fontWeight: FontWeight.w500);

    return Material(
      color: Colors.white,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final shouldScroll = _shouldScroll(
            context: context,
            availableWidth: constraints.maxWidth,
            labels: labels,
            style: baseStyle,
          );

          return TabBar(
            isScrollable: shouldScroll,
            labelColor: Colors.orange,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.orange,
            tabAlignment: shouldScroll ? TabAlignment.start : TabAlignment.fill,
            labelPadding: shouldScroll ? _scrollLabelPadding : EdgeInsets.zero,
            tabs: [for (final label in labels) Tab(text: label)],
          );
        },
      ),
    );
  }

  bool _shouldScroll({
    required BuildContext context,
    required double availableWidth,
    required List<String> labels,
    required TextStyle style,
  }) {
    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final requiredWidth = labels.fold<double>(0, (sum, label) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        maxLines: 1,
        textDirection: textDirection,
        textScaler: textScaler,
      )..layout();
      return sum +
          math.max(
            painter.width + _scrollLabelPadding.horizontal,
            _minimumTabWidth,
          );
    });
    return requiredWidth > availableWidth;
  }
}
