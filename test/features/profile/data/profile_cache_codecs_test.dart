import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/profile/data/profile_cache_codecs.dart';
import 'package:vihi/features/profile/domain/entities/viewer_profile_data.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

void main() {
  test('user cache codec round-trip preserves fields', () {
    final user = User(
      id: 'user-1',
      username: 'neo',
      firstName: 'Neo',
      lastName: 'S',
      bio: 'builder',
      avatarUrl: 'https://media.vihi.neosenth.com/u1.png',
      followerCount: Int64(9),
      followingCount: Int64(5),
      country: 'IN',
      dateOfBirth: '2000-01-01',
      gender: Gender.GENDER_MALE,
      canChangeUsername: true,
      nextUsernameChangeAt: Int64(1234567),
    );
    final decoded = decodeUserFromCache(encodeUserForCache(user));
    expect(decoded.id, user.id);
    expect(decoded.username, user.username);
    expect(decoded.bio, user.bio);
    expect(decoded.followerCount, user.followerCount);
    expect(decoded.canChangeUsername, user.canChangeUsername);
  });

  test('viewer profile cache codec round-trip preserves fields', () {
    const data = ViewerProfileData(
      userId: 'viewer-1',
      displayName: 'Viewer',
      bio: 'bio',
      avatarUrl: 'https://media.vihi.neosenth.com/a.png',
      postsCount: '8',
      followersCount: '32',
      rating: '4.7',
      jobsDone: '11',
      totalRatings: '19',
    );
    final decoded = decodeViewerProfileFromCache(
      encodeViewerProfileForCache(data),
    );
    expect(decoded.userId, data.userId);
    expect(decoded.displayName, data.displayName);
    expect(decoded.followersCount, data.followersCount);
    expect(decoded.totalRatings, data.totalRatings);
  });
}
