import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../providers/in_app_chat_notification_provider.dart';

/// Duration the banner stays visible before auto-dismissing.
const _kAutoDismissDuration = Duration(seconds: 2);

/// Duration of slide in/out animation.
const _kAnimationDuration = Duration(milliseconds: 250);

/// In-app banner shown when a new chat message arrives and the user is not on that chat screen.
/// Auto-dismisses after 2 seconds with a subtle slide animation. Tap opens the chat and clears the banner.
class InAppChatNotificationBanner extends ConsumerStatefulWidget {
  const InAppChatNotificationBanner({super.key});

  @override
  ConsumerState<InAppChatNotificationBanner> createState() =>
      _InAppChatNotificationBannerState();
}

class _InAppChatNotificationBannerState
    extends ConsumerState<InAppChatNotificationBanner> {
  bool _hasTriggeredHaptic = false;
  Timer? _dismissTimer;
  double _slideOffset = -1; // -1 = off top, 0 = visible
  String? _lastPendingKey; // restarts timer when pending changes
  bool _isExiting =
      false; // true while playing exit animation (don't re-trigger slide-in)

  @override
  void dispose() {
    _dismissTimer?.cancel();
    super.dispose();
  }

  void _startDismissTimer() {
    _dismissTimer?.cancel();
    _dismissTimer = Timer(_kAutoDismissDuration, () {
      _dismissTimer = null;
      if (!mounted) return;
      setState(() {
        _slideOffset = -1;
        _isExiting = true;
      });
      Future.delayed(_kAnimationDuration, () {
        if (mounted) {
          ref.read(inAppChatNotificationNotifierProvider.notifier).clear();
        }
        // _isExiting is reset when show becomes false in build
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final pending = ref.watch(inAppChatNotificationNotifierProvider);
    final lifecycle = ref.watch(appLifecycleStateProvider);

    final show = pending != null && lifecycle == AppLifecycleState.resumed;

    if (show) {
      final pendingKey = '${pending.conversationId}:${pending.senderId}';
      if (_slideOffset == 0 && _lastPendingKey != pendingKey) {
        _lastPendingKey = pendingKey;
        _startDismissTimer();
      }
      if (!_hasTriggeredHaptic) {
        _hasTriggeredHaptic = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          HapticFeedback.mediumImpact();
          SystemSound.play(SystemSoundType.click);
        });
      }
      // Only schedule slide-in when not exiting (avoid re-appearing during exit animation)
      if (_slideOffset == -1 && !_isExiting) {
        _lastPendingKey = '${pending.conversationId}:${pending.senderId}';
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _slideOffset == -1 && !_isExiting) {
            setState(() => _slideOffset = 0);
            _startDismissTimer();
          }
        });
      }
    } else {
      _dismissTimer?.cancel();
      _dismissTimer = null;
      _slideOffset = -1;
      _isExiting = false;
      _lastPendingKey = null;
      _hasTriggeredHaptic = false;
    }

    if (!show) return const SizedBox.shrink();

    final p = pending;
    return AnimatedSlide(
      offset: Offset(0, _slideOffset),
      duration: _kAnimationDuration,
      curve: Curves.easeOutCubic,
      child: Material(
        elevation: 4,
        color: Theme.of(context).colorScheme.surface,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: InkWell(
              onTap: () {
                _dismissTimer?.cancel();
                _dismissTimer = null;
                ref
                    .read(inAppChatNotificationNotifierProvider.notifier)
                    .clear();
                context.go(AppRoutes.chatWithUser(p.senderId));
              },
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                      child: Icon(
                        Icons.chat_bubble_outline,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.senderName,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            p.contentPreview,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface
                                      .withValues(alpha: 0.7),
                                ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      Icons.chevron_right,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
