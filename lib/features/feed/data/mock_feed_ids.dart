/// Hardcoded video IDs for the feed until the feed API is integrated.
/// For You and Following each have a list; the resolver will call
/// [VideoRepository.getPlaybackURLs] per ID to get hls_url, thumbnail_url, vtt_url.
const List<String> forYouVideoIds = [
  // Add real video IDs when backend is available; empty list shows placeholder.
];

const List<String> followingVideoIds = [
  // Add real video IDs when backend is available.
];
