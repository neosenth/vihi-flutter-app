import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vihi/core/network/media_token_provider.dart';
import 'package:vihi/core/network/media_url.dart';
import 'package:vihi/features/notifications/presentation/providers/notification_providers.dart';
import 'package:vihi_api/content/v1/content.pb.dart' as contentv1;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;
import 'package:vihi_api/notification/v1/notification.pb.dart' as notification;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/cache/api_cache_policy.dart';
import '../../../../core/cache/sqlite_api_cache_service.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/router/chat_route_args.dart';
import '../../../../core/services/background_media_queue.dart';
import '../../../../core/util/compact_time_formatter.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../chat/presentation/widgets/dialogs/rating_dialog.dart';
import '../../../gig/data/repositories/gig_repository.dart';
import '../../../gig/presentation/providers/gig_providers.dart';
import '../../../profile/data/repositories/profile_repository.dart';
import '../../../profile/presentation/providers/current_user_profile_provider.dart';
import '../../../profile/presentation/providers/followers_following_provider.dart';
import '../../../profile/presentation/providers/viewer_profile_provider.dart';
import '../../../../shared/providers/auth_state_provider.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationListEntry {
  const _NotificationListEntry.header(this.heading) : item = null;
  const _NotificationListEntry.item(this.item) : heading = null;

  final String? heading;
  final notification.NotificationThread? item;

  bool get isHeader => heading != null;
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  late final ScrollController _scrollController;
  final Set<String> _actionInFlight = <String>{};
  bool _markSeenQueued = false;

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
      ref.read(notificationsNotifierProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationsNotifierProvider);
    final notifier = ref.read(notificationsNotifierProvider.notifier);
    final currentKeys = state.alerts.map(_actionKeyFor).toSet();
    _actionInFlight.removeWhere((key) => !currentKeys.contains(key));
    if (!_markSeenQueued && !state.isLoading && state.unreadCount > 0) {
      _markSeenQueued = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _markSeenQueued = false;
        if (!mounted) return;
        ref.read(notificationsNotifierProvider.notifier).markSeenOnView();
      });
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        automaticallyImplyLeading: false,
        centerTitle: true,
        toolbarHeight: kToolbarHeight,
        title: Text(
          context.l10n.notificationsTitle,
          style: context.appTypography.h6.copyWith(fontWeight: FontWeight.w600),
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
                    isSelected: state.filter == NotificationsFilter.all,
                    onTap: () => notifier.setFilter(NotificationsFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: context.l10n.alertsFilterQuotes,
                    isSelected: state.filter == NotificationsFilter.quotes,
                    onTap: () => notifier.setFilter(NotificationsFilter.quotes),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: context.l10n.alertsFilterLikes,
                    isSelected: state.filter == NotificationsFilter.likes,
                    onTap: () => notifier.setFilter(NotificationsFilter.likes),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: context.l10n.alertsFilterComments,
                    isSelected: state.filter == NotificationsFilter.comments,
                    onTap: () =>
                        notifier.setFilter(NotificationsFilter.comments),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: context.l10n.alertsFilterFollowers,
                    isSelected: state.filter == NotificationsFilter.followers,
                    onTap: () =>
                        notifier.setFilter(NotificationsFilter.followers),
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

  Widget _buildList(BuildContext context, NotificationsState state) {
    if (state.isLoading && state.alerts.isEmpty) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }
    if (state.alerts.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [SizedBox(height: 180)],
      );
    }
    final entries = _buildListEntries(state.alerts);
    final extraSpinner = state.isLoadingMore ? 1 : 0;
    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: entries.length + extraSpinner,
      itemBuilder: (context, index) {
        if (index >= entries.length) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        }
        final entry = entries[index];
        if (entry.isHeader) {
          return Padding(
            padding: EdgeInsets.only(top: index == 0 ? 0 : 12, bottom: 12),
            child: Text(
              entry.heading!,
              style: context.appTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.w400,
                color: AppColors.textPrimary,
                height: 1.2,
              ),
            ),
          );
        }
        final item = entry.item!;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: KeyedSubtree(
            key: ValueKey(item.id),
            child: _buildCard(context, state, item),
          ),
        );
      },
    );
  }

  Widget _buildCard(
    BuildContext context,
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final type = item.kind;
    if (type ==
            notification
                .NotificationKind
                .NOTIFICATION_KIND_GIG_QUOTE_RECEIVED ||
        type ==
            notification.NotificationKind.NOTIFICATION_KIND_GIG_QUOTE_OUTCOME ||
        type ==
            notification
                .NotificationKind
                .NOTIFICATION_KIND_GIG_QUOTA_REFUNDED) {
      return _buildQuoteCard(context, state, item);
    }
    if (_usesUnifiedActivityCard(item)) {
      return _buildActivityCard(context, state, item);
    }
    return _buildGenericCard(context, state, item);
  }

  Widget _buildActivityCard(
    BuildContext context,
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final trailing = _buildActivityTrailing(context, state, item);
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () => _handleAlertTap(item),
      child: Container(
        constraints: const BoxConstraints(minHeight: 81),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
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
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _openAvatarTarget(item),
              child: _leadingAvatar(state, item, radius: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text.rich(
                    _inlineMessageSpan(context, state, item),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: _scaled(context, 14),
                      fontFamily: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.fontFamily,
                      letterSpacing: 0.15,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 16), trailing],
          ],
        ),
      ),
    );
  }

  Widget _buildQuoteCard(
    BuildContext context,
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final quoteView = _quoteViewFor(state, item);
    final amount = quoteView != null
        ? quoteView.price.toInt().toString()
        : _metadataValue(item, 'amount');
    final rupeeAmount = amount.isNotEmpty ? '₹$amount' : '₹0';
    final isBestMatch = _metadataValue(item, 'best_match') == 'true';
    final quoteTitleStyle = context.appTypography.h4.copyWith(
      fontSize: _scaled(context, 15),
      fontWeight: FontWeight.w700,
      height: 1.1,
      color: const Color(0xFF1D1B20),
    );
    final quoteBodyStyle = context.appTypography.bodyLarge.copyWith(
      fontSize: _scaled(context, 14),
      color: AppColors.textPrimary,
      height: 1.2,
    );
    final quoteTimeStyle = context.appTypography.bodySmall.copyWith(
      fontSize: _scaled(context, 12),
      color: AppColors.textSecondary,
      height: 1.2,
    );

    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      onTap: () => _handleAlertTap(item),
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => _openProfileFromAlert(item),
              child: _avatar(state, item, radius: 30),
            ),
            const SizedBox(width: AppSpacing.sm + 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          _quoteTitleFor(context, item, quoteView),
                          style: quoteTitleStyle,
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
                            context.l10n.alertQuoteBestMatch,
                            style: TextStyle(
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
                    _quoteBodyFor(context, state, item),
                    style: quoteBodyStyle,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatCompactRelativeOrDateFromUnixSecondsForContext(
                      context,
                      item.createdAt.toInt(),
                    ),
                    style: quoteTimeStyle,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _buildQuoteActions(context, state, item),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            SizedBox(
              width: 58,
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
                  _thumbnail(state, item),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenericCard(
    BuildContext context,
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final headline = _headlineFor(item);
    final snippet = _snippetFor(item);
    final actionWidgets = _shouldHideActionWidgets(item)
        ? const <Widget>[]
        : _buildActionWidgets(context, item);
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg + 2),
      onTap: () => _handleAlertTap(item),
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
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _openAvatarTarget(item),
              child: _leadingAvatar(state, item, radius: _scaled(context, 22)),
            ),
            const SizedBox(width: AppSpacing.sm + 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (headline.isNotEmpty) ...[
                    Text(
                      headline,
                      style: context.appTypography.labelLarge.copyWith(
                        fontSize: _scaled(context, 16),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1D1B20),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text.rich(
                    _messageSpan(context, state, item),
                    style: context.appTypography.bodyMedium.copyWith(
                      fontSize: _scaled(context, 15),
                      color: AppColors.textPrimary,
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (snippet.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      '“$snippet”',
                      style: context.appTypography.bodyMedium.copyWith(
                        fontSize: _scaled(context, 14),
                        color: AppColors.textSecondary,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    _secondaryLine(item),
                    style: context.appTypography.bodySmall.copyWith(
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
            _thumbnail(state, item),
          ],
        ),
      ),
    );
  }

  Widget _avatar(
    NotificationsState state,
    notification.NotificationThread item, {
    required double radius,
  }) {
    final mediaToken = ref.watch(mediaTokenProvider);
    final rawAvatarUrl = _resolvedActorAvatarUrl(state, item);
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

  Widget _leadingAvatar(
    NotificationsState state,
    notification.NotificationThread item, {
    required double radius,
  }) {
    final previews = _presentationActors(item);
    if (previews.length < 2) {
      return _avatar(state, item, radius: radius);
    }
    final size = radius * 2;
    final overlap = radius * 0.9;
    final visiblePreviews = previews.take(3).toList(growable: false);
    return SizedBox(
      width: size + overlap,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var index = visiblePreviews.length - 1; index >= 0; index--)
            Positioned(
              left: index * overlap * 0.55,
              child: _previewAvatar(
                state,
                item,
                visiblePreviews[index],
                radius: radius * 0.72,
              ),
            ),
        ],
      ),
    );
  }

  Widget _previewAvatar(
    NotificationsState state,
    notification.NotificationThread item,
    notification.NotificationActor actor, {
    required double radius,
  }) {
    final mediaToken = ref.watch(mediaTokenProvider);
    final sanitized = SafeUrl.sanitizeNetworkUrl(
      _resolvedActorAvatarUrl(state, item, actor: actor),
    );
    final resolved = sanitized == null
        ? null
        : _resolveAlertMediaUrl(sanitized, mediaToken);
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white,
      child: CircleAvatar(
        radius: radius - 1.5,
        backgroundColor: AppColors.border,
        backgroundImage: resolved == null ? null : VihiImage.provider(resolved),
        child: resolved == null
            ? const Icon(Iconsax.user_copy, color: Colors.white, size: 16)
            : null,
      ),
    );
  }

  Widget _thumbnail(
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final mediaToken = ref.watch(mediaTokenProvider);
    final quoteView = _quoteViewFor(state, item);
    final contentView = _contentViewFor(state, item, quoteView: quoteView);
    final rawThumb = quoteView?.mediaUrl.trim().isNotEmpty == true
        ? quoteView!.mediaUrl.trim()
        : contentView?.thumbnailUrl.trim().isNotEmpty == true
        ? contentView!.thumbnailUrl.trim()
        : _metadataValue(item, 'thumbnail_url').isNotEmpty
        ? _metadataValue(item, 'thumbnail_url')
        : _metadataValue(item, 'video_thumbnail').isNotEmpty
        ? _metadataValue(item, 'video_thumbnail')
        : _metadataValue(item, 'thumbnail');
    final sanitizedThumb = SafeUrl.sanitizeNetworkUrl(rawThumb.trim());
    final thumb = sanitizedThumb == null
        ? null
        : _resolveAlertMediaUrl(sanitizedThumb, mediaToken);
    final hasOpenTarget =
        _contentIdFor(item, quoteView: quoteView).isNotEmpty ||
        item.gigId.trim().isNotEmpty;
    if (thumb == null) {
      final placeholder = ClipRRect(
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
      if (!hasOpenTarget) {
        return placeholder;
      }
      return GestureDetector(
        onTap: () => _openThumbnailTarget(item, quoteView: quoteView),
        child: placeholder,
      );
    }
    return GestureDetector(
      onTap: () => _openThumbnailTarget(item, quoteView: quoteView),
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
        style: context.appTypography.labelMedium.copyWith(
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
            style: context.appTypography.buttonMedium.copyWith(
              color: textColor,
              fontWeight: FontWeight.w700,
              fontSize: compact ? 14 : 13,
            ),
          ),
        ),
      ),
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

    if (_shouldPreferVideoTarget(item) && _contentIdFor(item).isNotEmpty) {
      await _openVideoFromAlert(item);
      return;
    }

    final targetType = item.target.type;
    switch (targetType) {
      case notification.NotificationTargetType.NOTIFICATION_TARGET_TYPE_GIG:
        await _openGigFromAlert(item);
        return;
      case notification.NotificationTargetType.NOTIFICATION_TARGET_TYPE_USER:
        await _openProfileFromAlert(item);
        return;
      case notification
          .NotificationTargetType
          .NOTIFICATION_TARGET_TYPE_CONVERSATION:
        await _openChatFromAlert(item);
        return;
      case notification.NotificationTargetType.NOTIFICATION_TARGET_TYPE_VIDEO:
        await _openVideoFromAlert(item);
        return;
      default:
        break;
    }

    if (item.conversationId.isNotEmpty) {
      await _openChatFromAlert(item);
      return;
    }
    if (item.gigId.isNotEmpty) {
      await _openGigFromAlert(item);
      return;
    }
    if (item.contentId.isNotEmpty) {
      await _openVideoFromAlert(item);
    }
  }

  Future<void> _followActorFromAlert(
    notification.NotificationThread item,
  ) async {
    final actorId = _actorIdFor(item);
    if (actorId.isEmpty) return;
    final repo = ref.read(profileRepositoryProvider);
    final result = await repo.followUser(actorId);
    if (!mounted) return;
    if (result.isSuccess) {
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
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.error ?? 'Follow failed')));
    }
  }

  void _invalidateGigViews(String gigId) {
    if (gigId.isEmpty) return;
    ref.invalidate(gigDetailProvider(gigId));
    ref.invalidate(gigQuotesProvider(gigId));
    ref.invalidate(myQuotesProvider);
    ref.invalidate(quoteQuotaProvider);
  }

  Future<void> _showRatingDialogForAlert(
    notification.NotificationThread item, [
    String? gigId,
  ]) async {
    await showDialog<void>(
      context: context,
      builder: (_) => RatingDialog(
        engineerName: _actorName(ref.read(notificationsNotifierProvider), item),
        onSubmit: (rating, review, attachments) async {
          await _submitAlertGigRating(
            item: item,
            gigId: gigId,
            rating: rating,
            review: review,
            attachments: attachments,
          );
        },
      ),
    );
  }

  Future<void> _submitAlertGigRating({
    required notification.NotificationThread item,
    String? gigId,
    required int rating,
    required String review,
    required List<XFile> attachments,
  }) async {
    final jid = (gigId ?? item.gigId.trim()).trim();
    if (jid.isEmpty) {
      throw Exception('No gig context found for rating');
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
        .read(gigRepositoryProvider)
        .submitRating(
          gigId: jid,
          score: rating,
          reviewText: review,
          photoUrls: photoUrls,
          videoUrls: videoUrls,
        );
    if (!result.isSuccess) {
      throw Exception(result.error ?? 'Failed to submit rating');
    }

    _invalidateGigViews(jid);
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
    final repo = ref.read(gigRepositoryProvider);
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

  Future<void> _openGigFromAlert(notification.NotificationThread item) async {
    final quoteView = _quoteViewFor(
      ref.read(notificationsNotifierProvider),
      item,
    );
    final gigId = quoteView?.gigId.trim().isNotEmpty == true
        ? quoteView!.gigId.trim()
        : item.gigId.trim().isNotEmpty
        ? item.gigId.trim()
        : item.target.id.trim();
    if (gigId.isEmpty) return;
    context.push(AppRoutes.gigDetailWith(gigId));
  }

  Future<void> _openVideoFromAlert(notification.NotificationThread item) async {
    final contentId = _contentIdFor(
      item,
      quoteView: _quoteViewFor(ref.read(notificationsNotifierProvider), item),
    );
    if (contentId.isEmpty) return;
    await ref.read(notificationsNotifierProvider.notifier).markAsRead(item.id);
    if (!mounted) return;
    context.push(AppRoutes.chatSharedVideoFeedWith(contentId));
  }

  Future<void> _openProfileFromAlert(
    notification.NotificationThread item,
  ) async {
    final userId = _actorIdFor(item).isNotEmpty
        ? _actorIdFor(item)
        : item.target.id.trim();
    if (userId.isEmpty) return;
    context.push(AppRoutes.viewProfileWithUser(userId));
  }

  Future<void> _openChatFromAlert(notification.NotificationThread item) async {
    final quoteView = _quoteViewFor(
      ref.read(notificationsNotifierProvider),
      item,
    );
    final conversationId = quoteView?.conversationId.trim().isNotEmpty == true
        ? quoteView!.conversationId.trim()
        : item.conversationId.trim().isNotEmpty
        ? item.conversationId.trim()
        : item.target.type ==
              notification
                  .NotificationTargetType
                  .NOTIFICATION_TARGET_TYPE_CONVERSATION
        ? item.target.id.trim()
        : '';
    final otherUserId = item.actor.userId.trim().isNotEmpty
        ? item.actor.userId.trim()
        : item.target.type ==
              notification.NotificationTargetType.NOTIFICATION_TARGET_TYPE_USER
        ? item.target.id.trim()
        : '';
    if ((conversationId.isNotEmpty || otherUserId.isNotEmpty) && mounted) {
      context.push(
        AppRoutes.chat,
        extra: ChatRouteArgs(
          conversationId: conversationId.isNotEmpty ? conversationId : null,
          otherUserId: otherUserId.isNotEmpty ? otherUserId : null,
          hintDisplayName: _actorName(
            ref.read(notificationsNotifierProvider),
            item,
          ),
          hintAvatarUrl:
              (_actorViewFor(
                    ref.read(notificationsNotifierProvider),
                    item,
                  )?.avatarUrl.trim().isNotEmpty ==
                  true)
              ? _actorViewFor(
                  ref.read(notificationsNotifierProvider),
                  item,
                )!.avatarUrl.trim()
              : item.actor.avatarUrl.trim().isNotEmpty
              ? item.actor.avatarUrl.trim()
              : null,
        ),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Chat is unavailable')));
  }

  String _actionKeyFor(notification.NotificationThread item) {
    return 'thread:${item.id}';
  }

  List<Widget> _buildActionWidgets(
    BuildContext context,
    notification.NotificationThread item,
  ) {
    final actions = <notification.NotificationAction>[];
    if (item.hasPrimaryAction() && _isActionEnabled(item.primaryAction)) {
      actions.add(item.primaryAction);
    }
    if (item.hasSecondaryAction() && _isActionEnabled(item.secondaryAction)) {
      actions.add(item.secondaryAction);
    }

    final widgets = <Widget>[];
    final actionKey = _actionKeyFor(item);
    final isBusy = _actionInFlight.contains(actionKey);
    for (final action in actions) {
      if (widgets.isNotEmpty) widgets.add(const SizedBox(width: 8));
      final label = action.label.trim().isNotEmpty
          ? action.label.trim()
          : _labelForAction(context, action.actionType);
      final colors = _actionColors(
        action.actionType,
        actionStyle: action.style,
      );
      widgets.add(
        _actionButton(
          label: label,
          color: colors.background,
          textColor: colors.text,
          onTap: isBusy ? () {} : () => _handleActionTap(item, action),
        ),
      );
    }

    if (isBusy) {
      if (widgets.isNotEmpty) widgets.add(const SizedBox(width: 8));
      widgets.add(
        const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    return widgets;
  }

  Widget _buildQuoteActions(
    BuildContext context,
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final quoteView = _quoteViewFor(state, item);
    if (quoteView?.state ==
        gigv1
            .QuoteNotificationViewState
            .QUOTE_NOTIFICATION_VIEW_STATE_REJECTED) {
      return const SizedBox.shrink();
    }
    if (quoteView?.state ==
            gigv1
                .QuoteNotificationViewState
                .QUOTE_NOTIFICATION_VIEW_STATE_WITHDRAWN &&
        _buildQuoteActionWidgets(context, state, item).isEmpty) {
      return const SizedBox.shrink();
    }
    final actionButtons = _buildQuoteActionWidgets(context, state, item);
    if (actionButtons.isEmpty) {
      return const SizedBox.shrink();
    }
    return Row(mainAxisSize: MainAxisSize.min, children: actionButtons);
  }

  bool _shouldHideActionWidgets(notification.NotificationThread item) {
    switch (item.kind) {
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_COMMENT:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_MENTION:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_REPLY:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_TRENDING:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_MILESTONE:
      case notification.NotificationKind.NOTIFICATION_KIND_VIDEO_WORKFLOW:
        return true;
      default:
        return false;
    }
  }

  bool _shouldPreferVideoTarget(notification.NotificationThread item) {
    switch (item.kind) {
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_COMMENT:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_MENTION:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_REPLY:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_TRENDING:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_MILESTONE:
      case notification.NotificationKind.NOTIFICATION_KIND_VIDEO_WORKFLOW:
        return true;
      default:
        return false;
    }
  }

  List<Widget> _buildQuoteActionWidgets(
    BuildContext context,
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final quoteView = _quoteViewFor(state, item);
    final isPending =
        quoteView?.state ==
        gigv1.QuoteNotificationViewState.QUOTE_NOTIFICATION_VIEW_STATE_PENDING;
    if (!isPending) {
      return const <Widget>[];
    }
    return <Widget>[
      _actionButton(
        label: 'View Quote',
        color: const Color(0xFFF16D34),
        onTap: () => _openGigFromAlert(item),
      ),
    ];
  }

  List<Widget> _buildFollowerActionWidgets(
    BuildContext context,
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    if (_isGroupedFollow(item)) {
      return const <Widget>[];
    }
    final actorView = _actorViewFor(state, item);
    if (actorView == null) {
      return _buildActionWidgets(context, item);
    }
    return [
      _actionButton(
        label: actorView.isFollowing
            ? context.l10n.alertActionMessage
            : context.l10n.alertActionFollowBack,
        color: const Color(0xFFF16D34),
        onTap: () async {
          if (actorView.isFollowing) {
            await _openChatFromAlert(item);
            return;
          }
          await _followActorFromAlert(item);
        },
      ),
    ];
  }

  String _labelForAction(
    BuildContext context,
    notification.NotificationActionType actionType,
  ) {
    switch (actionType) {
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_ACCEPT_QUOTE:
        return context.l10n.alertActionAccept;
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_REJECT_QUOTE:
        return context.l10n.alertActionDeny;
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_CHAT:
        return context.l10n.alertActionChat;
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_GIG:
        return context.l10n.alertActionOpen;
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_VIDEO:
        return context.l10n.alertActionView;
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_PROFILE:
        return context.l10n.alertActionProfile;
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_FOLLOW_BACK:
        return context.l10n.alertActionFollowBack;
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_RATING:
        return 'Rate';
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_ORDER:
        return 'Open';
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_QUOTES:
        return 'Quotes';
      case notification.NotificationActionType.NOTIFICATION_ACTION_TYPE_DISMISS:
        return 'Dismiss';
      default:
        return context.l10n.alertActionDefault;
    }
  }

  Future<void> _handleActionTap(
    notification.NotificationThread item,
    notification.NotificationAction action,
  ) async {
    await ref.read(notificationsNotifierProvider.notifier).markAsRead(item.id);
    if (!mounted) return;

    switch (action.actionType) {
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_ACCEPT_QUOTE:
        await _handleQuoteDecision(item, accept: true);
        return;
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_REJECT_QUOTE:
        await _handleQuoteDecision(item, accept: false);
        return;
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_CHAT:
        await _openChatFromAlert(item);
        return;
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_GIG:
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_QUOTES:
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_ORDER:
        await _openGigFromAlert(item);
        return;
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_VIDEO:
        await _openVideoFromAlert(item);
        return;
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_PROFILE:
        await _openProfileFromAlert(item);
        return;
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_FOLLOW_BACK:
        await _followActorFromAlert(item);
        return;
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_RATING:
        await _showRatingDialogForAlert(item, item.gigId);
        return;
      case notification.NotificationActionType.NOTIFICATION_ACTION_TYPE_DISMISS:
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_UNSPECIFIED:
        return;
    }
  }

  Future<void> _handleQuoteDecision(
    notification.NotificationThread item, {
    required bool accept,
  }) async {
    final actionKey = _actionKeyFor(item);
    if (_actionInFlight.contains(actionKey)) return;
    final quoteId = item.quoteId.trim();
    if (quoteId.isEmpty) {
      await _openGigFromAlert(item);
      return;
    }
    setState(() {
      _actionInFlight.add(actionKey);
    });
    final gigRepo = ref.read(gigRepositoryProvider);
    final result = accept
        ? await gigRepo.acceptQuote(quoteId: quoteId)
        : await gigRepo.rejectQuote(quoteId: quoteId);
    if (!mounted) return;
    setState(() {
      _actionInFlight.remove(actionKey);
    });
    if (!result.isSuccess) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.error ?? 'Action failed')));
      return;
    }
    final gigId = item.gigId.trim();
    if (gigId.isNotEmpty) {
      ref.invalidate(gigDetailProvider(gigId));
      ref.invalidate(gigQuotesProvider(gigId));
    }
    ref.invalidate(myQuotesProvider);
    ref.invalidate(quoteQuotaProvider);
    await ref
        .read(notificationsNotifierProvider.notifier)
        .refreshQuoteHydration([_quoteIdFor(item)]);
    if (!mounted) return;
    final settledMessage = accept ? 'Quote accepted' : 'Quote denied';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(settledMessage)));
  }

  ({Color background, Color text}) _actionColors(
    notification.NotificationActionType actionType, {
    notification.NotificationActionStyle? actionStyle,
  }) {
    final style =
        actionStyle ??
        notification
            .NotificationActionStyle
            .NOTIFICATION_ACTION_STYLE_UNSPECIFIED;
    if (style ==
            notification
                .NotificationActionStyle
                .NOTIFICATION_ACTION_STYLE_DESTRUCTIVE ||
        actionType ==
            notification
                .NotificationActionType
                .NOTIFICATION_ACTION_TYPE_REJECT_QUOTE) {
      return (
        background: const Color(0xFFF8D7DA),
        text: const Color(0xFFB02A37),
      );
    }
    if (actionType ==
        notification
            .NotificationActionType
            .NOTIFICATION_ACTION_TYPE_ACCEPT_QUOTE) {
      return (background: const Color(0xFF28A745), text: Colors.white);
    }
    if (style ==
            notification
                .NotificationActionStyle
                .NOTIFICATION_ACTION_STYLE_PRIMARY ||
        _isPrimaryAction(actionType)) {
      return (background: const Color(0xFFF16D34), text: Colors.white);
    }
    return (background: const Color(0xFFFFF4EC), text: const Color(0xFFB45309));
  }

  bool _isPrimaryAction(notification.NotificationActionType actionType) {
    switch (actionType) {
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_CHAT:
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_GIG:
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_VIDEO:
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_PROFILE:
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_FOLLOW_BACK:
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_RATING:
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_ORDER:
      case notification
          .NotificationActionType
          .NOTIFICATION_ACTION_TYPE_OPEN_QUOTES:
        return true;
      default:
        return false;
    }
  }

  bool _isActionEnabled(notification.NotificationAction action) {
    return !action.hasEnabled() || action.enabled;
  }

  bool _shouldShowFollowAction(
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    return !_isGroupedFollow(item) && _actorViewFor(state, item) != null;
  }

  Future<void> _openThumbnailTarget(
    notification.NotificationThread item, {
    gigv1.QuoteNotificationView? quoteView,
  }) async {
    final contentId = _contentIdFor(item, quoteView: quoteView);
    if (contentId.isNotEmpty) {
      await _openVideoFromAlert(item);
      return;
    }
    await _openGigFromAlert(item);
  }

  gigv1.QuoteNotificationView? _quoteViewFor(
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final quoteId = _quoteIdFor(item);
    if (quoteId.isEmpty) return null;
    return state.quoteViews[quoteId];
  }

  contentv1.NotificationContentView? _contentViewFor(
    NotificationsState state,
    notification.NotificationThread item, {
    gigv1.QuoteNotificationView? quoteView,
  }) {
    final contentId = _contentIdFor(item, quoteView: quoteView);
    if (contentId.isEmpty) return null;
    return state.contentViews[contentId];
  }

  userv1.NotificationActorView? _actorViewFor(
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final actorId = _actorIdFor(item);
    if (actorId.isEmpty) return null;
    return state.actorViews[actorId];
  }

  userv1.NotificationActorView? _actorViewForActor(
    NotificationsState state,
    notification.NotificationActor actor,
  ) {
    final actorId = actor.userId.trim();
    if (actorId.isEmpty) return null;
    return state.actorViews[actorId];
  }

  String _quoteIdFor(notification.NotificationThread item) {
    final quoteId = item.quoteId.trim();
    if (quoteId.isNotEmpty) return quoteId;
    return _metadataValue(item, 'quote_id');
  }

  String _actorIdFor(notification.NotificationThread item) {
    final actorId = item.actor.userId.trim();
    if (actorId.isNotEmpty) return actorId;
    return _metadataValue(item, 'actor_user_id');
  }

  String _metadataValue(notification.NotificationThread item, String key) {
    return item.metadata[key]?.trim() ?? '';
  }

  String _actorName(
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final actorView = _actorViewFor(state, item);
    final hydratedName = actorView?.displayName.trim() ?? '';
    if (hydratedName.isNotEmpty) return hydratedName;
    final displayName = item.actor.displayName.trim();
    if (displayName.isNotEmpty) return displayName;
    final protoName = item.actor.username.trim();
    if (protoName.isNotEmpty) return protoName;
    final fallback = _metadataValue(item, 'actor_display_name');
    if (fallback.isNotEmpty) return fallback;
    final senderDisplay = _metadataValue(item, 'sender_display_name');
    if (senderDisplay.isNotEmpty) return senderDisplay;
    final senderUsername = _metadataValue(item, 'sender_username');
    if (senderUsername.isNotEmpty) return senderUsername;
    return '';
  }

  String _notificationActorName(
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    return _resolvedActorName(state, item);
  }

  bool _usesUnifiedActivityCard(notification.NotificationThread item) {
    switch (item.kind) {
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_LIKE:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_COMMENT:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_MENTION:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_REPLY:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_TRENDING:
      case notification.NotificationKind.NOTIFICATION_KIND_SOCIAL_MILESTONE:
      case notification.NotificationKind.NOTIFICATION_KIND_VIDEO_WORKFLOW:
      case notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED:
        return true;
      default:
        return false;
    }
  }

  notification.NotificationPresentation _presentationFor(
    notification.NotificationThread item,
  ) {
    return item.hasPresentation()
        ? item.presentation
        : notification.NotificationPresentation();
  }

  List<notification.NotificationActor> _presentationActors(
    notification.NotificationThread item,
  ) {
    final presentation = _presentationFor(item);
    if (presentation.actorPreviews.isNotEmpty) {
      return presentation.actorPreviews;
    }
    if (item.actor.userId.trim().isNotEmpty ||
        item.actor.displayName.trim().isNotEmpty ||
        item.actor.username.trim().isNotEmpty) {
      return [item.actor];
    }
    return const <notification.NotificationActor>[];
  }

  List<String> _messageActorNames(
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final names = <String>[];
    final seen = <String>{};

    void addName(String value) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return;
      if (seen.add(trimmed)) {
        names.add(trimmed);
      }
    }

    final actors = _presentationActors(item);
    for (var index = 0; index < actors.length; index++) {
      final actor = actors[index];
      final resolved = _resolvedActorName(
        state,
        item,
        actor: actor,
        includeMetadataFallback: index == 0,
      );
      addName(resolved);
    }

    if (names.isEmpty) {
      addName(_notificationActorName(state, item));
    }

    return names;
  }

  String _headlineFor(notification.NotificationThread item) {
    final presentationHeadline = _presentationFor(item).headline.trim();
    if (presentationHeadline.isNotEmpty) return presentationHeadline;
    return item.title.trim();
  }

  String _snippetFor(notification.NotificationThread item) {
    final presentation = _presentationFor(item);
    if (presentation.hasSnippet()) {
      final snippet = presentation.snippet.trim();
      if (snippet.isNotEmpty) return snippet;
    }
    return '';
  }

  bool _isGroupedFollow(notification.NotificationThread item) {
    return item.kind ==
            notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED &&
        _presentationFor(item).groupedCount > 1;
  }

  String _quoteTitleFor(
    BuildContext context,
    notification.NotificationThread item,
    gigv1.QuoteNotificationView? quoteView,
  ) {
    switch (_presentationFor(item).messageKey.trim()) {
      case 'quote_received':
      case 'quote_outcome':
      case 'quote_quota_refunded':
        return context.l10n.alertTitleQuoteAlert;
    }
    final headline = _headlineFor(item);
    if (headline.isNotEmpty) return headline;
    final hydratedTitle = quoteView?.title.trim() ?? '';
    if (hydratedTitle.isNotEmpty) return hydratedTitle;
    return context.l10n.alertTitleQuoteAlert;
  }

  String _quoteBodyFor(
    BuildContext context,
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final presentation = _presentationFor(item);
    final actorName = _notificationActorName(state, item);
    switch (presentation.messageKey.trim()) {
      case 'quote_received':
        if (actorName.isNotEmpty) {
          return context.l10n.alertQuoteSubtitle(actorName);
        }
        return context.l10n.alertQuoteSubtitleFallback;
      case 'quote_outcome':
        return _metadataValue(item, 'quote_status') == 'accepted'
            ? context.l10n.alertQuoteOutcomeAccepted
            : context.l10n.alertQuoteOutcomeRejected;
      case 'quote_quota_refunded':
        return context.l10n.alertQuoteQuotaRefunded;
    }
    final threadBody = item.body.trim();
    if (threadBody.isNotEmpty) return threadBody;
    final quoteView = _quoteViewFor(state, item);
    final hydratedBody = quoteView?.body.trim() ?? '';
    if (hydratedBody.isNotEmpty) return hydratedBody;
    return '';
  }

  TextSpan _messageSpan(
    BuildContext context,
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final presentation = _presentationFor(item);
    final actorNames = _messageActorNames(state, item);
    final messageKey = presentation.messageKey.trim();
    final additionalActors = presentation.additionalActorCount;

    if (actorNames.isNotEmpty) {
      switch (messageKey) {
        case 'social_like':
          return _actorSummarySpan(
            context,
            actorNames,
            additionalActors: additionalActors,
            tail: context.l10n.alertTailLikedYourVideo,
          );
        case 'follow_received':
          return _actorSummarySpan(
            context,
            actorNames,
            additionalActors: additionalActors,
            tail: context.l10n.alertTailStartedFollowingYou,
          );
        case 'social_comment':
          return _actorSummarySpan(
            context,
            actorNames,
            additionalActors: additionalActors,
            tail: presentation.groupedCount > 1
                ? context.l10n.alertTailCommentedOnYourVideo
                : context.l10n.alertTailCommented,
          );
        case 'social_mention':
          return _actorSummarySpan(
            context,
            actorNames,
            additionalActors: additionalActors,
            tail: presentation.groupedCount > 1
                ? context.l10n.alertTailMentionedYouInComments
                : context.l10n.alertTailMentionedYou,
          );
        case 'social_reply':
          return _actorSummarySpan(
            context,
            actorNames,
            additionalActors: additionalActors,
            tail: presentation.groupedCount > 1
                ? context.l10n.alertTailRepliedToYourCommentGrouped
                : context.l10n.alertTailRepliedToYourComment,
          );
        case 'quote_received':
          return _actorSummarySpan(
            context,
            actorNames,
            additionalActors: additionalActors,
            tail: context.l10n.alertTailSentAQuote,
          );
        case 'social_trending':
          return _actorSummarySpan(
            context,
            actorNames,
            additionalActors: additionalActors,
            tail: context.l10n.alertTailSharedYourVideo,
          );
      }
    }

    final actor = _notificationActorName(state, item);
    if (actor.isNotEmpty &&
        item.kind ==
            notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED) {
      return TextSpan(
        children: [
          TextSpan(
            text: actor,
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          TextSpan(text: ' ${context.l10n.alertTailStartedFollowingYou}'),
        ],
      );
    }
    final generic = _genericMessageFor(context, item);
    if (generic.isNotEmpty) {
      return TextSpan(text: generic);
    }
    final fallback = item.body.trim().isNotEmpty ? item.body.trim() : 'Alert';
    return TextSpan(text: fallback);
  }

  String _genericMessageFor(
    BuildContext context,
    notification.NotificationThread item,
  ) {
    switch (_presentationFor(item).messageKey.trim()) {
      case 'social_like':
        return context.l10n.alertGenericLikedYourVideo;
      case 'follow_received':
        return context.l10n.alertGenericStartedFollowingYou;
      case 'social_comment':
        return _presentationFor(item).groupedCount > 1
            ? context.l10n.alertGenericCommentedOnYourVideo
            : context.l10n.alertGenericCommented;
      case 'social_mention':
        return _presentationFor(item).groupedCount > 1
            ? context.l10n.alertGenericMentionedYouInComments
            : context.l10n.alertGenericMentionedYou;
      case 'social_reply':
        return _presentationFor(item).groupedCount > 1
            ? context.l10n.alertGenericRepliedToYourCommentGrouped
            : context.l10n.alertGenericRepliedToYourComment;
      case 'quote_received':
        return context.l10n.alertGenericSentAQuote;
      case 'social_trending':
        return context.l10n.alertGenericSharedYourVideo;
      default:
        return '';
    }
  }

  TextSpan _inlineMessageSpan(
    BuildContext context,
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    final children = <InlineSpan>[_messageSpan(context, state, item)];
    final snippet = _snippetFor(item);
    if (snippet.isNotEmpty) {
      children.add(TextSpan(text: ' '));
      children.add(
        TextSpan(
          text: '“$snippet”',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: _scaled(context, 14),
            fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
            letterSpacing: 0.15,
            height: 1.25,
          ),
        ),
      );
    }
    children.add(TextSpan(text: ' '));
    children.add(
      TextSpan(
        text: _timeAgo(_activityTimestamp(item)),
        style: TextStyle(
          color: AppColors.textSecondary,
          fontSize: _scaled(context, 13),
          fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
          letterSpacing: 0.15,
          height: 1.25,
        ),
      ),
    );
    return TextSpan(children: children);
  }

  TextSpan _actorSummarySpan(
    BuildContext context,
    List<String> names, {
    required int additionalActors,
    required String tail,
  }) {
    if (names.isEmpty) {
      return TextSpan(text: tail.trimLeft());
    }
    final children = <InlineSpan>[
      TextSpan(
        text: names.first,
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
    ];
    if (names.length == 2 && additionalActors == 0) {
      children.add(TextSpan(text: ' ${context.l10n.alertActorAnd} '));
      children.add(
        TextSpan(
          text: names[1],
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      );
    } else if (names.length >= 2) {
      children.add(TextSpan(text: ', '));
      children.add(
        TextSpan(
          text: names[1],
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      );
      if (additionalActors > 0) {
        children.add(
          TextSpan(
            text:
                ' ${context.l10n.alertActorAnd} ${context.l10n.alertActorOthers(additionalActors)}',
          ),
        );
      } else if (names.length >= 3) {
        children.add(TextSpan(text: ' ${context.l10n.alertActorAnd} '));
        children.add(
          TextSpan(
            text: names[2],
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        );
      }
    } else if (additionalActors > 0) {
      children.add(
        TextSpan(
          text:
              ' ${context.l10n.alertActorAnd} ${context.l10n.alertActorOthers(additionalActors)}',
        ),
      );
    }
    children.add(TextSpan(text: ' $tail'));
    return TextSpan(children: children);
  }

  Widget? _buildActivityTrailing(
    BuildContext context,
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    if (_shouldShowFollowAction(state, item)) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: _buildFollowerActionWidgets(context, state, item),
      );
    }
    if (_shouldShowActivityThumbnail(state, item)) {
      return _thumbnail(state, item);
    }
    return null;
  }

  bool _shouldShowActivityThumbnail(
    NotificationsState state,
    notification.NotificationThread item,
  ) {
    if (item.kind ==
        notification.NotificationKind.NOTIFICATION_KIND_FOLLOW_RECEIVED) {
      return false;
    }
    final quoteView = _quoteViewFor(state, item);
    final contentView = _contentViewFor(state, item, quoteView: quoteView);
    if ((quoteView?.mediaUrl.trim().isNotEmpty ?? false) ||
        (contentView?.thumbnailUrl.trim().isNotEmpty ?? false)) {
      return true;
    }
    if (_metadataValue(item, 'thumbnail_url').isNotEmpty ||
        _metadataValue(item, 'video_thumbnail').isNotEmpty ||
        _metadataValue(item, 'thumbnail').isNotEmpty) {
      return true;
    }
    return _contentIdFor(item, quoteView: quoteView).isNotEmpty ||
        item.gigId.trim().isNotEmpty;
  }

  Future<void> _openAvatarTarget(notification.NotificationThread item) async {
    if (_isGroupedFollow(item)) {
      context.push(
        AppRoutes.followersFollowing,
        extra: {'initialTab': 'followers'},
      );
      return;
    }
    if (_presentationActors(item).length > 1) {
      await _handleAlertTap(item);
      return;
    }
    await _openProfileFromAlert(item);
  }

  int _activityTimestamp(notification.NotificationThread item) {
    final presentationTime = _presentationFor(item).lastActivityAt.toInt();
    if (presentationTime > 0) return presentationTime;
    final updatedAt = item.updatedAt.toInt();
    if (updatedAt > 0) return updatedAt;
    return item.createdAt.toInt();
  }

  String _secondaryLine(notification.NotificationThread item) {
    return formatCompactRelativeOrDateFromUnixSecondsForContext(
      context,
      _activityTimestamp(item),
    );
  }

  String _firstNonEmptyValue(String first, String second, [String third = '']) {
    final values = [first, second, third];
    for (final value in values) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) {
        return trimmed;
      }
    }
    return '';
  }

  List<_NotificationListEntry> _buildListEntries(
    List<notification.NotificationThread> alerts,
  ) {
    final entries = <_NotificationListEntry>[];
    String? currentHeading;
    for (final item in alerts) {
      final heading = _sectionHeadingFor(item);
      if (heading != currentHeading) {
        currentHeading = heading;
        entries.add(_NotificationListEntry.header(heading));
      }
      entries.add(_NotificationListEntry.item(item));
    }
    return entries;
  }

  String _sectionHeadingFor(notification.NotificationThread item) {
    final activityDate = DateTime.fromMillisecondsSinceEpoch(
      _activityTimestamp(item) * 1000,
    );
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final itemDay = DateTime(
      activityDate.year,
      activityDate.month,
      activityDate.day,
    );
    final diffDays = today.difference(itemDay).inDays;
    if (diffDays <= 0) {
      return context.l10n.alertSectionToday;
    }
    if (diffDays == 1) {
      return context.l10n.alertSectionYesterday;
    }
    if (diffDays < 7) {
      return context.l10n.alertSectionLast7Days;
    }
    return context.l10n.alertSectionOlder;
  }

  String _timeAgo(int unixSeconds) {
    return formatCompactRelativeOrDateFromUnixSecondsForContext(
      context,
      unixSeconds,
    );
  }

  String _notificationDisplayName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    final parts = trimmed.split(RegExp(r'\s+'));
    return parts.isEmpty ? '' : parts.first;
  }

  String _resolvedActorName(
    NotificationsState state,
    notification.NotificationThread item, {
    notification.NotificationActor? actor,
    bool includeMetadataFallback = true,
  }) {
    final source = actor ?? item.actor;
    final actorView = _actorViewForActor(state, source);
    final hydratedName = _notificationDisplayName(actorView?.displayName ?? '');
    if (hydratedName.isNotEmpty) return hydratedName;

    final displayName = _notificationDisplayName(source.displayName);
    if (displayName.isNotEmpty) return displayName;

    if (!includeMetadataFallback) return '';

    final primaryDisplayName = _notificationDisplayName(item.actor.displayName);
    if (primaryDisplayName.isNotEmpty) return primaryDisplayName;

    return _firstNonEmptyValue(
      _notificationDisplayName(_metadataValue(item, 'actor_display_name')),
      _notificationDisplayName(_metadataValue(item, 'sender_display_name')),
      _firstNonEmptyValue(
        item.actor.username.trim(),
        source.username.trim(),
        _firstNonEmptyValue(
          _metadataValue(item, 'actor_username'),
          _metadataValue(item, 'sender_username'),
          _metadataValue(item, 'follower_username'),
        ),
      ),
    );
  }

  String _resolvedActorAvatarUrl(
    NotificationsState state,
    notification.NotificationThread item, {
    notification.NotificationActor? actor,
  }) {
    final source = actor ?? item.actor;
    final actorView = _actorViewForActor(state, source);
    final hydratedAvatar = actorView?.avatarUrl.trim() ?? '';
    if (hydratedAvatar.isNotEmpty) return hydratedAvatar;

    final protoAvatar = source.avatarUrl.trim();
    if (protoAvatar.isNotEmpty) return protoAvatar;

    if (actor != null) return '';

    return _firstNonEmptyValue(
      _metadataValue(item, 'actor_avatar_url'),
      _metadataValue(item, 'sender_avatar_url'),
      _metadataValue(item, 'follower_avatar_url'),
    );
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

  String _contentIdFor(
    notification.NotificationThread item, {
    gigv1.QuoteNotificationView? quoteView,
  }) {
    final hydratedContentId = quoteView?.contentId.trim() ?? '';
    if (hydratedContentId.isNotEmpty) return hydratedContentId;
    final contentId = item.contentId.trim();
    if (contentId.isNotEmpty) return contentId;
    final metadataContentId = _metadataValue(item, 'content_id');
    if (metadataContentId.isNotEmpty) return metadataContentId;
    if (item.target.type ==
        notification.NotificationTargetType.NOTIFICATION_TARGET_TYPE_VIDEO) {
      return item.target.id.trim();
    }
    return '';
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
    final backgroundColor = isSelected ? AppColors.primary : AppColors.surface;
    final borderColor = isSelected
        ? AppColors.primary
        : AppColors.textTertiary.withValues(alpha: 0.9);
    final textColor = isSelected
        ? AppColors.textOnPrimary
        : AppColors.textSecondary;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Text(
            label,
            style: context.appTypography.bodySmall.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
              height: 1.1,
              letterSpacing: 0,
            ),
          ),
        ),
      ),
    );
  }
}
