import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/booking/v1/booking.pb.dart' as bookingv1;
import 'package:vihi_api/booking/v1/booking.connect.client.dart';
import 'package:vihi_api/common/v1/pagination.pb.dart' as common;

import '../../../../core/network/api_client.dart';

/// Result wrapper for catalog browse operations.
class CatalogResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  CatalogResult.success(this.data) : error = null, isSuccess = true;
  CatalogResult.failure(this.error) : data = null, isSuccess = false;
}

/// Read access to the booking-service catalog surface (categories → services →
/// pros → storefront). Pro-set pricing: each [bookingv1.ProServiceOffer] carries
/// the pro's own [user.v1.ServicePackage] (price + duration).
class CatalogRepository {
  CatalogRepository(this._transport);

  final Transport _transport;

  BookingServiceClient get _client => BookingServiceClient(_transport);

  Future<CatalogResult<List<bookingv1.ServiceCategory>>> listCategories() async {
    try {
      final res = await _client.listServiceCategories(
        bookingv1.ListServiceCategoriesRequest(),
      );
      return CatalogResult.success(res.categories);
    } on ConnectException catch (e) {
      return CatalogResult.failure(e.message);
    } catch (e) {
      return CatalogResult.failure(e.toString());
    }
  }

  Future<CatalogResult<bookingv1.ListServicesInCategoryResponse>>
  listServicesInCategory(String categoryId) async {
    try {
      final res = await _client.listServicesInCategory(
        bookingv1.ListServicesInCategoryRequest(categoryId: categoryId),
      );
      return CatalogResult.success(res);
    } on ConnectException catch (e) {
      return CatalogResult.failure(e.message);
    } catch (e) {
      return CatalogResult.failure(e.toString());
    }
  }

  /// The admin-curated standardized package-types + combos under a subcategory.
  /// Empty when none are curated yet (browse degrades to the providers list).
  Future<CatalogResult<List<bookingv1.CatalogItem>>> listCatalogItems(
    String subcategoryId,
  ) async {
    try {
      final res = await _client.listCatalogItems(
        bookingv1.ListCatalogItemsRequest(subcategoryId: subcategoryId),
      );
      return CatalogResult.success(res.items);
    } on ConnectException catch (e) {
      return CatalogResult.failure(e.message);
    } catch (e) {
      return CatalogResult.failure(e.toString());
    }
  }

  Future<CatalogResult<List<bookingv1.ProServiceOffer>>> listProsForService({
    required String subcategoryId,
    double lat = 0,
    double lng = 0,
    int radiusKm = 0,
    bookingv1.ProSort sort = bookingv1.ProSort.PRO_SORT_RECOMMENDED,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final res = await _client.listProsForService(
        bookingv1.ListProsForServiceRequest(
          subcategoryId: subcategoryId,
          lat: lat,
          lng: lng,
          radiusKm: radiusKm,
          sort: sort,
          pagination: common.PaginationRequest(page: page, pageSize: pageSize),
        ),
      );
      return CatalogResult.success(res.offers);
    } on ConnectException catch (e) {
      return CatalogResult.failure(e.message);
    } catch (e) {
      return CatalogResult.failure(e.toString());
    }
  }

  /// "Top pros near you" — a service-agnostic, ranked list of nearby LIVE
  /// providers (rating, completed jobs, distance, top service names) for the Home
  /// rail. Sends the user's active location so the backend can filter by each
  /// provider's service area + compute distance.
  Future<CatalogResult<List<bookingv1.HomeProCard>>> listTopPros({
    double lat = 0,
    double lng = 0,
    int radiusKm = 0,
    int limit = 0,
  }) async {
    try {
      final res = await _client.listTopPros(
        bookingv1.ListTopProsRequest(
          lat: lat,
          lng: lng,
          radiusKm: radiusKm,
          limit: limit,
        ),
      );
      return CatalogResult.success(res.pros);
    } on ConnectException catch (e) {
      return CatalogResult.failure(e.message);
    } catch (e) {
      return CatalogResult.failure(e.toString());
    }
  }

  /// Backend-controlled home banners + dynamic home config (search hints +
  /// fallback city). Unauthenticated; one round trip hydrates the whole dynamic
  /// home surface.
  Future<CatalogResult<bookingv1.ListHomeBannersResponse>>
  listHomeBanners() async {
    try {
      final res = await _client.listHomeBanners(
        bookingv1.ListHomeBannersRequest(),
      );
      return CatalogResult.success(res);
    } on ConnectException catch (e) {
      return CatalogResult.failure(e.message);
    } catch (e) {
      return CatalogResult.failure(e.toString());
    }
  }

  Future<CatalogResult<bookingv1.GetProStorefrontResponse>> getProStorefront(
    String providerId,
  ) async {
    try {
      final res = await _client.getProStorefront(
        bookingv1.GetProStorefrontRequest(providerId: providerId),
      );
      return CatalogResult.success(res);
    } on ConnectException catch (e) {
      return CatalogResult.failure(e.message);
    } catch (e) {
      return CatalogResult.failure(e.toString());
    }
  }
}

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepository(ref.watch(transportProvider));
});
