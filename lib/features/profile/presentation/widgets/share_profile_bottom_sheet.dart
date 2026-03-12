import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../providers/current_user_profile_provider.dart';
import '../providers/followers_following_provider.dart';

class ShareProfileBottomSheet extends ConsumerStatefulWidget {
  const ShareProfileBottomSheet({
    super.key,
    required this.userId,
    required this.username,
  });

  final String userId;
  final String username;

  static Future<void> show(
    BuildContext context, {
    required String userId,
    required String username,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (ctx) => ShareProfileBottomSheet(
        userId: userId,
        username: username,
      ),
    );
  }

  @override
  ConsumerState<ShareProfileBottomSheet> createState() =>
      _ShareProfileBottomSheetState();
}

class _ShareProfileBottomSheetState
    extends ConsumerState<ShareProfileBottomSheet> {
  final Set<String> _selectedUserIds = {};
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  String _getProfileUrl() {
    final config = ref.read(appConfigProvider);
    return '${config.shareLinkBaseUrl}/viewProfile/${widget.userId}';
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedUserIds.contains(id)) {
        _selectedUserIds.remove(id);
      } else {
        _selectedUserIds.add(id);
      }
    });
  }

  Future<void> _copyLink() async {
    final profileUrl = _getProfileUrl();
    await Clipboard.setData(ClipboardData(text: profileUrl));
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.linkCopied)),
      );
    }
  }

  Future<void> _shareGeneric() async {
    final profileUrl = _getProfileUrl();
    Navigator.pop(context);
    await SharePlus.instance.share(
      ShareParams(
        text: profileUrl,
        subject: context.l10n.shareProfile,
      ),
    );
  }

  Future<void> _shareToWhatsApp() async {
    final profileUrl = _getProfileUrl();
    final message = Uri.encodeComponent(profileUrl);
    final url = 'whatsapp://send?text=$message';
    Navigator.pop(context);
    await SharePlus.instance.share(ShareParams(uri: Uri.parse(url)));
  }

  Future<void> _shareToWhatsAppStatus() async {
    final profileUrl = _getProfileUrl();
    final message = Uri.encodeComponent(profileUrl);
    final url = 'whatsapp://send?text=$message';
    Navigator.pop(context);
    await SharePlus.instance.share(ShareParams(uri: Uri.parse(url)));
  }

  Future<void> _shareToSnapchat() async {
    final profileUrl = _getProfileUrl();
    Navigator.pop(context);
    await SharePlus.instance.share(
      ShareParams(
        text: profileUrl,
        subject: context.l10n.shareProfile,
      ),
    );
  }

  void _sendToSelected() {
    Navigator.pop(context, {
      'selectedUserIds': _selectedUserIds.toList(),
      'message': _messageController.text,
    });
  }

  @override
  Widget build(BuildContext context) {
    final asyncUser = ref.watch(currentUserProfileProvider);
    final currentUserId = asyncUser.when(
      data: (u) => u?.id ?? '',
      loading: () => '',
      error: (_, __) => '',
    );

    final asyncFollowers = ref.watch(followersProvider(currentUserId));
    final asyncFollowing = ref.watch(followingProvider(currentUserId));

    final screenHeight = MediaQuery.of(context).size.height;
    final maxHeight = screenHeight * 0.75;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDragHandle(),
          Flexible(
            child: _buildUserList(
              asyncFollowers,
              asyncFollowing,
              currentUserId,
            ),
          ),
          _buildShareOptions(),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: const Color(0xFFE9ECEF),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildUserList(
    AsyncValue<List<PublicUser>> asyncFollowers,
    AsyncValue<List<PublicUser>> asyncFollowing,
    String currentUserId,
  ) {
    final followers = asyncFollowers.when(
      data: (list) => list,
      loading: () => <PublicUser>[],
      error: (_, __) => <PublicUser>[],
    );
    final following = asyncFollowing.when(
      data: (list) => list,
      loading: () => <PublicUser>[],
      error: (_, __) => <PublicUser>[],
    );

    final allUsersMap = <String, PublicUser>{};
    for (final user in followers) {
      if (user.id != currentUserId) {
        allUsersMap[user.id] = user;
      }
    }
    for (final user in following) {
      if (user.id != currentUserId) {
        allUsersMap[user.id] = user;
      }
    }
    final allUsers = allUsersMap.values.toList();

    final isLoading = asyncFollowers.isLoading || asyncFollowing.isLoading;

    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (allUsers.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Iconsax.user_search_copy,
                size: 48,
                color: Colors.grey[300],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'No followers or following yet',
                style: TextStyle(
                  fontFamily: 'Nunito Sans',
                  fontSize: 14,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: _buildUsersGrid(allUsers),
    );
  }

  Widget _buildUsersGrid(List<PublicUser> users) {
    final rows = <Widget>[];
    for (var i = 0; i < users.length; i += 3) {
      final rowUsers = users.skip(i).take(3).toList();
      rows.add(
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: rowUsers.map((user) {
            return Padding(
              padding: EdgeInsets.only(
                right: rowUsers.last != user ? AppSpacing.xxxl : 0,
              ),
              child: _UserSelectableItem(
                user: user,
                isSelected: _selectedUserIds.contains(user.id),
                onTap: () => _toggleSelection(user.id),
              ),
            );
          }).toList(),
        ),
      );
      if (i + 3 < users.length) {
        rows.add(const SizedBox(height: AppSpacing.xl));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rows,
    );
  }

  Widget _buildShareOptions() {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFE9ECEF), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ShareOptionItem(
            backgroundColor: const Color(0xFF25D366),
            label: l10n.whatsapp,
            onTap: _shareToWhatsApp,
            child: const Icon(Icons.chat, color: Colors.white, size: 24),
          ),
          _ShareOptionItem(
            backgroundColor: const Color(0xFF00E877),
            label: l10n.whatsappStatus,
            onTap: _shareToWhatsAppStatus,
            child: const Icon(Icons.add_circle_outline,
                color: Colors.white, size: 24),
          ),
          _ShareOptionItem(
            backgroundColor: const Color(0xFFFFFC00),
            label: l10n.snapchat,
            onTap: _shareToSnapchat,
            child: const Icon(Icons.snapchat, color: Colors.black, size: 24),
          ),
          _ShareOptionItem(
            backgroundColor: const Color(0xFFE9ECEF),
            label: l10n.copyLink,
            onTap: _copyLink,
            child:
                const Icon(Iconsax.link_1_copy, color: Colors.black54, size: 24),
          ),
          _ShareOptionItem(
            backgroundColor: const Color(0xFFE9ECEF),
            label: l10n.share,
            onTap: _shareGeneric,
            child:
                const Icon(Iconsax.share_copy, color: Colors.black54, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    final l10n = context.l10n;
    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.md,
        bottom: MediaQuery.of(context).padding.bottom + AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFE9ECEF), width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Write a message...',
              style: TextStyle(
                fontFamily: 'Nunito Sans',
                fontSize: 12,
                color: const Color(0xFF343A40),
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          GestureDetector(
            onTap: _selectedUserIds.isNotEmpty ? _sendToSelected : null,
            child: Container(
              decoration: BoxDecoration(
                color: _selectedUserIds.isNotEmpty
                    ? AppColors.primary
                    : AppColors.primary.withOpacity(0.5),
                borderRadius: BorderRadius.circular(100),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Iconsax.send_2_copy,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.send,
                    style: const TextStyle(
                      fontFamily: 'Nunito Sans',
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.normal,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserSelectableItem extends StatelessWidget {
  const _UserSelectableItem({
    required this.user,
    required this.isSelected,
    required this.onTap,
  });

  final PublicUser user;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = [user.firstName, user.lastName]
        .where((s) => s.isNotEmpty)
        .join(' ')
        .trim();
    final displayName =
        name.isEmpty ? (user.username.isEmpty ? 'User' : user.username) : name;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 82,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: const Color(0xFFDFE2E8),
                  backgroundImage: user.avatarUrl.isNotEmpty
                      ? NetworkImage(user.avatarUrl)
                      : null,
                  child: user.avatarUrl.isEmpty
                      ? Text(
                          displayName.isNotEmpty
                              ? displayName[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey,
                          ),
                        )
                      : null,
                ),
                if (isSelected)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              displayName,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Nunito Sans',
                fontSize: 12,
                fontWeight: FontWeight.normal,
                color: Color(0xFF212529),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareOptionItem extends StatelessWidget {
  const _ShareOptionItem({
    required this.backgroundColor,
    required this.label,
    required this.onTap,
    required this.child,
  });

  final Color backgroundColor;
  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
            ),
            child: Center(child: child),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Nunito Sans',
              fontSize: 12,
              fontWeight: FontWeight.normal,
              color: Color(0xFF212529),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
