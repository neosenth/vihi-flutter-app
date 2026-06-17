// Pivot-audit screenshots: the two most pivot-relevant pieces of UI — the
// record-only payment-method (online/cash) sheet and the completion-code
// "finish gig" sheet. Both are private widgets reachable only via show…()
// helpers (showModalBottomSheet), so they are captured at the root overlay
// level via captureModal.
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/presentation/widgets/finish_gig_sheet.dart';
import 'package:vihi/features/chat/presentation/widgets/payment_method_sheet.dart';

import '_harness.dart';

void main() {
  setUpAll(prepareTestEnv);

  testWidgets('07b payment method sheet (record-only online/cash)', (
    tester,
  ) async {
    await captureModal(
      tester,
      name: '07b_payment_method_sheet',
      openModal: (context, ref) => showPaymentMethodSheet(
        context,
        amountLabel: '₹450',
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
