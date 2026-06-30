import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../../app.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/theme/vihi_colors.dart';

class ConnectionRequestBubble extends StatelessWidget {
  final VoidCallback onAllow;
  final VoidCallback onBlock;

  const ConnectionRequestBubble({
    super.key,
    required this.onAllow,
    required this.onBlock,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 8,
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            context.l10n.connectionRequestMessage,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.textPrimary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: onBlock,
                child: Row(
                  children: [
                    Icon(Icons.block, color: colors.error, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      context.l10n.blockUser,
                      style: TextStyle(
                        color: colors.error,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 48),
              GestureDetector(
                onTap: onAllow,
                child: Row(
                  children: [
                    Icon(
                      Iconsax.tick_circle_copy,
                      color: colors.success,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      context.l10n.allow,
                      style: TextStyle(
                        color: colors.success,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
