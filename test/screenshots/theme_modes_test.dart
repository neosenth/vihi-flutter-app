// Light/dark theme verification captures. Renders a real migrated account
// screen and a component showcase under BOTH AppTheme.light and AppTheme.dark
// so the warm-ivory light theme and the dark theme can be compared side by side.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:vihi/core/theme/vihi_colors.dart';
import 'package:vihi/features/client_account/presentation/screens/client_account_screen.dart';
import 'package:vihi/features/profile/presentation/providers/current_user_profile_provider.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '_harness.dart';

userv1.User _client() => userv1.User(
  id: '33333333-3333-3333-3333-333333333333',
  username: 'meera',
  firstName: 'Meera',
  lastName: 'Nair',
  isProvider: false,
);

/// Exercises the common palette tokens + component themes with no providers.
class _Showcase extends StatelessWidget {
  const _Showcase();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget card(List<Widget> children) => Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.line),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
    Widget row(IconData icon, String label, String trailing) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colors.goldTint,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: colors.gold),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: colors.text,
              ),
            ),
          ),
          Text(trailing, style: TextStyle(fontSize: 13, color: colors.muted)),
          const SizedBox(width: 6),
          Icon(Iconsax.arrow_right_3_copy, size: 18, color: colors.iconSecondary),
        ],
      ),
    );
    Widget statusDot(Color c, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 13, color: colors.muted)),
      ],
    );

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(title: const Text('Theme showcase')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Surfaces & text',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: colors.muted,
            ),
          ),
          const SizedBox(height: 8),
          card([
            row(Iconsax.calendar_1_copy, 'Bookings', '3'),
            Divider(height: 1, thickness: 1, color: colors.line),
            row(Iconsax.heart_copy, 'Saved', '12'),
            Divider(height: 1, thickness: 1, color: colors.line),
            row(Iconsax.brush_1_copy, 'Appearance', 'System'),
          ]),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton(onPressed: () {}, child: const Text('Book now')),
              OutlinedButton(onPressed: () {}, child: const Text('Cancel')),
              TextButton(onPressed: () {}, child: const Text('Learn more')),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              statusDot(colors.success, 'Completed'),
              statusDot(colors.error, 'Cancelled'),
              statusDot(colors.warning, 'Pending'),
              statusDot(colors.info, 'Info'),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: colors.goldTint,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: colors.gold),
            ),
            child: Text(
              'Gold chip',
              style: TextStyle(color: colors.gold, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Your name',
              hintText: 'Type here',
            ),
          ),
        ],
      ),
    );
  }
}

void main() {
  setUpAll(prepareTestEnv);

  testWidgets('theme showcase — light', (tester) async {
    await captureScreen(
      tester,
      name: 'theme_showcase_light',
      child: const _Showcase(),
      theme: lightThemeForCapture(),
    );
  });

  testWidgets('theme showcase — dark', (tester) async {
    await captureScreen(
      tester,
      name: 'theme_showcase_dark',
      child: const _Showcase(),
      theme: darkThemeForCapture(),
    );
  });

  testWidgets('client account — light', (tester) async {
    await captureScreen(
      tester,
      name: 'client_account_light',
      child: const ClientAccountScreen(),
      theme: lightThemeForCapture(),
      overrides: [
        currentUserProfileProvider.overrideWith((ref) => Stream.value(_client())),
      ],
    );
  });

  testWidgets('client account — dark', (tester) async {
    await captureScreen(
      tester,
      name: 'client_account_dark',
      child: const ClientAccountScreen(),
      theme: darkThemeForCapture(),
      overrides: [
        currentUserProfileProvider.overrideWith((ref) => Stream.value(_client())),
      ],
    );
  });
}
