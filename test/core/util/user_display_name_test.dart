import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/util/user_display_name.dart';

void main() {
  group('userFullNameOrUsername', () {
    test('uses full display name when available', () {
      expect(
        userFullNameOrUsername(
          displayName: 'Aman Sharma',
          username: 'aman.sharma',
        ),
        'Aman Sharma',
      );
    });

    test('falls back to username when display name is missing', () {
      expect(userFullNameOrUsername(username: 'aman.sharma'), 'aman.sharma');
    });
  });

  group('userFirstNameOrUsername', () {
    test('uses first token of display name', () {
      expect(
        userFirstNameOrUsername(displayName: 'Aman Sharma', username: 'aman'),
        'Aman',
      );
    });

    test('falls back to username when display name is missing', () {
      expect(userFirstNameOrUsername(username: 'aman.sharma'), 'aman.sharma');
    });

    test('falls back to shortened user id when username is missing', () {
      expect(
        userFirstNameOrUsername(userId: 'abcdefghijklmnopqrstuv'),
        'abcdefgh…',
      );
    });
  });

  group('userUsernameLabel', () {
    test('prefixes username with @', () {
      expect(userUsernameLabel(username: 'aman'), '@aman');
    });

    test('does not duplicate @ prefix', () {
      expect(userUsernameLabel(username: '@aman'), '@aman');
    });
  });
}
