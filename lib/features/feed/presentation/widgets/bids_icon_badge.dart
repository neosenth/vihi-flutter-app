import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../job/presentation/providers/job_providers.dart';

/// Bids entry icon with remaining-quota badge.
class BidsIconBadge extends ConsumerWidget {
  const BidsIconBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quotaAsync = ref.watch(bidQuotaProvider);
    final usedCount = quotaAsync.maybeWhen(
      data: (result) => result?.data?.quota.usedToday.toInt(),
      orElse: () => null,
    );
    final display = usedCount == null || usedCount <= 0
        ? null
        : (usedCount > 99 ? '99+' : usedCount.toString());

    return GestureDetector(
      onTap: () => context.push(AppRoutes.bidHistory),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: 44,
        width: 44,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Center(
              child: Icon(Iconsax.judge_copy, color: Colors.white, size: 28),
            ),
            if (display != null)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(9),
                    // border: Border.all(color: Colors.black87, width: 1),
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
      ),
    );
  }
}
