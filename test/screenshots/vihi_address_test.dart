import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/location/presentation/screens/address_edit_screen.dart';
import 'package:vihi_api/user/v1/user.pb.dart' as userv1;

import '_harness.dart';

// Captures the Add/Edit address screen's label pill selector:
//  - new address -> Home pill active, no free-text field
//  - existing custom label -> Other pill active + the "name this address" field
void main() {
  setUpAll(prepareTestEnv);

  testWidgets('vihi address edit (home pill)', (tester) async {
    await captureScreen(
      tester,
      name: 'vihi_address_edit_home',
      child: const AddressEditScreen(),
    );
  });

  testWidgets('vihi address edit (other pill + field)', (tester) async {
    await captureScreen(
      tester,
      name: 'vihi_address_edit_other',
      child: AddressEditScreen(
        existing: userv1.ClientAddress(
          id: 'addr-1',
          label: 'Mom’s place',
          line1: 'Startup Lane 384, 1st A Main Rd, 7th Block',
          area: '7th Block',
          city: 'Bengaluru',
          lat: 12.93,
          lng: 77.62,
        ),
      ),
    );
  });
}
