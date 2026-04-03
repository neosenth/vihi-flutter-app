import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vihi_api/chat/v1/chat.pb.dart' as chatv1;
import 'package:vihi_api/user/v1/user.pb.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../../../chat/data/repositories/chat_repository.dart';
import '../../../interaction/data/repositories/share_link_repository.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/vihi_image.dart';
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
      useRootNavigator: true,
      builder: (ctx) =>
          ShareProfileBottomSheet(userId: userId, username: username),
    );
  }

  @override
  ConsumerState<ShareProfileBottomSheet> createState() =>
      _ShareProfileBottomSheetState();
}

class _ShareProfileBottomSheetState
    extends ConsumerState<ShareProfileBottomSheet> {
  final Set<String> _selectedUserIds = {};
  String? _resolvedProfileUrl;
  Future<String>? _profileUrlFuture;
  bool _isSendingToChats = false;
  bool _isPreparingLink = false;

  String _fallbackProfileUrl() {
    final config = ref.read(appConfigProvider);
    final baseUrl = config.shareLinkBaseUrl.endsWith('/')
        ? config.shareLinkBaseUrl.substring(
            0,
            config.shareLinkBaseUrl.length - 1,
          )
        : config.shareLinkBaseUrl;
    final encodedUsername = Uri.encodeComponent(widget.username.trim());
    return '$baseUrl/u/$encodedUsername';
  }

  Future<String> _getProfileUrl() async {
    if (_resolvedProfileUrl != null && _resolvedProfileUrl!.isNotEmpty) {
      return _resolvedProfileUrl!;
    }
    if (_profileUrlFuture != null) {
      return _profileUrlFuture!;
    }

    final future = () async {
      setState(() => _isPreparingLink = true);
      try {
        final result = await ref
            .read(shareLinkRepositoryProvider)
            .createProfileShortLink(widget.userId);
        _resolvedProfileUrl = result?.shortUrl ?? _fallbackProfileUrl();
        return _resolvedProfileUrl!;
      } finally {
        _profileUrlFuture = null;
        if (mounted) {
          setState(() => _isPreparingLink = false);
        }
      }
    }();
    _profileUrlFuture = future;
    return future;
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
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final profileUrl = await _getProfileUrl();
    await Clipboard.setData(ClipboardData(text: profileUrl));
    if (!mounted) return;
    Navigator.pop(context);
    messenger.showSnackBar(SnackBar(content: Text(l10n.linkCopied)));
  }

  Future<void> _shareGeneric() async {
    final l10n = context.l10n;
    final profileUrl = await _getProfileUrl();
    if (!mounted) return;
    Navigator.pop(context);
    await SharePlus.instance.share(
      ShareParams(text: profileUrl, subject: l10n.shareProfile),
    );
  }

  Future<void> _shareToWhatsApp() async {
    final profileUrl = await _getProfileUrl();
    final message = Uri.encodeComponent(profileUrl);
    final url = 'whatsapp://send?text=$message';
    if (!mounted) return;
    Navigator.pop(context);
    await SharePlus.instance.share(ShareParams(uri: Uri.parse(url)));
  }

  Future<void> _shareToWhatsAppStatus() async {
    final profileUrl = await _getProfileUrl();
    final message = Uri.encodeComponent(profileUrl);
    final url = 'whatsapp://send?text=$message';
    if (!mounted) return;
    Navigator.pop(context);
    await SharePlus.instance.share(ShareParams(uri: Uri.parse(url)));
  }

  Future<void> _shareToSnapchat() async {
    final l10n = context.l10n;
    final profileUrl = await _getProfileUrl();
    if (!mounted) return;
    Navigator.pop(context);
    await SharePlus.instance.share(
      ShareParams(text: profileUrl, subject: l10n.shareProfile),
    );
  }

  Future<void> _sendToSelected() async {
    if (_selectedUserIds.isEmpty || _isSendingToChats) return;

    final messenger = ScaffoldMessenger.of(context);
    final errorText = context.l10n.errorGeneric;
    setState(() => _isSendingToChats = true);
    final chatRepository = ref.read(chatRepositoryProvider);
    var sentCount = 0;

    try {
      for (final targetUserId in _selectedUserIds) {
        final conversationResult = await chatRepository.getOrCreateConversation(
          targetUserId,
        );
        final conversationId =
            conversationResult.data?.conversation.id.trim() ?? '';
        if (!conversationResult.isSuccess || conversationId.isEmpty) {
          continue;
        }

        final sendResult = await chatRepository.sendMessage(
          conversationId: conversationId,
          content: '',
          messageType: chatv1.MessageType.MESSAGE_TYPE_PROFILE_SHARE,
          profileShareUserId: widget.userId,
        );
        if (sendResult.isSuccess) {
          sentCount++;
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isSendingToChats = false);
      }
    }

    if (!mounted) return;
    Navigator.pop(context);
    if (sentCount > 0) {
      messenger.showSnackBar(
        SnackBar(content: Text('Profile shared in $sentCount chat(s)')),
      );
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(errorText)));
  }

  @override
  Widget build(BuildContext context) {
    final asyncUser = ref.watch(currentUserProfileProvider);
    final currentUserId = asyncUser.when(
      data: (u) => u?.id ?? '',
      loading: () => '',
      error: (_, _) => '',
    );

    final asyncFollowers = ref.watch(followersProvider(currentUserId));
    final asyncFollowing = ref.watch(followingProvider(currentUserId));

    final screenHeight = MediaQuery.of(context).size.height;
    final maxHeight = screenHeight * 0.7;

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
      padding: const EdgeInsets.only(top: 12, bottom: 16),
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: const Color(0xFFCED4DA),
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
      error: (_, _) => <PublicUser>[],
    );
    final following = asyncFollowing.when(
      data: (list) => list,
      loading: () => <PublicUser>[],
      error: (_, _) => <PublicUser>[],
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
              Icon(Iconsax.user_search_copy, size: 48, color: Colors.grey[300]),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'No followers or following yet',
                style: TextStyle(
                  fontFamily: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.fontFamily,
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
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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
          children: [
            for (var j = 0; j < rowUsers.length; j++) ...[
              _UserSelectableItem(
                user: rowUsers[j],
                isSelected: _selectedUserIds.contains(rowUsers[j].id),
                onTap: () => _toggleSelection(rowUsers[j].id),
              ),
              if (j < rowUsers.length - 1) const SizedBox(width: 48),
            ],
          ],
        ),
      );
      if (i + 3 < users.length) {
        rows.add(const SizedBox(height: 28));
      }
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows);
  }

  Widget _buildShareOptions() {
    final l10n = context.l10n;
    return IgnorePointer(
      ignoring: _isPreparingLink,
      child: Opacity(
        opacity: _isPreparingLink ? 0.6 : 1,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Color(0xFFE9ECEF), width: 1)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ShareOptionItem(
                label: l10n.whatsapp,
                onTap: _shareToWhatsApp,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Color(0xFF25D366),
                    shape: BoxShape.circle,
                  ),
                  child: Center(child: _buildWhatsAppIcon()),
                ),
              ),
              _ShareOptionItem(
                label: l10n.whatsappStatus,
                onTap: _shareToWhatsAppStatus,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Color(0xFF00E877),
                    shape: BoxShape.circle,
                  ),
                  child: Center(child: _buildWhatsAppStatusIcon()),
                ),
              ),
              _ShareOptionItem(
                label: l10n.snapchat,
                onTap: _shareToSnapchat,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFFC00),
                    shape: BoxShape.circle,
                  ),
                  child: Center(child: _buildSnapchatIcon()),
                ),
              ),
              _ShareOptionItem(
                label: l10n.copyLink,
                onTap: _copyLink,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE9ECEF),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Iconsax.link_1_copy,
                      color: Color(0xFF343A40),
                      size: 24,
                    ),
                  ),
                ),
              ),
              _ShareOptionItem(
                label: l10n.share,
                onTap: _shareGeneric,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE9ECEF),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Iconsax.share_copy,
                      color: Color(0xFF343A40),
                      size: 24,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWhatsAppIcon() {
    return CustomPaint(
      size: const Size(24, 24),
      painter: _WhatsAppIconPainter(),
    );
  }

  Widget _buildWhatsAppStatusIcon() {
    return const Icon(Icons.add, color: Colors.white, size: 24);
  }

  Widget _buildSnapchatIcon() {
    return CustomPaint(
      size: const Size(24, 24),
      painter: _SnapchatIconPainter(),
    );
  }

  Widget _buildBottomBar() {
    final l10n = context.l10n;
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 15,
        bottom: MediaQuery.of(context).padding.bottom + 15,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE9ECEF), width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _selectedUserIds.isNotEmpty && !_isSendingToChats
                  ? _sendToSelected
                  : null,
              child: Container(
                decoration: BoxDecoration(
                  color: _selectedUserIds.isNotEmpty && !_isSendingToChats
                      ? AppColors.primary
                      : AppColors.primary.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(100),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    if (_isSendingToChats) ...[
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ] else ...[
                      const Icon(
                        Iconsax.send_2_copy,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      _isSendingToChats ? 'Sending...' : l10n.send,
                      style: TextStyle(
                        fontFamily: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.fontFamily,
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
    final name = [
      user.firstName,
      user.lastName,
    ].where((s) => s.isNotEmpty).join(' ').trim();
    final displayName = name.isEmpty
        ? (user.username.isEmpty ? 'User' : user.username)
        : name;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFFDFE2E8),
                  shape: BoxShape.circle,
                  image: () {
                    final url = SafeUrl.sanitizeNetworkUrl(
                      user.avatarUrl.isNotEmpty ? user.avatarUrl : null,
                    );
                    return url != null
                        ? DecorationImage(
                            image: VihiImage.provider(url),
                            fit: BoxFit.cover,
                          )
                        : null;
                  }(),
                ),
                child: () {
                  final url = SafeUrl.sanitizeNetworkUrl(
                    user.avatarUrl.isNotEmpty ? user.avatarUrl : null,
                  );
                  if (url != null) return null;
                  return Center(
                    child: Text(
                      displayName.isNotEmpty
                          ? displayName[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                    ),
                  );
                }(),
              ),
              if (isSelected)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 82,
            child: Text(
              displayName,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.normal,
                color: Color(0xFF212529),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareOptionItem extends StatelessWidget {
  const _ShareOptionItem({
    required this.label,
    required this.onTap,
    required this.child,
  });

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
          child,
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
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

class _WhatsAppIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    canvas.drawCircle(center, radius, paint);

    final phonePath = Path();
    phonePath.moveTo(size.width * 0.35, size.height * 0.65);
    phonePath.quadraticBezierTo(
      size.width * 0.3,
      size.height * 0.5,
      size.width * 0.4,
      size.height * 0.4,
    );
    phonePath.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.35,
      size.width * 0.6,
      size.height * 0.4,
    );
    phonePath.quadraticBezierTo(
      size.width * 0.7,
      size.height * 0.5,
      size.width * 0.65,
      size.height * 0.65,
    );

    canvas.drawPath(phonePath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SnapchatIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    final path = Path();

    final centerX = size.width / 2;
    final centerY = size.height / 2;

    path.moveTo(centerX, centerY - size.height * 0.25);
    path.quadraticBezierTo(
      centerX + size.width * 0.35,
      centerY - size.height * 0.15,
      centerX + size.width * 0.3,
      centerY + size.height * 0.1,
    );
    path.lineTo(centerX + size.width * 0.4, centerY + size.height * 0.15);
    path.quadraticBezierTo(
      centerX + size.width * 0.25,
      centerY + size.height * 0.25,
      centerX,
      centerY + size.height * 0.3,
    );
    path.quadraticBezierTo(
      centerX - size.width * 0.25,
      centerY + size.height * 0.25,
      centerX - size.width * 0.4,
      centerY + size.height * 0.15,
    );
    path.lineTo(centerX - size.width * 0.3, centerY + size.height * 0.1);
    path.quadraticBezierTo(
      centerX - size.width * 0.35,
      centerY - size.height * 0.15,
      centerX,
      centerY - size.height * 0.25,
    );
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
