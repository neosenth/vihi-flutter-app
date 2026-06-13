import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the shared display-name resolver in lib/core/util/user_display_name.dart.
///
/// Resolving a person's display name with a username fallback is presentation
/// logic and must go through `userFullNameOrUsername` / `userFirstNameOrUsername`
/// / `userUsernameLabel`, not hand-rolled `displayName.isNotEmpty ? displayName :
/// username` chains (which drift and skip the firstName/lastName/userId cascade).
/// This test fails if the inline pattern reappears anywhere under lib/.
void main() {
  // Matches `<x>displayName(.trim()).isNotEmpty ? <...displayName...> : <...username>`.
  // Deliberately does NOT match field mappings (`displayName: x ? x : null`),
  // @handle fallbacks (`fullName.isNotEmpty ? fullName : '@username'`), or
  // both-present combos (`displayName.isNotEmpty && username.isNotEmpty ? ...`).
  final inlineChain = RegExp(
    r'displayName(\.trim\(\))?\.isNotEmpty\s*\?\s*[^:;]*\bdisplayName\b[^:;]*:\s*[^;,)]*\busername\b',
    dotAll: true,
  );

  test('no hand-rolled displayName-or-username resolution chains in lib/', () {
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      // The shared helper is the one place this resolution legitimately lives.
      if (entity.path.endsWith('core/util/user_display_name.dart')) continue;
      if (inlineChain.hasMatch(entity.readAsStringSync())) {
        offenders.add(entity.path);
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'Use the helpers in lib/core/util/user_display_name.dart instead of '
          'inline displayName-or-username chains. Offending files:\n'
          '${offenders.join('\n')}',
    );
  });
}
