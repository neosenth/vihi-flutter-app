import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vihi/core/router/app_routes.dart';
import 'package:vihi/core/theme/app_theme.dart';
import 'package:vihi/features/booking/presentation/providers/booking_providers.dart';
import 'package:vihi/features/cart/application/cart_controller.dart';
import 'package:vihi/features/cart/domain/cart_item.dart';
import 'package:vihi/features/cart/presentation/screens/cart_screen.dart';
import 'package:vihi/l10n/app_localizations.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../screenshots/_harness.dart';

class _SeededCart extends CartController {
  _SeededCart(this._seed);
  final List<CartItem> _seed;
  @override
  List<CartItem> build() => _seed;
}

// End-to-end wiring for the cart's "Add an address" flow: the prompt must
// navigate to the add-address screen, and on a successful save the new address
// must appear, be selected, and unlock checkout. Regression for the dead
// "Add an address to continue" tile (it had no tap handler at all).
void main() {
  setUpAll(prepareTestEnv);

  testWidgets('Add an address: navigates, selects on return, enables checkout',
      (tester) async {
    // Controllable address store: empty until the (stubbed) add-address screen
    // "saves", which mirrors upsert() — it appends AND invalidates the provider.
    final addresses = <userv1.ClientAddress>[];

    final cart = [
      CartItem(
        providerId: 'rina',
        providerName: 'Rina Sharma',
        providerAvatarUrl: '',
        packageId: 'pkg-facial',
        subcategoryId: 'salon-facial',
        title: 'Hydra Facial',
        priceMinor: 180000,
        durationMinutes: 60,
        scheduledStart: Int64(1750000000000),
        slotLabel: 'Sat 28 · 2:00 PM',
      ),
    ];

    final router = GoRouter(
      initialLocation: AppRoutes.cart,
      routes: [
        GoRoute(
          path: AppRoutes.cart,
          builder: (_, _) => const CartScreen(),
        ),
        GoRoute(
          path: AppRoutes.addressEdit,
          builder: (context, state) => Consumer(
            builder: (context, ref, _) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    // Mirror AddressEditScreen._save() + upsert(): persist the
                    // new address, invalidate the list, return the saved id.
                    addresses.add(
                      userv1.ClientAddress(
                        id: 'addr-new',
                        label: 'Home',
                        line1: '12 MG Road',
                        area: 'Indiranagar',
                      ),
                    );
                    ref.invalidate(clientAddressesProvider);
                    context.pop('addr-new');
                  },
                  child: const Text('STUB SAVE'),
                ),
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.checkout,
          builder: (_, _) => const Scaffold(body: Text('CHECKOUT SCREEN')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cartProvider.overrideWith(() => _SeededCart(cart)),
          clientAddressesProvider.overrideWith((ref) async => List.of(addresses)),
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.vihi(kLocale),
          locale: kLocale,
          supportedLocales: const [kLocale, Locale('en')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Empty state: the prompt shows and checkout is disabled (tap is a no-op).
    expect(find.text('Add an address to continue'), findsOneWidget);
    await tester.tap(find.textContaining('Checkout'));
    await tester.pumpAndSettle();
    expect(find.text('CHECKOUT SCREEN'), findsNothing,
        reason: 'checkout must stay disabled until an address is selected');

    // Tapping the prompt navigates to the add-address screen (the bug: it did
    // nothing because the tile had no tap handler).
    await tester.tap(find.text('Add an address to continue'));
    await tester.pumpAndSettle();
    expect(find.text('STUB SAVE'), findsOneWidget);

    // Save -> back on the cart with the new address present and selected.
    await tester.tap(find.text('STUB SAVE'));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Add an address to continue'), findsNothing);
    // Selection check mark is shown on the selected row.
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    // Checkout is now enabled and navigates.
    await tester.tap(find.textContaining('Checkout'));
    await tester.pumpAndSettle();
    expect(find.text('CHECKOUT SCREEN'), findsOneWidget,
        reason: 'checkout must unlock once the new address is selected');
  });
}
