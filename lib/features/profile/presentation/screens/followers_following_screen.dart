import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../../../app.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../chat/domain/presence_state.dart';
import '../../../chat/presentation/providers/presence_store.dart';
import '../../../presence/presentation/providers/global_presence_providers.dart';
import '../../../presence/presentation/widgets/presence_status_text.dart';
import '../../data/repositories/profile_repository.dart';
import '../providers/current_user_profile_provider.dart';
import '../providers/followers_following_provider.dart';
import '../providers/viewer_profile_provider.dart';
import '../widgets/remove_follower_bottom_sheet.dart';

export '../providers/followers_following_provider.dart' show FollowersTab;

class FollowersFollowingScreen extends ConsumerWidget {
  const FollowersFollowingScreen({
    super.key,
    required this.username,
    this.userId,
    this.initialTab = FollowersTab.followers,
  });

  /// Name shown in the app bar (can be @handle or display name).
  final String username;

  /// Whose followers/following to show. When null, falls back to current user.
  final String? userId;

  final FollowersTab initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider).value;
    final currentUserId = authState?.status == AuthStatus.authenticated
        ? authState?.user?.id.trim() ?? ''
        : '';
    final listUserId = userId ?? currentUserId;

    final theme = Theme.of(context);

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
              Iconsax.arrow_left_2_copy,
              color: AppColors.iconPrimary,
            ),
            onPressed: () => context.pop(),
          ),
          centerTitle: true,
          title: Text(
            username,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              const _FollowersTabBar(),
              const Divider(height: 1, color: AppColors.divider),
              Expanded(
                child: TabBarView(
                  children: [
                    _FollowersList(
                      listUserId: listUserId,
                      currentUserId: currentUserId,
                      mode: FollowersTab.followers,
                    ),
                    _FollowersList(
                      listUserId: listUserId,
                      currentUserId: currentUserId,
                      mode: FollowersTab.following,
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

class _FollowersTabBar extends StatelessWidget {
  const _FollowersTabBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: TabBar(
        labelColor: AppColors.primary,
        unselectedLabelColor: const Color(0xFF494D4F),
        labelStyle: TextStyle(
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        tabs: [
          Tab(text: context.l10n.profileFollowers),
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
    this.avatarUrl,
  });

  final String userId;
  final String username;
  final String name;
  final _FollowStatus status;
  final String? avatarUrl;

  _FollowerItem copyWith({_FollowStatus? status}) => _FollowerItem(
    userId: userId,
    username: username,
    name: name,
    status: status ?? this.status,
    avatarUrl: avatarUrl,
  );
}

enum _FollowStatus { follow, followBack, message, requested }

class _FollowersList extends ConsumerStatefulWidget {
  const _FollowersList({
    required this.listUserId,
    required this.currentUserId,
    required this.mode,
  });

  /// Whose followers/following we are showing.
  final String listUserId;

  /// The logged-in user's ID, used to compute follow / message state.
  final String currentUserId;
  final FollowersTab mode;

  @override
  ConsumerState<_FollowersList> createState() => _FollowersListState();
}

class _FollowersListState extends ConsumerState<_FollowersList> {
  final Set<String> _loadingIds = <String>{};
  List<String> _pendingPresenceUserIds = const <String>[];
  bool _presenceSyncScheduled = false;
  bool _presenceCallbacksEnabled = true;
  PresenceViewportDemandNotifier? _presenceViewportDemandNotifier;

  /// IDs we followed in this session so we show Message without waiting for refetch.
  final Set<String> _justFollowedIds = <String>{};

  String get _presenceScopeId =>
      'followers:${widget.listUserId}:${widget.mode.name}';

  FollowersFollowingListQuery get _currentListQuery =>
      FollowersFollowingListQuery(
        listUserId: widget.listUserId,
        mode: widget.mode,
      );

  @override
  void activate() {
    super.activate();
    _presenceCallbacksEnabled = true;
  }

  @override
  void deactivate() {
    _presenceCallbacksEnabled = false;
    super.deactivate();
  }

  @override
  void dispose() {
    _presenceCallbacksEnabled = false;
    _presenceViewportDemandNotifier = null;
    _pendingPresenceUserIds = const <String>[];
    super.dispose();
  }

  /// Builds one row. Three labels: Message (I follow them), Follow back (they follow me, I don't), Follow (not my follower).
  static _FollowerItem _userToItem(
    PublicUser u,
    Set<String> justFollowedIds, {
    required bool isOwnFollowersList,
  }) {
    final id = u.id;
    final usernameStr = u.username.isEmpty ? id : u.username;
    final handle = usernameStr.startsWith('@') ? usernameStr : '@$usernameStr';
    final name = [
      u.firstName,
      u.lastName,
    ].where((s) => s.isNotEmpty).join(' ').trim();
    final displayName = name.isEmpty ? usernameStr : name;
    final iFollowThem = u.isFollowing || justFollowedIds.contains(id);
    final status = iFollowThem
        ? _FollowStatus.message
        : (isOwnFollowersList
              ? _FollowStatus.followBack
              : _FollowStatus.follow);
    return _FollowerItem(
      userId: id,
      username: handle,
      name: displayName,
      status: status,
      avatarUrl: u.avatarUrl.isNotEmpty ? u.avatarUrl : null,
    );
  }

  Future<void> _handleAction(BuildContext context, _FollowerItem item) async {
    // If Message or Requested, go to chat
    if (item.status == _FollowStatus.message ||
        item.status == _FollowStatus.requested) {
      context.push(
        AppRoutes.chat,
        extra: {'otherUserId': item.userId, 'userName': item.name},
      );
      return;
    }

    // Follow or Follow back -> call follow API, then update state and refresh data
    setState(() => _loadingIds.add(item.userId));
    final repo = ref.read(profileRepositoryProvider);
    final result = await repo.followUser(item.userId);
    if (!mounted) return;
    setState(() => _loadingIds.remove(item.userId));
    if (result.isSuccess && mounted) {
      setState(() => _justFollowedIds.add(item.userId));
      // Refresh the viewed user's lists and the current user's following set.
      final cache = ref.read(sqliteApiCacheServiceProvider);
      await cache.invalidate(
        namespace: ApiCachePolicies.viewerProfile.namespace,
        userScope: '${widget.currentUserId}::${item.userId}',
      );
      await cache.invalidate(
        namespace: ApiCachePolicies.currentUserProfile.namespace,
        userScope: widget.currentUserId,
      );
      await invalidateFollowersFollowingListCaches(
        cache: cache,
        currentViewerId: widget.currentUserId,
      );
      ref.invalidate(followersProvider(widget.listUserId));
      ref.invalidate(followingProvider(widget.currentUserId));
      // Also refresh the profile screen button/counts for the user being followed.
      ref.invalidate(viewerProfileProvider(item.userId));
      ref.invalidate(currentUserProfileProvider);
      await ref
          .read(
            followersFollowingListControllerProvider(
              _currentListQuery,
            ).notifier,
          )
          .refresh();
    }
  }

  void _handleRemove(BuildContext context, _FollowerItem item) {
    final isFollowing = widget.mode == FollowersTab.following;
    RemoveFollowerBottomSheet.show(
      context,
      username: item.username,
      displayName: item.name,
      avatarUrl: item.avatarUrl,
      isFollowing: isFollowing,
      onRemove: () async {
        final repo = ref.read(profileRepositoryProvider);
        final result = await repo.unfollowUser(item.userId);
        if (!mounted) return;
        if (result.isSuccess) {
          // Refresh the lists
          final cache = ref.read(sqliteApiCacheServiceProvider);
          await cache.invalidate(
            namespace: ApiCachePolicies.viewerProfile.namespace,
            userScope: '${widget.currentUserId}::${item.userId}',
          );
          await cache.invalidate(
            namespace: ApiCachePolicies.currentUserProfile.namespace,
            userScope: widget.currentUserId,
          );
          await invalidateFollowersFollowingListCaches(
            cache: cache,
            currentViewerId: widget.currentUserId,
          );
          ref.invalidate(followersProvider(widget.listUserId));
          ref.invalidate(followingProvider(widget.listUserId));
          ref.invalidate(followingProvider(widget.currentUserId));
          // Also refresh the profile screen button/counts for the user being unfollowed.
          ref.invalidate(viewerProfileProvider(item.userId));
          ref.invalidate(currentUserProfileProvider);
          await ref
              .read(
                followersFollowingListControllerProvider(
                  _currentListQuery,
                ).notifier,
              )
              .refresh();
        }
      },
    );
  }

  void _schedulePresenceDemandSync(List<String> orderedUserIds) {
    if (!_presenceCallbacksEnabled) return;
    if (listEquals(_pendingPresenceUserIds, orderedUserIds)) return;
    _pendingPresenceUserIds = List<String>.unmodifiable(orderedUserIds);
    if (_presenceSyncScheduled) return;
    _presenceSyncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _presenceSyncScheduled = false;
      if (!mounted || !_presenceCallbacksEnabled) return;
      _presenceViewportDemandNotifier?.setOrderedUserIds(
        _pendingPresenceUserIds,
      );
    });
  }

  void _capturePresenceViewportDemandNotifier() {
    _presenceViewportDemandNotifier = ref.read(
      presenceViewportDemandProvider(_presenceScopeId).notifier,
    );
  }

  void _setPresenceIndexVisible(int index, bool isVisible) {
    if (!_presenceCallbacksEnabled) return;
    _presenceViewportDemandNotifier?.setIndexVisible(index, isVisible);
  }

  Widget _buildStatusView(
    BuildContext context, {
    required String title,
    String? message,
    required Future<void> Function() onRefresh,
  }) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: VihiScrollableEmptyState(
        title: title,
        message: message,
        icon: Iconsax.user_search_copy,
      ),
    );
  }

  Widget _buildErrorView(
    BuildContext context, {
    required String message,
    required Future<void> Function() onRefresh,
  }) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.pagePaddingHorizontal,
          vertical: AppSpacing.lg,
        ),
        children: [
          const SizedBox(height: 180),
          Text(
            message,
            style: TextStyle(
              fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bool canRemove = widget.listUserId == widget.currentUserId;
    final listState = ref.watch(
      followersFollowingListControllerProvider(_currentListQuery),
    );
    ref.watch(presenceViewportDemandProvider(_presenceScopeId));
    _capturePresenceViewportDemandNotifier();

    Future<void> onRefresh() {
      return ref
          .read(
            followersFollowingListControllerProvider(
              _currentListQuery,
            ).notifier,
          )
          .refresh();
    }

    if (!listState.hasHydrated && listState.users.isEmpty) {
      return const _FollowersListSkeleton();
    }

    final users = listState.users;
    final myId = widget.currentUserId;
    PublicUser? me;
    final others = <PublicUser>[];
    for (final u in users) {
      if (u.id == myId) {
        me = u;
      } else {
        others.add(u);
      }
    }

    final isOwnFollowersList =
        widget.mode == FollowersTab.followers &&
        widget.listUserId == widget.currentUserId;
    final items = others
        .map(
          (u) => _userToItem(
            u,
            _justFollowedIds,
            isOwnFollowersList: isOwnFollowersList,
          ),
        )
        .toList(growable: false);
    final watchedUserIds = items
        .map((item) => item.userId.trim())
        .where((userId) => userId.isNotEmpty)
        .toList(growable: false);
    final presenceIndexByUserId = <String, int>{
      for (var i = 0; i < watchedUserIds.length; i++) watchedUserIds[i]: i,
    };
    _schedulePresenceDemandSync(watchedUserIds);

    Widget body;
    if (me == null && items.isEmpty) {
      body = listState.error != null && listState.error!.isNotEmpty
          ? _buildErrorView(
              context,
              message: listState.error!,
              onRefresh: onRefresh,
            )
          : _buildStatusView(
              context,
              title: widget.mode == FollowersTab.followers
                  ? 'No followers yet'
                  : 'Not following anyone yet',
              message: widget.mode == FollowersTab.followers
                  ? 'People who follow this account will show up here.'
                  : 'Accounts you follow will show up here.',
              onRefresh: onRefresh,
            );
    } else {
      body = RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePaddingHorizontal,
            vertical: AppSpacing.md,
          ),
          itemCount: (me != null ? 1 : 0) + items.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) {
            if (me != null && index == 0) {
              return _SelfFollowerRow(user: me);
            }
            final itemIndex = me != null ? index - 1 : index;
            final item = items[itemIndex];
            final isLoading = _loadingIds.contains(item.userId);
            final presenceIndex = presenceIndexByUserId[item.userId];
            return VisibilityDetector(
              key: ValueKey(
                'followers-presence-${widget.mode.name}-${item.userId}',
              ),
              onVisibilityChanged: (info) {
                if (presenceIndex == null) return;
                _setPresenceIndexVisible(
                  presenceIndex,
                  info.visibleFraction > 0.01,
                );
              },
              child: _FollowerRow(
                item: item,
                colorScheme: colorScheme,
                isLoading: isLoading,
                onPressed: () => _handleAction(context, item),
                onRemove: canRemove && widget.mode == FollowersTab.following
                    ? () => _handleRemove(context, item)
                    : null,
                canRemove: canRemove && widget.mode == FollowersTab.following,
              ),
            );
          },
        ),
      );
    }

    return Column(
      children: [
        if (listState.isRefreshing)
          const LinearProgressIndicator(
            minHeight: 2,
            color: AppColors.primary,
            backgroundColor: Colors.transparent,
          ),
        Expanded(child: body),
      ],
    );
  }
}

