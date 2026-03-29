import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/util/safe_url.dart';

void main() {
  test('accepts Google profile image hosts over https', () {
    expect(
      SafeUrl.sanitizeNetworkUrl(
        'https://lh3.googleusercontent.com/a/ACg8ocExample=s96-c',
      ),
      'https://lh3.googleusercontent.com/a/ACg8ocExample=s96-c',
    );
  });

  test('rejects untrusted hosts', () {
    expect(
      SafeUrl.sanitizeNetworkUrl('https://evil.example.com/avatar.png'),
      isNull,
    );
  });
}
