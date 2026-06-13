import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatv1;
import 'package:vihi_api/search/v1/search.pb.dart';

import '../../../../app.dart';
import '../../../../core/util/user_display_name.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/providers/auth_state_provider.dart';
import '../../../../shared/widgets/skeletons.dart';
import '../../../../shared/widgets/vihi_empty_state.dart';
import '../../../../shared/widgets/vihi_image.dart';
import '../../../chat/data/repositories/chat_repository.dart';
import '../../../chat/domain/chat_participant_helpers.dart';
import '../../../chat/domain/chat_user_display.dart';
import '../../../chat/presentation/providers/inbox_state_notifier.dart';
import '../../../feed/domain/feed_content.dart';
import '../../../search/data/repositories/search_repository.dart';
import '../../../search/domain/entities/discover_result_item.dart';
import '../../../search/domain/entities/user_search_result.dart';
import '../share/share_link_resolver.dart';
import '../share/share_targets_service.dart';

class UnifiedShareSheet extends ConsumerStatefulWidget {
  const UnifiedShareSheet({super.key, required this.item});

  final ShareableItem item;

  static Future<void> showForContent(
    BuildContext context, {
    required FeedContent video,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: true,
      builder: (_) => UnifiedShareSheet(
        item: ShareableItem.content(contentId: video.contentId),
      ),
    );
  }

  static Future<void> showForProfile(
    BuildContext context, {
    required String userId,
    required String username,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: true,
      builder: (_) => UnifiedShareSheet(
        item: ShareableItem.profile(userId: userId, username: username),
      ),
    );
  }

  @override
  ConsumerState<UnifiedShareSheet> createState() => _UnifiedShareSheetState();
}

