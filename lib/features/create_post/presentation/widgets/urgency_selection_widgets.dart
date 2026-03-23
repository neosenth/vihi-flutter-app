import 'package:flutter/material.dart';

import '../../../../shared/widgets/vihi_pressable.dart';

class UrgencyButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final String value;
  final Color baseColor;
  final bool isSelected;
  final VoidCallback onTap;

  const UrgencyButton({
    super.key,
    required this.label,
    this.icon,
    required this.value,
    required this.baseColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: VihiPressable(
        onTap: onTap,
        tone: VihiPressableTone.custom,
        overlayBaseColor: baseColor,
        borderRadius: BorderRadius.circular(12),
        decoration: BoxDecoration(
          color: baseColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? baseColor : baseColor.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: baseColor, size: 14),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: baseColor,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
