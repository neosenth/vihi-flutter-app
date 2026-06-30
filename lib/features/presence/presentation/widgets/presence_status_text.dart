import 'package:flutter/material.dart';

import '../../../../core/constants/app_typography.dart';
import '../../../../core/theme/vihi_colors.dart';
import '../../../../core/util/compact_time_formatter.dart';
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
    final colors = context.colors;
    switch (presence) {
      case PresenceOnline():
        final textStyle =
            style ??
            TextStyle(
              fontFamily: context.appFontScheme.bodyFontFamily,
              color: colors.success,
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
              decoration: BoxDecoration(
                color: colors.success,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(child: Text(l10n.chatPeerOnline, style: textStyle)),
          ],
        );
      case PresenceLastSeen(:final at):
        return Text(
          l10n.chatPeerLastSeen(
            formatCompactRelativeOrDateForContext(context, at),
          ),
          style:
              style ??
              TextStyle(
                fontFamily: context.appFontScheme.bodyFontFamily,
                color: colors.textSecondary,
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
}
