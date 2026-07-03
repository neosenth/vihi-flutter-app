import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;
import 'package:vihi_api/user/v1/user.connect.client.dart';

import '../../../../core/network/api_client.dart';

/// Result wrapper for provider-account operations (mirrors ProfileResult).
class ProviderAccountResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  ProviderAccountResult.success(this.data) : error = null, isSuccess = true;
  ProviderAccountResult.failure(this.error) : data = null, isSuccess = false;
}

/// Bangalore is the launch market; provider go-live is geo-gated here, not via a
/// flag (§launch scope). The service-area centre defaults to the city centroid.
class BangaloreServiceArea {
  static const city = 'Bengaluru';
  static const centerLat = 12.9716;
  static const centerLng = 77.5946;
  static const defaultRadiusKm = 25;
}

/// A provider's service-area input (center + radius), used by incremental draft
/// saves. A (0,0) center is the "not set yet" sentinel.
typedef ServiceAreaInput = ({
  String city,
  double centerLat,
  double centerLng,
  int radiusKm,
});

/// Wraps the UserService provider facet RPCs (become-a-provider onboarding +
/// storefront management). One account, dual-role: this manages the provider
/// facet only; the client facet stays in ProfileRepository.
class ProviderAccountRepository {
  ProviderAccountRepository(this._transport);

  final Transport _transport;

  UserServiceClient get _userService => UserServiceClient(_transport);

  /// Become-a-provider: registers the provider facet with the chosen categories,
  /// service area, and headline. Server derives provider_status (LIVE once at
  /// least one category is set). Returns the created ProviderProfile.
  Future<ProviderAccountResult<userv1.ProviderProfile>> becomeProvider({
    required List<String> categoryIds,
    required String headline,
    String city = BangaloreServiceArea.city,
    double centerLat = BangaloreServiceArea.centerLat,
    double centerLng = BangaloreServiceArea.centerLng,
    int radiusKm = BangaloreServiceArea.defaultRadiusKm,
  }) async {
    try {
      final response = await _userService.becomeProvider(
        userv1.BecomeProviderRequest(
          categoryIds: categoryIds,
          headline: headline,
          serviceArea: userv1.ServiceArea(
            city: city,
            centerLat: centerLat,
            centerLng: centerLng,
            radiusKm: radiusKm,
          ),
        ),
      );
      return ProviderAccountResult.success(response.providerProfile);
    } on ConnectException catch (e) {
      return ProviderAccountResult.failure(e.message);
    } catch (e) {
      return ProviderAccountResult.failure(e.toString());
    }
  }

  /// Incrementally saves the in-progress become-a-pro draft. Creates the facet
  /// on the first save (BecomeProvider → ONBOARDING) or merges the given fields
  /// onto the existing draft (UpsertProviderProfile). Only provided fields are
  /// changed; unset fields keep their sentinels (no categories / empty headline
  /// / (0,0) area) so the journey can tell which steps remain. Pass [existing]
  /// from currentProviderProfileProvider (null = no facet yet).
  Future<ProviderAccountResult<userv1.ProviderProfile>> saveDraft({
    userv1.ProviderProfile? existing,
    List<String>? categoryIds,
    String? headline,
    ServiceAreaInput? serviceArea,
  }) async {
    if (existing == null) {
      // becomeProvider always sends an area; (0,0) means "not set yet".
      return becomeProvider(
        categoryIds: categoryIds ?? const [],
        headline: headline ?? '',
        city: serviceArea?.city ?? BangaloreServiceArea.city,
        centerLat: serviceArea?.centerLat ?? 0,
        centerLng: serviceArea?.centerLng ?? 0,
        radiusKm: serviceArea?.radiusKm ?? BangaloreServiceArea.defaultRadiusKm,
      );
    }
    final profile = userv1.ProviderProfile()..mergeFromMessage(existing);
    if (categoryIds != null) {
      profile.categoryIds
        ..clear()
        ..addAll(categoryIds);
    }
    if (headline != null) profile.headline = headline;
    if (serviceArea != null) {
      profile.serviceArea = userv1.ServiceArea(
        city: serviceArea.city,
        centerLat: serviceArea.centerLat,
        centerLng: serviceArea.centerLng,
        radiusKm: serviceArea.radiusKm,
      );
    }
    return upsertProviderProfile(profile);
  }

  /// Start-over: clears the draft details (services, headline, work area) back
  /// to empty/zero so the journey restarts at step 1. Identity verification is
  /// untouched (the user already proved who they are).
  Future<ProviderAccountResult<userv1.ProviderProfile>> resetDraft(
    userv1.ProviderProfile existing,
  ) async {
    final profile = userv1.ProviderProfile()
      ..mergeFromMessage(existing)
      ..headline = ''
      ..serviceArea = userv1.ServiceArea(
        city: BangaloreServiceArea.city,
        centerLat: 0,
        centerLng: 0,
        radiusKm: BangaloreServiceArea.defaultRadiusKm,
      );
    profile.categoryIds.clear();
    return upsertProviderProfile(profile);
  }

