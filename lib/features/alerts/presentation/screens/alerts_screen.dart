import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/notification/v1/notification.pb.dart' as notif;

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/models/action_metadata.dart';
import '../../../job/data/repositories/job_repository.dart';
import '../providers/notification_providers.dart';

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
    final theme = Theme.of(context);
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_copy, color: Colors.black),
          onPressed: () => context.go(AppRoutes.feed),
        ),
        title: Text(
          context.l10n.alerts,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const Divider(height: 1, thickness: 1, color: Color(0xFFCED4DA)),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _FilterChipButton(
                  label: 'All',
                  isSelected: state.filter == AlertsFilter.all,
                  onTap: () => notifier.setFilter(AlertsFilter.all),
                ),
                const SizedBox(width: 8),
                _FilterChipButton(
                  label: 'Bids',
                  isSelected: state.filter == AlertsFilter.bids,
                  onTap: () => notifier.setFilter(AlertsFilter.bids),
                ),
                const SizedBox(width: 8),
                _FilterChipButton(
                  label: 'Likes',
                  isSelected: state.filter == AlertsFilter.likes,
                  onTap: () => notifier.setFilter(AlertsFilter.likes),
                ),
                const SizedBox(width: 8),
                _FilterChipButton(
                  label: 'Comments',
                  minWidth: 93,
                  isSelected: state.filter == AlertsFilter.comments,
                  onTap: () => notifier.setFilter(AlertsFilter.comments),
                ),
              ],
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
        children: [
          const SizedBox(height: 180),
          Center(
            child: Text(
              context.l10n.noNotifications,
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          ),
        ],
      );
    }
    return ListView.separated(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: state.notifications.length + (state.isLoadingMore ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index >= state.notifications.length) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        }
        final item = state.notifications[index];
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
    return _buildGenericCard(context, item);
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

    return InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: () => _handleNotificationTap(item),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 4,
              offset: const Offset(0, 0),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _avatar(item, radius: 26),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Bid alert',
                        style: const TextStyle(
                          fontSize: 26,
                          height: 1,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1D1B20),
                        ),
                      ),
                      const Spacer(),
                      _pricePill(rupeeAmount),
                    ],
                  ),
                  const SizedBox(height: 2),
                  if (isBestMatch) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFED4C67), Color(0xFF5B6EE1)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Best match',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    '${_actorName(item)} has made a bid.',
                    style: const TextStyle(fontSize: 22, height: 1.1),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _timeAgo(item.createdAt.toInt()),
                    style: TextStyle(color: Colors.grey[600], fontSize: 21),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (isAccepted) ...[
                        const Icon(
                          Iconsax.tick_circle_copy,
                          color: Colors.green,
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Accepted',
                          style: TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _actionButton(
                          label: 'Chat',
                          color: const Color(0xFFF16D34),
                          onTap: () => _openChat(item),
                        ),
                      ] else if (isRejected) ...[
                        const Icon(
                          Iconsax.close_circle_copy,
                          color: Color(0xFFDC3545),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Denied',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ] else if (isPending) ...[
                        _actionButton(
                          label: 'Deny',
                          color: const Color(0xFFF8D7DA),
                          textColor: const Color(0xFFB02A37),
                          onTap: isBusy
                              ? () {}
                              : () => _handleBidDecision(item, accept: false),
                        ),
                        const SizedBox(width: 8),
                        _actionButton(
                          label: 'Accept',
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
                        const Icon(
                          Iconsax.tick_circle_copy,
                          color: Colors.green,
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Completed',
                          style: TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _thumbnail(item),
          ],
        ),
      ),
    );
  }

  Widget _buildGenericCard(BuildContext context, notif.Notification item) {
    final title = _titleFor(item);
    final subtitle = _subtitleFor(item);
    final actionWidgets = _buildActionWidgets(item);
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _handleNotificationTap(item),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE9ECEF)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _avatar(item, radius: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: Color(0xFF1D1B20),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(
                    _timeAgo(item.createdAt.toInt()),
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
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
    final avatarUrl = (item.actor.avatarUrl).trim();
    if (avatarUrl.isEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: Colors.grey.shade300,
        child: const Icon(Iconsax.user_copy, color: Colors.white),
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.grey.shade200,
      backgroundImage: CachedNetworkImageProvider(avatarUrl),
    );
  }

  Widget _thumbnail(notif.Notification item) {
    final thumb =
        item.data['thumbnail_url'] ??
        item.data['video_thumbnail'] ??
        item.data['thumbnail'] ??
        '';
    if (thumb.trim().isEmpty) return const SizedBox.shrink();
    return GestureDetector(
      onTap: () => _openVideoFromNotification(item),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 54,
          height: 74,
          child: CachedNetworkImage(
            imageUrl: thumb,
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => Container(color: Colors.grey.shade300),
          ),
        ),
      ),
    );
  }

  Widget _pricePill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFF4DA3FF)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF0A74DA),
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required Color color,
    Color textColor = Colors.white,
    required VoidCallback onTap,
  }) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w700,
              fontSize: 15,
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

    final targetType = item.target.type.trim().toLowerCase();
    if (targetType == 'job') {
      await _openJobFromNotification(context, item);
      return;
    }
    if (targetType == 'user') {
      final userId = item.target.id.trim();
      if (userId.isNotEmpty) {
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
    if (resource.isEmpty || resourceId.isEmpty) return false;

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
        final otherUserId = item.actor.userId.trim().isNotEmpty
            ? item.actor.userId.trim()
            : (item.data['userId'] ??
                      item.data['sender_id'] ??
                      item.data['senderId'] ??
                      '')
                  .trim();
        context.push(
          AppRoutes.chat,
          extra: {
            'conversationId': resourceId,
            if (otherUserId.isNotEmpty) 'otherUserId': otherUserId,
          },
        );
        return true;
      default:
        return false;
    }
  }

  String _deepLinkResourceId(Uri uri) {
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isEmpty) return '';
    return segments.last.trim();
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(accept ? 'Bid accepted' : 'Bid denied')),
    );
    await ref.read(alertsNotifierProvider.notifier).refresh();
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

  List<Widget> _buildActionWidgets(notif.Notification item) {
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
      final label = customLabel?.trim().isNotEmpty == true
          ? customLabel!.trim()
          : _labelForAction(actionId);
      final isPositive = actionId == 'ACCEPT_BID' || actionId == 'OPEN_CHAT';
      final color = isPositive
          ? const Color(0xFF28A745)
          : const Color(0xFFF8D7DA);
      final textColor = isPositive ? Colors.white : const Color(0xFFB02A37);
      actions.add(
        _actionButton(
          label: label,
          color: color,
          textColor: textColor,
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

  String _labelForAction(String actionId) {
    switch (actionId) {
      case 'ACCEPT_BID':
        return 'Accept';
      case 'DENY_BID':
        return 'Deny';
      case 'OPEN_CHAT':
        return 'Chat';
      case 'OPEN_JOB':
        return 'Open';
      case 'OPEN_VIDEO':
        return 'View';
      case 'OPEN_PROFILE':
        return 'Profile';
      default:
        return 'Action';
    }
  }

  Future<void> _handleActionTap(
    notif.Notification item,
    String actionId,
  ) async {
    final normalizedAction = actionId.trim().toUpperCase();
    switch (actionId) {
      case 'ACCEPT_BID':
        await _handleBidDecision(item, accept: true);
        return;
      case 'DENY_BID':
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
        if (conversationId.isNotEmpty)
          return 'vihi://chat/conversation/$conversationId';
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
    if (resource.isEmpty || resourceId.isEmpty) return false;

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
        final otherUserId = item.actor.userId.trim().isNotEmpty
            ? item.actor.userId.trim()
            : (item.data['userId'] ??
                      item.data['sender_id'] ??
                      item.data['senderId'] ??
                      '')
                  .trim();
        context.push(
          AppRoutes.chat,
          extra: {
            'conversationId': resourceId,
            if (otherUserId.isNotEmpty) 'otherUserId': otherUserId,
          },
        );
        return true;
      default:
        return false;
    }
  }

  String _actorName(notif.Notification item) {
    if (item.actor.username.isNotEmpty) return item.actor.username;
    if ((item.data['actor_username'] ?? '').isNotEmpty) {
      return item.data['actor_username']!;
    }
    return 'Someone';
  }

  String _titleFor(notif.Notification item) {
    final type = item.type;
    switch (type) {
      case notif.NotificationType.NOTIFICATION_TYPE_LIKE:
        return 'New Like';
      case notif.NotificationType.NOTIFICATION_TYPE_COMMENT:
        return 'New Comment';
      case notif.NotificationType.NOTIFICATION_TYPE_MENTION:
        return 'Mention';
      case notif.NotificationType.NOTIFICATION_TYPE_REPLY:
        return 'Reply';
      case notif.NotificationType.NOTIFICATION_TYPE_FOLLOW:
        return 'New Follower';
      case notif.NotificationType.NOTIFICATION_TYPE_MESSAGE:
        return 'New Message';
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
        return 'Smart Message';
      case notif.NotificationType.NOTIFICATION_TYPE_VIDEO_READY:
        return 'Video Ready';
      case notif.NotificationType.NOTIFICATION_TYPE_MILESTONE:
        return 'Milestone';
      default:
        return 'Alert';
    }
  }

  String _subtitleFor(notif.Notification item) {
    final actor = _actorName(item);
    if (item.body.isNotEmpty) {
      if (item.type == notif.NotificationType.NOTIFICATION_TYPE_COMMENT ||
          item.type == notif.NotificationType.NOTIFICATION_TYPE_REPLY) {
        return '$actor commented: "${item.body}"';
      }
      if (item.type == notif.NotificationType.NOTIFICATION_TYPE_LIKE) {
        return '$actor has liked your video.';
      }
      return item.body;
    }
    if (item.type == notif.NotificationType.NOTIFICATION_TYPE_FOLLOW) {
      return '$actor started following you.';
    }
    return '$actor sent an update.';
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
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.minWidth = 58,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final borderColor = isSelected
        ? AppColors.primary
        : const Color(0xFFAAAAAA);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minWidth: minWidth, minHeight: 27),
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
            color: isSelected ? AppColors.primary : const Color(0xFF6C757D),
          ),
        ),
      ),
    );
  }
}
