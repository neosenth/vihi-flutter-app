import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notification;

import '../../../../app.dart';
import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/router/chat_route_args.dart';
import '../../../../core/router/shell_branch_index_scope.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/util/compact_time_formatter.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../core/util/user_display_name.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/permission/subtle_permission_banner.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../../shared/widgets/vihi_avatar.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../providers/notification_permission_provider.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../../profile/presentation/providers/current_user_profile_provider.dart';
import '../../../profile/presentation/providers/followers_following_provider.dart';
import '../../../profile/presentation/providers/viewer_profile_provider.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen>
    with WidgetsBindingObserver {
  static const int _notificationsShellBranchIndex = 2;
  late final ScrollController _scrollController;
  final Set<String> _followActionInFlight = <String>{};
  bool _markSeenQueued = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(notificationPermissionStatusProvider);
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 200;
    if (_scrollController.position.pixels >= threshold) {
      ref.read(notificationsNotifierProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationsNotifierProvider);
    final notifier = ref.read(notificationsNotifierProvider.notifier);
    final notificationStatus = ref.watch(notificationPermissionStatusProvider);
    final shouldMarkSeen = _isNotificationsSurfaceVisible(context);

    if (shouldMarkSeen &&
        !_markSeenQueued &&
        !state.isLoading &&
        state.unreadCount > 0) {
      _markSeenQueued = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _markSeenQueued = false;
        if (!mounted) return;
        if (!_isNotificationsSurfaceVisible(context)) return;
        ref.read(notificationsNotifierProvider.notifier).markSeenOnView();
      });
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(context.l10n.notificationsTitle),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.backgroundSecondary,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChipButton(
                    label: context.l10n.alertsFilterAll,
                    selected: state.filter == NotificationsFilter.all,
                    onTap: () => notifier.setFilter(NotificationsFilter.all),
                  ),
                  const SizedBox(width: 10),
                  _FilterChipButton(
                    label: context.l10n.alertsFilterLikes,
                    selected: state.filter == NotificationsFilter.likes,
                    onTap: () => notifier.setFilter(NotificationsFilter.likes),
                  ),
                  const SizedBox(width: 10),
                  _FilterChipButton(
                    label: context.l10n.alertsFilterComments,
                    selected: state.filter == NotificationsFilter.comments,
                    onTap: () =>
                        notifier.setFilter(NotificationsFilter.comments),
                  ),
                ],
              ),
            ),
          ),
          if (notificationStatus.value case final status?
              when !status.hasAccess)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: _NotificationPermissionBanner(
                status: status,
                onTap: () => unawaited(_handleNotificationPermissionTap()),
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: notifier.refresh,
              child: _buildBody(context, state),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleNotificationPermissionTap() async {
    final status = await ref.read(notificationPermissionStatusProvider.future);
    if (!mounted || status.hasAccess) return;

    await ref
        .read(notificationPermissionRequesterProvider)
        .call(
          context,
          deniedRationale: PermissionService.defaultDeniedRationale(
            context,
            AppPermissionKind.notification,
          ),
        );
    ref.invalidate(notificationPermissionStatusProvider);
  }

  Widget _buildBody(BuildContext context, NotificationsState state) {
    if (state.isLoading && state.alerts.isEmpty) {
      return VihiSkeletonGroup(
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          itemCount: 4,
          itemBuilder: (context, index) {
            return const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: _NotificationCardSkeleton(),
            );
          },
        ),
      );
    }

    if (state.alerts.isEmpty) {
      return VihiScrollableEmptyState(
        title: context.l10n.noNotifications,
        message: context.l10n.noNotificationsDescription,
        icon: Iconsax.notification_copy,
      );
    }

    final entries = _buildListEntries(context, state.alerts);
    final extraSpinner = state.isLoadingMore ? 1 : 0;

    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: entries.length + extraSpinner,
      itemBuilder: (context, index) {
        if (index >= entries.length) {
          return const Padding(
            padding: EdgeInsets.only(top: 4, bottom: 12),
            child: VihiSkeletonGroup(child: _NotificationCardSkeleton()),
          );
        }

        final entry = entries[index];
        if (entry.isHeader) {
          return Padding(
            padding: EdgeInsets.only(top: index == 0 ? 0 : 12, bottom: 12),
            child: Text(
              entry.heading!,
              style: context.appTypography.bodyMedium.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: AppColors.textPrimary,
              ),
            ),
          );
        }

        final item = entry.item!;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildActivityCard(context, state, item),
        );
      },
    );
  }

  List<_NotificationListEntry> _buildListEntries(
    BuildContext context,
    List<notification.NotificationThread> alerts,
  ) {
    final entries = <_NotificationListEntry>[];
    String? lastHeading;
    for (final item in alerts) {
      final heading = _headingForTimestamp(context, _activityTimestamp(item));
      if (heading != lastHeading) {
        entries.add(_NotificationListEntry.header(heading));
        lastHeading = heading;
      }
      entries.add(_NotificationListEntry.item(item));
    }
    return entries;
  }

  Widget _buildActivityCard(
    BuildContext context,
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final isGroupedFollow = _isGroupedFollow(item);
    final primaryActorId = _primaryActorId(item);
    final actorView = primaryActorId.isEmpty
        ? null
        : ref
              .read(notificationsNotifierProvider.notifier)
              .getActorView(primaryActorId);
    final isSingleFollow =
        item.kind ==
            notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED &&
        !isGroupedFollow;
    final isFollowing = isSingleFollow ? actorView?.isFollowing : null;
    final followActionBusy = _followActionInFlight.contains(item.id);
    final message = _activityMessage(context, state, item);
    final canOpenActorProfile = primaryActorId.isNotEmpty && !_isSystem(item);

    return VihiPressable(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _handleAlertTap(item),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: _cardDecoration(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
            final shouldStackFollowAction =
                isSingleFollow &&
                primaryActorId.isNotEmpty &&
                (constraints.maxWidth < 280 || textScale > 1.25);

            final Widget? trailing;
            if (isSingleFollow && primaryActorId.isNotEmpty) {
              trailing = _buildFollowActionButton(
                context,
                item: item,
                isFollowing: isFollowing,
                followActionBusy: followActionBusy,
              );
            } else if (isGroupedFollow) {
              trailing = null;
            } else if (_shouldShowActivityThumbnail(item)) {
              trailing = _thumbnail(
                state,
                item,
                compact: true,
              );
            } else {
              trailing = null;
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (canOpenActorProfile)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _openPrimaryActorProfile(item),
                        child: _leadingVisual(state, item, radius: 27),
                      )
                    else
                      _leadingVisual(state, item, radius: 27),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text.rich(
                            message.primary,
                            style: context.appTypography.bodyMedium.copyWith(
                              fontSize: 14,
                              height: 1.25,
                              color: AppColors.textPrimary,
                            ),
                            softWrap: true,
                          ),
                          if (message.secondary != null) ...[
                            const SizedBox(height: 3),
                            Text.rich(
                              message.secondary!,
                              style: context.appTypography.bodySmall.copyWith(
                                fontSize: 14,
                                height: 1.25,
                                color: AppColors.textSecondary,
                              ),
                              softWrap: true,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (!shouldStackFollowAction && trailing != null) ...[
                      const SizedBox(width: 10),
                      trailing,
                    ],
                  ],
                ),
                if (shouldStackFollowAction) ...[
                  const SizedBox(height: 12),
                  _buildFollowActionButton(
                    context,
                    item: item,
                    isFollowing: isFollowing,
                    followActionBusy: followActionBusy,
                    alignment: Alignment.centerLeft,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildFollowActionButton(
    BuildContext context, {
    required notification.NotificationThread item,
    required bool? isFollowing,
    required bool followActionBusy,
    AlignmentGeometry alignment = Alignment.centerRight,
  }) {
    if (isFollowing == null) {
      return Align(
        alignment: alignment,
        child: const _FollowActionButtonSkeleton(),
      );
    }

    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 148),
        child: SizedBox(
          height: 36,
          child: FilledButton(
            style: _compactFilledButtonStyle(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            onPressed: followActionBusy
                ? null
                : () => _handleFollowAction(item, isFollowing: isFollowing),
            child: followActionBusy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    isFollowing
                        ? context.l10n.alertActionMessage
                        : context.l10n.alertActionFollowBack,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.appTypography.buttonMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 12,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  ButtonStyle _compactFilledButtonStyle({
    required Color backgroundColor,
    required Color foregroundColor,
    required double height,
    required EdgeInsetsGeometry padding,
  }) {
    return FilledButton.styleFrom(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      minimumSize: Size(0, height),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      padding: padding,
      elevation: 0,
    );
  }

  Future<void> _handleAlertTap(notification.NotificationThread item) async {
    await ref.read(notificationsNotifierProvider.notifier).markAsRead(item.id);
    if (!mounted) return;

    if (_isGroupedFollow(item)) {
      context.push(
        AppRoutes.followersFollowing,
        extra: {'initialTab': 'followers'},
      );
      return;
    }

    if (_opensIdentityVerification(item)) {
      context.push(AppRoutes.identityVerification);
      return;
    }

    if (!item.hasNavigationTarget()) {
      return;
    }

    final target = item.navigationTarget;
    switch (target.routeType) {
      case notification.AlertRouteTargetType.ALERT_ROUTE_TARGET_TYPE_PROFILE:
        if (target.userId.trim().isNotEmpty) {
          context.push(AppRoutes.viewProfileWithUser(target.userId.trim()));
        }
        return;
      case notification.AlertRouteTargetType.ALERT_ROUTE_TARGET_TYPE_VIDEO:
        if (target.contentId.trim().isNotEmpty) {
          context.push(
            AppRoutes.chatSharedVideoFeedWith(target.contentId.trim()),
          );
        }
        return;
      case notification.AlertRouteTargetType.ALERT_ROUTE_TARGET_TYPE_CHAT:
        await _openChat(
          conversationId: target.conversationId.trim(),
          otherUserId: target.userId.trim(),
          item: item,
        );
        return;
      case notification
          .AlertRouteTargetType
          .ALERT_ROUTE_TARGET_TYPE_QUOTE_DETAIL:
        // Quote detail screens were removed with the gig→booking migration.
        return;
      case notification
          .AlertRouteTargetType
          .ALERT_ROUTE_TARGET_TYPE_PAYMENT_DETAIL:
        // No dedicated payment screen exists yet. Route to the booking
        // context the payment belongs to: the conversation it surfaced in,
        // then the payer/payee profile, so the alert is never a dead tap.
        // (target.paymentId is carried for the future PaymentDetail screen.)
        if (target.conversationId.trim().isNotEmpty ||
            target.userId.trim().isNotEmpty) {
          await _openChat(
            conversationId: target.conversationId.trim(),
            otherUserId: target.userId.trim(),
            item: item,
          );
          return;
        }
        if (target.userId.trim().isNotEmpty) {
          context.push(AppRoutes.viewProfileWithUser(target.userId.trim()));
        }
        return;
      case notification
          .AlertRouteTargetType
          .ALERT_ROUTE_TARGET_TYPE_UNSPECIFIED:
        return;
    }
  }

  bool _opensIdentityVerification(notification.NotificationThread item) {
    return item.kind ==
            notification.NotificationKind.NOTIFICATION_KIND_SYSTEM &&
        item.presentation.messageKey == 'identity_verification';
  }

  Future<void> _openPrimaryActorProfile(
    notification.NotificationThread item,
  ) async {
    final actorId = _primaryActorId(item);
    if (actorId.isEmpty || !mounted) return;
    context.push(AppRoutes.viewProfileWithUser(actorId));
  }

  Future<void> _handleFollowAction(
    notification.NotificationThread item, {
    required bool isFollowing,
  }) async {
    final actorId = _primaryActorId(item);
    if (actorId.isEmpty) return;
    if (isFollowing) {
      await _openChat(conversationId: '', otherUserId: actorId, item: item);
      return;
    }

    setState(() => _followActionInFlight.add(item.id));
    final repo = ref.read(profileRepositoryProvider);
    final result = await repo.followUser(actorId);
    if (!mounted) return;
    setState(() => _followActionInFlight.remove(item.id));

    if (!result.isSuccess) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.error ?? 'Follow failed')));
      return;
    }

    ref
        .read(notificationsNotifierProvider.notifier)
        .updateActorFollowState(actorId, isFollowing: true);

    final currentUserId = ref.read(authStateProvider).value?.user?.id ?? '';
    if (currentUserId.isNotEmpty) {
      final cache = ref.read(sqliteApiCacheServiceProvider);
      await cache.invalidate(
        namespace: ApiCachePolicies.viewerProfile.namespace,
        userScope: '$currentUserId::$actorId',
      );
      await cache.invalidate(
        namespace: ApiCachePolicies.currentUserProfile.namespace,
        userScope: currentUserId,
      );
      await invalidateFollowersFollowingListCaches(
        cache: cache,
        currentViewerId: currentUserId,
      );
      ref.invalidate(followingProvider(currentUserId));
    }
    ref.invalidate(currentUserProfileProvider);
    ref.invalidate(viewerProfileProvider(actorId));
    ref.invalidate(followersProvider(actorId));
    await ref
        .read(notificationsNotifierProvider.notifier)
        .refreshActorHydration([actorId]);
  }

  Future<void> _openChat({
    required String conversationId,
    required String otherUserId,
    required notification.NotificationThread item,
  }) async {
    final sanitizedConversationId = conversationId.trim();
    final sanitizedOtherUserId = otherUserId.trim();
    if (!mounted ||
        (sanitizedConversationId.isEmpty && sanitizedOtherUserId.isEmpty)) {
      return;
    }
    final actor = _primaryActor(ref.read(notificationsNotifierProvider), item);
    context.push(
      AppRoutes.chat,
      extra: ChatRouteArgs(
        conversationId: sanitizedConversationId.isEmpty
            ? null
            : sanitizedConversationId,
        otherUserId: sanitizedOtherUserId.isEmpty ? null : sanitizedOtherUserId,
        hintDisplayName: actor?.titleName,
        hintAvatarUrl: actor?.avatarUrl.isNotEmpty == true
            ? actor!.avatarUrl
            : null,
      ),
    );
  }

  Widget _leadingVisual(
    NotificationsState state,
    notification.NotificationThread item, {
    required double radius,
    bool forceSingle = false,
  }) {
    if (_isSystem(item)) {
      return _systemAvatar(item, radius: radius);
    }
    return _leadingAvatar(
      state,
      item,
      radius: radius,
      forceSingle: forceSingle,
    );
  }

  Widget _leadingAvatar(
    NotificationsState state,
    notification.NotificationThread item, {
    required double radius,
    bool forceSingle = false,
  }) {
    final actors = _previewActors(state, item);
    if (forceSingle || actors.length <= 1) {
      return _actorAvatar(actors.isEmpty ? null : actors.first, radius: radius);
    }

    final visibleActors = actors.take(3).toList(growable: false);
    final size = radius * 2;
    return SizedBox(
      width: size + 16,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var index = visibleActors.length - 1; index >= 0; index--)
            Positioned(
              left: index * 16,
              child: _stackedAvatar(
                visibleActors[index],
                radius: radius * 0.72,
              ),
            ),
        ],
      ),
    );
  }

  Widget _systemAvatar(
    notification.NotificationThread item, {
    required double radius,
  }) {
    final isIdentityVerification = _opensIdentityVerification(item);
    final color = isIdentityVerification
        ? AppColors.success
        : AppColors.primary;
    return CircleAvatar(
      key: ValueKey<String>('notification-system-leading:${item.id}'),
      radius: radius,
      backgroundColor: color.withValues(alpha: 0.12),
      child: Icon(
        isIdentityVerification
            ? Icons.verified_user_outlined
            : Icons.notifications_none_rounded,
        color: color,
        size: radius * 1.05,
      ),
    );
  }

  Widget _stackedAvatar(_ResolvedActor? actor, {required double radius}) {
    return CircleAvatar(
      radius: radius + 1.5,
      backgroundColor: Colors.white,
      child: _actorAvatar(actor, radius: radius),
    );
  }

  Widget _actorAvatar(_ResolvedActor? actor, {required double radius}) {
    final shouldShowSkeleton =
        actor != null &&
        actor.userId.isNotEmpty &&
        actor.avatarUrl.trim().isEmpty &&
        actor.name.trim().isEmpty &&
        actor.titleName.trim().isEmpty;
    if (shouldShowSkeleton) {
      return _circleSkeleton(radius: radius);
    }
    final sanitized = SafeUrl.sanitizeNetworkUrl(actor?.avatarUrl ?? '');
    final resolved = sanitized == null ? null : _resolveMediaUrl(sanitized);
    return VihiAvatar(
      radius: radius,
      url: resolved,
      backgroundColor: AppColors.border,
      fallback: Icon(Icons.person_outline, color: Colors.white, size: radius),
    );
  }

  Widget? _thumbnail(
    NotificationsState state,
    notification.NotificationThread item, {
    bool compact = false,
  }) {
    final contentThumbnailUrl = _contentThumbnailUrl(state, item);
    final rawUrl = _firstNonEmpty(
      item.hasMedia() ? item.media.thumbnailUrl : '',
      contentThumbnailUrl,
    );
    final sanitized = SafeUrl.sanitizeNetworkUrl(rawUrl);
    final resolved = sanitized == null ? null : _resolveMediaUrl(sanitized);
    final width = compact ? 60.0 : 60.0;
    final height = compact ? 60.0 : 68.0;
    final isPending = _isThumbnailPending(
      item,
      resolvedContentThumbnailUrl: contentThumbnailUrl,
    );

    if (resolved == null) {
      return isPending
          ? _thumbnailSkeleton(item.id, width: width, height: height)
          : null;
    }

    final child = ClipRRect(
      key: ValueKey<String>('notification-trailing-thumbnail:${item.id}'),
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: width,
        height: height,
        child: Image(
          key: ValueKey<String>('notification-thumbnail:$resolved'),
          image: VihiImage.provider(resolved),
          fit: BoxFit.cover,
          gaplessPlayback: true,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded || frame != null) {
              return child;
            }
            return _thumbnailSkeleton(item.id, width: width, height: height);
          },
          errorBuilder: (context, error, stackTrace) => Container(
            color: AppColors.border,
            alignment: Alignment.center,
            child: const Icon(Icons.image_not_supported_outlined),
          ),
        ),
      ),
    );

    if (!_hasThumbnailTarget(item)) {
      return child;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _handleAlertTap(item),
      child: child,
    );
  }

  String? _resolveMediaUrl(String url) => url;

  bool _hasThumbnailTarget(notification.NotificationThread item) {
    if (!item.hasNavigationTarget()) return false;
    final target = item.navigationTarget;
    return target.routeType ==
            notification.AlertRouteTargetType.ALERT_ROUTE_TARGET_TYPE_VIDEO ||
        target.routeType ==
            notification
                .AlertRouteTargetType
                .ALERT_ROUTE_TARGET_TYPE_QUOTE_DETAIL;
  }

  bool _shouldShowActivityThumbnail(notification.NotificationThread item) {
    if (_isSystem(item) ||
        item.kind ==
            notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED ||
        _isQuoteThread(item)) {
      return false;
    }
    if (item.hasNavigationTarget() &&
        item.navigationTarget.routeType ==
            notification.AlertRouteTargetType.ALERT_ROUTE_TARGET_TYPE_VIDEO) {
      return true;
    }
    return _isContentActivityKind(item.kind) &&
        item.hasMedia() &&
        item.media.thumbnailUrl.trim().isNotEmpty;
  }

  bool _isContentActivityKind(notification.NotificationKind kind) {
    switch (kind) {
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_COMMENT:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_MENTION:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_REPLY:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_MILESTONE:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_TRENDING:
      case notification.NotificationKind.NOTIFICATION_KIND_VIDEO_WORKFLOW:
        return true;
      default:
        return false;
    }
  }

  Widget _thumbnailSkeleton(
    String itemId, {
    required double width,
    required double height,
  }) {
    return VihiSkeletonGroup(
      key: ValueKey<String>('notification-trailing-thumbnail-skeleton:$itemId'),
      child: VihiSkeleton(
        width: width,
        height: height,
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  Widget _circleSkeleton({required double radius}) {
    return VihiSkeletonGroup(
      child: VihiSkeleton(
        width: radius * 2,
        height: radius * 2,
        shape: BoxShape.circle,
      ),
    );
  }

  _ActivityMessage _activityMessage(
    BuildContext context,
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final actorPhrase = _actorPhrase(context, state, item);
    final hasActorPhrase = actorPhrase.isNotEmpty;
    final timeLabel = _timeLabel(context, item);
    final snippet = item.hasPresentation()
        ? (item.presentation.hasSnippet() ? item.presentation.snippet : '')
        : '';
    final boldStyle = context.appTypography.bodyMedium.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    );
    final normalStyle = context.appTypography.bodyMedium.copyWith(
      fontSize: 14,
      color: AppColors.textPrimary,
    );
    final secondaryStyle = context.appTypography.bodySmall.copyWith(
      fontSize: 14,
      color: AppColors.textSecondary,
    );
    final timeSpan = TextSpan(
      children: [
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsets.only(left: 6, right: 6),
            child: _timeDot(),
          ),
        ),
        TextSpan(text: timeLabel, style: secondaryStyle),
      ],
    );

    switch (item.presentation.messageKey) {
      case 'identity_verification':
        final headline = item.presentation.headline.trim().isNotEmpty
            ? item.presentation.headline.trim()
            : context.l10n.identityVerificationTitle;
        return _ActivityMessage(
          primary: TextSpan(text: headline, style: boldStyle),
          secondary: snippet.isEmpty
              ? TextSpan(children: [timeSpan])
              : TextSpan(
                  children: [
                    TextSpan(text: snippet, style: secondaryStyle),
                    timeSpan,
                  ],
                ),
        );
      case 'social_like':
        if (!hasActorPhrase) {
          return _ActivityMessage(
            primary: TextSpan(
              text: context.l10n.alertGenericLikedYourVideo,
              style: normalStyle,
              children: [timeSpan],
            ),
          );
        }
        return _ActivityMessage(
          primary: TextSpan(
            children: [
              TextSpan(text: actorPhrase, style: boldStyle),
              TextSpan(
                text: ' ${context.l10n.alertTailLikedYourVideo}',
                style: normalStyle,
              ),
              timeSpan,
            ],
          ),
        );
      case 'follow_received':
        if (!hasActorPhrase) {
          return _ActivityMessage(
            primary: TextSpan(
              text: context.l10n.alertGenericStartedFollowingYou,
              style: normalStyle,
              children: [timeSpan],
            ),
          );
        }
        return _ActivityMessage(
          primary: TextSpan(
            children: [
              TextSpan(text: actorPhrase, style: boldStyle),
              TextSpan(
                text: ' ${context.l10n.alertTailStartedFollowingYou}',
                style: normalStyle,
              ),
              timeSpan,
            ],
          ),
        );
      case 'social_comment':
        if (snippet.isNotEmpty && !_isGrouped(item)) {
          return _ActivityMessage(
            primary: TextSpan(
              children: [
                if (hasActorPhrase)
                  TextSpan(text: actorPhrase, style: boldStyle)
                else
                  TextSpan(
                    text: context.l10n.alertGenericCommented,
                    style: normalStyle,
                  ),
                if (hasActorPhrase)
                  TextSpan(
                    text: ' ${context.l10n.alertTailCommented}',
                    style: normalStyle,
                  ),
              ],
            ),
            secondary: TextSpan(
              children: [
                TextSpan(text: '“$snippet”', style: secondaryStyle),
                timeSpan,
              ],
            ),
          );
        }
        return _ActivityMessage(
          primary: TextSpan(
            children: [
              if (hasActorPhrase)
                TextSpan(text: actorPhrase, style: boldStyle)
              else
                TextSpan(
                  text: context.l10n.alertGenericCommentedOnYourVideo,
                  style: normalStyle,
                ),
              if (hasActorPhrase)
                TextSpan(
                  text: ' ${context.l10n.alertTailCommentedOnYourVideo}',
                  style: normalStyle,
                ),
              timeSpan,
            ],
          ),
        );
      case 'social_reply':
        if (snippet.isNotEmpty && !_isGrouped(item)) {
          return _ActivityMessage(
            primary: TextSpan(
              children: [
                if (hasActorPhrase)
                  TextSpan(text: actorPhrase, style: boldStyle)
                else
                  TextSpan(
                    text: context.l10n.alertGenericRepliedToYourComment,
                    style: normalStyle,
                  ),
                if (hasActorPhrase)
                  TextSpan(
                    text: ' ${context.l10n.alertTailRepliedToYourComment}',
                    style: normalStyle,
                  ),
              ],
            ),
            secondary: TextSpan(
              children: [
                TextSpan(text: '“$snippet”', style: secondaryStyle),
                timeSpan,
              ],
            ),
          );
        }
        return _ActivityMessage(
          primary: TextSpan(
            children: [
              if (hasActorPhrase)
                TextSpan(text: actorPhrase, style: boldStyle)
              else
                TextSpan(
                  text: context.l10n.alertGenericRepliedToYourCommentGrouped,
                  style: normalStyle,
                ),
              if (hasActorPhrase)
                TextSpan(
                  text: ' ${context.l10n.alertTailRepliedToYourCommentGrouped}',
                  style: normalStyle,
                ),
              timeSpan,
            ],
          ),
        );
      case 'social_mention':
        if (snippet.isNotEmpty && !_isGrouped(item)) {
          return _ActivityMessage(
            primary: TextSpan(
              children: [
                if (hasActorPhrase)
                  TextSpan(text: actorPhrase, style: boldStyle)
                else
                  TextSpan(
                    text: context.l10n.alertGenericMentionedYou,
                    style: normalStyle,
                  ),
                if (hasActorPhrase)
                  TextSpan(
                    text: ' ${context.l10n.alertTailMentionedYou}',
                    style: normalStyle,
                  ),
              ],
            ),
            secondary: TextSpan(
              children: [
                TextSpan(text: '“$snippet”', style: secondaryStyle),
                timeSpan,
              ],
            ),
          );
        }
        return _ActivityMessage(
          primary: TextSpan(
            children: [
              if (hasActorPhrase)
                TextSpan(text: actorPhrase, style: boldStyle)
              else
                TextSpan(
                  text: context.l10n.alertGenericMentionedYouInComments,
                  style: normalStyle,
                ),
              if (hasActorPhrase)
                TextSpan(
                  text: ' ${context.l10n.alertTailMentionedYouInComments}',
                  style: normalStyle,
                ),
              timeSpan,
            ],
          ),
        );
      default:
        final fallback = hasActorPhrase
            ? context.l10n.alertSubtitleDefaultActor(actorPhrase)
            : context.l10n.alertSubtitleDefaultNoActor;
        return _ActivityMessage(
          primary: TextSpan(
            text: fallback,
            style: normalStyle,
            children: [timeSpan],
          ),
        );
    }
  }

  String _actorPhrase(
    BuildContext context,
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final actors = _previewActors(state, item);
    if (actors.isEmpty) {
      return '';
    }
    final first = actors.first.name.trim();
    if (first.isEmpty) {
      return '';
    }
    final second = actors.length > 1 ? actors[1].name.trim() : '';
    final others = _additionalActorCount(item, actors.length);
    if (second.isEmpty && others <= 0) {
      return first;
    }
    if (second.isEmpty) {
      return '$first ${context.l10n.alertActorAnd} ${context.l10n.alertActorOthers(others)}';
    }
    if (others <= 0) {
      return '$first, $second';
    }
    return '$first, $second ${context.l10n.alertActorAnd} ${context.l10n.alertActorOthers(others)}';
  }

  List<_ResolvedActor> _previewActors(
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final resolved = <_ResolvedActor>[];
    if (item.hasPresentation()) {
      for (final actor in item.presentation.actorPreviews) {
        final resolvedActor = _resolveActor(state, actor);
        if (resolvedActor != null) {
          resolved.add(resolvedActor);
        }
      }
    }
    if (resolved.isNotEmpty) {
      return resolved;
    }

    final fallbackUserId = _primaryActorId(item);
    if (fallbackUserId.isEmpty) {
      return const [];
    }
    final actorView = ref
        .read(notificationsNotifierProvider.notifier)
        .getActorView(fallbackUserId);
    if (actorView == null) {
      return [_ResolvedActor(userId: fallbackUserId)];
    }
    return [
      _ResolvedActor(
        userId: fallbackUserId,
        name: userFirstNameOrUsername(
          displayName: actorView.displayName,
          fallback: 'User',
        ),
        titleName: userFullNameOrUsername(
          displayName: actorView.displayName,
          fallback: 'User',
        ),
        avatarUrl: actorView.avatarUrl.trim(),
      ),
    ];
  }

  _ResolvedActor? _primaryActor(
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final actors = _previewActors(state, item);
    if (actors.isNotEmpty) {
      return actors.first;
    }
    return null;
  }

  _ResolvedActor? _resolveActor(
    NotificationsState state,
    notification.NotificationActor actor,
  ) {
    final actorId = actor.userId.trim();
    final actorView = actorId.isEmpty
        ? null
        : ref
              .read(notificationsNotifierProvider.notifier)
              .getActorView(actorId);
    final displayName = actorView?.displayName ?? actor.displayName;
    final name = userFirstNameOrUsername(
      displayName: displayName,
      username: actor.username,
      fallback: 'User',
    );
    final titleName = userFullNameOrUsername(
      displayName: displayName,
      username: actor.username,
      fallback: 'User',
    );
    final avatarUrl = (actorView?.avatarUrl.trim().isNotEmpty == true)
        ? actorView!.avatarUrl.trim()
        : actor.avatarUrl.trim();
    if (actorId.isEmpty &&
        name.isEmpty &&
        titleName.isEmpty &&
        avatarUrl.isEmpty) {
      return null;
    }
    return _ResolvedActor(
      userId: actorId,
      name: name,
      titleName: titleName,
      avatarUrl: avatarUrl,
    );
  }

  String _timeLabel(
    BuildContext context,
    notification.NotificationThread item,
  ) {
    return formatCompactRelativeOrDateFromUnixSecondsForContext(
      context,
      _activityTimestamp(item),
    );
  }

  Widget _timeDot() {
    return Container(
      key: const ValueKey<String>('notification-time-dot'),
      width: 4,
      height: 4,
      decoration: const BoxDecoration(
        color: AppColors.textSecondary,
        shape: BoxShape.circle,
      ),
    );
  }

  int _activityTimestamp(notification.NotificationThread item) {
    if (item.hasPresentation() && item.presentation.lastActivityAt > 0) {
      return item.presentation.lastActivityAt.toInt();
    }
    if (item.updatedAt > 0) {
      return item.updatedAt.toInt();
    }
    return item.createdAt.toInt();
  }

  String _headingForTimestamp(BuildContext context, int unixSeconds) {
    final when = DateTime.fromMillisecondsSinceEpoch(
      unixSeconds * 1000,
      isUtc: true,
    ).toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final date = DateTime(when.year, when.month, when.day);
    if (date == today) return context.l10n.alertSectionToday;
    if (date == yesterday) return context.l10n.alertSectionYesterday;
    if (today.difference(date).inDays < 7) {
      return context.l10n.alertSectionLast7Days;
    }
    return context.l10n.alertSectionOlder;
  }

  // Quote notification kinds were retired with the gig→booking pivot.
  bool _isQuoteThread(notification.NotificationThread item) => false;

  bool _isSystem(notification.NotificationThread item) {
    return item.kind == notification.NotificationKind.NOTIFICATION_KIND_SYSTEM;
  }

  bool _isGrouped(notification.NotificationThread item) {
    if (!item.hasPresentation()) return false;
    return item.presentation.groupedCount > 1 ||
        item.presentation.additionalActorCount > 0 ||
        item.presentation.actorPreviews.length > 1;
  }

  bool _isGroupedFollow(notification.NotificationThread item) {
    return item.kind ==
            notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED &&
        _isGrouped(item);
  }

  int _additionalActorCount(
    notification.NotificationThread item,
    int resolvedPreviewCount,
  ) {
    if (!item.hasPresentation()) return 0;
    final explicit = item.presentation.additionalActorCount.toInt();
    if (explicit > 0) return explicit;
    final groupedCount = item.presentation.groupedCount.toInt();
    return groupedCount > resolvedPreviewCount
        ? groupedCount - resolvedPreviewCount
        : 0;
  }

  String _primaryActorId(notification.NotificationThread item) {
    if (item.hasPresentation() && item.presentation.actorPreviews.isNotEmpty) {
      final actorId = item.presentation.actorPreviews.first.userId.trim();
      if (actorId.isNotEmpty) {
        return actorId;
      }
    }
    if (item.hasNavigationTarget()) {
      return item.navigationTarget.userId.trim();
    }
    return '';
  }

  String _firstNonEmpty(String? first, [String? second, String? third]) {
    for (final value in <String?>[first, second, third]) {
      final trimmed = value?.trim() ?? '';
      if (trimmed.isNotEmpty) {
        return trimmed;
      }
    }
    return '';
  }

  bool _isNotificationsSurfaceVisible(BuildContext context) {
    final branchScope = ShellBranchIndexScope.maybeOf(context);
    if (branchScope?.currentIndex != _notificationsShellBranchIndex) {
      return false;
    }
    final currentPath = _currentTopPath(context);
    return _normalizePath(currentPath) == AppRoutes.notifications;
  }

  String _currentTopPath(BuildContext context) {
    try {
      return GoRouter.of(context).routerDelegate.currentConfiguration.uri.path;
    } catch (_) {
      return ModalRoute.of(context)?.settings.name ?? '';
    }
  }

  String _normalizePath(String value) {
    if (value.endsWith('/') && value.length > 1) {
      return value.substring(0, value.length - 1);
    }
    return value;
  }

  String _contentThumbnailUrl(
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    if (!item.hasNavigationTarget()) {
      return '';
    }
    if (item.navigationTarget.routeType !=
            notification.AlertRouteTargetType.ALERT_ROUTE_TARGET_TYPE_VIDEO &&
        !_isQuoteThread(item)) {
      return '';
    }
    final contentId = item.navigationTarget.contentId.trim();
    if (contentId.isEmpty) {
      return '';
    }
    return state.contentViews[contentId]?.thumbnailUrl.trim() ?? '';
  }

  bool _isThumbnailPending(
    notification.NotificationThread item, {
    required String resolvedContentThumbnailUrl,
  }) {
    if (item.hasMedia() && item.media.thumbnailUrl.trim().isNotEmpty) {
      return false;
    }
    if (resolvedContentThumbnailUrl.trim().isNotEmpty) {
      return false;
    }
    if (!item.hasNavigationTarget()) {
      return false;
    }
    final contentId = item.navigationTarget.contentId.trim();
    if (contentId.isNotEmpty &&
        (item.navigationTarget.routeType ==
                notification
                    .AlertRouteTargetType
                    .ALERT_ROUTE_TARGET_TYPE_VIDEO ||
            _isQuoteThread(item))) {
      return true;
    }
    return false;
  }
}

