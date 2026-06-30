import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/theme/vihi_colors.dart';

enum VihiPillButtonVariant { primary, dark, outline, ghost }

enum VihiPillButtonSize { sm, md, lg }

/// Pill button in the four ViHi variants and three sizes, with an optional
/// leading icon and a subtle press-scale. Mirrors the design's `Btn`.
///
/// - [primary] gold fill with a gold glow (the main CTA)
/// - [dark] inverted: light fill, dark label
/// - [outline] transparent with a hairline border
/// - [ghost] subtle inset surface fill
class VihiPillButton extends StatefulWidget {
  const VihiPillButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = VihiPillButtonVariant.primary,
    this.size = VihiPillButtonSize.md,
    this.full = false,
    this.icon,
    this.enabled,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final VihiPillButtonVariant variant;
  final VihiPillButtonSize size;
  final bool full;
  final IconData? icon;

  /// When null, the button is enabled iff [onPressed] is non-null.
  final bool? enabled;

  /// When true, the label is replaced by a spinner and taps are ignored
  /// (the fill stays at full opacity so it reads as "working", not disabled).
  final bool loading;

  @override
  State<VihiPillButton> createState() => _VihiPillButtonState();
}

class _VihiPillButtonState extends State<VihiPillButton> {
  bool _pressed = false;

  double get _height => switch (widget.size) {
    VihiPillButtonSize.lg => AppSpacing.vihiBtnHeightLg,
    VihiPillButtonSize.sm => AppSpacing.vihiBtnHeightSm,
    VihiPillButtonSize.md => AppSpacing.vihiBtnHeightMd,
  };

  double get _fontSize => switch (widget.size) {
    VihiPillButtonSize.lg => 17,
    VihiPillButtonSize.sm => 14,
    VihiPillButtonSize.md => 15.5,
  };

  EdgeInsets get _padding => switch (widget.size) {
    VihiPillButtonSize.lg => const EdgeInsets.symmetric(horizontal: 22),
    VihiPillButtonSize.sm => const EdgeInsets.symmetric(horizontal: 14),
    VihiPillButtonSize.md => const EdgeInsets.symmetric(horizontal: 18),
  };

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    final colors = context.colors;
    final isEnabled = (widget.enabled ?? true) && widget.onPressed != null;
    final tappable = isEnabled && !widget.loading;

    final Color bg;
    final Color fg;
    BoxBorder? border;
    List<BoxShadow>? shadow;
    switch (widget.variant) {
      case VihiPillButtonVariant.primary:
        bg = colors.gold;
        fg = colors.onGold;
        shadow = [
          BoxShadow(
            color: colors.goldGlow,
            blurRadius: 24,
            offset: const Offset(0, 8),
            spreadRadius: -8,
          ),
        ];
      case VihiPillButtonVariant.dark:
        bg = colors.text;
        fg = colors.bg;
      case VihiPillButtonVariant.outline:
        bg = Colors.transparent;
        fg = colors.text;
        border = Border.all(color: colors.lineStrong, width: 1.5);
      case VihiPillButtonVariant.ghost:
        bg = colors.surface2;
        fg = colors.text;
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

    final Widget body = widget.loading
        ? SizedBox(
            height: _fontSize + 3,
            width: _fontSize + 3,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          )
        : content;

    return Semantics(
      button: true,
      enabled: tappable,
      label: widget.label,
      child: GestureDetector(
        onTapDown: tappable ? (_) => setState(() => _pressed = true) : null,
        onTapUp: tappable ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: tappable ? () => setState(() => _pressed = false) : null,
        onTap: tappable ? widget.onPressed : null,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: Opacity(
            opacity: isEnabled ? 1 : 0.4,
            child: Container(
              height: _height,
              width: widget.full ? double.infinity : null,
              padding: _padding,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                border: border,
                boxShadow: isEnabled ? shadow : null,
              ),
              child: body,
            ),
          ),
        ),
      ),
    );
  }
}
