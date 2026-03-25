import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vihi/core/network/media_token_provider.dart';
import 'package:vihi/core/network/media_url.dart';
import 'package:vihi/features/profile/presentation/providers/user_job_done_videos_list_provider.dart';
import 'package:vihi/features/profile/presentation/providers/user_job_posted_videos_list_provider.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notif;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/services/background_media_queue.dart';
import '../../../../core/util/route_id_sanitizer.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/models/action_metadata.dart';
import '../../../../shared/models/smart_message_payload.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../chat/domain/entities/chat_message.dart';
import '../../../chat/presentation/smart_message_action_registry.dart';
import '../../../chat/presentation/widgets/dialogs/happy_code_dialog.dart';
import '../../../chat/presentation/widgets/dialogs/hire_dialog.dart';
import '../../../chat/presentation/widgets/dialogs/rating_dialog.dart';
import '../../../job/data/repositories/job_repository.dart';
import '../../../video_player/presentation/providers/video_playback_preload_provider.dart';
import '../../../job/presentation/providers/job_providers.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../../profile/presentation/providers/current_user_profile_provider.dart';
import '../../../profile/presentation/providers/followers_following_provider.dart';
import '../../../profile/presentation/providers/viewer_profile_provider.dart';
import '../providers/notification_providers.dart';
import '../../../../shared/providers/auth_state_provider.dart';

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  late final ScrollController _scrollController;
  final Map<String, ActionUiState> _optimisticActionStateByKey = {};
  final Set<String> _actionInFlight = <String>{};
  bool _hasTriggeredSeenOnView = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 200;
    if (_scrollController.position.pixels >= threshold) {
      ref.read(alertsNotifierProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(alertsNotifierProvider);
    final notifier = ref.read(alertsNotifierProvider.notifier);
    final currentKeys = state.notifications.map(_actionKeyFor).toSet();
    _optimisticActionStateByKey.removeWhere(
      (key, _) => !currentKeys.contains(key),
    );
    _actionInFlight.removeWhere((key) => !currentKeys.contains(key));
    if (!_hasTriggeredSeenOnView && !state.isLoading && state.unreadCount > 0) {
      _hasTriggeredSeenOnView = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(alertsNotifierProvider.notifier).markSeenOnView();
      });
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundSecondary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        automaticallyImplyLeading: false,
        centerTitle: true,
        toolbarHeight: kToolbarHeight,
        title: Text(
          context.l10n.alerts,
          style: AppTypography.h6.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChipButton(
                    label: context.l10n.alertsFilterAll,
                    isSelected: state.filter == AlertsFilter.all,
                    onTap: () => notifier.setFilter(AlertsFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: context.l10n.alertsFilterBids,
                    isSelected: state.filter == AlertsFilter.bids,
                    onTap: () => notifier.setFilter(AlertsFilter.bids),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: context.l10n.alertsFilterLikes,
                    isSelected: state.filter == AlertsFilter.likes,
                    onTap: () => notifier.setFilter(AlertsFilter.likes),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: context.l10n.alertsFilterComments,
                    isSelected: state.filter == AlertsFilter.comments,
                    onTap: () => notifier.setFilter(AlertsFilter.comments),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: context.l10n.alertsFilterFollowers,
                    isSelected: state.filter == AlertsFilter.followers,
                    onTap: () => notifier.setFilter(AlertsFilter.followers),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: RefreshIndicator(
              onRefresh: notifier.refresh,
              child: _buildList(context, state),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, AlertsState state) {
    if (state.isLoading && state.notifications.isEmpty) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }
    if (state.notifications.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [SizedBox(height: 180)],
      );
    }
    return ListView.separated(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: state.notifications.length + (state.isLoadingMore ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index >= state.notifications.length) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        }
        final item = state.notifications[index];
        final videoId = (item.data['video_id'] ?? item.target.id).trim();
        if (videoId.isNotEmpty) {
          unawaited(
            ref.read(videoPlaybackPreloadServiceProvider).preloadByVideoIds([
              videoId,
            ], max: 1),
          );
        }
        return _buildCard(context, item);
      },
    );
  }

  Widget _buildCard(BuildContext context, notif.Notification item) {
    final type = item.type;
    if (type == notif.NotificationType.NOTIFICATION_TYPE_NEW_BID ||
        type == notif.NotificationType.NOTIFICATION_TYPE_BID_ACCEPTED ||
        type == notif.NotificationType.NOTIFICATION_TYPE_BID_REJECTED) {
      return _buildBidCard(context, item);
    }
    if (type == notif.NotificationType.NOTIFICATION_TYPE_FOLLOW) {
      return _buildFollowerCard(context, item);
    }
    return _buildGenericCard(context, item);
  }

  Widget _buildFollowerCard(BuildContext context, notif.Notification item) {
    final title = _titleFor(context, item);
    final fullActor = _actorName(item);
    final actor = fullActor.split(' ').first;

    final subtitleText = actor.isEmpty
        ? context.l10n.alertSubtitleNewFollowerNoActor
        : context.l10n.alertSubtitleNewFollowerActor(actor);

    final timeText = _timeAgo(item.createdAt.toInt());
    final followerUserId = item.actor.userId.trim();
    final isFollowingAlready =
        (item.data['i_follow_actor'] ?? item.data['i_follow_user']) == 'true';

    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () => _handleNotificationTap(item),
      child: LayoutBuilder(
        builder: (context, constraints) {
          Widget textBlock() => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: _scaled(context, 16),
                  fontFamily: 'Nunito Sans',
                  letterSpacing: 0.32,
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: subtitleText,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: _scaled(context, 13),
                          fontFamily: 'Nunito Sans',
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                      TextSpan(
                        text: ' • $timeText',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: _scaled(context, 11),
                          fontFamily: 'Nunito Sans',
                          letterSpacing: 0.6,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

          return ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 81),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 0),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _avatar(item, radius: 30),
                  const SizedBox(width: 16),
                  Expanded(child: textBlock()),
                  const SizedBox(width: 16),
                  _FollowerActionChipForAlert(
                    userId: followerUserId,
                    displayName: actor,
                    initiallyFollowed: isFollowingAlready,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBidCard(BuildContext context, notif.Notification item) {
    final data = item.data;
    final amount = data['amount'] ?? '';
    final rupeeAmount = amount.isNotEmpty ? '₹$amount' : '₹0';
    final isBestMatch = data['best_match'] == 'true';
    final actionState = _effectiveActionState(item);
    final isAccepted = actionState == ActionUiState.accepted;
    final isRejected = actionState == ActionUiState.denied;
    final isPending = actionState == ActionUiState.pending;
    final actionKey = _actionKeyFor(item);
    final isBusy = _actionInFlight.contains(actionKey);
    final bidTitleStyle = AppTypography.h4.copyWith(
      fontSize: _scaled(context, 18),
      fontWeight: FontWeight.w700,
      height: 1.1,
      color: const Color(0xFF1D1B20),
    );
    final bidBodyStyle = AppTypography.bodyLarge.copyWith(
      fontSize: _scaled(context, 15),
      color: AppColors.textPrimary,
      height: 1.2,
    );
    final bidTimeStyle = AppTypography.bodySmall.copyWith(
      fontSize: _scaled(context, 13),
      color: AppColors.textSecondary,
      height: 1.2,
    );

    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      onTap: () => _handleNotificationTap(item),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + 4,
          vertical: AppSpacing.sm + 4,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 0),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            Widget actionRow() {
              final children = <Widget>[
                if (isAccepted) ...[
                  SizedBox(
                    width: 100,
                    height: 32,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Iconsax.tick_circle_copy,
                            color: Colors.green,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            context.l10n.alertBidAccepted,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _fixedSizeActionButton(
                    context: context,
                    label: context.l10n.alertActionChat,
                    color: const Color(0xFFF16D34),
                    onTap: () {
                      final chatUserId = sanitizeRouteId(
                        item.actor.userId.trim(),
                      );
                      if (chatUserId != null) {
                        context.push(AppRoutes.chatWithUser(chatUserId));
                      }
                    },
                  ),
                ] else if (isRejected) ...[
                  const Icon(
                    Iconsax.close_circle_copy,
                    color: Color(0xFFDC3545),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    context.l10n.alertBidDenied,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ] else if (isPending) ...[
                  _bidDecisionButton(
                    context: context,
                    label: context.l10n.alertActionDeny,
                    color: const Color(0xFFF8D7DA),
                    textColor: const Color(0xFFB02A37),
                    onTap: isBusy
                        ? () {}
                        : () => _handleBidDecision(item, accept: false),
                  ),
                  const SizedBox(width: 8),
                  _bidDecisionButton(
                    context: context,
                    label: context.l10n.alertActionAccept,
                    color: const Color(0xFF28A745),
                    onTap: isBusy
                        ? () {}
                        : () => _handleBidDecision(item, accept: true),
                  ),
                  if (isBusy) ...[
                    const SizedBox(width: 8),
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ],
                ] else ...[
                  const Icon(Iconsax.tick_circle_copy, color: Colors.green),
                  const SizedBox(width: 6),
                  Text(
                    context.l10n.alertBidCompleted,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ];

              // Keep proportions identical, but allow the whole row
              // to scale down on very small screens instead of overflowing.
              return ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 32),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(children: children),
                ),
              );
            }

            final leftContent = Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          context.l10n.alertTitleBidAlert,
                          style: bidTitleStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isBestMatch)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm + 4,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [Color(0xFFF22424), Color(0xFF6A5BE1)],
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            context.l10n.alertBidBestMatch,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.alertBidSubtitle(_actorName(item)),
                    style: bidBodyStyle,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(_timeAgo(item.createdAt.toInt()), style: bidTimeStyle),
                  const SizedBox(height: AppSpacing.sm),
                  actionRow(),
                ],
              ),
            );

            // Match the mock card: keep the right column fixed to thumbnail width
            // so it stays pinned and doesn't push the left actions to a new line.
            const thumbWidth = 58.0;
            final rightContent = SizedBox(
              width: thumbWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: _pricePill(rupeeAmount),
                  ),
                  const SizedBox(height: 8),
                  _thumbnail(item),
                ],
              ),
            );

            final actorUserId = sanitizeRouteId(item.actor.userId.trim());
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: actorUserId != null
                      ? () => context.push(
                          AppRoutes.viewProfileWithUser(actorUserId),
                        )
                      : null,
                  child: _avatar(item, radius: 30),
                ),
                const SizedBox(width: AppSpacing.sm + 4),
                leftContent,
                const SizedBox(width: AppSpacing.sm),
                rightContent,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildGenericCard(BuildContext context, notif.Notification item) {
    final title = _titleFor(context, item);
    final subtitle = _subtitleFor(context, item);
    final actionWidgets = _buildActionWidgets(context, item);
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg + 2),
      onTap: () => _handleNotificationTap(item),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md - 2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg + 2),
          border: Border.all(color: const Color(0xFFE9ECEF)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _avatar(item, radius: _scaled(context, 22)),
            const SizedBox(width: AppSpacing.sm + 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.labelLarge.copyWith(
                      fontSize: _scaled(context, 17),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1D1B20),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: _scaled(context, 15),
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _timeAgo(item.createdAt.toInt()),
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: _scaled(context, 13),
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (actionWidgets.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(spacing: 8, runSpacing: 8, children: actionWidgets),
                  ],
                ],
              ),
            ),
            _thumbnail(item),
          ],
        ),
      ),
    );
  }

  Widget _avatar(notif.Notification item, {required double radius}) {
    final mediaToken = ref.watch(mediaTokenProvider);
    final rawAvatarUrl = item.actor.avatarUrl.trim().isNotEmpty
        ? item.actor.avatarUrl.trim()
        : (item.data['actor_avatar_url'] ?? '').trim();
    final sanitizedAvatarUrl = SafeUrl.sanitizeNetworkUrl(rawAvatarUrl);
    final avatarUrl = sanitizedAvatarUrl == null
        ? null
        : _resolveAlertMediaUrl(sanitizedAvatarUrl, mediaToken);
    if (avatarUrl == null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.border,
        child: const Icon(Iconsax.user_copy, color: Colors.white),
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.border,
      backgroundImage: VihiImage.provider(avatarUrl),
    );
  }

  Widget _thumbnail(notif.Notification item) {
    final mediaToken = ref.watch(mediaTokenProvider);
    final rawThumb =
        item.data['thumbnail_url'] ??
        item.data['video_thumbnail'] ??
        item.data['thumbnail'] ??
        '';
    final sanitizedThumb = SafeUrl.sanitizeNetworkUrl(rawThumb.trim());
    final thumb = sanitizedThumb == null
        ? null
        : _resolveAlertMediaUrl(sanitizedThumb, mediaToken);
    if (thumb == null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd - 2),
        child: Container(
          width: 58,
          height: 78,
          color: AppColors.border,
          alignment: Alignment.center,
          child: const Icon(
            Iconsax.gallery_slash_copy,
            color: Colors.white70,
            size: 20,
          ),
        ),
      );
    }
    return GestureDetector(
      onTap: () => _openVideoFromNotification(item),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd - 2),
        child: SizedBox(
          width: 58,
          height: 78,
          child: VihiImage(
            url: thumb,
            fit: BoxFit.cover,
            placeholder: (_, _) => Container(
              color: AppColors.border,
              alignment: Alignment.center,
              child: const Icon(
                Iconsax.gallery_copy,
                color: Colors.white70,
                size: 20,
              ),
            ),
            errorWidget: (_, _, _) => Container(
              color: AppColors.border,
              alignment: Alignment.center,
              child: const Icon(
                Iconsax.gallery_slash_copy,
                color: Colors.white70,
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _resolveAlertMediaUrl(String url, String? mediaToken) {
    if (!isMediaCdnUrl(url)) {
      return url;
    }
    if (mediaToken == null || mediaToken.isEmpty) {
      return null;
    }
    return addMediaTokenToCdnUrl(url, mediaToken);
  }

  Widget _pricePill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        border: Border.all(color: const Color(0xFF4DA3FF)),
      ),
      child: Text(
        text,
        style: AppTypography.labelMedium.copyWith(
          color: Color(0xFF0A74DA),
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required Color color,
    Color textColor = Colors.white,
    required VoidCallback onTap,
    bool compact = false,
  }) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 18 : 14,
            vertical: compact ? 7 : 6,
          ),
          child: Text(
            label,
            style: AppTypography.buttonMedium.copyWith(
              color: textColor,
              fontWeight: FontWeight.w700,
              fontSize: compact ? 14 : 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _fixedSizeActionButton({
    required BuildContext context,
    required String label,
    required Color color,
    Color textColor = Colors.white,
    required VoidCallback onTap,
    double width = 100,
    double height = 32,
  }) {
    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: AppTypography.buttonMedium.copyWith(
                color: textColor,
                fontWeight: FontWeight.w700,
                fontSize: _scaled(context, 14),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleNotificationTap(notif.Notification item) async {
    await ref.read(alertsNotifierProvider.notifier).markAsRead(item.id);
    if (!mounted) return;
    if (await _openActionDeepLink(item)) return;
    if (!mounted) return;

    final targetType = item.target.type.trim().toLowerCase();
    if (targetType == 'job') {
      await _openJobFromNotification(context, item);
      return;
    }
    if (targetType == 'user') {
      final userId = sanitizeRouteId(item.target.id);
      if (userId != null) {
        context.push(AppRoutes.viewProfileWithUser(userId));
      }
      return;
    }
    if (targetType == 'message') {
      await _openChat(item);
      return;
    }
    await _openVideoFromNotification(item);
  }

  Future<bool> _openActionDeepLink(notif.Notification item) async {
    final actionId = item.actionId.trim().toUpperCase();
    final deepLink = item.actionDeepLink.trim();
    if (actionId.isEmpty || deepLink.isEmpty) return false;
    final uri = Uri.tryParse(deepLink);
    if (uri == null || uri.scheme != 'vihi') return false;
    final resource = uri.host.trim().toLowerCase();
    final resourceId = _deepLinkResourceId(uri);
    if (resource.isEmpty || resourceId == null) return false;

    switch (actionId) {
      case 'OPEN_VIDEO':
        if (resource != 'video') return false;
        context.push(AppRoutes.chatSharedVideoFeedWith(resourceId));
        return true;
      case 'OPEN_PROFILE':
        if (resource != 'profile') return false;
        context.push(AppRoutes.viewProfileWithUser(resourceId));
        return true;
      case 'OPEN_JOB':
        if (resource != 'job') return false;
        context.push(AppRoutes.jobDetailWith(resourceId));
        return true;
      case 'OPEN_CHAT':
        if (resource != 'chat') return false;
        final otherUserId = sanitizeRouteId(
          item.actor.userId.trim().isNotEmpty
              ? item.actor.userId.trim()
              : (item.data['userId'] ??
                        item.data['sender_id'] ??
                        item.data['senderId'] ??
                        '')
                    .trim(),
        );
        context.push(
          AppRoutes.chat,
          extra: {'conversationId': resourceId, 'otherUserId': ?otherUserId},
        );
        return true;
      default:
        return false;
    }
  }

  String? _deepLinkResourceId(Uri uri) {
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.length != 1) return null;
    return sanitizeRouteId(segments.first);
  }

  Future<void> _handleBidDecision(
    notif.Notification item, {
    required bool accept,
  }) async {
    final actionKey = _actionKeyFor(item);
    if (_actionInFlight.contains(actionKey)) return;
    final bidId = (item.data['bid_id'] ?? '').trim();
    if (bidId.isEmpty) {
      await ref.read(alertsNotifierProvider.notifier).markAsRead(item.id);
      if (!mounted) return;
      await _openJobFromNotification(context, item);
      return;
    }
    setState(() {
      _actionInFlight.add(actionKey);
      _optimisticActionStateByKey[actionKey] = accept
          ? ActionUiState.accepted
          : ActionUiState.denied;
    });
    await ref.read(alertsNotifierProvider.notifier).markAsRead(item.id);
    final jobRepo = ref.read(jobRepositoryProvider);
    final result = accept
        ? await jobRepo.acceptBid(bidId: bidId)
        : await jobRepo.rejectBid(bidId: bidId);
    if (!mounted) return;
    if (!result.isSuccess) {
      setState(() {
        _actionInFlight.remove(actionKey);
        _optimisticActionStateByKey.remove(actionKey);
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.error ?? 'Action failed')));
      return;
    }
    setState(() {
      _actionInFlight.remove(actionKey);
    });
    final jobId = (item.data['job_id'] ?? item.target.id).trim();
    if (jobId.isNotEmpty) {
      ref.invalidate(jobDetailProvider(jobId));
      ref.invalidate(jobBidsProvider(jobId));
    }
    ref.invalidate(myBidsProvider);
    ref.invalidate(bidQuotaProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(accept ? 'Bid accepted' : 'Bid denied')),
    );
    await ref.read(alertsNotifierProvider.notifier).refresh();
  }

  SmartMessageActionContext _smartActionContextForAlert(
    notif.Notification item,
  ) {
    final payload = SmartMessagePayloadV1.fromMap(
      Map<String, dynamic>.from(item.data),
    );
    final conversationId = (item.data['conversation_id'] ?? '').trim();
    return SmartMessageActionContext(
      context: context,
      ref: ref,
      message: ChatMessage(
        id: item.id,
        text: item.body,
        isMe: false,
        time: DateTime.fromMillisecondsSinceEpoch(
          item.createdAt.toInt() * 1000,
        ),
        type: MessageType.smart,
        data: Map<String, dynamic>.from(item.data),
        readByMe: item.isRead,
      ),
      payload: payload,
      peerDisplayName: _actorName(item),
      conversationId: conversationId.isEmpty ? null : conversationId,
      showHireDialog: (bidId) => _showHireDialogForAlert(item, bidId),
      showRatingDialog: (jobId) => _showRatingDialogForAlert(item, jobId),
      showHappyCodeDialog: (jobId) => _showHappyCodeDialogForAlert(item, jobId),
      reloadMessagesCallback: () =>
          ref.read(alertsNotifierProvider.notifier).refresh(),
    );
  }

  void _invalidateJobViews(String jobId) {
    if (jobId.isEmpty) return;
    ref.invalidate(jobDetailProvider(jobId));
    ref.invalidate(jobBidsProvider(jobId));
    ref.invalidate(myBidsProvider);
    ref.invalidate(bidQuotaProvider);
  }

  Future<void> _refreshAlertJobFeeds(String jobId) async {
    final result = await ref.read(jobRepositoryProvider).getJob(jobId);
    if (!result.isSuccess || result.data == null) return;
    final job = result.data!.job;
    if (job.posterId.isNotEmpty) {
      ref.invalidate(userJobPostedVideosListProvider(job.posterId));
    }
    if (job.hiredUserId.isNotEmpty) {
      ref.invalidate(userJobDoneVideosListProvider(job.hiredUserId));
    }
  }

  Future<void> _showHireDialogForAlert(
    notif.Notification item, [
    String? bidId,
  ]) async {
    final rootContext = context;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => HireDialog(
        engineerName: _actorName(item),
        onHiringConfirmed: (confirmed) async {
          if (!confirmed) return;
          final trimmedBidId = bidId?.trim() ?? '';
          if (trimmedBidId.isEmpty) {
            if (!mounted || !rootContext.mounted) return;
            ScaffoldMessenger.of(rootContext).showSnackBar(
              const SnackBar(content: Text('Missing bid for hire action')),
            );
            return;
          }

          final result = await ref
              .read(jobRepositoryProvider)
              .hireBidder(bidId: trimmedBidId);
          if (!mounted || !rootContext.mounted) return;
          if (!result.isSuccess || result.data == null) {
            ScaffoldMessenger.of(rootContext).showSnackBar(
              SnackBar(content: Text(result.error ?? 'Failed to hire')),
            );
            return;
          }

          final jobId = result.data!.job.id;
          _invalidateJobViews(jobId);
          await ref.read(alertsNotifierProvider.notifier).refresh();
          if (!mounted || !rootContext.mounted) return;
          ScaffoldMessenger.of(
            rootContext,
          ).showSnackBar(const SnackBar(content: Text('Bidder hired')));
        },
      ),
    );
  }

  Future<void> _showHappyCodeDialogForAlert(
    notif.Notification item,
    String jobId,
  ) async {
    final rootContext = context;
    await showDialog<void>(
      context: context,
      builder: (_) => HappyCodeDialog(
        onSubmit: (happyCode) async {
          final result = await ref
              .read(jobRepositoryProvider)
              .completeJobWithHappyCode(jobId, happyCode: happyCode);
          if (!mounted || !rootContext.mounted) return;
          if (!result.isSuccess) {
            ScaffoldMessenger.of(rootContext).showSnackBar(
              SnackBar(content: Text(result.error ?? 'Failed to complete job')),
            );
            return;
          }

          await _refreshAlertJobFeeds(jobId);
          _invalidateJobViews(jobId);
          await ref.read(alertsNotifierProvider.notifier).refresh();
          if (!mounted || !rootContext.mounted) return;
          ScaffoldMessenger.of(
            rootContext,
          ).showSnackBar(const SnackBar(content: Text('Job completed')));
          await _showRatingDialogForAlert(item, jobId);
        },
      ),
    );
  }

  Future<void> _showRatingDialogForAlert(
    notif.Notification item, [
    String? jobId,
  ]) async {
    await showDialog<void>(
      context: context,
      builder: (_) => RatingDialog(
        engineerName: _actorName(item),
        onSubmit: (rating, review, attachments) async {
          await _submitAlertJobRating(
            item: item,
            jobId: jobId,
            rating: rating,
            review: review,
            attachments: attachments,
          );
        },
      ),
    );
  }

  Future<void> _submitAlertJobRating({
    required notif.Notification item,
    String? jobId,
    required int rating,
    required String review,
    required List<XFile> attachments,
  }) async {
    final jid = (jobId ?? item.data['job_id'] ?? item.target.id).trim();
    if (jid.isEmpty) {
      throw Exception('No job context found for rating');
    }
    if (rating < 1 || rating > 5) {
      throw Exception('Please select a rating between 1 and 5');
    }

    final photoUrls = <String>[];
    final videoUrls = <String>[];
    for (var i = 0; i < attachments.length; i++) {
      final file = attachments[i];
      final isVideo = _looksLikeVideoPath(file.path);
      final contentType = _contentTypeFromPath(file.path, isVideo: isVideo);
      final ext = _preferredExtensionForContentType(contentType);
      final filename =
          'review_${isVideo ? 'video' : 'image'}_${DateTime.now().millisecondsSinceEpoch}_$i$ext';
      final upload = await _uploadAlertReviewMediaFile(
        filePath: file.path,
        filename: filename,
        contentType: contentType,
        isVideo: isVideo,
      );
      if (upload.error != null || upload.mediaUrl == null) {
        throw Exception(upload.error ?? 'Failed to upload review media');
      }
      if (isVideo) {
        videoUrls.add(upload.mediaUrl!);
      } else {
        photoUrls.add(upload.mediaUrl!);
      }
    }

    final result = await ref
        .read(jobRepositoryProvider)
        .submitRating(
          jobId: jid,
          score: rating,
          reviewText: review,
          photoUrls: photoUrls,
          videoUrls: videoUrls,
        );
    if (!result.isSuccess) {
      throw Exception(result.error ?? 'Failed to submit rating');
    }

    _invalidateJobViews(jid);
    await ref.read(alertsNotifierProvider.notifier).refresh();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Rating submitted')));
  }

  Future<({String? mediaUrl, String? thumbnailUrl, String? error})>
  _uploadAlertReviewMediaFile({
    required String filePath,
    required String filename,
    required String contentType,
    required bool isVideo,
  }) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      return (mediaUrl: null, thumbnailUrl: null, error: 'File not found');
    }
    final fileSize = await file.length();
    final repo = ref.read(jobRepositoryProvider);
    final initResult = await repo.initiateReviewMediaUpload(
      filename: filename,
      fileSize: fileSize,
      contentType: contentType,
      isVideo: isVideo,
    );
    if (!initResult.isSuccess || initResult.data == null) {
      return (
        mediaUrl: null,
        thumbnailUrl: null,
        error: initResult.error ?? 'Upload not allowed',
      );
    }
    final uploadId = initResult.data!.uploadId;
    final uploadUrl = initResult.data!.uploadUrl;
    final headers = initResult.data!.headers;
    if (uploadUrl.isEmpty) {
      return (mediaUrl: null, thumbnailUrl: null, error: 'No upload URL');
    }

    try {
      final queue = BackgroundMediaQueue.instance;
      final task = await queue.enqueueUpload(
        filePath: filePath,
        uploadUrl: uploadUrl,
        headers: Map<String, String>.from(headers),
        fileSize: fileSize,
        tag: 'review_media',
      );

      final completed = await queue.awaitTask(task.id);
      if (completed.status != MediaTaskStatus.completed) {
        return (
          mediaUrl: null,
          thumbnailUrl: null,
          error: completed.error ?? 'Upload failed',
        );
      }

      var etag = (completed as UploadTask).etag ?? '';
      etag = etag.replaceAll('"', '');
      if (etag.isEmpty) {
        return (
          mediaUrl: null,
          thumbnailUrl: null,
          error: 'Upload response invalid',
        );
      }

      final confirmResult = await repo.confirmReviewMediaUpload(
        uploadId: uploadId,
        etag: etag,
      );
      if (!confirmResult.isSuccess || confirmResult.data == null) {
        return (
          mediaUrl: null,
          thumbnailUrl: null,
          error: confirmResult.error ?? 'Confirm failed',
        );
      }

      return (
        mediaUrl: confirmResult.data!.mediaUrl,
        thumbnailUrl: confirmResult.data!.thumbnailUrl.isNotEmpty
            ? confirmResult.data!.thumbnailUrl
            : null,
        error: null,
      );
    } catch (e) {
      return (mediaUrl: null, thumbnailUrl: null, error: e.toString());
    }
  }

  Future<void> _openJobFromNotification(
    BuildContext context,
    notif.Notification item,
  ) async {
    final jobId = (item.data['job_id'] ?? item.target.id).trim();
    if (jobId.isEmpty) return;
    context.push(AppRoutes.jobDetailWith(jobId));
  }

  Future<void> _openVideoFromNotification(notif.Notification item) async {
    final videoId = (item.data['video_id'] ?? item.target.id).trim();
    if (videoId.isEmpty) return;
    await ref.read(alertsNotifierProvider.notifier).markAsRead(item.id);
    if (!mounted) return;
    context.push(AppRoutes.chatSharedVideoFeedWith(videoId));
  }

  Future<void> _openChat(notif.Notification item) async {
    final conversationId = (item.data['conversation_id'] ?? '').trim();
    final otherUserId = item.actor.userId.trim().isNotEmpty
        ? item.actor.userId.trim()
        : (item.data['userId'] ??
                  item.data['sender_id'] ??
                  item.data['senderId'] ??
                  '')
              .trim();
    if (conversationId.isNotEmpty && mounted) {
      context.push(
        AppRoutes.chat,
        extra: {
          'conversationId': conversationId,
          if (otherUserId.isNotEmpty) 'otherUserId': otherUserId,
        },
      );
      return;
    }
    if (await _openActionDeepLink(item)) return;
    if (!mounted) return;
    context.push(AppRoutes.inbox);
  }

  String _actionKeyFor(notif.Notification item) {
    final bidId = (item.data['bid_id'] ?? '').trim();
    if (bidId.isNotEmpty) return 'bid:$bidId';
    return 'notification:${item.id}';
  }

  ActionUiState _effectiveActionState(notif.Notification item) {
    final optimistic = _optimisticActionStateByKey[_actionKeyFor(item)];
    if (optimistic != null) return optimistic;
    final metadata = ActionMetadata.fromNotificationData(item.data);
    if (metadata.state != ActionUiState.none) return metadata.state;
    if (item.type == notif.NotificationType.NOTIFICATION_TYPE_BID_ACCEPTED) {
      return ActionUiState.accepted;
    }
    if (item.type == notif.NotificationType.NOTIFICATION_TYPE_BID_REJECTED) {
      return ActionUiState.denied;
    }
    if (item.type == notif.NotificationType.NOTIFICATION_TYPE_NEW_BID) {
      return ActionUiState.pending;
    }
    return ActionUiState.none;
  }

  List<String> _availableActions(notif.Notification item) {
    return ActionMetadata.fromNotificationData(item.data).availableActions;
  }

  List<Widget> _buildActionWidgets(
    BuildContext context,
    notif.Notification item,
  ) {
    final metadata = ActionMetadata.fromNotificationData(item.data);
    final state = _effectiveActionState(item);
    final available = _availableActions(item);
    final actionKey = _actionKeyFor(item);
    final isBusy = _actionInFlight.contains(actionKey);
    final actions = <Widget>[];

    if (state == ActionUiState.denied) {
      actions.add(
        const Text(
          'Denied',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFFB02A37),
          ),
        ),
      );
      return actions;
    }
    if (state == ActionUiState.completed &&
        metadata.clientActions.isEmpty &&
        available.isEmpty) {
      actions.add(
        const Text(
          'Completed',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
      );
      return actions;
    }

    final primaryAction = metadata.primaryActionId;
    final secondaryAction = metadata.secondaryActionId;
    final first = primaryAction.isNotEmpty
        ? primaryAction
        : (available.isNotEmpty ? available.first : '');
    final second = secondaryAction.isNotEmpty
        ? secondaryAction
        : (available.length > 1 ? available[1] : '');

    void addActionButton(String actionId, String? customLabel) {
      if (actionId.isEmpty) return;
      final clientAction = _clientActionFor(metadata, actionId);
      final label = customLabel?.trim().isNotEmpty == true
          ? customLabel!.trim()
          : (clientAction?.label.trim().isNotEmpty == true
                ? clientAction!.label.trim()
                : _labelForAction(context, actionId));
      final colors = _actionColors(actionId, actionStyle: clientAction?.style);
      actions.add(
        _actionButton(
          label: label,
          color: colors.background,
          textColor: colors.text,
          onTap: isBusy ? () {} : () => _handleActionTap(item, actionId),
        ),
      );
    }

    if (state == ActionUiState.accepted && first.isEmpty && second.isEmpty) {
      addActionButton('OPEN_CHAT', null);
    } else {
      addActionButton(first, metadata.primaryActionLabel);
      if (second.isNotEmpty) {
        if (actions.isNotEmpty) actions.add(const SizedBox(width: 8));
        addActionButton(second, metadata.secondaryActionLabel);
      }
    }
    if (isBusy) {
      if (actions.isNotEmpty) actions.add(const SizedBox(width: 8));
      actions.add(
        const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    return actions;
  }

  String _labelForAction(BuildContext context, String actionId) {
    switch (actionId) {
      case 'ACCEPT_BID':
        return context.l10n.alertActionAccept;
      case 'DENY_BID':
      case 'REJECT_BID':
        return context.l10n.alertActionDeny;
      case 'OPEN_CHAT':
        return context.l10n.alertActionChat;
      case 'OPEN_JOB':
        return context.l10n.alertActionOpen;
      case 'OPEN_VIDEO':
        return context.l10n.alertActionView;
      case 'OPEN_PROFILE':
        return context.l10n.alertActionProfile;
      case 'ACKNOWLEDGE_HIRE':
        return 'Acknowledge';
      case 'ISSUE_HAPPY_CODE':
        return 'Issue Code';
      case 'FETCH_HAPPY_CODE_FOR_POSTER':
        return 'View Code';
      case 'REGENERATE_HAPPY_CODE':
        return 'Regenerate';
      case 'RESEND_HAPPY_CODE_PUSH':
        return 'Resend Prompt';
      case 'OPEN_COMPLETE_JOB_WITH_CODE_SHEET':
        return 'Enter Code';
      case 'OPEN_RATING_SHEET':
        return 'Rate Now';
      case 'OPEN_RATING_DETAIL':
        return 'View Rating';
      case 'HIRE_BIDDER':
      case 'HIRE':
        return 'Hire';
      default:
        return context.l10n.alertActionDefault;
    }
  }

  Future<void> _handleActionTap(
    notif.Notification item,
    String actionId,
  ) async {
    final normalizedAction = actionId.trim().toUpperCase();
    switch (normalizedAction) {
      case 'ACCEPT_BID':
        await _handleBidDecision(item, accept: true);
        return;
      case 'DENY_BID':
      case 'REJECT_BID':
        await _handleBidDecision(item, accept: false);
        return;
      case 'OPEN_CHAT':
      case 'OPEN_JOB':
      case 'OPEN_VIDEO':
      case 'OPEN_PROFILE':
        await ref.read(alertsNotifierProvider.notifier).markAsRead(item.id);
        if (!mounted) return;
        await _openActionById(item, normalizedAction);
        return;
      default:
        await ref.read(alertsNotifierProvider.notifier).markAsRead(item.id);
        if (!mounted) return;
        final handled = await SmartMessageActionRegistry.dispatch(
          normalizedAction,
          _smartActionContextForAlert(item),
        );
        if (!handled && mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Unsupported action')));
        }
        return;
    }
  }

  Future<void> _openActionById(
    notif.Notification item,
    String normalizedAction,
  ) async {
    final deepLink = _deepLinkForAction(item, normalizedAction);
    if (deepLink.isNotEmpty) {
      final routed = await _openDeepLinkByAction(
        normalizedAction,
        deepLink,
        item,
      );
      if (routed) return;
    }
    if (!mounted) return;

    switch (normalizedAction) {
      case 'OPEN_CHAT':
        await _openChat(item);
        return;
      case 'OPEN_JOB':
        await _openJobFromNotification(context, item);
        return;
      case 'OPEN_VIDEO':
        await _openVideoFromNotification(item);
        return;
      case 'OPEN_PROFILE':
        final userId = item.actor.userId.trim().isNotEmpty
            ? item.actor.userId.trim()
            : (item.data['userId'] ??
                      item.data['sender_id'] ??
                      item.data['senderId'] ??
                      '')
                  .trim();
        if (userId.isNotEmpty) {
          if (!mounted) return;
          context.push(AppRoutes.viewProfileWithUser(userId));
        }
        return;
      default:
        return;
    }
  }

  String _deepLinkForAction(notif.Notification item, String normalizedAction) {
    final currentAction = item.actionId.trim().toUpperCase();
    if (currentAction == normalizedAction &&
        item.actionDeepLink.trim().isNotEmpty) {
      return item.actionDeepLink.trim();
    }

    final metadata = ActionMetadata.fromNotificationData(item.data);
    if (metadata.primaryActionId == normalizedAction) {
      final value = (item.data['primary_action_deep_link'] ?? '').trim();
      if (value.isNotEmpty) return value;
    }
    if (metadata.secondaryActionId == normalizedAction) {
      final value = (item.data['secondary_action_deep_link'] ?? '').trim();
      if (value.isNotEmpty) return value;
    }

    switch (normalizedAction) {
      case 'OPEN_CHAT':
        final conversationId = (item.data['conversation_id'] ?? '').trim();
        if (conversationId.isNotEmpty) {
          return 'vihi://chat/conversation/$conversationId';
        }
        return '';
      case 'OPEN_JOB':
        final jobId = (item.data['job_id'] ?? item.target.id).trim();
        if (jobId.isNotEmpty) return 'vihi://job/$jobId';
        return '';
      case 'OPEN_VIDEO':
        final videoId = (item.data['video_id'] ?? item.target.id).trim();
        if (videoId.isNotEmpty) return 'vihi://video/$videoId';
        return '';
      case 'OPEN_PROFILE':
        final userId = item.actor.userId.trim().isNotEmpty
            ? item.actor.userId.trim()
            : (item.data['userId'] ??
                      item.data['sender_id'] ??
                      item.data['senderId'] ??
                      '')
                  .trim();
        if (userId.isNotEmpty) return 'vihi://profile/$userId';
        return '';
      default:
        return '';
    }
  }

  Future<bool> _openDeepLinkByAction(
    String normalizedAction,
    String deepLink,
    notif.Notification item,
  ) async {
    final uri = Uri.tryParse(deepLink);
    if (uri == null || uri.scheme != 'vihi') return false;
    final resource = uri.host.trim().toLowerCase();
    final resourceId = _deepLinkResourceId(uri);
    if (resource.isEmpty || resourceId == null) return false;

    switch (normalizedAction) {
      case 'OPEN_VIDEO':
        if (resource != 'video') return false;
        context.push(AppRoutes.chatSharedVideoFeedWith(resourceId));
        return true;
      case 'OPEN_PROFILE':
        if (resource != 'profile') return false;
        context.push(AppRoutes.viewProfileWithUser(resourceId));
        return true;
      case 'OPEN_JOB':
        if (resource != 'job') return false;
        context.push(AppRoutes.jobDetailWith(resourceId));
        return true;
      case 'OPEN_CHAT':
        if (resource != 'chat') return false;
        final otherUserId = sanitizeRouteId(
          item.actor.userId.trim().isNotEmpty
              ? item.actor.userId.trim()
              : (item.data['userId'] ??
                        item.data['sender_id'] ??
                        item.data['senderId'] ??
                        '')
                    .trim(),
        );
        context.push(
          AppRoutes.chat,
          extra: {'conversationId': resourceId, 'otherUserId': ?otherUserId},
        );
        return true;
      default:
        return false;
    }
  }

  String _actorName(notif.Notification item) {
    final protoName = item.actor.username.trim();
    if (protoName.isNotEmpty) return protoName;
    final displayName = (item.data['actor_display_name'] ?? '').trim();
    if (displayName.isNotEmpty) return displayName;
    if ((item.data['actor_username'] ?? '').isNotEmpty) {
      return item.data['actor_username']!.trim();
    }
    if ((item.data['sender_display_name'] ?? '').isNotEmpty) {
      return item.data['sender_display_name']!.trim();
    }
    if ((item.data['sender_username'] ?? '').isNotEmpty) {
      return item.data['sender_username']!.trim();
    }
    return '';
  }

  String _titleFor(BuildContext context, notif.Notification item) {
    final serverTitle = item.title.trim();
    if (serverTitle.isNotEmpty) return serverTitle;
    final type = item.type;
    switch (type) {
      case notif.NotificationType.NOTIFICATION_TYPE_LIKE:
        return context.l10n.alertTitleNewLike;
      case notif.NotificationType.NOTIFICATION_TYPE_COMMENT:
        return context.l10n.alertTitleNewComment;
      case notif.NotificationType.NOTIFICATION_TYPE_MENTION:
        return context.l10n.alertTitleMention;
      case notif.NotificationType.NOTIFICATION_TYPE_REPLY:
        return context.l10n.alertTitleReply;
      case notif.NotificationType.NOTIFICATION_TYPE_FOLLOW:
        return context.l10n.alertTitleNewFollower;
      case notif.NotificationType.NOTIFICATION_TYPE_MESSAGE:
        return context.l10n.alertTitleNewMessage;
      case notif.NotificationType.NOTIFICATION_TYPE_SMART_MESSAGE:
        final smartType = (item.data['smart_message_type'] ?? '').trim();
        if (smartType.isNotEmpty) {
          return smartType
              .toLowerCase()
              .split('_')
              .where((part) => part.isNotEmpty)
              .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
              .join(' ');
        }
        return context.l10n.alertTitleNewMessage;
      case notif.NotificationType.NOTIFICATION_TYPE_VIDEO_READY:
        return context.l10n.alertTitleVideoReady;
      case notif.NotificationType.NOTIFICATION_TYPE_MILESTONE:
        return context.l10n.alertTitleMilestone;
      default:
        return context.l10n.alertTitleAlert;
    }
  }

  String _subtitleFor(BuildContext context, notif.Notification item) {
    final actor = _actorName(item);
    final body = item.body.trim();
    if (body.isNotEmpty) {
      return body;
    }
    if (item.type == notif.NotificationType.NOTIFICATION_TYPE_MESSAGE ||
        item.type == notif.NotificationType.NOTIFICATION_TYPE_SMART_MESSAGE) {
      final preview = (item.data['message_preview'] ?? '').trim();
      if (preview.isNotEmpty) return preview;
    }
    if (item.type == notif.NotificationType.NOTIFICATION_TYPE_FOLLOW) {
      return actor.isEmpty
          ? context.l10n.alertSubtitleNewFollowerNoActor
          : context.l10n.alertSubtitleNewFollowerActor(actor);
    }
    return actor.isEmpty
        ? context.l10n.alertSubtitleDefaultNoActor
        : context.l10n.alertSubtitleDefaultActor(actor);
  }

  String _timeAgo(int unixSeconds) {
    final created = DateTime.fromMillisecondsSinceEpoch(unixSeconds * 1000);
    final diff = DateTime.now().difference(created);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mins ago';
    if (diff.inHours < 24) return '${diff.inHours} hrs ago';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    final weeks = (diff.inDays / 7).floor();
    if (weeks < 5) return '$weeks w ago';
    final months = (diff.inDays / 30).floor();
    if (months < 12) return '$months mo ago';
    final years = (diff.inDays / 365).floor();
    return '$years y ago';
  }

  double _scaled(BuildContext context, double base) {
    final width = MediaQuery.sizeOf(context).width;
    final factor = width <= 360
        ? 0.92
        : width >= 430
        ? 1.04
        : 1.0;
    return base * factor;
  }

  SmartClientAction? _clientActionFor(
    ActionMetadata metadata,
    String actionId,
  ) {
    for (final action in metadata.clientActions) {
      if (action.key == actionId) return action;
    }
    return null;
  }

  ({Color background, Color text}) _actionColors(
    String actionId, {
    String? actionStyle,
  }) {
    final normalizedAction = actionId.trim().toUpperCase();
    final normalizedStyle = actionStyle?.trim().toLowerCase() ?? '';
    final destructive =
        normalizedStyle == 'destructive' ||
        normalizedAction == 'DENY_BID' ||
        normalizedAction == 'REJECT_BID';
    if (destructive) {
      return (
        background: const Color(0xFFF8D7DA),
        text: const Color(0xFFB02A37),
      );
    }
    if (normalizedAction == 'ACCEPT_BID') {
      return (background: const Color(0xFF28A745), text: Colors.white);
    }
    if (normalizedStyle == 'primary' || _isPrimaryAction(normalizedAction)) {
      return (background: const Color(0xFFF16D34), text: Colors.white);
    }
    return (background: const Color(0xFFFFF4EC), text: const Color(0xFFB45309));
  }

  bool _isPrimaryAction(String actionId) {
    switch (actionId) {
      case 'OPEN_CHAT':
      case 'OPEN_JOB':
      case 'OPEN_VIDEO':
      case 'OPEN_PROFILE':
      case 'ACKNOWLEDGE_HIRE':
      case 'ISSUE_HAPPY_CODE':
      case 'FETCH_HAPPY_CODE_FOR_POSTER':
      case 'OPEN_COMPLETE_JOB_WITH_CODE_SHEET':
      case 'OPEN_RATING_SHEET':
      case 'OPEN_RATING_DETAIL':
      case 'HIRE_BIDDER':
      case 'HIRE':
        return true;
      default:
        return false;
    }
  }

  static bool _looksLikeVideoPath(String pathOrName) {
    final p = pathOrName.toLowerCase();
    return p.endsWith('.mp4') ||
        p.endsWith('.mov') ||
        p.endsWith('.m4v') ||
        p.endsWith('.webm') ||
        p.endsWith('.mkv') ||
        p.endsWith('.avi');
  }

  static String _contentTypeFromPath(
    String pathOrName, {
    required bool isVideo,
  }) {
    if (!isVideo) return 'image/jpeg';
    final p = pathOrName.toLowerCase();
    if (p.endsWith('.mov')) return 'video/quicktime';
    if (p.endsWith('.webm')) return 'video/webm';
    return 'video/mp4';
  }

  static String _preferredExtensionForContentType(String contentType) {
    switch (contentType) {
      case 'image/jpeg':
        return '.jpg';
      case 'image/png':
        return '.png';
      case 'image/gif':
        return '.gif';
      case 'image/webp':
        return '.webp';
      case 'image/heic':
        return '.heic';
      case 'video/mp4':
        return '.mp4';
      case 'video/quicktime':
        return '.mov';
      case 'video/webm':
        return '.webm';
      default:
        return '';
    }
  }

  Widget _bidDecisionButton({
    required BuildContext context,
    required String label,
    required Color color,
    Color textColor = Colors.white,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 100,
      height: 32,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          onTap: onTap,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (label.toLowerCase() == 'accept') ...[
                    const Icon(
                      Iconsax.tick_circle_copy,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                  ] else if (label.toLowerCase() == 'deny') ...[
                    const Icon(
                      Iconsax.close_circle_copy,
                      size: 16,
                      color: Color(0xFFB02A37),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    label,
                    style: AppTypography.buttonMedium.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w700,
                      fontSize: _scaled(context, 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const selectedColor = Color(0xFFF16D34);
    const unselectedBorder = Color(0xFFAAAAAA);
    const unselectedText = Color(0xFF6C757D);
    final borderColor = isSelected ? selectedColor : unselectedBorder;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? selectedColor : unselectedText,
          ),
        ),
      ),
    );
  }
}

class _FollowerActionChipForAlert extends ConsumerStatefulWidget {
  const _FollowerActionChipForAlert({
    required this.userId,
    required this.displayName,
    required this.initiallyFollowed,
  });

  final String userId;
  final String displayName;
  final bool initiallyFollowed;

  @override
  ConsumerState<_FollowerActionChipForAlert> createState() =>
      _FollowerActionChipForAlertState();
}

class _FollowerActionChipForAlertState
    extends ConsumerState<_FollowerActionChipForAlert> {
  bool _isLoading = false;
  late bool _justFollowed;

  @override
  void initState() {
    super.initState();
    _justFollowed = widget.initiallyFollowed;
  }

  @override
  Widget build(BuildContext context) {
    final filled = !_justFollowed;
    final label = _justFollowed
        ? context.l10n.alertActionMessage
        : context.l10n.alertActionFollowBack;

    return SizedBox(
      width: 107,
      height: 30,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: _isLoading
              ? null
              : () async {
                  if (_justFollowed) {
                    // Go to chat
                    context.push(
                      AppRoutes.chat,
                      extra: {
                        'otherUserId': widget.userId,
                        'userName': widget.displayName,
                      },
                    );
                    return;
                  }
                  setState(() => _isLoading = true);
                  final repo = ref.read(profileRepositoryProvider);
                  final result = await repo.followUser(widget.userId);
                  if (!mounted) return;
                  setState(() {
                    _isLoading = false;
                    if (result.isSuccess) {
                      _justFollowed = true;
                    }
                  });
                  if (result.isSuccess) {
                    final currentUserId =
                        ref.read(authStateProvider).value?.user?.id ?? '';
                    if (currentUserId.isNotEmpty) {
                      final cache = ref.read(sqliteApiCacheServiceProvider);
                      await cache.invalidate(
                        namespace: ApiCachePolicies.viewerProfile.namespace,
                        userScope: '$currentUserId::${widget.userId}',
                      );
                      await cache.invalidate(
                        namespace:
                            ApiCachePolicies.currentUserProfile.namespace,
                        userScope: currentUserId,
                      );
                      ref.invalidate(followingProvider(currentUserId));
                    }
                    ref.invalidate(currentUserProfileProvider);
                    ref.invalidate(viewerProfileProvider(widget.userId));
                    ref.invalidate(followersProvider(widget.userId));
                  }
                },
          child: Container(
            decoration: BoxDecoration(
              color: filled ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.primary,
                width: filled ? 0 : 0.75,
              ),
            ),
            alignment: Alignment.center,
            child: _isLoading
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    label,
                    style: TextStyle(
                      color: filled ? Colors.white : AppColors.primary,
                      fontSize: 14,
                      fontFamily: 'Nunito Sans',
                      letterSpacing: 0.42,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