class _FollowersListSkeleton extends StatelessWidget {
  const _FollowersListSkeleton();

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonGroup(
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        itemCount: 8,
        itemBuilder: (context, index) => const VihiSkeletonUserRow(),
      ),
    );
  }
}

/// Row for the currently logged-in user when they appear in someone else's
/// followers/following list – shown at the top, without any action button.
class _SelfFollowerRow extends StatelessWidget {
  const _SelfFollowerRow({required this.user});

  final PublicUser user;

  @override
  Widget build(BuildContext context) {
    return VihiPressable(
      borderRadius: BorderRadius.circular(24),
      onTap: () {
        // Route to own profile tab (with bottom nav).
        context.go(AppRoutes.profile);
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFFE0E0E0),
            backgroundImage: () {
              final url = SafeUrl.sanitizeNetworkUrl(
                user.avatarUrl.isNotEmpty ? user.avatarUrl : null,
              );
              return url != null ? VihiImage.provider(url) : null;
            }(),
            child: () {
              final url = SafeUrl.sanitizeNetworkUrl(
                user.avatarUrl.isNotEmpty ? user.avatarUrl : null,
              );
              if (url != null) return null;
              final name = [
                user.firstName,
                user.lastName,
              ].where((s) => s.isNotEmpty).join(' ').trim();
              final initial = name.isNotEmpty
                  ? name[0].toUpperCase()
                  : (user.username.isNotEmpty
                        ? user.username[0].toUpperCase()
                        : '?');
              return Text(
                initial,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              );
            }(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.username.isNotEmpty ? '@${user.username}' : '@me',
                  style: TextStyle(
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                        user.firstName,
                        user.lastName,
                      ].where((s) => s.isNotEmpty).join(' ').trim().isEmpty
                      ? user.username
                      : [
                          user.firstName,
                          user.lastName,
                        ].where((s) => s.isNotEmpty).join(' ').trim(),
                  style: TextStyle(
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.fontFamily,
                    fontSize: 12,
                    color: Colors.black,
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

class _FollowerRow extends ConsumerWidget {
  const _FollowerRow({
    required this.item,
    required this.colorScheme,
    required this.isLoading,
    required this.onPressed,
    this.onRemove,
    required this.canRemove,
  });

  final _FollowerItem item;
  final ColorScheme colorScheme;
  final bool isLoading;
  final VoidCallback onPressed;
  final VoidCallback? onRemove;
  final bool canRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presence = ref.watch(presenceForUserProvider(item.userId));

    return VihiPressable(
      borderRadius: BorderRadius.circular(24),
      onTap: () {
        // Open that user's profile; redirect logic will send to own tab if it's you.
        context.push(AppRoutes.viewProfileWithUser(item.userId));
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFFE0E0E0),
            backgroundImage: () {
              final url = SafeUrl.sanitizeNetworkUrl(item.avatarUrl);
              return url != null ? VihiImage.provider(url) : null;
            }(),
            child: () {
              final url = SafeUrl.sanitizeNetworkUrl(item.avatarUrl);
              if (url != null) return null;
              return Text(
                item.name.isNotEmpty ? item.name[0].toUpperCase() : '?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              );
            }(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.username,
                  style: TextStyle(
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.name,
                  style: TextStyle(
                    fontFamily: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.fontFamily,
                    fontSize: 12,
                    color: Colors.black,
                  ),
                ),
                if (PresenceStatusText.isVisible(presence)) ...[
                  const SizedBox(height: 2),
                  PresenceStatusText(
                    presence: presence,
                    showDot: true,
                    style: TextStyle(
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.fontFamily,
                      fontSize: 11,
                      color: presence is PresenceOnline
                          ? AppColors.success
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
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
          if (canRemove && onRemove != null) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onRemove,
              child: const Icon(
                Iconsax.close_circle_copy,
                size: 18,
                color: AppColors.iconSecondary,
              ),
            ),
          ],
        ],
      ),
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

  /// Fixed size so Follow back and Message buttons stay the same size.
  static const double _chipWidth = 112;
  static const double _chipHeight = 36;

  @override
  Widget build(BuildContext context) {
    final label = switch (item.status) {
      _FollowStatus.follow => context.l10n.follow,
      _FollowStatus.followBack => context.l10n.followBack,
      _FollowStatus.message => context.l10n.messageAction,
      _FollowStatus.requested => context.l10n.requested,
    };

    final bool filled =
        item.status == _FollowStatus.follow ||
        item.status == _FollowStatus.followBack;

    return VihiPressable(
      decoration: BoxDecoration(
        color: filled ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary, width: filled ? 0 : 0.75),
      ),
      borderRadius: BorderRadius.circular(20),
      onTap: isLoading ? null : onPressed,
      child: SizedBox(
        width: _chipWidth,
        height: _chipHeight,
        child: Center(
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
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.fontFamily,
                        fontSize: 14,
                        color: filled ? Colors.white : AppColors.primary,
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
