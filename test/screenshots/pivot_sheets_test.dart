// Pivot escrow screenshots: the escrow booking-review sheet, the simulated PSP
// hosted-checkout sheet, and the completion-code "finish gig" sheet. All are
// private widgets reachable only via show…() helpers (showModalBottomSheet), so
// they are captured at the root overlay level via captureModal.
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/presentation/widgets/escrow_booking_sheet.dart';
import 'package:vihi/features/chat/presentation/widgets/finish_gig_sheet.dart';
import 'package:vihi/features/chat/presentation/widgets/mock_hosted_checkout_sheet.dart';

import '_harness.dart';

void main() {
  setUpAll(prepareTestEnv);

  testWidgets('07b escrow booking sheet (price + fee + escrow)', (
    tester,
  ) async {
    await captureModal(
      tester,
      name: '07b_escrow_booking_sheet',
      openModal: (context, ref) => showEscrowBookingSheet(
        context,
        serviceLabel: '₹5,000',
        feeLabel: '₹500',
        totalLabel: '₹5,500',
        peerFirstName: 'Ravi',
      ),
    );
  });

  testWidgets('07d mock hosted checkout sheet (simulated PSP)', (tester) async {
    await captureModal(
      tester,
      name: '07d_mock_hosted_checkout_sheet',
      openModal: (context, ref) => showMockHostedCheckoutSheet(
        context,
        totalLabel: '₹5,500',
        checkoutHandle: 'vihi://mock-checkout/mock_ord_demo',
        peerFirstName: 'Ravi',
      ),
    );
  });

  testWidgets('07c completion code sheet (finish gig)', (tester) async {
    await captureModal(
      tester,
      name: '07c_completion_code_sheet',
      openModal: (context, ref) =>
          showFinishGigSheet(context, peerFirstName: 'Priya'),
    );
  });
}
