import 'package:flutter/material.dart';

import '../../../../shared/widgets/location/shared_location_picker_screen.dart';
import '../../../../shared/widgets/location/shared_location_picker_types.dart';

class PostLocationPickerScreen extends StatelessWidget {
  const PostLocationPickerScreen({
    super.key,
    this.args = const SharedLocationPickerArgs.post(),
  });

  final SharedLocationPickerArgs args;

  @override
  Widget build(BuildContext context) {
    return SharedLocationPickerScreen(
      args: args.forMode(SharedLocationPickerMode.post),
    );
  }
}