class _NotificationPermissionBanner extends StatelessWidget {
  const _NotificationPermissionBanner({
    required this.status,
    required this.onTap,
  });

  final PermissionAccessStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SubtlePermissionBanner(
      key: const ValueKey<String>('notifications-permission-banner'),
      title: context.l10n.notificationsDisabled,
      message: context.l10n.notificationsDisabledInlineMessage,
      leadingIcon: Iconsax.notification_bing_copy,
      trailingIcon: status.isBlocked
          ? Iconsax.setting_2_copy
          : Iconsax.notification_copy,
      onTap: onTap,
      semanticsLabel:
          '${context.l10n.notificationsDisabled}. ${context.l10n.notificationsDisabledInlineMessage}',
    );
  }
}

class _NotificationListEntry {
  const _NotificationListEntry.header(this.heading) : item = null;
  const _NotificationListEntry.item(this.item) : heading = null;

  final String? heading;
  final notification.NotificationThread? item;

  bool get isHeader => heading != null;
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return VihiPressable(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.primary : const Color(0xFFB8BEC6),
          ),
        ),
        child: Text(
          label,
          style: context.appTypography.bodyMedium.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _ResolvedActor {
  const _ResolvedActor({
    required this.userId,
    this.name = '',
    this.titleName = '',
    this.avatarUrl = '',
  });

  final String userId;
  final String name;
  final String titleName;
  final String avatarUrl;
}

class _ActivityMessage {
  const _ActivityMessage({required this.primary, this.secondary});

  final TextSpan primary;
  final TextSpan? secondary;
}

class _NotificationCardSkeleton extends StatelessWidget {
  const _NotificationCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: const [
          _AvatarSkeleton(),
          SizedBox(width: 12),
          Expanded(child: _NotificationTextSkeleton()),
          SizedBox(width: 10),
          _ThumbnailSkeletonBox(),
        ],
      ),
    );
  }
}

class _AvatarSkeleton extends StatelessWidget {
  const _AvatarSkeleton();

  @override
  Widget build(BuildContext context) {
    return const VihiSkeleton(width: 58, height: 58, shape: BoxShape.circle);
  }
}

class _ThumbnailSkeletonBox extends StatelessWidget {
  const _ThumbnailSkeletonBox();

  @override
  Widget build(BuildContext context) {
    return VihiSkeleton(
      width: 60,
      height: 60,
      borderRadius: BorderRadius.circular(14),
    );
  }
}

class _NotificationTextSkeleton extends StatelessWidget {
  const _NotificationTextSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _skeletonLine(width: 170),
        const SizedBox(height: 8),
        _skeletonLine(width: 132),
      ],
    );
  }

  Widget _skeletonLine({required double width}) {
    return VihiSkeleton(
      width: width,
      height: 16,
      borderRadius: BorderRadius.circular(999),
    );
  }
}

class _FollowActionButtonSkeleton extends StatelessWidget {
  const _FollowActionButtonSkeleton();

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonGroup(
      key: const ValueKey<String>('notification-follow-action-skeleton'),
      child: VihiSkeleton(
        width: 112,
        height: 36,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}
