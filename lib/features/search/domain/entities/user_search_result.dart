/// UI model for a user returned by search (search service or user service).
class UserSearchResult {
  final String id;
  final String username;
  final String displayName;
  final String firstName;
  final String lastName;
  final String? avatarUrl;
  final bool isFollowing;
  final bool followsViewer;
  final bool isFollowLoading;

  const UserSearchResult({
    required this.id,
    required this.username,
    this.displayName = '',
    this.firstName = '',
    this.lastName = '',
    this.avatarUrl,
    this.isFollowing = false,
    this.followsViewer = false,
    this.isFollowLoading = false,
  });

  UserSearchResult copyWith({
    String? id,
    String? username,
    String? displayName,
    String? firstName,
    String? lastName,
    String? avatarUrl,
    bool? isFollowing,
    bool? followsViewer,
    bool? isFollowLoading,
  }) {
    return UserSearchResult(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isFollowing: isFollowing ?? this.isFollowing,
      followsViewer: followsViewer ?? this.followsViewer,
      isFollowLoading: isFollowLoading ?? this.isFollowLoading,
    );
  }
}
