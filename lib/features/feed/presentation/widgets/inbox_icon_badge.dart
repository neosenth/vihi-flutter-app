import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../providers/feed_providers.dart';

/// Inbox icon with unread badge (1–99+) on top-right.
class InboxIconBadge extends ConsumerWidget {
  const InboxIconBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(inboxTotalUnreadProvider);
    final display = unread > 99
        ? '99+'
        : (unread > 0 ? unread.toString() : null);
    return VihiIconPressable(
      onTap: () => context.push(AppRoutes.inbox),
      size: 44,
      tone: VihiPressableTone.inverse,
      expandChild: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Align(
            alignment: Alignment.center,
            child: Icon(
              Iconsax.send_2_copy,
              color: Colors.white,
              size: 28,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  offset: const Offset(0, 1),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          if (display != null)
            Positioned(
              top: 3,
              right: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                decoration: BoxDecoration(
                  color: context.colors.primary,
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: Text(
                  display,
                  style: TextStyle(
                    color: context.colors.textOnPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
