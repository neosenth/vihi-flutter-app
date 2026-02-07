/// UI model for a user returned by search (search service or user service).
class UserSearchResult {
  final String id;
  final String username;
  final String firstName;
  final String lastName;
  final String? avatarUrl;

  const UserSearchResult({
    required this.id,
    required this.username,
    this.firstName = '',
    this.lastName = '',
    this.avatarUrl,
  });
}
