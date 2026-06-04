import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatpb;
import 'package:vihi_api/gig/v1/gig.pb.dart' as gigpb;

import '../../../../app.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../presence/presentation/providers/global_presence_providers.dart';
import '../../../first_use_assistance/presentation/widgets/first_use_nudge.dart';
import '../providers/inbox_state_notifier.dart';
import '../providers/presence_store.dart';
import '../../domain/presence_state.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../domain/inbox_workflow_summary_logic.dart';

class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  // Search state
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  static const String _presenceScopeId = 'inbox';
  List<String> _pendingPresenceUserIds = const <String>[];
  bool _presenceSyncScheduled = false;
  bool _presenceCallbacksEnabled = true;
  PresenceViewportDemandNotifier? _presenceViewportDemandNotifier;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _presenceCallbacksEnabled = false;
    _presenceViewportDemandNotifier = null;
    _pendingPresenceUserIds = const <String>[];
    _searchController.dispose();
    super.dispose();
  }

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

  @override
  Widget build(BuildContext context) {
    final mergedAsync = ref.watch(inboxMergedProvider);

    return mergedAsync.when(
      data: (merged) {
        final shareContentId = GoRouterState.of(
          context,
        ).uri.queryParameters['shareContentId'];
        final unreadCounts = merged.unreadCounts;
        final List<Map<String, dynamic>> listItems;
        if (merged.restoredListItems != null &&
            merged.restoredListItems!.isNotEmpty) {
          final filtered = merged.restoredListItems!.where((item) {
            final name = (item['name'] as String? ?? '').toLowerCase();
            final msg = (item['message'] as String? ?? '').toLowerCase();
            return name.contains(_searchQuery) || msg.contains(_searchQuery);
          }).toList();
          listItems = filtered;
        } else {
          final list = merged.sortedConversations;
          final overrides = merged.lastMessageOverrides;
          final filtered = list.where((c) {
            final name = _otherParticipantName(c).toLowerCase();
            final msg = (_lastContent(c, overrides)).toLowerCase();
            return name.contains(_searchQuery) || msg.contains(_searchQuery);
          }).toList();
          listItems = _conversationsToListItems(
            filtered,
            unreadCounts,
            overrides,
          );
        }
        return _buildScaffold(
          context,
          listItems,
          filter: merged.filter,
          unreadCounts: unreadCounts,
          isRefreshing: merged.isRefreshing,
          onRefresh: () =>
              ref.read(inboxStateNotifierProvider.notifier).refresh(),
          shareContentId: shareContentId,
        );
      },
      loading: () =>
          _buildScaffold(context, [], filter: InboxFilter.all, isLoading: true),
      error: (e, st) => _buildScaffoldWithError(context, e, st),
    );
  }

  String _lastContent(
    chatpb.Conversation c,
    Map<String, LastMessageDelta> overrides,
  ) {
    final delta = overrides[c.id];
    if (delta != null) return delta.content;
    return c.lastMessage.content;
  }

  Widget _buildScaffoldWithError(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  ) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Iconsax.arrow_left_2_copy,
            color: AppColors.textPrimary,
          ),
          onPressed: () => context.pop(),
        ),
        title: Text(
          context.l10n.inbox,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                context.l10n.couldNotLoadConversations,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                kDebugMode ? error.toString() : context.l10n.errorGeneric,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () {
                  ref.read(inboxStateNotifierProvider.notifier).refresh();
                },
                child: Text(context.l10n.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _otherParticipantName(chatpb.Conversation c) {
    if (c.participants.isEmpty) return '';
    final p = c.participants.first;
    return _participantDisplayName(
      p.firstName,
      p.lastName,
      p.username,
      p.userId,
    );
  }

  /// Prefer first name + last name; else username; else "User".
  String _participantDisplayName(
    String? firstName,
    String? lastName,
    String? username,
    String? userId,
  ) {
    final fullName = [
      firstName,
      lastName,
    ].where((s) => s != null && s.isNotEmpty).join(' ').trim();
    if (fullName.isNotEmpty) return fullName;
    if (username != null && username.isNotEmpty) return username;
    return 'User';
  }

  List<Map<String, dynamic>> _conversationsToListItems(
    List<chatpb.Conversation> list,
    Map<String, int> unreadCounts,
    Map<String, LastMessageDelta> overrides,
  ) {
    return list.map((c) {
      final other = c.participants.isNotEmpty ? c.participants.first : null;
      final delta = overrides[c.id];
      final String messageContent = delta?.content ?? c.lastMessage.content;
      final int? ms = delta != null
          ? delta.createdAt
          : (c.lastMessage.createdAt != 0
                ? c.lastMessage.createdAt.toInt()
                : null);
      return {
        'name': _participantDisplayName(
          other?.firstName,
          other?.lastName,
          other?.username,
          other?.userId,
        ),
        'message': messageContent,
        'time': _formatMessageTime(ms),
        'avatarUrl': SafeUrl.sanitizeNetworkUrl(other?.avatarUrl) ?? '',
        'conversationId': c.id,
        'otherUserId': other?.userId ?? '',
        ..._workflowSummaryFields(c),
      };
    }).toList();
  }

  Map<String, dynamic> _workflowSummaryFields(
    chatpb.Conversation conversation,
  ) {
    if (!conversation.hasWorkflowSummary()) {
      return const <String, dynamic>{};
    }
    final summary = conversation.workflowSummary;
    if (summary.liveWorkflowCount <= 0) {
      return const <String, dynamic>{};
    }
    return <String, dynamic>{
      'workflowLiveCount': summary.liveWorkflowCount,
      'workflowOngoingCount': summary.ongoingWorkflowCount,
      'workflowAttentionCount': summary.attentionWorkflowCount,
      'workflowTopState': summary.topWorkflowState.value,
      'workflowTopRequiresAttention': summary.topRequiresAttention,
      'workflowTopUpdatedAt': summary.topUpdatedAt.toInt(),
    };
  }

  String _formatMessageTime(int? ms) {
    if (ms == null || ms == 0) return '';
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}hr';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${(diff.inDays / 7).floor()}w';
  }

  Widget _buildScaffold(
    BuildContext context,
    List<Map<String, dynamic>> list, {
    required InboxFilter filter,
    bool isLoading = false,
    bool isRefreshing = false,
    Map<String, int> unreadCounts = const {},
    Future<void> Function()? onRefresh,
    String? shareContentId,
  }) {
    final totalUnread = unreadCounts.values.fold<int>(
      0,
      (sum, count) => sum + count,
    );
    final watchedUserIds = <String>[];
    for (final item in list) {
      final userId = (item['otherUserId'] as String? ?? '').trim();
      if (userId.isEmpty || watchedUserIds.contains(userId)) continue;
      watchedUserIds.add(userId);
    }
    final presenceIndexByUserId = <String, int>{
      for (var i = 0; i < watchedUserIds.length; i++) watchedUserIds[i]: i,
    };

    ref.watch(presenceViewportDemandProvider(_presenceScopeId));
    _capturePresenceViewportDemandNotifier();
    _schedulePresenceDemandSync(watchedUserIds);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Iconsax.arrow_left_2_copy,
            color: AppColors.textPrimary,
          ),
          onPressed: () => context.pop(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              context.l10n.inbox,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (totalUnread > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  totalUnread > 99 ? '99+' : totalUnread.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(30),
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: context.l10n.searchInbox,
                  hintStyle: TextStyle(color: AppColors.textTertiary),
                  prefixIcon: Icon(
                    Iconsax.search_normal_copy,
                    color: AppColors.textTertiary,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _InboxFilterChipButton(
                      label: context.l10n.inboxFilterAll,
                      selected: filter == InboxFilter.all,
                      onTap: () {
                        ref
                            .read(inboxStateNotifierProvider.notifier)
                            .setFilter(InboxFilter.all);
                      },
                    ),
                    const SizedBox(width: 10),
                    _InboxFilterChipButton(
                      label: context.l10n.inboxFilterUnread,
                      selected: filter == InboxFilter.unread,
                      onTap: () {
                        ref
                            .read(inboxStateNotifierProvider.notifier)
                            .setFilter(InboxFilter.unread);
                      },
                    ),
                    const SizedBox(width: 10),
                    _InboxFilterChipButton(
                      label: context.l10n.inboxFilterGigs,
                      selected: filter == InboxFilter.gigs,
                      onTap: () {
                        ref
                            .read(inboxStateNotifierProvider.notifier)
                            .setFilter(InboxFilter.gigs);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          FirstUseNudge(
            surfaceId: 'inbox_work_tracking',
            icon: Iconsax.message_copy,
            title: context.l10n.firstUseInboxNudgeTitle,
            body: context.l10n.firstUseInboxNudgeBody,
            margin: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.sm,
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // Message List
          Expanded(
            child: isLoading
                ? const _InboxListSkeleton()
                : RefreshIndicator(
                    onRefresh: onRefresh ?? () async {},
                    child: list.isEmpty
                        ? VihiScrollableEmptyState(
                            title: context.l10n.noChatsYet,
                            message: context.l10n.noChatsDescription,
                          )
                        : ListView.builder(
                            padding: EdgeInsets.zero,
                            itemCount: list.length,
                            itemBuilder: (context, index) {
                              final msg = list[index];
                              final conversationId =
                                  msg['conversationId'] as String?;
                              final otherUserId =
                                  msg['otherUserId'] as String? ?? '';
                              final unreadCount = conversationId != null
                                  ? (unreadCounts[conversationId] ?? 0)
                                  : 0;
                              final presenceIndex =
                                  presenceIndexByUserId[otherUserId];
                              return VisibilityDetector(
                                key: ValueKey(
                                  'inbox-presence-${conversationId ?? otherUserId}',
                                ),
                                onVisibilityChanged: (info) {
                                  if (presenceIndex == null) return;
                                  _setPresenceIndexVisible(
                                    presenceIndex,
                                    info.visibleFraction > 0.01,
                                  );
                                },
                                child: _InboxMessageItem(
                                  name: msg['name'] as String,
                                  message: msg['message'] as String,
                                  time: msg['time'] as String,
                                  avatarUrl: msg['avatarUrl'] as String,
                                  workflowPill: _InboxWorkflowPillData.fromMap(
                                    msg,
                                  ),
                                  otherUserId: otherUserId,
                                  conversationId: conversationId,
                                  unreadCount: unreadCount,
                                  shareContentId: shareContentId,
                                  onTap: () async {
                                    await context.push(
                                      AppRoutes.chat,
                                      extra: {
                                        'userName': msg['name'],
                                        'userAvatar': msg['avatarUrl'],
                                        'conversationId': ?conversationId,
                                        'otherUserId': otherUserId.isNotEmpty
                                            ? otherUserId
                                            : null,
                                        if (shareContentId != null &&
                                            shareContentId.isNotEmpty)
                                          'shareContentId': shareContentId,
                                      },
                                    );
                                    if (context.mounted) {
                                      ref
                                          .read(
                                            inboxStateNotifierProvider.notifier,
                                          )
                                          .refresh();
                                    }
                                  },
                                ),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _InboxListSkeleton extends StatelessWidget {
  const _InboxListSkeleton();

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonGroup(
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        itemCount: 7,
        itemBuilder: (context, index) => const VihiSkeletonConversationRow(),
      ),
    );
  }
}

/// Top-level helper so both [_InboxScreenState] and [_InboxMessageItem] can call
/// the same item rendering without a shared static method.
Widget _buildInboxMessageItem(
  BuildContext context, {
  required String name,
  required String message,
  required String time,
  required String avatarUrl,
  _InboxWorkflowPillData? workflowPill,
  bool isOnline = false,
  bool isActive = false,
  String? conversationId,
  String? otherUserId,
  int unreadCount = 0,
  String? shareContentId,
  VoidCallback? onTap,
}) {
  final hasUnread = unreadCount > 0;
  return VihiPressable(
    onTap:
        onTap ??
        () {
          final shareContentId = GoRouterState.of(
            context,
          ).uri.queryParameters['shareContentId'];
          context.push(
            AppRoutes.chat,
            extra: {
              'userName': name,
              'userAvatar': avatarUrl,
              'conversationId': ?conversationId,
              'otherUserId': ?otherUserId,
              if (shareContentId != null && shareContentId.isNotEmpty)
                'shareContentId': shareContentId,
            },
          );
        },
    decoration: BoxDecoration(
      color: hasUnread
          ? AppColors.primary.withValues(alpha: 0.06)
          : (isActive
                ? AppColors.primary.withValues(alpha: 0.08)
                : Colors.transparent),
    ),
    child: IntrinsicHeight(
      child: Row(
        children: [
          // Active Indicator Bar
          if (isActive)
            Container(width: 4, color: AppColors.primary)
          else
            const SizedBox(width: 4),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  // Avatar with Online Status
                  Stack(
                    children: [
                      avatarUrl.isNotEmpty
                          ? CircleAvatar(
                              radius: 28,
                              backgroundImage: VihiImage.provider(avatarUrl),
                            )
                          : CircleAvatar(
                              radius: 28,
                              backgroundColor: AppColors.divider,
                              child: Text(
                                name.isNotEmpty ? name[0].toUpperCase() : '?',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                      if (isOnline)
                        Positioned(
                          right: 2,
                          bottom: 2,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.surface,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.md),
                  // Text Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  time,
                                  style: TextStyle(
                                    color: (isActive || hasUnread)
                                        ? AppColors.primary
                                        : AppColors.textSecondary,
                                    fontSize: 12,
                                    fontWeight: (isActive || hasUnread)
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                                if (hasUnread) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 20,
                                      minHeight: 20,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      unreadCount > 99
                                          ? '99+'
                                          : unreadCount.toString(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ] else if (isActive) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            if (workflowPill != null) ...[
                              _InboxWorkflowPill(
                                label: workflowPill.label(context),
                                requiresAttention:
                                    workflowPill.topRequiresAttention,
                              ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              child: Text(
                                message,
                                style: TextStyle(
                                  color: (isActive || hasUnread)
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary,
                                  fontWeight: (isActive || hasUnread)
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  fontSize: 14,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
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
}

/// A single inbox row that reactively shows/hides the online presence dot
/// by watching [presenceForUserProvider] for the peer's userId.
class _InboxMessageItem extends ConsumerWidget {
  final String name;
  final String message;
  final String time;
  final String avatarUrl;
  final _InboxWorkflowPillData? workflowPill;
  final String otherUserId;
  final String? conversationId;
  final int unreadCount;
  final String? shareContentId;
  final VoidCallback? onTap;

  const _InboxMessageItem({
    required this.name,
    required this.message,
    required this.time,
    required this.avatarUrl,
    this.workflowPill,
    required this.otherUserId,
    this.conversationId,
    this.unreadCount = 0,
    this.shareContentId,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presence = otherUserId.isNotEmpty
        ? ref.watch(presenceForUserProvider(otherUserId))
        : const PresenceUnknown();
    final isOnline = presence is PresenceOnline;

    return _buildInboxMessageItem(
      context,
      name: name,
      message: message,
      time: time,
      avatarUrl: avatarUrl,
      workflowPill: workflowPill,
      isOnline: isOnline,
      conversationId: conversationId,
      otherUserId: otherUserId.isNotEmpty ? otherUserId : null,
      unreadCount: unreadCount,
      shareContentId: shareContentId,
      onTap: onTap,
    );
  }
}

class _InboxFilterChipButton extends StatelessWidget {
  const _InboxFilterChipButton({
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

class _InboxWorkflowPillData {
  const _InboxWorkflowPillData({
    required this.liveWorkflowCount,
    required this.ongoingWorkflowCount,
    required this.attentionWorkflowCount,
    required this.topWorkflowState,
    required this.topRequiresAttention,
  });

  final int liveWorkflowCount;
  final int ongoingWorkflowCount;
  final int attentionWorkflowCount;
  final gigpb.GigWorkflowState topWorkflowState;
  final bool topRequiresAttention;

  static _InboxWorkflowPillData? fromMap(Map<String, dynamic> data) {
    final liveWorkflowCount = (data['workflowLiveCount'] as num?)?.toInt() ?? 0;
    if (liveWorkflowCount <= 0) {
      return null;
    }
    final rawState = (data['workflowTopState'] as num?)?.toInt() ?? 0;
    return _InboxWorkflowPillData(
      liveWorkflowCount: liveWorkflowCount,
      ongoingWorkflowCount:
          (data['workflowOngoingCount'] as num?)?.toInt() ?? 0,
      attentionWorkflowCount:
          (data['workflowAttentionCount'] as num?)?.toInt() ?? 0,
      topWorkflowState:
          gigpb.GigWorkflowState.valueOf(rawState) ??
          gigpb.GigWorkflowState.GIG_WORKFLOW_STATE_UNSPECIFIED,
      topRequiresAttention:
          (data['workflowTopRequiresAttention'] as bool?) ?? false,
    );
  }

  String label(BuildContext context) {
    if (ongoingWorkflowCount > 1) {
      return context.l10n.inboxWorkflowActiveGigs(ongoingWorkflowCount);
    }
    switch (topWorkflowState) {
      case gigpb.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_HIRE:
        return context.l10n.inboxWorkflowQuoteAccepted;
      case gigpb.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_PRO_START:
        return context.l10n.inboxWorkflowHired;
      case gigpb.GigWorkflowState.GIG_WORKFLOW_STATE_AWAITING_START_APPROVAL:
        return context.l10n.inboxWorkflowStartRequested;
      case gigpb.GigWorkflowState.GIG_WORKFLOW_STATE_IN_PROGRESS:
        return context.l10n.inboxWorkflowInProgress;
      case gigpb.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETION_REQUESTED:
        return context.l10n.inboxWorkflowCompletionRequested;
      case gigpb.GigWorkflowState.GIG_WORKFLOW_STATE_COMPLETED:
        return context.l10n.inboxWorkflowReviewPending;
      case gigpb
          .GigWorkflowState
          .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_CLIENT:
      case gigpb
          .GigWorkflowState
          .GIG_WORKFLOW_STATE_CANCELLATION_REQUESTED_BY_PRO:
        return context.l10n.inboxWorkflowCancellationPending;
      default:
        return context.l10n.inboxWorkflowGigUpdate;
    }
  }
}

class _InboxWorkflowPill extends StatelessWidget {
  const _InboxWorkflowPill({
    required this.label,
    required this.requiresAttention,
  });

  final String label;
  final bool requiresAttention;

  @override
  Widget build(BuildContext context) {
    final background = requiresAttention
        ? AppColors.primary.withValues(alpha: 0.14)
        : AppColors.backgroundSecondary;
    final borderColor = requiresAttention
        ? AppColors.primary.withValues(alpha: 0.32)
        : AppColors.border;
    final textColor = requiresAttention
        ? AppColors.primaryDark
        : AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
