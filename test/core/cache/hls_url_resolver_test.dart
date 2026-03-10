import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/cache/hls_url_resolver.dart';

void main() {
  test('rejects non-https URLs', () {
    expect(
      resolveHlsPlaybackUrl('http://media.vihi.neosenth.com/a.m3u8'),
      isNull,
    );
  });

  test('rejects unallowlisted hosts', () {
    expect(resolveHlsPlaybackUrl('https://example.com/a.m3u8'), isNull);
  });

  test('accepts production media host', () {
    final out = resolveHlsPlaybackUrl('https://media.vihi.neosenth.com/a.m3u8');
    expect(out, isNotNull);
  });

  test('accepts development media host', () {
    final out = resolveHlsPlaybackUrl(
      'https://media.dev.vihi.neosenth.com/a.m3u8',
    );
    expect(out, isNotNull);
  });
}
