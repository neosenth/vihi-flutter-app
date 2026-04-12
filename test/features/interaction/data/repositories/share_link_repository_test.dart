import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:vihi/features/interaction/data/repositories/share_link_repository.dart';

void main() {
  test('resolveShortLink returns canonical app path payload', () async {
    final repository = ShareLinkRepository(
      baseUrl: 'https://vihi.neosenth.com',
      client: MockClient((request) async {
        expect(
          request.url.toString(),
          'https://vihi.neosenth.com/api/short-links/abc123/resolve',
        );
        return http.Response(
          jsonEncode({
            'short_code': 'abc123',
            'target_type': 'content',
            'target_id': '394875f7-34ff-4aeb-bbdd-c6145c0ee808',
            'content_id': '394875f7-34ff-4aeb-bbdd-c6145c0ee808',
            'redirect_url':
                'https://vihi.neosenth.com/v/394875f7-34ff-4aeb-bbdd-c6145c0ee808',
            'app_path': '/v/394875f7-34ff-4aeb-bbdd-c6145c0ee808',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final resolved = await repository.resolveShortLink('abc123');

    expect(resolved, isNotNull);
    expect(resolved!.targetType, 'content');
    expect(resolved.contentId, '394875f7-34ff-4aeb-bbdd-c6145c0ee808');
    expect(resolved.appPath, '/v/394875f7-34ff-4aeb-bbdd-c6145c0ee808');
  });

  test('resolveShortLink returns null for not found', () async {
    final repository = ShareLinkRepository(
      baseUrl: 'https://vihi.neosenth.com',
      client: MockClient((request) async => http.Response('not found', 404)),
    );

    final resolved = await repository.resolveShortLink('missing');

    expect(resolved, isNull);
  });
}
