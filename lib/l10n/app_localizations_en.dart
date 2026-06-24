// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'ViHi';

  @override
  String get continueButton => 'Continue';

  @override
  String get cancel => 'Cancel';

  @override
  String get skip => 'Skip';

  @override
  String get save => 'Save';

  @override
  String get done => 'Done';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get search => 'Search';

  @override
  String get home => 'Home';

  @override
  String get discover => 'Discover';

  @override
  String get retry => 'Retry';

  @override
  String get chooseLanguageTitle => 'Choose your\nlanguage';

  @override
  String get chooseLanguageSubtitle =>
      'Please choose your preferred language to continue. This will update app\'s content.';

  @override
  String get searchLanguage => 'Search Language';

  @override
  String get phoneScreenTitle => 'Enter your\nphone number';

  @override
  String get phoneScreenSubtitle => 'We will send you a verification code';

  @override
  String get otpTitle => 'Enter OTP';

  @override
  String get otpSubtitle =>
      'You would\'ve received a 6 digit code on your phone';

  @override
  String get resendCode => 'Resend Code';

  @override
  String resendCodeIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get didNotReceiveCode => 'Didn\'t receive the code?';

  @override
  String get splashTitle => 'Welcome to ViHi';

  @override
  String get splashSubtitle => 'Connect, Share, Inspire';

  @override
  String get getStarted => 'Get Started';

  @override
  String get onboardingNameTitle => 'What\'s your name?';

  @override
  String get onboardingNameSubtitle => 'Add your name so others can find you';

  @override
  String get firstName => 'First Name';

  @override
  String get lastName => 'Last Name';

  @override
  String get onboardingDobTitle => 'When\'s your birthday?';

  @override
  String get onboardingDobSubtitle =>
      'ViHi uses your birthday to confirm you meet the 18+ requirement and personalize your experience.';

  @override
  String get minimumAgeRequirement => 'You must be at least 18 to use ViHi.';

  @override
  String get selectDate => 'Select Date';

  @override
  String get onboardingProfileTitle => 'Set up your profile';

  @override
  String get onboardingProfileSubtitle =>
      'Add a photo and username to complete your profile';

  @override
  String get username => 'Username';

  @override
  String get usernameAvailable => 'Username is available';

  @override
  String get usernameTaken => 'Username is already taken';

  @override
  String get addPhoto => 'Add Photo';

  @override
  String get changePhoto => 'Change Photo';

  @override
  String get onboardingPermissionsTitle => 'Enable permissions';

  @override
  String get onboardingPermissionsSubtitle =>
      'These permissions help us provide a better experience';

  @override
  String get cameraPermission => 'Camera';

  @override
  String get cameraPermissionDesc => 'Take photos and videos';

  @override
  String get microphonePermission => 'Microphone';

  @override
  String get microphonePermissionDesc => 'Record audio for videos';

  @override
  String get notificationPermission => 'Notifications';

  @override
  String get notificationPermissionDesc => 'Stay updated with latest activity';

  @override
  String get allowAll => 'Allow All';

  @override
  String get onboardingFollowTitle => 'People you may know';

  @override
  String get onboardingFollowSubtitle => 'Follow some accounts to get started';

  @override
  String get follow => 'Follow';

  @override
  String get following => 'Following';

  @override
  String get profileTitle => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get gigRadius => 'Gig Radius';

  @override
  String get showOnlyNearbyGigs => 'Show only nearby gigs';

  @override
  String get gigRadiusPreferenceSubtitle =>
      'Limits your gig discovery to the immediate local area for faster travel.';

  @override
  String gigRadiusValue(int value) {
    return '$value km';
  }

  @override
  String get turnOnCaptions => 'Turn on Captions';

  @override
  String get showCaptionsWhileWatchingVideos =>
      'Show captions while watching videos';

  @override
  String get captionSize => 'Caption Size';

  @override
  String get captionSizeSmall => 'Small';

  @override
  String get captionSizeDefault => 'Default';

  @override
  String get captionSizeMedium => 'Medium';

  @override
  String get captionSizeLarge => 'Large';

  @override
  String get captionSizeExtraLarge => 'Extra Large';

  @override
  String get captionPreview => 'Caption preview';

  @override
  String get captionsPreparingTitle => 'Captions are being prepared';

  @override
  String get captionsPreparingMessage =>
      'Caption options will appear here as soon as they are ready.';

  @override
  String get helpSupport => 'Help & Support';

  @override
  String get about => 'About';

  @override
  String get welcomeToVihi => 'Welcome to ViHi!';

  @override
  String get logout => 'Logout';

  @override
  String get logoutConfirmTitle => 'Logout';

  @override
  String get logoutConfirmMessage => 'Are you sure you want to logout?';

  @override
  String get feedForYou => 'For You';

  @override
  String get feedFollowing => 'Following';

  @override
  String get feedGigs => 'Gigs';

  @override
  String get quote => 'Quote';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorNetwork => 'Connection error. Please check your internet.';

  @override
  String get offlineBannerMessage =>
      'You\'re offline. Some features may be limited.';

  @override
  String get errorInvalidOtp => 'Invalid OTP. Please try again.';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get or => 'Or';

  @override
  String get signWithGoogle => 'Sign with Google';

  @override
  String get wrongCodeTryAgain => 'Wrong Code, please try again';

  @override
  String get failedToGetIdToken => 'Failed to get ID token';

  @override
  String get phoneNumberNotSet => 'Phone number not set';

  @override
  String get blockedAccounts => 'Blocked Accounts';

  @override
  String get unblock => 'Unblock';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get fullName => 'Full Name';

  @override
  String get gender => 'Gender';

  @override
  String get bioAbout => 'Bio / About';

  @override
  String get phoneNo => 'Phone no.';

  @override
  String get gigHistory => 'Gig History';

  @override
  String get quoteHistory => 'Quote History';

  @override
  String get profilePosts => 'Posts';

  @override
  String get profileFollowers => 'Followers';

  @override
  String get profileRatings => 'Ratings';

  @override
  String get profileGigs => 'Gigs';

  @override
  String get postUploadedSuccess => 'Post uploaded successfully!';

  @override
  String get videoFeedComingSoon => 'Video Feed Coming Soon';

  @override
  String get connectBackendToLoadVideos => 'Connect to backend to load videos';

  @override
  String get addAudio => 'Add Voiceover';

  @override
  String get royaltyFreeMusic => 'Royalty Free Music';

  @override
  String get browseBuiltInLibrary => 'Browse our built-in library';

  @override
  String get yourMusic => 'Your Music';

  @override
  String get pickFromDevice => 'Pick from your device';

  @override
  String get recordVoice => 'Record Voice';

  @override
  String get recordYourOwnNarration => 'Record your own narration';

  @override
  String get add => 'Add';

  @override
  String get segmentRemoved => 'Segment removed';

  @override
  String get segmentAdded => 'Segment added!';

  @override
  String get audioRemoved => 'Audio removed';

  @override
  String get exportError => 'Export Error';

  @override
  String get failedToRenderVideo => 'Failed to render video';

  @override
  String get processingVideo => 'Processing Video...';

  @override
  String get exporting => 'Exporting...';

  @override
  String get failedToDownloadMusic => 'Failed to download music. Try again.';

  @override
  String get libraryMusicApplied => 'Library Music Applied';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get cameraAccess => 'Camera Access';

  @override
  String get photoLibraryAccess => 'Photo Library Access';

  @override
  String get cameraAccessMessage =>
      'ViHi uses your camera so you can take a profile photo when you choose. This helps others recognize you.';

  @override
  String get photoLibraryAccessMessage =>
      'ViHi uses your photo library so you can choose a profile photo when you choose. This helps others recognize you.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get cameraDisabled => 'Camera Disabled';

  @override
  String get photosDisabled => 'Photos Disabled';

  @override
  String get cameraDisabledMessage =>
      'Camera access is disabled. Open Settings, allow Camera for ViHi, then return here to take photos.';

  @override
  String get photosDisabledMessage =>
      'Photo library access is disabled. Open Settings, allow Photos for ViHi, then return here to select photos.';

  @override
  String get deny => 'Deny';

  @override
  String get ok => 'OK';

  @override
  String get inbox => 'Inbox';

  @override
  String get searchInbox => 'Search inbox...';

  @override
  String get inboxFilterAll => 'All';

  @override
  String get inboxFilterUnread => 'Unread';

  @override
  String get inboxFilterGigs => 'Gigs';

  @override
  String get inboxWorkflowQuoteAccepted => 'Quote accepted';

  @override
  String get inboxWorkflowHired => 'Hired';

  @override
  String get inboxWorkflowStartRequested => 'Start requested';

  @override
  String get inboxWorkflowInProgress => 'In progress';

  @override
  String get inboxWorkflowCompletionRequested => 'Completion requested';

  @override
  String get inboxWorkflowReviewPending => 'Review pending';

  @override
  String get inboxWorkflowCancellationPending => 'Cancellation pending';

  @override
  String get inboxWorkflowGigUpdate => 'Gig update';

  @override
  String inboxWorkflowActiveGigs(int count) {
    return '$count active gigs';
  }

  @override
  String get typeAMessage => 'Type a message...';

  @override
  String get messages => 'Messages';

  @override
  String get noChatsYet => 'No chats yet';

  @override
  String get noChatsDescription =>
      'When you connect with someone, your conversations will appear here.';

  @override
  String get accept => 'Accept';

  @override
  String get reject => 'Reject';

  @override
  String get decline => 'Decline';

  @override
  String get connectionRequest => 'Connection Request';

  @override
  String get viewProfile => 'View Profile';

  @override
  String get hired => 'Hired';

  @override
  String get confirmHiring => 'Confirm Hiring';

  @override
  String get confirmHiringTitle => 'You\'re about to hire';

  @override
  String get addPost => 'Add Post';

  @override
  String get newPost => 'New Post';

  @override
  String get createGigPost => 'Create Gig Post';

  @override
  String get selectMedia => 'Select Media';

  @override
  String get nextStep => 'Next';

  @override
  String get alerts => 'Alerts';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get noNotificationsDescription =>
      'When you get notifications, they\'ll show up here.';

  @override
  String get ratingsAndReviews => 'Ratings & Reviews';

  @override
  String get notificationSettings => 'Notification Settings';

  @override
  String get notification => 'Notification';

  @override
  String get privacy => 'Privacy';

  @override
  String get language => 'Language';

  @override
  String get locationSettings => 'Location Settings';

  @override
  String get clearCache => 'Clear cache';

  @override
  String get cacheCleared => 'Cache cleared';

  @override
  String get reportProblem => 'Report Problem';

  @override
  String get account => 'Account';

  @override
  String get preferences => 'Preferences';

  @override
  String get support => 'Support';

  @override
  String get developerSettingsSectionTitle => 'Developer';

  @override
  String get restartOnboardingFlow => 'Restart onboarding flow';

  @override
  String get continueToChat => 'Continue to chat';

  @override
  String get youAreHired => 'You\'re hired!';

  @override
  String get hiredExclamation => 'Hired!';

  @override
  String youHaveBeenHiredBy(String name) {
    return 'You have been hired by $name!\nTime to get to work.';
  }

  @override
  String hiringOfConfirmed(String name) {
    return 'Hiring of $name is confirmed!\nHelp is on the way.';
  }

  @override
  String get yesHire => 'Yes, hire';

  @override
  String get confirmHiringQuestion => 'Confirm Hiring?';

  @override
  String areYouSureWantToHire(String name) {
    return 'Are you sure you want to hire\n$name?';
  }

  @override
  String get notificationsDisabled => 'Notifications Disabled';

  @override
  String get notificationsDisabledMessage =>
      'Notifications are disabled. Open Settings, allow Notifications for ViHi, then return here to receive updates.';

  @override
  String get notificationsDisabledInlineMessage =>
      'Turn them on for messages, quotes, and activity updates.';

  @override
  String get locationDisabled => 'Location Disabled';

  @override
  String get locationDisabledMessage =>
      'Location access is disabled. Open Settings, allow Location for ViHi, then return here to use this feature.';

  @override
  String get reportUser => 'Report User';

  @override
  String get reportUserMessage =>
      'Please select the reason for reporting this user.';

  @override
  String get report => 'Report';

  @override
  String get reportWhyTitle => 'Why are you reporting this account?';

  @override
  String get reportWhySubtitle =>
      'Your report is anonymous and helps keep ViHi safe.';

  @override
  String get reportWhyPostTitle => 'Why are you reporting this post?';

  @override
  String get reportWhyPostSubtitle =>
      'Your report is anonymous and helps keep ViHi safe.';

  @override
  String get reportReasonFake => 'Fake or impersonating someone';

  @override
  String get reportReasonScam => 'Scam or fraudulent activity';

  @override
  String get reportReasonMisleading =>
      'Misleading service provider information';

  @override
  String get reportReasonHarassment => 'Harassment or abusive behavior';

  @override
  String get reportReasonSpam => 'Spam account';

  @override
  String get reportReasonIllegal => 'Offering illegal or unsafe services';

  @override
  String get reportReasonSuspicious => 'Suspicious activity';

  @override
  String get reportReasonOther => 'Other';

  @override
  String get reportOtherPlaceholder => 'Write your reason of report here.';

  @override
  String get reportThanksTitle => 'Report Submitted!';

  @override
  String get reportThanksMessage =>
      'Thanks for letting us know. Our team will review this shortly. Your report is confidential.';

  @override
  String get reportThanksButton => 'Home';

  @override
  String get reportAndBlock => 'Report and Block';

  @override
  String blockUsername(String username) {
    return 'Block $username';
  }

  @override
  String get blockUser => 'Block User';

  @override
  String get blockUserMessage =>
      'Are you sure you want to block this user? You will no longer receive messages from them.';

  @override
  String get chatSafetyActionError =>
      'Unable to complete this action right now.';

  @override
  String get chatSafetyStatusError =>
      'We couldn\'t verify the block status for this conversation.';

  @override
  String get chatDeleteChat => 'Delete chat';

  @override
  String get chatDeleteChatTitle => 'Delete this chat?';

  @override
  String get chatDeleteChatMessage =>
      'This conversation will be removed from your inbox.';

  @override
  String get chatDeleteChatSuccess => 'Chat deleted';

  @override
  String chatUnblockTitle(String username) {
    return 'Unblock $username?';
  }

  @override
  String get chatUnblockMessage => 'They will be able to message you again.';

  @override
  String get chatBlockedByPeerTitle => 'You can\'t message this account';

  @override
  String get chatBlockedByPeerMessage =>
      'This account has restricted this conversation.';

  @override
  String get chatBlockedByYouMessage =>
      'You blocked this account. Unblock them to send messages again.';

  @override
  String get chatBlockedSendMessageError =>
      'You can no longer send messages in this conversation.';

  @override
  String chatBlockSuccess(String username) {
    return '$username blocked';
  }

  @override
  String chatUnblockSuccess(String username) {
    return '$username unblocked';
  }

  @override
  String get block => 'Block';

  @override
  String get shareProfile => 'Share profile';

  @override
  String get profileTabVideos => 'Videos';

  @override
  String get profileTabGigsPosted => 'Gigs Posted';

  @override
  String get profileTabGigsDone => 'Gigs Done';

  @override
  String get profileTabSaved => 'Saved';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderOther => 'Other';

  @override
  String get genderPreferNotToSay => 'Prefer not to say';

  @override
  String get dateOfBirth => 'Date of birth';

  @override
  String get country => 'Country';

  @override
  String get change => 'Change';

  @override
  String nextUsernameChange(String date) {
    return 'Next change: $date';
  }

  @override
  String get tapAgainToExit => 'Tap again to Exit';

  @override
  String get stopExportTitle => 'Stop export?';

  @override
  String get backToEditorExportMessage =>
      'If you go back to the editor, the current export will be stopped and you\'ll need to export again. Go back?';

  @override
  String get backExportGoBackMessage =>
      'If you go back, export will be stopped and you\'ll need to export again. Continue?';

  @override
  String get goBack => 'Go back';

  @override
  String get stay => 'Stay';

  @override
  String get select => 'Select';

  @override
  String get mediaPickerRecents => 'Recents';

  @override
  String get mediaPickerPhotos => 'Photos';

  @override
  String get mediaPickerVideos => 'Videos';

  @override
  String get mediaPickerAllAlbums => 'All Albums';

  @override
  String get mediaPickerSelectAlbum => 'Select album';

  @override
  String get updateReadyTitle => 'Update ready';

  @override
  String get updateReadyMessage => 'Restart now to apply the latest changes.';

  @override
  String get restartNow => 'Restart Now';

  @override
  String get remindMeIn5Min => 'Remind me in 5 min';

  @override
  String get updateAvailableTitle => 'Update available';

  @override
  String get updateAvailableMessage =>
      'A new version is available on the Play Store. Update now to get the latest features.';

  @override
  String get update => 'Update';

  @override
  String get appUpdate => 'App update';

  @override
  String get appStore => 'App Store';

  @override
  String get playStore => 'Play Store';

  @override
  String get shorebird => 'Shorebird';

  @override
  String get appUpdateInstalledVersion => 'Current version';

  @override
  String get appUpdateCheckAgain => 'Check again';

  @override
  String appUpdateCheckAgainCountdown(int seconds) {
    return 'Check again in ${seconds}s';
  }

  @override
  String get appUpdateStatusNotChecked => 'Not checked yet';

  @override
  String get appUpdateStatusUnsupported => 'Unavailable';

  @override
  String get appUpdateStatusChecking => 'Checking for updates...';

  @override
  String get appUpdateStatusUpToDate => 'Up to date';

  @override
  String get appUpdateStatusAvailable => 'Update available';

  @override
  String get appUpdateStatusInProgress => 'Update in progress';

  @override
  String get appUpdateStatusDownloaded => 'Ready to finish';

  @override
  String get appUpdateStatusOpenStore => 'Open in Play Store';

  @override
  String get appUpdateStatusError => 'Couldn\'t check right now';

  @override
  String get appUpdateDownloadUpdate => 'Update now';

  @override
  String get appUpdateRestartToInstall => 'Restart to finish';

  @override
  String get appUpdateOpenPlayStore => 'Open Play Store';

  @override
  String get appUpdateDownloadPatch => 'Update now';

  @override
  String get appUpdateInstallNow => 'Install now';

  @override
  String get appUpdateRequiredFromPlayStore => 'Required from Play Store';

  @override
  String get appUpdatePatchForCurrentVersion => 'Patch for current version';

  @override
  String get appUpdateShorebirdOutdated => 'Patch available';

  @override
  String get appUpdateShorebirdRestartRequired => 'Restart required';

  @override
  String get appUpdateShorebirdUnavailable => 'Unavailable in this build';

  @override
  String get appUpdateShorebirdBlockedByPlayStore =>
      'Play Store update takes priority';

  @override
  String get appUpdateIosTitle => 'Updates come through the App Store';

  @override
  String get appUpdateIosPlaceholder =>
      'Install new versions from the App Store on iPhone. If an already-downloaded update needs a restart, you can finish it here.';

  @override
  String get appUpdateCheckingMessage =>
      'We\'re checking whether a newer version is available for your app.';

  @override
  String get appUpdateUpToDateMessage =>
      'You already have the latest available version of the app.';

  @override
  String get appUpdateAvailableMessageSimple =>
      'A newer version of the app is ready. Update now to keep everything current.';

  @override
  String get appUpdateStoreRequiredCardMessage =>
      'A newer required version is available in the Play Store. Install it now so store releases always stay ahead of patches.';

  @override
  String get appUpdateStoreInProgressCardMessage =>
      'The required Play Store update is already in progress. Keep the app open until it finishes.';

  @override
  String get appUpdateStoreInstallReadyCardMessage =>
      'The required Play Store update is ready to finish installing.';

  @override
  String get appUpdateInProgressMessage =>
      'Your update is being prepared. Keep the app open until it finishes.';

  @override
  String get appUpdateReadyMessage =>
      'The update has been downloaded. Restart the app to finish installing it.';

  @override
  String get appUpdatePatchAvailableMessage =>
      'A patch is available for the version already installed on this device.';

  @override
  String get appUpdatePatchReadyAutoRestartMessage =>
      'The patch is ready. Restart now and the app will relaunch automatically.';

  @override
  String get appUpdateCloseAppToApply => 'Close app to apply';

  @override
  String get appUpdateReopenManuallyMessage =>
      'Update downloaded. Close and reopen the app to apply it.';

  @override
  String get appUpdateOpenStoreMessage =>
      'Get the latest version from the Play Store.';

  @override
  String get appUpdateStoreRequiredTitle => 'Required from Play Store';

  @override
  String get appUpdateStoreRequiredMessage =>
      'A newer store version is required before this app can keep receiving the right updates. Update from Google Play to continue.';

  @override
  String get appUpdateStoreInstallRequiredTitle =>
      'Finish required Play Store update';

  @override
  String get appUpdateStoreInstallRequiredMessage =>
      'The required Play Store update is ready to install. Finish installing it now so this device stays on the latest supported version.';

  @override
  String get appUpdateUnsupportedBuildTitle =>
      'Updates aren\'t available in this build';

  @override
  String get appUpdateUnsupportedBuildMessage =>
      'Install the Play Store version of the app on this device to receive updates here.';

  @override
  String get appUpdateErrorMessage =>
      'We couldn\'t complete the update check right now. Please try again in a moment.';

  @override
  String appUpdateCurrentPatch(int number) {
    return 'Current patch: $number';
  }

  @override
  String appUpdateNextPatch(int number) {
    return 'Downloaded patch: $number';
  }

  @override
  String appUpdateAvailableVersionCode(int code) {
    return 'Available version code: $code';
  }

  @override
  String appUpdateStalenessDays(int days) {
    return 'Available for $days day(s)';
  }

  @override
  String get shareWith => 'Share with';

  @override
  String get whatsapp => 'Whatsapp';

  @override
  String get whatsappStatus => 'Whatsapp Status';

  @override
  String get snapchat => 'Snapchat';

  @override
  String get copyLink => 'Copy Link';

  @override
  String get share => 'Share';

  @override
  String get send => 'Send';

  @override
  String get writeAMessageHint => 'Write a message…';

  @override
  String get linkCopied => 'Link copied to clipboard';

  @override
  String get gigRibbonView => 'View';

  @override
  String get gigDetailsUrgent => 'Urgent';

  @override
  String get gigDetailsGigCompleted => 'Gig completed';

  @override
  String get gigDetailsCancelGig => 'Cancel gig';

  @override
  String get gigDetailsReject => 'Decline';

  @override
  String get gigDetailsHire => 'Hire';

  @override
  String get gigHistoryAll => 'All';

  @override
  String get gigHistoryThisMonth => 'This month';

  @override
  String get gigHistoryCompleted => 'Completed';

  @override
  String get gigHistoryEmpty => 'No gigs yet.';

  @override
  String get quoteHistoryAll => 'All';

  @override
  String get quoteHistoryHired => 'Hired';

  @override
  String get quoteHistoryPending => 'Pending';

  @override
  String get quoteHistoryRejected => 'Declined';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsPauseAllTitle => 'Pause all';

  @override
  String get notificationsPauseAllSubtitle =>
      'Temporarily pause all notifications';

  @override
  String get notificationsPushOnlyInfo =>
      'These settings affect push notifications only. In-app alerts and chat banners will still appear.';

  @override
  String get notificationsSystemAlerts => 'System Alerts';

  @override
  String get notificationsSocialSection => 'Social';

  @override
  String get notificationsNewGigPostings => 'New gigs';

  @override
  String get notificationsQuoteStatusUpdates => 'Quote Status Updates';

  @override
  String get notificationsLikes => 'Likes';

  @override
  String get notificationsFollows => 'Follows';

  @override
  String get notificationsMessagesSection => 'Messages';

  @override
  String get notificationsDirectMessages => 'Direct Messages';

  @override
  String get notificationsComments => 'Comments';

  @override
  String get notificationsMentions => 'Mentions';

  @override
  String get notificationsReplies => 'Replies';

  @override
  String get notificationsVideoSection => 'Video';

  @override
  String get notificationsVideoUpdates => 'Video Updates';

  @override
  String get notificationsPromotionSection => 'Promotion';

  @override
  String get notificationsPersonalizedOffers => 'Personalized offers';

  @override
  String get notificationsNewsletter => 'Newsletter';

  @override
  String get contactSupportIntro =>
      'Contact us or report the issue below. Our team will reach out to you as soon as it would be possible.';

  @override
  String get contactSupportSectionCustomerSupport => 'Customer Support';

  @override
  String get contactSupportEmailLabel => 'Email address';

  @override
  String get contactSupportEmailValue => 'hello@neosenth.com';

  @override
  String get contactSupportReportProblemSubtitle =>
      'Submit an issue or a technical complaint here';

  @override
  String get helpSupportSectionContactUs => 'Contact Us';

  @override
  String get helpSupportSectionFaq => 'Frequently Asked Questions';

  @override
  String get helpSupportContactSupportButton => 'Contact Support';

  @override
  String get helpSupportFaqQ1 => 'How to post a gig?';

  @override
  String get helpSupportFaqA1 =>
      'Go to the Feed tab and tap the + button, or open the Gigs section and tap \"Post a gig\". Fill in the details and publish.';

  @override
  String get helpSupportFaqQ2 => 'What payment methods are supported?';

  @override
  String get helpSupportFaqA2 =>
      'We support card payments, UPI, and wallet. You can add or change payment methods in Settings.';

  @override
  String get helpSupportFaqQ3 => 'How do I verify my account?';

  @override
  String get helpSupportFaqA3 =>
      'Complete your profile and add a phone number. We may send a verification code or link to verify your identity.';

  @override
  String get helpSupportFaqQ4 => 'Can I cancel a hired service?';

  @override
  String get helpSupportFaqA4 =>
      'Yes. Open the gig or quote details and use \"Cancel\" before work starts. Refunds follow our cancellation policy.';

  @override
  String get reportProblemIssueTitleLabel => 'Issue Title';

  @override
  String get reportProblemIssueTitleHint => 'eg. Unable to upload gig video';

  @override
  String get reportProblemDescriptionLabel => 'Description';

  @override
  String get reportProblemDescriptionHint => 'Describe your problem here';

  @override
  String get reportProblemSupportingText => 'Supporting text';

  @override
  String get reportProblemUploadProofLabel => 'Upload Proof';

  @override
  String get reportProblemUploadButtonTitle => 'Add Images or Videos';

  @override
  String get reportProblemUploadMoreButtonTitle => 'Add more images or videos';

  @override
  String reportProblemAttachmentsSelected(int current, int max) {
    return '$current/$max selected';
  }

  @override
  String get reportProblemVideoAttachment => 'Video attachment';

  @override
  String get reportProblemImageAttachment => 'Image attachment';

  @override
  String get reportProblemUploadButtonSubtitle =>
      'Upto 3 files (Max 100MB each)';

  @override
  String get reportProblemSubmitButton => 'Submit';

  @override
  String get customerReviews => 'Customer reviews';

  @override
  String get gigDetailsAccept => 'Accept';

  @override
  String get gigQuoteUnavailable => 'QUOTE (Unavailable)';

  @override
  String get gigViewQuote => 'VIEW QUOTE';

  @override
  String get gigQuoteAction => 'QUOTE';

  @override
  String get selectedDate => 'Selected Date';

  @override
  String get myQuotesTitle => 'My Quotes';

  @override
  String get quotesFilterAll => 'All';

  @override
  String get quotesFilterHired => 'Hired';

  @override
  String get quotesFilterPending => 'Pending';

  @override
  String get quotesFilterRejected => 'Declined';

  @override
  String get quotesNoQuotes => 'No quotes yet.';

  @override
  String get quotesCancelConfirmTitle => 'Cancel this Quote?';

  @override
  String get quotesCancelConfirmMessage =>
      'Are you sure you want to cancel this quote? This action cannot be undone.';

  @override
  String get quotesKeepQuote => 'Keep Quote';

  @override
  String get quotesConfirmCancel => 'Confirm Cancel';

  @override
  String get quotesCancelSuccess => 'Quote cancelled successfully';

  @override
  String get quotesCancelError => 'Failed to cancel quote';

  @override
  String get quotesViewDetails => 'View Details';

  @override
  String get quotesCancelling => 'Cancelling...';

  @override
  String get quotesCancelQuote => 'Cancel Quote';

  @override
  String get quotesStatusPending => 'Pending';

  @override
  String get quotesStatusAccepted => 'Accepted';

  @override
  String get quotesStatusRejected => 'Declined';

  @override
  String get quotesStatusWithdrawn => 'Withdrawn';

  @override
  String get quotesStatusHired => 'Hired';

  @override
  String get quotesStatusUnknown => 'Unknown';

  @override
  String get quoteDetailsYourAmount => 'Your quote amount';

  @override
  String get quoteDetailsGigDescription => 'Gig description';

  @override
  String quoteDetailsSubmittedAt(String time) {
    return 'Submitted $time';
  }

  @override
  String get quoteDetailsRejectedMessage =>
      'This quote was declined. Explore other gigs and keep applying.';

  @override
  String get quoteDetailsChatWithClient => 'Chat with client';

  @override
  String get gigDetailTitle => 'Gig';

  @override
  String get quotesSectionTitle => 'Quotes';

  @override
  String get couldNotLoadQuotes => 'Could not load quotes';

  @override
  String get quoteAcceptedMessage =>
      'Quote shortlisted. Chat to confirm details.';

  @override
  String get quoteRejectedMessage => 'Quote declined';

  @override
  String get failedToAcceptQuote => 'Failed to accept quote';

  @override
  String get failedToRejectQuote => 'Could not decline quote';

  @override
  String get hiredSuccessMessage => 'Hired! You can chat in the conversation.';

  @override
  String get failedToHire => 'Failed to hire';

  @override
  String get quoterLabel => 'Pro';

  @override
  String get chatAction => 'Chat';

  @override
  String get gigNotFound => 'Gig not found';

  @override
  String gigQuoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count quotes',
      one: '1 quote',
    );
    return '$_temp0';
  }

  @override
  String get gigPostedByYou =>
      'You posted this gig. View quotes from the gig detail.';

  @override
  String get gigQuotedingClosed => 'Quoting is closed for this gig.';

  @override
  String get quoteAlreadyPlacedNotice =>
      'You\'ve already placed a quote on this gig.';

  @override
  String quotesLeftToday(int count) {
    return 'Quotes left today: $count';
  }

  @override
  String get noQuotesLeftToday =>
      'You have no quotes left today. Try again tomorrow.';

  @override
  String get quoteAmountLabel => 'Amount (INR)';

  @override
  String get quotePitchLabel => 'Pitch (optional)';

  @override
  String get submitQuoteAction => 'Submit quote';

  @override
  String get enterValidAmount => 'Enter a valid amount';

  @override
  String get pitchTooLong => 'Pitch is too long';

  @override
  String get quoteQueuedOffline => 'Quote will be placed when online';

  @override
  String get quotePlacedSuccess => 'Quote placed successfully';

  @override
  String get quoteSourceUnavailable =>
      'Source video is unavailable. This gig can no longer accept quotes.';

  @override
  String get quotePlaceError => 'Failed to place quote';

  @override
  String get quotesQuotaUnavailable => 'Quota unavailable';

  @override
  String get quotesTimeJustNow => 'Just now';

  @override
  String quotesTimeMinsAgo(int minutes) {
    return '$minutes mins ago';
  }

  @override
  String quotesTimeHrsAgo(int hours) {
    return '$hours hrs ago';
  }

  @override
  String quotesTimeDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String quotesLeft(int left, int total) {
    return '$left/$total Left';
  }

  @override
  String get gigLabel => 'Gig';

  @override
  String quoteCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count quotes',
      one: '1 quote',
    );
    return '$_temp0';
  }

  @override
  String get remoteLabel => 'Remote';

  @override
  String distanceAwayLabel(int km) {
    return '$km km away';
  }

  @override
  String get moreLabel => 'more';

  @override
  String get lessLabel => 'less';

  @override
  String get editPostLabel => 'Edit Post';

  @override
  String get deletePostLabel => 'Delete';

  @override
  String get deleteVideoTitle => 'Delete Video';

  @override
  String get deleteVideoConfirmation =>
      'Are you sure you want to delete this video? This action cannot be undone.';

  @override
  String get notInterestedInPost => 'Not Interested in this post';

  @override
  String get reportLabel => 'Report';

  @override
  String get interestedInPost => 'Interested in this post';

  @override
  String get notInterestedInVideo => 'I\'m not interested in this video';

  @override
  String notInterestedInCreator(String username) {
    return 'I\'m not interested in @$username';
  }

  @override
  String get alreadySeenVideo => 'I\'ve already seen this video';

  @override
  String get otherLabel => 'Other';

  @override
  String get notInterestedTitle => 'Not Interested';

  @override
  String get reportReasonHateSpeech => 'Hate Speech';

  @override
  String get reportReasonViolence => 'Violence';

  @override
  String get reportReasonNudity => 'Nudity';

  @override
  String get reportReasonMisinformation => 'Misinformation';

  @override
  String get reportReasonCopyright => 'Copyright';

  @override
  String get reportReasonSelfHarm => 'Self-Harm';

  @override
  String get reportVideoReasonFake => 'Fake or misleading';

  @override
  String get reportVideoReasonScam => 'Scam or fraud attempt';

  @override
  String get reportVideoReasonInappropriate =>
      'Inappropriate or offensive content';

  @override
  String get reportVideoReasonDangerous => 'Dangerous or illegal activity';

  @override
  String get reportVideoReasonHarassment => 'Harassment or abusive language';

  @override
  String get reportVideoReasonNudity => 'Nudity or sexual activity';

  @override
  String get reportVideoReasonPrivacy => 'Privacy violation';

  @override
  String get originalSoundLabel => 'Original Sound';

  @override
  String get creatorLabel => 'creator';

  @override
  String get userLabel => 'User';

  @override
  String get searchHint => 'Search';

  @override
  String get copyLinkLabel => 'Copy link';

  @override
  String get whatsappLabel => 'WhatsApp';

  @override
  String get smsLabel => 'SMS';

  @override
  String get facebookLabel => 'Facebook';

  @override
  String get threadsLabel => 'Threads';

  @override
  String get moreShareLabel => 'More';

  @override
  String get linkCopiedMessage => 'Link copied to clipboard';

  @override
  String get commentsTitle => 'Comments';

  @override
  String get noCommentsMessage => 'No comments yet.';

  @override
  String get writeCommentHint => 'What do you think of this?';

  @override
  String get replyAction => 'Reply';

  @override
  String viewReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count replies',
      one: '1 reply',
    );
    return 'View $_temp0';
  }

  @override
  String get hideReplies => 'Hide replies';

  @override
  String get editCommentAction => 'Edit comment';

  @override
  String get deleteCommentAction => 'Delete comment';

  @override
  String get deleteCommentTitle => 'Delete comment?';

  @override
  String get deleteCommentConfirmation => 'This comment will be removed.';

  @override
  String get reportCommentTitle => 'Report Comment';

  @override
  String get commentReportedMessage =>
      'Comment reported. Thank you for keeping the community safe.';

  @override
  String get alreadyReportedComment => 'You\'ve already reported this comment.';

  @override
  String commentTooLongError(int max) {
    return 'Comment must be $max characters or fewer';
  }

  @override
  String replyingToLabel(String username) {
    return 'Replying to @$username';
  }

  @override
  String get editingCommentLabel => 'Editing comment';

  @override
  String get alertsFilterAll => 'All';

  @override
  String get alertsFilterQuotes => 'Quotes';

  @override
  String get alertsFilterLikes => 'Likes';

  @override
  String get alertsFilterComments => 'Comments';

  @override
  String get alertsFilterFollowers => 'Followers';

  @override
  String get alertTitleNewLike => 'New Like';

  @override
  String get alertTitleNewComment => 'New Comment';

  @override
  String get alertTitleMention => 'Mention';

  @override
  String get alertTitleReply => 'Reply';

  @override
  String get alertTitleNewFollower => 'New Follower';

  @override
  String get alertTitleNewMessage => 'New Message';

  @override
  String get alertTitleVideoReady => 'Video Ready';

  @override
  String get alertTitleMilestone => 'Milestone';

  @override
  String get alertTitleAlert => 'Alert';

  @override
  String get alertTitleQuoteAlert => 'Quote alert';

  @override
  String get alertSubtitleNewFollowerNoActor => 'You have a new follower.';

  @override
  String alertSubtitleNewFollowerActor(String actor) {
    return '$actor started following you.';
  }

  @override
  String get alertSubtitleDefaultNoActor => 'You have a new update.';

  @override
  String alertSubtitleDefaultActor(String actor) {
    return '$actor sent an update.';
  }

  @override
  String get alertQuoteBestMatch => 'Best match';

  @override
  String get alertQuoteHighlyRated => 'Highly Rated';

  @override
  String alertQuoteSubtitle(String actor) {
    return '$actor sent a quote.';
  }

  @override
  String get alertQuoteSubtitleFallback => 'Someone sent a quote.';

  @override
  String get alertQuoteOutcomeAccepted => 'Your quote was accepted.';

  @override
  String get alertQuoteOutcomeRejected => 'Your quote was declined.';

  @override
  String get alertQuoteQuotaRefunded => 'Your quote quota has been refunded.';

  @override
  String get alertSectionToday => 'Today';

  @override
  String get alertSectionYesterday => 'Yesterday';

  @override
  String get alertSectionLast7Days => 'Last 7 Days';

  @override
  String get alertSectionOlder => 'Older';

  @override
  String get alertActorAnd => 'and';

  @override
  String alertActorOthers(int count) {
    return '$count others';
  }

  @override
  String get alertTailLikedYourVideo => 'liked your video';

  @override
  String get alertTailStartedFollowingYou => 'started following you';

  @override
  String get alertTailCommented => 'commented:';

  @override
  String get alertTailCommentedOnYourVideo => 'commented on your video';

  @override
  String get alertTailMentionedYou => 'mentioned you:';

  @override
  String get alertTailMentionedYouInComments => 'mentioned you in comments';

  @override
  String get alertTailRepliedToYourComment => 'replied to your comment.';

  @override
  String get alertTailRepliedToYourCommentGrouped => 'replied to your comment';

  @override
  String get alertTailSentAQuote => 'sent a quote.';

  @override
  String get alertTailSharedYourVideo => 'shared your video';

  @override
  String get alertQuoteAccepted => 'Accepted';

  @override
  String get alertQuoteCompleted => 'Completed';

  @override
  String get alertActionAccept => 'Accept';

  @override
  String get alertActionDeny => 'Deny';

  @override
  String get alertActionChat => 'Chat';

  @override
  String get alertActionOpen => 'Open';

  @override
  String get alertActionView => 'View';

  @override
  String get alertActionProfile => 'Profile';

  @override
  String get alertActionDefault => 'Action';

  @override
  String get alertActionMessage => 'Message';

  @override
  String get alertActionFollowBack => 'Follow back';

  @override
  String get viewQuoteTitle => 'View Quote';

  @override
  String get viewQuoteQuotedPrice => 'Quoted Price';

  @override
  String get viewQuoteWithdrawn => 'Withdrawn';

  @override
  String get chatUnknownUser => 'Unknown';

  @override
  String get chatPeerUnknown => 'Chat';

  @override
  String get chatPeerLoadFailed => 'Could not load profile';

  @override
  String get chatPeerOnline => 'Online';

  @override
  String chatPeerLastSeen(String time) {
    return 'Last seen $time';
  }

  @override
  String get searchGigsPeopleOrServices =>
      'Search gigs, people, or services...';

  @override
  String get searchHintShort => 'Search';

  @override
  String get recentSearchesTitle => 'Recent';

  @override
  String get suggestionsTitle => 'Suggestions';

  @override
  String get continueTypingPrompt => 'Keep typing to see suggestions.';

  @override
  String get searchOverlayEmptyMessage => 'Search for jobs, people, or topics.';

  @override
  String get seeAllLabel => 'See all';

  @override
  String get searchActionLabel => 'Search';

  @override
  String get retryLabel => 'Retry';

  @override
  String get noResultsFoundLabel => 'No results found';

  @override
  String get videosTabLabel => 'Videos';

  @override
  String get peopleTabLabel => 'People';

  @override
  String get topicsTabLabel => 'Topics';

  @override
  String get urgentJobsTitle => 'Urgent Jobs';

  @override
  String get nearbyJobsTitle => 'Nearby Jobs';

  @override
  String get remoteHybridJobsTitle => 'Remote & Hybrid';

  @override
  String get discoverEmptyStateMessage =>
      'We couldn\'t find anything to show here yet.';

  @override
  String get discoverPeopleEmptyMessage => 'No people suggestions yet.';

  @override
  String get discoverTopicsEmptyMessage => 'No topic suggestions yet.';

  @override
  String get locationPermissionNeededTitle => 'Enable location for nearby jobs';

  @override
  String get locationPermissionNeededMessage =>
      'Turn on location access to unlock nearby on-site gigs and better local suggestions.';

  @override
  String get locationServiceOffTitle => 'Turn on location services';

  @override
  String get locationServiceOffMessage =>
      'Location services are off right now, so nearby job sections may be limited.';

  @override
  String kmAwayLabel(int count) {
    return '$count km away';
  }

  @override
  String postsCountLabel(String count) {
    return '$count posts';
  }

  @override
  String viewsCountLabel(String count) {
    return '$count views';
  }

  @override
  String likesCountLabel(String count) {
    return '$count likes';
  }

  @override
  String get tryAgain => 'Try Again';

  @override
  String get useCamera => 'Use Camera';

  @override
  String get useGallery => 'Use Gallery';

  @override
  String get photosTab => 'Photos';

  @override
  String get albumsTab => 'Albums';

  @override
  String get permissionNotificationPrimerMessage =>
      'ViHi uses notifications to keep you updated about messages, quotes, and activity that matters to you.';

  @override
  String get permissionNotificationPrimerFooter =>
      'PRIVACY FIRST: YOU CAN CHANGE THIS ANYTIME IN SETTINGS.';

  @override
  String get permissionMicrophonePrimerMessage =>
      'ViHi uses your microphone when you record voiceovers or videos with sound.';

  @override
  String get permissionMicrophonePrimerFooter =>
      'PRIVACY FIRST: AUDIO IS ONLY CAPTURED WHEN YOU CHOOSE TO RECORD.';

  @override
  String get permissionPhotosPrimerMessage =>
      'ViHi uses your photo library so you can browse photos and videos when you choose to share or update content.';

  @override
  String get permissionCameraPrimerMessage =>
      'ViHi uses your camera so you can capture photos and videos when you choose to create content.';

  @override
  String get permissionLocationTitle => 'Location Access';

  @override
  String get permissionLocationPrimerMessage =>
      'ViHi uses your location to tag posts, improve nearby matches, and support location-based features when you use them.';

  @override
  String get permissionMicrophoneBlockedTitle => 'Microphone Disabled';

  @override
  String get permissionMicrophoneBlockedMessage =>
      'Microphone access is disabled. Open Settings, allow Microphone for ViHi, then return here to record audio.';

  @override
  String get permissionMicrophoneRequired =>
      'Microphone access is required to record audio.';

  @override
  String get mediaPickerPermissionMessage =>
      'ViHi uses your photo library so you can browse photos and videos.';

  @override
  String get mediaPickerPermissionBlockedMessage =>
      'Photo access is turned off. Open Settings, allow Photos for ViHi, then return here to browse your library.';

  @override
  String get mediaPickerNoAlbumsFound => 'No albums found.';

  @override
  String get cameraScreenPermissionMessage =>
      'ViHi uses your camera so you can capture photos and videos in ViHi.';

  @override
  String mediaPickerSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get mediaPickerHdLabel => 'HD';

  @override
  String get cameraModeVideo => 'VIDEO';

  @override
  String get cameraModePhoto => 'PHOTO';

  @override
  String get createPostLocationPermissionRequiredMessage =>
      'Location access is required to create posts and run AI analysis.';

  @override
  String get createPostInProgressMessage =>
      'Please wait for the current post to finish.';

  @override
  String get createPostDialogTitle => 'What would you like to\npost?';

  @override
  String get createPostNormalOptionTitle => 'Share a video';

  @override
  String get createPostNormalOptionSubtitle =>
      'Post an update, work sample, tip, or regular video.';

  @override
  String get createPostGigOptionTitle => 'Post your event request';

  @override
  String get createPostGigOptionSubtitle =>
      'Tell us about your event so nearby pros can send quotes.';

  @override
  String get alertGenericLikedYourVideo => 'Your video was liked';

  @override
  String get alertGenericStartedFollowingYou => 'You have a new follower';

  @override
  String get alertGenericCommented => 'New comment:';

  @override
  String get alertGenericCommentedOnYourVideo => 'New comment on your video';

  @override
  String get alertGenericMentionedYou => 'You were mentioned:';

  @override
  String get alertGenericMentionedYouInComments =>
      'You were mentioned in comments';

  @override
  String get alertGenericRepliedToYourComment =>
      'You have a new reply to your comment.';

  @override
  String get alertGenericRepliedToYourCommentGrouped =>
      'You have a new reply to your comment';

  @override
  String get alertGenericSentAQuote => 'Someone sent a quote.';

  @override
  String get alertGenericSharedYourVideo => 'Your video was shared';

  @override
  String chatBlockTitle(String username) {
    return 'Block $username?';
  }

  @override
  String get chatBlockDescription =>
      'They won\'t be able to message you, call you, or find your profile in chat.';

  @override
  String get chatAlsoReportLabel => 'Also report';

  @override
  String get chatAlsoReportMessage =>
      'Send a report so our team can review this account.';

  @override
  String chatAlsoBlockLabel(String username) {
    return 'Also block $username';
  }

  @override
  String get chatAlsoBlockMessage =>
      'They won\'t be able to contact you again on ViHi.';

  @override
  String get chatReportAndBlock => 'Report and block';

  @override
  String get chatBlockRestrictedByWorkflow =>
      'You can’t block this user while there is an active hired gig between you.';

  @override
  String get seeOriginal => 'See original';

  @override
  String get seeTranslated => 'See translated';

  @override
  String get identityVerificationTitle => 'Identity verification';

  @override
  String get verificationStatusVerified => 'Verified';

  @override
  String get verificationStatusFailed => 'Failed';

  @override
  String get verificationStatusInProgress => 'In progress';

  @override
  String get verificationStatusReviewing => 'Reviewing';

  @override
  String get verificationStatusExpired => 'Expired';

  @override
  String get verificationStatusRevoked => 'Revoked';

  @override
  String get verificationStatusNotStarted => 'Not started';

  @override
  String get verificationStatusPreparing => 'Preparing';

  @override
  String get verificationStatusReady => 'Ready';

  @override
  String get verificationStatusCheckingResult => 'Checking result';

  @override
  String get verificationStatusChecking => 'Checking';

  @override
  String get verificationStatusDigiLocker => 'DigiLocker';

  @override
  String get verifyNow => 'Verify now';

  @override
  String get agreeAndStart => 'Agree and start';

  @override
  String get verificationCancelled => 'Verification was cancelled.';

  @override
  String get verificationTimedOut =>
      'Verification did not finish in time. Please check your connection and try again.';

  @override
  String get verificationFailedTitle => 'Verification failed';

  @override
  String get identitySelfieVerificationTitle => 'Selfie verification';

  @override
  String get identitySelfieVerificationSubtitle =>
      'A quick video check before you place quotes.';

  @override
  String get identityRetryAfterCooldown => 'Try again after the cooldown.';

  @override
  String get identityVerifySelfie => 'Verify selfie';

  @override
  String get identityAadhaarVerificationTitle => 'Aadhaar verification';

  @override
  String get identityCompleteSelfieFirst =>
      'Complete selfie verification first.';

  @override
  String get identityAadhaarRequiredNowSubtitle =>
      'Required now to keep quoting safely.';

  @override
  String get identityAadhaarLaterSubtitle =>
      'Secure DigiLocker check after your completed-gig milestone.';

  @override
  String get identityVerifyAadhaar => 'Verify Aadhaar';

  @override
  String get identityRequiredBadge => 'Required';

  @override
  String get identityOverviewVerifiedTitle => 'Verified and ready';

  @override
  String get identityOverviewSelfieTitle => 'Ready to quote';

  @override
  String get identityOverviewRequiredTitle => 'Verify to start quoting';

  @override
  String get identityOverviewVerifiedMessage =>
      'Your identity checks are complete. Your profile can show the verified badge.';

  @override
  String get identityOverviewSelfieMessage =>
      'You can place quotes now. Aadhaar verification is needed after your completed-gig milestone.';

  @override
  String get identityOverviewRequiredMessage =>
      'Complete a quick selfie check before placing your first quote.';

  @override
  String get identityOverviewAadhaarProcessingTitle =>
      'Aadhaar verification in progress';

  @override
  String get identityOverviewAadhaarProcessingMessage =>
      'We are checking your Aadhaar verification result.';

  @override
  String get identityOverviewAadhaarFailedTitle =>
      'Aadhaar verification failed';

  @override
  String get identityOverviewAadhaarFailedMessage =>
      'Try Aadhaar verification again to continue quoting.';

  @override
  String get identityOverviewAadhaarRequiredTitle =>
      'Aadhaar verification required';

  @override
  String get identityOverviewAadhaarRequiredMessage =>
      'Complete Aadhaar verification to keep quoting.';

  @override
  String get identityOverviewSelfieProcessingTitle =>
      'Selfie verification in progress';

  @override
  String get identityOverviewSelfieProcessingMessage =>
      'We are checking your selfie verification result.';

  @override
  String get identityOverviewSelfieCooldownTitle => 'Selfie retry cooldown';

  @override
  String get identityOverviewSelfieCooldownMessage =>
      'Please wait before trying selfie verification again.';

  @override
  String get identityOverviewSelfieFailedTitle => 'Selfie verification failed';

  @override
  String get identityOverviewSelfieFailedMessage =>
      'Try the selfie check again to continue.';

  @override
  String get identitySelfieVerifiedSubtitle => 'Selfie verification complete.';

  @override
  String get identitySelfieCheckingSubtitle =>
      'Checking your selfie verification.';

  @override
  String get identitySelfieCooldownSubtitle =>
      'You can retry selfie verification after the cooldown.';

  @override
  String get identitySelfieFailedSubtitle =>
      'Selfie verification needs another attempt.';

  @override
  String get identityAadhaarVerifiedSubtitle =>
      'Aadhaar verification complete.';

  @override
  String get identityAadhaarCheckingSubtitle =>
      'Checking your Aadhaar verification.';

  @override
  String get identityAadhaarFailedSubtitle =>
      'Aadhaar verification needs another attempt.';

  @override
  String get identityAadhaarLockedSubtitle =>
      'Complete selfie verification before Aadhaar.';

  @override
  String get identityAadhaarMilestoneTitle => 'Aadhaar milestone';

  @override
  String get identityAadhaarMilestoneVerified => 'Aadhaar verified';

  @override
  String get identityAadhaarMilestoneRequiredNow => 'Aadhaar needed now';

  @override
  String get identityAadhaarMilestoneNoGigs => 'No gigs completed yet';

  @override
  String identityAadhaarMilestoneProgress(int completed, int total) {
    return '$completed of $total gigs completed';
  }

  @override
  String get identityAadhaarMilestoneVerifiedDescription =>
      'Your Aadhaar check is complete.';

  @override
  String get identityAadhaarMilestoneRequiredDescription =>
      'Verify Aadhaar to continue quoting.';

  @override
  String get identityAadhaarMilestoneOneRemaining =>
      '1 more completed gig before Aadhaar is required.';

  @override
  String identityAadhaarMilestoneDescription(int count) {
    return 'After $count completed gigs, Aadhaar verification is required to keep quoting.';
  }

  @override
  String get selfieHeroSubtitle =>
      'A short selfie video confirms the person quoting is real.';

  @override
  String get selfieStageCheckingVideo => 'Checking video';

  @override
  String get selfieProcessingAsyncMessage =>
      'You can leave this screen while we process your selfie verification.';

  @override
  String get selfieStageUploadingSecurely => 'Uploading securely';

  @override
  String get selfieStageRecordingChallenge => 'Recording selfie';

  @override
  String get selfieStageCheckingFace => 'Checking face';

  @override
  String get selfieStageRequiredBeforeQuoting => 'Required before quoting';

  @override
  String get selfiePreparingTitle => 'Preparing verification';

  @override
  String get selfiePreparingMessage =>
      'Checking permissions, location, and secure upload targets.';

  @override
  String get selfieCheckingFaceMessage =>
      'Keep your face clearly visible while we prepare recording.';

  @override
  String selfieUploadingMessage(int percent) {
    return 'Uploading selfie artifacts. $percent%';
  }

  @override
  String selfieProcessingMessage(int attempt) {
    return 'AI verification is checking your selfie video. Attempt $attempt.';
  }

  @override
  String get selfieVerifiedTitle => 'Selfie verified';

  @override
  String get selfieVerifiedMessage =>
      'You can now quote on gigs that require selfie verification.';

  @override
  String get selfieFailedMessage =>
      'The selfie check did not pass. Please record again in better lighting.';

  @override
  String get selfieRecordVideo => 'Record selfie video';

  @override
  String get selfieKeepFaceCentered => 'Keep your face centered';

  @override
  String get selfieCameraPermissionRequired =>
      'Camera permission is required for selfie verification.';

  @override
  String get selfieCouldNotStart => 'Could not start selfie verification.';

  @override
  String get selfieLocationPermissionRequired =>
      'Location permission is required for selfie verification.';

  @override
  String get selfieNoCameraAvailable =>
      'No camera is available on this device.';

  @override
  String get selfieOneFaceRequired =>
      'Please keep exactly one face clearly visible, then try again.';

  @override
  String get selfieVideoTooShort =>
      'The selfie video was too short. Please try again.';

  @override
  String get selfieRecordingInterrupted =>
      'Recording was interrupted. Please try again.';

  @override
  String get selfieVideoNotRecorded => 'Selfie video could not be recorded.';

  @override
  String get selfieVideoUploadTargetMissing =>
      'Selfie video upload target is missing.';

  @override
  String get selfieImageUploadFailed => 'Image upload failed.';

  @override
  String get selfieVideoUploadFailed => 'Video upload failed.';

  @override
  String get selfieCouldNotSubmit =>
      'Selfie verification could not be submitted.';

  @override
  String get selfieChecklistFrontCamera => 'Front camera selfie video';

  @override
  String get selfieChecklistOneFace => 'One clear face in good lighting';

  @override
  String get selfieChecklistLocation => 'Location saved with the attempt';

  @override
  String get selfieConsentText =>
      'I consent to record and upload a selfie image, selfie video, local face detection telemetry, and capture location for ViHi identity verification.';

  @override
  String get selfieRecordingAutoStops =>
      'Keep your face centered until recording stops automatically.';

  @override
  String get selfieDuringRecordingTitle => 'During recording';

  @override
  String get selfieStartVerification => 'Start verification';

  @override
  String get selfiePreparingCamera => 'Preparing camera';

  @override
  String get selfieInstructionPositionFace => 'Position your face';

  @override
  String get selfieInstructionMoveCloser => 'Move closer';

  @override
  String get selfieInstructionMoveFarther => 'Move farther';

  @override
  String get selfieInstructionCenterFace => 'Center your face';

  @override
  String get selfieInstructionLookStraight => 'Look straight';

  @override
  String get selfieInstructionHoldStill => 'Hold still';

  @override
  String get selfieInstructionBlinkOnce => 'Blink once';

  @override
  String get selfieInstructionRecording => 'Recording';

  @override
  String get selfiePassiveIntroHelper =>
      'Keep one clear face inside the circle. We will record a short video after your face is steady.';

  @override
  String get selfiePassivePositioningHelper =>
      'Keep one face inside the circle in good light.';

  @override
  String get selfiePassiveRecordingHelper =>
      'Keep looking at the camera while we record a short video.';

  @override
  String get selfieUploadingHelper =>
      'Uploading your selfie video and photo securely.';

  @override
  String get selfiePositioningTimedOut =>
      'We could not get a clear face in time. Please try again in good light.';

  @override
  String get selfieMultipleFacesRestart =>
      'Only one face can be in the frame. Starting again.';

  @override
  String get selfieFramingLostRestart =>
      'Your face moved out of frame. Starting again.';

  @override
  String get selfiePassiveCheckFailed =>
      'We could not confirm liveness. Please try again.';

  @override
  String get selfieImageNotCaptured => 'Selfie photo could not be captured.';

  @override
  String get selfieImageUploadTargetMissing =>
      'Selfie photo upload target is missing.';

  @override
  String get selfiePreviewTitle => 'Local capture preview';

  @override
  String get selfiePreviewHelper =>
      'Review the recorded clip and telemetry before server upload is enabled.';

  @override
  String get selfiePreviewLocalOnly =>
      'Temporary test mode: nothing is uploaded or submitted.';

  @override
  String get selfiePreviewMetadataTitle => 'Capture metadata';

  @override
  String get selfiePreviewLocalPass => 'Local pass';

  @override
  String get selfiePreviewVideoFile => 'Video';

  @override
  String get selfiePreviewStillFile => 'Photo';

  @override
  String get selfiePreviewRetake => 'Record again';

  @override
  String get selfiePreviewYes => 'Yes';

  @override
  String get selfiePreviewNo => 'No';

  @override
  String get governmentIdHeroSubtitle =>
      'Government ID verification unlocks continued quoting after completed gigs.';

  @override
  String get aadhaarStartingTitle => 'Starting verification';

  @override
  String get aadhaarStartingMessage => 'Creating a secure DigiLocker session.';

  @override
  String get aadhaarConfirmingTitle => 'Confirming with Digio';

  @override
  String get aadhaarWaitingResult =>
      'Waiting for the final verification result.';

  @override
  String get aadhaarStillCheckingResult => 'Still checking the final result.';

  @override
  String get aadhaarVerifiedTitle => 'Aadhaar verified';

  @override
  String get aadhaarVerifiedMessage =>
      'Your profile can now show the government ID verified badge.';

  @override
  String get aadhaarFailedMessage =>
      'The verification could not be completed. Please start again with DigiLocker.';

  @override
  String get aadhaarDigiLockerOnlyTitle => 'DigiLocker only';

  @override
  String get aadhaarDigiLockerOnlySubtitle =>
      'Aadhaar is fetched through your DigiLocker account.';

  @override
  String get aadhaarLimitedStorageTitle => 'Limited storage';

  @override
  String get aadhaarLimitedStorageSubtitle =>
      'ViHi stores the result and minimized ID metadata.';

  @override
  String get aadhaarLocationCapturedTitle => 'Location captured';

  @override
  String get aadhaarLocationCapturedSubtitle =>
      'Location is attached to this verification attempt.';

  @override
  String get aadhaarConsentText =>
      'I consent to verify my Aadhaar through DigiLocker using Digio and allow ViHi to store the verification result and minimized document metadata for fraud prevention.';

  @override
  String get aadhaarLoadingDigiLockerTitle => 'Loading DigiLocker';

  @override
  String get aadhaarLoadingDigiLockerMessage =>
      'Opening the secure verification screen.';

  @override
  String get aadhaarCompletedVerification => 'I completed verification';

  @override
  String get aadhaarCouldNotStart => 'Could not start Aadhaar verification.';

  @override
  String get aadhaarDigiLockerLoadFailed =>
      'DigiLocker could not be loaded. Please check your connection and try again.';

  @override
  String get aadhaarLocationPermissionRequired =>
      'Location permission is required for Aadhaar verification.';

  @override
  String get aadhaarAttemptUnavailable =>
      'Aadhaar verification attempt is unavailable.';

  @override
  String get aadhaarNotApproved => 'Aadhaar verification was not approved.';

  @override
  String get aadhaarCouldNotBeStarted =>
      'Aadhaar verification could not be started.';

  @override
  String get profileGovernmentIdVerifiedTitle => 'Government ID verified';

  @override
  String get profileGovernmentIdVerifiedMessage =>
      'This person\'s identity is verified by government ID.';

  @override
  String get quoteAadhaarVerificationRequiredTitle =>
      'Aadhaar verification required';

  @override
  String get quoteSelfieVerificationRequiredTitle =>
      'Selfie verification required';

  @override
  String get quoteAadhaarVerificationRequiredMessage =>
      'Complete Aadhaar verification from DigiLocker before quoting again.';

  @override
  String get quoteSelfieVerificationRequiredMessage =>
      'Complete selfie verification before placing this quote.';

  @override
  String get quoteSelfieVerificationPanelMessage =>
      'Complete selfie verification before placing quotes.';

  @override
  String get identityCouldNotLoadVerificationStatus =>
      'Could not load verification status.';

  @override
  String get verificationStatusUnavailable =>
      'Verification status is not available yet.';

  @override
  String get verificationFileUnavailable => 'Verification file is unavailable.';

  @override
  String get verificationFileTooLarge =>
      'Verification file is too large. Please try again.';

  @override
  String verificationUploadFailed(String statusCode) {
    return 'Verification upload failed ($statusCode).';
  }

  @override
  String get verificationUploadTimedOut =>
      'Verification upload timed out. Please try again.';

  @override
  String get verificationResultUnavailable =>
      'Verification result is not available yet.';

  @override
  String get selfieBackendOnlyRecordingHelper =>
      'Keep looking at the camera while we record. The server will check the full video.';

  @override
  String get selfiePreviewCaptureMode => 'Mode';

  @override
  String get selfiePreviewQuality => 'Quality';

  @override
  String get selfiePreviewLocalCheck => 'Local check';

  @override
  String get selfieCaptureModeParallel => 'Live check + server review';

  @override
  String get selfieCaptureModeBackendOnly => 'Server review';

  @override
  String get selfieCaptureModeUnsupported => 'Unsupported';

  @override
  String get selfieLocalCheckPassed => 'Passed';

  @override
  String get selfieLocalCheckNeedsServer => 'Server decides';

  @override
  String get deleteAccountMenuTitle => 'Delete Account';

  @override
  String get showActivityStatusTitle => 'Show Activity Status';

  @override
  String get showActivityStatusSubtitle =>
      'Only mutual followers can see when you are online.';

  @override
  String get termsPrivacyMenuTitle => 'Terms & Privacy Policy';

  @override
  String get noUserFound => 'No user';

  @override
  String get userNotFound => 'User not found';

  @override
  String get messageAction => 'Message';

  @override
  String get followBack => 'Follow back';

  @override
  String get requested => 'Requested';

  @override
  String get profileReviewsTitle => 'Reviews';

  @override
  String get profileReviewsLoadError => 'Unable to load reviews right now.';

  @override
  String get profileNoReviewsTitle => 'No reviews yet';

  @override
  String get profileNoReviewsSubtitle =>
      'Completed gig reviews will appear here.';

  @override
  String get reviewFallbackMedia => 'Shared photo/video feedback.';

  @override
  String get reviewFallbackRatingOnly => 'Left a rating.';

  @override
  String get reviewDeleteTitle => 'Delete review?';

  @override
  String get reviewDeletedMessage => 'Review deleted';

  @override
  String get reviewsLoadError => 'Unable to load reviews.';

  @override
  String get reviewsSortNewest => 'Newest';

  @override
  String get reviewsSortOldest => 'Oldest';

  @override
  String get reviewAttachmentLimitReached => 'Attachment limit reached';

  @override
  String get reviewUnsupportedAttachmentSingle =>
      'One attachment could not be used. Please choose a JPG, PNG, WEBP, HEIC, MP4, MOV, or WEBM file.';

  @override
  String reviewUnsupportedAttachmentMultiple(int count) {
    return '$count attachments could not be used. Please choose JPG, PNG, WEBP, HEIC, MP4, MOV, or WEBM files.';
  }

  @override
  String get reviewSubmitFailed => 'Failed to submit review';

  @override
  String get reviewRateExperienceTitle => 'Rate your experience';

  @override
  String get reviewEditTitle => 'Edit your review';

  @override
  String get reviewProfessionalFallback => 'Professional';

  @override
  String get reviewExperiencePrompt => 'HOW WAS THE EXPERIENCE?';

  @override
  String get reviewSelectRatingSemantic => 'Select review rating';

  @override
  String get reviewWriteHint => 'Write a review (optional)...';

  @override
  String get reviewAddPhotosVideos => 'Add photos / videos';

  @override
  String get reviewSubmitAction => 'Submit review';

  @override
  String get reviewUpdateAction => 'Update review';

  @override
  String get reviewEditAction => 'Edit review';

  @override
  String get reviewDeleteAction => 'Delete review';

  @override
  String get reviewReportAction => 'Report review';

  @override
  String get reviewEditedLabel => 'Edited';

  @override
  String get readMore => 'Read more';

  @override
  String get showLess => 'Show less';

  @override
  String get helpful => 'Helpful';

  @override
  String get notHelpful => 'Not helpful';

  @override
  String get searchCountryHint => 'Search country...';

  @override
  String get searchCurrencyHint => 'Search Currency';

  @override
  String get noCurrenciesMatchSearch => 'No currencies match your search.';

  @override
  String get locationAccessTitle => 'Turn on location access';

  @override
  String get locationAccessMessage =>
      'To jump to your current location, open Settings and allow Location for ViHi. Then return here and tap the current-location button again.';

  @override
  String get locationResolveCurrentAreaError =>
      'We could not resolve your current area yet. Try again.';

  @override
  String locationUnavailableWithError(String error) {
    return 'Location unavailable: $error';
  }

  @override
  String get locationOpenPlaceError =>
      'Could not open that place. Try another result.';

  @override
  String get searchAddressHint => 'Search or enter an address';

  @override
  String get limitedPhotoAccessTitle => 'Selected media only';

  @override
  String get limitedPhotoAccessBody =>
      'Add more photos and videos to your selected library.';

  @override
  String get addMore => 'Add more';

  @override
  String get locationTitle => 'Location';

  @override
  String get notificationPermissionStillOff =>
      'Notifications stay off until permission is enabled.';

  @override
  String get currentUsernameLabel => 'Current username';

  @override
  String get newUsernameLabel => 'New username';

  @override
  String get removeAttachmentTooltip => 'Remove attachment';

  @override
  String get cancelDeletion => 'Cancel deletion';

  @override
  String get cropAvatarTitle => 'Crop avatar';

  @override
  String get cropAvatarAction => 'Crop';

  @override
  String get imageNotFound => 'Image not found';

  @override
  String cropFailedWithError(String error) {
    return 'Crop failed: $error';
  }

  @override
  String get deleteAccountDialogTitle => 'Delete account?';

  @override
  String get deleteAccountAction => 'Delete account';

  @override
  String get postDeletedMessage => 'Post deleted';

  @override
  String deleteFailedWithError(String error) {
    return 'Delete failed: $error';
  }

  @override
  String get couldNotLoadVideoForEditing => 'Could not load video for editing';

  @override
  String get viewQuotesAction => 'View Quotes';

  @override
  String get viewQuoteAction => 'View Quote';

  @override
  String get quoteActionsTooltip => 'Quote actions';

  @override
  String get chooseCoverTitle => 'Choose cover';

  @override
  String get useDetectedArea => 'Use detected area';

  @override
  String get adjustOnMap => 'Adjust on map';

  @override
  String get voiceRecordingComingSoon => 'Voice recording feature coming soon!';

  @override
  String get gigCurrencyUnavailable => 'Gig currency is not available yet.';

  @override
  String get pleaseAddDescription => 'Please add a description';

  @override
  String updateFailedWithError(String error) {
    return 'Update failed: $error';
  }

  @override
  String get postUpdatedMessage => 'Post updated successfully';

  @override
  String get exportingVideoPleaseWait => 'Exporting video... please wait';

  @override
  String get aiAnalysisRequiredBeforePosting =>
      'AI analysis is required before posting this video.';

  @override
  String get preparingCoverTryAgain =>
      'Preparing cover... wait a moment and try again';

  @override
  String get selectLocationBeforePosting =>
      'Please select a location before posting.';

  @override
  String get preparedVideoNotFound =>
      'Prepared video not found. Please try again.';

  @override
  String get editVideoLabel => 'Edit video';

  @override
  String get exportingYourVideo => 'Exporting your video…';

  @override
  String get waitingForExport => 'Waiting for export…';

  @override
  String get couldNotPrepareVideoRetry =>
      'Could not prepare this video. Please go back and retry.';

  @override
  String get locationDetectAreaAdjustOnMap =>
      'We could not detect your area. Please adjust it on the map.';

  @override
  String get doNotCloseAppTitle => 'Please don\'t close the app';

  @override
  String get doNotCloseAppSubtitle => 'Closing the app may stop this step.';

  @override
  String get aiErrorTitle => 'We hit a bump';

  @override
  String get aiErrorSubtitle =>
      'Your video is safe. Try again when you are ready.';

  @override
  String get aiErrorOverlayReady => 'Ready when you are';

  @override
  String get aiErrorOverlaySubtitle => 'We can continue from here.';

  @override
  String get aiErrorTipTitle => 'Nothing has been posted yet.';

  @override
  String get aiErrorTipBody => 'You can retry or go back to edit your video.';

  @override
  String get aiRetryingTitle => 'Finding a clear moment';

  @override
  String get aiRetryingSubtitle => 'We\'ll keep going automatically.';

  @override
  String get aiRetryOverlayFinding => 'Finding a clear moment...';

  @override
  String get aiRetryOverlayKeepingReady => 'Keeping your video ready...';

  @override
  String get aiRetryOverlayAlmostBack => 'Almost back on track...';

  @override
  String get aiRetryOverlaySubtitle => 'This usually clears in a few seconds.';

  @override
  String get aiRetryTipTitle => 'No need to restart.';

  @override
  String get aiRetryTipBody => 'Keep the app open and we\'ll continue for you.';

  @override
  String get aiGigTitle => 'Understanding your task';

  @override
  String get aiGigSubtitleExporting =>
      'We\'re preparing your video so we can understand the job clearly.';

  @override
  String get aiGigSubtitleAnalysing =>
      'We\'re looking at the details so your gig is easier to describe.';

  @override
  String get aiGigOverlayUnderstanding => 'Understanding your task...';

  @override
  String get aiGigOverlaySpottingDetails => 'Spotting service details...';

  @override
  String get aiGigOverlayPreparingDraft => 'Preparing a clear gig draft...';

  @override
  String get aiGigOverlayCheckingContext =>
      'Checking useful service context...';

  @override
  String get aiAnalysisMayTakeMoments => 'This may take a few moments.';

  @override
  String get aiGigTipTitle => 'Tip: Clear details help.';

  @override
  String get aiGigTipBody =>
      'We\'ll suggest a title, description, and useful service info.';

  @override
  String get aiPostTitle => 'Getting your post ready';

  @override
  String get aiPostSubtitleExporting =>
      'We\'re preparing your video for smart suggestions.';

  @override
  String get aiPostSubtitleAnalysing =>
      'We\'re reading your video to suggest a caption, topics, and audio details.';

  @override
  String get aiPostOverlayReadingScene => 'Reading the scene...';

  @override
  String get aiPostOverlayCaptionIdeas => 'Finding caption ideas...';

  @override
  String get aiPostOverlayListeningSpeech => 'Listening for speech...';

  @override
  String get aiPostOverlayPickingTags => 'Picking useful tags...';

  @override
  String get aiPostTipTitle => 'Tip: Better context, better post.';

  @override
  String get aiPostTipBody =>
      'We\'ll help with caption ideas, topics, and language hints.';

  @override
  String get backToEditorTitle => 'Go back to editor?';

  @override
  String get backToEditorPreparingMessage =>
      'Your video is still being prepared. If you go back now, we will stop this step and you will need to prepare the video again before posting.';

  @override
  String get backToEditorExportErrorMessage =>
      'The video did not finish preparing. You can stay here and try again, or go back to edit your video.';

  @override
  String get backToEditorReadyMessage =>
      'Your video is ready for posting. Going back will discard this prepared version, so you will need to prepare it again after editing.';

  @override
  String get backToEditorNotReadyMessage =>
      'Your video is not ready yet. Going back will return you to the editor, and you will need to prepare it again before posting.';

  @override
  String get stayHere => 'Stay here';

  @override
  String get stopAndGoBack => 'Stop and go back';

  @override
  String get keepEditingPost => 'Keep editing post';

  @override
  String get couldNotStartKeepAppOpen =>
      'Could not start. Please keep the app open and try again.';

  @override
  String get couldNotFinishPreparingVideoTryAgain =>
      'We could not finish preparing your video. Please try again.';

  @override
  String get aiSuggestionsApplied =>
      'AI suggestions applied. You can edit everything before posting.';

  @override
  String get aiPreparingGigPostSuggestions =>
      'AI is preparing suggestions for this request.';

  @override
  String get aiPreparingPostSuggestions =>
      'AI is preparing suggestions for this post.';

  @override
  String get aiAnalysed => 'AI analysed';

  @override
  String get estimatedAmountLabel => 'Estimated amount';

  @override
  String aiSuggestsAmount(String amount) {
    return 'AI suggests $amount';
  }

  @override
  String get chooseUrgency => 'Choose Urgency';

  @override
  String get postAction => 'Post';

  @override
  String publicPostsCount(int count) {
    return '$count public posts';
  }

  @override
  String couldNotResolveMentions(String mentions) {
    return 'Could not resolve: $mentions';
  }

  @override
  String mentionMaxCountError(int count) {
    return 'You can mention up to $count people.';
  }

  @override
  String get couldNotVerifyVideoLength =>
      'Could not verify video length. Please reopen the editor and try again.';

  @override
  String get changeCover => 'Change cover';

  @override
  String get gigTitleHint => 'eg. Kitchen sink repair';

  @override
  String get gigDescriptionHint => 'Describe the problem briefly';

  @override
  String get gigTimelineHint => 'eg. 2 days or 4 hours';

  @override
  String get cannotRemoveLastClip => 'Cannot remove the last clip.';

  @override
  String get splitPlayheadInsideSegment =>
      'Move playhead inside selected segment to split.';

  @override
  String get trimWithTimelineHandles =>
      'Use the white handles on the timeline to trim.';

  @override
  String get splitComingSoon => 'Split coming soon';

  @override
  String get reorderSingleClipUnavailable =>
      'Reorder is not available with a single clip.';

  @override
  String get addVideoFirst => 'Add a video first';

  @override
  String get preparing => 'Preparing...';

  @override
  String get exitEditorTitle => 'Exit editor?';

  @override
  String get exit => 'Exit';

  @override
  String get videoTooLongTitle => 'Video is too long';

  @override
  String get maximumOverlayLimitReached => 'Maximum overlay limit reached';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get videoEditorTypeSomethingHint => 'Type something...';

  @override
  String get videoEditorTrimTitle => 'Trim';

  @override
  String get videoEditorYourDeviceTitle => 'Your device';

  @override
  String get apply => 'Apply';

  @override
  String get gigOfferReceivedTitle => 'Gig offer received';

  @override
  String get cancelGigReasonHint =>
      'Please briefly describe your reason here...';

  @override
  String get typeMessageHint => 'Type a message...';

  @override
  String get addCaptionHint => 'Add a caption...';

  @override
  String failedToLoadVideoWithError(String error) {
    return 'Failed to load video: $error';
  }

  @override
  String get noMedia => 'No media';

  @override
  String get discardRecordingTitle => 'Discard recording?';

  @override
  String get discard => 'Discard';

  @override
  String failedToOpenFileWithError(String error) {
    return 'Failed to open file: $error';
  }

  @override
  String get couldNotPrepareMedia =>
      'Could not prepare media. Please try again.';

  @override
  String failedToOpenGalleryWithError(String error) {
    return 'Failed to open gallery: $error';
  }

  @override
  String uploadFailedWithError(String error) {
    return 'Upload failed: $error';
  }

  @override
  String get unsupportedMediaType => 'Unsupported media type';

  @override
  String unsupportedFileTypeWithName(String fileName) {
    return 'Unsupported file type: $fileName';
  }

  @override
  String get noGigContextForRating => 'No gig context found for rating';

  @override
  String get confirmed => 'Confirmed!';

  @override
  String failedToUpdateLikeWithError(String error) {
    return 'Failed to update like: $error';
  }

  @override
  String failedToUpdateBookmarkWithError(String error) {
    return 'Failed to update bookmark: $error';
  }

  @override
  String failedToPostCommentWithError(String error) {
    return 'Failed to post comment: $error';
  }

  @override
  String failedToUpdateCommentWithError(String error) {
    return 'Failed to update comment: $error';
  }

  @override
  String failedToDeleteCommentWithError(String error) {
    return 'Failed to delete comment: $error';
  }

  @override
  String get videoReportedThanks => 'Video reported. Thank you.';

  @override
  String get commentReportedThanks => 'Comment reported. Thank you.';

  @override
  String failedToFollowWithError(String error) {
    return 'Failed to follow: $error';
  }

  @override
  String failedToUnfollowWithError(String error) {
    return 'Failed to unfollow: $error';
  }

  @override
  String get errorNoImagePath => 'Error: No image path';

  @override
  String get addHashtagsLabel => 'Add hashtags';

  @override
  String get allReviews => 'All reviews';

  @override
  String get deleteAccountCleanupBody =>
      'Your profile, posts, reviews, messages, and saved activity will be removed after the grace period.';

  @override
  String get deleteAccountCleanupTitle => 'What gets deleted';

  @override
  String get deleteAccountConfirmationMessage =>
      'This schedules account deletion after a 30-day grace period. You can cancel before then.';

  @override
  String get deleteAccountGracePeriodBody =>
      'For the next 30 days, your account can be restored if you sign back in and cancel deletion.';

  @override
  String get deleteAccountGracePeriodTitle => '30-day grace period';

  @override
  String get deleteAccountNewAccountBody =>
      'After deletion finishes, you can create a new ViHi account with the same phone number.';

  @override
  String get deleteAccountNewAccountTitle => 'Starting again';

  @override
  String get deleteAccountScheduling => 'Scheduling deletion...';

  @override
  String get deleteAccountSignInAgain =>
      'Please sign in again to delete your account.';

  @override
  String get deleteAccountStartError =>
      'Unable to start account deletion. Please try again.';

  @override
  String get deleteAccountWarningBody =>
      'This action will remove your account after the grace period. You can cancel deletion before it completes.';

  @override
  String get deleteAccountWarningTitle => 'Before you delete';

  @override
  String get descriptionLabel => 'Description';

  @override
  String descriptionMaxLengthError(int maxLength) {
    return 'Description must be $maxLength characters or less.';
  }

  @override
  String get editGigPost => 'Edit gig';

  @override
  String get estimatedDurationLabel => 'Estimated duration';

  @override
  String get generatedWithAi => 'Generated with AI';

  @override
  String get gigCurrencyCodeInvalid => 'Choose a currency for this gig.';

  @override
  String get gigEstimatedAmountInvalid =>
      'Enter a valid estimated amount for this gig.';

  @override
  String gigEstimatedDurationMaxLengthError(int maxLength) {
    return 'Estimated duration must be $maxLength characters or less.';
  }

  @override
  String get gigTitleLabel => 'Gig title';

  @override
  String gigTitleMaxLengthError(int maxLength) {
    return 'Gig title must be $maxLength characters or less.';
  }

  @override
  String get gigTypeLabel => 'Gig type';

  @override
  String get gigTypeRequired => 'Choose a gig type.';

  @override
  String get eventCategoryLabel => 'Category';

  @override
  String get eventCategoryMakeup => 'Makeup';

  @override
  String get eventCategoryDecor => 'Décor';

  @override
  String get eventCategoryRequired => 'Choose a category for your event.';

  @override
  String get eventTypeLabel => 'Event type';

  @override
  String get eventTypeHint => 'e.g. Wedding, Birthday, Reception';

  @override
  String get eventDateLabel => 'Event date';

  @override
  String get eventDateHint => 'Pick a date';

  @override
  String get eventDateRequired => 'Choose the date of your event.';

  @override
  String get budgetRangeLabel => 'Budget range';

  @override
  String get budgetMinHint => 'Min';

  @override
  String get budgetMaxHint => 'Max';

  @override
  String get budgetMinInvalid => 'Enter a valid minimum budget greater than 0.';

  @override
  String get budgetMaxInvalid =>
      'Maximum budget must be greater than or equal to the minimum.';

  @override
  String hashtagMaxCountError(int maxCount) {
    return 'Add up to $maxCount hashtags.';
  }

  @override
  String hashtagMaxLengthError(int maxLength) {
    return 'Each hashtag must be $maxLength characters or less.';
  }

  @override
  String get highPriority => 'High priority';

  @override
  String get hybrid => 'Hybrid';

  @override
  String get newGigPost => 'New gig';

  @override
  String get onsite => 'On-site';

  @override
  String phoneEnterDigitRange(int minLength, int maxLength) {
    return 'Enter $minLength-$maxLength digits';
  }

  @override
  String phoneEnterDigits(int count) {
    return 'Enter $count digits';
  }

  @override
  String get phoneEnterMobileNumber => 'Enter your mobile number';

  @override
  String get pleaseAddGigTitle => 'Please add a gig title.';

  @override
  String postDurationOverLimit(String duration) {
    return 'This post is $duration over the duration limit.';
  }

  @override
  String get profileNoGigsDoneSubtitle => 'Completed work will appear here.';

  @override
  String get profileNoGigsDoneTitle => 'No completed gigs yet';

  @override
  String get profileNoGigsPostedSubtitle => 'Gigs you post will appear here.';

  @override
  String get profileNoGigsPostedTitle => 'No gigs posted yet';

  @override
  String get profileNoSavedVideosSubtitle =>
      'Videos you save will appear here.';

  @override
  String get profileNoSavedVideosTitle => 'No saved videos yet';

  @override
  String get profileNoVideosSubtitle =>
      'Posts from this profile will appear here.';

  @override
  String get profileNoVideosTitle => 'No videos yet';

  @override
  String get ratingSummaryLoadError => 'Unable to load rating summary.';

  @override
  String get recordOwnNarration => 'Record your own narration';

  @override
  String get regular => 'Regular';

  @override
  String get reviewDeleteFailed => 'Could not delete review. Please try again.';

  @override
  String get reviewDeleteMessage => 'This review will be permanently deleted.';

  @override
  String get signOut => 'Sign out';

  @override
  String get signingOut => 'Signing out...';

  @override
  String get thisPost => 'this post';

  @override
  String get thisPostUpdate => 'this post update';

  @override
  String usingLocation(String label) {
    return 'Using $label';
  }

  @override
  String locationDetectAreaForContext(String contextLabel) {
    return 'We need to detect an area for $contextLabel.';
  }

  @override
  String get locatingYourArea => 'Locating your area...';

  @override
  String get addLocation => 'Add location';

  @override
  String get detectedAreaOldHelper =>
      'Detected area is a little old. You can keep it or refine it on the map.';

  @override
  String get locationBroadHelper =>
      'Location may be broad. You can keep this area or refine it on the map.';

  @override
  String get detectedAreaLabel => 'Detected area';

  @override
  String get detectedAreaOldTitle => 'Detected area is a little old';

  @override
  String get locationMayBeBroadTitle => 'Location may be broad';

  @override
  String detectedAreaOldMessage(String label) {
    return 'We found $label, but the location fix is a little old. You can keep it or refine it on the map.';
  }

  @override
  String approximateRadius(String radius) {
    return 'Approx. $radius radius';
  }

  @override
  String locationMayBeBroadMessage(String label) {
    return 'We detected $label, but the location is still a little broad. You can keep this area or refine it on the map.';
  }

  @override
  String get approximateLocationWarning =>
      'Your phone is currently sharing approximate location, so this area can be wider than usual.';

  @override
  String bestQuoteAmount(String amount) {
    return 'Best quote: $amount';
  }

  @override
  String completedGigsCount(int count) {
    return '$count gigs completed';
  }

  @override
  String get uploadFailed => 'Upload failed';

  @override
  String get confirmContinueMessage => 'Do you want to continue?';

  @override
  String get notNow => 'Not now';

  @override
  String get cancelGigQuestion => 'Why are you cancelling this gig?';

  @override
  String get keepGig => 'Keep gig';

  @override
  String get cancelGigOtherReason => 'Other reason';

  @override
  String get cancelGigReasonResolved => 'Issue resolved / gig no longer needed';

  @override
  String get cancelGigReasonProviderElsewhere =>
      'Found a service provider elsewhere';

  @override
  String get cancelGigReasonProviderNotResponding =>
      'Provider is not responding';

  @override
  String get cancelGigReasonProviderLate => 'Provider is late / delayed';

  @override
  String get cancelGigReasonPlansChanged => 'Change in plans';

  @override
  String get cancelGigReasonBudgetIssue => 'Price or budget issue';

  @override
  String get discardRecordingMessage =>
      'Your current recording will be deleted and won\'t be sent.';

  @override
  String gigOfferReceivedMessage(String gigTitle, String budget) {
    return 'You have received a gig offer for \"$gigTitle\".\nBudget: $budget\n\nDo you want to accept this offer?';
  }

  @override
  String get exitEditorProcessingMessage =>
      'Processing is in progress. If you leave now, export will stop and changes will be discarded.';

  @override
  String get exitEditorDiscardMessage =>
      'If you leave now, your editor changes will be discarded.';

  @override
  String videoTooLongMessage(int seconds) {
    return 'Your video is longer than $seconds seconds. Please trim it to continue.';
  }

  @override
  String get videoEditorDragHandlesSubtitle =>
      'Drag the handles on the timeline';

  @override
  String get textStylePresetNone => 'None';

  @override
  String get textStylePresetHardShadow => 'Hard Shadow';

  @override
  String get textStylePresetNeon => 'Neon';

  @override
  String get textStylePresetShimmer => 'Shimmer';

  @override
  String get textStylePresetHalo => 'Halo';

  @override
  String get textStylePresetBlockOffset => 'Block Offset';

  @override
  String get filterPresetNone => 'None';

  @override
  String get filterPresetVintage => 'Vintage';

  @override
  String get filterPresetBlackAndWhite => 'B&W';

  @override
  String get filterPresetVivid => 'Vivid';

  @override
  String get filterPresetWarm => 'Warm';

  @override
  String get filterPresetCool => 'Cool';

  @override
  String get splashHeroTitle => 'Got a task?\nShoot a video';

  @override
  String get splashStartupSlowTitle => 'ViHi is taking too long to start';

  @override
  String get splashStartupSlowMessage =>
      'Please check your internet connection and try again. If it still gets stuck, close and reopen the app.';

  @override
  String get closeApp => 'Close app';

  @override
  String get loading => 'Loading';

  @override
  String get chatUploadStartFailed =>
      'Could not start upload. Please keep the app open and retry.';

  @override
  String get chooseDocument => 'Choose document';

  @override
  String get chooseFromFiles => 'Choose from files';

  @override
  String get choosePhotoOrVideo => 'Choose photo or video';

  @override
  String get messageSendFailed => 'Message failed to send';

  @override
  String get gigContextUnavailable => 'gig context is unavailable';

  @override
  String get startConversation => 'Start a conversation';

  @override
  String get unreadMessages => 'Unread messages';

  @override
  String sendingMediaProgress(int current, int total) {
    return 'Sending $current of $total';
  }

  @override
  String get quickChatTitle => 'Quick chat';

  @override
  String get quickChatReachedLocation => 'I have reached the location';

  @override
  String get quickChatWhenShouldArrive => 'When should I arrive?';

  @override
  String get quickChatShareExactAddress => 'Please share the exact address';

  @override
  String get quickChatCanYouFixSink => 'Can you fix my sink?';

  @override
  String get quickChatCanYouComeTomorrow => 'Can you come tomorrow?';

  @override
  String get quickChatSimilarWorkBefore => 'Have you done similar work before?';

  @override
  String get sendCurrentLocation => 'Send current location';

  @override
  String get scheduleTiming => 'Schedule timing';

  @override
  String get gigInProgress => 'gig in progress';

  @override
  String get gigStartPending => 'gig start pending';

  @override
  String get chatBannerDetailsUnavailable => 'Details unavailable';

  @override
  String get view => 'View';

  @override
  String get connectionRequestMessage =>
      'You and this user are not connected through any active gig on the platform.';

  @override
  String get allow => 'Allow';

  @override
  String get scheduledArrival => 'Scheduled arrival';

  @override
  String get yesConfirm => 'Yes, confirm';

  @override
  String get changeTime => 'Change time';

  @override
  String get selectDateTime => 'Select date and time';

  @override
  String get scheduleDialogSubtitle =>
      'Choose a suitable time and date for the gig';

  @override
  String get date => 'Date';

  @override
  String get time => 'Time';

  @override
  String get setScheduleAction => 'Set';

  @override
  String get openCamera => 'Open camera';

  @override
  String get location => 'Location';

  @override
  String get file => 'File';

  @override
  String get couldNotLoadConversations => 'Could not load conversations';

  @override
  String get gigCreatedSuccessfully => 'Request posted successfully.';

  @override
  String get gigCreationRetryFailed => 'Failed to retry gig creation.';

  @override
  String get unableToLoadSharedVideos => 'Unable to load more shared videos';

  @override
  String get sharedListSyncFailed => 'Shared list sync failed';

  @override
  String get trendingHashtags => 'Trending hashtags';

  @override
  String get trendingSearches => 'Trending searches';

  @override
  String get tryDifferentSearchTerm => 'Try a different search term.';

  @override
  String get useDeviceLocation => 'Use your device location';

  @override
  String get noNearbyPlacesFound => 'No nearby places found';

  @override
  String get tryMovingMapOrSearchArea =>
      'Try moving the map or searching for a different area.';

  @override
  String get selected => 'Selected';

  @override
  String get googleMapsNotConfigured => 'Google Maps is not configured.';

  @override
  String get googleMapsConfigInstructions =>
      'Add a Google Maps API key and rebuild the app.\n\nAndroid: set GOOGLE_MAPS_ANDROID_API_KEY in .env or android/local.properties.\niOS: set GOOGLE_MAPS_IOS_API_KEY in .env or ios/Flutter/Secrets.xcconfig.';

  @override
  String get musicLibraryTitle => 'Music library';

  @override
  String get useAction => 'Use';

  @override
  String get mediaPickerNoAlbumsMessage =>
      'Albums from your device will show up here.';

  @override
  String get textTool => 'Text';

  @override
  String get editTool => 'Edit';

  @override
  String get audioTool => 'Audio';

  @override
  String get filterTool => 'Filter';

  @override
  String get addClipsTool => 'Add clips';

  @override
  String get close => 'Close';

  @override
  String get quoteSentTitle => 'Your quote is sent!';

  @override
  String quoteSentMessage(String amount, String recipientName) {
    return 'Your quote of $amount has been sent to $recipientName for this gig.';
  }

  @override
  String get seePost => 'See post';

  @override
  String get confirmYourQuote => 'Confirm your quote';

  @override
  String get quoteConfirmPrefix => 'Are you sure you want to submit a quote of';

  @override
  String get quoteConfirmSuffix => 'for this gig?';

  @override
  String get whatHappensNext => 'What happens next?';

  @override
  String get reportReviewStep => 'Our team reviews your report';

  @override
  String get reportActionStep => 'Action is taken if needed';

  @override
  String get linkNotFound => 'Link not found';

  @override
  String get reviewSubmittedTitle => 'Review submitted!';

  @override
  String get reviewSubmittedMessage =>
      'Thanks for your feedback. It helps others choose better.';

  @override
  String get submittedStatus => 'Submitted';

  @override
  String get noPeopleFound => 'No people found';

  @override
  String get tryDifferentNameOrUsername => 'Try a different name or username.';

  @override
  String get accountDeletionPendingTitle => 'Account deletion pending';

  @override
  String accountDeletionPendingMessage(String date) {
    return 'Your account is scheduled for permanent deletion on $date. Normal app access is paused during this grace period.';
  }

  @override
  String get noBlockedAccounts => 'No blocked accounts';

  @override
  String get noBlockedAccountsMessage =>
      'Accounts you block will show up here.';

  @override
  String get viewDetails => 'View details';

  @override
  String get quotesPlacedEmptyMessage =>
      'You haven\'t placed any quotes yet. Explore gigs and start quoting!';

  @override
  String chatWithUser(String userName) {
    return 'Chat with $userName';
  }

  @override
  String ratingsReviewsSummary(int totalRatings, int totalReviews) {
    return 'Based on $totalRatings ratings and $totalReviews reviews';
  }

  @override
  String get changeUsername => 'Change username';

  @override
  String get usernameChangeLimitMessage =>
      'You can only change your username once every 30 days.';

  @override
  String nextUsernameChangeAllowed(String date) {
    return 'Next change allowed: $date';
  }

  @override
  String get profileNotFound => 'Profile not found';

  @override
  String get quotesReceived => 'Quotes received';

  @override
  String get quotesPlaced => 'Quotes placed';

  @override
  String get noReceivedQuotesYet => 'No received quotes yet';

  @override
  String get quotesFromProfessionalsMessage =>
      'Quotes from professionals will show up here when they come in.';

  @override
  String get unableToLoadGig => 'Unable to load gig';

  @override
  String get sortByNewest => 'Sort by: Newest';

  @override
  String get noActiveQuotesYet => 'No active quotes yet';

  @override
  String get couldNotOpenEditor =>
      'Could not open editor. Please choose a video again.';

  @override
  String get couldNotOpenPostDetails =>
      'Could not open post details. Please try again.';

  @override
  String reportReviewSubtitle(String reviewerName) {
    return 'Tell us what feels wrong about $reviewerName\'s review.';
  }

  @override
  String get addCommentHint => 'Add a comment...';

  @override
  String get startConversationFirstComment =>
      'Start the conversation by leaving the first comment.';

  @override
  String get videoPlayerNoVideosTitle => 'No videos yet';

  @override
  String get videoPlayerNoVideosMessage =>
      'Check back later or follow people to see their posts.';

  @override
  String get videoPlayerFeedLoadErrorTitle => 'Couldn\'t load feed';

  @override
  String get findingMoreVideos => 'Finding more videos...';

  @override
  String postingToUser(String username) {
    return 'Posting to @$username';
  }

  @override
  String get replaceVideo => 'Replace video';

  @override
  String get trimBeforeAddingClip => 'Trim to 60s before adding another clip.';

  @override
  String get videoLimitReachedAddClip =>
      'You have reached the 60s limit. Trim or delete to add another clip.';

  @override
  String get editClips => 'Edit clips';

  @override
  String get exploreAudio => 'Explore audio';

  @override
  String get tapToBrowse => 'Tap to browse';

  @override
  String get swipeUpToEdit => 'Swipe up to edit';

  @override
  String get timelineTrimHint => 'Tap on a track to trim. Pinch to zoom.';

  @override
  String get editorTooltipPlay => 'Play';

  @override
  String get editorTooltipPause => 'Pause';

  @override
  String get editorTooltipUndo => 'Undo';

  @override
  String get editorTooltipRedo => 'Redo';

  @override
  String get editorTooltipClose => 'Close editor';

  @override
  String get editorTooltipCollapse => 'Collapse preview';

  @override
  String get editorTooltipExport => 'Export video';

  @override
  String get editorTooltipDelete => 'Delete';

  @override
  String get voiceoverTool => 'Voiceover';

  @override
  String get dragToReorder => 'Drag to reorder';

  @override
  String get addVoiceover => 'Add voiceover';

  @override
  String get addText => 'Add text';

  @override
  String get noVideo => 'No video';

  @override
  String get filtersTool => 'Filters';

  @override
  String get browseRoyaltyFreeTracks => 'Browse royalty-free tracks';

  @override
  String get recordVoiceover => 'Record voiceover';

  @override
  String get pickFromDeviceGallery => 'Pick from device gallery';

  @override
  String get redo => 'Redo';

  @override
  String get useRecording => 'Use recording';

  @override
  String get adjust => 'Adjust';

  @override
  String get brightness => 'Brightness';

  @override
  String get contrast => 'Contrast';

  @override
  String get addTool => 'Add';

  @override
  String get stickersTool => 'Stickers';

  @override
  String get reorderTool => 'Reorder';

  @override
  String get captionsTool => 'Captions';

  @override
  String get drawTool => 'Draw';

  @override
  String get adjustTool => 'Adjust';

  @override
  String get linksTool => 'Links';

  @override
  String get delete => 'Delete';

  @override
  String get cropTool => 'Crop';

  @override
  String get splitTool => 'Split';

  @override
  String get replaceTool => 'Replace';

  @override
  String get currentLocationSection => 'Current location';

  @override
  String get defaultAddress => 'Default address';

  @override
  String get workRadiusSection => 'Work radius';

  @override
  String get savedAddressesSection => 'Saved addresses';

  @override
  String get addNew => 'Add new';

  @override
  String get work => 'Work';

  @override
  String get accountSetupTitle => 'Set up your account';

  @override
  String get accountSetupSubtitle =>
      'Just a couple of details so people know who they are talking to.';

  @override
  String get accountSetupDisplayNameLabel => 'Display name';

  @override
  String get accountSetupDisplayNameHint => 'Your name';

  @override
  String get accountSetupDisplayNameHelper =>
      'This appears on your profile. You can change it later.';

  @override
  String get accountSetupBirthdayLabel => 'Birthday';

  @override
  String get accountSetupBirthdayHelper =>
      'ViHi uses this to confirm you are old enough to use the app.';

  @override
  String get accountSetupDisplayNameError => 'Please enter your display name.';

  @override
  String get accountSetupUsernameError =>
      'Could not create a username. Please try again.';

  @override
  String get firstUseChoiceTitle => 'ViHi makes everyday help easy';

  @override
  String get firstUseChoiceSubtitle =>
      'Post a short video of the work you need done, or browse nearby work you can do.';

  @override
  String get firstUseGetHelpTitle => 'Post a gig';

  @override
  String get firstUseGetHelpBody =>
      'Show the work you need done with a short video. Nearby pros can send offers.';

  @override
  String get firstUseFindWorkTitle => 'Find work nearby';

  @override
  String get firstUseFindWorkBody =>
      'Browse nearby video tasks, send a quote, and get hired.';

  @override
  String get firstUseServiceAcRepair => 'AC repair';

  @override
  String get firstUseServiceHomeCleaning => 'Home cleaning';

  @override
  String get firstUseServiceWaterPurifier => 'Water purifier';

  @override
  String get firstUseClientIntroTitle =>
      'Show the work you need done. Get offers faster.';

  @override
  String get firstUseClientIntroBody =>
      'Record or upload a short video so nearby pros can understand the task and respond clearly.';

  @override
  String get firstUseClientInfoTitle => 'What happens next';

  @override
  String get firstUseClientInfoBody =>
      'We will help you add details like location, urgency, and budget before you post.';

  @override
  String get firstUseClientCta => 'Show me around';

  @override
  String get firstUseProIntroTitle => 'Find nearby work you can do';

  @override
  String get firstUseProIntroBody =>
      'Watch local video requests, send a clear quote, and chat with people who need help.';

  @override
  String get firstUseProTrustTitle => 'Build trust to get hired faster';

  @override
  String get firstUseProTrustBody =>
      'Complete your profile and add work videos later to help people choose you.';

  @override
  String get firstUseProCta => 'Browse requests';

  @override
  String get acceptedChatSafetyTitle => 'Before the work starts';

  @override
  String get acceptedChatSafetyClientStep1Title => 'Check who you hired';

  @override
  String get acceptedChatSafetyClientStep1Body =>
      'Review the pro profile, quote, and chat details before work starts.';

  @override
  String get acceptedChatSafetyClientStep2Title => 'Pay after the work is done';

  @override
  String get acceptedChatSafetyClientStep2Body =>
      'Only transfer money once the job is completed and you are satisfied.';

  @override
  String get acceptedChatSafetyClientStep3Title => 'Pay only when satisfied';

  @override
  String get acceptedChatSafetyClientStep3Body =>
      'Never pay an advance. Share your completion code only after the work is done and you have paid.';

  @override
  String get acceptedChatSafetyProStep1Title => 'Confirm the job details';

  @override
  String get acceptedChatSafetyProStep1Body =>
      'Use chat to confirm timing, location, scope, and price before you start.';

  @override
  String get acceptedChatSafetyProStep2Title => 'Complete the work first';

  @override
  String get acceptedChatSafetyProStep2Body =>
      'Ask for completion confirmation only after the job is done.';

  @override
  String get acceptedChatSafetyProStep3Title => 'Keep everything in ViHi';

  @override
  String get acceptedChatSafetyProStep3Body =>
      'Use ViHi chat so both sides can track the work clearly.';

  @override
  String get acceptedChatSafetyGotIt => 'Got it';

  @override
  String get createPostHelpMeChoose => 'Help me choose';

  @override
  String get createPostHelpTitle => 'Which one should I choose?';

  @override
  String get createPostHelpShareVideoTitle => 'Share a video';

  @override
  String get createPostHelpShareVideoBody =>
      'Use this for updates, work samples, tips, or regular videos. People can watch, like, comment, and share.';

  @override
  String get createPostHelpShareVideoExamples =>
      'A quick repair tip, a work sample, a before-and-after, or a regular update.';

  @override
  String get createPostHelpRequestHelpTitle => 'Post your event request';

  @override
  String get createPostHelpRequestHelpBody =>
      'Use this when you\'re planning an event. Nearby pros can send quotes, chat with you, and you can choose who to book.';

  @override
  String get createPostHelpRequestHelpExamples =>
      'Bridal makeup for a wedding, stage décor for a birthday, mehndi setup, or any celebration you\'re planning.';

  @override
  String get createPostHelpExamplesLabel => 'Examples';

  @override
  String get firstUseFeedClientNudgeTitle => 'Ready to post a task?';

  @override
  String get firstUseFeedClientNudgeBody =>
      'Tap plus to post a short video task. Nearby pros can send offers.';

  @override
  String get firstUseFeedClientNudgeCta => 'Post a task';

  @override
  String get firstUseFeedProNudgeTitle => 'Find work from the feed';

  @override
  String get firstUseFeedProNudgeBody =>
      'Watch requests, tap Quote when the work fits, and track sent quotes from My Quotes.';

  @override
  String firstUseCoachStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get firstUseCoachGotIt => 'Got it';

  @override
  String get firstUseCoachClientPostTitle => 'Post a task';

  @override
  String get firstUseCoachClientPostBody =>
      'Tap plus when you need work done. Choose Post a task and share a short video for nearby pros.';

  @override
  String get firstUseCoachClientInboxTitle => 'Watch for replies';

  @override
  String get firstUseCoachClientInboxBody =>
      'Messages and accepted work chats appear here.';

  @override
  String get firstUseCoachClientQuotesTitle => 'Compare offers';

  @override
  String get firstUseCoachClientQuotesBody =>
      'Open Quotes to review offers people send for your requests.';

  @override
  String get firstUseCoachProQuoteTitle => 'Send a quote';

  @override
  String get firstUseCoachProQuoteBody =>
      'If the request fits your skills, tap Quote to send your price and message.';

  @override
  String get firstUseCoachProLanguageTitle => 'Use language help';

  @override
  String get firstUseCoachProLanguageBody =>
      'Use captions or See original when you want to understand the request clearly.';

  @override
  String get firstUseCoachProInboxTitle => 'Chat with posters';

  @override
  String get firstUseCoachProInboxBody =>
      'When someone replies or accepts your quote, the conversation appears here.';

  @override
  String get firstUseCoachProQuotesTitle => 'Track your quotes';

  @override
  String get firstUseCoachProQuotesBody =>
      'Open My Quotes to see sent quotes, accepted work, and follow-ups.';

  @override
  String get firstUseMediaPickerNudgeTitle => 'Start with a clear video';

  @override
  String get firstUseMediaPickerNudgeBody =>
      'Record the issue or choose a short video that shows what needs to be done.';

  @override
  String get firstUsePostDetailsNudgeTitle => 'Review before posting';

  @override
  String get firstUsePostDetailsNudgeBody =>
      'Check the title, description, location, urgency, and budget. You can edit anything before it goes live.';

  @override
  String get firstUseInboxNudgeTitle => 'Keep work chats here';

  @override
  String get firstUseInboxNudgeBody =>
      'Questions, offers, and accepted jobs stay in Inbox so both sides can track the conversation.';

  @override
  String get firstUseQuotesNudgeTitle => 'Track offers and quotes';

  @override
  String get firstUseQuotesNudgeBody =>
      'Use Received to compare offers on your requests. Use Sent to manage quotes you have sent.';

  @override
  String get firstUseProfileTrustNudgeTitle => 'Build trust faster';

  @override
  String get firstUseProfileTrustNudgeBody =>
      'Add a photo, profile details, and work videos so people feel confident choosing you.';

  @override
  String get firstUseProfileTrustNudgeCta => 'Edit profile';

  @override
  String get workflowActionRequestStart => 'Start work';

  @override
  String get workflowActionApproveStart => 'Approve start';

  @override
  String get workflowActionImFinished => 'I\'m finished';

  @override
  String get workflowActionPay => 'Pay';

  @override
  String workflowActionPayAmount(String amount) {
    return 'Pay $amount';
  }

  @override
  String get workflowActionLeaveReview => 'Leave review';

  @override
  String get workflowActionViewGig => 'View gig';

  @override
  String get workflowActionDeclineQuote => 'Decline quote';

  @override
  String get workflowActionContinue => 'Continue';

  @override
  String get workflowHeadlineQuoteAccepted => 'Quote accepted';

  @override
  String get workflowHeadlineHireConfirmed => 'Hire confirmed';

  @override
  String get workflowHeadlineStartRequested => 'Start requested';

  @override
  String get workflowHeadlineInProgress => 'Work in progress';

  @override
  String get workflowHeadlineWorkFinished => 'Work finished';

  @override
  String get workflowHeadlineCompleted => 'Gig completed';

  @override
  String get workflowHeadlineCancelled => 'Gig cancelled';

  @override
  String get workflowHeadlineCancellationRequested => 'Cancellation requested';

  @override
  String get workflowHeadlineSuperseded => 'Another pro hired';

  @override
  String get workflowHeadlineUpdate => 'Gig update';

  @override
  String workflowBodyAwaitingHireClient(String name) {
    return 'You shortlisted $name\'s quote. Chat to confirm details, then hire them or decline.';
  }

  @override
  String workflowBodyAwaitingHirePro(String name) {
    return '$name accepted your quote. Waiting for them to hire you.';
  }

  @override
  String workflowBodyAwaitingStartPro(String name) {
    return '$name hired you. Start the work when you\'re ready.';
  }

  @override
  String workflowBodyAwaitingStartClient(String name) {
    return '$name is hired. Waiting for them to start the work.';
  }

  @override
  String workflowBodyStartApprovalClient(String name) {
    return '$name is ready to start. Approve start when you\'re ready.';
  }

  @override
  String workflowBodyStartApprovalPro(String name) {
    return 'Start requested. Waiting for $name to approve.';
  }

  @override
  String workflowBodyInProgressPro(String name) {
    return '$name approved the start. Tap I\'m finished when the work is ready to check.';
  }

  @override
  String workflowBodyInProgressClient(String name) {
    return '$name started the work. They\'ll let you know when it\'s finished.';
  }

  @override
  String workflowBodyFinishedClient(String name) {
    return '$name says the work is finished. Check it, then pay to complete the gig.';
  }

  @override
  String workflowBodyFinishedClientWithPrice(String name, String price) {
    return '$name says the work is finished. Check it, then pay $price to complete the gig.';
  }

  @override
  String workflowBodyFinishedPro(String name) {
    return 'Waiting for $name to check the work and finish the gig.';
  }

  @override
  String get workflowBodyCompletedReview =>
      'The gig is complete. Leave a review when you\'re ready.';

  @override
  String get workflowBodyCompleted => 'The gig is complete.';

  @override
  String get workflowBodyCancelled => 'This gig was cancelled.';

  @override
  String get workflowBodyCancellationRequestedSelf =>
      'Cancellation requested. Waiting for support to review it.';

  @override
  String workflowBodyCancellationRequestedPeer(String name) {
    return '$name requested to cancel this gig. Waiting for support to review it.';
  }

  @override
  String workflowBodySuperseded(String name) {
    return '$name hired another pro for this gig.';
  }

  @override
  String get workflowBodyFallback => 'Open the gig for the latest update.';

  @override
  String workflowPriceQuote(String price) {
    return 'Quote price: $price';
  }

  @override
  String workflowPriceFinal(String price) {
    return 'Final price: $price';
  }

  @override
  String workflowPriceYourQuote(String price) {
    return 'Your quote: $price';
  }

  @override
  String workflowPriceThisQuote(String price) {
    return 'This quote: $price';
  }

  @override
  String workflowPriceGeneric(String price) {
    return 'Price: $price';
  }

  @override
  String get workflowPeerFallbackName => 'They';

  @override
  String workflowSnackbarHired(String name) {
    return 'Hired $name';
  }

  @override
  String get workflowSnackbarQuoteDeclined => 'Quote declined';

  @override
  String get workflowSnackbarStartRequested => 'Start request sent';

  @override
  String get workflowSnackbarStarted => 'Gig started';

  @override
  String workflowSnackbarFinishRequested(String name) {
    return 'Marked as finished. Waiting for $name.';
  }

  @override
  String get workflowSnackbarUpdated => 'Gig updated';

  @override
  String workflowPayConfirmTitle(String amount) {
    return 'Pay $amount?';
  }

  @override
  String workflowPayConfirmBody(String amount, String name) {
    return 'This releases $amount from escrow to $name and completes the booking.';
  }

  @override
  String get escrowBookingTitle => 'Secure this booking';

  @override
  String escrowBookingSubtitle(String name) {
    return 'Pay the advance now to confirm $name. It\'s held safely in escrow.';
  }

  @override
  String get escrowBookingServiceRow => 'Service price';

  @override
  String get escrowBookingFeeRow => 'Platform fee';

  @override
  String get escrowBookingTotalRow => 'Total to pay now';

  @override
  String escrowBookingProtection(String name) {
    return 'Your money is held by ViHi and released to $name only after the work is done.';
  }

  @override
  String escrowBookingPayCta(String amount) {
    return 'Pay $amount securely';
  }

  @override
  String get mockCheckoutTitle => 'Secure checkout';

  @override
  String get mockCheckoutTestModeBanner => 'Test mode — no real money moves';

  @override
  String get mockCheckoutAmountCaption => 'Amount to pay';

  @override
  String mockCheckoutPayCta(String amount) {
    return 'Pay $amount';
  }

  @override
  String get mockCheckoutCancel => 'Cancel payment';

  @override
  String get escrowCheckoutCancelled =>
      'Payment cancelled — your booking isn\'t confirmed yet.';

  @override
  String escrowAdvancePaid(String name) {
    return 'Advance paid — $name can now start the work.';
  }

  @override
  String get workflowActionPayAdvance => 'Pay advance';

  @override
  String workflowActionPayAdvanceAmount(String amount) {
    return 'Pay advance $amount';
  }

  @override
  String get workflowActionRaiseDispute => 'Report a problem';

  @override
  String get workflowSnackbarDisputeRaised =>
      'Reported — our team will review it.';

  @override
  String get workflowDisputeTitle => 'Report a problem';

  @override
  String workflowDisputeHint(String name) {
    return 'Tell us what went wrong with $name. Your payment stays safe in escrow while we look into it.';
  }

  @override
  String get workflowDisputeFieldHint => 'Describe the issue';

  @override
  String get workflowDisputeSubmit => 'Submit report';

  @override
  String get workflowHeadlineAwaitingAdvance => 'Pay to confirm';

  @override
  String get workflowHeadlineDisputeRaised => 'Under review';

  @override
  String workflowBodyAwaitingAdvanceClient(String name) {
    return 'Pay the advance to confirm $name and lock in the booking.';
  }

  @override
  String workflowBodyAwaitingAdvanceClientWithPrice(String name, String price) {
    return 'Pay $price to confirm $name and lock in the booking.';
  }

  @override
  String workflowBodyAwaitingAdvancePro(String name) {
    return 'Waiting for $name to pay the advance and confirm the booking.';
  }

  @override
  String workflowBodyDisputeRaised(String name) {
    return 'Our team is reviewing this booking with $name. Your payment stays in escrow until it\'s resolved.';
  }

  @override
  String get escrowChipPending => 'Advance pending';

  @override
  String get escrowChipHeld => 'In escrow';

  @override
  String get escrowChipReleasing => 'Releasing';

  @override
  String get escrowChipPaidOut => 'Paid out';

  @override
  String get escrowChipRefunded => 'Refunded';

  @override
  String get escrowChipFailed => 'Payment failed';

  @override
  String get categoryMakeup => 'Makeup';

  @override
  String get categoryDecor => 'Décor';

  @override
  String get becomeProviderTitle => 'Become a provider';

  @override
  String get becomeProviderSubtitle =>
      'Set up your provider profile to start receiving event bookings. You can edit everything later.';

  @override
  String get becomeProviderCategoriesLabel => 'What do you offer?';

  @override
  String get becomeProviderHeadlineLabel => 'Your headline';

  @override
  String get becomeProviderHeadlineHint =>
      'e.g. Bridal makeup artist · 8 years';

  @override
  String becomeProviderServiceAreaNote(String city) {
    return 'You\'ll receive bookings in $city.';
  }

  @override
  String get becomeProviderKycNote =>
      'Your ViHi verification carries over — no extra paperwork.';

  @override
  String get becomeProviderCta => 'Go live';

  @override
  String get becomeProviderError =>
      'Couldn\'t set up your provider profile. Please try again.';

  @override
  String get becomeProviderSuccess =>
      'You\'re live! Clients can now find and book you.';

  @override
  String get modeSwitchSectionTitle => 'Working as';

  @override
  String get modeSwitchSubtitle =>
      'Switch between booking services and providing them.';

  @override
  String get modeClient => 'Client';

  @override
  String get modeProvider => 'Provider';

  @override
  String get modeSwitchToClient => 'Client view';

  @override
  String get providerStatusLive => 'Live';

  @override
  String get providerStatusOnboarding => 'Setting up';

  @override
  String get providerDashboardTitle => 'Dashboard';

  @override
  String providerDashboardGreeting(String name) {
    return 'Hi $name 👋';
  }

  @override
  String get providerDashboardGreetingPlain => 'Welcome back 👋';

  @override
  String get providerDashboardCompletedBookings => 'Completed bookings';

  @override
  String get providerDashboardCategories => 'Service categories';

  @override
  String get providerDashboardYourWork => 'Your work';

  @override
  String get providerDashboardBrowseRequests => 'Open requests';

  @override
  String get providerDashboardBrowseRequestsHint =>
      'Find new events to quote on';

  @override
  String get providerDashboardMyQuotes => 'My quotes';

  @override
  String get providerDashboardMyQuotesHint => 'Quotes you\'ve sent';

  @override
  String get providerDashboardMyJobs => 'My jobs';

  @override
  String get providerDashboardMyJobsHint => 'Active and completed bookings';

  @override
  String get providerDashboardEditProfile => 'Edit my profile';

  @override
  String get providerDashboardEditProfileHint => 'Headline, photo and details';

  @override
  String get providerDashboardMyStorefront => 'My storefront';

  @override
  String get providerDashboardMyStorefrontHint =>
      'Preview and share your public page';

  @override
  String get storefrontLoadError =>
      'Couldn\'t load this storefront. Please try again.';

  @override
  String get storefrontNotProvider => 'This user isn\'t offering services yet.';

  @override
  String storefrontReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String get storefrontPortfolio => 'Portfolio';

  @override
  String get storefrontBookCta => 'Book this provider';

  @override
  String get categoryBrowseTitle => 'Browse providers';

  @override
  String get categoryBrowseSubtitle =>
      'Find trusted providers for your celebration.';

  @override
  String get clientAccountTitle => 'Account';

  @override
  String get clientAccountSubtitle => 'Your bookings and saved providers';

  @override
  String get clientAccountBookings => 'My bookings';

  @override
  String get clientAccountSavedProviders => 'Saved providers';

  @override
  String get clientAccountMyReviews => 'Reviews I\'ve left';

  @override
  String get clientAccountEditProfile => 'Edit profile';

  @override
  String get clientAccountMyStorefront => 'My storefront';

  @override
  String get savedProvidersError =>
      'Couldn\'t load saved providers. Please try again.';

  @override
  String get savedProvidersEmpty =>
      'You haven\'t saved any providers yet. Tap the heart on a storefront to save it here.';

  @override
  String get untitledGig => 'Untitled gig';

  @override
  String get noDescriptionProvided => 'No description provided.';

  @override
  String get unableToLoadQuote => 'Unable to load quote';

  @override
  String quotesReceivedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count quotes received',
      one: '1 quote received',
    );
    return '$_temp0';
  }

  @override
  String get quoteActionShortlist => 'Shortlist & chat';

  @override
  String get declineQuoteConfirmTitle => 'Decline this quote?';

  @override
  String get declineQuoteConfirmBody => 'This closes this quote.';

  @override
  String get hireConfirmSafetyNote =>
      'Pay only in cash, after the work is done. Never pay an advance.';

  @override
  String quoteRatingLabel(String rating) {
    return '$rating ★';
  }

  @override
  String workflowCompletionCodeLabel(String code) {
    return 'Completion code: $code';
  }

  @override
  String workflowCompletionCodeHint(String name) {
    return 'Give this code to $name once the work is done so they can mark it finished. You\'ll pay after that.';
  }

  @override
  String get workflowActionEnterCode => 'Enter completion code';

  @override
  String workflowEnterCodeHint(String name) {
    return 'Ask $name for the 4-digit code after they check the work and pay.';
  }

  @override
  String workflowEnterCodeError(String name) {
    return 'That code is not correct. Check with $name and try again.';
  }

  @override
  String get workflowEnterCodeLocked =>
      'Too many wrong attempts. Contact support to complete this gig.';

  @override
  String get workflowActionReportNotPaid => 'Report not paid';

  @override
  String get workflowNotPaidConfirmTitle => 'Report payment not received?';

  @override
  String workflowNotPaidConfirmBody(String name) {
    return 'Use this only if the work is done but $name has not paid. Support will review.';
  }

  @override
  String workflowBodyNotPaidPro(String name) {
    return 'You reported the payment as not received. Support will review. $name can still pay and share the code to finish.';
  }

  @override
  String workflowBodyNotPaidClient(String name) {
    return '$name reported the payment as not received. Pay in cash and share your completion code to finish, or contact support.';
  }

  @override
  String get workflowSnackbarNotPaidReported =>
      'Report sent. Support will review.';

  @override
  String get gigPostBlockedUnpaid =>
      'A gig you posted has payment reported as not received. Resolve it before posting a new gig.';

  @override
  String get workflowActionProposePrice => 'Propose new price';

  @override
  String get workflowActionAcceptPrice => 'Accept new price';

  @override
  String get workflowActionDeclinePrice => 'Keep current price';

  @override
  String get workflowProposePriceTitle => 'Propose a new price';

  @override
  String workflowProposePriceHint(String name) {
    return 'Both you and $name must agree before the price changes.';
  }

  @override
  String workflowProposedPriceLabel(String price) {
    return 'Proposed price: $price';
  }

  @override
  String workflowProposedPricePendingYou(String name) {
    return 'Waiting for $name to respond to your proposed price.';
  }

  @override
  String workflowProposedPricePendingPeer(String name) {
    return '$name proposed this price. Accept it or keep the current price.';
  }

  @override
  String workflowAcceptPriceConfirmBody(String price) {
    return 'The agreed price becomes $price. Pay only in cash, after the work is done.';
  }

  @override
  String get workflowSnackbarPriceProposed => 'New price sent for approval';

  @override
  String get workflowSnackbarPriceAccepted => 'Price updated';

  @override
  String get workflowSnackbarPriceDeclined => 'Current price kept';

  @override
  String get workflowActionCancelPrice => 'Cancel price change';

  @override
  String get workflowSnackbarPriceCancelled => 'Price change cancelled';

  @override
  String get workflowPriceEventProposedTitle => 'New price proposed';

  @override
  String get workflowPriceEventAcceptedTitle => 'Price updated';

  @override
  String get workflowPriceEventDeclinedTitle => 'Price change declined';

  @override
  String get workflowPriceEventCancelledTitle => 'Price change cancelled';

  @override
  String workflowPriceEventProposedBody(String name, String price) {
    return '$name proposed $price for this gig.';
  }

  @override
  String workflowPriceEventProposedBodyPlain(String name) {
    return '$name proposed a new price for this gig.';
  }

  @override
  String workflowPriceEventAcceptedBody(String price) {
    return 'The agreed price is now $price.';
  }

  @override
  String get workflowPriceEventAcceptedBodyPlain =>
      'The new price was accepted.';

  @override
  String get workflowPriceEventDeclinedBody =>
      'The current price stays in place.';

  @override
  String get workflowPriceEventCancelledBody =>
      'The price change was cancelled — the current price stays in place.';

  @override
  String workflowFinishCodeHint(String name) {
    return 'Ask $name for the completion code shown in their chat, then enter it to finish.';
  }

  @override
  String get workflowFinishCodeCooldown =>
      'Too many wrong codes. Wait a moment, then try again.';

  @override
  String workflowFinishCodeError(String name) {
    return 'That code doesn\'t match. Check it with $name and try again.';
  }

  @override
  String get workflowPaySheetTitle => 'Record payment';

  @override
  String workflowPaySheetTitleAmount(String amount) {
    return 'Pay $amount';
  }

  @override
  String workflowPaySheetSubtitle(String name) {
    return 'How did you pay $name? This completes the gig.';
  }

  @override
  String get workflowPayOnline => 'Pay via UPI / online';

  @override
  String get workflowPayOnlineHint => 'Paid by UPI, card, or wallet';

  @override
  String get workflowPayCash => 'Pay cash';

  @override
  String get workflowPayCashHint => 'Paid in person with cash';

  @override
  String get workflowProofLabel => 'Work photos';

  @override
  String get chatOffPlatformWarning =>
      'For your safety, keep chat and payments in ViHi. Pay in cash only after the work is done — never pay an advance.';

  @override
  String get reportReviewReasonExtortion =>
      'Review used as a threat or for extortion';

  @override
  String workflowProofHint(String name) {
    return 'Add up to 3 photos of the finished work (optional). They help support if $name reports a problem.';
  }

  @override
  String get workflowProofAddPhotos => 'Add photos';

  @override
  String get workflowProofUploadFailed =>
      'Could not upload the photos. Try again, or remove them and finish without photos.';

  @override
  String get cancelBookingConfirmTitle => 'Cancel booking?';

  @override
  String get keepBookingAction => 'Keep it';

  @override
  String get cancelBookingAction => 'Cancel booking';

  @override
  String get bookingScreenTitle => 'Booking';

  @override
  String get reviewNoteHint => 'Share how it went (optional)';

  @override
  String get jobScreenTitle => 'Job';

  @override
  String get completionCodeHint => '0000';

  @override
  String get fromPriceLabel => 'from';

  @override
  String get cancelBookingPolicyBody =>
      'Your escrow payment will be refunded per the cancellation policy.';
}
