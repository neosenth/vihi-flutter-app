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
    version: 2,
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

  static const quotesReceivedList = ApiCachePolicy(
    namespace: 'quotes.received_list',
    ttl: Duration(minutes: 5),
  );

  static const quotesPlacedList = ApiCachePolicy(
    namespace: 'quotes.placed_list',
    ttl: Duration(minutes: 5),
  );

  static const quotesGigView = ApiCachePolicy(
    namespace: 'quotes.gig_view',
    ttl: Duration(minutes: 5),
  );

  static const inboxList = ApiCachePolicy(
    namespace: 'inbox.list',
    ttl: Duration(minutes: 3),
  );

  static const discoverSectionPage = ApiCachePolicy(
    namespace: 'discover.section_page',
    ttl: Duration(minutes: 5),
    version: 2,
  );

  static const searchOverlayResults = ApiCachePolicy(
    namespace: 'search.overlay.results',
    ttl: Duration(minutes: 5),
    version: 2,
  );

  static const searchMixedResults = ApiCachePolicy(
    namespace: 'search.query.results',
    ttl: Duration(minutes: 10),
    version: 2,
  );

  static const searchAutocomplete = ApiCachePolicy(
    namespace: 'search.autocomplete',
    ttl: Duration(minutes: 5),
  );
}
