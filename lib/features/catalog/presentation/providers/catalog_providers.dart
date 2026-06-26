import 'package:flutter/widgets.dart' show Gradient;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../data/repositories/catalog_repository.dart';

/// Top-level service categories (parent_id empty).
final serviceCategoriesProvider =
    FutureProvider.autoDispose<List<bookingv1.ServiceCategory>>((ref) async {
      final r = await ref.read(catalogRepositoryProvider).listCategories();
      if (!r.isSuccess) {
        throw Exception(r.error ?? 'Failed to load categories');
      }
      return (r.data ?? const []).where((c) => c.parentId.isEmpty).toList();
    });

/// A category + its bookable subcategories.
final servicesInCategoryProvider = FutureProvider.autoDispose
    .family<bookingv1.ListServicesInCategoryResponse, String>((
      ref,
      categoryId,
    ) async {
      final r = await ref
          .read(catalogRepositoryProvider)
          .listServicesInCategory(categoryId);
      if (!r.isSuccess) {
        throw Exception(r.error ?? 'Failed to load services');
      }
      return r.data ?? bookingv1.ListServicesInCategoryResponse();
    });

/// Admin-curated standardized package-types + combos under a subcategory.
/// Empty when none curated; the browse flow degrades to the providers list.
final catalogItemsForServiceProvider = FutureProvider.autoDispose
    .family<List<bookingv1.CatalogItem>, String>((ref, subcategoryId) async {
      final r = await ref
          .read(catalogRepositoryProvider)
          .listCatalogItems(subcategoryId);
      if (!r.isSuccess) {
        throw Exception(r.error ?? 'Failed to load catalog items');
      }
      return r.data ?? const [];
    });

/// Pros offering a given service, with their own price (pro-set pricing).
final prosForServiceProvider = FutureProvider.autoDispose
    .family<List<bookingv1.ProServiceOffer>, String>((
      ref,
      subcategoryId,
    ) async {
      final r = await ref
          .read(catalogRepositoryProvider)
          .listProsForService(subcategoryId: subcategoryId);
      if (!r.isSuccess) {
        throw Exception(r.error ?? 'Failed to load pros');
      }
      return r.data ?? const [];
    });

/// A pro's public storefront (profile + active packages + ratings).
final proStorefrontProvider = FutureProvider.autoDispose
    .family<bookingv1.GetProStorefrontResponse, String>((
      ref,
      providerId,
    ) async {
      final r = await ref
          .read(catalogRepositoryProvider)
          .getProStorefront(providerId);
      if (!r.isSuccess) {
        throw Exception(r.error ?? 'Failed to load storefront');
      }
      return r.data ?? bookingv1.GetProStorefrontResponse();
    });

/// "Top pros near you" on Home. No dedicated RPC yet (needs a default service /
/// ranking), so this is empty in production and overridden with fixtures for
/// screenshots; the Home section hides itself when empty.
final topProsProvider =
    FutureProvider.autoDispose<List<bookingv1.ProServiceOffer>>(
      (ref) async => const [],
    );

/// A short service-video teaser for the Home "Takes" strip. Takes get a real
/// service-tagged feed in Phase 3; empty in production for now.
class HomeTake {
  const HomeTake({
    required this.caption,
    required this.gradient,
    this.proName,
    this.duration,
  });

  final String caption;
  final Gradient gradient;
  final String? proName;
  final String? duration;
}

final homeTakesProvider = FutureProvider.autoDispose<List<HomeTake>>(
  (ref) async => const [],
);

/// Backend-controlled home banners + dynamic home config (search hints +
/// fallback city). One fetch hydrates the whole dynamic home surface. Errors
/// surface to the UI, which degrades to the static gradient/copy fallback.
final homeBannersProvider =
    FutureProvider.autoDispose<bookingv1.ListHomeBannersResponse>((ref) async {
      final r = await ref.read(catalogRepositoryProvider).listHomeBanners();
      if (!r.isSuccess) {
        throw Exception(r.error ?? 'Failed to load home banners');
      }
      return r.data ?? bookingv1.ListHomeBannersResponse();
    });

/// The first active banner for a slot (e.g. 'HERO', 'PROMO'), or null if none.
/// Banners arrive ordered by (placement, sort_order), so the first match wins.
bookingv1.HomeBanner? bannerForPlacement(
  bookingv1.ListHomeBannersResponse res,
  String placement,
) {
  for (final b in res.banners) {
    if (b.placement.toUpperCase() == placement.toUpperCase()) return b;
  }
  return null;
}

/// Best display name for a public user (first+last, else username).
String publicUserName(userv1.PublicUser u) {
  final full = [
    u.firstName,
    u.lastName,
  ].where((s) => s.trim().isNotEmpty).join(' ').trim();
  if (full.isNotEmpty) return full;
  return u.username.isNotEmpty ? u.username : 'Pro';
}
