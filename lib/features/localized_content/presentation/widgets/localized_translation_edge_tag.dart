import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../providers/localized_content_display_mode_provider.dart';

class LocalizedTranslationEdgeTag extends ConsumerWidget {
  const LocalizedTranslationEdgeTag({
    super.key,
    required this.visible,
    this.semanticLabel,
  });

  final bool visible;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!visible) return const SizedBox.shrink();

    final mode = ref.watch(localizedContentDisplayModeValueProvider);
    final isShowingOriginal = mode.showOriginal;
    final seeOriginalLabel = context.l10n.seeOriginal;
    final seeTranslatedLabel = context.l10n.seeTranslated;
    final label = isShowingOriginal ? seeTranslatedLabel : seeOriginalLabel;
    final isDark = isShowingOriginal;
    final backgroundColor = isDark
        ? Colors.black.withValues(alpha: 0.86)
        : Colors.white.withValues(alpha: 0.96);
    final foregroundColor = isDark
        ? Colors.white.withValues(alpha: 0.94)
        : Colors.black.withValues(alpha: 0.76);

    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      child: VihiPressable(
        onTap: () {
          HapticFeedback.selectionClick();
          ref.read(localizedContentDisplayModeProvider.notifier).toggle();
        },
        borderRadius: const BorderRadius.horizontal(left: Radius.circular(999)),
        padding: EdgeInsets.zero,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(999),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.16),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 7, 12, 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.translate_rounded,
                  size: 13.5,
                  color: foregroundColor,
                ),
                const SizedBox(width: 4),
                _StableWidthLabel(
                  label: label,
                  reserveLabels: [seeOriginalLabel, seeTranslatedLabel],
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: foregroundColor,
                    fontSize: 12,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.04,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StableWidthLabel extends StatelessWidget {
  const _StableWidthLabel({
    required this.label,
    required this.reserveLabels,
    required this.style,
  });

  final String label;
  final List<String> reserveLabels;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    var maxWidth = 0.0;
    for (final reserveLabel in reserveLabels) {
      final painter = TextPainter(
        text: TextSpan(text: reserveLabel, style: style),
        textDirection: textDirection,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();
      if (painter.width > maxWidth) {
        maxWidth = painter.width;
      }
    }

    return SizedBox(
      width: maxWidth,
      child: Text(
        label,
        style: style,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.visible,
      ),
    );
  }
}
