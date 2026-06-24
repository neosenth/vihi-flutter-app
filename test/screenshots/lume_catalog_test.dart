import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:vihi/features/catalog/presentation/screens/category_screen.dart';
import 'package:vihi/features/catalog/presentation/screens/pro_screen.dart';
import 'package:vihi/features/catalog/presentation/screens/pros_screen.dart';
import 'package:vihi/features/notifications/presentation/providers/notification_providers.dart';
import 'package:vihi/features/shell/presentation/screens/lume_home_screen.dart';

import '_catalog_fixtures.dart';
import '_harness.dart';

// Renders the Lumé Phase-1 browse flow (Home / Category / Pros / Storefront)
// to PNG with sample fixtures (no backend). Run: flutter test test/screenshots/
void main() {
  setUpAll(prepareTestEnv);

  testWidgets('lume home (browse)', (tester) async {
    await captureScreen(
      tester,
      name: 'lume_20_home',
      overrides: [
        notificationsUnreadCountProvider.overrideWith((ref) => 3),
        serviceCategoriesProvider.overrideWith((ref) => sampleCategories),
        topProsProvider.overrideWith((ref) => sampleOffers),
        homeTakesProvider.overrideWith((ref) => sampleTakes),
      ],
      child: const LumeHomeScreen(),
    );
  });

  testWidgets('lume category grid', (tester) async {
    await captureScreen(
      tester,
      name: 'lume_21_category',
      overrides: [
        servicesInCategoryProvider('hair').overrideWith((ref) => sampleHairServices),
      ],
      child: const CategoryScreen(categoryId: 'hair'),
    );
  });

  testWidgets('lume pros list', (tester) async {
    await captureScreen(
      tester,
      name: 'lume_22_pros',
      overrides: [
        prosForServiceProvider('hair-botox').overrideWith((ref) => sampleOffers),
      ],
      child: const ProsScreen(subcategoryId: 'hair-botox'),
    );
  });

  testWidgets('lume pro storefront', (tester) async {
    await captureScreen(
      tester,
      name: 'lume_23_storefront',
      overrides: [
        proStorefrontProvider('rina').overrideWith((ref) => sampleStorefront),
      ],
      child: const ProScreen(providerId: 'rina'),
    );
  });
}
