import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../../../app.dart';
import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../onboarding/data/repositories/onboarding_repository.dart';
import '../providers/current_user_profile_provider.dart';
import '../providers/viewer_profile_provider.dart';
import '../widgets/profile_videos_grid.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, this.userId});

  /// Null = current user's own profile (with bottom nav when used in shell).
  /// Non-null = view another user's profile (used by /viewProfile/:userId route).
  final String? userId;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isFollowing = false;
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
                    'Unable to load profile',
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
                    'Something went wrong',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => ref.invalidate(currentUserProfileProvider),
                    child: const Text('Retry'),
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
            // Initialize follower count once from API data
            _viewerFollowersCount ??=
                int.tryParse(data.followersCount) ?? _viewerFollowersCount ?? 0;
            return _ViewerProfileContent(
              profile: data,
              isFollowing: _isFollowing,
              followLoading: _followLoading,
              followersCount: _viewerFollowersCount ?? 0,
              onToggleFollow: () => _toggleFollow(data.userId),
            );
          },
        ),
      ),
    );
  }

  Future<void> _toggleFollow(String userId) async {
    if (_followLoading || userId.isEmpty) return;
    setState(() => _followLoading = true);
    final repo = ref.read(onboardingRepositoryProvider);
    final result = _isFollowing
        ? await repo.unfollowUser(userId)
        : await repo.followUser(userId);
    if (!mounted) return;
    setState(() => _followLoading = false);
    if (result.isSuccess) {
      setState(() {
        _isFollowing = !_isFollowing;
        if (_viewerFollowersCount != null) {
          final delta = _isFollowing ? 1 : -1;
          _viewerFollowersCount = (_viewerFollowersCount! + delta).clamp(
            0,
            1 << 30,
          );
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
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? 'Something went wrong')),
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
    final following = user.followingCount;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Iconsax.arrow_left_2_copy),
                onPressed: () => context.pushReplacement(AppRoutes.feed),
              ),
              Text(
                'Profile',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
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
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 8),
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
                  const SizedBox(width: 16),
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
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Flexible(
                          child: _ProfileStat(value: '0', label: 'Posts'),
                        ),
                        const _VerticalDividerStat(),
                        Flexible(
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
                              label: 'Followers',
                            ),
                          ),
                        ),
                        const _VerticalDividerStat(),
                        Flexible(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => context.push(
                              AppRoutes.followersFollowing,
                              extra: {
                                'username': user.username,
                                'initialTab': 'following',
                              },
                            ),
                            child: _ProfileStat(
                              value: _formatCount(following.toInt()),
                              label: 'Following',
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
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
                          children: const [
                            Icon(
                              Iconsax.edit_copy,
                              size: 18,
                              color: Colors.black,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Edit profile',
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 34,
                      child: OutlinedButton(
                        onPressed: () {},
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
                                'Share profile',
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
        const SizedBox(height: 16),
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
                  tabs: const [
                    Tab(text: 'Videos'),
                    Tab(text: 'Jobs Done'),
                    Tab(text: 'Saved'),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: TabBarView(
                    children: [
                      ProfileVideosGrid(
                        userId: user.id,
                        username: user.username,
                      ),
                      Center(
                        child: Text(
                          'Jobs Done',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Center(
                        child: Text(
                          'Saved',
                          style: theme.textTheme.titleMedium,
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

  static String _formatCount(int n) {
    if (n >= 1000000) {
      return '${(n / 1000000).toStringAsFixed(1)}M';
    }
    if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(1)}k';
    }
    return n.toString();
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

  final dynamic
  profile; // ViewerProfileData, kept dynamic to avoid extra import snippet here
  final bool isFollowing;
  final bool followLoading;
  final int followersCount;
  final VoidCallback onToggleFollow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Iconsax.arrow_left_2_copy),
                onPressed: () => context.pop(),
              ),
              Text(
                context.l10n.viewProfile,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: const Color(0xFFE0E0E0),
                    backgroundImage:
                        profile.avatarUrl != null &&
                            (profile.avatarUrl as String).isNotEmpty
                        ? VihiImage.provider(profile.avatarUrl as String)
                        : null,
                    child:
                        (profile.avatarUrl == null ||
                            (profile.avatarUrl as String).isEmpty)
                        ? const Icon(
                            Iconsax.user_copy,
                            size: 40,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  const SizedBox(width: 16),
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
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Flexible(
                          child: _ProfileStat(
                            value: profile.postsCount as String,
                            label: 'Posts',
                          ),
                        ),
                        const _VerticalDividerStat(),
                        Flexible(
                          child: GestureDetector(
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
                              value: followersCount.toString(),
                              label: 'Followers',
                            ),
                          ),
                        ),
                        const _VerticalDividerStat(),
                        Flexible(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => context.push(
                              AppRoutes.followersFollowing,
                              extra: {
                                'username': profile.displayName as String,
                                'userId': profile.userId as String,
                                'initialTab': 'following',
                              },
                            ),
                            child: _ProfileStat(value: '-', label: 'Following'),
                          ),
                        ),
                        const _VerticalDividerStat(),
                        Flexible(
                          child: _ProfileStat(
                            value: profile.jobsDone as String,
                            label: 'Jobs Done',
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 34,
                      child: OutlinedButton(
                        onPressed: followLoading ? null : onToggleFollow,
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
                  const SizedBox(width: 12),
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
                                context.l10n.messages,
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
        const SizedBox(height: 16),
        Expanded(
          child: DefaultTabController(
            length: 3,
            child: Column(
              children: [
                const TabBar(
                  isScrollable: true,
                  labelColor: Colors.orange,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: Colors.orange,
                  tabAlignment: TabAlignment.center,
                  tabs: [
                    Tab(text: 'Videos'),
                    Tab(text: 'Jobs Done'),
                    Tab(text: 'Saved'),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: TabBarView(
                    children: [
                      ProfileVideosGrid(
                        userId: profile.userId as String,
                        username: profile.displayName as String,
                      ),
                      Center(
                        child: Text(
                          'Jobs Done',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Center(
                        child: Text(
                          'Saved',
                          style: theme.textTheme.titleMedium,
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
}

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;

  const _ProfileStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
        ),
      ],
    );
  }
}

class _VerticalDividerStat extends StatelessWidget {
  const _VerticalDividerStat();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 40, color: const Color(0xFFCED4DA));
  }
}
