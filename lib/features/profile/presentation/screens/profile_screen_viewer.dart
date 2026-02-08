import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/dialogs/app_modal_bottom_sheet.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../domain/entities/viewer_profile_data.dart';
import '../../../onboarding/data/repositories/onboarding_repository.dart';
import '../providers/viewer_profile_provider.dart';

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
  int _currentReviewIndex = 0;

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

  Future<void> _toggleFollow(BuildContext context, String userId) async {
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
      AppSnackbar.show(context, message: result.error ?? 'Something went wrong');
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
        const Expanded(
          child: Center(
            child: Text('User not found'),
          ),
        ),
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
        // Top app bar row (back, title, menu)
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
        // Profile header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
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
                        ),
                        const SizedBox(height: 4),
                        Text(
                          profile.bio ?? '',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Stats row with vertical dividers (match own profile)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ProfileStat(
                      value: profile.postsCount,
                      label: 'Posts',
                    ),
                    const _VerticalDividerStat(),
                    _ProfileStat(
                      value: profile.followersCount,
                      label: 'Followers',
                    ),
                    const _VerticalDividerStat(),
                    _ProfileStat(
                      value: profile.rating,
                      label: 'Ratings',
                      showStar: true,
                    ),
                    const _VerticalDividerStat(),
                    _ProfileStat(
                      value: profile.jobsDone,
                      label: 'Jobs Done',
                    ),
                  ],
                ),
              ),
                  const SizedBox(height: 20),
                  // Follow / Message buttons (match sizing/colors of own profile)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 172,
                        height: 34,
                        child: OutlinedButton(
                          onPressed: _followLoading
                              ? null
                              : () => _toggleFollow(context, profile.userId),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFE9ECEF),
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: EdgeInsets.zero,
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
                                  children: [
                                    Icon(
                                      _isFollowing
                                          ? Iconsax.check_copy
                                          : Iconsax.user_add_copy,
                                      size: 18,
                                      color: Colors.black,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _isFollowing
                                          ? context.l10n.following
                                          : context.l10n.follow,
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 172,
                        height: 34,
                        child: OutlinedButton(
                          onPressed: () {
                            context.push(AppRoutes.chatWithUser(profile.userId));
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFE9ECEF),
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Iconsax.message_copy,
                                  size: 18, color: Colors.black),
                              const SizedBox(width: 6),
                              Text(
                                context.l10n.messages,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Review cards horizontal list
                  SizedBox(
                    height: 120,
                    child: PageView.builder(
                      controller: PageController(viewportFraction: 0.85),
                      itemCount: _reviews.length,
                      onPageChanged: (index) {
                        setState(() {
                          _currentReviewIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        final review = _reviews[index];
                        return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: _ReviewCard(
                            name: review.name,
                            date: review.date,
                            text: review.text,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // Indicator dots between review cards and Videos/Jobs Done section
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _reviews.length,
                (index) => Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index == _currentReviewIndex
                        ? AppColors.primary
                        : const Color(0xFFE0E0E0),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Tabs and content (Videos / Jobs Done / Saved)
            Expanded(
              child: DefaultTabController(
                length: 3,
                child: Column(
                  children: [
                    const TabBar(
                      labelColor: Colors.orange,
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: Colors.orange,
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
                          _PostsGrid(),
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
        backgroundImage: CachedNetworkImageProvider(safeUrl),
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
            const Divider(
              color: Color(0xFFE9ECEF),
              thickness: 1,
              height: 32,
            ),
            _BottomSheetActionRow(
              label: 'Block',
              color: const Color(0xFFDC3545),
              onTap: () {
                Navigator.of(context).pop();
                // TODO: Implement block logic
              },
            ),
            const Divider(
              color: Color(0xFFE9ECEF),
              thickness: 1,
              height: 32,
            ),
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
            fontFamily: 'Nunito Sans',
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
              const Icon(
                Iconsax.star_copy,
                size: 14,
                color: Color(0xFFFFC107),
              ),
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
    return Container(
      width: 1,
      height: 40,
      color: const Color(0xFFCED4DA),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final String name;
  final String date;
  final String text;

  const _ReviewCard({
    required this.name,
    required this.date,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.15),
            offset: Offset(0, 1),
            blurRadius: 3,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: Color(0xFFE0E0E0),
            child: Icon(
              Iconsax.user_copy,
              size: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 17),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            color: Color(0xFF212529),
                            fontFamily: 'Poppins',
                            fontSize: 18,
                            fontWeight: FontWeight.normal,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          date,
                          style: const TextStyle(
                            color: Color(0xFF6C757D),
                            fontFamily: 'Nunito Sans',
                            fontSize: 10,
                            fontWeight: FontWeight.normal,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 17),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        5,
                        (_) => const Icon(
                          Iconsax.star_copy,
                          size: 16,
                          color: Color(0xFFFFC107),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  text,
                  style: const TextStyle(
                    color: Color(0xFF343A40),
                    fontFamily: 'Nunito Sans',
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Review {
  final String name;
  final String date;
  final String text;

  const _Review({
    required this.name,
    required this.date,
    required this.text,
  });
}

const List<_Review> _reviews = [
  _Review(
    name: 'Saksham',
    date: '15 Dec 2025',
    text: 'Arrived on time and fixed the issue quickly. Very professional.',
  ),
  _Review(
    name: 'Ananya',
    date: '02 Jan 2026',
    text: 'Explained everything clearly and made sure everything was safe.',
  ),
  _Review(
    name: 'Mohit',
    date: '20 Jan 2026',
    text: 'Great work, neat and tidy. Highly recommended.',
  ),
];


class _PostPager extends StatelessWidget {
  final int initialIndex;
  final List<String> counts;

  const _PostPager({
    required this.initialIndex,
    required this.counts,
  });

  @override
  Widget build(BuildContext context) {
    final controller = PageController(initialPage: initialIndex);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Posts',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: PageView.builder(
        controller: controller,
        scrollDirection: Axis.vertical,
        itemCount: 9,
        itemBuilder: (context, index) {
          return Center(
            child: AspectRatio(
              aspectRatio: 9 / 16,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      color: Colors.grey[800],
                    ),
                    const Center(
                      child: Icon(
                        Iconsax.play_circle_copy,
                        size: 80,
                        color: Colors.white70,
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Iconsax.play_copy,
                              size: 16,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              counts[index % counts.length],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PostsGrid extends StatelessWidget {
  final List<String> _dummyCounts = const [
    '1.2K',
    '1.2K',
    '1.2K',
    '1.2K',
    '1.2K',
    '1.2K',
  ];

  const _PostsGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 130 / 201,
      ),
      itemCount: 9,
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => _PostPager(
                  initialIndex: index,
                  counts: _dummyCounts,
                ),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  color: Colors.grey[300],
                ),
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Iconsax.play_circle_copy,
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _dummyCounts[index % _dummyCounts.length],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
