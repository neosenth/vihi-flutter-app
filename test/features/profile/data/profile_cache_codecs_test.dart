import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/profile/data/profile_cache_codecs.dart';
import 'package:vihi/features/profile/domain/entities/viewer_profile_data.dart';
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

  test('viewer profile cache codec preserves username field', () {
    const profile = ViewerProfileData(
      userId: 'user-1',
      username: 'rahul.singh',
      displayName: 'Rahul Singh',
      bio: 'Trusted local electrician',
      avatarUrl: 'https://media.vihi.neosenth.com/avatar.jpg',
      postsCount: '24',
      followersCount: '2100',
      rating: '4.5',
      servicesCount: '20',
      totalRatings: '23',
      isFollowing: false,
    );

    final encoded = encodeViewerProfileForCache(profile);
    final decoded = decodeViewerProfileFromCache(encoded);

    expect(decoded.userId, profile.userId);
    expect(decoded.username, profile.username);
    expect(decoded.displayName, profile.displayName);
    expect(decoded.totalRatings, profile.totalRatings);
  });
}
