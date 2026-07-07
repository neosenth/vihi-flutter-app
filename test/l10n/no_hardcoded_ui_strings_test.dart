import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _allowedStringLiterals = <String>{'John', 'Doe', 'john_doe', '📍', ' · '};

final _visibleStringPatterns = <RegExp>[
  RegExp(
    r'''(?:Text|SelectableText|TextSpan)\([ \t]*(?:const[ \t]+)?['"](?<text>[^'"]+)['"]''',
    multiLine: true,
  ),
  RegExp(
    r'''(?:hintText|labelText|semanticLabel|tooltip):[ \t]*['"](?<text>[^'"]+)['"]''',
    multiLine: true,
  ),
  RegExp(
    r'''SnackBar\([ \t]*content:[ \t]*(?:const[ \t]+)?Text\(['"](?<text>[^'"]+)['"]''',
    multiLine: true,
  ),
];

Iterable<File> _dartFiles(Directory directory) sync* {
  for (final entity in directory.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    if (entity.path.contains('/l10n/')) continue;
    yield entity;
  }
}

String _stripComments(String source) {
  final withoutBlockComments = source.replaceAll(
    RegExp(r'/\*[\s\S]*?\*/', multiLine: true),
    '',
  );
  return withoutBlockComments.replaceAll(
    RegExp(r'^\s*//.*$', multiLine: true),
    '',
  );
}

void main() {
  test('new visible Flutter UI strings go through l10n', () {
    final failures = <String>[];

    for (final file in _dartFiles(Directory('lib'))) {
      final source = _stripComments(file.readAsStringSync());
      for (final pattern in _visibleStringPatterns) {
        for (final match in pattern.allMatches(source)) {
          final text = match.namedGroup('text')!;
          if (_allowedStringLiterals.contains(text)) continue;
          failures.add('${file.path}:${match.start}: "$text"');
        }
      }
    }

    expect(
      failures,
      isEmpty,
      reason:
          'User-facing strings should use context.l10n/AppLocalizations. '
          'Add a narrow allowlist only for non-language examples or symbols.\n'
          '${failures.join('\n')}',
    );
  });
}
