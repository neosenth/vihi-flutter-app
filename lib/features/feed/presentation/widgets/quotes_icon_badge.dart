import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../shared/widgets/vihi_pressable.dart';
import '../../../gig/presentation/providers/gig_providers.dart';

/// Quotes entry icon with remaining-quota badge.
class QuotesIconBadge extends ConsumerWidget {
  const QuotesIconBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quotaAsync = ref.watch(quoteQuotaProvider);
    final usedCount = quotaAsync.maybeWhen(
      data: (result) => result?.data?.quota.usedToday.toInt(),
      orElse: () => null,
    );
    final display = usedCount == null || usedCount <= 0
        ? null
        : (usedCount > 99 ? '99+' : usedCount.toString());

    return VihiIconPressable(
      onTap: () => context.push(AppRoutes.quoteHistory),
      size: 44,
      tone: VihiPressableTone.inverse,
      expandChild: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Align(
            alignment: Alignment.center,
            child: Icon(
              Iconsax.briefcase_copy,
              color: Colors.white,
              size: 28,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  offset: const Offset(0, 1),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          if (display != null)
            Positioned(
              top: 3,
              right: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: Text(
                  display,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
