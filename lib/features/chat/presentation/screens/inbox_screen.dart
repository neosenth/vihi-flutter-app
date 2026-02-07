import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart';

import '../../../../app.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../providers/chat_providers.dart';

class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  // Tab state
  bool _isBidsSelected = true;

  // Search state
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Data
  final List<Map<String, dynamic>> _bidsMessages = [
    {
      'name': 'David K.',
      'message': 'I will be at your place...',
      'time': '2m',
      'avatarUrl': 'https://avatar.iran.liara.run/public/boy?username=david',
      'isOnline': true,
      'isActive': true,
    },
    {
      'name': 'Alexa',
      'message': 'Are you going to be there?',
      'time': '1hr',
      'avatarUrl': 'https://avatar.iran.liara.run/public/girl?username=alexa',
    },
    {
      'name': 'Marcus',
      'message': 'Thanks!',
      'time': '2hr',
      'avatarUrl': 'https://avatar.iran.liara.run/public/boy?username=marcus',
    },
    {
      'name': 'Shweta',
      'message': 'Are you available?',
      'time': '1d',
      'avatarUrl': 'https://avatar.iran.liara.run/public/girl?username=shweta',
    },
  ];

  final List<Map<String, dynamic>> _supportMessages = [
    {
      'name': 'Support Team',
      'message': 'How can we help with your order?',
      'time': '10m',
      'avatarUrl': 'https://avatar.iran.liara.run/public/job/operator/male',
      'isOnline': true,
    },
    {
      'name': 'Home Services Inc',
      'message': 'Your cleaning is scheduled.',
      'time': '3hr',
      'avatarUrl': 'https://avatar.iran.liara.run/public/job/doctor/female',
    },
    {
      'name': 'Tech Fixers',
      'message': 'Parts have arrived for your laptop.',
      'time': '1d',
      'avatarUrl': 'https://avatar.iran.liara.run/public/job/police/male',
    },
    {
      'name': 'Garden Pro',
      'message': 'Quote for landscaping updated.',
      'time': '2d',
      'avatarUrl': 'https://avatar.iran.liara.run/public/job/farmer/male',
    },
  ];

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
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final conversationsAsync = ref.watch(conversationsProvider);

    // Messages tab: use API conversations when available
    final bool useApiConversations = !_isBidsSelected;

    return buildBody(context, conversationsAsync, useApiConversations);
  }

  Widget buildBody(
    BuildContext context,
    AsyncValue<GetConversationsResponse> conversationsAsync,
    bool useApiConversations,
  ) {
    if (useApiConversations) {
      return conversationsAsync.when(
        data: (response) {
          final list = response.conversations;
          final filtered = list.where((c) {
            final name = _otherParticipantName(c).toLowerCase();
            final msg = (c.lastMessage?.content ?? '').toLowerCase();
            return name.contains(_searchQuery) || msg.contains(_searchQuery);
          }).toList();
          return _buildScaffold(context, _conversationsToListItems(filtered));
        },
        loading: () => _buildScaffold(context, []),
        error: (e, st) => _buildScaffold(context, _supportMessages),
      );
    }

    final currentList = _bidsMessages;
    final filteredList = currentList.where((msg) {
      final name = msg['name'].toString().toLowerCase();
      final message = msg['message'].toString().toLowerCase();
      return name.contains(_searchQuery) || message.contains(_searchQuery);
    }).toList();
    return _buildScaffold(context, filteredList);
  }

  String _otherParticipantName(Conversation c) {
    if (c.participants.isEmpty) return '';
    return c.participants.first.username;
  }

  List<Map<String, dynamic>> _conversationsToListItems(List<Conversation> list) {
    return list.map((c) {
      final other = c.participants.isNotEmpty ? c.participants.first : null;
      final last = c.lastMessage;
      final createdAt = last?.createdAt;
      final int? ms = createdAt != null ? createdAt.toInt() : null;
      return {
        'name': other?.username ?? 'Unknown',
        'message': last?.content ?? '',
        'time': _formatMessageTime(ms),
        'avatarUrl': (other != null && other.avatarUrl.isNotEmpty) ? other.avatarUrl : 'https://avatar.iran.liara.run/public',
        'conversationId': c.id,
        'otherUserId': other?.userId ?? '',
      };
    }).toList();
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

  Widget _buildScaffold(BuildContext context, List<Map<String, dynamic>> list) {

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_copy, color: AppColors.textPrimary),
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
                  prefixIcon: Icon(Iconsax.search_normal_copy, color: AppColors.textTertiary),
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

          const SizedBox(height: AppSpacing.md),

          // Custom Tab Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isBidsSelected = true;
                          _searchController
                              .clear(); // Clear search on tab switch
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: _isBidsSelected
                              ? AppColors.surface
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: _isBidsSelected
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Bids',
                          style: TextStyle(
                            color: _isBidsSelected
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isBidsSelected = false;
                          _searchController
                              .clear(); // Clear search on tab switch
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: !_isBidsSelected
                              ? AppColors.surface
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: !_isBidsSelected
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Messages',
                          style: TextStyle(
                            color: !_isBidsSelected
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Message List
          Expanded(
            child: list.isEmpty
                ? Center(child: Text(context.l10n.noChatsYet))
                : ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final msg = list[index];
                      final conversationId = msg['conversationId'] as String?;
                      final otherUserId = msg['otherUserId'] as String?;
                      return _buildMessageItem(
                        context,
                        name: msg['name'] as String,
                        message: msg['message'] as String,
                        time: msg['time'] as String,
                        avatarUrl: msg['avatarUrl'] as String,
                        isOnline: msg['isOnline'] as bool? ?? false,
                        isActive: msg['isActive'] as bool? ?? false,
                        conversationId: conversationId,
                        otherUserId: otherUserId,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageItem(
    BuildContext context, {
    required String name,
    required String message,
    required String time,
    required String avatarUrl,
    bool isOnline = false,
    bool isActive = false,
    String? conversationId,
    String? otherUserId,
  }) {
    return GestureDetector(
      onTap: () {
        context.push(
          AppRoutes.chat,
          extra: {
            'userName': name,
            'userAvatar': avatarUrl,
            if (conversationId != null) 'conversationId': conversationId,
            if (otherUserId != null) 'otherUserId': otherUserId,
          },
        );
      },
      child: Container(
        color: isActive
            ? AppColors.primary.withValues(alpha: 0.08)
            : Colors.transparent,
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
                          CircleAvatar(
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
                                  children: [
                                    Text(
                                      time,
                                      style: TextStyle(
                                        color: isActive
                                            ? AppColors.primary
                                            : AppColors.textSecondary,
                                        fontSize: 12,
                                        fontWeight: isActive
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    if (isActive) ...[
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
                            Text(
                              message,
                              style: TextStyle(
                                color: isActive
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                                fontWeight: isActive
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
      ),
    );
  }
}
