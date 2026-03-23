import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/presentation/smart_message_action_registry.dart';

void main() {
  test('allowlists server-driven smart message actions', () {
    expect(SmartMessageActionRegistry.isAllowed('ACKNOWLEDGE_HIRE'), isTrue);
    expect(
      SmartMessageActionRegistry.isAllowed('regenerate_happy_code'),
      isTrue,
    );
    expect(
      SmartMessageActionRegistry.isAllowed('OPEN_COMPLETE_JOB_WITH_CODE_SHEET'),
      isTrue,
    );
    expect(SmartMessageActionRegistry.isAllowed('DROP_TABLE'), isFalse);
  });
}
