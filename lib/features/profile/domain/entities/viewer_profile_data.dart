/// Data for displaying another user's profile (e.g. from deep link or API).
class ViewerProfileData {
  final String userId;

  /// Username/handle (e.g. aman_singhal).
  final String username;

  /// Human-friendly display name (e.g. Rahul Singh).
  final String displayName;

  final String? bio;
  final String? avatarUrl;
  final String postsCount;
  final String followersCount;
  final String rating;
  final String servicesCount;
  final String totalRatings;

  /// True if the current user follows this profile; from API.
  final bool isFollowing;

  const ViewerProfileData({
    required this.userId,
    required this.username,
    required this.displayName,
    this.bio,
    this.avatarUrl,
    this.postsCount = '0',
    this.followersCount = '0',
    this.rating = '0',
    this.servicesCount = '0',
    this.totalRatings = '0',
    this.isFollowing = false,
  });
}
