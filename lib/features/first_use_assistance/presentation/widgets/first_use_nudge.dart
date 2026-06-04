import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../data/first_use_assistance_repository.dart';
import '../../domain/first_use_intent.dart';
import '../providers/first_use_assistance_provider.dart';

enum FirstUseNudgeTone { light, dark }

class FirstUseNudge extends ConsumerStatefulWidget {
  const FirstUseNudge({
    super.key,
    required this.surfaceId,
    required this.icon,
    required this.title,
    required this.body,
    this.primaryLabel,
    this.onPrimaryPressed,
    this.onlyForIntent,
    this.showWhenSkipped = true,
    this.tone = FirstUseNudgeTone.light,
    this.margin = EdgeInsets.zero,
  });

  final String surfaceId;
  final IconData icon;
  final String title;
  final String body;
  final String? primaryLabel;
  final VoidCallback? onPrimaryPressed;
  final FirstUseIntent? onlyForIntent;
  final bool showWhenSkipped;
  final FirstUseNudgeTone tone;
  final EdgeInsetsGeometry margin;

  @override
  ConsumerState<FirstUseNudge> createState() => _FirstUseNudgeState();
}

class _FirstUseNudgeState extends ConsumerState<FirstUseNudge> {
  bool _visible = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(covariant FirstUseNudge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.surfaceId != widget.surfaceId ||
        oldWidget.onlyForIntent != widget.onlyForIntent ||
        oldWidget.showWhenSkipped != widget.showWhenSkipped) {
      _visible = false;
      _loaded = false;
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    try {
      final firstUseState = await ref.read(firstUseAssistanceProvider.future);
      if (!mounted) return;
      if (firstUseState.isPending) {
        setState(() => _loaded = true);
        return;
      }
      if (widget.onlyForIntent != null &&
          firstUseState.selectedIntent != widget.onlyForIntent) {
        setState(() => _loaded = true);
        return;
      }
      if (!widget.showWhenSkipped &&
          firstUseState.selectedIntent == FirstUseIntent.skipped) {
        setState(() => _loaded = true);
        return;
      }
      final seen = await ref
          .read(firstUseAssistanceRepositoryProvider)
          .hasSeenSurface(widget.surfaceId);
      if (!mounted) return;
      setState(() {
        _loaded = true;
        _visible = !seen;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loaded = true);
    }
  }

  Future<void> _dismiss() async {
    setState(() => _visible = false);
    unawaited(
      ref
          .read(firstUseAssistanceRepositoryProvider)
          .markSurfaceSeen(widget.surfaceId),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || !_visible) return const SizedBox.shrink();

    final isDark = widget.tone == FirstUseNudgeTone.dark;
    final background = isDark ? const Color(0xF2FFFFFF) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.28)
        : AppColors.primary.withValues(alpha: 0.15);
    final shadowColor = isDark
        ? Colors.black.withValues(alpha: 0.24)
        : Colors.black.withValues(alpha: 0.08);
    final titleColor = AppColors.textPrimary;
    final bodyColor = AppColors.textSecondary;

    return LayoutBuilder(
      builder: (context, constraints) {
        final theme = Theme.of(context);
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final isCompact = constraints.maxWidth < 340 || textScale > 1.2;
        final iconSize = isCompact ? 38.0 : 42.0;
        final iconRadius = isCompact ? 12.0 : 14.0;
        final cardPadding = isCompact ? 12.0 : 14.0;
        final closeSize = isCompact ? 34.0 : 40.0;

        return Padding(
          padding: widget.margin,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: shadowColor,
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.all(cardPadding),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: iconSize,
                    height: iconSize,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(iconRadius),
                    ),
                    child: Icon(
                      widget.icon,
                      color: AppColors.primary,
                      size: isCompact ? 21 : 23,
                    ),
                  ),
                  SizedBox(width: isCompact ? 10 : 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: titleColor,
                            fontSize: isCompact ? 14.5 : null,
                            height: 1.2,
                            letterSpacing: 0,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.body,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: bodyColor,
                            fontSize: isCompact ? 12.5 : null,
                            height: 1.32,
                            letterSpacing: 0,
                          ),
                        ),
                        if (widget.primaryLabel != null &&
                            widget.onPrimaryPressed != null) ...[
                          SizedBox(height: isCompact ? 8 : 10),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: VihiPressable(
                              semanticLabel: widget.primaryLabel,
                              onTap: () {
                                unawaited(_dismiss());
                                widget.onPrimaryPressed?.call();
                              },
                              borderRadius: BorderRadius.circular(999),
                              color: AppColors.primary,
                              padding: EdgeInsets.symmetric(
                                horizontal: isCompact
                                    ? AppSpacing.sm
                                    : AppSpacing.md,
                                vertical: isCompact ? 8 : 9,
                              ),
                              child: Text(
                                widget.primaryLabel!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: Colors.white,
                                  fontSize: isCompact ? 12.5 : null,
                                  height: 1.15,
                                  letterSpacing: 0,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(width: isCompact ? 6 : 8),
                  SizedBox(
                    width: closeSize,
                    height: closeSize,
                    child: IconButton(
                      tooltip: context.l10n.close,
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints.tightFor(
                        width: closeSize,
                        height: closeSize,
                      ),
                      icon: const Icon(Iconsax.close_circle_copy, size: 21),
                      color: AppColors.textSecondary,
                      onPressed: _dismiss,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
