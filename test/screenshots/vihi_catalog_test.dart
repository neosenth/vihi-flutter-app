import 'package:connectrpc/connect.dart';
import 'package:flutter/material.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:vihi/features/booking/data/repositories/booking_repository.dart';
import 'package:vihi/features/booking/presentation/providers/booking_providers.dart';
import 'package:vihi/features/cart/application/cart_controller.dart';
import 'package:vihi/features/cart/domain/cart_item.dart';
import 'package:vihi/features/cart/presentation/screens/cart_screen.dart';
import 'package:vihi/features/cart/presentation/screens/checkout_screen.dart';
import 'package:vihi/features/cart/presentation/widgets/package_booking_sheet.dart';
import 'package:vihi/features/cart/presentation/widgets/slot_picker_sheet.dart';
import 'package:vihi/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:vihi/features/catalog/presentation/screens/category_screen.dart';
import 'package:vihi/features/catalog/presentation/screens/pro_screen.dart';
import 'package:vihi/features/catalog/presentation/screens/pro_service_screen.dart';
import 'package:vihi/features/catalog/presentation/screens/pros_screen.dart';
import 'package:vihi/features/location/data/active_location_repository.dart';
import 'package:vihi/features/location/presentation/providers/active_location_provider.dart';
import 'package:vihi/features/location/presentation/screens/select_city_screen.dart';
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

class _NoopTransport implements Transport {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Fake booking repo for the checkout screenshot: holds everything except
/// Ananya's slot, which collides (`alreadyExists`) → the row shows "slot taken".
class _FakeCheckoutRepo extends BookingRepository {
  _FakeCheckoutRepo() : super(_NoopTransport());