  /// Submits the (already-saved) provider draft for admin review. The server
  /// gates this on profile completeness AND identity verification (selfie +
  /// Aadhaar both VERIFIED), and refuses if the applicant is BLOCKED — so a
  /// failure here carries a human-readable reason describing what's missing.
  /// On success the profile moves to PENDING_REVIEW (also the resubmit path
  /// from REJECTED). Does NOT switch the account into provider mode.
  Future<ProviderAccountResult<userv1.ProviderProfile>>
  submitProviderApplication() async {
    try {
      final response = await _userService.submitProviderApplication(
        userv1.SubmitProviderApplicationRequest(),
      );
      return ProviderAccountResult.success(response.providerProfile);
    } on ConnectException catch (e) {
      return ProviderAccountResult.failure(e.message);
    } catch (e) {
      return ProviderAccountResult.failure(e.toString());
    }
  }

  /// Fetches the signed-in user's provider profile, or null if they have no
  /// provider facet yet.
  Future<ProviderAccountResult<userv1.ProviderProfile?>>
  getMyProviderProfile() async {
    try {
      final response = await _userService.getMyProviderProfile(
        userv1.GetMyProviderProfileRequest(),
      );
      return ProviderAccountResult.success(
        response.hasProviderProfile() ? response.providerProfile : null,
      );
    } on ConnectException catch (e) {
      return ProviderAccountResult.failure(e.message);
    } catch (e) {
      return ProviderAccountResult.failure(e.toString());
    }
  }

  /// Fetches another user as a public storefront (PublicUser carries the
  /// provider facet). Returns null if the user has no live provider facet, so
  /// callers can show a "not a provider" state.
  Future<ProviderAccountResult<userv1.PublicUser?>> getProviderStorefront(
    String userId,
  ) async {
    try {
      final response = await _userService.getUser(
        userv1.GetUserRequest(id: userId),
      );
      final user = response.hasUser() ? response.user : null;
      return ProviderAccountResult.success(
        (user != null && user.isProvider) ? user : null,
      );
    } on ConnectException catch (e) {
      return ProviderAccountResult.failure(e.message);
    } catch (e) {
      return ProviderAccountResult.failure(e.toString());
    }
  }

  /// Flips the pro's real-time availability toggle (Today tab). Soft pause:
  /// while false the pro stays visible in discovery but new bookings are
  /// blocked server-side; existing scheduled jobs are unaffected.
  Future<ProviderAccountResult<userv1.ProviderProfile>> setAvailability(
    bool acceptingBookings,
  ) async {
    try {
      final response = await _userService.setProviderAvailability(
        userv1.SetProviderAvailabilityRequest(
          acceptingBookings: acceptingBookings,
        ),
      );
      return ProviderAccountResult.success(response.providerProfile);
    } on ConnectException catch (e) {
      return ProviderAccountResult.failure(e.message);
    } catch (e) {
      return ProviderAccountResult.failure(e.toString());
    }
  }

  /// The pro's own service packages (active + paused) — Studio's
  /// "Services & pricing" list.
  Future<ProviderAccountResult<List<userv1.ServicePackage>>>
  listMyServicePackages() async {
    try {
      final response = await _userService.listMyServicePackages(
        userv1.ListMyServicePackagesRequest(),
      );
      return ProviderAccountResult.success(response.packages);
    } on ConnectException catch (e) {
      return ProviderAccountResult.failure(e.message);
    } catch (e) {
      return ProviderAccountResult.failure(e.toString());
    }
  }

  /// Creates (empty id) or updates one of the pro's service packages. Price is
  /// re-validated server-side against the catalog item's min/max caps.
  Future<ProviderAccountResult<userv1.ServicePackage>> upsertServicePackage(
    userv1.ServicePackage pkg,
  ) async {
    try {
      final response = await _userService.upsertServicePackage(
        userv1.UpsertServicePackageRequest(servicePackage: pkg),
      );
      return ProviderAccountResult.success(response.servicePackage);
    } on ConnectException catch (e) {
      return ProviderAccountResult.failure(e.message);
    } catch (e) {
      return ProviderAccountResult.failure(e.toString());
    }
  }

  Future<ProviderAccountResult<void>> deleteServicePackage(
    String packageId,
  ) async {
    try {
      await _userService.deleteServicePackage(
        userv1.DeleteServicePackageRequest(packageId: packageId),
      );
      return ProviderAccountResult.success(null);
    } on ConnectException catch (e) {
      return ProviderAccountResult.failure(e.message);
    } catch (e) {
      return ProviderAccountResult.failure(e.toString());
    }
  }

  /// Updates the provider profile (headline, bio, categories, service area).
  Future<ProviderAccountResult<userv1.ProviderProfile>> upsertProviderProfile(
    userv1.ProviderProfile profile,
  ) async {
    try {
      final response = await _userService.upsertProviderProfile(
        userv1.UpsertProviderProfileRequest(providerProfile: profile),
      );
      return ProviderAccountResult.success(response.providerProfile);
    } on ConnectException catch (e) {
      return ProviderAccountResult.failure(e.message);
    } catch (e) {
      return ProviderAccountResult.failure(e.toString());
    }
  }
}

final providerAccountRepositoryProvider = Provider<ProviderAccountRepository>((
  ref,
) {
  return ProviderAccountRepository(ref.watch(transportProvider));
});
