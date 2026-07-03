import 'package:vihi_api/user/v1/user.pb.dart';

import '../../../core/cache/proto_cache_codec.dart';
import '../domain/entities/viewer_profile_data.dart';

/// Full-fidelity proto round-trip. The previous field-by-field codec silently
/// dropped everything it didn't enumerate — most damagingly `isProvider` +
/// `providerProfile`, so every cached paint showed provider status NONE
/// ("Become a pro") even for a LIVE provider. Serializing the whole message
/// can't drift when the proto grows.
Map<String, dynamic> encodeUserForCache(User user) {
  return {'proto': encodeProtoMessageForCache(user)};
}

User decodeUserFromCache(Map<String, dynamic> json) {
  final user = decodeProtoMessageFromCache(json['proto'] as String?, User.new);
  if (user == null || user.id.trim().isEmpty) {
    // Legacy JSON-shaped entry (or corrupt payload): throwing makes the cache
    // read a miss, so the provider falls through to a network fetch.
    throw const FormatException('legacy or corrupt cached user payload');
  }
  return user;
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
