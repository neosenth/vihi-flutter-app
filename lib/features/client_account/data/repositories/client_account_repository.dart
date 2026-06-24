import 'package:connectrpc/connect.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;
import 'package:vihi_api/user/v1/user.connect.client.dart';

import '../../../../core/network/api_client.dart';

/// Result wrapper for client-account operations.
class ClientAccountResult<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  ClientAccountResult.success(this.data) : error = null, isSuccess = true;
  ClientAccountResult.failure(this.error) : data = null, isSuccess = false;
}

/// The private client-account facet: saved providers + addresses. Bookings and
/// payment history are read from booking-service / payment-service elsewhere;
/// this owns the client-only relationships introduced by the pivot.
class ClientAccountRepository {
  ClientAccountRepository(this._transport);

  final Transport _transport;

  UserServiceClient get _userService => UserServiceClient(_transport);

  /// The providers the client has saved/favourited (returned as full public
  /// users, so no per-id resolution is needed).
  Future<ClientAccountResult<List<userv1.PublicUser>>>
  listSavedProviders() async {
    try {
      final response = await _userService.listSavedProviders(
        userv1.ListSavedProvidersRequest(),
      );
      return ClientAccountResult.success(response.providers);
    } on ConnectException catch (e) {
      return ClientAccountResult.failure(e.message);
    } catch (e) {
      return ClientAccountResult.failure(e.toString());
    }
  }

  Future<ClientAccountResult<void>> saveProvider(String providerId) async {
    try {
      await _userService.saveProvider(
        userv1.SaveProviderRequest(providerId: providerId),
      );
      return ClientAccountResult.success(null);
    } on ConnectException catch (e) {
      return ClientAccountResult.failure(e.message);
    } catch (e) {
      return ClientAccountResult.failure(e.toString());
    }
  }

  Future<ClientAccountResult<void>> unsaveProvider(String providerId) async {
    try {
      await _userService.unsaveProvider(
        userv1.UnsaveProviderRequest(providerId: providerId),
      );
      return ClientAccountResult.success(null);
    } on ConnectException catch (e) {
      return ClientAccountResult.failure(e.message);
    } catch (e) {
      return ClientAccountResult.failure(e.toString());
    }
  }
}

final clientAccountRepositoryProvider = Provider<ClientAccountRepository>((ref) {
  return ClientAccountRepository(ref.watch(transportProvider));
});

/// The signed-in client's saved providers.
final savedProvidersProvider =
    FutureProvider.autoDispose<List<userv1.PublicUser>>((ref) async {
      final result = await ref
          .read(clientAccountRepositoryProvider)
          .listSavedProviders();
      if (!result.isSuccess) {
        throw Exception(result.error ?? 'Failed to load saved providers');
      }
      return result.data ?? const [];
    });
