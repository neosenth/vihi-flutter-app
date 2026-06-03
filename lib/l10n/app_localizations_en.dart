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
      'Limits your job discovery to the immediate local area for faster travel.';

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
  String get continueToChat => 'Continue to chat';

  @override
  String get youAreHired => 'You are Hired!';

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
  String get linkCopied => 'Link copied to clipboard';

  @override
  String get gigRibbonView => 'View';

  @override
  String get gigDetailsUrgent => 'Urgent';

  @override
  String get gigDetailsGigCompleted => 'Gig Completed';

  @override
  String get gigDetailsGigInProgress => 'Gig In Progress';

  @override
  String get gigDetailsEngineerArriving => 'Engineer Arriving';

  @override
  String get gigDetailsGigStartPending => 'Gig Start Pending';

  @override
  String get gigDetailsCancelGig => 'Cancel Gig';

  @override
  String get gigDetailsReject => 'Reject';

  @override
  String get gigDetailsStart => 'Start';

  @override
  String get gigDetailsHire => 'Hire';

  @override
  String get gigDetailsMarkAsDone => 'Mark as Done';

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
  String get quoteHistoryRejected => 'Rejected';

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
  String get notificationsNewGigPostings => 'New Gig Postings';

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
  String get quotesFilterRejected => 'Rejected';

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
  String get quotesStatusPending => 'PENDING';

  @override
  String get quotesStatusAccepted => 'ACCEPTED';

  @override
  String get quotesStatusRejected => 'REJECTED';

  @override
  String get quotesStatusWithdrawn => 'WITHDRAWN';

  @override
  String get quotesStatusHired => 'HIRED';

  @override
  String get quotesStatusUnknown => 'UNKNOWN';

  @override
  String get quoteDetailsYourAmount => 'YOUR QUOTE AMOUNT';

  @override
  String get quoteDetailsGigDescription => 'GIG DESCRIPTION';

  @override
  String quoteDetailsSubmittedAt(String time) {
    return 'Submitted $time';
  }

  @override
  String get quoteDetailsEmployer => 'Employer';

  @override
  String get quoteDetailsRejectedMessage =>
      'This quote was not selected. Explore other gigs and keep applying.';

  @override
  String get quoteDetailsChatWithClient => 'Chat with Client';

  @override
  String get gigDetailTitle => 'Gig';

  @override
  String get quotesSectionTitle => 'Quotes';

  @override
  String get couldNotLoadQuotes => 'Could not load quotes';

  @override
  String get quoteAcceptedMessage => 'Quote accepted';

  @override
  String get quoteRejectedMessage => 'Quote rejected';

  @override
  String get failedToAcceptQuote => 'Failed to accept quote';

  @override
  String get failedToRejectQuote => 'Failed to reject quote';

  @override
  String get hiredSuccessMessage => 'Hired! You can chat in the conversation.';

  @override
  String get failedToHire => 'Failed to hire';

  @override
  String get quoterLabel => 'Quoter';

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
  String get gigQuotedingClosed => 'Quoteding is closed for this gig.';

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
  String get alertQuoteOutcomeRejected => 'Your quote was not selected.';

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
  String get alertQuoteDenied => 'Denied';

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
  String get createPostNormalOptionTitle => 'Normal Post';

  @override
  String get createPostNormalOptionSubtitle => 'Share a regular video';

  @override
  String get createPostGigOptionTitle => 'Gig Post';

  @override
  String get createPostGigOptionSubtitle => 'Share the gig video';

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
}

/// The translations for English, as used in India (`en_IN`).
class AppLocalizationsEnIn extends AppLocalizationsEn {
  AppLocalizationsEnIn() : super('en_IN');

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
      'Limits your job discovery to the immediate local area for faster travel.';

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
  String get continueToChat => 'Continue to chat';

  @override
  String get youAreHired => 'You are Hired!';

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
  String get linkCopied => 'Link copied to clipboard';

  @override
  String get gigRibbonView => 'View';

  @override
  String get gigDetailsUrgent => 'Urgent';

  @override
  String get gigDetailsGigCompleted => 'Gig Completed';

  @override
  String get gigDetailsGigInProgress => 'Gig In Progress';

  @override
  String get gigDetailsEngineerArriving => 'Engineer Arriving';

  @override
  String get gigDetailsGigStartPending => 'Gig Start Pending';

  @override
  String get gigDetailsCancelGig => 'Cancel Gig';

  @override
  String get gigDetailsReject => 'Reject';

  @override
  String get gigDetailsStart => 'Start';

  @override
  String get gigDetailsHire => 'Hire';

  @override
  String get gigDetailsMarkAsDone => 'Mark as Done';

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
  String get quoteHistoryRejected => 'Rejected';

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
  String get notificationsNewGigPostings => 'New Gig Postings';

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
  String get quotesFilterRejected => 'Rejected';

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
  String get quotesStatusPending => 'PENDING';

  @override
  String get quotesStatusAccepted => 'ACCEPTED';

  @override
  String get quotesStatusRejected => 'REJECTED';

  @override
  String get quotesStatusWithdrawn => 'WITHDRAWN';

  @override
  String get quotesStatusHired => 'HIRED';

  @override
  String get quotesStatusUnknown => 'UNKNOWN';

  @override
  String get quoteDetailsYourAmount => 'YOUR QUOTE AMOUNT';

  @override
  String get quoteDetailsGigDescription => 'GIG DESCRIPTION';

  @override
  String quoteDetailsSubmittedAt(String time) {
    return 'Submitted $time';
  }

  @override
  String get quoteDetailsEmployer => 'Employer';

  @override
  String get quoteDetailsRejectedMessage =>
      'This quote was not selected. Explore other gigs and keep applying.';

  @override
  String get quoteDetailsChatWithClient => 'Chat with Client';

  @override
  String get gigDetailTitle => 'Gig';

  @override
  String get quotesSectionTitle => 'Quotes';

  @override
  String get couldNotLoadQuotes => 'Could not load quotes';

  @override
  String get quoteAcceptedMessage => 'Quote accepted';

  @override
  String get quoteRejectedMessage => 'Quote rejected';

  @override
  String get failedToAcceptQuote => 'Failed to accept quote';

  @override
  String get failedToRejectQuote => 'Failed to reject quote';

  @override
  String get hiredSuccessMessage => 'Hired! You can chat in the conversation.';

  @override
  String get failedToHire => 'Failed to hire';

  @override
  String get quoterLabel => 'Quoter';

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
  String get gigQuotedingClosed => 'Quoteding is closed for this gig.';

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
  String get alertQuoteOutcomeRejected => 'Your quote was not selected.';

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
  String get alertQuoteDenied => 'Denied';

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
  String get createPostNormalOptionTitle => 'Normal Post';

  @override
  String get createPostNormalOptionSubtitle => 'Share a regular video';

  @override
  String get createPostGigOptionTitle => 'Gig Post';

  @override
  String get createPostGigOptionSubtitle => 'Share the gig video';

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
}
