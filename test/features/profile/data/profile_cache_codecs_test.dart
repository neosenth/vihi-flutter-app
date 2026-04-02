import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/profile/data/profile_cache_codecs.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

void main() {
  test('public user list cache codecs preserve follower row fields', () {
    final users = [
      PublicUser(
        id: 'user-1',
        username: 'alice',
        firstName: 'Alice',
        lastName: 'Doe',
        avatarUrl: 'https://cdn.example/alice.jpg',
        isFollowing: true,
      ),
      PublicUser(
        id: 'user-2',
        username: 'bob',
        firstName: 'Bob',
        lastName: 'Smith',
        isFollowing: false,
      ),
    ];

    final encoded = encodePublicUserListForCache(users);
    final decoded = decodePublicUserListFromCache(encoded);

    expect(decoded, hasLength(2));
    expect(decoded[0].id, 'user-1');
    expect(decoded[0].username, 'alice');
    expect(decoded[0].firstName, 'Alice');
    expect(decoded[0].lastName, 'Doe');
    expect(decoded[0].avatarUrl, 'https://cdn.example/alice.jpg');
    expect(decoded[0].isFollowing, isTrue);
    expect(decoded[1].id, 'user-2');
    expect(decoded[1].username, 'bob');
    expect(decoded[1].firstName, 'Bob');
    expect(decoded[1].lastName, 'Smith');
    expect(decoded[1].avatarUrl, isEmpty);
    expect(decoded[1].isFollowing, isFalse);
  });
}
