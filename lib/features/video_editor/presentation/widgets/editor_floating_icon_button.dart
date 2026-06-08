import 'package:flutter/material.dart';

import 'editor_long_press_tooltip.dart';

class EditorFloatingIconButton extends StatelessWidget {
  const EditorFloatingIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.backgroundColor = const Color(0x8A000000),
    this.foregroundColor = Colors.white,
    this.size = 40,
    this.iconSize = 24,
    this.tooltip,
    this.tooltipPlacement = EditorTooltipPlacement.below,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color foregroundColor;
  final double size;
  final double iconSize;
  final String? tooltip;
  final EditorTooltipPlacement tooltipPlacement;

  @override
  Widget build(BuildContext context) {
    final effectiveBackground = onPressed == null
        ? backgroundColor.withValues(alpha: 0.35)
        : backgroundColor;
    final effectiveForeground = onPressed == null
        ? foregroundColor.withValues(alpha: 0.45)
        : foregroundColor;
    final button = Semantics(
      button: true,
      enabled: onPressed != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: SizedBox(
          width: size,
          height: size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: effectiveBackground,
              boxShadow: const [
                BoxShadow(
                  color: Colors.black45,
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Icon(icon, color: effectiveForeground, size: iconSize),
            ),
          ),
        ),
      ),
    );

    if (tooltip == null) return button;
    return EditorLongPressTooltip(
      message: tooltip,
      placement: tooltipPlacement,
      child: button,
    );
  }
}
