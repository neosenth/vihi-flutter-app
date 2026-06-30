import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vihi_api/user/v1/user.connect.client.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '../../../core/network/api_client.dart';
import '../../booking/presentation/providers/booking_providers.dart';

/// Saved-address mutations (create/update/delete) wrapping the existing
/// user-service RPCs. `ListAddresses` is already consumed via
/// [clientAddressesProvider]; these wire up the previously-unused write paths.
class AddressMutations {
  AddressMutations(this._ref);

  final Ref _ref;

  UserServiceClient get _client =>
      UserServiceClient(_ref.read(transportProvider));

  Future<userv1.ClientAddress> upsert(userv1.ClientAddress address) async {
    final res = await _client.upsertAddress(
      userv1.UpsertAddressRequest(address: address),
    );
    _ref.invalidate(clientAddressesProvider);
    return res.address;
  }

  Future<void> delete(String addressId) async {
    await _client.deleteAddress(
      userv1.DeleteAddressRequest(addressId: addressId),
    );
    _ref.invalidate(clientAddressesProvider);
  }
}

final addressMutationsProvider = Provider<AddressMutations>(
  (ref) => AddressMutations(ref),
);
