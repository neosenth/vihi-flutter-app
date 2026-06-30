import 'package:flutter/material.dart';

import '../../../core/constants/app_typography.dart';
import '../../../core/theme/vihi_colors.dart';

/// Quantity stepper: circular minus / value / plus. Mirrors `Stepper`.
class VihiStepper extends StatelessWidget {
  const VihiStepper({
    super.key,
    required this.value,
    this.onDecrement,
    this.onIncrement,
  });

  final int value;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  Widget _button(BuildContext context, IconData icon, VoidCallback? onTap) {
    final colors = context.colors;
    return Material(
      color: colors.surface2,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Center(
            child: Icon(icon, size: 16, color: colors.text),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.appFontScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _button(context, Icons.remove_rounded, onDecrement),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SizedBox(
            width: 16,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: scheme.bodyFontFamily,
                fontFamilyFallback: scheme.fontFamilyFallback,
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: context.colors.text,
              ),
            ),
          ),
        ),
        _button(context, Icons.add_rounded, onIncrement),
      ],
    );
  }
}
