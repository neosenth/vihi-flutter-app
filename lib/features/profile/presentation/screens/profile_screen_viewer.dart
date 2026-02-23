import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/cache/app_media_cache.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/dialogs/app_modal_bottom_sheet.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../domain/entities/viewer_profile_data.dart';
import '../../../onboarding/data/repositories/onboarding_repository.dart';
import '../providers/viewer_profile_provider.dart';
import '../widgets/profile_videos_grid.dart';

class ProfileScreenViewer extends ConsumerStatefulWidget {
  const ProfileScreenViewer({super.key, this.userId});

  final String? userId;

  @override
  ConsumerState<ProfileScreenViewer> createState() =>
      _ProfileScreenViewerState();
}

class _ProfileScreenViewerState extends ConsumerState<ProfileScreenViewer> {
  bool _isFollowing = false;
  bool _followLoading = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userId = widget.userId;

    if (userId == null || userId.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Iconsax.arrow_left_copy),
            onPressed: () => context.pop(),
          ),
        ),
        body: Center(
          child: Text(
            context.l10n.pageNotFound,
            style: theme.textTheme.bodyLarge,
          ),
        ),
      );
    }

    final profileAsync = ref.watch(viewerProfileProvider(userId));

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: profileAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => _buildErrorContent(context, theme),
          data: (data) {
            if (data == null) {
              return _buildErrorContent(context, theme);
            }
            return _buildProfileContent(context, theme, data);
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
      setState(() => _isFollowing = !_isFollowing);
    } else {
      AppSnackbar.show(
        context,
        message: result.error ?? 'Something went wrong',
      );
    }
  }

  Widget _buildErrorContent(BuildContext context, ThemeData theme) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Iconsax.arrow_left_copy),
                onPressed: () => context.pop(),
              ),
            ],
          ),
        ),
        const Expanded(child: Center(child: Text('User not found'))),
      ],
    );
  }

  Widget _buildProfileContent(
    BuildContext context,
    ThemeData theme,
    ViewerProfileData profile,
  ) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Iconsax.arrow_left_copy),
                onPressed: () => context.pop(),
              ),
              Text(
                context.l10n.viewProfile,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                icon: const Icon(Iconsax.more_2_copy),
                onPressed: () {
                  _showProfileActionsSheet(context, profile.userId);
                },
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
                  _buildAvatar(profile.avatarUrl),
                  const SizedBox(width: 16),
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
                        if (profile.bio != null && profile.bio!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            profile.bio!,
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
                            value: profile.postsCount,
                            label: 'Posts',
                          ),
                        ),
                        const _VerticalDividerStat(),
                        Flexible(
                          child: _ProfileStat(
                            value: profile.followersCount,
                            label: 'Followers',
                          ),
                        ),
                        const _VerticalDividerStat(),
                        Flexible(
                          child: _ProfileStat(
                            value: profile.totalRatings == '0'
                                ? profile.rating
                                : '${profile.rating} (${profile.totalRatings})',
                            label: 'Ratings',
                            showStar: true,
                          ),
                        ),
                        const _VerticalDividerStat(),
                        Flexible(
                          child: _ProfileStat(
                            value: profile.jobsDone,
                            label: 'Jobs Done',
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              if (profile.totalRatings != '0')
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${profile.totalRatings} total reviews from completed gigs',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 34,
                      child: OutlinedButton(
                        onPressed: _followLoading
                            ? null
                            : () => _toggleFollow(profile.userId),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0xFFE9ECEF),
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: _followLoading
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
                                    _isFollowing
                                        ? Iconsax.tick_circle_copy
                                        : Iconsax.user_add_copy,
                                    size: 18,
                                    color: Colors.black,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      _isFollowing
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
                            'userName': profile.displayName,
                          };
                          if (profile.avatarUrl != null &&
                              profile.avatarUrl!.isNotEmpty) {
                            queryParams['userAvatar'] = profile.avatarUrl!;
                          }
                          context.push(
                            Uri(
                              path: '/chat/${profile.userId}',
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
                        userId: profile.userId,
                        username: profile.displayName,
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

  Widget _buildAvatar(String? avatarUrl) {
    final safeUrl = SafeUrl.sanitizeNetworkUrl(avatarUrl);
    if (safeUrl != null) {
      return CircleAvatar(
        radius: 40,
        backgroundColor: const Color(0xFFE0E0E0),
        backgroundImage: CachedNetworkImageProvider(
          safeUrl,
          cacheKey: mediaCacheKey(safeUrl),
          cacheManager: AppMediaCacheManager.instance,
        ),
      );
    }
    return const CircleAvatar(
      radius: 40,
      backgroundColor: Color(0xFFE0E0E0),
      child: Icon(Iconsax.user_copy, size: 40, color: Colors.white),
    );
  }

  void _showProfileActionsSheet(BuildContext context, String userId) {
    AppModalBottomSheet.show<void>(
      context,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _BottomSheetActionRow(
              label: 'Report',
              color: const Color(0xFFDC3545),
              onTap: () {
                Navigator.of(context).pop();
                // TODO: Implement report logic
              },
            ),
            const Divider(color: Color(0xFFE9ECEF), thickness: 1, height: 32),
            _BottomSheetActionRow(
              label: 'Block',
              color: const Color(0xFFDC3545),
              onTap: () {
                Navigator.of(context).pop();
                // TODO: Implement block logic
              },
            ),
            const Divider(color: Color(0xFFE9ECEF), thickness: 1, height: 32),
            _BottomSheetActionRow(
              label: 'Share this profile',
              color: Colors.black,
              onTap: () {
                Navigator.of(context).pop();
                // TODO: Implement share logic
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _BottomSheetActionRow extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _BottomSheetActionRow({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: AppTypography.bodyFontFamily,
            fontSize: 16,
            color: color,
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
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            if (showStar) ...[
              const SizedBox(width: 4),
              const Icon(Iconsax.star_copy, size: 14, color: Color(0xFFFFC107)),
            ],
          ],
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
