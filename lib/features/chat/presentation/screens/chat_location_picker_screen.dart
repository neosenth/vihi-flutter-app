import 'package:flutter/material.dart';

import '../../../../shared/widgets/location/shared_location_picker_screen.dart';
import '../../../../shared/widgets/location/shared_location_picker_types.dart';

class ChatLocationPickerScreen extends StatelessWidget {
  const ChatLocationPickerScreen({
    super.key,
    this.args = const SharedLocationPickerArgs.chat(),
  });

  final SharedLocationPickerArgs args;

  @override
  Widget build(BuildContext context) {
    return SharedLocationPickerScreen(
      args: args.forMode(SharedLocationPickerMode.chat),
    );
  }
}
