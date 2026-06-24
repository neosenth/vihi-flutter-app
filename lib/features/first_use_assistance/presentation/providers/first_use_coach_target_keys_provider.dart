import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FirstUseCoachTargetKeys {
  FirstUseCoachTargetKeys();

  final GlobalKey bottomNavAdd = GlobalKey(debugLabel: 'coach.bottomNavAdd');
  final GlobalKey feedInbox = GlobalKey(debugLabel: 'coach.feedInbox');
  final GlobalKey translationToggle = GlobalKey(
    debugLabel: 'coach.translationToggle',
  );
  final GlobalKey ccButton = GlobalKey(debugLabel: 'coach.ccButton');
}

final firstUseCoachTargetKeysProvider = Provider<FirstUseCoachTargetKeys>((
  ref,
) {
  return FirstUseCoachTargetKeys();
});
