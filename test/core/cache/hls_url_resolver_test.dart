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

  test('blocks allowlisted HLS until the proxy is ready', () {
    final out = resolveHlsPlaybackUrl('https://media.vihi.neosenth.com/a.m3u8');
    expect(out, isNull);
  });

  test('accepts loopback proxy URLs for manifest fetches', () {
    final out = parseManifestFetchUri(
      'http://127.0.0.1:8080/proxy?url=https%3A%2F%2Fmedia.vihi.neosenth.com%2Fa.m3u8',
    );
    expect(out, isNotNull);
    expect(isProxyUri(out!), isTrue);
  });
}
