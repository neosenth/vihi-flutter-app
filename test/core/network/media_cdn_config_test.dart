import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/network/media_cdn_config.dart';

void main() {
  test('extracts media token from Set-Cookie header', () {
    final token = extractMediaTokenFromSetCookie(
      'session=xyz; Path=/, vihi_media_token=media-token-123; Path=/; HttpOnly',
    );

    expect(token, 'media-token-123');
  });

  test('allowed host check accepts known media host', () {
    expect(isAllowedMediaCdnHost('media.vihi.neosenth.com'), isTrue);
  });
}
