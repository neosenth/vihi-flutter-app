import 'package:flutter/material.dart';

import '../../../../core/theme/vihi_colors.dart';
import '../../../../shared/widgets/vihi_primitives.dart';
import '../../../booking/presentation/screens/pro_jobs_screen.dart';
import '../../../provider_account/presentation/screens/provider_dashboard_screen.dart';

/// The Pro-mode shell: a self-contained 5-tab surface
/// (Today / Jobs / Studio / Earnings / Profile) shown when the effective app
/// mode is `provider`. The tabs are internal IndexedStack state (not GoRouter
/// branches), mirroring how the dashboard was previously mode-swapped.
///
/// Phase 0: Today reuses the existing [ProviderDashboardScreen]; the other
/// tabs are placeholders filled in across later phases.
class ProShell extends StatefulWidget {
  const ProShell({super.key});

  @override
  State<ProShell> createState() => _ProShellState();
}

class _ProShellState extends State<ProShell> {
  int _index = 0;

  static const List<VihiTabItem> _items = [
    VihiTabItem(icon: Icons.today_outlined, activeIcon: Icons.today, label: 'Today'),
    VihiTabItem(icon: Icons.work_outline_rounded, activeIcon: Icons.work_rounded, label: 'Jobs'),
    VihiTabItem(icon: Icons.grid_view_outlined, activeIcon: Icons.grid_view_rounded, label: 'Studio'),
    VihiTabItem(
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet_rounded,
      label: 'Earnings',
    ),
    VihiTabItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profile'),
  ];

  static const List<Widget> _pages = [
    ProviderDashboardScreen(),
    ProJobsScreen(),
    VihiPlaceholder(
      icon: Icons.grid_view_rounded,
      title: 'Studio',
      message: 'Your Takes, portfolio and\nservices & pricing.',
    ),
    VihiPlaceholder(
      icon: Icons.account_balance_wallet_rounded,
      title: 'Earnings',
      message: 'Balance, withdrawals and your\nweekly earnings.',
    ),
    VihiPlaceholder(
      icon: Icons.person_rounded,
      title: 'Profile',
      message: 'Public profile, working hours\nand settings.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          Positioned.fill(child: IndexedStack(index: _index, children: _pages)),
          Positioned(left: 0, right: 0, bottom: 0, child: _bar()),
        ],
      ),
    );
  }

  Widget _bar() {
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
        items: _items,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}
