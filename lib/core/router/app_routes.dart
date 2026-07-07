/// Centralized route path constants for the app.
/// Use these with GoRouter's context.go / context.push.
class AppRoutes {
  AppRoutes._();

  // Auth flow
  static const String splash = '/';
  static const String phone = '/phone';
  static const String otp = '/otp';

  // Guest swipeable Takes player, anchored on a tapped "Watch pros at work" card
  // (the Takes tab itself uses GuestTakesPlayerScreen with no anchor).
  static const String guestTakesPlayerPath = '/guest-takes/:contentId';
  static String guestTakesPlayerWith(String contentId) =>
      '/guest-takes/$contentId';

  // Onboarding
  static const String onboardingName = '/onboarding';
  static const String selectCity = '/select-city';
  static const String addressEdit = '/address/edit';
  static const String addresses = '/addresses';

  // Main tabs — ViHi client shell: Home / Takes / Bookings / Account.
  static const String home = '/home';
  static const String takes = '/takes';
  static const String bookings = '/bookings';
  static const String account = '/account';

  /// Back-compat aliases. Most callers say "go to feed/profile" meaning the
  /// landing (Home) and account tabs; these resolve to the new ViHi tabs so
  /// existing call sites keep working without churn.
  static const String feed = home;
  static const String profile = account;

  // Reachable from the Home header (no longer bottom-nav tabs).
  static const String discover = '/discover';
  static const String search = '/search';
  static const String discoverSection = '/discover/section';
  static const String notifications = '/notifications';

  // Catalog (ViHi browse): category → service menu → pros → storefront.
  static const String categoryPath = '/category/:categoryId';
  static String categoryWith(String categoryId) => '/category/$categoryId';
  // The curated standardized package-types + combos for a subcategory.
  static const String serviceMenuPath = '/service/:subcategoryId/menu';
  static String serviceMenuWith(String subcategoryId) =>
      '/service/$subcategoryId/menu';
  static const String serviceProsPath = '/service/:subcategoryId';
  static String serviceProsWith(String subcategoryId) =>
      '/service/$subcategoryId';
  static const String proStorefrontPath = '/pro/:providerId';
  static String proStorefrontWith(String providerId) => '/pro/$providerId';
  // Focused "Pro · Service" screen: a pro's packages in one subcategory, reached
  // by tapping a pro on the Service screen. extra: subcategoryName (String).
  static const String proServicePath = '/pro/:providerId/service/:subcategoryId';
  static String proServiceWith(String providerId, String subcategoryId) =>
      '/pro/$providerId/service/$subcategoryId';

  // Multi-provider cart: add services from storefronts → cart → checkout.
  static const String cart = '/cart';
  // extra: ({List<CartItem> items, String addressId})
  static const String checkout = '/checkout';
  static const String cartConfirm = '/cart-confirm'; // extra: List<CartConfirmEntry>

  // Booking flow (escrow): Book → flow → summary → confirmation; + detail.
  static const String bookingFlowPath = '/book/:providerId'; // extra: packageId
  static String bookingFlowWith(String providerId) => '/book/$providerId';
  static const String bookingSummary = '/book-summary'; // extra: BookingDraft
  static const String bookingConfirm = '/book-confirm'; // extra: Booking
  static const String bookingDetailPath = '/booking/:bookingId';
  static String bookingDetailWith(String bookingId) => '/booking/$bookingId';
  // Pro side: job detail (en-route / start / completion-code → release).
  static const String jobDetailPath = '/job/:bookingId';
  static String jobDetailWith(String bookingId) => '/job/$bookingId';

  // Pro-mode tools (namespaced under /pro-tools to dodge the /pro/:providerId
  // storefront param route).
  static const String proAddService = '/pro-tools/add-service';
  static const String proTakes = '/pro-tools/takes';
  static const String proWorkingHours = '/pro-tools/working-hours';
  static const String proEditPublicProfile = '/pro-tools/edit-public-profile';
  static const String proServiceArea = '/pro-tools/service-area';

