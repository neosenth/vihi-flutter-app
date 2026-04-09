/// UI model for a user returned by search (search service or user service).
class UserSearchResult {
  final String id;
  final String username;
  final String displayName;
  final String firstName;
  final String lastName;
  final String? avatarUrl;
  final bool isVerified;

  const UserSearchResult({
    required this.id,
    required this.username,
    this.displayName = '',
    this.firstName = '',
    this.lastName = '',
    this.avatarUrl,
    this.isVerified = false,
  });
}
