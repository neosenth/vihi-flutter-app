import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/network/media_url.dart';

void main() {
  test('adds token query param for allowed CDN host', () {
    final url = addMediaTokenToCdnUrl(
      'https://media.vihi.neosenth.com/path/master.m3u8',
      'abc123',
    );

    expect(url, contains('token=abc123'));
  });

  test('does not add token for untrusted host', () {
    final url = addMediaTokenToCdnUrl(
      'https://evil.example/path/master.m3u8',
      'abc123',
    );

    expect(url, 'https://evil.example/path/master.m3u8');
  });

  test('stable cache key strips token', () {
    final key = stableMediaCacheKey(
      'https://media.vihi.neosenth.com/path/master.m3u8?token=abc123&quality=720',
    );

    expect(key, isNot(contains('token=')));
    expect(key, contains('quality=720'));
  });
}
