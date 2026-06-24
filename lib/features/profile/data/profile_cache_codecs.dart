import 'package:fixnum/fixnum.dart';
import 'package:vihi_api/user/v1/user.pb.dart';

import '../domain/entities/viewer_profile_data.dart';

Map<String, dynamic> encodeUserForCache(User user) {
  return {
    'id': user.id,
    'username': user.username,
    'firstName': user.firstName,
    'lastName': user.lastName,
    'bio': user.bio,
    'avatarUrl': user.avatarUrl,
    'followerCount': user.followerCount.toInt(),
    'followingCount': user.followingCount.toInt(),
    'country': user.country,
    'dateOfBirth': user.dateOfBirth,
    'gender': user.gender.value,
    'canChangeUsername': user.canChangeUsername,
    'nextUsernameChangeAt': user.nextUsernameChangeAt.toInt(),
  };
}

User decodeUserFromCache(Map<String, dynamic> json) {
  return User(
    id: (json['id'] as String?) ?? '',
    username: (json['username'] as String?) ?? '',
    firstName: (json['firstName'] as String?) ?? '',
    lastName: (json['lastName'] as String?) ?? '',
    bio: (json['bio'] as String?) ?? '',
    avatarUrl: (json['avatarUrl'] as String?) ?? '',
    followerCount: Int64((json['followerCount'] as num?)?.toInt() ?? 0),
    followingCount: Int64((json['followingCount'] as num?)?.toInt() ?? 0),
    country: (json['country'] as String?) ?? '',
    dateOfBirth: (json['dateOfBirth'] as String?) ?? '',
    gender: Gender.valueOf((json['gender'] as num?)?.toInt() ?? 0),
    canChangeUsername: (json['canChangeUsername'] as bool?) ?? false,
    nextUsernameChangeAt: Int64(
      (json['nextUsernameChangeAt'] as num?)?.toInt() ?? 0,
    ),
  );
}

Map<String, dynamic> encodeViewerProfileForCache(ViewerProfileData data) {
  return {
    'userId': data.userId,
    'username': data.username,
    'displayName': data.displayName,
    'bio': data.bio,
    'avatarUrl': data.avatarUrl,
    'postsCount': data.postsCount,
    'followersCount': data.followersCount,
    'rating': data.rating,
    'servicesCount': data.servicesCount,
    'totalRatings': data.totalRatings,
    'isFollowing': data.isFollowing,
  };
}

ViewerProfileData decodeViewerProfileFromCache(Map<String, dynamic> json) {
  return ViewerProfileData(
    userId: (json['userId'] as String?) ?? '',
    username: (json['username'] as String?) ?? '',
    displayName: (json['displayName'] as String?) ?? '',
    bio: json['bio'] as String?,
    avatarUrl: json['avatarUrl'] as String?,
    postsCount: (json['postsCount'] as String?) ?? '0',
    followersCount: (json['followersCount'] as String?) ?? '0',
    rating: (json['rating'] as String?) ?? '0',
    servicesCount: (json['servicesCount'] as String?) ?? '0',
    totalRatings: (json['totalRatings'] as String?) ?? '0',
    isFollowing: (json['isFollowing'] as bool?) ?? false,
  );
}

Map<String, dynamic> encodePublicUserForCache(PublicUser user) {
  return {
    'id': user.id,
    'username': user.username,
    'firstName': user.firstName,
    'lastName': user.lastName,
    'avatarUrl': user.avatarUrl,
    'isFollowing': user.isFollowing,
  };
}

PublicUser decodePublicUserFromCache(Map<String, dynamic> json) {
  return PublicUser(
    id: (json['id'] as String?) ?? '',
    username: (json['username'] as String?) ?? '',
    firstName: (json['firstName'] as String?) ?? '',
    lastName: (json['lastName'] as String?) ?? '',
    avatarUrl: (json['avatarUrl'] as String?) ?? '',
    isFollowing: (json['isFollowing'] as bool?) ?? false,
  );
}

Map<String, dynamic> encodePublicUserListForCache(List<PublicUser> users) {
  return {'users': users.map(encodePublicUserForCache).toList(growable: false)};
}

List<PublicUser> decodePublicUserListFromCache(Map<String, dynamic> json) {
  final rawUsers = json['users'] as List<dynamic>? ?? const [];
  return rawUsers
      .whereType<Map>()
      .map((entry) => decodePublicUserFromCache(entry.cast<String, dynamic>()))
      .where((user) => user.id.isNotEmpty)
      .toList(growable: false);
}
