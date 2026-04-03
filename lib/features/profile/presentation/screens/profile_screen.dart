import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userpb;
import 'dart:ui';

import '../../../../app.dart';
import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../data/repositories/profile_repository.dart';
import '../../domain/entities/viewer_profile_data.dart';
import '../../../chat/domain/presence_state.dart';
import '../../../chat/presentation/providers/presence_store.dart';
import '../../../presence/presentation/providers/global_presence_providers.dart';
import '../../../presence/presentation/widgets/presence_status_text.dart';
import '../providers/current_user_profile_provider.dart';
import '../providers/viewer_profile_provider.dart';
import '../../../chat/presentation/widgets/dialogs/report_block_dialogs.dart';
import '../providers/followers_following_provider.dart';
import '../widgets/profile_gigs_done_grid.dart';
import '../widgets/profile_gigs_posted_grid.dart';
import '../widgets/profile_saved_grid.dart';
import '../widgets/profile_videos_grid.dart';
import '../widgets/remove_follower_bottom_sheet.dart';
import '../widgets/report_user_bottom_sheet.dart';
import '../widgets/share_profile_bottom_sheet.dart';

String _formatCount(int n) {
  if (n >= 1000000) {
    return '${(n / 1000000).toStringAsFixed(1)}M';
  }
  if (n >= 1000) {
    return '${(n / 1000).toStringAsFixed(1)}k';
  }
  return n.toString();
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
            loading: () => const Center(child: CircularProgressIndicator()),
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
          loading: () => const Center(child: CircularProgressIndicator()),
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
        const Expanded(child: Center(child: Text('User not found'))),
      ],
    );
  }
}

class _OwnProfileContent extends StatelessWidget {
  final userpb.User user;

