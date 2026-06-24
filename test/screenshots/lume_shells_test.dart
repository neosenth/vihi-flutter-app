import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/shared/widgets/lume.dart';

import '_harness.dart';

// Renders a faithful preview of the Pro 5-tab shell to PNG. (Home is covered by
// lume_catalog_test; Bookings by lume_booking_test.) Run: flutter test test/screenshots/
void main() {
  setUpAll(prepareTestEnv);

  testWidgets('lume pro 5-tab shell', (tester) async {
    await captureScreen(
      tester,
      name: 'lume_12_pro_shell',
      child: _proShellPreview(),
    );
  });
}

/// Mirrors ProShell's chrome (5-tab pro bar over a placeholder tab) without the
/// provider-backed Today/dashboard tab, so it renders standalone.
Widget _proShellPreview() {
  const items = [
    LumeTabItem(icon: Icons.today_outlined, activeIcon: Icons.today, label: 'Today'),
    LumeTabItem(icon: Icons.work_outline_rounded, activeIcon: Icons.work_rounded, label: 'Jobs'),
    LumeTabItem(icon: Icons.grid_view_outlined, activeIcon: Icons.grid_view_rounded, label: 'Studio'),
    LumeTabItem(
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet_rounded,
      label: 'Earnings',
    ),
    LumeTabItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profile'),
  ];
  return Scaffold(
    appBar: AppBar(title: const Text('Studio'), automaticallyImplyLeading: false),
    extendBody: true,
    body: Stack(
      children: [
        const Positioned.fill(
          child: LumePlaceholder(
            icon: Icons.grid_view_rounded,
            title: 'Studio',
            message: 'Your Takes, portfolio and\nservices & pricing.',
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: LumeTabBar(items: items, currentIndex: 2, onTap: _noop),
        ),
      ],
    ),
  );
}

void _noop(int _) {}
