import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';

enum LumeButtonVariant { primary, dark, outline, ghost }

enum LumeButtonSize { sm, md, lg }

/// Pill button in the four Lumé variants and three sizes, with an optional
/// leading icon and a subtle press-scale. Mirrors the design's `Btn`.
///
/// - [primary] gold fill with a gold glow (the main CTA)
/// - [dark] inverted: light fill, dark label
/// - [outline] transparent with a hairline border
/// - [ghost] subtle inset surface fill
class LumeButton extends StatefulWidget {
  const LumeButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = LumeButtonVariant.primary,
    this.size = LumeButtonSize.md,
    this.full = false,
    this.icon,
    this.enabled,
  });

  final String label;
  final VoidCallback? onPressed;
  final LumeButtonVariant variant;
  final LumeButtonSize size;
  final bool full;
  final IconData? icon;

  /// When null, the button is enabled iff [onPressed] is non-null.
  final bool? enabled;

  @override
  State<LumeButton> createState() => _LumeButtonState();
}

class _LumeButtonState extends State<LumeButton> {
  bool _pressed = false;

  double get _height => switch (widget.size) {
    LumeButtonSize.lg => AppSpacing.lumeBtnHeightLg,
    LumeButtonSize.sm => AppSpacing.lumeBtnHeightSm,
    LumeButtonSize.md => AppSpacing.lumeBtnHeightMd,
  };

  double get _fontSize => switch (widget.size) {
    LumeButtonSize.lg => 17,
    LumeButtonSize.sm => 14,
    LumeButtonSize.md => 15.5,
  };

  EdgeInsets get _padding => switch (widget.size) {
    LumeButtonSize.lg => const EdgeInsets.symmetric(horizontal: 22),
    LumeButtonSize.sm => const EdgeInsets.symmetric(horizontal: 14),
    LumeButtonSize.md => const EdgeInsets.symmetric(horizontal: 18),
  };

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final enabled = (widget.enabled ?? true) && widget.onPressed != null;

    final Color bg;
    final Color fg;
    BoxBorder? border;
    List<BoxShadow>? shadow;
    switch (widget.variant) {
      case LumeButtonVariant.primary:
        bg = AppColors.gold;
        fg = AppColors.onGold;
        shadow = const [
          BoxShadow(
            color: AppColors.goldGlow,
            blurRadius: 24,
            offset: Offset(0, 8),
            spreadRadius: -8,
          ),
        ];
      case LumeButtonVariant.dark:
        bg = AppColors.text;
        fg = AppColors.bg;
      case LumeButtonVariant.outline:
        bg = Colors.transparent;
        fg = AppColors.text;
        border = Border.all(color: AppColors.lineStrong, width: 1.5);
      case LumeButtonVariant.ghost:
        bg = AppColors.surface2;
        fg = AppColors.text;
    }

    final content = Row(
      mainAxisSize: widget.full ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: 18, color: fg),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: scheme.bodyFontFamily,
              fontFamilyFallback: scheme.fontFamilyFallback,
              fontWeight: FontWeight.w700,
              fontSize: _fontSize,
              letterSpacing: 0.2,
              color: fg,
            ),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        onTap: enabled ? widget.onPressed : null,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: Opacity(
            opacity: enabled ? 1 : 0.4,
            child: Container(
              height: _height,
              width: widget.full ? double.infinity : null,
              padding: _padding,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                border: border,
                boxShadow: enabled ? shadow : null,
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
