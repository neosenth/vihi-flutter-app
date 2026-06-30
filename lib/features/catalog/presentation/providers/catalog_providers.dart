import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/feed/v1/feed.pb.dart' as feedv1;
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../feed/data/repositories/feed_repository.dart';
import '../../../location/presentation/providers/active_location_provider.dart';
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
///
/// Sends the user's active location so the backend can (a) filter to providers
/// whose own service-area radius covers the user and (b) populate `distance_km`
/// (which drives the "Nearest" sort + distance pills). `radius_km` stays 0 — the
/// server keys coverage off each PROVIDER's radius, not the caller's.
final prosForServiceProvider = FutureProvider.autoDispose
    .family<List<bookingv1.ProServiceOffer>, String>((
      ref,
      subcategoryId,
    ) async {
      final loc = ref.watch(activeLocationProvider).asData?.value.active;
      final r = await ref
          .read(catalogRepositoryProvider)
          .listProsForService(
            subcategoryId: subcategoryId,
            lat: loc?.lat ?? 0,
            lng: loc?.lng ?? 0,
          );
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

/// "Top pros near you" on Home — service-agnostic, ranked nearby LIVE providers
/// (rating, completed jobs, distance, top service names). Threads the active
/// location so the backend filters by service area + computes distance. The Home
/// section hides itself when empty.
final topProsProvider =
    FutureProvider.autoDispose<List<bookingv1.HomeProCard>>((ref) async {
      final loc = ref.watch(activeLocationProvider).asData?.value.active;
      final r = await ref
          .read(catalogRepositoryProvider)
          .listTopPros(lat: loc?.lat ?? 0, lng: loc?.lng ?? 0);
      if (!r.isSuccess) {
        throw Exception(r.error ?? 'Failed to load top pros');
      }
      return r.data ?? const [];
    });

/// The Home "Watch pros at work" rail — recent shoppable pro Takes across
/// creators as feed items (thumbnail/caption/creator/linkedPackageId). Empty
/// when none exist; the Home section hides itself.
final homeTakesProvider = FutureProvider.autoDispose<List<feedv1.FeedItem>>((
  ref,
) async {
  final r = await ref.read(feedRepositoryProvider).getWatchProsFeed();
  if (!r.isSuccess) {
    throw Exception(r.error ?? 'Failed to load takes');
  }
  return r.data?.items ?? const [];
});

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
