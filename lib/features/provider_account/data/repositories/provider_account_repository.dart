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
