class ApiCachePolicy {
  const ApiCachePolicy({
    required this.namespace,
    required this.ttl,
    this.version = 1,
  });

  final String namespace;
  final Duration ttl;
  final int version;
}

class ApiCachePolicies {
  static const currentUserProfile = ApiCachePolicy(
    namespace: 'profile.current_user',
    ttl: Duration(minutes: 20),
  );

  static const viewerProfile = ApiCachePolicy(
    namespace: 'profile.viewer',
    ttl: Duration(minutes: 15),
  );

  static const followersList = ApiCachePolicy(
    namespace: 'profile.followers_list',
    ttl: Duration(minutes: 10),
  );

  static const followingList = ApiCachePolicy(
    namespace: 'profile.following_list',
    ttl: Duration(minutes: 10),
  );

  static const feedPage = ApiCachePolicy(
    namespace: 'feed.page',
    ttl: Duration(minutes: 10),
  );

  static const notificationsList = ApiCachePolicy(
    namespace: 'notifications.list',
    ttl: Duration(minutes: 5),
  );
}