  const _OwnProfileContent({required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayName = [
      user.firstName,
      user.lastName,
    ].where((s) => s.isNotEmpty).join(' ').trim();
    final name = displayName.isNotEmpty ? displayName : user.username;
    final bio = user.bio.isNotEmpty ? user.bio : null;
    final avatarUrl = SafeUrl.sanitizeNetworkUrl(
      user.avatarUrl.isNotEmpty ? user.avatarUrl : null,
    );
    final followers = user.followerCount;

    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                const SizedBox(width: 40), // balance settings icon on the right
                Expanded(
                  child: Center(
                    child: Text(
                      user.username,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Iconsax.menu_copy),
                  onPressed: () => context.push(AppRoutes.settings),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              children: [
                SizedBox(height: AppSpacing.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: const Color(0xFFE0E0E0),
                      backgroundImage: avatarUrl != null
                          ? VihiImage.provider(avatarUrl)
                          : null,
                      child: avatarUrl == null
                          ? const Icon(
                              Iconsax.user_copy,
                              size: 40,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            name,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (bio != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              bio,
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
                ),
                SizedBox(height: AppSpacing.xl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ProfileStat(
                      value: '0',
                      label: context.l10n.profilePosts,
                      showStar: false,
                    ),
                    SizedBox(width: AppSpacing.xxl),
                    GestureDetector(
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
                    SizedBox(width: AppSpacing.xxl),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.push(
                        AppRoutes.ratingsReviews,
                        extra: 'profile',
                      ),
                      child: _ProfileStat(
                        value: '0',
                        label: context.l10n.profileRatings,
                        showStar: true,
                      ),
                    ),
                    SizedBox(width: AppSpacing.xxl),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () =>
                          context.push(AppRoutes.gigHistory, extra: 'profile'),
                      child: _ProfileStat(
                        value: '0',
                        label: context.l10n.profileGigsDone,
                        showStar: false,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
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
                                    backgroundColor: const Color(0xFFE9ECEF),
                                    side: BorderSide.none,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Iconsax.edit_copy,
                                        size: 18,
                                        color: Colors.black,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        context.l10n.editProfile,
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 14,
                                        ),
                                        overflow: TextOverflow.ellipsis,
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
                                    backgroundColor: const Color(0xFFE9ECEF),
                                    side: BorderSide.none,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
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
                        _ProfileReviewsStrip(
                          userId: user.id,
                          rating: '0',
                          totalRatings: '0',
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _PinnedTabBarDelegate(
                    child: Material(
                      color: Colors.white,
                      child: TabBar(
                        isScrollable: true,
                        labelColor: Colors.orange,
                        unselectedLabelColor: Colors.grey,
                        indicatorColor: Colors.orange,
                        tabAlignment: TabAlignment.center,
                        tabs: [
                          Tab(text: context.l10n.profileTabVideos),
                          Tab(text: context.l10n.profileTabGigsPosted),
                          Tab(text: context.l10n.profileTabGigsDone),
                          Tab(text: context.l10n.profileTabSaved),
                        ],
                      ),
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
                  ProfileGigsDoneGrid(userId: user.id, username: user.username),
                  const ProfileSavedGrid(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewerProfileContent extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final headerUsername = profile.username.isNotEmpty
        ? profile.username
        : profile.displayName;

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Iconsax.arrow_left_2_copy),
                  onPressed: () => context.pop(),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      headerUsername,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Iconsax.more_2_copy, size: 20),
                  onPressed: () => _showProfileActionsSheet(context),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              children: [
                SizedBox(height: AppSpacing.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: const Color(0xFFE0E0E0),
                      backgroundImage: () {
                        final url = SafeUrl.sanitizeNetworkUrl(
                          profile.avatarUrl,
                        );
                        return url != null ? VihiImage.provider(url) : null;
                      }(),
                      child: () {
                        final url = SafeUrl.sanitizeNetworkUrl(
                          profile.avatarUrl,
                        );
                        return url == null
                            ? const Icon(
                                Iconsax.user_copy,
                                size: 40,
                                color: Colors.white,
                              )
                            : null;
                      }(),
                    ),
                    SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.displayName,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (PresenceStatusText.isVisible(presence)) ...[
                            const SizedBox(height: 4),
                            PresenceStatusText(
                              presence: presence,
                              showDot: true,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: presence is PresenceOnline
                                    ? AppColors.success
                                    : AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          if (profile.bio != null &&
                              (profile.bio as String).isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              profile.bio as String,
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
                ),
                SizedBox(height: AppSpacing.xl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ProfileStat(
                      value: profile.postsCount,
                      label: context.l10n.profilePosts,
                      showStar: false,
                    ),
                    SizedBox(width: AppSpacing.xxl),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.push(
                        AppRoutes.followersFollowing,
                        extra: {
                          'username': profile.username.isNotEmpty
                              ? profile.username
                              : profile.displayName,
                          'userId': profile.userId,
                          'initialTab': 'followers',
                        },
                      ),
                      child: _ProfileStat(
                        value: _formatCount(followersCount.clamp(0, 1 << 30)),
                        label: context.l10n.profileFollowers,
                        showStar: false,
                      ),
                    ),
                    SizedBox(width: AppSpacing.xxl),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.push(
                        AppRoutes.ratingsReviews,
                        extra: 'profile',
                      ),
                      child: _ProfileStat(
                        value: profile.rating,
                        label: context.l10n.profileRatings,
                        showStar: true,
                      ),
                    ),
                    SizedBox(width: AppSpacing.xxl),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () =>
                          context.push(AppRoutes.gigHistory, extra: 'profile'),
                      child: _ProfileStat(
                        value: profile.gigsDone,
                        label: context.l10n.profileGigsDone,
                        showStar: false,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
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
                                              displayName: profile.displayName,
                                              avatarUrl: profile.avatarUrl,
                                              isFollowing: true,
                                              onRemove: onConfirmUnfollow,
                                            );
                                          } else {
                                            onToggleFollow();
                                          }
                                        },
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: const Color(0xFFE9ECEF),
                                    side: BorderSide.none,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                  ),
                                  child: followLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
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
                                                  ? Iconsax.tick_circle_copy
                                                  : Iconsax.user_add_copy,
                                              size: 18,
                                              color: Colors.black,
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                isFollowing
                                                    ? context.l10n.following
                                                    : context.l10n.follow,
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
                                    backgroundColor: const Color(0xFFE9ECEF),
                                    side: BorderSide.none,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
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
                                          'Message',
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
                          rating: profile.rating,
                          totalRatings: profile.totalRatings,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _PinnedTabBarDelegate(
                    child: Material(
                      color: Colors.white,
                      child: TabBar(
                        isScrollable: true,
                        labelColor: Colors.orange,
                        unselectedLabelColor: Colors.grey,
                        indicatorColor: Colors.orange,
                        tabAlignment: TabAlignment.center,
                        tabs: [
                          Tab(text: context.l10n.profileTabVideos),
                          Tab(text: context.l10n.profileTabGigsPosted),
                          Tab(text: context.l10n.profileTabGigsDone),
                        ],
                      ),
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

class _ProfileReviewsStrip extends ConsumerStatefulWidget {
  const _ProfileReviewsStrip({
    this.userId,
    required this.rating,
    required this.totalRatings,
  });

  final String? userId;
  final String rating;
  final String totalRatings;

  @override
  ConsumerState<_ProfileReviewsStrip> createState() =>
      _ProfileReviewsStripState();
}

class _ProfileReviewsStripState extends ConsumerState<_ProfileReviewsStrip> {
  // Controls how much of the previous/next card peeks in.
  // Lower value => more side cards visible, higher value => less peek.
  final PageController _pageController = PageController(viewportFraction: 0.85);
  int _currentPage = 0;

  final List<_Review> _mockReviews = const [
    _Review(
      name: 'Saksham',
      date: '2 weeks ago',
      rating: 4,
      text:
          '“Arrived on time and fixed the issue quickly. Very professional. They diagnosed the issue with my ceiling fan within minutes and had it spinning silently again in no time. Highly recommended!”',
      gigTitle: 'Switchboard Repair',
      gigDescription:
          'My sink is broken and causing leak due\nto which whole floor is getting wet.',
    ),
    _Review(
      name: 'Charu',
      date: '1 week ago',
      rating: 5,
      text:
          '“Great experience! Explained the problem well and shared useful tips. Fixed things quickly and left everything neat and clean after completing the work.”',
      gigTitle: 'Kitchen Sink Fix',
      gigDescription:
          'Need urgent sink leak repair and drain\ncleaning in kitchen area.',
    ),
    _Review(
      name: 'Aryan',
      date: '3 days ago',
      rating: 4,
      text:
          '“Smooth installation and clean setup. Happy with the overall service. Clear communication and punctual arrival.”',
      gigTitle: 'Ceiling Fan Service',
      gigDescription:
          'Fan making noise and rotating slowly.\nNeed inspection and repair.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return SizedBox(
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      l10n.customerReviews,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.fontFamily,
                        fontSize: 18,
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                        height: 1.6,
                        letterSpacing: 0.36,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        context.push(
                          AppRoutes.ratingsReviews,
                          extra: 'profile',
                        );
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 0),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'See all',
                        style: TextStyle(
                          color: Color(0xFFF16D34),
                          fontFamily: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.fontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          height: 1.6,
                          letterSpacing: 0.32,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4), // Top space: 4px per Figma spec
              SizedBox(
                width: double.infinity,
                height:
                    118, // Slightly increased from 108px per "increase box size" request
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      bottom: 0,
                      child: SizedBox.expand(
                        child: PageView.builder(
                          controller: PageController(
                            initialPage: 500 * _mockReviews.length,
                            viewportFraction:
                                0.85, // Adjusted for slightly wider cards
                          ),
                          padEnds: true,
                          itemCount:
                              1000 * _mockReviews.length, // Simulate infinite
                          onPageChanged: (index) {
                            setState(
                              () => _currentPage = index % _mockReviews.length,
                            );
                          },
                          itemBuilder: (context, index) {
                            final review =
                                _mockReviews[index % _mockReviews.length];
                            return GestureDetector(
                              onTap: () {
                                _showCustomerReviewsOverlay(review);
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ), // 12+12 = 24px gap between cards
                                child: _ReviewCard(review: review),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8), // Reduced bottom margin
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(_mockReviews.length, (index) {
                    final isActive = index == _currentPage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isActive
                            ? const Color(0xFFF16D34)
                            : const Color(0xFFDEE2E6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showCustomerReviewsOverlay(_Review review) async {
    if (!mounted) return;
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'customer_reviews_overlay',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (ctx, animation, secondaryAnimation) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(ctx).pop(),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(
                    color: AppColors.backgroundSecondary.withValues(
                      alpha: 0.45,
                    ),
                  ),
                ),
              ),
            ),
            Center(
              child: _CustomerReviewsOverlayCard(
                review: review,
                onClose: () => Navigator.of(ctx).pop(),
              ),
            ),
          ],
        );
      },
      transitionBuilder: (ctx, anim, secondaryAnim, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOut);
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.98, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

class _CustomerReviewsOverlayCard extends StatelessWidget {
  const _CustomerReviewsOverlayCard({
    required this.review,
    required this.onClose,
  });

  final _Review review;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 359,
      child: Container(
        padding: const EdgeInsets.only(
          top: 11,
          left: 10,
          right: 10,
          bottom: 20,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.08),
              offset: Offset(0, 4),
              blurRadius: 16,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFE0E0E0),
                  ),
                  child: const Icon(
                    Iconsax.user_copy,
                    size: 22,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.name,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 20,
                          fontFamily: Theme.of(
                            context,
                          ).textTheme.titleLarge?.fontFamily,
                          fontWeight: FontWeight.w400,
                          height: 1.5,
                          letterSpacing: 0.20,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      Text(
                        review.date,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 16,
                          fontFamily: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.fontFamily,
                          fontWeight: FontWeight.w500,
                          height: 1.60,
                          letterSpacing: 0.32,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onClose,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  icon: const Icon(
                    Icons.close,
                    size: 26,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final filled = index < review.rating;
                return Icon(
                  Icons.star_rounded,
                  size: 42,
                  color: filled
                      ? const Color(0xFFF6B11E)
                      : const Color(0xFFD0D5DB),
                );
              }),
            ),
            const SizedBox(height: 12),
            Text(
              review.text,
              style: TextStyle(
                color: Color(0xFF343A40),
                fontSize: 16,
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontWeight: FontWeight.w500,
                height: 1.60,
                letterSpacing: 0.32,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 61,
                    height: 85,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFB8C2CC), Color(0xFF86939E)],
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: const Color(0xBA212529),
                          borderRadius: BorderRadius.circular(54),
                        ),
                        child: const Icon(
                          Iconsax.play_copy,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          review.gigTitle,
                          style: TextStyle(
                            color: Color(0xFF1D1B20),
                            fontSize: 16,
                            fontFamily: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.fontFamily,
                            fontWeight: FontWeight.w700,
                            height: 1.60,
                            letterSpacing: 0.32,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          review.gigDescription,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontFamily: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.fontFamily,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w400,
                            height: 1.50,
                            letterSpacing: 0.42,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Review {
  final String name;
  final String date;
  final int rating;
  final String text;
  final String gigTitle;
  final String gigDescription;

  const _Review({
    required this.name,
    required this.date,
    required this.rating,
    required this.text,
    required this.gigTitle,
    required this.gigDescription,
  });
}

class _ReviewCard extends StatelessWidget {
  final _Review review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width:
            330, // Slightly increased from 315px per "increase box size" request
        height:
            118, // Slightly increased from 108px per "increase box size" request
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE9ECEF), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment
                .center, // Center vertically in 118px high card
            crossAxisAlignment:
                CrossAxisAlignment.start, // Left align by default
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.start, // Align header content to the left
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44, // Reverted to 44px for better balance
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF9DBBE8),
                    ),
                    child: const Icon(
                      Iconsax.profile_circle_copy,
                      size: 24,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(
                    width: 12,
                  ), // Reduced from 17 to match mockup balance
                  Expanded(
                    // Restored to Expanded to allow full header width
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment
                              .spaceBetween, // Push stars and name to extremes
                          children: [
                            Flexible(
                              child: Text(
                                review.name,
                                style: TextStyle(
                                  fontSize:
                                      18, // Restored to 18px per Figma spec
                                  fontFamily: Theme.of(
                                    context,
                                  ).textTheme.titleLarge?.fontFamily,
                                  fontWeight: FontWeight
                                      .w400, // Regular (400) weight per Figma spec
                                  color: AppColors.textPrimary,
                                  height:
                                      1.5, // 150% line height per Figma spec
                                  letterSpacing:
                                      0.18, // 1% of 18px per Figma spec
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                right: 5,
                              ), // Added requested padding from right
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(5, (index) {
                                  return const Icon(
                                    Icons.star_rounded,
                                    size: 20, // Strict 20px height from Figma
                                    color: Color(0xFFF6B11E),
                                  );
                                }),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          review.date,
                          style: TextStyle(
                            fontSize: 10,
                            fontFamily: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.fontFamily,
                            fontWeight: FontWeight.w300,
                            color: AppColors.textSecondary,
                            height: 1.4,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10), // Internal gap: 10px per Figma spec
              Text(
                review.text,
                maxLines: 2,
                textAlign: TextAlign.start, // Left aligned per user request
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.fontFamily,
                  fontWeight:
                      FontWeight.w300, // Light (300) weight per Figma spec
                  color: Color(0xFF343A40),
                  height: 1.4, // 140% line height per Figma spec
                  letterSpacing: 0.6, // 5% of 12px per Figma spec
                ),
              ),
            ],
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
