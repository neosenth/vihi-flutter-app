import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../../../app.dart';
import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../data/repositories/profile_repository.dart';
import '../../../onboarding/data/repositories/onboarding_repository.dart';
import '../../domain/entities/viewer_profile_data.dart';
import '../providers/current_user_profile_provider.dart';
import '../providers/viewer_profile_provider.dart';
import '../../../chat/presentation/widgets/dialogs/report_block_dialogs.dart';
import '../providers/followers_following_provider.dart';
import '../widgets/profile_jobs_done_grid.dart';
import '../widgets/profile_jobs_posted_grid.dart';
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
            // Merge follow state: cache (from toggle) overrides API so UI updates immediately.
            _followStateCache[viewingUserId] ??= data.isFollowing;
            final isFollowing =
                _followStateCache[viewingUserId] ?? data.isFollowing;
            // Initialize follower count once from cache or API data.
            _viewerFollowersCount ??=
                _followersCountCache[viewingUserId] ??
                int.tryParse(data.followersCount) ??
                0;
            return _ViewerProfileContent(
              profile: data,
              isFollowing: isFollowing,
              followLoading: _followLoading,
              followersCount: _viewerFollowersCount ?? 0,
              onToggleFollow: () => _toggleFollow(data.userId, isFollowing),
            );
          },
        ),
      ),
    );
  }

  Future<void> _toggleFollow(String userId, bool currentIsFollowing) async {
    if (_followLoading || userId.isEmpty) return;
    setState(() => _followLoading = true);
    final repo = ref.read(onboardingRepositoryProvider);
    final result = currentIsFollowing
        ? await repo.unfollowUser(userId)
        : await repo.followUser(userId);
    if (!mounted) return;
    setState(() => _followLoading = false);
    if (result.isSuccess) {
      final newIsFollowing = !currentIsFollowing;
      setState(() {
        _followStateCache[userId] = newIsFollowing;
        if (_viewerFollowersCount != null) {
          final delta = newIsFollowing ? 1 : -1;
          _viewerFollowersCount = (_viewerFollowersCount! + delta).clamp(
            0,
            1 << 30,
          );
          _followersCountCache[userId] = _viewerFollowersCount!;
        }
      });
      final currentUserId = ref.read(authStateProvider).value?.user?.id ?? '';
      if (currentUserId.isNotEmpty) {
        await ref
            .read(sqliteApiCacheServiceProvider)
            .invalidate(
              namespace: ApiCachePolicies.viewerProfile.namespace,
              userScope: '$currentUserId::$userId',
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
  final User user;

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

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  user.username,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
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
                    onTap: () => context.push(AppRoutes.ratingsReviews, extra: 'profile'),
                    child: _ProfileStat(
                      value: '0',
                      label: context.l10n.profileRatings,
                      showStar: true,
                    ),
                  ),
                  SizedBox(width: AppSpacing.xxl),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.push(AppRoutes.jobHistory, extra: 'profile'),
                    child: _ProfileStat(
                      value: '0',
                      label: context.l10n.profileJobsDone,
                      showStar: false,
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 34,
                      child: OutlinedButton(
                        onPressed: () => context.push(AppRoutes.editProfile),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0xFFE9ECEF),
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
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
                              style: const TextStyle(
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
                          padding: const EdgeInsets.symmetric(horizontal: 8),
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
                                style: const TextStyle(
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
            ],
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        Expanded(
          child: DefaultTabController(
            length: 4,
            child: Column(
              children: [
                TabBar(
                  isScrollable: true,
                  labelColor: Colors.orange,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: Colors.orange,
                  tabAlignment: TabAlignment.center,
                  tabs: [
                    Tab(text: context.l10n.profileTabVideos),
                    Tab(text: context.l10n.profileTabJobsPosted),
                    Tab(text: context.l10n.profileTabJobsDone),
                    Tab(text: context.l10n.profileTabSaved),
                  ],
                ),
                SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: TabBarView(
                    children: [
                      ProfileVideosGrid(
                        userId: user.id,
                        username: user.username,
                      ),
                      ProfileJobsPostedGrid(
                        creatorId: user.id,
                        username: user.username,
                      ),
                      ProfileJobsDoneGrid(
                        userId: user.id,
                        username: user.username,
                      ),
                      const ProfileSavedGrid(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ViewerProfileContent extends StatelessWidget {
  const _ViewerProfileContent({
    required this.profile,
    required this.isFollowing,
    required this.followLoading,
    required this.followersCount,
    required this.onToggleFollow,
  });

  final ViewerProfileData profile;
  final bool isFollowing;
  final bool followLoading;
  final int followersCount;
  final VoidCallback onToggleFollow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final username = profile.username.isNotEmpty
        ? profile.username
        : profile.displayName;

    return Column(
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
              SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  username,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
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
                        profile.avatarUrl as String?,
                      );
                      return url != null ? VihiImage.provider(url) : null;
                    }(),
                    child: () {
                      final url = SafeUrl.sanitizeNetworkUrl(
                        profile.avatarUrl as String?,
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
                          profile.displayName as String,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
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
                    value: profile.postsCount as String,
                    label: context.l10n.profilePosts,
                    showStar: false,
                  ),
                  SizedBox(width: AppSpacing.xxl),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.push(
                      AppRoutes.followersFollowing,
                      extra: {
                        'username': profile.displayName as String,
                        'userId': profile.userId as String,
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
                    onTap: () => context.push(AppRoutes.ratingsReviews, extra: 'profile'),
                    child: _ProfileStat(
                      value: profile.rating ?? '0',
                      label: context.l10n.profileRatings,
                      showStar: true,
                    ),
                  ),
                  SizedBox(width: AppSpacing.xxl),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.push(AppRoutes.jobHistory, extra: 'profile'),
                    child: _ProfileStat(
                      value: profile.jobsDone as String,
                      label: context.l10n.profileJobsDone,
                      showStar: false,
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.xl),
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
                                    onRemove: () {}, // Unfollow API not integrated; sheet only closes.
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
                          padding: const EdgeInsets.symmetric(horizontal: 8),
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
                                mainAxisAlignment: MainAxisAlignment.center,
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
                                      style: const TextStyle(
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
                            'userName': profile.displayName as String,
                          };
                          if (profile.avatarUrl != null &&
                              (profile.avatarUrl as String).isNotEmpty) {
                            queryParams['userAvatar'] =
                                profile.avatarUrl as String;
                          }
                          context.push(
                            Uri(
                              path: AppRoutes.chatWithUser(
                                profile.userId as String,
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
                          padding: const EdgeInsets.symmetric(horizontal: 8),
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
                                style: const TextStyle(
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
            ],
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        Expanded(
          child: DefaultTabController(
            length: 3,
            child: Column(
              children: [
                TabBar(
                  isScrollable: true,
                  labelColor: Colors.orange,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: Colors.orange,
                  tabAlignment: TabAlignment.center,
                  tabs: [
                    Tab(text: context.l10n.profileTabVideos),
                    Tab(text: context.l10n.profileTabJobsPosted),
                    Tab(text: context.l10n.profileTabJobsDone),
                  ],
                ),
                SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: TabBarView(
                    children: [
                      ProfileVideosGrid(
                        userId: profile.userId as String,
                        username: profile.displayName as String,
                      ),
                      ProfileJobsPostedGrid(
                        creatorId: profile.userId as String,
                        username: profile.displayName as String,
                      ),
                      ProfileJobsDoneGrid(
                        userId: profile.userId as String,
                        username: profile.displayName as String,
                      ),
                      Center(
                        child: Text(
                          'Only visible on your profile',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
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
                            reasonCode: reportReasonToCode(reason),
                            details: otherText,
                          );
                          if (!context.mounted) return false;
                          if (!result.isSuccess) {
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
                          final result =
                              await repo.blockUser(profile.userId);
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
    return InkWell(
      onTap: onTap,
      child: Padding(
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
      ),
    );
  }
}
