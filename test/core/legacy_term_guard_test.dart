// Guards against pre-pivot marketplace language creeping back into the app.
// The gig/quote/hiring model was removed in the beauty pivot — any of these
// tokens in lib/ source or user-facing ARB copy is a regression.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Forbidden pre-pivot tokens, matched as whole words (case-insensitive).
final _forbidden = RegExp(
  r'\b(gig|gigs|quote|quotes|quoting|quoter|hiring|hired|freelancer|hirer)\b',
  caseSensitive: false,
);

/// Vetted allowlist: file paths (relative) where a match is legitimate.
/// Keep this list empty unless a genuinely non-marketplace usage appears
/// (e.g. a word like "gigabyte" — none exist today).
const _allowedPaths = <String>{};

void main() {
  test('no pre-pivot marketplace terms in lib/ dart source', () {
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (_allowedPaths.contains(entity.path)) continue;
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (_forbidden.hasMatch(lines[i])) {
          offenders.add('${entity.path}:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'Pre-pivot marketplace terms found — the gig/quote/hiring model was '
          'removed in the beauty pivot:\n${offenders.join('\n')}',
    );
  });

  test('no pre-pivot marketplace terms in any locale ARB', () {
    final offenders = <String>[];
    final arbFiles = Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.arb'));
    for (final file in arbFiles) {
      final map = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      map.forEach((key, value) {
        if (_forbidden.hasMatch(key) ||
            (value is String && _forbidden.hasMatch(value))) {
          offenders.add('${file.path}: $key');
        }
      });
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'Pre-pivot marketplace copy found in localization:\n'
          '${offenders.join('\n')}',
    );
  });
}
