import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/util/safe_url.dart';
import '../../../../shared/widgets/vihi_image.dart';

/// Callback for remove/unfollow action. Can be sync or async (e.g. call API).
typedef OnRemoveCallback = FutureOr<void> Function();

class RemoveFollowerBottomSheet extends StatefulWidget {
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
  final OnRemoveCallback onRemove;
  final bool isFollowing;

  static Future<bool?> show(
    BuildContext context, {
    required String username,
    required String displayName,
    String? avatarUrl,
    required OnRemoveCallback onRemove,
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
  State<RemoveFollowerBottomSheet> createState() =>
      _RemoveFollowerBottomSheetState();
}

class _RemoveFollowerBottomSheetState extends State<RemoveFollowerBottomSheet> {
  bool _loading = false;

  Future<void> _handleTap() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final result = widget.onRemove();
      if (result is Future) await result;
      if (!mounted) return;
      Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isFollowing ? 'Unfollow?' : 'Remove Follower?';
    final message = widget.isFollowing
        ? 'Are you sure you want to unfollow ${widget.username}?'
        : 'Are you sure you want ${widget.username} to be removed from your followers?';
    final buttonText = widget.isFollowing ? 'Unfollow' : 'Remove';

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
                        image: () {
                          final url = SafeUrl.sanitizeNetworkUrl(
                            widget.avatarUrl,
                          );
                          return url != null
                              ? DecorationImage(
                                  image: VihiImage.provider(url),
                                  fit: BoxFit.cover,
                                  // Swallow transient load failures so they don't
                                  // reach the global error handler.
                                  onError: (exception, stackTrace) {},
                                )
                              : null;
                        }(),
                      ),
                      child: () {
                        final url = SafeUrl.sanitizeNetworkUrl(
                          widget.avatarUrl,
                        );
                        if (url != null) return null;
                        return Center(
                          child: Text(
                            widget.displayName.isNotEmpty
                                ? widget.displayName[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey,
                            ),
                          ),
                        );
                      }(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 14,
                              fontFamily: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.fontFamily,
                              fontWeight: FontWeight.w600,
                              height: 1.5,
                              letterSpacing: 0.42,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            message,
                            style: TextStyle(
                              color: Color(0xFF495057),
                              fontSize: 12,
                              fontFamily: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.fontFamily,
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
                const Divider(color: Color(0xFFE9ECEF), thickness: 1),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: _loading ? null : _handleTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: _loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFFDC3545),
                              ),
                            )
                          : Text(
                              buttonText,
                              style: TextStyle(
                                color: Color(0xFFDC3545),
                                fontSize: 16,
                                fontFamily: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.fontFamily,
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
          SizedBox(
            height: MediaQuery.of(context).padding.bottom + AppSpacing.sm,
          ),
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
