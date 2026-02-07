/// UI model for a hashtag returned by discover search.
class HashtagSearchResult {
  final String id;
  final String name;
  final int useCount;

  const HashtagSearchResult({
    required this.id,
    required this.name,
    this.useCount = 0,
  });
}