  // Profile & settings
  static const String settings = '/settings';
  static const String deleteAccount = '/settings/deleteAccount';
  static const String accountDeletionPending = '/accountDeletionPending';
  static const String selfieVerification =
      '/settings/identityVerification/selfie';
  static const String governmentIdVerification =
      '/settings/identityVerification/government-id';
  static const String viewProfile = '/viewProfile';

  /// Path pattern for deep link: view user profile. Use [viewProfileWithUser] to build.
  /// [userId] must be the stable user ID (UUID); do not use username (see docs/USER_ID_AS_IDENTIFIER.md).
  static const String viewProfilePath = '/viewProfile/:userId';
  static String viewProfileWithUser(String userId) => '/viewProfile/$userId';
  static const String editProfile = '/editProfile';
  static const String becomeProvider = '/become-provider';
  static const String becomeProviderDetails = '/become-provider/details';
  static const String becomeProviderReview = '/become-provider/review';
  static const String providerWelcome = '/provider-welcome';
  static const String providerStorefrontPath = '/provider/:userId';
  static String providerStorefrontWith(String userId) => '/provider/$userId';
  static const String categoryBrowse = '/browse';
  static const String savedProviders = '/saved-providers';
  static const String updateUsername = '/profile/updateUsername';
  static const String blockedAccounts = '/blockedAccounts';
  static const String appLanguage = '/appLanguage';
  static const String appUpdate = '/appUpdate';
  static const String notificationSettings = '/notificationSettings';
  static const String privacy = '/privacy';
  static const String helpAndSupport = '/helpAndSupport';
  static const String location = '/location';
  static const String contactSupport = '/contactSupport';
  static const String reportProblem = '/reportProblem';
  static const String reportSubmitted = '/reportSubmitted';
  static const String termsAndPrivacy = '/termsAndPrivacy';
  static const String ratingsReviews = '/ratingsReviews';
  static const String followersFollowing = '/followersFollowing';

  // Chat
  static const String chat = '/chat';
  static const String chatSharedVideoFeedPath = '/chat/shared-video/:contentId';
  static String chatSharedVideoFeedWith(
    String contentId, {
    String? conversationId,
  }) {
    final base = '/chat/shared-video/$contentId';
    if (conversationId == null || conversationId.isEmpty) return base;
    final encoded = Uri.encodeQueryComponent(conversationId);
    return '$base?conversationId=$encoded';
  }

  static const String inbox = '/inbox';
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
  static const String newPost = '/newPost';
  static const String postReadyOverlay = '/postReadyOverlay';

  /// Full-screen video preview (e.g. exported post video). Extra: path (String).
  static const String videoPreview = '/videoPreview';

  /// Deep link: single content item by ID (e.g. from share link https://vihi.now/v/:contentId).
  static const String videoSharePath = '/v/:contentId';
  static String videoShareWith(String contentId) => '/v/$contentId';

  /// Deep link: shared profile by username (e.g. https://vihi.now/u/:username).
  static const String sharedProfilePath = '/u/:username';
  static String sharedProfileWith(String username) =>
      '/u/${Uri.encodeComponent(username)}';

  /// Deep link: shared short code that resolves to content or profile.
  static const String sharedShortLinkPath = '/s/:shortCode';
  static String sharedShortLinkWith(String shortCode) =>
      '/s/${Uri.encodeComponent(shortCode)}';

  /// User profile videos full-screen player. Pass [userId] and [initialIndex] via [userVideosWith].
  /// Extra: {'initialIndex': int}.
  static const String userVideosPath = '/user/:userId/videos';
  static String userVideosWith(String userId) => '/user/$userId/videos';

  /// Saved videos full-screen player (own profile only). Extra: {'initialIndex': int}.
  static const String savedVideosPath = '/saved/videos';
  static const String savedVideos = '/saved/videos';
}
