import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';

class RemoveFollowerBottomSheet extends StatelessWidget {
  const RemoveFollowerBottomSheet({
    super.key,
    required this.username,
    required this.displayName,
    required this.avatarUrl,
    required this.onRemove,
    this.isFollowing = false,
  });

  final String username;
  final String displayName;
  final String? avatarUrl;
  final VoidCallback onRemove;
  final bool isFollowing;

  static Future<bool?> show(
    BuildContext context, {
    required String username,
    required String displayName,
    String? avatarUrl,
    required VoidCallback onRemove,
    bool isFollowing = false,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      useRootNavigator: true,
      builder: (ctx) => RemoveFollowerBottomSheet(
        username: username,
        displayName: displayName,
        avatarUrl: avatarUrl,
        onRemove: onRemove,
        isFollowing: isFollowing,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = isFollowing ? 'Unfollow?' : 'Remove Follower?';
    final message = isFollowing
        ? 'Are you sure you want to unfollow $username?'
        : 'Are you sure you want $username to be removed from your followers?';
    final buttonText = isFollowing ? 'Unfollow' : 'Remove';

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 11.60,
            offset: Offset(0, 1),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDragHandle(),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFE0E0E0),
                        image: avatarUrl != null && avatarUrl!.isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(avatarUrl!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: avatarUrl == null || avatarUrl!.isEmpty
                          ? Center(
                              child: Text(
                                displayName.isNotEmpty
                                    ? displayName[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey,
                                ),
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 14,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.w600,
                              height: 1.5,
                              letterSpacing: 0.42,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            message,
                            style: const TextStyle(
                              color: Color(0xFF495057),
                              fontSize: 12,
                              fontFamily: 'Nunito Sans',
                              fontWeight: FontWeight.normal,
                              height: 1.4,
                              letterSpacing: 0.60,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                const Divider(
                  color: Color(0xFFE9ECEF),
                  thickness: 1,
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context, true);
                      onRemove();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        buttonText,
                        style: const TextStyle(
                          color: Color(0xFFDC3545),
                          fontSize: 16,
                          fontFamily: 'Nunito Sans',
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                          letterSpacing: 0.32,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + AppSpacing.sm),
        ],
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Container(
        width: 32,
        height: 4,
        decoration: BoxDecoration(
          color: const Color(0xFF495057),
          borderRadius: BorderRadius.circular(100),
        ),
      ),
    );
  }
}
