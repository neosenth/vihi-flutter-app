import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/shared/widgets/lume.dart';

import '_harness.dart';

// Renders a gallery of the Lumé primitives so the dark-gold design language
// can be eyeballed without a backend. Run: flutter test test/screenshots/
void main() {
  setUpAll(prepareTestEnv);

  const goldGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4A3B22), Color(0xFF8C6A3C)],
  );
  const roseGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3A2030), Color(0xFF6A3C52)],
  );

  testWidgets('lume primitives gallery', (tester) async {
    await captureScreen(
      tester,
      name: 'lume_00_primitives',
      child: Scaffold(
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 64, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LumeSectionHead(title: 'Lumé primitives', action: 'See all'),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      LumeButton(label: 'Book now', onPressed: () {}),
                      LumeButton(
                        label: 'Message',
                        variant: LumeButtonVariant.dark,
                        onPressed: () {},
                      ),
                      LumeButton(
                        label: 'Follow',
                        variant: LumeButtonVariant.outline,
                        onPressed: () {},
                      ),
                      LumeButton(
                        label: 'Share',
                        variant: LumeButtonVariant.ghost,
                        icon: Icons.ios_share_rounded,
                        onPressed: () {},
                      ),
                      const LumeButton(label: 'Disabled'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LumeButton(
                    label: 'Confirm & pay  ·  ₹1,200',
                    size: LumeButtonSize.lg,
                    full: true,
                    icon: Icons.lock_rounded,
                    onPressed: () {},
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: const [
                      LumeChip(label: 'Recommended', active: true),
                      SizedBox(width: 8),
                      LumeChip(label: 'Nearby'),
                      SizedBox(width: 8),
                      LumeChip(label: 'Top rated'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const LumeProAvatar(
                        name: 'Aarya Kapoor',
                        size: 56,
                        ring: true,
                        verified: true,
                        gradient: goldGrad,
                      ),
                      const SizedBox(width: 16),
                      const LumeProAvatar(name: 'Meera Shah', size: 56, gradient: roseGrad),
                      const SizedBox(width: 24),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          LumeStars(value: 4.9, size: 16),
                          SizedBox(height: 10),
                          LumeStars(value: 5, size: 16),
                        ],
                      ),
                      const Spacer(),
                      const LumeStepper(value: 2),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const LumeSectionHead(title: 'Takes', action: 'Explore'),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 220,
                    child: Row(
                      children: const [
                        Expanded(
                          child: LumeTakeThumb(
                            gradient: goldGrad,
                            caption: 'Soft glam bridal in 40 mins',
                            duration: '0:32',
                            proName: 'Aarya Kapoor',
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: LumeTakeThumb(
                            gradient: roseGrad,
                            caption: 'Balayage that lasts',
                            duration: '0:18',
                            proName: 'Meera Shah',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Align(
              alignment: Alignment.bottomCenter,
              child: LumeTabBar(
                currentIndex: 0,
                onTap: _noop,
                items: [
                  LumeTabItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
                  LumeTabItem(icon: Icons.play_circle_outline, activeIcon: Icons.play_circle_rounded, label: 'Takes'),
                  LumeTabItem(
                    icon: Icons.calendar_today_outlined,
                    activeIcon: Icons.calendar_today_rounded,
                    label: 'Bookings',
                    badgeCount: 2,
                  ),
                  LumeTabItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Account'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  });
}

void _noop(int _) {}
