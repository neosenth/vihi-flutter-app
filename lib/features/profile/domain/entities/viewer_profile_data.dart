/// Data for displaying another user's profile (e.g. from deep link or API).
class ViewerProfileData {
  final String userId;
  final String displayName;
  final String? bio;
  final String? avatarUrl;
  final String postsCount;
  final String followersCount;
  final String rating;
  final String jobsDone;

  const ViewerProfileData({
    required this.userId,
    required this.displayName,
    this.bio,
    this.avatarUrl,
    this.postsCount = '0',
    this.followersCount = '0',
    this.rating = '0',
    this.jobsDone = '0',
  });
}
