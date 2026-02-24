import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import 'package:vihi_api/user/v1/user.pb.dart';

import '../../../../app.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../onboarding/data/repositories/onboarding_repository.dart';
import '../providers/current_user_profile_provider.dart';
import '../providers/followers_following_provider.dart';

enum FollowersTab { followers, following }

class FollowersFollowingScreen extends ConsumerWidget {
  const FollowersFollowingScreen({
    super.key,
    required this.username,
    this.initialTab = FollowersTab.followers,
  });

  final String username;
  final FollowersTab initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncUser = ref.watch(currentUserProfileProvider);
    final userId = asyncUser.when(
      data: (u) => u?.id ?? '',
      loading: () => '',
      error: (_, __) => '',
    );

    return DefaultTabController(
      length: 2,
      initialIndex: initialTab == FollowersTab.followers ? 0 : 1,
      child: Scaffold(
        backgroundColor: AppColors.backgroundSecondary,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(
              Iconsax.arrow_left_copy,
              color: AppColors.iconPrimary,
            ),
            onPressed: () => context.pop(),
          ),
          centerTitle: true,
          title: Text(
            username,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontFamily: 'Nunito Sans',
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePaddingHorizontal,
                  vertical: AppSpacing.sm,
                ),
                child: const _SearchBar(),
              ),
              const _FollowersTabBar(),
              const Divider(
                height: 1,
                color: AppColors.divider,
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _FollowersList(userId: userId, mode: FollowersTab.followers),
                    _FollowersList(userId: userId, mode: FollowersTab.following),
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

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: const Color(0xFFF1F3F5),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Icon(
            Iconsax.search_normal_copy,
            size: 18,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.l10n.search,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontFamily: 'Nunito Sans',
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FollowersTabBar extends StatelessWidget {
  const _FollowersTabBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: TabBar(
        labelColor: AppColors.primary,
        unselectedLabelColor: const Color(0xFF494D4F),
        labelStyle: const TextStyle(
          fontFamily: 'Nunito Sans',
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'Nunito Sans',
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        tabs: [
          Tab(text: 'Followers'),
          Tab(text: context.l10n.following),
        ],
      ),
    );
  }
}

class _FollowerItem {
  const _FollowerItem({
    required this.userId,
    required this.username,
    required this.name,
    required this.status,
  });

  final String userId;
  final String username;
  final String name;
  final _FollowStatus status;

  _FollowerItem copyWith({_FollowStatus? status}) => _FollowerItem(
        userId: userId,
        username: username,
        name: name,
        status: status ?? this.status,
      );
}

enum _FollowStatus { followBack, message, requested }

class _FollowersList extends ConsumerStatefulWidget {
  const _FollowersList({required this.userId, required this.mode});

  final String userId;
  final FollowersTab mode;

  @override
  ConsumerState<_FollowersList> createState() => _FollowersListState();
}

class _FollowersListState extends ConsumerState<_FollowersList> {
  final Set<String> _loadingIds = <String>{};
  /// IDs we followed in this session so we show Message without waiting for refetch.
  final Set<String> _justFollowedIds = <String>{};

  /// Builds one row. Message if: we're on Following tab, or we already follow them, or we just followed them.
  static _FollowerItem _userToItem(
    PublicUser u,
    FollowersTab mode,
    Set<String> followingIds,
    Set<String> justFollowedIds,
  ) {
    final id = u.id;
    final usernameStr = u.username.isEmpty ? id : u.username;
    final handle = usernameStr.startsWith('@') ? usernameStr : '@$usernameStr';
    final name = [u.firstName, u.lastName].where((s) => s.isNotEmpty).join(' ').trim();
    final displayName = name.isEmpty ? usernameStr : name;
    final alreadyFollow = mode == FollowersTab.following ||
        followingIds.contains(id) ||
        justFollowedIds.contains(id);
    final status = alreadyFollow ? _FollowStatus.message : _FollowStatus.followBack;
    return _FollowerItem(
      userId: id,
      username: handle,
      name: displayName,
      status: status,
    );
  }

  Future<void> _handleAction(BuildContext context, _FollowerItem item) async {
    // If already Message / Requested, go to chat
    if (item.status != _FollowStatus.followBack) {
      context.push(
        AppRoutes.chat,
        extra: {
          'otherUserId': item.userId,
          'userName': item.name,
        },
      );
      return;
    }

    // Follow back -> call API, then update state and refresh data
    setState(() => _loadingIds.add(item.userId));
    final repo = ref.read(onboardingRepositoryProvider);
    final result = await repo.followUser(item.userId);
    if (!mounted) return;
    setState(() => _loadingIds.remove(item.userId));
    if (result.isSuccess && mounted) {
      setState(() => _justFollowedIds.add(item.userId));
      ref.invalidate(followersProvider(widget.userId));
      ref.invalidate(followingProvider(widget.userId));
      ref.invalidate(currentUserProfileProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final asyncUsers = widget.mode == FollowersTab.followers
        ? ref.watch(followersProvider(widget.userId))
        : ref.watch(followingProvider(widget.userId));
    final asyncFollowing = ref.watch(followingProvider(widget.userId));
    final followingIds = asyncFollowing.when(
      data: (list) => list.map((u) => u.id).toSet(),
      loading: () => <String>{},
      error: (_, __) => <String>{},
    );

    return asyncUsers.when(
      data: (users) {
        final items = users
            .map((u) => _userToItem(u, widget.mode, followingIds, _justFollowedIds))
            .toList();
        if (items.isEmpty) {
          return Center(
            child: Text(
              widget.mode == FollowersTab.followers
                  ? 'No followers yet'
                  : 'Not following anyone yet',
              style: const TextStyle(
                fontFamily: 'Nunito Sans',
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
            vertical: AppSpacing.md,
          ),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) {
            final item = items[index];
            final isLoading = _loadingIds.contains(item.userId);
            return _FollowerRow(
              item: item,
              colorScheme: colorScheme,
              isLoading: isLoading,
              onPressed: () => _handleAction(context, item),
            );
          },
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      ),
      error: (err, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text(
            err.toString(),
            style: const TextStyle(
              fontFamily: 'Nunito Sans',
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _FollowerRow extends StatelessWidget {
  const _FollowerRow({
    required this.item,
    required this.colorScheme,
    required this.isLoading,
    required this.onPressed,
  });

  final _FollowerItem item;
  final ColorScheme colorScheme;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const CircleAvatar(
          radius: 24,
          backgroundColor: Color(0xFFE0E0E0),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.username,
                style: const TextStyle(
                  fontFamily: 'Nunito Sans',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.name,
                style: const TextStyle(
                  fontFamily: 'Nunito Sans',
                  fontSize: 12,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _FollowerActionChip(
          item: item,
          colorScheme: colorScheme,
          isLoading: isLoading,
          onPressed: onPressed,
        ),
        const SizedBox(width: 12),
        const Icon(
          Iconsax.close_circle_copy,
          size: 16,
          color: AppColors.iconSecondary,
        ),
      ],
    );
  }
}

class _FollowerActionChip extends StatelessWidget {
  const _FollowerActionChip({
    required this.item,
    required this.colorScheme,
    required this.isLoading,
    required this.onPressed,
  });

  final _FollowerItem item;
  final ColorScheme colorScheme;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = switch (item.status) {
      _FollowStatus.followBack => 'Follow back',
      _FollowStatus.message => 'Message',
      _FollowStatus.requested => 'Requested',
    };

    final bool filled = item.status == _FollowStatus.followBack;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: isLoading ? null : onPressed,
        child: Container(
          decoration: BoxDecoration(
            color: filled ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.primary,
              width: filled ? 0 : 0.75,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: isLoading
              ? SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      filled ? Colors.white : AppColors.primary,
                    ),
                  ),
                )
              : Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Nunito Sans',
                    fontSize: 14,
                    color: filled ? Colors.white : AppColors.primary,
                  ),
                ),
        ),
      ),
    );
  }
}

