import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../chat/domain/presence_state.dart';

class PresenceStatusText extends StatelessWidget {
  const PresenceStatusText({
    super.key,
    required this.presence,
    this.style,
    this.showDot = false,
  });

  final PresenceState presence;
  final TextStyle? style;
  final bool showDot;

  static bool isVisible(PresenceState presence) => presence is! PresenceUnknown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (presence) {
      case PresenceOnline():
        final textStyle =
            style ??
            TextStyle(
              fontFamily: AppTypography.bodyFontFamily,
              color: AppColors.success,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            );
        if (!showDot) {
          return Text(l10n.chatPeerOnline, style: textStyle);
        }
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(child: Text(l10n.chatPeerOnline, style: textStyle)),
          ],
        );
      case PresenceLastSeen(:final at):
        return Text(
          l10n.chatPeerLastSeen(_relativeTime(at)),
          style:
              style ??
              TextStyle(
                fontFamily: AppTypography.bodyFontFamily,
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      case PresenceUnknown():
        return const SizedBox.shrink();
    }
  }

  static String _relativeTime(DateTime at) {
    final diff = DateTime.now().difference(at);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) {
      final minutes = diff.inMinutes;
      return '$minutes min ago';
    }
    if (diff.inHours < 24) {
      final hours = diff.inHours;
      return '$hours hr ago';
    }
    final days = diff.inDays;
    return '$days day${days == 1 ? '' : 's'} ago';
  }
}