class _UnifiedShareSheetState extends ConsumerState<UnifiedShareSheet> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  Timer? _debounce;
  final Map<String, _ShareRecipient> _selectedRecipientsById =
      <String, _ShareRecipient>{};
  String _query = '';
  int _searchGeneration = 0;
  bool _isSearching = false;
  bool _isResolvingLink = false;
  bool _isSendingRecipients = false;
  List<UserSearchResult> _searchResults = const [];
  List<NativeShareTarget> _nativeTargets = const [];

  late final ShareLinkResolver _shareLinkResolver;

  @override
  void initState() {
    super.initState();
    _shareLinkResolver = ref.read(
      shareLinkResolverFactoryProvider(widget.item),
    );
    _searchController.addListener(_handleQueryChanged);
    unawaited(_loadNativeTargets());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController
      ..removeListener(_handleQueryChanged)
      ..dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _handleQueryChanged() {
    final next = _searchController.text.trim();
    if (next == _query) {
      return;
    }
    setState(() {
      _query = next;
    });
    _debounce?.cancel();
    if (next.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = const [];
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 260), () {
      unawaited(_runSearch(next));
    });
  }

  Future<void> _loadNativeTargets() async {
    final targets = await ref
        .read(shareTargetsServiceProvider)
        .getShareTargets();
    if (!mounted) {
      return;
    }
    setState(() {
      _nativeTargets = targets.take(6).toList(growable: false);
    });
  }

  Future<void> _runSearch(String query) async {
    final generation = ++_searchGeneration;
    setState(() {
      _isSearching = true;
    });
    final currentUserId =
        ref.read(authStateProvider).value?.user?.id.trim() ?? '';
    final result = await ref
        .read(searchRepositoryProvider)
        .searchPage(
          query: query,
          pageSize: 12,
          types: const [SearchType.SEARCH_TYPE_USERS],
        );
    if (!mounted || generation != _searchGeneration) {
      return;
    }
    final users = <UserSearchResult>[];
    if (result.isSuccess && result.data != null) {
      for (final item in result.data!.items) {
        if (item is DiscoverResultUser) {
          if (item.user.id.trim() == currentUserId) {
            continue;
          }
          users.add(item.user);
        }
      }
    }
    setState(() {
      _isSearching = false;
      _searchResults = users;
    });
  }

  Future<String> _resolveShareUrl() async {
    if (!_isResolvingLink) {
      setState(() => _isResolvingLink = true);
    }
    try {
      return await _shareLinkResolver.resolve();
    } finally {
      if (mounted) {
        setState(() => _isResolvingLink = false);
      }
    }
  }

  Future<void> _copyLink() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final copiedMessage = context.l10n.linkCopied;
    final url = await _resolveShareUrl();
    await Clipboard.setData(ClipboardData(text: url));
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(copiedMessage)));
  }

  Future<void> _shareMore() async {
    final navigator = Navigator.of(context);
    final url = await _resolveShareUrl();
    navigator.pop();
    await SharePlus.instance.share(ShareParams(text: url));
  }

  Future<void> _shareToTarget(NativeShareTarget target) async {
    final navigator = Navigator.of(context);
    final shareTargetsService = ref.read(shareTargetsServiceProvider);
    final url = await _resolveShareUrl();
    navigator.pop();
    final didShare = await shareTargetsService.shareTextToTarget(
      packageName: target.packageName,
      text: url,
    );
    if (!didShare) {
      await SharePlus.instance.share(ShareParams(text: url));
    }
  }

  void _toggleRecipientSelection(_ShareRecipient recipient) {
    if (recipient.userId.isEmpty) {
      return;
    }
    if (_isSendingRecipients) {
      return;
    }

    final key = recipient.dedupeKey;
    if (key.isEmpty) {
      return;
    }

    setState(() {
      if (_selectedRecipientsById.containsKey(key)) {
        _selectedRecipientsById.remove(key);
      } else {
        _selectedRecipientsById[key] = recipient;
      }
    });
  }

  bool _isRecipientSelected(_ShareRecipient recipient) {
    return _selectedRecipientsById.containsKey(recipient.dedupeKey);
  }

  Future<void> _sendToSelectedRecipients() async {
    if (_selectedRecipientsById.isEmpty || _isSendingRecipients) {
      return;
    }

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final chatRepository = ref.read(chatRepositoryProvider);
    final genericError = context.l10n.errorGeneric;
    final recipients = _selectedRecipientsById.values.toList(growable: false);
    final note = _messageController.text.trim();

    setState(() {
      _isSendingRecipients = true;
    });

    try {
      int successCount = 0;
      String? firstError;

      for (final recipient in recipients) {
        String conversationId = recipient.conversationId?.trim() ?? '';
        if (conversationId.isEmpty) {
          final conversationResult = await chatRepository
              .getOrCreateConversation(recipient.userId);
          if (!conversationResult.isSuccess ||
              conversationResult.data == null) {
            firstError ??= conversationResult.error ?? genericError;
            continue;
          }
          conversationId = conversationResult.data!.conversation.id.trim();
        }

        final sendResult = await chatRepository.sendMessage(
          conversationId: conversationId,
          content: '',
          messageType: widget.item.kind == ShareableItemKind.content
              ? chatv1.MessageType.MESSAGE_TYPE_CONTENT_SHARE
              : chatv1.MessageType.MESSAGE_TYPE_PROFILE_SHARE,
          contentShareId: widget.item.kind == ShareableItemKind.content
              ? widget.item.contentId
              : null,
          profileShareUserId: widget.item.kind == ShareableItemKind.profile
              ? widget.item.userId
              : null,
        );

        if (!sendResult.isSuccess) {
          firstError ??= sendResult.error ?? genericError;
          continue;
        }

        // Attach the optional note as a follow-up text message so it renders
        // as its own bubble (the share bubble uses its text as the item label).
        if (note.isNotEmpty) {
          await chatRepository.sendMessage(
            conversationId: conversationId,
            content: note,
            messageType: chatv1.MessageType.MESSAGE_TYPE_TEXT,
          );
        }

        successCount += 1;
      }

      if (successCount == 0) {
        messenger.showSnackBar(
          SnackBar(content: Text(firstError ?? genericError)),
        );
        return;
      }

      container.invalidate(inboxStateNotifierProvider);
      container.invalidate(inboxMergedProvider);
      if (mounted) {
        navigator.pop();
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            successCount == 1 ? 'Message sent' : 'Messages sent separately',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSendingRecipients = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId =
        ref.watch(authStateProvider).value?.user?.id.trim() ?? '';
    final inboxAsync = ref.watch(inboxMergedProvider);
    final recentRecipients = inboxAsync.when(
      data: (data) => _recentRecipientsFromInbox(data, currentUserId),
      loading: () => const <_ShareRecipient>[],
      error: (_, _) => const <_ShareRecipient>[],
    );
    final filteredRecent = _filterRecentRecipients(recentRecipients, _query);
    final visibleRecipients = _query.isEmpty
        ? filteredRecent
        : _mergeSearchRecipients(filteredRecent, _searchResults, currentUserId);
    final hasRecipientSection =
        visibleRecipients.isNotEmpty || _query.isNotEmpty;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.86,
          ),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E1E),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _ShareSearchField(controller: _searchController),
                  ),
                  if (_isResolvingLink) ...[
                    const SizedBox(height: 10),
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                  if (hasRecipientSection) ...[
                    const SizedBox(height: 14),
                    if (_query.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _RecentRecipientsRow(
                          recipients: visibleRecipients,
                          onTap: _toggleRecipientSelection,
                          isDisabled: _isSendingRecipients,
                          isSelected: _isRecipientSelected,
                        ),
                      )
                    else
                      Flexible(
                        fit: FlexFit.loose,
                        child: ListView(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          children: [
                            _SearchResultsSection(
                              isSearching: _isSearching,
                              recipients: visibleRecipients,
                              onTap: _toggleRecipientSelection,
                              isDisabled: _isSendingRecipients,
                              isSelected: _isRecipientSelected,
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                  ] else
                    const SizedBox(height: 12),
                  // The Send button and the external apps picker are mutually
                  // exclusive: once recipients are selected the Send button
                  // replaces the apps row, keeping the sheet compact on small
                  // devices.
                  if (_selectedRecipientsById.isNotEmpty)
                    _SendSection(
                      controller: _messageController,
                      recipientCount: _selectedRecipientsById.length,
                      isSending: _isSendingRecipients,
                      onSend: _sendToSelectedRecipients,
                    )
                  else ...[
                    const Divider(color: Colors.white12, height: 1),
                    _ExternalShareTargetsRow(
                      nativeTargets: _nativeTargets,
                      onCopyLink: _copyLink,
                      onMore: _shareMore,
                      onNativeTargetTap: _shareToTarget,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

@immutable
class _ShareRecipient {
  const _ShareRecipient({
    required this.userId,
    required this.displayName,
    this.username,
    this.avatarUrl,
    this.conversationId,
  });

  final String userId;
  final String displayName;
  final String? username;
  final String? avatarUrl;
  final String? conversationId;

  String get dedupeKey => userId.trim();
}

List<_ShareRecipient> _recentRecipientsFromInbox(
  MergedInboxData data,
  String currentUserId,
) {
  final recipients = <_ShareRecipient>[];
  if (data.restoredListItems != null && data.restoredListItems!.isNotEmpty) {
    for (final item in data.restoredListItems!) {
      final userId = (item['otherUserId'] as String? ?? '').trim();
      if (userId.isEmpty) {
        continue;
      }
      recipients.add(
        _ShareRecipient(
          userId: userId,
          displayName: (item['name'] as String? ?? '').trim(),
          avatarUrl: (item['avatarUrl'] as String? ?? '').trim(),
          conversationId: (item['conversationId'] as String? ?? '').trim(),
        ),
      );
    }
    return _dedupeRecipients(recipients);
  }

  for (final conversation in data.sortedConversations) {
    final participant = otherParticipantForDirectChat(
      currentUserId,
      conversation.participants,
    );
    final userId = (participant?.userId ?? '').trim();
    if (userId.isEmpty) {
      continue;
    }
    recipients.add(
      _ShareRecipient(
        userId: userId,
        displayName: chatUserDisplayNameFromParticipant(participant!),
        username: participant.username.trim(),
        avatarUrl: participant.avatarUrl.trim(),
        conversationId: conversation.id.trim(),
      ),
    );
  }
  return _dedupeRecipients(recipients);
}

List<_ShareRecipient> _dedupeRecipients(List<_ShareRecipient> recipients) {
  final deduped = <String, _ShareRecipient>{};
  for (final recipient in recipients) {
    final key = recipient.dedupeKey;
    if (key.isEmpty || deduped.containsKey(key)) {
      continue;
    }
    deduped[key] = recipient;
  }
  return deduped.values.toList(growable: false);
}

List<_ShareRecipient> _filterRecentRecipients(
  List<_ShareRecipient> recipients,
  String query,
) {
  final trimmed = query.trim().toLowerCase();
  if (trimmed.isEmpty) {
    return recipients.take(12).toList(growable: false);
  }
  return recipients
      .where((recipient) {
        final haystack = [
          recipient.displayName,
          recipient.username ?? '',
        ].join(' ').toLowerCase();
        return haystack.contains(trimmed);
      })
      .toList(growable: false);
}

List<_ShareRecipient> _mergeSearchRecipients(
  List<_ShareRecipient> matchingRecent,
  List<UserSearchResult> searchResults,
  String currentUserId,
) {
  final merged = <_ShareRecipient>[];
  final seen = <String>{};
  for (final recipient in matchingRecent) {
    if (seen.add(recipient.dedupeKey)) {
      merged.add(recipient);
    }
  }
  for (final user in searchResults) {
    final key = user.id.trim();
    if (key.isEmpty || key == currentUserId.trim() || !seen.add(key)) {
      continue;
    }
    merged.add(
      _ShareRecipient(
        userId: user.id.trim(),
        displayName: userFullNameOrUsername(
          displayName: user.displayName,
          username: user.username,
        ),
        username: user.username.trim(),
        avatarUrl: user.avatarUrl?.trim(),
      ),
    );
  }
  return merged;
}

class _ShareSearchField extends StatelessWidget {
  const _ShareSearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: context.l10n.searchHint,
          hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Colors.white.withValues(alpha: 0.42),
          ),
          prefixIcon: Icon(
            Iconsax.search_normal_copy,
            color: Colors.white.withValues(alpha: 0.45),
            size: 20,
          ),
          filled: true,
          fillColor: const Color(0xFF2C2C2C),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: Colors.white.withValues(alpha: 0.18),
              width: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentRecipientsRow extends StatelessWidget {
  const _RecentRecipientsRow({
    required this.recipients,
    required this.onTap,
    required this.isDisabled,
    required this.isSelected,
  });

  final List<_ShareRecipient> recipients;
  final void Function(_ShareRecipient) onTap;
  final bool isDisabled;
  final bool Function(_ShareRecipient) isSelected;

  @override
  Widget build(BuildContext context) {
    if (recipients.isEmpty) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: recipients.length,
        separatorBuilder: (_, _) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final recipient = recipients[index];
          return _ShareRecipientChip(
            recipient: recipient,
            onTap: onTap,
            isDisabled: isDisabled,
            isSelected: isSelected(recipient),
          );
        },
      ),
    );
  }
}

class _SearchResultsSection extends StatelessWidget {
  const _SearchResultsSection({
    required this.isSearching,
    required this.recipients,
    required this.onTap,
    required this.isDisabled,
    required this.isSelected,
  });

  final bool isSearching;
  final List<_ShareRecipient> recipients;
  final void Function(_ShareRecipient) onTap;
  final bool isDisabled;
  final bool Function(_ShareRecipient) isSelected;

  @override
  Widget build(BuildContext context) {
    if (isSearching && recipients.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: _ShareRecipientsSkeleton(),
      );
    }
    if (recipients.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: VihiEmptyState(
          title: context.l10n.noPeopleFound,
          message: context.l10n.tryDifferentNameOrUsername,
          icon: Iconsax.user_search_copy,
          iconBackgroundColor: const Color(0x1AFFFFFF),
          iconColor: const Color(0x66FFFFFF),
          titleStyle: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
          messageStyle: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.peopleTabLabel,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        ...recipients.map(
          (recipient) => _SearchRecipientTile(
            recipient: recipient,
            onTap: onTap,
            isDisabled: isDisabled,
            isSelected: isSelected(recipient),
          ),
        ),
      ],
    );
  }
}

class _ShareRecipientsSkeleton extends StatelessWidget {
  const _ShareRecipientsSkeleton();

  @override
  Widget build(BuildContext context) {
    return VihiSkeletonGroup(
      tone: VihiSkeletonTone.dark,
      child: Column(
        children: List.generate(3, (index) {
          return Padding(
            padding: EdgeInsets.only(bottom: index == 2 ? 0 : 12),
            child: Row(
              children: const [
                VihiSkeletonAvatar(size: 44, tone: VihiSkeletonTone.dark),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      VihiSkeletonLine(
                        widthFactor: 0.58,
                        height: 14,
                        tone: VihiSkeletonTone.dark,
                      ),
                      SizedBox(height: 8),
                      VihiSkeletonLine(
                        widthFactor: 0.36,
                        height: 12,
                        tone: VihiSkeletonTone.dark,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                VihiSkeleton(
                  width: 24,
                  height: 24,
                  shape: BoxShape.circle,
                  tone: VihiSkeletonTone.dark,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _ShareRecipientChip extends StatelessWidget {
  const _ShareRecipientChip({
    required this.recipient,
    required this.onTap,
    required this.isDisabled,
    required this.isSelected,
  });

  final _ShareRecipient recipient;
  final void Function(_ShareRecipient) onTap;
  final bool isDisabled;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 82,
      child: InkWell(
        onTap: isDisabled ? null : () => onTap(recipient),
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _RecipientAvatar(
                recipient: recipient,
                radius: 34,
                isSelected: isSelected,
              ),
              const SizedBox(height: 8),
              Text(
                recipient.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchRecipientTile extends StatelessWidget {
  const _SearchRecipientTile({
    required this.recipient,
    required this.onTap,
    required this.isDisabled,
    required this.isSelected,
  });

  final _ShareRecipient recipient;
  final void Function(_ShareRecipient) onTap;
  final bool isDisabled;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isDisabled ? null : () => onTap(recipient),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            _RecipientAvatar(
              recipient: recipient,
              radius: 26,
              isSelected: isSelected,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipient.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if ((recipient.username ?? '').trim().isNotEmpty)
                    Text(
                      '@${recipient.username!.trim().replaceFirst(RegExp(r'^@'), '')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.white70),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecipientAvatar extends StatelessWidget {
  const _RecipientAvatar({
    required this.recipient,
    required this.radius,
    required this.isSelected,
  });

  final _ShareRecipient recipient;
  final double radius;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final safeUrl = SafeUrl.sanitizeNetworkUrl(recipient.avatarUrl);
    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: radius,
            backgroundColor: const Color(0xFF343A40),
            backgroundImage: safeUrl != null
                ? VihiImage.provider(safeUrl)
                : null,
            child: safeUrl == null
                ? Text(
                    recipient.displayName.isNotEmpty
                        ? recipient.displayName.characters.first.toUpperCase()
                        : '?',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white70,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : null,
          ),
          if (isSelected)
            Positioned(
              right: -1,
              bottom: -1,
              child: Container(
                width: radius <= 28 ? 18 : 20,
                height: radius <= 28 ? 18 : 20,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF1E1E1E), width: 2),
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 12),
              ),
            ),
        ],
      ),
    );
  }
}

class _SendSection extends StatelessWidget {
  const _SendSection({
    required this.controller,
    required this.recipientCount,
    required this.isSending,
    required this.onSend,
  });

  final TextEditingController controller;
  final int recipientCount;
  final bool isSending;
  final Future<void> Function() onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        14 + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: controller,
            enabled: !isSending,
            minLines: 1,
            maxLines: 3,
            textInputAction: TextInputAction.newline,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: context.l10n.writeAMessageHint,
              hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.42),
              ),
              filled: true,
              fillColor: const Color(0xFF2C2C2C),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.18),
                  width: 1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: isSending ? null : () => unawaited(onSend()),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: const Color(0xFF3A3A3A),
                foregroundColor: Colors.white,
                disabledForegroundColor: Colors.white54,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: isSending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      recipientCount <= 1
                          ? context.l10n.send
                          : 'Send Separately',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExternalShareTargetsRow extends StatelessWidget {
  const _ExternalShareTargetsRow({
    required this.nativeTargets,
    required this.onCopyLink,
    required this.onMore,
    required this.onNativeTargetTap,
  });

  final List<NativeShareTarget> nativeTargets;
  final Future<void> Function() onCopyLink;
  final Future<void> Function() onMore;
  final Future<void> Function(NativeShareTarget target) onNativeTargetTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 128 + MediaQuery.of(context).padding.bottom,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 12,
          bottom: 12 + MediaQuery.of(context).padding.bottom,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ShareAppButton(
              icon: Iconsax.link_1_copy,
              label: context.l10n.copyLinkLabel,
              color: const Color(0xFF3A3A3A),
              onTap: () => unawaited(onCopyLink()),
            ),
            for (final target in nativeTargets) ...[
              const SizedBox(width: 16),
              Builder(
                builder: (context) {
                  final spec = shareTargetVisualSpecFor(target);
                  return _ShareAppButton(
                    icon: spec.icon,
                    iconBytes: target.iconBytes,
                    label: spec.label,
                    color: spec.color,
                    onTap: () => unawaited(onNativeTargetTap(target)),
                  );
                },
              ),
            ],
            const SizedBox(width: 16),
            _ShareAppButton(
              icon: Iconsax.more_copy,
              label: context.l10n.moreShareLabel,
              color: const Color(0xFF3A3A3A),
              onTap: () => unawaited(onMore()),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareAppButton extends StatelessWidget {
  const _ShareAppButton({
    this.icon,
    this.iconBytes,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData? icon;
  final Uint8List? iconBytes;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: iconBytes != null
                    ? ClipOval(
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Image.memory(
                            iconBytes!,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.medium,
                          ),
                        ),
                      )
                    : Icon(
                        icon ?? Iconsax.share_copy,
                        color: Colors.white,
                        size: 22,
                      ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
