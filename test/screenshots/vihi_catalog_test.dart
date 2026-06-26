import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:vihi/features/booking/presentation/providers/booking_providers.dart';
import 'package:vihi/features/cart/application/cart_controller.dart';
import 'package:vihi/features/cart/domain/cart_item.dart';
import 'package:vihi/features/cart/presentation/screens/cart_screen.dart';
import 'package:vihi/features/cart/presentation/widgets/slot_picker_sheet.dart';
import 'package:vihi/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:vihi/features/catalog/presentation/screens/category_screen.dart';
import 'package:vihi/features/catalog/presentation/screens/pro_screen.dart';
import 'package:vihi/features/catalog/presentation/screens/pros_screen.dart';
import 'package:vihi/features/notifications/presentation/providers/notification_providers.dart';
import 'package:vihi/features/shell/presentation/screens/vihi_home_screen.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '_catalog_fixtures.dart';
import '_harness.dart';

/// A cart controller seeded with fixed items (skips secure-storage hydration)
/// so the cart screen renders deterministically in tests.
class _SeededCart extends CartController {
  _SeededCart(this._seed);
  final List<CartItem> _seed;
  @override
  List<CartItem> build() => _seed;
}

// Renders the ViHi Phase-1 browse flow (Home / Category / Pros / Storefront)
// to PNG with sample fixtures (no backend). Run: flutter test test/screenshots/
void main() {
  setUpAll(prepareTestEnv);

  testWidgets('vihi home (browse)', (tester) async {
    await captureScreen(
      tester,
      name: 'vihi_20_home',
      overrides: [
        notificationsUnreadCountProvider.overrideWith((ref) => 3),
        serviceCategoriesProvider.overrideWith((ref) => sampleCategories),
        topProsProvider.overrideWith((ref) => sampleOffers),
        homeTakesProvider.overrideWith((ref) => sampleTakes),
        homeBannersProvider.overrideWith((ref) => sampleHomeBanners),
      ],
      child: const VihiHomeScreen(),
    );
  });

  testWidgets('vihi category grid', (tester) async {
    await captureScreen(
      tester,
      name: 'vihi_21_category',
      overrides: [
        servicesInCategoryProvider('hair').overrideWith((ref) => sampleHairServices),
      ],
      child: const CategoryScreen(categoryId: 'hair'),
    );
  });

  testWidgets('vihi pros list', (tester) async {
    await captureScreen(
      tester,
      name: 'vihi_22_pros',
      overrides: [
        prosForServiceProvider('hair-botox').overrideWith((ref) => sampleOffers),
      ],
      child: const ProsScreen(subcategoryId: 'hair-botox'),
    );
  });

  testWidgets('vihi pro storefront', (tester) async {
    await captureScreen(
      tester,
      name: 'vihi_23_storefront',
      overrides: [
        proStorefrontProvider('rina').overrideWith((ref) => sampleStorefront),
      ],
      child: const ProScreen(providerId: 'rina'),
    );
  });

  testWidgets('vihi cart (multi-provider)', (tester) async {
    final items = [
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
      CartItem(
        providerId: 'rina',
        providerName: 'Rina Sharma',
        providerAvatarUrl: '',
        packageId: 'pkg-brows',
        subcategoryId: 'salon-brows',
        title: 'Brow Threading',
        priceMinor: 30000,
        durationMinutes: 20,
        scheduledStart: Int64(1750003600000),
        slotLabel: 'Sat 28 · 3:00 PM',
      ),
      CartItem(
        providerId: 'ananya',
        providerName: 'Ananya Rao',
        providerAvatarUrl: '',
        packageId: 'pkg-haircut',
        subcategoryId: 'hair-cut',
        title: 'Signature Haircut',
        priceMinor: 90000,
        durationMinutes: 45,
        scheduledStart: Int64(1750090000000),
        slotLabel: 'Sun 29 · 11:00 AM',
      ),
    ];
    await captureScreen(
      tester,
      name: 'vihi_24_cart',
      overrides: [
        cartProvider.overrideWith(() => _SeededCart(items)),
        clientAddressesProvider.overrideWith(
          (ref) async => [
            userv1.ClientAddress(
              id: 'addr-1',
              label: 'Home',
              line1: '12 MG Road',
              area: 'Indiranagar',
            ),
          ],
        ),
      ],
      child: const CartScreen(),
    );
  });

  testWidgets('vihi slot picker sheet', (tester) async {
    // Two open days × 20 half-hour slots — proves pills wrap + scroll without
    // overflowing the sheet.
    List<bookingv1.TimeSlot> slotsFor(DateTime base) => List.generate(
          20,
          (i) {
            final t = base.add(Duration(minutes: 30 * i));
            return bookingv1.TimeSlot(start: Int64(t.millisecondsSinceEpoch));
          },
        );
    final avail = [
      bookingv1.DayAvailability(
        date: '2026-06-29',
        open: true,
        slots: slotsFor(DateTime(2026, 6, 29, 9)),
      ),
      bookingv1.DayAvailability(
        date: '2026-06-30',
        open: true,
        slots: slotsFor(DateTime(2026, 6, 30, 9)),
      ),
    ];
    final today = DateTime.now();
    final fmt = DateFormat('yyyy-MM-dd');
    final args = (
      providerId: 'rina',
      packageId: 'pkg1',
      dateFrom: fmt.format(today),
      dateTo: fmt.format(today.add(const Duration(days: 6))),
    );
    await captureModal(
      tester,
      name: 'vihi_25_slot_sheet',
      overrides: [
        proAvailabilityProvider(args).overrideWith((ref) async => avail),
      ],
      openModal: (context, ref) {
        showSlotPickerSheet(
          context,
          providerId: 'rina',
          packageId: 'pkg1',
          packageTitle: 'HD Glow Makeup',
        );
      },
    );
  });
}
