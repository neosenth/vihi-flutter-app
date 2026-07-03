import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../booking/presentation/screens/pro_jobs_screen.dart';
import '../../../provider_account/presentation/providers/pro_mode_providers.dart';
import '../../../provider_account/presentation/screens/pro_earnings_screen.dart';
import '../../../provider_account/presentation/screens/pro_profile_screen.dart';
import '../../../provider_account/presentation/screens/pro_studio_screen.dart';
import '../../../provider_account/presentation/screens/pro_today_screen.dart';

/// The Pro-mode shell: a self-contained 5-tab surface
/// (Today / Jobs / Studio / Earnings / Profile) shown when the effective app
/// mode is `provider`. The active tab lives in [proShellIndexProvider] (not
/// local state) so Today's "N pending" action can jump straight to Jobs.
class ProShell extends ConsumerWidget {
  const ProShell({super.key});

  static const List<Widget> _pages = [
    ProTodayScreen(),
    ProJobsScreen(),
    ProStudioScreen(),
    ProEarningsScreen(),
    ProProfileScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(proShellIndexProvider);
    final pendingJobs = ref.watch(pendingRequestsCountProvider);
    final items = [
      const VihiTabItem(icon: Iconsax.home_2_copy, activeIcon: Iconsax.home_2, label: 'Today'),
      VihiTabItem(
        icon: Iconsax.calendar_copy,
        activeIcon: Iconsax.calendar,
        label: 'Jobs',
        badgeCount: pendingJobs,
      ),
      const VihiTabItem(icon: Iconsax.element_3_copy, activeIcon: Iconsax.element_3, label: 'Studio'),
      const VihiTabItem(icon: Iconsax.chart_2_copy, activeIcon: Iconsax.chart_2, label: 'Earnings'),
      const VihiTabItem(icon: Iconsax.user_copy, activeIcon: Iconsax.user, label: 'Profile'),
    ];
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          Positioned.fill(child: IndexedStack(index: index, children: _pages)),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _Bar(items: items, index: index),
          ),
        ],
      ),
    );
  }
}

class _Bar extends ConsumerWidget {
  const _Bar({required this.items, required this.index});

  final List<VihiTabItem> items;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [colors.bg, colors.bg.withValues(alpha: 0)],
          stops: const [0.55, 1.0],
        ),
      ),
      padding: const EdgeInsets.only(top: 22),
      child: VihiTabBar(
        items: items,
        currentIndex: index,
        onTap: (i) => ref.read(proShellIndexProvider.notifier).set(i),
      ),
    );
  }
}
