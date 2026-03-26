/// Centralized route path constants for the app.
/// Use these with GoRouter's context.go / context.push.
class AppRoutes {
  AppRoutes._();

  // Auth flow
  static const String splash = '/';
  static const String language = '/language';
  static const String phone = '/phone';
  static const String otp = '/otp';

  // Onboarding
  static const String onboardingName = '/onboarding';

  // Main tabs (shell)
  static const String feed = '/feed';
  static const String search = '/search';
  static const String notifications = '/notifications';
  static const String profile = '/profile';

  // Profile & settings
  static const String settings = '/settings';
  static const String viewProfile = '/viewProfile';

  /// Path pattern for deep link: view user profile. Use [viewProfileWithUser] to build.
  /// [userId] must be the stable user ID (UUID); do not use username (see docs/USER_ID_AS_IDENTIFIER.md).
  static const String viewProfilePath = '/viewProfile/:userId';
  static String viewProfileWithUser(String userId) => '/viewProfile/$userId';
  static const String editProfile = '/editProfile';
  static const String updateUsername = '/profile/updateUsername';
  static const String jobHistory = '/jobHistory';
  static const String bidHistory = '/bidHistory';

  /// Job detail (view job, place bid). Use [jobDetailWith] to build.
  static const String jobDetailPath = '/job/:jobId';
  static String jobDetailWith(String jobId) => '/job/$jobId';
  static const String blockedAccounts = '/blockedAccounts';
  static const String appLanguage = '/appLanguage';
  static const String appUpdate = '/appUpdate';
  static const String notificationSettings = '/notificationSettings';
  static const String helpAndSupport = '/helpAndSupport';
  static const String location = '/location';
  static const String contactSupport = '/contactSupport';
  static const String reportProblem = '/reportProblem';
  static const String termsAndPrivacy = '/termsAndPrivacy';
  static const String ratingsReviews = '/ratingsReviews';
  static const String customerReviews = '/customerReviews';
  static const String followersFollowing = '/followersFollowing';

  // Chat
  static const String chat = '/chat';
  static const String chatSharedVideoFeedPath = '/chat/shared-video/:videoId';
  static String chatSharedVideoFeedWith(
    String videoId, {
    String? conversationId,
  }) {
    final base = '/chat/shared-video/$videoId';
    if (conversationId == null || conversationId.isEmpty) return base;
    final encoded = Uri.encodeQueryComponent(conversationId);
    return '$base?conversationId=$encoded';
  }

  static const String inbox = '/inbox';
  static const String confirmHiring = '/chat/confirm-hiring';
  static const String chatMediaPreview = '/chat/media-preview';
  static const String chatLocationPicker = '/chat/location-picker';

  /// Path pattern for deep link: open chat with user. Use [chatWithUser] to build.
  /// [userId] must be the stable user ID (UUID); do not use username.
  static const String chatPath = '/chat/:userId';
  static String chatWithUser(String userId) => '/chat/$userId';
  static const String camera = '/camera';
  static const String mediaPreview = '/media-preview';

  // Create post
  static const String addPost = '/addPost';
  static const String editPost = '/editPost';
  static const String chooseThumbnail = '/chooseThumbnail';
  static const String exportAndAnalysisProgress = '/exportAndAnalysisProgress';
  static const String postLocationPicker = '/postLocationPicker';
  static const String newJobPost = '/newJobPost';
  static const String postReadyOverlay = '/postReadyOverlay';

  /// Full-screen video preview (e.g. exported post video). Extra: path (String).
  static const String videoPreview = '/videoPreview';

  /// Deep link: single video by ID (e.g. from share link https://vihi.neosenth.com/v/:videoId).
  static const String videoSharePath = '/v/:videoId';
  static String videoShareWith(String videoId) => '/v/$videoId';

  /// User profile videos full-screen player. Pass [userId] and [initialIndex] via [userVideosWith].
  /// Extra: {'initialIndex': int}.
  static const String userVideosPath = '/user/:userId/videos';
  static String userVideosWith(String userId) => '/user/$userId/videos';

  /// Saved videos full-screen player (own profile only). Extra: {'initialIndex': int}.
  static const String savedVideosPath = '/saved/videos';
  static const String savedVideos = '/saved/videos';

  /// Jobs posted full-screen player. Extra: {'initialIndex': int, 'username': String}.
  static const String jobsPostedVideosPath = '/user/:userId/jobsPosted';
  static String jobsPostedVideosWith(String userId) =>
      '/user/$userId/jobsPosted';

  /// Jobs done full-screen player. Extra: {'initialIndex': int, 'username': String}.
  static const String jobsDoneVideosPath = '/user/:userId/jobsDone';
  static String jobsDoneVideosWith(String userId) => '/user/$userId/jobsDone';
}