  @override
  Future<BookingResult<bookingv1.CreateBookingResponse>> createBooking({
    required String subcategoryId,
    required String providerId,
    required String packageId,
    required Int64 scheduledStart,
    List<String> addonIds = const [],
    String addressId = '',
    String couponCode = '',
  }) async {
    if (providerId == 'ananya') {
      return BookingResult.failure('slot taken', code: Code.alreadyExists);
    }
    return BookingResult.success(
      bookingv1.CreateBookingResponse(
        booking: bookingv1.Booking(id: 'bk-$packageId'),
        paymentIntentId: 'intent-$packageId',
      ),
    );
  }
}

/// Active-location notifier stuck on an UNSERVED location (San Francisco), to
/// render the "coming soon" Home variant.
class _UnservedLocationNotifier extends ActiveLocationNotifier {
  @override
  Future<ActiveLocationState> build() async => const ActiveLocationState(
        choiceSeen: true,
        active: ActiveLocation(
          city: 'San Francisco',
          displayLabel: 'Union Square, San Francisco',
          lat: 37.7879,
          lng: -122.4075,
          serviced: false,
          source: ActiveLocationSource.currentLocation,
        ),
      );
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
        topProsProvider.overrideWith((ref) => sampleTopPros),
        homeTakesProvider.overrideWith((ref) => sampleTakes),
        homeBannersProvider.overrideWith((ref) => sampleHomeBanners),
      ],
      child: const VihiHomeScreen(),
    );
  });

  // Regression guard: the category tiles overflowed by ~5px on narrow phones
  // (childAspectRatio undershot their fixed content). Widget tests fail on any
  // RenderFlex overflow, so rendering Home on a small screen — and again with
  // a large accessibility text scale — keeps every home card honest.
  testWidgets('vihi home (narrow phone)', (tester) async {
    await captureScreen(
      tester,
      name: 'vihi_20b_home_narrow',
      size: const Size(320, 693),
      overrides: [
        notificationsUnreadCountProvider.overrideWith((ref) => 3),
        serviceCategoriesProvider.overrideWith((ref) => sampleCategories),
        topProsProvider.overrideWith((ref) => sampleTopPros),
        homeTakesProvider.overrideWith((ref) => sampleTakes),
        homeBannersProvider.overrideWith((ref) => sampleHomeBanners),
      ],
      child: const VihiHomeScreen(),
    );
  });

  testWidgets('vihi home (narrow phone, large text)', (tester) async {
    await captureScreen(
      tester,
      name: 'vihi_20c_home_narrow_large_text',
      size: const Size(320, 693),
      overrides: [
        notificationsUnreadCountProvider.overrideWith((ref) => 3),
        serviceCategoriesProvider.overrideWith((ref) => sampleCategories),
        topProsProvider.overrideWith((ref) => sampleTopPros),
        homeTakesProvider.overrideWith((ref) => sampleTakes),
        homeBannersProvider.overrideWith((ref) => sampleHomeBanners),
      ],
      child: Builder(
        builder: (context) => MediaQuery.withClampedTextScaling(
          minScaleFactor: 1.4,
          maxScaleFactor: 1.4,
          child: const VihiHomeScreen(),
        ),
      ),
    );
  });

  testWidgets('vihi home (with cart)', (tester) async {
    final cart = [
      for (var i = 0; i < 2; i++)
        CartItem(
          providerId: 'rina',
          providerName: 'Rina',
          providerAvatarUrl: '',
          packageId: 'pkg$i',
          subcategoryId: 'sub1',
          title: 'Service $i',
          priceMinor: 90000,
          durationMinutes: 60,
          scheduledStart: Int64(DateTime(2026, 6, 29, 10 + i).millisecondsSinceEpoch),
          slotLabel: '',
        ),
    ];
    await captureScreen(
      tester,
      name: 'vihi_20c_home_with_cart',
      overrides: [
        notificationsUnreadCountProvider.overrideWith((ref) => 3),
        serviceCategoriesProvider.overrideWith((ref) => sampleCategories),
        topProsProvider.overrideWith((ref) => sampleTopPros),
        homeTakesProvider.overrideWith((ref) => sampleTakes),
        homeBannersProvider.overrideWith((ref) => sampleHomeBanners),
        cartProvider.overrideWith(() => _SeededCart(cart)),
      ],
      child: const VihiHomeScreen(),
    );
  });

  testWidgets('vihi home (coming soon)', (tester) async {
    await captureScreen(
      tester,
      name: 'vihi_20b_home_coming_soon',
      overrides: [
        notificationsUnreadCountProvider.overrideWith((ref) => 1),
        serviceCategoriesProvider.overrideWith((ref) => sampleCategories),
        topProsProvider.overrideWith((ref) => const []),
        homeTakesProvider.overrideWith((ref) => const []),
        homeBannersProvider.overrideWith((ref) => sampleHomeBanners),
        servedAreasProvider.overrideWith(
          (ref) => [
            userv1.ServedArea(
              id: 'blr',
              city: 'Bengaluru',
              displayName: 'Bengaluru',
              tagline: 'At-home beauty, on demand',
              centerLat: 12.9716,
              centerLng: 77.5946,
              radiusKm: 30,
              active: true,
            ),
          ],
        ),
        activeLocationProvider.overrideWith(_UnservedLocationNotifier.new),
      ],
      child: const VihiHomeScreen(),
    );
  });

  testWidgets('vihi select city', (tester) async {
    await captureScreen(
      tester,
      name: 'vihi_19_select_city',
      overrides: [
        servedAreasProvider.overrideWith(
          (ref) => [
            userv1.ServedArea(
              id: 'blr',
              city: 'Bengaluru',
              displayName: 'Bengaluru',
              tagline: 'At-home beauty, on demand',
              centerLat: 12.9716,
              centerLng: 77.5946,
              radiusKm: 30,
              active: true,
            ),
            userv1.ServedArea(
              id: 'hyd',
              city: 'Hyderabad',
              displayName: 'Hyderabad',
              tagline: 'Glow-ups across the city',
              centerLat: 17.385,
              centerLng: 78.4867,
              radiusKm: 30,
              active: true,
            ),
          ],
        ),
      ],
      child: const SelectCityScreen(),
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
      child: const ProsScreen(
        subcategoryId: 'hair-botox',
        subcategoryName: 'Hair Botox',
      ),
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

  testWidgets('vihi pro service (scoped)', (tester) async {
    await captureScreen(
      tester,
      name: 'vihi_26_pro_service',
      overrides: [
        proStorefrontProvider('rina').overrideWith((ref) => sampleStorefront),
      ],
      child: const ProServiceScreen(
        providerId: 'rina',
        subcategoryId: 'hair-botox',
        subcategoryName: 'Hair Botox',
      ),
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

  testWidgets('vihi checkout (holds + countdown)', (tester) async {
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
      name: 'vihi_27_checkout',
      overrides: [
        bookingRepositoryProvider.overrideWith((ref) => _FakeCheckoutRepo()),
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
      child: CheckoutScreen(items: items, addressId: 'addr-1'),
    );
  });

  testWidgets('vihi shoppable book sheet', (tester) async {
    // The "book this" sheet a viewer gets when tapping the shoppable pill on a
    // Take — hydrates the linked package from the pro's storefront.
    await captureModal(
      tester,
      name: 'vihi_28_book_sheet',
      overrides: [
        proStorefrontProvider('rina').overrideWith((ref) => sampleStorefront),
      ],
      openModal: (context, ref) {
        showPackageBookingSheet(
          context,
          providerId: 'rina',
          packageId: 'p-rina',
        );
      },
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

  testWidgets('vihi slot picker disables in-cart slots', (tester) async {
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
    ];
    // Pin two slots (10:00 + 12:30) to the cart for this pro — both must render
    // struck-through + dimmed, and the default selection must skip them.
    final taken = [
      for (final at in [DateTime(2026, 6, 29, 10), DateTime(2026, 6, 29, 12, 30)])
        CartItem(
          providerId: 'rina',
          providerName: 'Rina',
          providerAvatarUrl: '',
          packageId: 'pkgX',
          subcategoryId: 'sub1',
          title: 'Booked service',
          priceMinor: 90000,
          durationMinutes: 60,
          scheduledStart: Int64(at.millisecondsSinceEpoch),
          slotLabel: '',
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
      name: 'vihi_25c_slot_sheet_taken',
      overrides: [
        proAvailabilityProvider(args).overrideWith((ref) async => avail),
        cartProvider.overrideWith(() => _SeededCart(taken)),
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
