import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/cache/cache_key_builder.dart';

void main() {
  group('buildApiCacheKey', () {
    test('is stable for map key ordering', () {
      final keyA = buildApiCacheKey(
        namespace: 'profile.viewer',
        userScope: 'u1::u2',
        args: {
          'page': 1,
          'filters': {'b': true, 'a': false},
        },
      );
      final keyB = buildApiCacheKey(
        namespace: 'profile.viewer',
        userScope: 'u1::u2',
        args: {
          'filters': {'a': false, 'b': true},
          'page': 1,
        },
      );
      expect(keyA, keyB);
    });

    test('changes when args change', () {
      final keyA = buildApiCacheKey(
        namespace: 'feed.page',
        userScope: 'user-1',
        args: {'mode': 'forYou', 'page': 1},
      );
      final keyB = buildApiCacheKey(
        namespace: 'feed.page',
        userScope: 'user-1',
        args: {'mode': 'following', 'page': 1},
      );
      expect(keyA == keyB, isFalse);
    });
  });
}
