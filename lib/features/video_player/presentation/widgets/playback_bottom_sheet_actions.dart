import 'package:flutter/material.dart';

import '../../../../shared/widgets/vihi_pressable.dart';

class PlaybackBottomSheetActionTile extends StatelessWidget {
  const PlaybackBottomSheetActionTile({
    super.key,
    this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.contentPadding = const EdgeInsets.only(left: 32, right: 26),
  });

  final IconData? icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final EdgeInsetsGeometry contentPadding;

  @override
  Widget build(BuildContext context) {
    return VihiPressable(
      onTap: onTap,
      tone: VihiPressableTone.custom,
      overlayBaseColor: color,
      padding: contentPadding.add(const EdgeInsets.symmetric(vertical: 12)),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                height: 1.6,
                letterSpacing: 0.36,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PlaybackOwnerActionsSection extends StatelessWidget {
  const PlaybackOwnerActionsSection({
    super.key,
    required this.editLabel,
    required this.deleteLabel,
    this.onEdit,
    this.onDelete,
  });

  final String editLabel;
  final String deleteLabel;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  bool get hasActions => onEdit != null || onDelete != null;

  @override
  Widget build(BuildContext context) {
    if (!hasActions) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onEdit != null)
          PlaybackBottomSheetActionTile(
            icon: Icons.edit_outlined,
            label: editLabel,
            color: Colors.white,
            onTap: onEdit!,
          ),
        if (onEdit != null && onDelete != null)
          Divider(
            height: 25,
            thickness: 1,
            indent: 32,
            endIndent: 26,
            color: Colors.white.withValues(alpha: 0.25),
          ),
        if (onDelete != null)
          PlaybackBottomSheetActionTile(
            icon: Icons.delete_outline,
            label: deleteLabel,
            color: Colors.red,
            onTap: onDelete!,
          ),
      ],
    );
  }
}

class PlaybackBottomSheetAppButton extends StatelessWidget {
  const PlaybackBottomSheetAppButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      child: VihiPressable(
        onTap: onTap,
        tone: VihiPressableTone.custom,
        overlayBaseColor: Colors.white,
        borderRadius: BorderRadius.circular(20),
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
