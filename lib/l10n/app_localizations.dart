import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_or.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('ta'),
    Locale('te'),
    Locale('bn'),
    Locale('or'),
    Locale('mr'),
    Locale('gu'),
    Locale('kn'),
    Locale('ml'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'ViHi'**
  String get appName;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @discover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discover;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @chooseLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your\nlanguage'**
  String get chooseLanguageTitle;

  /// No description provided for @chooseLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please choose your preferred language to continue. This will update app\'s content.'**
  String get chooseLanguageSubtitle;

  /// No description provided for @searchLanguage.
  ///
  /// In en, this message translates to:
  /// **'Search Language'**
  String get searchLanguage;

  /// No description provided for @phoneScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your\nphone number'**
  String get phoneScreenTitle;

  /// No description provided for @phoneScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We will send you a verification code'**
  String get phoneScreenSubtitle;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You would\'ve received a 6 digit code on your phone'**
  String get otpSubtitle;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendCode;

  /// No description provided for @resendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String resendCodeIn(int seconds);

  /// No description provided for @didNotReceiveCode.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive the code?'**
  String get didNotReceiveCode;

  /// No description provided for @splashTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to ViHi'**
  String get splashTitle;

  /// No description provided for @splashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect, Share, Inspire'**
  String get splashSubtitle;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @onboardingNameTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your name?'**
  String get onboardingNameTitle;

  /// No description provided for @onboardingNameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your name so others can find you'**
  String get onboardingNameSubtitle;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First Name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last Name'**
  String get lastName;

  /// No description provided for @onboardingDobTitle.
  ///
  /// In en, this message translates to:
  /// **'When\'s your birthday?'**
  String get onboardingDobTitle;

  /// No description provided for @onboardingDobSubtitle.
  ///
  /// In en, this message translates to:
  /// **'ViHi uses your birthday to confirm you meet the 18+ requirement and personalize your experience.'**
  String get onboardingDobSubtitle;

  /// No description provided for @minimumAgeRequirement.
  ///
  /// In en, this message translates to:
  /// **'You must be at least 18 to use ViHi.'**
  String get minimumAgeRequirement;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get selectDate;

  /// No description provided for @onboardingProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your profile'**
  String get onboardingProfileTitle;

  /// No description provided for @onboardingProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add a photo and username to complete your profile'**
  String get onboardingProfileSubtitle;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @usernameAvailable.
  ///
  /// In en, this message translates to:
  /// **'Username is available'**
  String get usernameAvailable;

  /// No description provided for @usernameTaken.
  ///
  /// In en, this message translates to:
  /// **'Username is already taken'**
  String get usernameTaken;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add Photo'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change Photo'**
  String get changePhoto;

  /// No description provided for @onboardingPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable permissions'**
  String get onboardingPermissionsTitle;

  /// No description provided for @onboardingPermissionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'These permissions help us provide a better experience'**
  String get onboardingPermissionsSubtitle;

  /// No description provided for @cameraPermission.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get cameraPermission;

  /// No description provided for @cameraPermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'Take photos and videos'**
  String get cameraPermissionDesc;

  /// No description provided for @microphonePermission.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get microphonePermission;

  /// No description provided for @microphonePermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'Record audio for videos'**
  String get microphonePermissionDesc;

  /// No description provided for @notificationPermission.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationPermission;

  /// No description provided for @notificationPermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'Stay updated with latest activity'**
  String get notificationPermissionDesc;

  /// No description provided for @allowAll.
  ///
  /// In en, this message translates to:
  /// **'Allow All'**
  String get allowAll;

  /// No description provided for @onboardingFollowTitle.
  ///
  /// In en, this message translates to:
  /// **'People you may know'**
  String get onboardingFollowTitle;

  /// No description provided for @onboardingFollowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follow some accounts to get started'**
  String get onboardingFollowSubtitle;

  /// No description provided for @follow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @gigRadius.
  ///
  /// In en, this message translates to:
  /// **'Gig Radius'**
  String get gigRadius;

  /// No description provided for @showOnlyNearbyGigs.
  ///
  /// In en, this message translates to:
  /// **'Show only nearby gigs'**
  String get showOnlyNearbyGigs;

  /// No description provided for @gigRadiusPreferenceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Limits your gig discovery to the immediate local area for faster travel.'**
  String get gigRadiusPreferenceSubtitle;

  /// No description provided for @gigRadiusValue.
  ///
  /// In en, this message translates to:
  /// **'{value} km'**
  String gigRadiusValue(int value);

  /// No description provided for @turnOnCaptions.
  ///
  /// In en, this message translates to:
  /// **'Turn on Captions'**
  String get turnOnCaptions;

  /// No description provided for @showCaptionsWhileWatchingVideos.
  ///
  /// In en, this message translates to:
  /// **'Show captions while watching videos'**
  String get showCaptionsWhileWatchingVideos;

  /// No description provided for @captionSize.
  ///
  /// In en, this message translates to:
  /// **'Caption Size'**
  String get captionSize;

  /// No description provided for @captionSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get captionSizeSmall;

  /// No description provided for @captionSizeDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get captionSizeDefault;

  /// No description provided for @captionSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get captionSizeMedium;

  /// No description provided for @captionSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get captionSizeLarge;

  /// No description provided for @captionSizeExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra Large'**
  String get captionSizeExtraLarge;

  /// No description provided for @captionPreview.
  ///
  /// In en, this message translates to:
  /// **'Caption preview'**
  String get captionPreview;

  /// No description provided for @captionsPreparingTitle.
  ///
  /// In en, this message translates to:
  /// **'Captions are being prepared'**
  String get captionsPreparingTitle;

  /// No description provided for @captionsPreparingMessage.
  ///
  /// In en, this message translates to:
  /// **'Caption options will appear here as soon as they are ready.'**
  String get captionsPreparingMessage;

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpSupport;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @welcomeToVihi.
  ///
  /// In en, this message translates to:
  /// **'Welcome to ViHi!'**
  String get welcomeToVihi;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirmMessage;

  /// No description provided for @feedForYou.
  ///
  /// In en, this message translates to:
  /// **'For You'**
  String get feedForYou;

  /// No description provided for @feedFollowing.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get feedFollowing;

  /// No description provided for @feedGigs.
  ///
  /// In en, this message translates to:
  /// **'Gigs'**
  String get feedGigs;

  /// No description provided for @quote.
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get quote;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Connection error. Please check your internet.'**
  String get errorNetwork;

  /// No description provided for @offlineBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Some features may be limited.'**
  String get offlineBannerMessage;

  /// No description provided for @errorInvalidOtp.
  ///
  /// In en, this message translates to:
  /// **'Invalid OTP. Please try again.'**
  String get errorInvalidOtp;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get or;

  /// No description provided for @signWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign with Google'**
  String get signWithGoogle;

  /// No description provided for @wrongCodeTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Wrong Code, please try again'**
  String get wrongCodeTryAgain;

  /// No description provided for @failedToGetIdToken.
  ///
  /// In en, this message translates to:
  /// **'Failed to get ID token'**
  String get failedToGetIdToken;

  /// No description provided for @phoneNumberNotSet.
  ///
  /// In en, this message translates to:
  /// **'Phone number not set'**
  String get phoneNumberNotSet;

  /// No description provided for @blockedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Blocked Accounts'**
  String get blockedAccounts;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @bioAbout.
  ///
  /// In en, this message translates to:
  /// **'Bio / About'**
  String get bioAbout;

  /// No description provided for @phoneNo.
  ///
  /// In en, this message translates to:
  /// **'Phone no.'**
  String get phoneNo;

  /// No description provided for @gigHistory.
  ///
  /// In en, this message translates to:
  /// **'Gig History'**
  String get gigHistory;

  /// No description provided for @quoteHistory.
  ///
  /// In en, this message translates to:
  /// **'Quote History'**
  String get quoteHistory;

  /// No description provided for @profilePosts.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get profilePosts;

  /// No description provided for @profileFollowers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get profileFollowers;

  /// No description provided for @profileRatings.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get profileRatings;

  /// No description provided for @profileGigs.
  ///
  /// In en, this message translates to:
  /// **'Gigs'**
  String get profileGigs;

  /// No description provided for @postUploadedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Post uploaded successfully!'**
  String get postUploadedSuccess;

  /// No description provided for @videoFeedComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Video Feed Coming Soon'**
  String get videoFeedComingSoon;

  /// No description provided for @connectBackendToLoadVideos.
  ///
  /// In en, this message translates to:
  /// **'Connect to backend to load videos'**
  String get connectBackendToLoadVideos;

  /// No description provided for @addAudio.
  ///
  /// In en, this message translates to:
  /// **'Add Voiceover'**
  String get addAudio;

  /// No description provided for @royaltyFreeMusic.
  ///
  /// In en, this message translates to:
  /// **'Royalty Free Music'**
  String get royaltyFreeMusic;

  /// No description provided for @browseBuiltInLibrary.
  ///
  /// In en, this message translates to:
  /// **'Browse our built-in library'**
  String get browseBuiltInLibrary;

  /// No description provided for @yourMusic.
  ///
  /// In en, this message translates to:
  /// **'Your Music'**
  String get yourMusic;

  /// No description provided for @pickFromDevice.
  ///
  /// In en, this message translates to:
  /// **'Pick from your device'**
  String get pickFromDevice;

  /// No description provided for @recordVoice.
  ///
  /// In en, this message translates to:
  /// **'Record Voice'**
  String get recordVoice;

  /// No description provided for @recordYourOwnNarration.
  ///
  /// In en, this message translates to:
  /// **'Record your own narration'**
  String get recordYourOwnNarration;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @segmentRemoved.
  ///
  /// In en, this message translates to:
  /// **'Segment removed'**
  String get segmentRemoved;

  /// No description provided for @segmentAdded.
  ///
  /// In en, this message translates to:
  /// **'Segment added!'**
  String get segmentAdded;

  /// No description provided for @audioRemoved.
  ///
  /// In en, this message translates to:
  /// **'Audio removed'**
  String get audioRemoved;

  /// No description provided for @exportError.
  ///
  /// In en, this message translates to:
  /// **'Export Error'**
  String get exportError;

  /// No description provided for @failedToRenderVideo.
  ///
  /// In en, this message translates to:
  /// **'Failed to render video'**
  String get failedToRenderVideo;

  /// No description provided for @processingVideo.
  ///
  /// In en, this message translates to:
  /// **'Processing Video...'**
  String get processingVideo;

  /// No description provided for @exporting.
  ///
  /// In en, this message translates to:
  /// **'Exporting...'**
  String get exporting;

  /// No description provided for @failedToDownloadMusic.
  ///
  /// In en, this message translates to:
  /// **'Failed to download music. Try again.'**
  String get failedToDownloadMusic;

  /// No description provided for @libraryMusicApplied.
  ///
  /// In en, this message translates to:
  /// **'Library Music Applied'**
  String get libraryMusicApplied;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @cameraAccess.
  ///
  /// In en, this message translates to:
  /// **'Camera Access'**
  String get cameraAccess;

  /// No description provided for @photoLibraryAccess.
  ///
  /// In en, this message translates to:
  /// **'Photo Library Access'**
  String get photoLibraryAccess;

  /// No description provided for @cameraAccessMessage.
  ///
  /// In en, this message translates to:
  /// **'ViHi uses your camera so you can take a profile photo when you choose. This helps others recognize you.'**
  String get cameraAccessMessage;

  /// No description provided for @photoLibraryAccessMessage.
  ///
  /// In en, this message translates to:
  /// **'ViHi uses your photo library so you can choose a profile photo when you choose. This helps others recognize you.'**
  String get photoLibraryAccessMessage;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @cameraDisabled.
  ///
  /// In en, this message translates to:
  /// **'Camera Disabled'**
  String get cameraDisabled;

  /// No description provided for @photosDisabled.
  ///
  /// In en, this message translates to:
  /// **'Photos Disabled'**
  String get photosDisabled;

  /// No description provided for @cameraDisabledMessage.
  ///
  /// In en, this message translates to:
  /// **'Camera access is disabled. Open Settings, allow Camera for ViHi, then return here to take photos.'**
  String get cameraDisabledMessage;

  /// No description provided for @photosDisabledMessage.
  ///
  /// In en, this message translates to:
  /// **'Photo library access is disabled. Open Settings, allow Photos for ViHi, then return here to select photos.'**
  String get photosDisabledMessage;

  /// No description provided for @deny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get deny;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @inbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get inbox;

  /// No description provided for @searchInbox.
  ///
  /// In en, this message translates to:
  /// **'Search inbox...'**
  String get searchInbox;

  /// No description provided for @inboxFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get inboxFilterAll;

  /// No description provided for @inboxFilterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get inboxFilterUnread;

  /// No description provided for @inboxFilterGigs.
  ///
  /// In en, this message translates to:
  /// **'Gigs'**
  String get inboxFilterGigs;

  /// No description provided for @inboxWorkflowQuoteAccepted.
  ///
  /// In en, this message translates to:
  /// **'Quote accepted'**
  String get inboxWorkflowQuoteAccepted;

  /// No description provided for @inboxWorkflowHired.
  ///
  /// In en, this message translates to:
  /// **'Hired'**
  String get inboxWorkflowHired;

  /// No description provided for @inboxWorkflowStartRequested.
  ///
  /// In en, this message translates to:
  /// **'Start requested'**
  String get inboxWorkflowStartRequested;

  /// No description provided for @inboxWorkflowInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get inboxWorkflowInProgress;

  /// No description provided for @inboxWorkflowCompletionRequested.
  ///
  /// In en, this message translates to:
  /// **'Completion requested'**
  String get inboxWorkflowCompletionRequested;

  /// No description provided for @inboxWorkflowReviewPending.
  ///
  /// In en, this message translates to:
  /// **'Review pending'**
  String get inboxWorkflowReviewPending;

  /// No description provided for @inboxWorkflowCancellationPending.
  ///
  /// In en, this message translates to:
  /// **'Cancellation pending'**
  String get inboxWorkflowCancellationPending;

  /// No description provided for @inboxWorkflowGigUpdate.
  ///
  /// In en, this message translates to:
  /// **'Gig update'**
  String get inboxWorkflowGigUpdate;

  /// No description provided for @inboxWorkflowActiveGigs.
  ///
  /// In en, this message translates to:
  /// **'{count} active gigs'**
  String inboxWorkflowActiveGigs(int count);

  /// No description provided for @typeAMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeAMessage;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @noChatsYet.
  ///
  /// In en, this message translates to:
  /// **'No chats yet'**
  String get noChatsYet;

  /// No description provided for @noChatsDescription.
  ///
  /// In en, this message translates to:
  /// **'When you connect with someone, your conversations will appear here.'**
  String get noChatsDescription;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @connectionRequest.
  ///
  /// In en, this message translates to:
  /// **'Connection Request'**
  String get connectionRequest;

  /// No description provided for @viewProfile.
  ///
  /// In en, this message translates to:
  /// **'View Profile'**
  String get viewProfile;

  /// No description provided for @hired.
  ///
  /// In en, this message translates to:
  /// **'Hired'**
  String get hired;

  /// No description provided for @confirmHiring.
  ///
  /// In en, this message translates to:
  /// **'Confirm Hiring'**
  String get confirmHiring;

  /// No description provided for @confirmHiringTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re about to hire'**
  String get confirmHiringTitle;

  /// No description provided for @addPost.
  ///
  /// In en, this message translates to:
  /// **'Add Post'**
  String get addPost;

  /// No description provided for @newPost.
  ///
  /// In en, this message translates to:
  /// **'New Post'**
  String get newPost;

  /// No description provided for @createGigPost.
  ///
  /// In en, this message translates to:
  /// **'Create Gig Post'**
  String get createGigPost;

  /// No description provided for @selectMedia.
  ///
  /// In en, this message translates to:
  /// **'Select Media'**
  String get selectMedia;

  /// No description provided for @nextStep.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextStep;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotifications;

  /// No description provided for @noNotificationsDescription.
  ///
  /// In en, this message translates to:
  /// **'When you get notifications, they\'ll show up here.'**
  String get noNotificationsDescription;

  /// No description provided for @ratingsAndReviews.
  ///
  /// In en, this message translates to:
  /// **'Ratings & Reviews'**
  String get ratingsAndReviews;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettings;

  /// No description provided for @notification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notification;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @locationSettings.
  ///
  /// In en, this message translates to:
  /// **'Location Settings'**
  String get locationSettings;

  /// No description provided for @clearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get clearCache;

  /// No description provided for @cacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get cacheCleared;

  /// No description provided for @reportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report Problem'**
  String get reportProblem;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @developerSettingsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developerSettingsSectionTitle;

  /// No description provided for @restartOnboardingFlow.
  ///
  /// In en, this message translates to:
  /// **'Restart onboarding flow'**
  String get restartOnboardingFlow;

  /// No description provided for @continueToChat.
  ///
  /// In en, this message translates to:
  /// **'Continue to chat'**
  String get continueToChat;

  /// No description provided for @youAreHired.
  ///
  /// In en, this message translates to:
  /// **'You\'re hired!'**
  String get youAreHired;

  /// No description provided for @hiredExclamation.
  ///
  /// In en, this message translates to:
  /// **'Hired!'**
  String get hiredExclamation;

  /// No description provided for @youHaveBeenHiredBy.
  ///
  /// In en, this message translates to:
  /// **'You have been hired by {name}!\nTime to get to work.'**
  String youHaveBeenHiredBy(String name);

  /// No description provided for @hiringOfConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Hiring of {name} is confirmed!\nHelp is on the way.'**
  String hiringOfConfirmed(String name);

  /// No description provided for @yesHire.
  ///
  /// In en, this message translates to:
  /// **'Yes, hire'**
  String get yesHire;

  /// No description provided for @confirmHiringQuestion.
  ///
  /// In en, this message translates to:
  /// **'Confirm Hiring?'**
  String get confirmHiringQuestion;

  /// No description provided for @areYouSureWantToHire.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to hire\n{name}?'**
  String areYouSureWantToHire(String name);

  /// No description provided for @notificationsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications Disabled'**
  String get notificationsDisabled;

  /// No description provided for @notificationsDisabledMessage.
  ///
  /// In en, this message translates to:
  /// **'Notifications are disabled. Open Settings, allow Notifications for ViHi, then return here to receive updates.'**
  String get notificationsDisabledMessage;

  /// No description provided for @notificationsDisabledInlineMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn them on for messages, quotes, and activity updates.'**
  String get notificationsDisabledInlineMessage;

  /// No description provided for @locationDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location Disabled'**
  String get locationDisabled;

  /// No description provided for @locationDisabledMessage.
  ///
  /// In en, this message translates to:
  /// **'Location access is disabled. Open Settings, allow Location for ViHi, then return here to use this feature.'**
  String get locationDisabledMessage;

  /// No description provided for @reportUser.
  ///
  /// In en, this message translates to:
  /// **'Report User'**
  String get reportUser;

  /// No description provided for @reportUserMessage.
  ///
  /// In en, this message translates to:
  /// **'Please select the reason for reporting this user.'**
  String get reportUserMessage;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @reportWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this account?'**
  String get reportWhyTitle;

  /// No description provided for @reportWhySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your report is anonymous and helps keep ViHi safe.'**
  String get reportWhySubtitle;

  /// No description provided for @reportWhyPostTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this post?'**
  String get reportWhyPostTitle;

  /// No description provided for @reportWhyPostSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your report is anonymous and helps keep ViHi safe.'**
  String get reportWhyPostSubtitle;

  /// No description provided for @reportReasonFake.
  ///
  /// In en, this message translates to:
  /// **'Fake or impersonating someone'**
  String get reportReasonFake;

  /// No description provided for @reportReasonScam.
  ///
  /// In en, this message translates to:
  /// **'Scam or fraudulent activity'**
  String get reportReasonScam;

  /// No description provided for @reportReasonMisleading.
  ///
  /// In en, this message translates to:
  /// **'Misleading service provider information'**
  String get reportReasonMisleading;

  /// No description provided for @reportReasonHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment or abusive behavior'**
  String get reportReasonHarassment;

  /// No description provided for @reportReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam account'**
  String get reportReasonSpam;

  /// No description provided for @reportReasonIllegal.
  ///
  /// In en, this message translates to:
  /// **'Offering illegal or unsafe services'**
  String get reportReasonIllegal;

  /// No description provided for @reportReasonSuspicious.
  ///
  /// In en, this message translates to:
  /// **'Suspicious activity'**
  String get reportReasonSuspicious;

  /// No description provided for @reportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportReasonOther;

  /// No description provided for @reportOtherPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Write your reason of report here.'**
  String get reportOtherPlaceholder;

  /// No description provided for @reportThanksTitle.
  ///
  /// In en, this message translates to:
  /// **'Report Submitted!'**
  String get reportThanksTitle;

  /// No description provided for @reportThanksMessage.
  ///
  /// In en, this message translates to:
  /// **'Thanks for letting us know. Our team will review this shortly. Your report is confidential.'**
  String get reportThanksMessage;

  /// No description provided for @reportThanksButton.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get reportThanksButton;

  /// No description provided for @reportAndBlock.
  ///
  /// In en, this message translates to:
  /// **'Report and Block'**
  String get reportAndBlock;

  /// No description provided for @blockUsername.
  ///
  /// In en, this message translates to:
  /// **'Block {username}'**
  String blockUsername(String username);

  /// No description provided for @blockUser.
  ///
  /// In en, this message translates to:
  /// **'Block User'**
  String get blockUser;

  /// No description provided for @blockUserMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to block this user? You will no longer receive messages from them.'**
  String get blockUserMessage;

  /// No description provided for @chatSafetyActionError.
  ///
  /// In en, this message translates to:
  /// **'Unable to complete this action right now.'**
  String get chatSafetyActionError;

  /// No description provided for @chatSafetyStatusError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t verify the block status for this conversation.'**
  String get chatSafetyStatusError;

  /// No description provided for @chatDeleteChat.
  ///
  /// In en, this message translates to:
  /// **'Delete chat'**
  String get chatDeleteChat;

  /// No description provided for @chatDeleteChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this chat?'**
  String get chatDeleteChatTitle;

  /// No description provided for @chatDeleteChatMessage.
  ///
  /// In en, this message translates to:
  /// **'This conversation will be removed from your inbox.'**
  String get chatDeleteChatMessage;

  /// No description provided for @chatDeleteChatSuccess.
  ///
  /// In en, this message translates to:
  /// **'Chat deleted'**
  String get chatDeleteChatSuccess;

  /// No description provided for @chatUnblockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unblock {username}?'**
  String chatUnblockTitle(String username);

  /// No description provided for @chatUnblockMessage.
  ///
  /// In en, this message translates to:
  /// **'They will be able to message you again.'**
  String get chatUnblockMessage;

  /// No description provided for @chatBlockedByPeerTitle.
  ///
  /// In en, this message translates to:
  /// **'You can\'t message this account'**
  String get chatBlockedByPeerTitle;

  /// No description provided for @chatBlockedByPeerMessage.
  ///
  /// In en, this message translates to:
  /// **'This account has restricted this conversation.'**
  String get chatBlockedByPeerMessage;

  /// No description provided for @chatBlockedByYouMessage.
  ///
  /// In en, this message translates to:
  /// **'You blocked this account. Unblock them to send messages again.'**
  String get chatBlockedByYouMessage;

  /// No description provided for @chatBlockedSendMessageError.
  ///
  /// In en, this message translates to:
  /// **'You can no longer send messages in this conversation.'**
  String get chatBlockedSendMessageError;

  /// No description provided for @chatBlockSuccess.
  ///
  /// In en, this message translates to:
  /// **'{username} blocked'**
  String chatBlockSuccess(String username);

  /// No description provided for @chatUnblockSuccess.
  ///
  /// In en, this message translates to:
  /// **'{username} unblocked'**
  String chatUnblockSuccess(String username);

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @shareProfile.
  ///
  /// In en, this message translates to:
  /// **'Share profile'**
  String get shareProfile;

  /// No description provided for @profileTabVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get profileTabVideos;

  /// No description provided for @profileTabGigsPosted.
  ///
  /// In en, this message translates to:
  /// **'Gigs Posted'**
  String get profileTabGigsPosted;

  /// No description provided for @profileTabGigsDone.
  ///
  /// In en, this message translates to:
  /// **'Gigs Done'**
  String get profileTabGigsDone;

  /// No description provided for @profileTabSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get profileTabSaved;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get genderOther;

  /// No description provided for @genderPreferNotToSay.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get genderPreferNotToSay;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dateOfBirth;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @nextUsernameChange.
  ///
  /// In en, this message translates to:
  /// **'Next change: {date}'**
  String nextUsernameChange(String date);

  /// No description provided for @tapAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Tap again to Exit'**
  String get tapAgainToExit;

  /// No description provided for @stopExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop export?'**
  String get stopExportTitle;

  /// No description provided for @backToEditorExportMessage.
  ///
  /// In en, this message translates to:
  /// **'If you go back to the editor, the current export will be stopped and you\'ll need to export again. Go back?'**
  String get backToEditorExportMessage;

  /// No description provided for @backExportGoBackMessage.
  ///
  /// In en, this message translates to:
  /// **'If you go back, export will be stopped and you\'ll need to export again. Continue?'**
  String get backExportGoBackMessage;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @mediaPickerRecents.
  ///
  /// In en, this message translates to:
  /// **'Recents'**
  String get mediaPickerRecents;

  /// No description provided for @mediaPickerPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get mediaPickerPhotos;

  /// No description provided for @mediaPickerVideos.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get mediaPickerVideos;

  /// No description provided for @mediaPickerAllAlbums.
  ///
  /// In en, this message translates to:
  /// **'All Albums'**
  String get mediaPickerAllAlbums;

  /// No description provided for @mediaPickerSelectAlbum.
  ///
  /// In en, this message translates to:
  /// **'Select album'**
  String get mediaPickerSelectAlbum;

  /// No description provided for @updateReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Update ready'**
  String get updateReadyTitle;

  /// No description provided for @updateReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'Restart now to apply the latest changes.'**
  String get updateReadyMessage;

  /// No description provided for @restartNow.
  ///
  /// In en, this message translates to:
  /// **'Restart Now'**
  String get restartNow;

  /// No description provided for @remindMeIn5Min.
  ///
  /// In en, this message translates to:
  /// **'Remind me in 5 min'**
  String get remindMeIn5Min;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableMessage.
  ///
  /// In en, this message translates to:
  /// **'A new version is available on the Play Store. Update now to get the latest features.'**
  String get updateAvailableMessage;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @appUpdate.
  ///
  /// In en, this message translates to:
  /// **'App update'**
  String get appUpdate;

  /// No description provided for @appStore.
  ///
  /// In en, this message translates to:
  /// **'App Store'**
  String get appStore;

  /// No description provided for @playStore.
  ///
  /// In en, this message translates to:
  /// **'Play Store'**
  String get playStore;

  /// No description provided for @shorebird.
  ///
  /// In en, this message translates to:
  /// **'Shorebird'**
  String get shorebird;

  /// No description provided for @appUpdateInstalledVersion.
  ///
  /// In en, this message translates to:
  /// **'Current version'**
  String get appUpdateInstalledVersion;

  /// No description provided for @appUpdateCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get appUpdateCheckAgain;

  /// No description provided for @appUpdateCheckAgainCountdown.
  ///
  /// In en, this message translates to:
  /// **'Check again in {seconds}s'**
  String appUpdateCheckAgainCountdown(int seconds);

  /// No description provided for @appUpdateStatusNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet'**
  String get appUpdateStatusNotChecked;

  /// No description provided for @appUpdateStatusUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get appUpdateStatusUnsupported;

  /// No description provided for @appUpdateStatusChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates...'**
  String get appUpdateStatusChecking;

  /// No description provided for @appUpdateStatusUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get appUpdateStatusUpToDate;

  /// No description provided for @appUpdateStatusAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get appUpdateStatusAvailable;

  /// No description provided for @appUpdateStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'Update in progress'**
  String get appUpdateStatusInProgress;

  /// No description provided for @appUpdateStatusDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Ready to finish'**
  String get appUpdateStatusDownloaded;

  /// No description provided for @appUpdateStatusOpenStore.
  ///
  /// In en, this message translates to:
  /// **'Open in Play Store'**
  String get appUpdateStatusOpenStore;

  /// No description provided for @appUpdateStatusError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check right now'**
  String get appUpdateStatusError;

  /// No description provided for @appUpdateDownloadUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get appUpdateDownloadUpdate;

  /// No description provided for @appUpdateRestartToInstall.
  ///
  /// In en, this message translates to:
  /// **'Restart to finish'**
  String get appUpdateRestartToInstall;

  /// No description provided for @appUpdateOpenPlayStore.
  ///
  /// In en, this message translates to:
  /// **'Open Play Store'**
  String get appUpdateOpenPlayStore;

  /// No description provided for @appUpdateDownloadPatch.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get appUpdateDownloadPatch;

  /// No description provided for @appUpdateInstallNow.
  ///
  /// In en, this message translates to:
  /// **'Install now'**
  String get appUpdateInstallNow;

  /// No description provided for @appUpdateRequiredFromPlayStore.
  ///
  /// In en, this message translates to:
  /// **'Required from Play Store'**
  String get appUpdateRequiredFromPlayStore;

  /// No description provided for @appUpdatePatchForCurrentVersion.
  ///
  /// In en, this message translates to:
  /// **'Patch for current version'**
  String get appUpdatePatchForCurrentVersion;

  /// No description provided for @appUpdateShorebirdOutdated.
  ///
  /// In en, this message translates to:
  /// **'Patch available'**
  String get appUpdateShorebirdOutdated;

  /// No description provided for @appUpdateShorebirdRestartRequired.
  ///
  /// In en, this message translates to:
  /// **'Restart required'**
  String get appUpdateShorebirdRestartRequired;

  /// No description provided for @appUpdateShorebirdUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable in this build'**
  String get appUpdateShorebirdUnavailable;

  /// No description provided for @appUpdateShorebirdBlockedByPlayStore.
  ///
  /// In en, this message translates to:
  /// **'Play Store update takes priority'**
  String get appUpdateShorebirdBlockedByPlayStore;

  /// No description provided for @appUpdateIosTitle.
  ///
  /// In en, this message translates to:
  /// **'Updates come through the App Store'**
  String get appUpdateIosTitle;

  /// No description provided for @appUpdateIosPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Install new versions from the App Store on iPhone. If an already-downloaded update needs a restart, you can finish it here.'**
  String get appUpdateIosPlaceholder;

  /// No description provided for @appUpdateCheckingMessage.
  ///
  /// In en, this message translates to:
  /// **'We\'re checking whether a newer version is available for your app.'**
  String get appUpdateCheckingMessage;

  /// No description provided for @appUpdateUpToDateMessage.
  ///
  /// In en, this message translates to:
  /// **'You already have the latest available version of the app.'**
  String get appUpdateUpToDateMessage;

  /// No description provided for @appUpdateAvailableMessageSimple.
  ///
  /// In en, this message translates to:
  /// **'A newer version of the app is ready. Update now to keep everything current.'**
  String get appUpdateAvailableMessageSimple;

  /// No description provided for @appUpdateStoreRequiredCardMessage.
  ///
  /// In en, this message translates to:
  /// **'A newer required version is available in the Play Store. Install it now so store releases always stay ahead of patches.'**
  String get appUpdateStoreRequiredCardMessage;

  /// No description provided for @appUpdateStoreInProgressCardMessage.
  ///
  /// In en, this message translates to:
  /// **'The required Play Store update is already in progress. Keep the app open until it finishes.'**
  String get appUpdateStoreInProgressCardMessage;

  /// No description provided for @appUpdateStoreInstallReadyCardMessage.
  ///
  /// In en, this message translates to:
  /// **'The required Play Store update is ready to finish installing.'**
  String get appUpdateStoreInstallReadyCardMessage;

  /// No description provided for @appUpdateInProgressMessage.
  ///
  /// In en, this message translates to:
  /// **'Your update is being prepared. Keep the app open until it finishes.'**
  String get appUpdateInProgressMessage;

  /// No description provided for @appUpdateReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'The update has been downloaded. Restart the app to finish installing it.'**
  String get appUpdateReadyMessage;

  /// No description provided for @appUpdatePatchAvailableMessage.
  ///
  /// In en, this message translates to:
  /// **'A patch is available for the version already installed on this device.'**
  String get appUpdatePatchAvailableMessage;

  /// No description provided for @appUpdatePatchReadyAutoRestartMessage.
  ///
  /// In en, this message translates to:
  /// **'The patch is ready. Restart now and the app will relaunch automatically.'**
  String get appUpdatePatchReadyAutoRestartMessage;

  /// No description provided for @appUpdateCloseAppToApply.
  ///
  /// In en, this message translates to:
  /// **'Close app to apply'**
  String get appUpdateCloseAppToApply;

  /// No description provided for @appUpdateReopenManuallyMessage.
  ///
  /// In en, this message translates to:
  /// **'Update downloaded. Close and reopen the app to apply it.'**
  String get appUpdateReopenManuallyMessage;

  /// No description provided for @appUpdateOpenStoreMessage.
  ///
  /// In en, this message translates to:
  /// **'Get the latest version from the Play Store.'**
  String get appUpdateOpenStoreMessage;

  /// No description provided for @appUpdateStoreRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Required from Play Store'**
  String get appUpdateStoreRequiredTitle;

  /// No description provided for @appUpdateStoreRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'A newer store version is required before this app can keep receiving the right updates. Update from Google Play to continue.'**
  String get appUpdateStoreRequiredMessage;

  /// No description provided for @appUpdateStoreInstallRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish required Play Store update'**
  String get appUpdateStoreInstallRequiredTitle;

  /// No description provided for @appUpdateStoreInstallRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'The required Play Store update is ready to install. Finish installing it now so this device stays on the latest supported version.'**
  String get appUpdateStoreInstallRequiredMessage;

  /// No description provided for @appUpdateUnsupportedBuildTitle.
  ///
  /// In en, this message translates to:
  /// **'Updates aren\'t available in this build'**
  String get appUpdateUnsupportedBuildTitle;

  /// No description provided for @appUpdateUnsupportedBuildMessage.
  ///
  /// In en, this message translates to:
  /// **'Install the Play Store version of the app on this device to receive updates here.'**
  String get appUpdateUnsupportedBuildMessage;

  /// No description provided for @appUpdateErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t complete the update check right now. Please try again in a moment.'**
  String get appUpdateErrorMessage;

  /// No description provided for @appUpdateCurrentPatch.
  ///
  /// In en, this message translates to:
  /// **'Current patch: {number}'**
  String appUpdateCurrentPatch(int number);

  /// No description provided for @appUpdateNextPatch.
  ///
  /// In en, this message translates to:
  /// **'Downloaded patch: {number}'**
  String appUpdateNextPatch(int number);

  /// No description provided for @appUpdateAvailableVersionCode.
  ///
  /// In en, this message translates to:
  /// **'Available version code: {code}'**
  String appUpdateAvailableVersionCode(int code);

  /// No description provided for @appUpdateStalenessDays.
  ///
  /// In en, this message translates to:
  /// **'Available for {days} day(s)'**
  String appUpdateStalenessDays(int days);

  /// No description provided for @shareWith.
  ///
  /// In en, this message translates to:
  /// **'Share with'**
  String get shareWith;

  /// No description provided for @whatsapp.
  ///
  /// In en, this message translates to:
  /// **'Whatsapp'**
  String get whatsapp;

  /// No description provided for @whatsappStatus.
  ///
  /// In en, this message translates to:
  /// **'Whatsapp Status'**
  String get whatsappStatus;

  /// No description provided for @snapchat.
  ///
  /// In en, this message translates to:
  /// **'Snapchat'**
  String get snapchat;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy Link'**
  String get copyLink;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @writeAMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message…'**
  String get writeAMessageHint;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied to clipboard'**
  String get linkCopied;

  /// No description provided for @gigRibbonView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get gigRibbonView;

  /// No description provided for @gigDetailsUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get gigDetailsUrgent;

  /// No description provided for @gigDetailsGigCompleted.
  ///
  /// In en, this message translates to:
  /// **'Gig completed'**
  String get gigDetailsGigCompleted;

  /// No description provided for @gigDetailsCancelGig.
  ///
  /// In en, this message translates to:
  /// **'Cancel gig'**
  String get gigDetailsCancelGig;

  /// No description provided for @gigDetailsReject.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get gigDetailsReject;

  /// No description provided for @gigDetailsHire.
  ///
  /// In en, this message translates to:
  /// **'Hire'**
  String get gigDetailsHire;

  /// No description provided for @gigHistoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get gigHistoryAll;

  /// No description provided for @gigHistoryThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get gigHistoryThisMonth;

  /// No description provided for @gigHistoryCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get gigHistoryCompleted;

  /// No description provided for @gigHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No gigs yet.'**
  String get gigHistoryEmpty;

  /// No description provided for @quoteHistoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get quoteHistoryAll;

  /// No description provided for @quoteHistoryHired.
  ///
  /// In en, this message translates to:
  /// **'Hired'**
  String get quoteHistoryHired;

  /// No description provided for @quoteHistoryPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get quoteHistoryPending;

  /// No description provided for @quoteHistoryRejected.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get quoteHistoryRejected;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsPauseAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Pause all'**
  String get notificationsPauseAllTitle;

  /// No description provided for @notificationsPauseAllSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Temporarily pause all notifications'**
  String get notificationsPauseAllSubtitle;

  /// No description provided for @notificationsPushOnlyInfo.
  ///
  /// In en, this message translates to:
  /// **'These settings affect push notifications only. In-app alerts and chat banners will still appear.'**
  String get notificationsPushOnlyInfo;

  /// No description provided for @notificationsSystemAlerts.
  ///
  /// In en, this message translates to:
  /// **'System Alerts'**
  String get notificationsSystemAlerts;

  /// No description provided for @notificationsSocialSection.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get notificationsSocialSection;

  /// No description provided for @notificationsNewGigPostings.
  ///
  /// In en, this message translates to:
  /// **'New gigs'**
  String get notificationsNewGigPostings;

  /// No description provided for @notificationsQuoteStatusUpdates.
  ///
  /// In en, this message translates to:
  /// **'Quote Status Updates'**
  String get notificationsQuoteStatusUpdates;

  /// No description provided for @notificationsLikes.
  ///
  /// In en, this message translates to:
  /// **'Likes'**
  String get notificationsLikes;

  /// No description provided for @notificationsFollows.
  ///
  /// In en, this message translates to:
  /// **'Follows'**
  String get notificationsFollows;

  /// No description provided for @notificationsMessagesSection.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get notificationsMessagesSection;

  /// No description provided for @notificationsDirectMessages.
  ///
  /// In en, this message translates to:
  /// **'Direct Messages'**
  String get notificationsDirectMessages;

  /// No description provided for @notificationsComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get notificationsComments;

  /// No description provided for @notificationsMentions.
  ///
  /// In en, this message translates to:
  /// **'Mentions'**
  String get notificationsMentions;

  /// No description provided for @notificationsReplies.
  ///
  /// In en, this message translates to:
  /// **'Replies'**
  String get notificationsReplies;

  /// No description provided for @notificationsVideoSection.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get notificationsVideoSection;

  /// No description provided for @notificationsVideoUpdates.
  ///
  /// In en, this message translates to:
  /// **'Video Updates'**
  String get notificationsVideoUpdates;

  /// No description provided for @notificationsPromotionSection.
  ///
  /// In en, this message translates to:
  /// **'Promotion'**
  String get notificationsPromotionSection;

  /// No description provided for @notificationsPersonalizedOffers.
  ///
  /// In en, this message translates to:
  /// **'Personalized offers'**
  String get notificationsPersonalizedOffers;

  /// No description provided for @notificationsNewsletter.
  ///
  /// In en, this message translates to:
  /// **'Newsletter'**
  String get notificationsNewsletter;

  /// No description provided for @contactSupportIntro.
  ///
  /// In en, this message translates to:
  /// **'Contact us or report the issue below. Our team will reach out to you as soon as it would be possible.'**
  String get contactSupportIntro;

  /// No description provided for @contactSupportSectionCustomerSupport.
  ///
  /// In en, this message translates to:
  /// **'Customer Support'**
  String get contactSupportSectionCustomerSupport;

  /// No description provided for @contactSupportEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get contactSupportEmailLabel;

  /// No description provided for @contactSupportEmailValue.
  ///
  /// In en, this message translates to:
  /// **'hello@neosenth.com'**
  String get contactSupportEmailValue;

  /// No description provided for @contactSupportReportProblemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Submit an issue or a technical complaint here'**
  String get contactSupportReportProblemSubtitle;

  /// No description provided for @helpSupportSectionContactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get helpSupportSectionContactUs;

  /// No description provided for @helpSupportSectionFaq.
  ///
  /// In en, this message translates to:
  /// **'Frequently Asked Questions'**
  String get helpSupportSectionFaq;

  /// No description provided for @helpSupportContactSupportButton.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get helpSupportContactSupportButton;

  /// No description provided for @helpSupportFaqQ1.
  ///
  /// In en, this message translates to:
  /// **'How to post a gig?'**
  String get helpSupportFaqQ1;

  /// No description provided for @helpSupportFaqA1.
  ///
  /// In en, this message translates to:
  /// **'Go to the Feed tab and tap the + button, or open the Gigs section and tap \"Post a gig\". Fill in the details and publish.'**
  String get helpSupportFaqA1;

  /// No description provided for @helpSupportFaqQ2.
  ///
  /// In en, this message translates to:
  /// **'What payment methods are supported?'**
  String get helpSupportFaqQ2;

  /// No description provided for @helpSupportFaqA2.
  ///
  /// In en, this message translates to:
  /// **'We support card payments, UPI, and wallet. You can add or change payment methods in Settings.'**
  String get helpSupportFaqA2;

  /// No description provided for @helpSupportFaqQ3.
  ///
  /// In en, this message translates to:
  /// **'How do I verify my account?'**
  String get helpSupportFaqQ3;

  /// No description provided for @helpSupportFaqA3.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile and add a phone number. We may send a verification code or link to verify your identity.'**
  String get helpSupportFaqA3;

  /// No description provided for @helpSupportFaqQ4.
  ///
  /// In en, this message translates to:
  /// **'Can I cancel a hired service?'**
  String get helpSupportFaqQ4;

  /// No description provided for @helpSupportFaqA4.
  ///
  /// In en, this message translates to:
  /// **'Yes. Open the gig or quote details and use \"Cancel\" before work starts. Refunds follow our cancellation policy.'**
  String get helpSupportFaqA4;

  /// No description provided for @reportProblemIssueTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Issue Title'**
  String get reportProblemIssueTitleLabel;

  /// No description provided for @reportProblemIssueTitleHint.
  ///
  /// In en, this message translates to:
  /// **'eg. Unable to upload gig video'**
  String get reportProblemIssueTitleHint;

  /// No description provided for @reportProblemDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get reportProblemDescriptionLabel;

  /// No description provided for @reportProblemDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your problem here'**
  String get reportProblemDescriptionHint;

  /// No description provided for @reportProblemSupportingText.
  ///
  /// In en, this message translates to:
  /// **'Supporting text'**
  String get reportProblemSupportingText;

  /// No description provided for @reportProblemUploadProofLabel.
  ///
  /// In en, this message translates to:
  /// **'Upload Proof'**
  String get reportProblemUploadProofLabel;

  /// No description provided for @reportProblemUploadButtonTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Images or Videos'**
  String get reportProblemUploadButtonTitle;

  /// No description provided for @reportProblemUploadMoreButtonTitle.
  ///
  /// In en, this message translates to:
  /// **'Add more images or videos'**
  String get reportProblemUploadMoreButtonTitle;

  /// No description provided for @reportProblemAttachmentsSelected.
  ///
  /// In en, this message translates to:
  /// **'{current}/{max} selected'**
  String reportProblemAttachmentsSelected(int current, int max);

  /// No description provided for @reportProblemVideoAttachment.
  ///
  /// In en, this message translates to:
  /// **'Video attachment'**
  String get reportProblemVideoAttachment;

  /// No description provided for @reportProblemImageAttachment.
  ///
  /// In en, this message translates to:
  /// **'Image attachment'**
  String get reportProblemImageAttachment;

  /// No description provided for @reportProblemUploadButtonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upto 3 files (Max 100MB each)'**
  String get reportProblemUploadButtonSubtitle;

  /// No description provided for @reportProblemSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get reportProblemSubmitButton;

  /// No description provided for @customerReviews.
  ///
  /// In en, this message translates to:
  /// **'Customer reviews'**
  String get customerReviews;

  /// No description provided for @gigDetailsAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get gigDetailsAccept;

  /// No description provided for @gigQuoteUnavailable.
  ///
  /// In en, this message translates to:
  /// **'QUOTE (Unavailable)'**
  String get gigQuoteUnavailable;

  /// No description provided for @gigViewQuote.
  ///
  /// In en, this message translates to:
  /// **'VIEW QUOTE'**
  String get gigViewQuote;

  /// No description provided for @gigQuoteAction.
  ///
  /// In en, this message translates to:
  /// **'QUOTE'**
  String get gigQuoteAction;

  /// No description provided for @selectedDate.
  ///
  /// In en, this message translates to:
  /// **'Selected Date'**
  String get selectedDate;

  /// No description provided for @myQuotesTitle.
  ///
  /// In en, this message translates to:
  /// **'My Quotes'**
  String get myQuotesTitle;

  /// No description provided for @quotesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get quotesFilterAll;

  /// No description provided for @quotesFilterHired.
  ///
  /// In en, this message translates to:
  /// **'Hired'**
  String get quotesFilterHired;

  /// No description provided for @quotesFilterPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get quotesFilterPending;

  /// No description provided for @quotesFilterRejected.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get quotesFilterRejected;

  /// No description provided for @quotesNoQuotes.
  ///
  /// In en, this message translates to:
  /// **'No quotes yet.'**
  String get quotesNoQuotes;

  /// No description provided for @quotesCancelConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this Quote?'**
  String get quotesCancelConfirmTitle;

  /// No description provided for @quotesCancelConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this quote? This action cannot be undone.'**
  String get quotesCancelConfirmMessage;

  /// No description provided for @quotesKeepQuote.
  ///
  /// In en, this message translates to:
  /// **'Keep Quote'**
  String get quotesKeepQuote;

  /// No description provided for @quotesConfirmCancel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Cancel'**
  String get quotesConfirmCancel;

  /// No description provided for @quotesCancelSuccess.
  ///
  /// In en, this message translates to:
  /// **'Quote cancelled successfully'**
  String get quotesCancelSuccess;

  /// No description provided for @quotesCancelError.
  ///
  /// In en, this message translates to:
  /// **'Failed to cancel quote'**
  String get quotesCancelError;

  /// No description provided for @quotesViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get quotesViewDetails;

  /// No description provided for @quotesCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling...'**
  String get quotesCancelling;

  /// No description provided for @quotesCancelQuote.
  ///
  /// In en, this message translates to:
  /// **'Cancel Quote'**
  String get quotesCancelQuote;

  /// No description provided for @quotesStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get quotesStatusPending;

  /// No description provided for @quotesStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get quotesStatusAccepted;

  /// No description provided for @quotesStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get quotesStatusRejected;

  /// No description provided for @quotesStatusWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get quotesStatusWithdrawn;

  /// No description provided for @quotesStatusHired.
  ///
  /// In en, this message translates to:
  /// **'Hired'**
  String get quotesStatusHired;

  /// No description provided for @quotesStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get quotesStatusUnknown;

  /// No description provided for @quoteDetailsYourAmount.
  ///
  /// In en, this message translates to:
  /// **'Your quote amount'**
  String get quoteDetailsYourAmount;

  /// No description provided for @quoteDetailsGigDescription.
  ///
  /// In en, this message translates to:
  /// **'Gig description'**
  String get quoteDetailsGigDescription;

  /// No description provided for @quoteDetailsSubmittedAt.
  ///
  /// In en, this message translates to:
  /// **'Submitted {time}'**
  String quoteDetailsSubmittedAt(String time);

  /// No description provided for @quoteDetailsRejectedMessage.
  ///
  /// In en, this message translates to:
  /// **'This quote was declined. Explore other gigs and keep applying.'**
  String get quoteDetailsRejectedMessage;

  /// No description provided for @quoteDetailsChatWithClient.
  ///
  /// In en, this message translates to:
  /// **'Chat with client'**
  String get quoteDetailsChatWithClient;

  /// No description provided for @gigDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Gig'**
  String get gigDetailTitle;

  /// No description provided for @quotesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Quotes'**
  String get quotesSectionTitle;

  /// No description provided for @couldNotLoadQuotes.
  ///
  /// In en, this message translates to:
  /// **'Could not load quotes'**
  String get couldNotLoadQuotes;

  /// No description provided for @quoteAcceptedMessage.
  ///
  /// In en, this message translates to:
  /// **'Quote shortlisted. Chat to confirm details.'**
  String get quoteAcceptedMessage;

  /// No description provided for @quoteRejectedMessage.
  ///
  /// In en, this message translates to:
  /// **'Quote declined'**
  String get quoteRejectedMessage;

  /// No description provided for @failedToAcceptQuote.
  ///
  /// In en, this message translates to:
  /// **'Failed to accept quote'**
  String get failedToAcceptQuote;

  /// No description provided for @failedToRejectQuote.
  ///
  /// In en, this message translates to:
  /// **'Could not decline quote'**
  String get failedToRejectQuote;

  /// No description provided for @hiredSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Hired! You can chat in the conversation.'**
  String get hiredSuccessMessage;

  /// No description provided for @failedToHire.
  ///
  /// In en, this message translates to:
  /// **'Failed to hire'**
  String get failedToHire;

  /// No description provided for @quoterLabel.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get quoterLabel;

  /// No description provided for @chatAction.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatAction;

  /// No description provided for @gigNotFound.
  ///
  /// In en, this message translates to:
  /// **'Gig not found'**
  String get gigNotFound;

  /// No description provided for @gigQuoteCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 quote} other{{count} quotes}}'**
  String gigQuoteCount(int count);

  /// No description provided for @gigPostedByYou.
  ///
  /// In en, this message translates to:
  /// **'You posted this gig. View quotes from the gig detail.'**
  String get gigPostedByYou;

  /// No description provided for @gigQuotedingClosed.
  ///
  /// In en, this message translates to:
  /// **'Quoting is closed for this gig.'**
  String get gigQuotedingClosed;

  /// No description provided for @quoteAlreadyPlacedNotice.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already placed a quote on this gig.'**
  String get quoteAlreadyPlacedNotice;

  /// No description provided for @quotesLeftToday.
  ///
  /// In en, this message translates to:
  /// **'Quotes left today: {count}'**
  String quotesLeftToday(int count);

  /// No description provided for @noQuotesLeftToday.
  ///
  /// In en, this message translates to:
  /// **'You have no quotes left today. Try again tomorrow.'**
  String get noQuotesLeftToday;

  /// No description provided for @quoteAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount (INR)'**
  String get quoteAmountLabel;

  /// No description provided for @quotePitchLabel.
  ///
  /// In en, this message translates to:
  /// **'Pitch (optional)'**
  String get quotePitchLabel;

  /// No description provided for @submitQuoteAction.
  ///
  /// In en, this message translates to:
  /// **'Submit quote'**
  String get submitQuoteAction;

  /// No description provided for @enterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get enterValidAmount;

  /// No description provided for @pitchTooLong.
  ///
  /// In en, this message translates to:
  /// **'Pitch is too long'**
  String get pitchTooLong;

  /// No description provided for @quoteQueuedOffline.
  ///
  /// In en, this message translates to:
  /// **'Quote will be placed when online'**
  String get quoteQueuedOffline;

  /// No description provided for @quotePlacedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Quote placed successfully'**
  String get quotePlacedSuccess;

  /// No description provided for @quoteSourceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Source video is unavailable. This gig can no longer accept quotes.'**
  String get quoteSourceUnavailable;

  /// No description provided for @quotePlaceError.
  ///
  /// In en, this message translates to:
  /// **'Failed to place quote'**
  String get quotePlaceError;

  /// No description provided for @quotesQuotaUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Quota unavailable'**
  String get quotesQuotaUnavailable;

  /// No description provided for @quotesTimeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get quotesTimeJustNow;

  /// No description provided for @quotesTimeMinsAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes} mins ago'**
  String quotesTimeMinsAgo(int minutes);

  /// No description provided for @quotesTimeHrsAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours} hrs ago'**
  String quotesTimeHrsAgo(int hours);

  /// No description provided for @quotesTimeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days} days ago'**
  String quotesTimeDaysAgo(int days);

  /// No description provided for @quotesLeft.
  ///
  /// In en, this message translates to:
  /// **'{left}/{total} Left'**
  String quotesLeft(int left, int total);

  /// No description provided for @gigLabel.
  ///
  /// In en, this message translates to:
  /// **'Gig'**
  String get gigLabel;

  /// No description provided for @quoteCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 quote} other{{count} quotes}}'**
  String quoteCountLabel(int count);

  /// No description provided for @remoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get remoteLabel;

  /// No description provided for @distanceAwayLabel.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String distanceAwayLabel(int km);

  /// No description provided for @moreLabel.
  ///
  /// In en, this message translates to:
  /// **'more'**
  String get moreLabel;

  /// No description provided for @lessLabel.
  ///
  /// In en, this message translates to:
  /// **'less'**
  String get lessLabel;

  /// No description provided for @editPostLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit Post'**
  String get editPostLabel;

  /// No description provided for @deletePostLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deletePostLabel;

  /// No description provided for @deleteVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Video'**
  String get deleteVideoTitle;

  /// No description provided for @deleteVideoConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this video? This action cannot be undone.'**
  String get deleteVideoConfirmation;

  /// No description provided for @notInterestedInPost.
  ///
  /// In en, this message translates to:
  /// **'Not Interested in this post'**
  String get notInterestedInPost;

  /// No description provided for @reportLabel.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportLabel;

  /// No description provided for @interestedInPost.
  ///
  /// In en, this message translates to:
  /// **'Interested in this post'**
  String get interestedInPost;

  /// No description provided for @notInterestedInVideo.
  ///
  /// In en, this message translates to:
  /// **'I\'m not interested in this video'**
  String get notInterestedInVideo;

  /// No description provided for @notInterestedInCreator.
  ///
  /// In en, this message translates to:
  /// **'I\'m not interested in @{username}'**
  String notInterestedInCreator(String username);

  /// No description provided for @alreadySeenVideo.
  ///
  /// In en, this message translates to:
  /// **'I\'ve already seen this video'**
  String get alreadySeenVideo;

  /// No description provided for @otherLabel.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherLabel;

  /// No description provided for @notInterestedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not Interested'**
  String get notInterestedTitle;

  /// No description provided for @reportReasonHateSpeech.
  ///
  /// In en, this message translates to:
  /// **'Hate Speech'**
  String get reportReasonHateSpeech;

  /// No description provided for @reportReasonViolence.
  ///
  /// In en, this message translates to:
  /// **'Violence'**
  String get reportReasonViolence;

  /// No description provided for @reportReasonNudity.
  ///
  /// In en, this message translates to:
  /// **'Nudity'**
  String get reportReasonNudity;

  /// No description provided for @reportReasonMisinformation.
  ///
  /// In en, this message translates to:
  /// **'Misinformation'**
  String get reportReasonMisinformation;

  /// No description provided for @reportReasonCopyright.
  ///
  /// In en, this message translates to:
  /// **'Copyright'**
  String get reportReasonCopyright;

  /// No description provided for @reportReasonSelfHarm.
  ///
  /// In en, this message translates to:
  /// **'Self-Harm'**
  String get reportReasonSelfHarm;

  /// No description provided for @reportVideoReasonFake.
  ///
  /// In en, this message translates to:
  /// **'Fake or misleading'**
  String get reportVideoReasonFake;

  /// No description provided for @reportVideoReasonScam.
  ///
  /// In en, this message translates to:
  /// **'Scam or fraud attempt'**
  String get reportVideoReasonScam;

  /// No description provided for @reportVideoReasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate or offensive content'**
  String get reportVideoReasonInappropriate;

  /// No description provided for @reportVideoReasonDangerous.
  ///
  /// In en, this message translates to:
  /// **'Dangerous or illegal activity'**
  String get reportVideoReasonDangerous;

  /// No description provided for @reportVideoReasonHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment or abusive language'**
  String get reportVideoReasonHarassment;

  /// No description provided for @reportVideoReasonNudity.
  ///
  /// In en, this message translates to:
  /// **'Nudity or sexual activity'**
  String get reportVideoReasonNudity;

  /// No description provided for @reportVideoReasonPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy violation'**
  String get reportVideoReasonPrivacy;

  /// No description provided for @originalSoundLabel.
  ///
  /// In en, this message translates to:
  /// **'Original Sound'**
  String get originalSoundLabel;

  /// No description provided for @creatorLabel.
  ///
  /// In en, this message translates to:
  /// **'creator'**
  String get creatorLabel;

  /// No description provided for @userLabel.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get userLabel;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchHint;

  /// No description provided for @copyLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLinkLabel;

  /// No description provided for @whatsappLabel.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsappLabel;

  /// No description provided for @smsLabel.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get smsLabel;

  /// No description provided for @facebookLabel.
  ///
  /// In en, this message translates to:
  /// **'Facebook'**
  String get facebookLabel;

  /// No description provided for @threadsLabel.
  ///
  /// In en, this message translates to:
  /// **'Threads'**
  String get threadsLabel;

  /// No description provided for @moreShareLabel.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreShareLabel;

  /// No description provided for @linkCopiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Link copied to clipboard'**
  String get linkCopiedMessage;

  /// No description provided for @commentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get commentsTitle;

  /// No description provided for @noCommentsMessage.
  ///
  /// In en, this message translates to:
  /// **'No comments yet.'**
  String get noCommentsMessage;

  /// No description provided for @writeCommentHint.
  ///
  /// In en, this message translates to:
  /// **'What do you think of this?'**
  String get writeCommentHint;

  /// No description provided for @replyAction.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get replyAction;

  /// No description provided for @viewReplies.
  ///
  /// In en, this message translates to:
  /// **'View {count, plural, =1{1 reply} other{{count} replies}}'**
  String viewReplies(int count);

  /// No description provided for @hideReplies.
  ///
  /// In en, this message translates to:
  /// **'Hide replies'**
  String get hideReplies;

  /// No description provided for @editCommentAction.
  ///
  /// In en, this message translates to:
  /// **'Edit comment'**
  String get editCommentAction;

  /// No description provided for @deleteCommentAction.
  ///
  /// In en, this message translates to:
  /// **'Delete comment'**
  String get deleteCommentAction;

  /// No description provided for @deleteCommentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete comment?'**
  String get deleteCommentTitle;

  /// No description provided for @deleteCommentConfirmation.
  ///
  /// In en, this message translates to:
  /// **'This comment will be removed.'**
  String get deleteCommentConfirmation;

  /// No description provided for @reportCommentTitle.
  ///
  /// In en, this message translates to:
  /// **'Report Comment'**
  String get reportCommentTitle;

  /// No description provided for @commentReportedMessage.
  ///
  /// In en, this message translates to:
  /// **'Comment reported. Thank you for keeping the community safe.'**
  String get commentReportedMessage;

  /// No description provided for @alreadyReportedComment.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already reported this comment.'**
  String get alreadyReportedComment;

  /// No description provided for @commentTooLongError.
  ///
  /// In en, this message translates to:
  /// **'Comment must be {max} characters or fewer'**
  String commentTooLongError(int max);

  /// No description provided for @replyingToLabel.
  ///
  /// In en, this message translates to:
  /// **'Replying to @{username}'**
  String replyingToLabel(String username);

  /// No description provided for @editingCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Editing comment'**
  String get editingCommentLabel;

  /// No description provided for @alertsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get alertsFilterAll;

  /// No description provided for @alertsFilterQuotes.
  ///
  /// In en, this message translates to:
  /// **'Quotes'**
  String get alertsFilterQuotes;

  /// No description provided for @alertsFilterLikes.
  ///
  /// In en, this message translates to:
  /// **'Likes'**
  String get alertsFilterLikes;

  /// No description provided for @alertsFilterComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get alertsFilterComments;

  /// No description provided for @alertsFilterFollowers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get alertsFilterFollowers;

  /// No description provided for @alertTitleNewLike.
  ///
  /// In en, this message translates to:
  /// **'New Like'**
  String get alertTitleNewLike;

  /// No description provided for @alertTitleNewComment.
  ///
  /// In en, this message translates to:
  /// **'New Comment'**
  String get alertTitleNewComment;

  /// No description provided for @alertTitleMention.
  ///
  /// In en, this message translates to:
  /// **'Mention'**
  String get alertTitleMention;

  /// No description provided for @alertTitleReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get alertTitleReply;

  /// No description provided for @alertTitleNewFollower.
  ///
  /// In en, this message translates to:
  /// **'New Follower'**
  String get alertTitleNewFollower;

  /// No description provided for @alertTitleNewMessage.
  ///
  /// In en, this message translates to:
  /// **'New Message'**
  String get alertTitleNewMessage;

  /// No description provided for @alertTitleVideoReady.
  ///
  /// In en, this message translates to:
  /// **'Video Ready'**
  String get alertTitleVideoReady;

  /// No description provided for @alertTitleMilestone.
  ///
  /// In en, this message translates to:
  /// **'Milestone'**
  String get alertTitleMilestone;

  /// No description provided for @alertTitleAlert.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get alertTitleAlert;

  /// No description provided for @alertTitleQuoteAlert.
  ///
  /// In en, this message translates to:
  /// **'Quote alert'**
  String get alertTitleQuoteAlert;

  /// No description provided for @alertSubtitleNewFollowerNoActor.
  ///
  /// In en, this message translates to:
  /// **'You have a new follower.'**
  String get alertSubtitleNewFollowerNoActor;

  /// No description provided for @alertSubtitleNewFollowerActor.
  ///
  /// In en, this message translates to:
  /// **'{actor} started following you.'**
  String alertSubtitleNewFollowerActor(String actor);

  /// No description provided for @alertSubtitleDefaultNoActor.
  ///
  /// In en, this message translates to:
  /// **'You have a new update.'**
  String get alertSubtitleDefaultNoActor;

  /// No description provided for @alertSubtitleDefaultActor.
  ///
  /// In en, this message translates to:
  /// **'{actor} sent an update.'**
  String alertSubtitleDefaultActor(String actor);

  /// No description provided for @alertQuoteBestMatch.
  ///
  /// In en, this message translates to:
  /// **'Best match'**
  String get alertQuoteBestMatch;

  /// No description provided for @alertQuoteHighlyRated.
  ///
  /// In en, this message translates to:
  /// **'Highly Rated'**
  String get alertQuoteHighlyRated;

  /// No description provided for @alertQuoteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{actor} sent a quote.'**
  String alertQuoteSubtitle(String actor);

  /// No description provided for @alertQuoteSubtitleFallback.
  ///
  /// In en, this message translates to:
  /// **'Someone sent a quote.'**
  String get alertQuoteSubtitleFallback;

  /// No description provided for @alertQuoteOutcomeAccepted.
  ///
  /// In en, this message translates to:
  /// **'Your quote was accepted.'**
  String get alertQuoteOutcomeAccepted;

  /// No description provided for @alertQuoteOutcomeRejected.
  ///
  /// In en, this message translates to:
  /// **'Your quote was declined.'**
  String get alertQuoteOutcomeRejected;

  /// No description provided for @alertQuoteQuotaRefunded.
  ///
  /// In en, this message translates to:
  /// **'Your quote quota has been refunded.'**
  String get alertQuoteQuotaRefunded;

  /// No description provided for @alertSectionToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get alertSectionToday;

  /// No description provided for @alertSectionYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get alertSectionYesterday;

  /// No description provided for @alertSectionLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 Days'**
  String get alertSectionLast7Days;

  /// No description provided for @alertSectionOlder.
  ///
  /// In en, this message translates to:
  /// **'Older'**
  String get alertSectionOlder;

  /// No description provided for @alertActorAnd.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get alertActorAnd;

  /// No description provided for @alertActorOthers.
  ///
  /// In en, this message translates to:
  /// **'{count} others'**
  String alertActorOthers(int count);

  /// No description provided for @alertTailLikedYourVideo.
  ///
  /// In en, this message translates to:
  /// **'liked your video'**
  String get alertTailLikedYourVideo;

  /// No description provided for @alertTailStartedFollowingYou.
  ///
  /// In en, this message translates to:
  /// **'started following you'**
  String get alertTailStartedFollowingYou;

  /// No description provided for @alertTailCommented.
  ///
  /// In en, this message translates to:
  /// **'commented:'**
  String get alertTailCommented;

  /// No description provided for @alertTailCommentedOnYourVideo.
  ///
  /// In en, this message translates to:
  /// **'commented on your video'**
  String get alertTailCommentedOnYourVideo;

  /// No description provided for @alertTailMentionedYou.
  ///
  /// In en, this message translates to:
  /// **'mentioned you:'**
  String get alertTailMentionedYou;

  /// No description provided for @alertTailMentionedYouInComments.
  ///
  /// In en, this message translates to:
  /// **'mentioned you in comments'**
  String get alertTailMentionedYouInComments;

  /// No description provided for @alertTailRepliedToYourComment.
  ///
  /// In en, this message translates to:
  /// **'replied to your comment.'**
  String get alertTailRepliedToYourComment;

  /// No description provided for @alertTailRepliedToYourCommentGrouped.
  ///
  /// In en, this message translates to:
  /// **'replied to your comment'**
  String get alertTailRepliedToYourCommentGrouped;

  /// No description provided for @alertTailSentAQuote.
  ///
  /// In en, this message translates to:
  /// **'sent a quote.'**
  String get alertTailSentAQuote;

  /// No description provided for @alertTailSharedYourVideo.
  ///
  /// In en, this message translates to:
  /// **'shared your video'**
  String get alertTailSharedYourVideo;

  /// No description provided for @alertQuoteAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get alertQuoteAccepted;

  /// No description provided for @alertQuoteCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get alertQuoteCompleted;

  /// No description provided for @alertActionAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get alertActionAccept;

  /// No description provided for @alertActionDeny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get alertActionDeny;

  /// No description provided for @alertActionChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get alertActionChat;

  /// No description provided for @alertActionOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get alertActionOpen;

  /// No description provided for @alertActionView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get alertActionView;

  /// No description provided for @alertActionProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get alertActionProfile;

  /// No description provided for @alertActionDefault.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get alertActionDefault;

  /// No description provided for @alertActionMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get alertActionMessage;

  /// No description provided for @alertActionFollowBack.
  ///
  /// In en, this message translates to:
  /// **'Follow back'**
  String get alertActionFollowBack;

  /// No description provided for @viewQuoteTitle.
  ///
  /// In en, this message translates to:
  /// **'View Quote'**
  String get viewQuoteTitle;

  /// No description provided for @viewQuoteQuotedPrice.
  ///
  /// In en, this message translates to:
  /// **'Quoted Price'**
  String get viewQuoteQuotedPrice;

  /// No description provided for @viewQuoteWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get viewQuoteWithdrawn;

  /// No description provided for @chatUnknownUser.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get chatUnknownUser;

  /// No description provided for @chatPeerUnknown.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatPeerUnknown;

  /// No description provided for @chatPeerLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load profile'**
  String get chatPeerLoadFailed;

  /// No description provided for @chatPeerOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get chatPeerOnline;

  /// No description provided for @chatPeerLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen {time}'**
  String chatPeerLastSeen(String time);

  /// No description provided for @searchGigsPeopleOrServices.
  ///
  /// In en, this message translates to:
  /// **'Search gigs, people, or services...'**
  String get searchGigsPeopleOrServices;

  /// No description provided for @searchHintShort.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchHintShort;

  /// No description provided for @recentSearchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recentSearchesTitle;

  /// No description provided for @suggestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get suggestionsTitle;

  /// No description provided for @continueTypingPrompt.
  ///
  /// In en, this message translates to:
  /// **'Keep typing to see suggestions.'**
  String get continueTypingPrompt;

  /// No description provided for @searchOverlayEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Search for jobs, people, or topics.'**
  String get searchOverlayEmptyMessage;

  /// No description provided for @seeAllLabel.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAllLabel;

  /// No description provided for @searchActionLabel.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchActionLabel;

  /// No description provided for @retryLabel.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryLabel;

  /// No description provided for @noResultsFoundLabel.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFoundLabel;

  /// No description provided for @videosTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get videosTabLabel;

  /// No description provided for @peopleTabLabel.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get peopleTabLabel;

  /// No description provided for @topicsTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get topicsTabLabel;

  /// No description provided for @urgentJobsTitle.
  ///
  /// In en, this message translates to:
  /// **'Urgent Jobs'**
  String get urgentJobsTitle;

  /// No description provided for @nearbyJobsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby Jobs'**
  String get nearbyJobsTitle;

  /// No description provided for @remoteHybridJobsTitle.
  ///
  /// In en, this message translates to:
  /// **'Remote & Hybrid'**
  String get remoteHybridJobsTitle;

  /// No description provided for @discoverEmptyStateMessage.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find anything to show here yet.'**
  String get discoverEmptyStateMessage;

  /// No description provided for @discoverPeopleEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No people suggestions yet.'**
  String get discoverPeopleEmptyMessage;

  /// No description provided for @discoverTopicsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No topic suggestions yet.'**
  String get discoverTopicsEmptyMessage;

  /// No description provided for @locationPermissionNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable location for nearby jobs'**
  String get locationPermissionNeededTitle;

  /// No description provided for @locationPermissionNeededMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn on location access to unlock nearby on-site gigs and better local suggestions.'**
  String get locationPermissionNeededMessage;

  /// No description provided for @locationServiceOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on location services'**
  String get locationServiceOffTitle;

  /// No description provided for @locationServiceOffMessage.
  ///
  /// In en, this message translates to:
  /// **'Location services are off right now, so nearby job sections may be limited.'**
  String get locationServiceOffMessage;

  /// No description provided for @kmAwayLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} km away'**
  String kmAwayLabel(int count);

  /// No description provided for @postsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} posts'**
  String postsCountLabel(String count);

  /// No description provided for @viewsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} views'**
  String viewsCountLabel(String count);

  /// No description provided for @likesCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} likes'**
  String likesCountLabel(String count);

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @useCamera.
  ///
  /// In en, this message translates to:
  /// **'Use Camera'**
  String get useCamera;

  /// No description provided for @useGallery.
  ///
  /// In en, this message translates to:
  /// **'Use Gallery'**
  String get useGallery;

  /// No description provided for @photosTab.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photosTab;

  /// No description provided for @albumsTab.
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get albumsTab;

  /// No description provided for @permissionNotificationPrimerMessage.
  ///
  /// In en, this message translates to:
  /// **'ViHi uses notifications to keep you updated about messages, quotes, and activity that matters to you.'**
  String get permissionNotificationPrimerMessage;

  /// No description provided for @permissionNotificationPrimerFooter.
  ///
  /// In en, this message translates to:
  /// **'PRIVACY FIRST: YOU CAN CHANGE THIS ANYTIME IN SETTINGS.'**
  String get permissionNotificationPrimerFooter;

  /// No description provided for @permissionMicrophonePrimerMessage.
  ///
  /// In en, this message translates to:
  /// **'ViHi uses your microphone when you record voiceovers or videos with sound.'**
  String get permissionMicrophonePrimerMessage;

  /// No description provided for @permissionMicrophonePrimerFooter.
  ///
  /// In en, this message translates to:
  /// **'PRIVACY FIRST: AUDIO IS ONLY CAPTURED WHEN YOU CHOOSE TO RECORD.'**
  String get permissionMicrophonePrimerFooter;

  /// No description provided for @permissionPhotosPrimerMessage.
  ///
  /// In en, this message translates to:
  /// **'ViHi uses your photo library so you can browse photos and videos when you choose to share or update content.'**
  String get permissionPhotosPrimerMessage;

  /// No description provided for @permissionCameraPrimerMessage.
  ///
  /// In en, this message translates to:
  /// **'ViHi uses your camera so you can capture photos and videos when you choose to create content.'**
  String get permissionCameraPrimerMessage;

  /// No description provided for @permissionLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location Access'**
  String get permissionLocationTitle;

  /// No description provided for @permissionLocationPrimerMessage.
  ///
  /// In en, this message translates to:
  /// **'ViHi uses your location to tag posts, improve nearby matches, and support location-based features when you use them.'**
  String get permissionLocationPrimerMessage;

  /// No description provided for @permissionMicrophoneBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Microphone Disabled'**
  String get permissionMicrophoneBlockedTitle;

  /// No description provided for @permissionMicrophoneBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Microphone access is disabled. Open Settings, allow Microphone for ViHi, then return here to record audio.'**
  String get permissionMicrophoneBlockedMessage;

  /// No description provided for @permissionMicrophoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Microphone access is required to record audio.'**
  String get permissionMicrophoneRequired;

  /// No description provided for @mediaPickerPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'ViHi uses your photo library so you can browse photos and videos.'**
  String get mediaPickerPermissionMessage;

  /// No description provided for @mediaPickerPermissionBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Photo access is turned off. Open Settings, allow Photos for ViHi, then return here to browse your library.'**
  String get mediaPickerPermissionBlockedMessage;

  /// No description provided for @mediaPickerNoAlbumsFound.
  ///
  /// In en, this message translates to:
  /// **'No albums found.'**
  String get mediaPickerNoAlbumsFound;

  /// No description provided for @cameraScreenPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'ViHi uses your camera so you can capture photos and videos in ViHi.'**
  String get cameraScreenPermissionMessage;

  /// No description provided for @mediaPickerSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String mediaPickerSelectedCount(int count);

  /// No description provided for @mediaPickerHdLabel.
  ///
  /// In en, this message translates to:
  /// **'HD'**
  String get mediaPickerHdLabel;

  /// No description provided for @cameraModeVideo.
  ///
  /// In en, this message translates to:
  /// **'VIDEO'**
  String get cameraModeVideo;

  /// No description provided for @cameraModePhoto.
  ///
  /// In en, this message translates to:
  /// **'PHOTO'**
  String get cameraModePhoto;

  /// No description provided for @createPostLocationPermissionRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Location access is required to create posts and run AI analysis.'**
  String get createPostLocationPermissionRequiredMessage;

  /// No description provided for @createPostInProgressMessage.
  ///
  /// In en, this message translates to:
  /// **'Please wait for the current post to finish.'**
  String get createPostInProgressMessage;

  /// No description provided for @createPostDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to\npost?'**
  String get createPostDialogTitle;

  /// No description provided for @createPostNormalOptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Share a video'**
  String get createPostNormalOptionTitle;

  /// No description provided for @createPostNormalOptionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Post an update, work sample, tip, or regular video.'**
  String get createPostNormalOptionSubtitle;

  /// No description provided for @createPostGigOptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Post your event request'**
  String get createPostGigOptionTitle;

  /// No description provided for @createPostGigOptionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your event so nearby pros can send quotes.'**
  String get createPostGigOptionSubtitle;

  /// No description provided for @alertGenericLikedYourVideo.
  ///
  /// In en, this message translates to:
  /// **'Your video was liked'**
  String get alertGenericLikedYourVideo;

  /// No description provided for @alertGenericStartedFollowingYou.
  ///
  /// In en, this message translates to:
  /// **'You have a new follower'**
  String get alertGenericStartedFollowingYou;

  /// No description provided for @alertGenericCommented.
  ///
  /// In en, this message translates to:
  /// **'New comment:'**
  String get alertGenericCommented;

  /// No description provided for @alertGenericCommentedOnYourVideo.
  ///
  /// In en, this message translates to:
  /// **'New comment on your video'**
  String get alertGenericCommentedOnYourVideo;

  /// No description provided for @alertGenericMentionedYou.
  ///
  /// In en, this message translates to:
  /// **'You were mentioned:'**
  String get alertGenericMentionedYou;

  /// No description provided for @alertGenericMentionedYouInComments.
  ///
  /// In en, this message translates to:
  /// **'You were mentioned in comments'**
  String get alertGenericMentionedYouInComments;

  /// No description provided for @alertGenericRepliedToYourComment.
  ///
  /// In en, this message translates to:
  /// **'You have a new reply to your comment.'**
  String get alertGenericRepliedToYourComment;

  /// No description provided for @alertGenericRepliedToYourCommentGrouped.
  ///
  /// In en, this message translates to:
  /// **'You have a new reply to your comment'**
  String get alertGenericRepliedToYourCommentGrouped;

  /// No description provided for @alertGenericSentAQuote.
  ///
  /// In en, this message translates to:
  /// **'Someone sent a quote.'**
  String get alertGenericSentAQuote;

  /// No description provided for @alertGenericSharedYourVideo.
  ///
  /// In en, this message translates to:
  /// **'Your video was shared'**
  String get alertGenericSharedYourVideo;

  /// No description provided for @chatBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {username}?'**
  String chatBlockTitle(String username);

  /// No description provided for @chatBlockDescription.
  ///
  /// In en, this message translates to:
  /// **'They won\'t be able to message you, call you, or find your profile in chat.'**
  String get chatBlockDescription;

  /// No description provided for @chatAlsoReportLabel.
  ///
  /// In en, this message translates to:
  /// **'Also report'**
  String get chatAlsoReportLabel;

  /// No description provided for @chatAlsoReportMessage.
  ///
  /// In en, this message translates to:
  /// **'Send a report so our team can review this account.'**
  String get chatAlsoReportMessage;

  /// No description provided for @chatAlsoBlockLabel.
  ///
  /// In en, this message translates to:
  /// **'Also block {username}'**
  String chatAlsoBlockLabel(String username);

  /// No description provided for @chatAlsoBlockMessage.
  ///
  /// In en, this message translates to:
  /// **'They won\'t be able to contact you again on ViHi.'**
  String get chatAlsoBlockMessage;

  /// No description provided for @chatReportAndBlock.
  ///
  /// In en, this message translates to:
  /// **'Report and block'**
  String get chatReportAndBlock;

  /// No description provided for @chatBlockRestrictedByWorkflow.
  ///
  /// In en, this message translates to:
  /// **'You can’t block this user while there is an active hired gig between you.'**
  String get chatBlockRestrictedByWorkflow;

  /// No description provided for @seeOriginal.
  ///
  /// In en, this message translates to:
  /// **'See original'**
  String get seeOriginal;

  /// No description provided for @seeTranslated.
  ///
  /// In en, this message translates to:
  /// **'See translated'**
  String get seeTranslated;

  /// No description provided for @identityVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Identity verification'**
  String get identityVerificationTitle;

  /// No description provided for @verificationStatusVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verificationStatusVerified;

  /// No description provided for @verificationStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get verificationStatusFailed;

  /// No description provided for @verificationStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get verificationStatusInProgress;

  /// No description provided for @verificationStatusReviewing.
  ///
  /// In en, this message translates to:
  /// **'Reviewing'**
  String get verificationStatusReviewing;

  /// No description provided for @verificationStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get verificationStatusExpired;

  /// No description provided for @verificationStatusRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get verificationStatusRevoked;

  /// No description provided for @verificationStatusNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get verificationStatusNotStarted;

  /// No description provided for @verificationStatusPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get verificationStatusPreparing;

  /// No description provided for @verificationStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get verificationStatusReady;

  /// No description provided for @verificationStatusCheckingResult.
  ///
  /// In en, this message translates to:
  /// **'Checking result'**
  String get verificationStatusCheckingResult;

  /// No description provided for @verificationStatusChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get verificationStatusChecking;

  /// No description provided for @verificationStatusDigiLocker.
  ///
  /// In en, this message translates to:
  /// **'DigiLocker'**
  String get verificationStatusDigiLocker;

  /// No description provided for @verifyNow.
  ///
  /// In en, this message translates to:
  /// **'Verify now'**
  String get verifyNow;

  /// No description provided for @agreeAndStart.
  ///
  /// In en, this message translates to:
  /// **'Agree and start'**
  String get agreeAndStart;

  /// No description provided for @verificationCancelled.
  ///
  /// In en, this message translates to:
  /// **'Verification was cancelled.'**
  String get verificationCancelled;

  /// No description provided for @verificationTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Verification did not finish in time. Please check your connection and try again.'**
  String get verificationTimedOut;

  /// No description provided for @verificationFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification failed'**
  String get verificationFailedTitle;

  /// No description provided for @identitySelfieVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Selfie verification'**
  String get identitySelfieVerificationTitle;

  /// No description provided for @identitySelfieVerificationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A quick video check before you place quotes.'**
  String get identitySelfieVerificationSubtitle;

  /// No description provided for @identityRetryAfterCooldown.
  ///
  /// In en, this message translates to:
  /// **'Try again after the cooldown.'**
  String get identityRetryAfterCooldown;

  /// No description provided for @identityVerifySelfie.
  ///
  /// In en, this message translates to:
  /// **'Verify selfie'**
  String get identityVerifySelfie;

  /// No description provided for @identityAadhaarVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar verification'**
  String get identityAadhaarVerificationTitle;

  /// No description provided for @identityCompleteSelfieFirst.
  ///
  /// In en, this message translates to:
  /// **'Complete selfie verification first.'**
  String get identityCompleteSelfieFirst;

  /// No description provided for @identityAadhaarRequiredNowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Required now to keep quoting safely.'**
  String get identityAadhaarRequiredNowSubtitle;

  /// No description provided for @identityAadhaarLaterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Secure DigiLocker check after your completed-gig milestone.'**
  String get identityAadhaarLaterSubtitle;

  /// No description provided for @identityVerifyAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Verify Aadhaar'**
  String get identityVerifyAadhaar;

  /// No description provided for @identityRequiredBadge.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get identityRequiredBadge;

  /// No description provided for @identityOverviewVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified and ready'**
  String get identityOverviewVerifiedTitle;

  /// No description provided for @identityOverviewSelfieTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to quote'**
  String get identityOverviewSelfieTitle;

  /// No description provided for @identityOverviewRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify to start quoting'**
  String get identityOverviewRequiredTitle;

  /// No description provided for @identityOverviewVerifiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your identity checks are complete. Your profile can show the verified badge.'**
  String get identityOverviewVerifiedMessage;

  /// No description provided for @identityOverviewSelfieMessage.
  ///
  /// In en, this message translates to:
  /// **'You can place quotes now. Aadhaar verification is needed after your completed-gig milestone.'**
  String get identityOverviewSelfieMessage;

  /// No description provided for @identityOverviewRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Complete a quick selfie check before placing your first quote.'**
  String get identityOverviewRequiredMessage;

  /// No description provided for @identityOverviewAadhaarProcessingTitle.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar verification in progress'**
  String get identityOverviewAadhaarProcessingTitle;

  /// No description provided for @identityOverviewAadhaarProcessingMessage.
  ///
  /// In en, this message translates to:
  /// **'We are checking your Aadhaar verification result.'**
  String get identityOverviewAadhaarProcessingMessage;

  /// No description provided for @identityOverviewAadhaarFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar verification failed'**
  String get identityOverviewAadhaarFailedTitle;

  /// No description provided for @identityOverviewAadhaarFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Try Aadhaar verification again to continue quoting.'**
  String get identityOverviewAadhaarFailedMessage;

  /// No description provided for @identityOverviewAadhaarRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar verification required'**
  String get identityOverviewAadhaarRequiredTitle;

  /// No description provided for @identityOverviewAadhaarRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Complete Aadhaar verification to keep quoting.'**
  String get identityOverviewAadhaarRequiredMessage;

  /// No description provided for @identityOverviewSelfieProcessingTitle.
  ///
  /// In en, this message translates to:
  /// **'Selfie verification in progress'**
  String get identityOverviewSelfieProcessingTitle;

  /// No description provided for @identityOverviewSelfieProcessingMessage.
  ///
  /// In en, this message translates to:
  /// **'We are checking your selfie verification result.'**
  String get identityOverviewSelfieProcessingMessage;

  /// No description provided for @identityOverviewSelfieCooldownTitle.
  ///
  /// In en, this message translates to:
  /// **'Selfie retry cooldown'**
  String get identityOverviewSelfieCooldownTitle;

  /// No description provided for @identityOverviewSelfieCooldownMessage.
  ///
  /// In en, this message translates to:
  /// **'Please wait before trying selfie verification again.'**
  String get identityOverviewSelfieCooldownMessage;

  /// No description provided for @identityOverviewSelfieFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Selfie verification failed'**
  String get identityOverviewSelfieFailedTitle;

  /// No description provided for @identityOverviewSelfieFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Try the selfie check again to continue.'**
  String get identityOverviewSelfieFailedMessage;

  /// No description provided for @identitySelfieVerifiedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Selfie verification complete.'**
  String get identitySelfieVerifiedSubtitle;

  /// No description provided for @identitySelfieCheckingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Checking your selfie verification.'**
  String get identitySelfieCheckingSubtitle;

  /// No description provided for @identitySelfieCooldownSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can retry selfie verification after the cooldown.'**
  String get identitySelfieCooldownSubtitle;

  /// No description provided for @identitySelfieFailedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Selfie verification needs another attempt.'**
  String get identitySelfieFailedSubtitle;

  /// No description provided for @identityAadhaarVerifiedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar verification complete.'**
  String get identityAadhaarVerifiedSubtitle;

  /// No description provided for @identityAadhaarCheckingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Checking your Aadhaar verification.'**
  String get identityAadhaarCheckingSubtitle;

  /// No description provided for @identityAadhaarFailedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar verification needs another attempt.'**
  String get identityAadhaarFailedSubtitle;

  /// No description provided for @identityAadhaarLockedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Complete selfie verification before Aadhaar.'**
  String get identityAadhaarLockedSubtitle;

  /// No description provided for @identityAadhaarMilestoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar milestone'**
  String get identityAadhaarMilestoneTitle;

  /// No description provided for @identityAadhaarMilestoneVerified.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar verified'**
  String get identityAadhaarMilestoneVerified;

  /// No description provided for @identityAadhaarMilestoneRequiredNow.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar needed now'**
  String get identityAadhaarMilestoneRequiredNow;

  /// No description provided for @identityAadhaarMilestoneNoGigs.
  ///
  /// In en, this message translates to:
  /// **'No gigs completed yet'**
  String get identityAadhaarMilestoneNoGigs;

  /// No description provided for @identityAadhaarMilestoneProgress.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} gigs completed'**
  String identityAadhaarMilestoneProgress(int completed, int total);

  /// No description provided for @identityAadhaarMilestoneVerifiedDescription.
  ///
  /// In en, this message translates to:
  /// **'Your Aadhaar check is complete.'**
  String get identityAadhaarMilestoneVerifiedDescription;

  /// No description provided for @identityAadhaarMilestoneRequiredDescription.
  ///
  /// In en, this message translates to:
  /// **'Verify Aadhaar to continue quoting.'**
  String get identityAadhaarMilestoneRequiredDescription;

  /// No description provided for @identityAadhaarMilestoneOneRemaining.
  ///
  /// In en, this message translates to:
  /// **'1 more completed gig before Aadhaar is required.'**
  String get identityAadhaarMilestoneOneRemaining;

  /// No description provided for @identityAadhaarMilestoneDescription.
  ///
  /// In en, this message translates to:
  /// **'After {count} completed gigs, Aadhaar verification is required to keep quoting.'**
  String identityAadhaarMilestoneDescription(int count);

  /// No description provided for @selfieHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A short selfie video confirms the person quoting is real.'**
  String get selfieHeroSubtitle;

  /// No description provided for @selfieStageCheckingVideo.
  ///
  /// In en, this message translates to:
  /// **'Checking video'**
  String get selfieStageCheckingVideo;

  /// No description provided for @selfieProcessingAsyncMessage.
  ///
  /// In en, this message translates to:
  /// **'You can leave this screen while we process your selfie verification.'**
  String get selfieProcessingAsyncMessage;

  /// No description provided for @selfieStageUploadingSecurely.
  ///
  /// In en, this message translates to:
  /// **'Uploading securely'**
  String get selfieStageUploadingSecurely;

  /// No description provided for @selfieStageRecordingChallenge.
  ///
  /// In en, this message translates to:
  /// **'Recording selfie'**
  String get selfieStageRecordingChallenge;

  /// No description provided for @selfieStageCheckingFace.
  ///
  /// In en, this message translates to:
  /// **'Checking face'**
  String get selfieStageCheckingFace;

  /// No description provided for @selfieStageRequiredBeforeQuoting.
  ///
  /// In en, this message translates to:
  /// **'Required before quoting'**
  String get selfieStageRequiredBeforeQuoting;

  /// No description provided for @selfiePreparingTitle.
  ///
  /// In en, this message translates to:
  /// **'Preparing verification'**
  String get selfiePreparingTitle;

  /// No description provided for @selfiePreparingMessage.
  ///
  /// In en, this message translates to:
  /// **'Checking permissions, location, and secure upload targets.'**
  String get selfiePreparingMessage;

  /// No description provided for @selfieCheckingFaceMessage.
  ///
  /// In en, this message translates to:
  /// **'Keep your face clearly visible while we prepare recording.'**
  String get selfieCheckingFaceMessage;

  /// No description provided for @selfieUploadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Uploading selfie artifacts. {percent}%'**
  String selfieUploadingMessage(int percent);

  /// No description provided for @selfieProcessingMessage.
  ///
  /// In en, this message translates to:
  /// **'AI verification is checking your selfie video. Attempt {attempt}.'**
  String selfieProcessingMessage(int attempt);

  /// No description provided for @selfieVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Selfie verified'**
  String get selfieVerifiedTitle;

  /// No description provided for @selfieVerifiedMessage.
  ///
  /// In en, this message translates to:
  /// **'You can now quote on gigs that require selfie verification.'**
  String get selfieVerifiedMessage;

  /// No description provided for @selfieFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'The selfie check did not pass. Please record again in better lighting.'**
  String get selfieFailedMessage;

  /// No description provided for @selfieRecordVideo.
  ///
  /// In en, this message translates to:
  /// **'Record selfie video'**
  String get selfieRecordVideo;

  /// No description provided for @selfieKeepFaceCentered.
  ///
  /// In en, this message translates to:
  /// **'Keep your face centered'**
  String get selfieKeepFaceCentered;

  /// No description provided for @selfieCameraPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required for selfie verification.'**
  String get selfieCameraPermissionRequired;

  /// No description provided for @selfieCouldNotStart.
  ///
  /// In en, this message translates to:
  /// **'Could not start selfie verification.'**
  String get selfieCouldNotStart;

  /// No description provided for @selfieLocationPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Location permission is required for selfie verification.'**
  String get selfieLocationPermissionRequired;

  /// No description provided for @selfieNoCameraAvailable.
  ///
  /// In en, this message translates to:
  /// **'No camera is available on this device.'**
  String get selfieNoCameraAvailable;

  /// No description provided for @selfieOneFaceRequired.
  ///
  /// In en, this message translates to:
  /// **'Please keep exactly one face clearly visible, then try again.'**
  String get selfieOneFaceRequired;

  /// No description provided for @selfieVideoTooShort.
  ///
  /// In en, this message translates to:
  /// **'The selfie video was too short. Please try again.'**
  String get selfieVideoTooShort;

  /// No description provided for @selfieRecordingInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Recording was interrupted. Please try again.'**
  String get selfieRecordingInterrupted;

  /// No description provided for @selfieVideoNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Selfie video could not be recorded.'**
  String get selfieVideoNotRecorded;

  /// No description provided for @selfieVideoUploadTargetMissing.
  ///
  /// In en, this message translates to:
  /// **'Selfie video upload target is missing.'**
  String get selfieVideoUploadTargetMissing;

  /// No description provided for @selfieImageUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Image upload failed.'**
  String get selfieImageUploadFailed;

  /// No description provided for @selfieVideoUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Video upload failed.'**
  String get selfieVideoUploadFailed;

  /// No description provided for @selfieCouldNotSubmit.
  ///
  /// In en, this message translates to:
  /// **'Selfie verification could not be submitted.'**
  String get selfieCouldNotSubmit;

  /// No description provided for @selfieChecklistFrontCamera.
  ///
  /// In en, this message translates to:
  /// **'Front camera selfie video'**
  String get selfieChecklistFrontCamera;

  /// No description provided for @selfieChecklistOneFace.
  ///
  /// In en, this message translates to:
  /// **'One clear face in good lighting'**
  String get selfieChecklistOneFace;

  /// No description provided for @selfieChecklistLocation.
  ///
  /// In en, this message translates to:
  /// **'Location saved with the attempt'**
  String get selfieChecklistLocation;

  /// No description provided for @selfieConsentText.
  ///
  /// In en, this message translates to:
  /// **'I consent to record and upload a selfie image, selfie video, local face detection telemetry, and capture location for ViHi identity verification.'**
  String get selfieConsentText;

  /// No description provided for @selfieRecordingAutoStops.
  ///
  /// In en, this message translates to:
  /// **'Keep your face centered until recording stops automatically.'**
  String get selfieRecordingAutoStops;

  /// No description provided for @selfieDuringRecordingTitle.
  ///
  /// In en, this message translates to:
  /// **'During recording'**
  String get selfieDuringRecordingTitle;

  /// No description provided for @selfieStartVerification.
  ///
  /// In en, this message translates to:
  /// **'Start verification'**
  String get selfieStartVerification;

  /// No description provided for @selfiePreparingCamera.
  ///
  /// In en, this message translates to:
  /// **'Preparing camera'**
  String get selfiePreparingCamera;

  /// No description provided for @selfieInstructionPositionFace.
  ///
  /// In en, this message translates to:
  /// **'Position your face'**
  String get selfieInstructionPositionFace;

  /// No description provided for @selfieInstructionMoveCloser.
  ///
  /// In en, this message translates to:
  /// **'Move closer'**
  String get selfieInstructionMoveCloser;

  /// No description provided for @selfieInstructionMoveFarther.
  ///
  /// In en, this message translates to:
  /// **'Move farther'**
  String get selfieInstructionMoveFarther;

  /// No description provided for @selfieInstructionCenterFace.
  ///
  /// In en, this message translates to:
  /// **'Center your face'**
  String get selfieInstructionCenterFace;

  /// No description provided for @selfieInstructionLookStraight.
  ///
  /// In en, this message translates to:
  /// **'Look straight'**
  String get selfieInstructionLookStraight;

  /// No description provided for @selfieInstructionHoldStill.
  ///
  /// In en, this message translates to:
  /// **'Hold still'**
  String get selfieInstructionHoldStill;

  /// No description provided for @selfieInstructionBlinkOnce.
  ///
  /// In en, this message translates to:
  /// **'Blink once'**
  String get selfieInstructionBlinkOnce;

  /// No description provided for @selfieInstructionRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get selfieInstructionRecording;

  /// No description provided for @selfiePassiveIntroHelper.
  ///
  /// In en, this message translates to:
  /// **'Keep one clear face inside the circle. We will record a short video after your face is steady.'**
  String get selfiePassiveIntroHelper;

  /// No description provided for @selfiePassivePositioningHelper.
  ///
  /// In en, this message translates to:
  /// **'Keep one face inside the circle in good light.'**
  String get selfiePassivePositioningHelper;

  /// No description provided for @selfiePassiveRecordingHelper.
  ///
  /// In en, this message translates to:
  /// **'Keep looking at the camera while we record a short video.'**
  String get selfiePassiveRecordingHelper;

  /// No description provided for @selfieUploadingHelper.
  ///
  /// In en, this message translates to:
  /// **'Uploading your selfie video and photo securely.'**
  String get selfieUploadingHelper;

  /// No description provided for @selfiePositioningTimedOut.
  ///
  /// In en, this message translates to:
  /// **'We could not get a clear face in time. Please try again in good light.'**
  String get selfiePositioningTimedOut;

  /// No description provided for @selfieMultipleFacesRestart.
  ///
  /// In en, this message translates to:
  /// **'Only one face can be in the frame. Starting again.'**
  String get selfieMultipleFacesRestart;

  /// No description provided for @selfieFramingLostRestart.
  ///
  /// In en, this message translates to:
  /// **'Your face moved out of frame. Starting again.'**
  String get selfieFramingLostRestart;

  /// No description provided for @selfiePassiveCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not confirm liveness. Please try again.'**
  String get selfiePassiveCheckFailed;

  /// No description provided for @selfieImageNotCaptured.
  ///
  /// In en, this message translates to:
  /// **'Selfie photo could not be captured.'**
  String get selfieImageNotCaptured;

  /// No description provided for @selfieImageUploadTargetMissing.
  ///
  /// In en, this message translates to:
  /// **'Selfie photo upload target is missing.'**
  String get selfieImageUploadTargetMissing;

  /// No description provided for @selfiePreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Local capture preview'**
  String get selfiePreviewTitle;

  /// No description provided for @selfiePreviewHelper.
  ///
  /// In en, this message translates to:
  /// **'Review the recorded clip and telemetry before server upload is enabled.'**
  String get selfiePreviewHelper;

  /// No description provided for @selfiePreviewLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Temporary test mode: nothing is uploaded or submitted.'**
  String get selfiePreviewLocalOnly;

  /// No description provided for @selfiePreviewMetadataTitle.
  ///
  /// In en, this message translates to:
  /// **'Capture metadata'**
  String get selfiePreviewMetadataTitle;

  /// No description provided for @selfiePreviewLocalPass.
  ///
  /// In en, this message translates to:
  /// **'Local pass'**
  String get selfiePreviewLocalPass;

  /// No description provided for @selfiePreviewVideoFile.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get selfiePreviewVideoFile;

  /// No description provided for @selfiePreviewStillFile.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get selfiePreviewStillFile;

  /// No description provided for @selfiePreviewRetake.
  ///
  /// In en, this message translates to:
  /// **'Record again'**
  String get selfiePreviewRetake;

  /// No description provided for @selfiePreviewYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get selfiePreviewYes;

  /// No description provided for @selfiePreviewNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get selfiePreviewNo;

  /// No description provided for @governmentIdHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Government ID verification unlocks continued quoting after completed gigs.'**
  String get governmentIdHeroSubtitle;

  /// No description provided for @aadhaarStartingTitle.
  ///
  /// In en, this message translates to:
  /// **'Starting verification'**
  String get aadhaarStartingTitle;

  /// No description provided for @aadhaarStartingMessage.
  ///
  /// In en, this message translates to:
  /// **'Creating a secure DigiLocker session.'**
  String get aadhaarStartingMessage;

  /// No description provided for @aadhaarConfirmingTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirming with Digio'**
  String get aadhaarConfirmingTitle;

  /// No description provided for @aadhaarWaitingResult.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the final verification result.'**
  String get aadhaarWaitingResult;

  /// No description provided for @aadhaarStillCheckingResult.
  ///
  /// In en, this message translates to:
  /// **'Still checking the final result.'**
  String get aadhaarStillCheckingResult;

  /// No description provided for @aadhaarVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar verified'**
  String get aadhaarVerifiedTitle;

  /// No description provided for @aadhaarVerifiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your profile can now show the government ID verified badge.'**
  String get aadhaarVerifiedMessage;

  /// No description provided for @aadhaarFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'The verification could not be completed. Please start again with DigiLocker.'**
  String get aadhaarFailedMessage;

  /// No description provided for @aadhaarDigiLockerOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'DigiLocker only'**
  String get aadhaarDigiLockerOnlyTitle;

  /// No description provided for @aadhaarDigiLockerOnlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar is fetched through your DigiLocker account.'**
  String get aadhaarDigiLockerOnlySubtitle;

  /// No description provided for @aadhaarLimitedStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Limited storage'**
  String get aadhaarLimitedStorageTitle;

  /// No description provided for @aadhaarLimitedStorageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'ViHi stores the result and minimized ID metadata.'**
  String get aadhaarLimitedStorageSubtitle;

  /// No description provided for @aadhaarLocationCapturedTitle.
  ///
  /// In en, this message translates to:
  /// **'Location captured'**
  String get aadhaarLocationCapturedTitle;

  /// No description provided for @aadhaarLocationCapturedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Location is attached to this verification attempt.'**
  String get aadhaarLocationCapturedSubtitle;

  /// No description provided for @aadhaarConsentText.
  ///
  /// In en, this message translates to:
  /// **'I consent to verify my Aadhaar through DigiLocker using Digio and allow ViHi to store the verification result and minimized document metadata for fraud prevention.'**
  String get aadhaarConsentText;

  /// No description provided for @aadhaarLoadingDigiLockerTitle.
  ///
  /// In en, this message translates to:
  /// **'Loading DigiLocker'**
  String get aadhaarLoadingDigiLockerTitle;

  /// No description provided for @aadhaarLoadingDigiLockerMessage.
  ///
  /// In en, this message translates to:
  /// **'Opening the secure verification screen.'**
  String get aadhaarLoadingDigiLockerMessage;

  /// No description provided for @aadhaarCompletedVerification.
  ///
  /// In en, this message translates to:
  /// **'I completed verification'**
  String get aadhaarCompletedVerification;

  /// No description provided for @aadhaarCouldNotStart.
  ///
  /// In en, this message translates to:
  /// **'Could not start Aadhaar verification.'**
  String get aadhaarCouldNotStart;

  /// No description provided for @aadhaarDigiLockerLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'DigiLocker could not be loaded. Please check your connection and try again.'**
  String get aadhaarDigiLockerLoadFailed;

  /// No description provided for @aadhaarLocationPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Location permission is required for Aadhaar verification.'**
  String get aadhaarLocationPermissionRequired;

  /// No description provided for @aadhaarAttemptUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar verification attempt is unavailable.'**
  String get aadhaarAttemptUnavailable;

  /// No description provided for @aadhaarNotApproved.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar verification was not approved.'**
  String get aadhaarNotApproved;

  /// No description provided for @aadhaarCouldNotBeStarted.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar verification could not be started.'**
  String get aadhaarCouldNotBeStarted;

  /// No description provided for @profileGovernmentIdVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Government ID verified'**
  String get profileGovernmentIdVerifiedTitle;

  /// No description provided for @profileGovernmentIdVerifiedMessage.
  ///
  /// In en, this message translates to:
  /// **'This person\'s identity is verified by government ID.'**
  String get profileGovernmentIdVerifiedMessage;

  /// No description provided for @quoteAadhaarVerificationRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar verification required'**
  String get quoteAadhaarVerificationRequiredTitle;

  /// No description provided for @quoteSelfieVerificationRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Selfie verification required'**
  String get quoteSelfieVerificationRequiredTitle;

  /// No description provided for @quoteAadhaarVerificationRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Complete Aadhaar verification from DigiLocker before quoting again.'**
  String get quoteAadhaarVerificationRequiredMessage;

  /// No description provided for @quoteSelfieVerificationRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Complete selfie verification before placing this quote.'**
  String get quoteSelfieVerificationRequiredMessage;

  /// No description provided for @quoteSelfieVerificationPanelMessage.
  ///
  /// In en, this message translates to:
  /// **'Complete selfie verification before placing quotes.'**
  String get quoteSelfieVerificationPanelMessage;

  /// No description provided for @identityCouldNotLoadVerificationStatus.
  ///
  /// In en, this message translates to:
  /// **'Could not load verification status.'**
  String get identityCouldNotLoadVerificationStatus;

  /// No description provided for @verificationStatusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Verification status is not available yet.'**
  String get verificationStatusUnavailable;

  /// No description provided for @verificationFileUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Verification file is unavailable.'**
  String get verificationFileUnavailable;

  /// No description provided for @verificationFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Verification file is too large. Please try again.'**
  String get verificationFileTooLarge;

  /// No description provided for @verificationUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Verification upload failed ({statusCode}).'**
  String verificationUploadFailed(String statusCode);

  /// No description provided for @verificationUploadTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Verification upload timed out. Please try again.'**
  String get verificationUploadTimedOut;

  /// No description provided for @verificationResultUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Verification result is not available yet.'**
  String get verificationResultUnavailable;

  /// No description provided for @selfieBackendOnlyRecordingHelper.
  ///
  /// In en, this message translates to:
  /// **'Keep looking at the camera while we record. The server will check the full video.'**
  String get selfieBackendOnlyRecordingHelper;

  /// No description provided for @selfiePreviewCaptureMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get selfiePreviewCaptureMode;

  /// No description provided for @selfiePreviewQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get selfiePreviewQuality;

  /// No description provided for @selfiePreviewLocalCheck.
  ///
  /// In en, this message translates to:
  /// **'Local check'**
  String get selfiePreviewLocalCheck;

  /// No description provided for @selfieCaptureModeParallel.
  ///
  /// In en, this message translates to:
  /// **'Live check + server review'**
  String get selfieCaptureModeParallel;

  /// No description provided for @selfieCaptureModeBackendOnly.
  ///
  /// In en, this message translates to:
  /// **'Server review'**
  String get selfieCaptureModeBackendOnly;

  /// No description provided for @selfieCaptureModeUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Unsupported'**
  String get selfieCaptureModeUnsupported;

  /// No description provided for @selfieLocalCheckPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get selfieLocalCheckPassed;

  /// No description provided for @selfieLocalCheckNeedsServer.
  ///
  /// In en, this message translates to:
  /// **'Server decides'**
  String get selfieLocalCheckNeedsServer;

  /// No description provided for @deleteAccountMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccountMenuTitle;

  /// No description provided for @showActivityStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Show Activity Status'**
  String get showActivityStatusTitle;

  /// No description provided for @showActivityStatusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Only mutual followers can see when you are online.'**
  String get showActivityStatusSubtitle;

  /// No description provided for @termsPrivacyMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms & Privacy Policy'**
  String get termsPrivacyMenuTitle;

  /// No description provided for @noUserFound.
  ///
  /// In en, this message translates to:
  /// **'No user'**
  String get noUserFound;

  /// No description provided for @userNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get userNotFound;

  /// No description provided for @messageAction.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageAction;

  /// No description provided for @followBack.
  ///
  /// In en, this message translates to:
  /// **'Follow back'**
  String get followBack;

  /// No description provided for @requested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get requested;

  /// No description provided for @profileReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get profileReviewsTitle;

  /// No description provided for @profileReviewsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load reviews right now.'**
  String get profileReviewsLoadError;

  /// No description provided for @profileNoReviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get profileNoReviewsTitle;

  /// No description provided for @profileNoReviewsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Completed gig reviews will appear here.'**
  String get profileNoReviewsSubtitle;

  /// No description provided for @reviewFallbackMedia.
  ///
  /// In en, this message translates to:
  /// **'Shared photo/video feedback.'**
  String get reviewFallbackMedia;

  /// No description provided for @reviewFallbackRatingOnly.
  ///
  /// In en, this message translates to:
  /// **'Left a rating.'**
  String get reviewFallbackRatingOnly;

  /// No description provided for @reviewDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete review?'**
  String get reviewDeleteTitle;

  /// No description provided for @reviewDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Review deleted'**
  String get reviewDeletedMessage;

  /// No description provided for @reviewsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load reviews.'**
  String get reviewsLoadError;

  /// No description provided for @reviewsSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get reviewsSortNewest;

  /// No description provided for @reviewsSortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get reviewsSortOldest;

  /// No description provided for @reviewAttachmentLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Attachment limit reached'**
  String get reviewAttachmentLimitReached;

  /// No description provided for @reviewUnsupportedAttachmentSingle.
  ///
  /// In en, this message translates to:
  /// **'One attachment could not be used. Please choose a JPG, PNG, WEBP, HEIC, MP4, MOV, or WEBM file.'**
  String get reviewUnsupportedAttachmentSingle;

  /// Shown when multiple selected review attachments have unsupported file types.
  ///
  /// In en, this message translates to:
  /// **'{count} attachments could not be used. Please choose JPG, PNG, WEBP, HEIC, MP4, MOV, or WEBM files.'**
  String reviewUnsupportedAttachmentMultiple(int count);

  /// No description provided for @reviewSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit review'**
  String get reviewSubmitFailed;

  /// No description provided for @reviewRateExperienceTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate your experience'**
  String get reviewRateExperienceTitle;

  /// No description provided for @reviewEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit your review'**
  String get reviewEditTitle;

  /// No description provided for @reviewProfessionalFallback.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get reviewProfessionalFallback;

  /// No description provided for @reviewExperiencePrompt.
  ///
  /// In en, this message translates to:
  /// **'HOW WAS THE EXPERIENCE?'**
  String get reviewExperiencePrompt;

  /// No description provided for @reviewSelectRatingSemantic.
  ///
  /// In en, this message translates to:
  /// **'Select review rating'**
  String get reviewSelectRatingSemantic;

  /// No description provided for @reviewWriteHint.
  ///
  /// In en, this message translates to:
  /// **'Write a review (optional)...'**
  String get reviewWriteHint;

  /// No description provided for @reviewAddPhotosVideos.
  ///
  /// In en, this message translates to:
  /// **'Add photos / videos'**
  String get reviewAddPhotosVideos;

  /// No description provided for @reviewSubmitAction.
  ///
  /// In en, this message translates to:
  /// **'Submit review'**
  String get reviewSubmitAction;

  /// No description provided for @reviewUpdateAction.
  ///
  /// In en, this message translates to:
  /// **'Update review'**
  String get reviewUpdateAction;

  /// No description provided for @reviewEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit review'**
  String get reviewEditAction;

  /// No description provided for @reviewDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete review'**
  String get reviewDeleteAction;

  /// No description provided for @reviewReportAction.
  ///
  /// In en, this message translates to:
  /// **'Report review'**
  String get reviewReportAction;

  /// No description provided for @reviewEditedLabel.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get reviewEditedLabel;

  /// No description provided for @readMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get readMore;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @helpful.
  ///
  /// In en, this message translates to:
  /// **'Helpful'**
  String get helpful;

  /// No description provided for @notHelpful.
  ///
  /// In en, this message translates to:
  /// **'Not helpful'**
  String get notHelpful;

  /// No description provided for @searchCountryHint.
  ///
  /// In en, this message translates to:
  /// **'Search country...'**
  String get searchCountryHint;

  /// No description provided for @searchCurrencyHint.
  ///
  /// In en, this message translates to:
  /// **'Search Currency'**
  String get searchCurrencyHint;

  /// No description provided for @noCurrenciesMatchSearch.
  ///
  /// In en, this message translates to:
  /// **'No currencies match your search.'**
  String get noCurrenciesMatchSearch;

  /// No description provided for @locationAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on location access'**
  String get locationAccessTitle;

  /// No description provided for @locationAccessMessage.
  ///
  /// In en, this message translates to:
  /// **'To jump to your current location, open Settings and allow Location for ViHi. Then return here and tap the current-location button again.'**
  String get locationAccessMessage;

  /// No description provided for @locationResolveCurrentAreaError.
  ///
  /// In en, this message translates to:
  /// **'We could not resolve your current area yet. Try again.'**
  String get locationResolveCurrentAreaError;

  /// No description provided for @locationUnavailableWithError.
  ///
  /// In en, this message translates to:
  /// **'Location unavailable: {error}'**
  String locationUnavailableWithError(String error);

  /// No description provided for @locationOpenPlaceError.
  ///
  /// In en, this message translates to:
  /// **'Could not open that place. Try another result.'**
  String get locationOpenPlaceError;

  /// No description provided for @searchAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Search or enter an address'**
  String get searchAddressHint;

  /// No description provided for @limitedPhotoAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Selected media only'**
  String get limitedPhotoAccessTitle;

  /// No description provided for @limitedPhotoAccessBody.
  ///
  /// In en, this message translates to:
  /// **'Add more photos and videos to your selected library.'**
  String get limitedPhotoAccessBody;

  /// No description provided for @addMore.
  ///
  /// In en, this message translates to:
  /// **'Add more'**
  String get addMore;

  /// No description provided for @locationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationTitle;

  /// No description provided for @notificationPermissionStillOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications stay off until permission is enabled.'**
  String get notificationPermissionStillOff;

  /// No description provided for @currentUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Current username'**
  String get currentUsernameLabel;

  /// No description provided for @newUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'New username'**
  String get newUsernameLabel;

  /// No description provided for @removeAttachmentTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove attachment'**
  String get removeAttachmentTooltip;

  /// No description provided for @cancelDeletion.
  ///
  /// In en, this message translates to:
  /// **'Cancel deletion'**
  String get cancelDeletion;

  /// No description provided for @cropAvatarTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop avatar'**
  String get cropAvatarTitle;

  /// No description provided for @cropAvatarAction.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get cropAvatarAction;

  /// No description provided for @imageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Image not found'**
  String get imageNotFound;

  /// No description provided for @cropFailedWithError.
  ///
  /// In en, this message translates to:
  /// **'Crop failed: {error}'**
  String cropFailedWithError(String error);

  /// No description provided for @deleteAccountDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteAccountDialogTitle;

  /// No description provided for @deleteAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountAction;

  /// No description provided for @postDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Post deleted'**
  String get postDeletedMessage;

  /// No description provided for @deleteFailedWithError.
  ///
  /// In en, this message translates to:
  /// **'Delete failed: {error}'**
  String deleteFailedWithError(String error);

  /// No description provided for @couldNotLoadVideoForEditing.
  ///
  /// In en, this message translates to:
  /// **'Could not load video for editing'**
  String get couldNotLoadVideoForEditing;

  /// No description provided for @viewQuotesAction.
  ///
  /// In en, this message translates to:
  /// **'View Quotes'**
  String get viewQuotesAction;

  /// No description provided for @viewQuoteAction.
  ///
  /// In en, this message translates to:
  /// **'View Quote'**
  String get viewQuoteAction;

  /// No description provided for @quoteActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Quote actions'**
  String get quoteActionsTooltip;

  /// No description provided for @chooseCoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose cover'**
  String get chooseCoverTitle;

  /// No description provided for @useDetectedArea.
  ///
  /// In en, this message translates to:
  /// **'Use detected area'**
  String get useDetectedArea;

  /// No description provided for @adjustOnMap.
  ///
  /// In en, this message translates to:
  /// **'Adjust on map'**
  String get adjustOnMap;

  /// No description provided for @voiceRecordingComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Voice recording feature coming soon!'**
  String get voiceRecordingComingSoon;

  /// No description provided for @gigCurrencyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Gig currency is not available yet.'**
  String get gigCurrencyUnavailable;

  /// No description provided for @pleaseAddDescription.
  ///
  /// In en, this message translates to:
  /// **'Please add a description'**
  String get pleaseAddDescription;

  /// No description provided for @updateFailedWithError.
  ///
  /// In en, this message translates to:
  /// **'Update failed: {error}'**
  String updateFailedWithError(String error);

  /// No description provided for @postUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Post updated successfully'**
  String get postUpdatedMessage;

  /// No description provided for @exportingVideoPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Exporting video... please wait'**
  String get exportingVideoPleaseWait;

  /// No description provided for @aiAnalysisRequiredBeforePosting.
  ///
  /// In en, this message translates to:
  /// **'AI analysis is required before posting this video.'**
  String get aiAnalysisRequiredBeforePosting;

  /// No description provided for @preparingCoverTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Preparing cover... wait a moment and try again'**
  String get preparingCoverTryAgain;

  /// No description provided for @selectLocationBeforePosting.
  ///
  /// In en, this message translates to:
  /// **'Please select a location before posting.'**
  String get selectLocationBeforePosting;

  /// No description provided for @preparedVideoNotFound.
  ///
  /// In en, this message translates to:
  /// **'Prepared video not found. Please try again.'**
  String get preparedVideoNotFound;

  /// No description provided for @editVideoLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit video'**
  String get editVideoLabel;

  /// No description provided for @exportingYourVideo.
  ///
  /// In en, this message translates to:
  /// **'Exporting your video…'**
  String get exportingYourVideo;

  /// No description provided for @waitingForExport.
  ///
  /// In en, this message translates to:
  /// **'Waiting for export…'**
  String get waitingForExport;

  /// No description provided for @couldNotPrepareVideoRetry.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare this video. Please go back and retry.'**
  String get couldNotPrepareVideoRetry;

  /// No description provided for @locationDetectAreaAdjustOnMap.
  ///
  /// In en, this message translates to:
  /// **'We could not detect your area. Please adjust it on the map.'**
  String get locationDetectAreaAdjustOnMap;

  /// No description provided for @doNotCloseAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Please don\'t close the app'**
  String get doNotCloseAppTitle;

  /// No description provided for @doNotCloseAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Closing the app may stop this step.'**
  String get doNotCloseAppSubtitle;

  /// No description provided for @aiErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We hit a bump'**
  String get aiErrorTitle;

  /// No description provided for @aiErrorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your video is safe. Try again when you are ready.'**
  String get aiErrorSubtitle;

  /// No description provided for @aiErrorOverlayReady.
  ///
  /// In en, this message translates to:
  /// **'Ready when you are'**
  String get aiErrorOverlayReady;

  /// No description provided for @aiErrorOverlaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'We can continue from here.'**
  String get aiErrorOverlaySubtitle;

  /// No description provided for @aiErrorTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been posted yet.'**
  String get aiErrorTipTitle;

  /// No description provided for @aiErrorTipBody.
  ///
  /// In en, this message translates to:
  /// **'You can retry or go back to edit your video.'**
  String get aiErrorTipBody;

  /// No description provided for @aiRetryingTitle.
  ///
  /// In en, this message translates to:
  /// **'Finding a clear moment'**
  String get aiRetryingTitle;

  /// No description provided for @aiRetryingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll keep going automatically.'**
  String get aiRetryingSubtitle;

  /// No description provided for @aiRetryOverlayFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding a clear moment...'**
  String get aiRetryOverlayFinding;

  /// No description provided for @aiRetryOverlayKeepingReady.
  ///
  /// In en, this message translates to:
  /// **'Keeping your video ready...'**
  String get aiRetryOverlayKeepingReady;

  /// No description provided for @aiRetryOverlayAlmostBack.
  ///
  /// In en, this message translates to:
  /// **'Almost back on track...'**
  String get aiRetryOverlayAlmostBack;

  /// No description provided for @aiRetryOverlaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'This usually clears in a few seconds.'**
  String get aiRetryOverlaySubtitle;

  /// No description provided for @aiRetryTipTitle.
  ///
  /// In en, this message translates to:
  /// **'No need to restart.'**
  String get aiRetryTipTitle;

  /// No description provided for @aiRetryTipBody.
  ///
  /// In en, this message translates to:
  /// **'Keep the app open and we\'ll continue for you.'**
  String get aiRetryTipBody;

  /// No description provided for @aiGigTitle.
  ///
  /// In en, this message translates to:
  /// **'Understanding your task'**
  String get aiGigTitle;

  /// No description provided for @aiGigSubtitleExporting.
  ///
  /// In en, this message translates to:
  /// **'We\'re preparing your video so we can understand the job clearly.'**
  String get aiGigSubtitleExporting;

  /// No description provided for @aiGigSubtitleAnalysing.
  ///
  /// In en, this message translates to:
  /// **'We\'re looking at the details so your gig is easier to describe.'**
  String get aiGigSubtitleAnalysing;

  /// No description provided for @aiGigOverlayUnderstanding.
  ///
  /// In en, this message translates to:
  /// **'Understanding your task...'**
  String get aiGigOverlayUnderstanding;

  /// No description provided for @aiGigOverlaySpottingDetails.
  ///
  /// In en, this message translates to:
  /// **'Spotting service details...'**
  String get aiGigOverlaySpottingDetails;

  /// No description provided for @aiGigOverlayPreparingDraft.
  ///
  /// In en, this message translates to:
  /// **'Preparing a clear gig draft...'**
  String get aiGigOverlayPreparingDraft;

  /// No description provided for @aiGigOverlayCheckingContext.
  ///
  /// In en, this message translates to:
  /// **'Checking useful service context...'**
  String get aiGigOverlayCheckingContext;

  /// No description provided for @aiAnalysisMayTakeMoments.
  ///
  /// In en, this message translates to:
  /// **'This may take a few moments.'**
  String get aiAnalysisMayTakeMoments;

  /// No description provided for @aiGigTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Tip: Clear details help.'**
  String get aiGigTipTitle;

  /// No description provided for @aiGigTipBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll suggest a title, description, and useful service info.'**
  String get aiGigTipBody;

  /// No description provided for @aiPostTitle.
  ///
  /// In en, this message translates to:
  /// **'Getting your post ready'**
  String get aiPostTitle;

  /// No description provided for @aiPostSubtitleExporting.
  ///
  /// In en, this message translates to:
  /// **'We\'re preparing your video for smart suggestions.'**
  String get aiPostSubtitleExporting;

  /// No description provided for @aiPostSubtitleAnalysing.
  ///
  /// In en, this message translates to:
  /// **'We\'re reading your video to suggest a caption, topics, and audio details.'**
  String get aiPostSubtitleAnalysing;

  /// No description provided for @aiPostOverlayReadingScene.
  ///
  /// In en, this message translates to:
  /// **'Reading the scene...'**
  String get aiPostOverlayReadingScene;

  /// No description provided for @aiPostOverlayCaptionIdeas.
  ///
  /// In en, this message translates to:
  /// **'Finding caption ideas...'**
  String get aiPostOverlayCaptionIdeas;

  /// No description provided for @aiPostOverlayListeningSpeech.
  ///
  /// In en, this message translates to:
  /// **'Listening for speech...'**
  String get aiPostOverlayListeningSpeech;

  /// No description provided for @aiPostOverlayPickingTags.
  ///
  /// In en, this message translates to:
  /// **'Picking useful tags...'**
  String get aiPostOverlayPickingTags;

  /// No description provided for @aiPostTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Tip: Better context, better post.'**
  String get aiPostTipTitle;

  /// No description provided for @aiPostTipBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll help with caption ideas, topics, and language hints.'**
  String get aiPostTipBody;

  /// No description provided for @backToEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Go back to editor?'**
  String get backToEditorTitle;

  /// No description provided for @backToEditorPreparingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your video is still being prepared. If you go back now, we will stop this step and you will need to prepare the video again before posting.'**
  String get backToEditorPreparingMessage;

  /// No description provided for @backToEditorExportErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'The video did not finish preparing. You can stay here and try again, or go back to edit your video.'**
  String get backToEditorExportErrorMessage;

  /// No description provided for @backToEditorReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your video is ready for posting. Going back will discard this prepared version, so you will need to prepare it again after editing.'**
  String get backToEditorReadyMessage;

  /// No description provided for @backToEditorNotReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your video is not ready yet. Going back will return you to the editor, and you will need to prepare it again before posting.'**
  String get backToEditorNotReadyMessage;

  /// No description provided for @stayHere.
  ///
  /// In en, this message translates to:
  /// **'Stay here'**
  String get stayHere;

  /// No description provided for @stopAndGoBack.
  ///
  /// In en, this message translates to:
  /// **'Stop and go back'**
  String get stopAndGoBack;

  /// No description provided for @keepEditingPost.
  ///
  /// In en, this message translates to:
  /// **'Keep editing post'**
  String get keepEditingPost;

  /// No description provided for @couldNotStartKeepAppOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not start. Please keep the app open and try again.'**
  String get couldNotStartKeepAppOpen;

  /// No description provided for @couldNotFinishPreparingVideoTryAgain.
  ///
  /// In en, this message translates to:
  /// **'We could not finish preparing your video. Please try again.'**
  String get couldNotFinishPreparingVideoTryAgain;

  /// No description provided for @aiSuggestionsApplied.
  ///
  /// In en, this message translates to:
  /// **'AI suggestions applied. You can edit everything before posting.'**
  String get aiSuggestionsApplied;

  /// No description provided for @aiPreparingGigPostSuggestions.
  ///
  /// In en, this message translates to:
  /// **'AI is preparing suggestions for this request.'**
  String get aiPreparingGigPostSuggestions;

  /// No description provided for @aiPreparingPostSuggestions.
  ///
  /// In en, this message translates to:
  /// **'AI is preparing suggestions for this post.'**
  String get aiPreparingPostSuggestions;

  /// No description provided for @aiAnalysed.
  ///
  /// In en, this message translates to:
  /// **'AI analysed'**
  String get aiAnalysed;

  /// No description provided for @estimatedAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated amount'**
  String get estimatedAmountLabel;

  /// No description provided for @aiSuggestsAmount.
  ///
  /// In en, this message translates to:
  /// **'AI suggests {amount}'**
  String aiSuggestsAmount(String amount);

  /// No description provided for @chooseUrgency.
  ///
  /// In en, this message translates to:
  /// **'Choose Urgency'**
  String get chooseUrgency;

  /// No description provided for @postAction.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get postAction;

  /// No description provided for @publicPostsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} public posts'**
  String publicPostsCount(int count);

  /// No description provided for @couldNotResolveMentions.
  ///
  /// In en, this message translates to:
  /// **'Could not resolve: {mentions}'**
  String couldNotResolveMentions(String mentions);

  /// Validation message for mention count limit.
  ///
  /// In en, this message translates to:
  /// **'You can mention up to {count} people.'**
  String mentionMaxCountError(int count);

  /// No description provided for @couldNotVerifyVideoLength.
  ///
  /// In en, this message translates to:
  /// **'Could not verify video length. Please reopen the editor and try again.'**
  String get couldNotVerifyVideoLength;

  /// No description provided for @changeCover.
  ///
  /// In en, this message translates to:
  /// **'Change cover'**
  String get changeCover;

  /// No description provided for @gigTitleHint.
  ///
  /// In en, this message translates to:
  /// **'eg. Kitchen sink repair'**
  String get gigTitleHint;

  /// No description provided for @gigDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem briefly'**
  String get gigDescriptionHint;

  /// No description provided for @gigTimelineHint.
  ///
  /// In en, this message translates to:
  /// **'eg. 2 days or 4 hours'**
  String get gigTimelineHint;

  /// No description provided for @cannotRemoveLastClip.
  ///
  /// In en, this message translates to:
  /// **'Cannot remove the last clip.'**
  String get cannotRemoveLastClip;

  /// No description provided for @splitPlayheadInsideSegment.
  ///
  /// In en, this message translates to:
  /// **'Move playhead inside selected segment to split.'**
  String get splitPlayheadInsideSegment;

  /// No description provided for @trimWithTimelineHandles.
  ///
  /// In en, this message translates to:
  /// **'Use the white handles on the timeline to trim.'**
  String get trimWithTimelineHandles;

  /// No description provided for @splitComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Split coming soon'**
  String get splitComingSoon;

  /// No description provided for @reorderSingleClipUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Reorder is not available with a single clip.'**
  String get reorderSingleClipUnavailable;

  /// No description provided for @addVideoFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a video first'**
  String get addVideoFirst;

  /// No description provided for @preparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing...'**
  String get preparing;

  /// No description provided for @exitEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit editor?'**
  String get exitEditorTitle;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @videoTooLongTitle.
  ///
  /// In en, this message translates to:
  /// **'Video is too long'**
  String get videoTooLongTitle;

  /// No description provided for @maximumOverlayLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Maximum overlay limit reached'**
  String get maximumOverlayLimitReached;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @videoEditorTypeSomethingHint.
  ///
  /// In en, this message translates to:
  /// **'Type something...'**
  String get videoEditorTypeSomethingHint;

  /// No description provided for @videoEditorTrimTitle.
  ///
  /// In en, this message translates to:
  /// **'Trim'**
  String get videoEditorTrimTitle;

  /// No description provided for @videoEditorYourDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Your device'**
  String get videoEditorYourDeviceTitle;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @gigOfferReceivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Gig offer received'**
  String get gigOfferReceivedTitle;

  /// No description provided for @cancelGigReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Please briefly describe your reason here...'**
  String get cancelGigReasonHint;

  /// No description provided for @typeMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeMessageHint;

  /// No description provided for @addCaptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add a caption...'**
  String get addCaptionHint;

  /// No description provided for @failedToLoadVideoWithError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load video: {error}'**
  String failedToLoadVideoWithError(String error);

  /// No description provided for @noMedia.
  ///
  /// In en, this message translates to:
  /// **'No media'**
  String get noMedia;

  /// No description provided for @discardRecordingTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard recording?'**
  String get discardRecordingTitle;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @failedToOpenFileWithError.
  ///
  /// In en, this message translates to:
  /// **'Failed to open file: {error}'**
  String failedToOpenFileWithError(String error);

  /// No description provided for @couldNotPrepareMedia.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare media. Please try again.'**
  String get couldNotPrepareMedia;

  /// No description provided for @failedToOpenGalleryWithError.
  ///
  /// In en, this message translates to:
  /// **'Failed to open gallery: {error}'**
  String failedToOpenGalleryWithError(String error);

  /// No description provided for @uploadFailedWithError.
  ///
  /// In en, this message translates to:
  /// **'Upload failed: {error}'**
  String uploadFailedWithError(String error);

  /// No description provided for @unsupportedMediaType.
  ///
  /// In en, this message translates to:
  /// **'Unsupported media type'**
  String get unsupportedMediaType;

  /// No description provided for @unsupportedFileTypeWithName.
  ///
  /// In en, this message translates to:
  /// **'Unsupported file type: {fileName}'**
  String unsupportedFileTypeWithName(String fileName);

  /// No description provided for @noGigContextForRating.
  ///
  /// In en, this message translates to:
  /// **'No gig context found for rating'**
  String get noGigContextForRating;

  /// No description provided for @confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed!'**
  String get confirmed;

  /// No description provided for @failedToUpdateLikeWithError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update like: {error}'**
  String failedToUpdateLikeWithError(String error);

  /// No description provided for @failedToUpdateBookmarkWithError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update bookmark: {error}'**
  String failedToUpdateBookmarkWithError(String error);

  /// No description provided for @failedToPostCommentWithError.
  ///
  /// In en, this message translates to:
  /// **'Failed to post comment: {error}'**
  String failedToPostCommentWithError(String error);

  /// No description provided for @failedToUpdateCommentWithError.
  ///
  /// In en, this message translates to:
  /// **'Failed to update comment: {error}'**
  String failedToUpdateCommentWithError(String error);

  /// No description provided for @failedToDeleteCommentWithError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete comment: {error}'**
  String failedToDeleteCommentWithError(String error);

  /// No description provided for @videoReportedThanks.
  ///
  /// In en, this message translates to:
  /// **'Video reported. Thank you.'**
  String get videoReportedThanks;

  /// No description provided for @commentReportedThanks.
  ///
  /// In en, this message translates to:
  /// **'Comment reported. Thank you.'**
  String get commentReportedThanks;

  /// No description provided for @failedToFollowWithError.
  ///
  /// In en, this message translates to:
  /// **'Failed to follow: {error}'**
  String failedToFollowWithError(String error);

  /// No description provided for @failedToUnfollowWithError.
  ///
  /// In en, this message translates to:
  /// **'Failed to unfollow: {error}'**
  String failedToUnfollowWithError(String error);

  /// No description provided for @errorNoImagePath.
  ///
  /// In en, this message translates to:
  /// **'Error: No image path'**
  String get errorNoImagePath;

  /// No description provided for @addHashtagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Add hashtags'**
  String get addHashtagsLabel;

  /// No description provided for @allReviews.
  ///
  /// In en, this message translates to:
  /// **'All reviews'**
  String get allReviews;

  /// No description provided for @deleteAccountCleanupBody.
  ///
  /// In en, this message translates to:
  /// **'Your profile, posts, reviews, messages, and saved activity will be removed after the grace period.'**
  String get deleteAccountCleanupBody;

  /// No description provided for @deleteAccountCleanupTitle.
  ///
  /// In en, this message translates to:
  /// **'What gets deleted'**
  String get deleteAccountCleanupTitle;

  /// No description provided for @deleteAccountConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'This schedules account deletion after a 30-day grace period. You can cancel before then.'**
  String get deleteAccountConfirmationMessage;

  /// No description provided for @deleteAccountGracePeriodBody.
  ///
  /// In en, this message translates to:
  /// **'For the next 30 days, your account can be restored if you sign back in and cancel deletion.'**
  String get deleteAccountGracePeriodBody;

  /// No description provided for @deleteAccountGracePeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'30-day grace period'**
  String get deleteAccountGracePeriodTitle;

  /// No description provided for @deleteAccountNewAccountBody.
  ///
  /// In en, this message translates to:
  /// **'After deletion finishes, you can create a new ViHi account with the same phone number.'**
  String get deleteAccountNewAccountBody;

  /// No description provided for @deleteAccountNewAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Starting again'**
  String get deleteAccountNewAccountTitle;

  /// No description provided for @deleteAccountScheduling.
  ///
  /// In en, this message translates to:
  /// **'Scheduling deletion...'**
  String get deleteAccountScheduling;

  /// No description provided for @deleteAccountSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to delete your account.'**
  String get deleteAccountSignInAgain;

  /// No description provided for @deleteAccountStartError.
  ///
  /// In en, this message translates to:
  /// **'Unable to start account deletion. Please try again.'**
  String get deleteAccountStartError;

  /// No description provided for @deleteAccountWarningBody.
  ///
  /// In en, this message translates to:
  /// **'This action will remove your account after the grace period. You can cancel deletion before it completes.'**
  String get deleteAccountWarningBody;

  /// No description provided for @deleteAccountWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you delete'**
  String get deleteAccountWarningTitle;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @descriptionMaxLengthError.
  ///
  /// In en, this message translates to:
  /// **'Description must be {maxLength} characters or less.'**
  String descriptionMaxLengthError(int maxLength);

  /// No description provided for @editGigPost.
  ///
  /// In en, this message translates to:
  /// **'Edit gig'**
  String get editGigPost;

  /// No description provided for @estimatedDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated duration'**
  String get estimatedDurationLabel;

  /// No description provided for @generatedWithAi.
  ///
  /// In en, this message translates to:
  /// **'Generated with AI'**
  String get generatedWithAi;

  /// No description provided for @gigCurrencyCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose a currency for this gig.'**
  String get gigCurrencyCodeInvalid;

  /// No description provided for @gigEstimatedAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid estimated amount for this gig.'**
  String get gigEstimatedAmountInvalid;

  /// No description provided for @gigEstimatedDurationMaxLengthError.
  ///
  /// In en, this message translates to:
  /// **'Estimated duration must be {maxLength} characters or less.'**
  String gigEstimatedDurationMaxLengthError(int maxLength);

  /// No description provided for @gigTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Gig title'**
  String get gigTitleLabel;

  /// No description provided for @gigTitleMaxLengthError.
  ///
  /// In en, this message translates to:
  /// **'Gig title must be {maxLength} characters or less.'**
  String gigTitleMaxLengthError(int maxLength);

  /// No description provided for @gigTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Gig type'**
  String get gigTypeLabel;

  /// No description provided for @gigTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a gig type.'**
  String get gigTypeRequired;

  /// No description provided for @eventCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get eventCategoryLabel;

  /// No description provided for @eventCategoryMakeup.
  ///
  /// In en, this message translates to:
  /// **'Makeup'**
  String get eventCategoryMakeup;

  /// No description provided for @eventCategoryDecor.
  ///
  /// In en, this message translates to:
  /// **'Décor'**
  String get eventCategoryDecor;

  /// No description provided for @eventCategoryRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a category for your event.'**
  String get eventCategoryRequired;

  /// No description provided for @eventTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Event type'**
  String get eventTypeLabel;

  /// No description provided for @eventTypeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Wedding, Birthday, Reception'**
  String get eventTypeHint;

  /// No description provided for @eventDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Event date'**
  String get eventDateLabel;

  /// No description provided for @eventDateHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get eventDateHint;

  /// No description provided for @eventDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the date of your event.'**
  String get eventDateRequired;

  /// No description provided for @budgetRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Budget range'**
  String get budgetRangeLabel;

  /// No description provided for @budgetMinHint.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get budgetMinHint;

  /// No description provided for @budgetMaxHint.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get budgetMaxHint;

  /// No description provided for @budgetMinInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid minimum budget greater than 0.'**
  String get budgetMinInvalid;

  /// No description provided for @budgetMaxInvalid.
  ///
  /// In en, this message translates to:
  /// **'Maximum budget must be greater than or equal to the minimum.'**
  String get budgetMaxInvalid;

  /// No description provided for @hashtagMaxCountError.
  ///
  /// In en, this message translates to:
  /// **'Add up to {maxCount} hashtags.'**
  String hashtagMaxCountError(int maxCount);

  /// No description provided for @hashtagMaxLengthError.
  ///
  /// In en, this message translates to:
  /// **'Each hashtag must be {maxLength} characters or less.'**
  String hashtagMaxLengthError(int maxLength);

  /// No description provided for @highPriority.
  ///
  /// In en, this message translates to:
  /// **'High priority'**
  String get highPriority;

  /// No description provided for @hybrid.
  ///
  /// In en, this message translates to:
  /// **'Hybrid'**
  String get hybrid;

  /// No description provided for @newGigPost.
  ///
  /// In en, this message translates to:
  /// **'New gig'**
  String get newGigPost;

  /// No description provided for @onsite.
  ///
  /// In en, this message translates to:
  /// **'On-site'**
  String get onsite;

  /// No description provided for @phoneEnterDigitRange.
  ///
  /// In en, this message translates to:
  /// **'Enter {minLength}-{maxLength} digits'**
  String phoneEnterDigitRange(int minLength, int maxLength);

  /// No description provided for @phoneEnterDigits.
  ///
  /// In en, this message translates to:
  /// **'Enter {count} digits'**
  String phoneEnterDigits(int count);

  /// No description provided for @phoneEnterMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number'**
  String get phoneEnterMobileNumber;

  /// No description provided for @pleaseAddGigTitle.
  ///
  /// In en, this message translates to:
  /// **'Please add a gig title.'**
  String get pleaseAddGigTitle;

  /// No description provided for @postDurationOverLimit.
  ///
  /// In en, this message translates to:
  /// **'This post is {duration} over the duration limit.'**
  String postDurationOverLimit(String duration);

  /// No description provided for @profileNoGigsDoneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Completed work will appear here.'**
  String get profileNoGigsDoneSubtitle;

  /// No description provided for @profileNoGigsDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No completed gigs yet'**
  String get profileNoGigsDoneTitle;

  /// No description provided for @profileNoGigsPostedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Gigs you post will appear here.'**
  String get profileNoGigsPostedSubtitle;

  /// No description provided for @profileNoGigsPostedTitle.
  ///
  /// In en, this message translates to:
  /// **'No gigs posted yet'**
  String get profileNoGigsPostedTitle;

  /// No description provided for @profileNoSavedVideosSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Videos you save will appear here.'**
  String get profileNoSavedVideosSubtitle;

  /// No description provided for @profileNoSavedVideosTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved videos yet'**
  String get profileNoSavedVideosTitle;

  /// No description provided for @profileNoVideosSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Posts from this profile will appear here.'**
  String get profileNoVideosSubtitle;

  /// No description provided for @profileNoVideosTitle.
  ///
  /// In en, this message translates to:
  /// **'No videos yet'**
  String get profileNoVideosTitle;

  /// No description provided for @ratingSummaryLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load rating summary.'**
  String get ratingSummaryLoadError;

  /// No description provided for @recordOwnNarration.
  ///
  /// In en, this message translates to:
  /// **'Record your own narration'**
  String get recordOwnNarration;

  /// No description provided for @regular.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get regular;

  /// No description provided for @reviewDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete review. Please try again.'**
  String get reviewDeleteFailed;

  /// No description provided for @reviewDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This review will be permanently deleted.'**
  String get reviewDeleteMessage;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signingOut.
  ///
  /// In en, this message translates to:
  /// **'Signing out...'**
  String get signingOut;

  /// No description provided for @thisPost.
  ///
  /// In en, this message translates to:
  /// **'this post'**
  String get thisPost;

  /// No description provided for @thisPostUpdate.
  ///
  /// In en, this message translates to:
  /// **'this post update'**
  String get thisPostUpdate;

  /// No description provided for @usingLocation.
  ///
  /// In en, this message translates to:
  /// **'Using {label}'**
  String usingLocation(String label);

  /// No description provided for @locationDetectAreaForContext.
  ///
  /// In en, this message translates to:
  /// **'We need to detect an area for {contextLabel}.'**
  String locationDetectAreaForContext(String contextLabel);

  /// No description provided for @locatingYourArea.
  ///
  /// In en, this message translates to:
  /// **'Locating your area...'**
  String get locatingYourArea;

  /// No description provided for @addLocation.
  ///
  /// In en, this message translates to:
  /// **'Add location'**
  String get addLocation;

  /// No description provided for @detectedAreaOldHelper.
  ///
  /// In en, this message translates to:
  /// **'Detected area is a little old. You can keep it or refine it on the map.'**
  String get detectedAreaOldHelper;

  /// No description provided for @locationBroadHelper.
  ///
  /// In en, this message translates to:
  /// **'Location may be broad. You can keep this area or refine it on the map.'**
  String get locationBroadHelper;

  /// No description provided for @detectedAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Detected area'**
  String get detectedAreaLabel;

  /// No description provided for @detectedAreaOldTitle.
  ///
  /// In en, this message translates to:
  /// **'Detected area is a little old'**
  String get detectedAreaOldTitle;

  /// No description provided for @locationMayBeBroadTitle.
  ///
  /// In en, this message translates to:
  /// **'Location may be broad'**
  String get locationMayBeBroadTitle;

  /// No description provided for @detectedAreaOldMessage.
  ///
  /// In en, this message translates to:
  /// **'We found {label}, but the location fix is a little old. You can keep it or refine it on the map.'**
  String detectedAreaOldMessage(String label);

  /// No description provided for @approximateRadius.
  ///
  /// In en, this message translates to:
  /// **'Approx. {radius} radius'**
  String approximateRadius(String radius);

  /// No description provided for @locationMayBeBroadMessage.
  ///
  /// In en, this message translates to:
  /// **'We detected {label}, but the location is still a little broad. You can keep this area or refine it on the map.'**
  String locationMayBeBroadMessage(String label);

  /// No description provided for @approximateLocationWarning.
  ///
  /// In en, this message translates to:
  /// **'Your phone is currently sharing approximate location, so this area can be wider than usual.'**
  String get approximateLocationWarning;

  /// No description provided for @bestQuoteAmount.
  ///
  /// In en, this message translates to:
  /// **'Best quote: {amount}'**
  String bestQuoteAmount(String amount);

  /// No description provided for @completedGigsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} gigs completed'**
  String completedGigsCount(int count);

  /// No description provided for @uploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed'**
  String get uploadFailed;

  /// No description provided for @confirmContinueMessage.
  ///
  /// In en, this message translates to:
  /// **'Do you want to continue?'**
  String get confirmContinueMessage;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @cancelGigQuestion.
  ///
  /// In en, this message translates to:
  /// **'Why are you cancelling this gig?'**
  String get cancelGigQuestion;

  /// No description provided for @keepGig.
  ///
  /// In en, this message translates to:
  /// **'Keep gig'**
  String get keepGig;

  /// No description provided for @cancelGigOtherReason.
  ///
  /// In en, this message translates to:
  /// **'Other reason'**
  String get cancelGigOtherReason;

  /// No description provided for @cancelGigReasonResolved.
  ///
  /// In en, this message translates to:
  /// **'Issue resolved / gig no longer needed'**
  String get cancelGigReasonResolved;

  /// No description provided for @cancelGigReasonProviderElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Found a service provider elsewhere'**
  String get cancelGigReasonProviderElsewhere;

  /// No description provided for @cancelGigReasonProviderNotResponding.
  ///
  /// In en, this message translates to:
  /// **'Provider is not responding'**
  String get cancelGigReasonProviderNotResponding;

  /// No description provided for @cancelGigReasonProviderLate.
  ///
  /// In en, this message translates to:
  /// **'Provider is late / delayed'**
  String get cancelGigReasonProviderLate;

  /// No description provided for @cancelGigReasonPlansChanged.
  ///
  /// In en, this message translates to:
  /// **'Change in plans'**
  String get cancelGigReasonPlansChanged;

  /// No description provided for @cancelGigReasonBudgetIssue.
  ///
  /// In en, this message translates to:
  /// **'Price or budget issue'**
  String get cancelGigReasonBudgetIssue;

  /// No description provided for @discardRecordingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your current recording will be deleted and won\'t be sent.'**
  String get discardRecordingMessage;

  /// No description provided for @gigOfferReceivedMessage.
  ///
  /// In en, this message translates to:
  /// **'You have received a gig offer for \"{gigTitle}\".\nBudget: {budget}\n\nDo you want to accept this offer?'**
  String gigOfferReceivedMessage(String gigTitle, String budget);

  /// No description provided for @exitEditorProcessingMessage.
  ///
  /// In en, this message translates to:
  /// **'Processing is in progress. If you leave now, export will stop and changes will be discarded.'**
  String get exitEditorProcessingMessage;

  /// No description provided for @exitEditorDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'If you leave now, your editor changes will be discarded.'**
  String get exitEditorDiscardMessage;

  /// No description provided for @videoTooLongMessage.
  ///
  /// In en, this message translates to:
  /// **'Your video is longer than {seconds} seconds. Please trim it to continue.'**
  String videoTooLongMessage(int seconds);

  /// No description provided for @videoEditorDragHandlesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Drag the handles on the timeline'**
  String get videoEditorDragHandlesSubtitle;

  /// No description provided for @textStylePresetNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get textStylePresetNone;

  /// No description provided for @textStylePresetHardShadow.
  ///
  /// In en, this message translates to:
  /// **'Hard Shadow'**
  String get textStylePresetHardShadow;

  /// No description provided for @textStylePresetNeon.
  ///
  /// In en, this message translates to:
  /// **'Neon'**
  String get textStylePresetNeon;

  /// No description provided for @textStylePresetShimmer.
  ///
  /// In en, this message translates to:
  /// **'Shimmer'**
  String get textStylePresetShimmer;

  /// No description provided for @textStylePresetHalo.
  ///
  /// In en, this message translates to:
  /// **'Halo'**
  String get textStylePresetHalo;

  /// No description provided for @textStylePresetBlockOffset.
  ///
  /// In en, this message translates to:
  /// **'Block Offset'**
  String get textStylePresetBlockOffset;

  /// No description provided for @filterPresetNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get filterPresetNone;

  /// No description provided for @filterPresetVintage.
  ///
  /// In en, this message translates to:
  /// **'Vintage'**
  String get filterPresetVintage;

  /// No description provided for @filterPresetBlackAndWhite.
  ///
  /// In en, this message translates to:
  /// **'B&W'**
  String get filterPresetBlackAndWhite;

  /// No description provided for @filterPresetVivid.
  ///
  /// In en, this message translates to:
  /// **'Vivid'**
  String get filterPresetVivid;

  /// No description provided for @filterPresetWarm.
  ///
  /// In en, this message translates to:
  /// **'Warm'**
  String get filterPresetWarm;

  /// No description provided for @filterPresetCool.
  ///
  /// In en, this message translates to:
  /// **'Cool'**
  String get filterPresetCool;

  /// No description provided for @splashHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Got a task?\nShoot a video'**
  String get splashHeroTitle;

  /// No description provided for @splashStartupSlowTitle.
  ///
  /// In en, this message translates to:
  /// **'ViHi is taking too long to start'**
  String get splashStartupSlowTitle;

  /// No description provided for @splashStartupSlowMessage.
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection and try again. If it still gets stuck, close and reopen the app.'**
  String get splashStartupSlowMessage;

  /// No description provided for @closeApp.
  ///
  /// In en, this message translates to:
  /// **'Close app'**
  String get closeApp;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @chatUploadStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start upload. Please keep the app open and retry.'**
  String get chatUploadStartFailed;

  /// No description provided for @chooseDocument.
  ///
  /// In en, this message translates to:
  /// **'Choose document'**
  String get chooseDocument;

  /// No description provided for @chooseFromFiles.
  ///
  /// In en, this message translates to:
  /// **'Choose from files'**
  String get chooseFromFiles;

  /// No description provided for @choosePhotoOrVideo.
  ///
  /// In en, this message translates to:
  /// **'Choose photo or video'**
  String get choosePhotoOrVideo;

  /// No description provided for @messageSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Message failed to send'**
  String get messageSendFailed;

  /// No description provided for @gigContextUnavailable.
  ///
  /// In en, this message translates to:
  /// **'gig context is unavailable'**
  String get gigContextUnavailable;

  /// No description provided for @startConversation.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation'**
  String get startConversation;

  /// No description provided for @unreadMessages.
  ///
  /// In en, this message translates to:
  /// **'Unread messages'**
  String get unreadMessages;

  /// No description provided for @sendingMediaProgress.
  ///
  /// In en, this message translates to:
  /// **'Sending {current} of {total}'**
  String sendingMediaProgress(int current, int total);

  /// No description provided for @quickChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick chat'**
  String get quickChatTitle;

  /// No description provided for @quickChatReachedLocation.
  ///
  /// In en, this message translates to:
  /// **'I have reached the location'**
  String get quickChatReachedLocation;

  /// No description provided for @quickChatWhenShouldArrive.
  ///
  /// In en, this message translates to:
  /// **'When should I arrive?'**
  String get quickChatWhenShouldArrive;

  /// No description provided for @quickChatShareExactAddress.
  ///
  /// In en, this message translates to:
  /// **'Please share the exact address'**
  String get quickChatShareExactAddress;

  /// No description provided for @quickChatCanYouFixSink.
  ///
  /// In en, this message translates to:
  /// **'Can you fix my sink?'**
  String get quickChatCanYouFixSink;

  /// No description provided for @quickChatCanYouComeTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Can you come tomorrow?'**
  String get quickChatCanYouComeTomorrow;

  /// No description provided for @quickChatSimilarWorkBefore.
  ///
  /// In en, this message translates to:
  /// **'Have you done similar work before?'**
  String get quickChatSimilarWorkBefore;

  /// No description provided for @sendCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Send current location'**
  String get sendCurrentLocation;

  /// No description provided for @scheduleTiming.
  ///
  /// In en, this message translates to:
  /// **'Schedule timing'**
  String get scheduleTiming;

  /// No description provided for @gigInProgress.
  ///
  /// In en, this message translates to:
  /// **'gig in progress'**
  String get gigInProgress;

  /// No description provided for @gigStartPending.
  ///
  /// In en, this message translates to:
  /// **'gig start pending'**
  String get gigStartPending;

  /// No description provided for @chatBannerDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Details unavailable'**
  String get chatBannerDetailsUnavailable;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @connectionRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'You and this user are not connected through any active gig on the platform.'**
  String get connectionRequestMessage;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @scheduledArrival.
  ///
  /// In en, this message translates to:
  /// **'Scheduled arrival'**
  String get scheduledArrival;

  /// No description provided for @yesConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, confirm'**
  String get yesConfirm;

  /// No description provided for @changeTime.
  ///
  /// In en, this message translates to:
  /// **'Change time'**
  String get changeTime;

  /// No description provided for @selectDateTime.
  ///
  /// In en, this message translates to:
  /// **'Select date and time'**
  String get selectDateTime;

  /// No description provided for @scheduleDialogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a suitable time and date for the gig'**
  String get scheduleDialogSubtitle;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @setScheduleAction.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get setScheduleAction;

  /// No description provided for @openCamera.
  ///
  /// In en, this message translates to:
  /// **'Open camera'**
  String get openCamera;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @file.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get file;

  /// No description provided for @couldNotLoadConversations.
  ///
  /// In en, this message translates to:
  /// **'Could not load conversations'**
  String get couldNotLoadConversations;

  /// No description provided for @gigCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Request posted successfully.'**
  String get gigCreatedSuccessfully;

  /// No description provided for @gigCreationRetryFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to retry gig creation.'**
  String get gigCreationRetryFailed;

  /// No description provided for @unableToLoadSharedVideos.
  ///
  /// In en, this message translates to:
  /// **'Unable to load more shared videos'**
  String get unableToLoadSharedVideos;

  /// No description provided for @sharedListSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Shared list sync failed'**
  String get sharedListSyncFailed;

  /// No description provided for @trendingHashtags.
  ///
  /// In en, this message translates to:
  /// **'Trending hashtags'**
  String get trendingHashtags;

  /// No description provided for @trendingSearches.
  ///
  /// In en, this message translates to:
  /// **'Trending searches'**
  String get trendingSearches;

  /// No description provided for @tryDifferentSearchTerm.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term.'**
  String get tryDifferentSearchTerm;

  /// No description provided for @useDeviceLocation.
  ///
  /// In en, this message translates to:
  /// **'Use your device location'**
  String get useDeviceLocation;

  /// No description provided for @noNearbyPlacesFound.
  ///
  /// In en, this message translates to:
  /// **'No nearby places found'**
  String get noNearbyPlacesFound;

  /// No description provided for @tryMovingMapOrSearchArea.
  ///
  /// In en, this message translates to:
  /// **'Try moving the map or searching for a different area.'**
  String get tryMovingMapOrSearchArea;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @googleMapsNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Google Maps is not configured.'**
  String get googleMapsNotConfigured;

  /// No description provided for @googleMapsConfigInstructions.
  ///
  /// In en, this message translates to:
  /// **'Add a Google Maps API key and rebuild the app.\n\nAndroid: set GOOGLE_MAPS_ANDROID_API_KEY in .env or android/local.properties.\niOS: set GOOGLE_MAPS_IOS_API_KEY in .env or ios/Flutter/Secrets.xcconfig.'**
  String get googleMapsConfigInstructions;

  /// No description provided for @musicLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Music library'**
  String get musicLibraryTitle;

  /// No description provided for @useAction.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get useAction;

  /// No description provided for @mediaPickerNoAlbumsMessage.
  ///
  /// In en, this message translates to:
  /// **'Albums from your device will show up here.'**
  String get mediaPickerNoAlbumsMessage;

  /// No description provided for @textTool.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get textTool;

  /// No description provided for @editTool.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editTool;

  /// No description provided for @audioTool.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get audioTool;

  /// No description provided for @filterTool.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filterTool;

  /// No description provided for @addClipsTool.
  ///
  /// In en, this message translates to:
  /// **'Add clips'**
  String get addClipsTool;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @quoteSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Your quote is sent!'**
  String get quoteSentTitle;

  /// Confirmation that a quote was sent.
  ///
  /// In en, this message translates to:
  /// **'Your quote of {amount} has been sent to {recipientName} for this gig.'**
  String quoteSentMessage(String amount, String recipientName);

  /// No description provided for @seePost.
  ///
  /// In en, this message translates to:
  /// **'See post'**
  String get seePost;

  /// No description provided for @confirmYourQuote.
  ///
  /// In en, this message translates to:
  /// **'Confirm your quote'**
  String get confirmYourQuote;

  /// No description provided for @quoteConfirmPrefix.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to submit a quote of'**
  String get quoteConfirmPrefix;

  /// No description provided for @quoteConfirmSuffix.
  ///
  /// In en, this message translates to:
  /// **'for this gig?'**
  String get quoteConfirmSuffix;

  /// No description provided for @whatHappensNext.
  ///
  /// In en, this message translates to:
  /// **'What happens next?'**
  String get whatHappensNext;

  /// No description provided for @reportReviewStep.
  ///
  /// In en, this message translates to:
  /// **'Our team reviews your report'**
  String get reportReviewStep;

  /// No description provided for @reportActionStep.
  ///
  /// In en, this message translates to:
  /// **'Action is taken if needed'**
  String get reportActionStep;

  /// No description provided for @linkNotFound.
  ///
  /// In en, this message translates to:
  /// **'Link not found'**
  String get linkNotFound;

  /// No description provided for @reviewSubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Review submitted!'**
  String get reviewSubmittedTitle;

  /// No description provided for @reviewSubmittedMessage.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your feedback. It helps others choose better.'**
  String get reviewSubmittedMessage;

  /// No description provided for @submittedStatus.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get submittedStatus;

  /// No description provided for @noPeopleFound.
  ///
  /// In en, this message translates to:
  /// **'No people found'**
  String get noPeopleFound;

  /// No description provided for @tryDifferentNameOrUsername.
  ///
  /// In en, this message translates to:
  /// **'Try a different name or username.'**
  String get tryDifferentNameOrUsername;

  /// No description provided for @accountDeletionPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Account deletion pending'**
  String get accountDeletionPendingTitle;

  /// Account deletion pending message with scheduled deletion date.
  ///
  /// In en, this message translates to:
  /// **'Your account is scheduled for permanent deletion on {date}. Normal app access is paused during this grace period.'**
  String accountDeletionPendingMessage(String date);

  /// No description provided for @noBlockedAccounts.
  ///
  /// In en, this message translates to:
  /// **'No blocked accounts'**
  String get noBlockedAccounts;

  /// No description provided for @noBlockedAccountsMessage.
  ///
  /// In en, this message translates to:
  /// **'Accounts you block will show up here.'**
  String get noBlockedAccountsMessage;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @quotesPlacedEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t placed any quotes yet. Explore gigs and start quoting!'**
  String get quotesPlacedEmptyMessage;

  /// Button label to chat with a named user.
  ///
  /// In en, this message translates to:
  /// **'Chat with {userName}'**
  String chatWithUser(String userName);

  /// Ratings and reviews count summary.
  ///
  /// In en, this message translates to:
  /// **'Based on {totalRatings} ratings and {totalReviews} reviews'**
  String ratingsReviewsSummary(int totalRatings, int totalReviews);

  /// No description provided for @changeUsername.
  ///
  /// In en, this message translates to:
  /// **'Change username'**
  String get changeUsername;

  /// No description provided for @usernameChangeLimitMessage.
  ///
  /// In en, this message translates to:
  /// **'You can only change your username once every 30 days.'**
  String get usernameChangeLimitMessage;

  /// Date when username can be changed again.
  ///
  /// In en, this message translates to:
  /// **'Next change allowed: {date}'**
  String nextUsernameChangeAllowed(String date);

  /// No description provided for @profileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Profile not found'**
  String get profileNotFound;

  /// No description provided for @quotesReceived.
  ///
  /// In en, this message translates to:
  /// **'Quotes received'**
  String get quotesReceived;

  /// No description provided for @quotesPlaced.
  ///
  /// In en, this message translates to:
  /// **'Quotes placed'**
  String get quotesPlaced;

  /// No description provided for @noReceivedQuotesYet.
  ///
  /// In en, this message translates to:
  /// **'No received quotes yet'**
  String get noReceivedQuotesYet;

  /// No description provided for @quotesFromProfessionalsMessage.
  ///
  /// In en, this message translates to:
  /// **'Quotes from professionals will show up here when they come in.'**
  String get quotesFromProfessionalsMessage;

  /// No description provided for @unableToLoadGig.
  ///
  /// In en, this message translates to:
  /// **'Unable to load gig'**
  String get unableToLoadGig;

  /// No description provided for @sortByNewest.
  ///
  /// In en, this message translates to:
  /// **'Sort by: Newest'**
  String get sortByNewest;

  /// No description provided for @noActiveQuotesYet.
  ///
  /// In en, this message translates to:
  /// **'No active quotes yet'**
  String get noActiveQuotesYet;

  /// No description provided for @couldNotOpenEditor.
  ///
  /// In en, this message translates to:
  /// **'Could not open editor. Please choose a video again.'**
  String get couldNotOpenEditor;

  /// No description provided for @couldNotOpenPostDetails.
  ///
  /// In en, this message translates to:
  /// **'Could not open post details. Please try again.'**
  String get couldNotOpenPostDetails;

  /// Subtitle for reporting a review.
  ///
  /// In en, this message translates to:
  /// **'Tell us what feels wrong about {reviewerName}\'s review.'**
  String reportReviewSubtitle(String reviewerName);

  /// No description provided for @addCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Add a comment...'**
  String get addCommentHint;

  /// No description provided for @startConversationFirstComment.
  ///
  /// In en, this message translates to:
  /// **'Start the conversation by leaving the first comment.'**
  String get startConversationFirstComment;

  /// No description provided for @videoPlayerNoVideosTitle.
  ///
  /// In en, this message translates to:
  /// **'No videos yet'**
  String get videoPlayerNoVideosTitle;

  /// No description provided for @videoPlayerNoVideosMessage.
  ///
  /// In en, this message translates to:
  /// **'Check back later or follow people to see their posts.'**
  String get videoPlayerNoVideosMessage;

  /// No description provided for @videoPlayerFeedLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load feed'**
  String get videoPlayerFeedLoadErrorTitle;

  /// No description provided for @findingMoreVideos.
  ///
  /// In en, this message translates to:
  /// **'Finding more videos...'**
  String get findingMoreVideos;

  /// Posting progress text with username.
  ///
  /// In en, this message translates to:
  /// **'Posting to @{username}'**
  String postingToUser(String username);

  /// No description provided for @replaceVideo.
  ///
  /// In en, this message translates to:
  /// **'Replace video'**
  String get replaceVideo;

  /// No description provided for @trimBeforeAddingClip.
  ///
  /// In en, this message translates to:
  /// **'Trim to 60s before adding another clip.'**
  String get trimBeforeAddingClip;

  /// No description provided for @videoLimitReachedAddClip.
  ///
  /// In en, this message translates to:
  /// **'You have reached the 60s limit. Trim or delete to add another clip.'**
  String get videoLimitReachedAddClip;

  /// No description provided for @editClips.
  ///
  /// In en, this message translates to:
  /// **'Edit clips'**
  String get editClips;

  /// No description provided for @exploreAudio.
  ///
  /// In en, this message translates to:
  /// **'Explore audio'**
  String get exploreAudio;

  /// No description provided for @tapToBrowse.
  ///
  /// In en, this message translates to:
  /// **'Tap to browse'**
  String get tapToBrowse;

  /// No description provided for @swipeUpToEdit.
  ///
  /// In en, this message translates to:
  /// **'Swipe up to edit'**
  String get swipeUpToEdit;

  /// No description provided for @timelineTrimHint.
  ///
  /// In en, this message translates to:
  /// **'Tap on a track to trim. Pinch to zoom.'**
  String get timelineTrimHint;

  /// No description provided for @editorTooltipPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get editorTooltipPlay;

  /// No description provided for @editorTooltipPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get editorTooltipPause;

  /// No description provided for @editorTooltipUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get editorTooltipUndo;

  /// No description provided for @editorTooltipRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get editorTooltipRedo;

  /// No description provided for @editorTooltipClose.
  ///
  /// In en, this message translates to:
  /// **'Close editor'**
  String get editorTooltipClose;

  /// No description provided for @editorTooltipCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse preview'**
  String get editorTooltipCollapse;

  /// No description provided for @editorTooltipExport.
  ///
  /// In en, this message translates to:
  /// **'Export video'**
  String get editorTooltipExport;

  /// No description provided for @editorTooltipDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get editorTooltipDelete;

  /// No description provided for @voiceoverTool.
  ///
  /// In en, this message translates to:
  /// **'Voiceover'**
  String get voiceoverTool;

  /// No description provided for @dragToReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get dragToReorder;

  /// No description provided for @addVoiceover.
  ///
  /// In en, this message translates to:
  /// **'Add voiceover'**
  String get addVoiceover;

  /// No description provided for @addText.
  ///
  /// In en, this message translates to:
  /// **'Add text'**
  String get addText;

  /// No description provided for @noVideo.
  ///
  /// In en, this message translates to:
  /// **'No video'**
  String get noVideo;

  /// No description provided for @filtersTool.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersTool;

  /// No description provided for @browseRoyaltyFreeTracks.
  ///
  /// In en, this message translates to:
  /// **'Browse royalty-free tracks'**
  String get browseRoyaltyFreeTracks;

  /// No description provided for @recordVoiceover.
  ///
  /// In en, this message translates to:
  /// **'Record voiceover'**
  String get recordVoiceover;

  /// No description provided for @pickFromDeviceGallery.
  ///
  /// In en, this message translates to:
  /// **'Pick from device gallery'**
  String get pickFromDeviceGallery;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @useRecording.
  ///
  /// In en, this message translates to:
  /// **'Use recording'**
  String get useRecording;

  /// No description provided for @adjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get adjust;

  /// No description provided for @brightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get brightness;

  /// No description provided for @contrast.
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get contrast;

  /// No description provided for @addTool.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addTool;

  /// No description provided for @stickersTool.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get stickersTool;

  /// No description provided for @reorderTool.
  ///
  /// In en, this message translates to:
  /// **'Reorder'**
  String get reorderTool;

  /// No description provided for @captionsTool.
  ///
  /// In en, this message translates to:
  /// **'Captions'**
  String get captionsTool;

  /// No description provided for @drawTool.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get drawTool;

  /// No description provided for @adjustTool.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get adjustTool;

  /// No description provided for @linksTool.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get linksTool;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cropTool.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get cropTool;

  /// No description provided for @splitTool.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get splitTool;

  /// No description provided for @replaceTool.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replaceTool;

  /// No description provided for @currentLocationSection.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocationSection;

  /// No description provided for @defaultAddress.
  ///
  /// In en, this message translates to:
  /// **'Default address'**
  String get defaultAddress;

  /// No description provided for @workRadiusSection.
  ///
  /// In en, this message translates to:
  /// **'Work radius'**
  String get workRadiusSection;

  /// No description provided for @savedAddressesSection.
  ///
  /// In en, this message translates to:
  /// **'Saved addresses'**
  String get savedAddressesSection;

  /// No description provided for @addNew.
  ///
  /// In en, this message translates to:
  /// **'Add new'**
  String get addNew;

  /// No description provided for @work.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get work;

  /// No description provided for @accountSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your account'**
  String get accountSetupTitle;

  /// No description provided for @accountSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Just a couple of details so people know who they are talking to.'**
  String get accountSetupSubtitle;

  /// No description provided for @accountSetupDisplayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get accountSetupDisplayNameLabel;

  /// No description provided for @accountSetupDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get accountSetupDisplayNameHint;

  /// No description provided for @accountSetupDisplayNameHelper.
  ///
  /// In en, this message translates to:
  /// **'This appears on your profile. You can change it later.'**
  String get accountSetupDisplayNameHelper;

  /// No description provided for @accountSetupBirthdayLabel.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get accountSetupBirthdayLabel;

  /// No description provided for @accountSetupBirthdayHelper.
  ///
  /// In en, this message translates to:
  /// **'ViHi uses this to confirm you are old enough to use the app.'**
  String get accountSetupBirthdayHelper;

  /// No description provided for @accountSetupDisplayNameError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your display name.'**
  String get accountSetupDisplayNameError;

  /// No description provided for @accountSetupUsernameError.
  ///
  /// In en, this message translates to:
  /// **'Could not create a username. Please try again.'**
  String get accountSetupUsernameError;

  /// No description provided for @firstUseChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'ViHi makes everyday help easy'**
  String get firstUseChoiceTitle;

  /// No description provided for @firstUseChoiceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Post a short video of the work you need done, or browse nearby work you can do.'**
  String get firstUseChoiceSubtitle;

  /// No description provided for @firstUseGetHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Post a gig'**
  String get firstUseGetHelpTitle;

  /// No description provided for @firstUseGetHelpBody.
  ///
  /// In en, this message translates to:
  /// **'Show the work you need done with a short video. Nearby pros can send offers.'**
  String get firstUseGetHelpBody;

  /// No description provided for @firstUseFindWorkTitle.
  ///
  /// In en, this message translates to:
  /// **'Find work nearby'**
  String get firstUseFindWorkTitle;

  /// No description provided for @firstUseFindWorkBody.
  ///
  /// In en, this message translates to:
  /// **'Browse nearby video tasks, send a quote, and get hired.'**
  String get firstUseFindWorkBody;

  /// No description provided for @firstUseServiceAcRepair.
  ///
  /// In en, this message translates to:
  /// **'AC repair'**
  String get firstUseServiceAcRepair;

  /// No description provided for @firstUseServiceHomeCleaning.
  ///
  /// In en, this message translates to:
  /// **'Home cleaning'**
  String get firstUseServiceHomeCleaning;

  /// No description provided for @firstUseServiceWaterPurifier.
  ///
  /// In en, this message translates to:
  /// **'Water purifier'**
  String get firstUseServiceWaterPurifier;

  /// No description provided for @firstUseClientIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Show the work you need done. Get offers faster.'**
  String get firstUseClientIntroTitle;

  /// No description provided for @firstUseClientIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Record or upload a short video so nearby pros can understand the task and respond clearly.'**
  String get firstUseClientIntroBody;

  /// No description provided for @firstUseClientInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'What happens next'**
  String get firstUseClientInfoTitle;

  /// No description provided for @firstUseClientInfoBody.
  ///
  /// In en, this message translates to:
  /// **'We will help you add details like location, urgency, and budget before you post.'**
  String get firstUseClientInfoBody;

  /// No description provided for @firstUseClientCta.
  ///
  /// In en, this message translates to:
  /// **'Show me around'**
  String get firstUseClientCta;

  /// No description provided for @firstUseProIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Find nearby work you can do'**
  String get firstUseProIntroTitle;

  /// No description provided for @firstUseProIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Watch local video requests, send a clear quote, and chat with people who need help.'**
  String get firstUseProIntroBody;

  /// No description provided for @firstUseProTrustTitle.
  ///
  /// In en, this message translates to:
  /// **'Build trust to get hired faster'**
  String get firstUseProTrustTitle;

  /// No description provided for @firstUseProTrustBody.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile and add work videos later to help people choose you.'**
  String get firstUseProTrustBody;

  /// No description provided for @firstUseProCta.
  ///
  /// In en, this message translates to:
  /// **'Browse requests'**
  String get firstUseProCta;

  /// No description provided for @acceptedChatSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Before the work starts'**
  String get acceptedChatSafetyTitle;

  /// No description provided for @acceptedChatSafetyClientStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Check who you hired'**
  String get acceptedChatSafetyClientStep1Title;

  /// No description provided for @acceptedChatSafetyClientStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Review the pro profile, quote, and chat details before work starts.'**
  String get acceptedChatSafetyClientStep1Body;

  /// No description provided for @acceptedChatSafetyClientStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Pay after the work is done'**
  String get acceptedChatSafetyClientStep2Title;

  /// No description provided for @acceptedChatSafetyClientStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Only transfer money once the job is completed and you are satisfied.'**
  String get acceptedChatSafetyClientStep2Body;

  /// No description provided for @acceptedChatSafetyClientStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Pay only when satisfied'**
  String get acceptedChatSafetyClientStep3Title;

  /// No description provided for @acceptedChatSafetyClientStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Never pay an advance. Share your completion code only after the work is done and you have paid.'**
  String get acceptedChatSafetyClientStep3Body;

  /// No description provided for @acceptedChatSafetyProStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Confirm the job details'**
  String get acceptedChatSafetyProStep1Title;

  /// No description provided for @acceptedChatSafetyProStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Use chat to confirm timing, location, scope, and price before you start.'**
  String get acceptedChatSafetyProStep1Body;

  /// No description provided for @acceptedChatSafetyProStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Complete the work first'**
  String get acceptedChatSafetyProStep2Title;

  /// No description provided for @acceptedChatSafetyProStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Ask for completion confirmation only after the job is done.'**
  String get acceptedChatSafetyProStep2Body;

  /// No description provided for @acceptedChatSafetyProStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Keep everything in ViHi'**
  String get acceptedChatSafetyProStep3Title;

  /// No description provided for @acceptedChatSafetyProStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Use ViHi chat so both sides can track the work clearly.'**
  String get acceptedChatSafetyProStep3Body;

  /// No description provided for @acceptedChatSafetyGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get acceptedChatSafetyGotIt;

  /// No description provided for @createPostHelpMeChoose.
  ///
  /// In en, this message translates to:
  /// **'Help me choose'**
  String get createPostHelpMeChoose;

  /// No description provided for @createPostHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Which one should I choose?'**
  String get createPostHelpTitle;

  /// No description provided for @createPostHelpShareVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Share a video'**
  String get createPostHelpShareVideoTitle;

  /// No description provided for @createPostHelpShareVideoBody.
  ///
  /// In en, this message translates to:
  /// **'Use this for updates, work samples, tips, or regular videos. People can watch, like, comment, and share.'**
  String get createPostHelpShareVideoBody;

  /// No description provided for @createPostHelpShareVideoExamples.
  ///
  /// In en, this message translates to:
  /// **'A quick repair tip, a work sample, a before-and-after, or a regular update.'**
  String get createPostHelpShareVideoExamples;

  /// No description provided for @createPostHelpRequestHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Post your event request'**
  String get createPostHelpRequestHelpTitle;

  /// No description provided for @createPostHelpRequestHelpBody.
  ///
  /// In en, this message translates to:
  /// **'Use this when you\'re planning an event. Nearby pros can send quotes, chat with you, and you can choose who to book.'**
  String get createPostHelpRequestHelpBody;

  /// No description provided for @createPostHelpRequestHelpExamples.
  ///
  /// In en, this message translates to:
  /// **'Bridal makeup for a wedding, stage décor for a birthday, mehndi setup, or any celebration you\'re planning.'**
  String get createPostHelpRequestHelpExamples;

  /// No description provided for @createPostHelpExamplesLabel.
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get createPostHelpExamplesLabel;

  /// No description provided for @firstUseFeedClientNudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to post a task?'**
  String get firstUseFeedClientNudgeTitle;

  /// No description provided for @firstUseFeedClientNudgeBody.
  ///
  /// In en, this message translates to:
  /// **'Tap plus to post a short video task. Nearby pros can send offers.'**
  String get firstUseFeedClientNudgeBody;

  /// No description provided for @firstUseFeedClientNudgeCta.
  ///
  /// In en, this message translates to:
  /// **'Post a task'**
  String get firstUseFeedClientNudgeCta;

  /// No description provided for @firstUseFeedProNudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Find work from the feed'**
  String get firstUseFeedProNudgeTitle;

  /// No description provided for @firstUseFeedProNudgeBody.
  ///
  /// In en, this message translates to:
  /// **'Watch requests, tap Quote when the work fits, and track sent quotes from My Quotes.'**
  String get firstUseFeedProNudgeBody;

  /// No description provided for @firstUseCoachStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String firstUseCoachStepOf(int current, int total);

  /// No description provided for @firstUseCoachGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get firstUseCoachGotIt;

  /// No description provided for @firstUseCoachClientPostTitle.
  ///
  /// In en, this message translates to:
  /// **'Post a task'**
  String get firstUseCoachClientPostTitle;

  /// No description provided for @firstUseCoachClientPostBody.
  ///
  /// In en, this message translates to:
  /// **'Tap plus when you need work done. Choose Post a task and share a short video for nearby pros.'**
  String get firstUseCoachClientPostBody;

  /// No description provided for @firstUseCoachClientInboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Watch for replies'**
  String get firstUseCoachClientInboxTitle;

  /// No description provided for @firstUseCoachClientInboxBody.
  ///
  /// In en, this message translates to:
  /// **'Messages and accepted work chats appear here.'**
  String get firstUseCoachClientInboxBody;

  /// No description provided for @firstUseCoachClientQuotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare offers'**
  String get firstUseCoachClientQuotesTitle;

  /// No description provided for @firstUseCoachClientQuotesBody.
  ///
  /// In en, this message translates to:
  /// **'Open Quotes to review offers people send for your requests.'**
  String get firstUseCoachClientQuotesBody;

  /// No description provided for @firstUseCoachProQuoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Send a quote'**
  String get firstUseCoachProQuoteTitle;

  /// No description provided for @firstUseCoachProQuoteBody.
  ///
  /// In en, this message translates to:
  /// **'If the request fits your skills, tap Quote to send your price and message.'**
  String get firstUseCoachProQuoteBody;

  /// No description provided for @firstUseCoachProLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Use language help'**
  String get firstUseCoachProLanguageTitle;

  /// No description provided for @firstUseCoachProLanguageBody.
  ///
  /// In en, this message translates to:
  /// **'Use captions or See original when you want to understand the request clearly.'**
  String get firstUseCoachProLanguageBody;

  /// No description provided for @firstUseCoachProInboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat with posters'**
  String get firstUseCoachProInboxTitle;

  /// No description provided for @firstUseCoachProInboxBody.
  ///
  /// In en, this message translates to:
  /// **'When someone replies or accepts your quote, the conversation appears here.'**
  String get firstUseCoachProInboxBody;

  /// No description provided for @firstUseCoachProQuotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Track your quotes'**
  String get firstUseCoachProQuotesTitle;

  /// No description provided for @firstUseCoachProQuotesBody.
  ///
  /// In en, this message translates to:
  /// **'Open My Quotes to see sent quotes, accepted work, and follow-ups.'**
  String get firstUseCoachProQuotesBody;

  /// No description provided for @firstUseMediaPickerNudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with a clear video'**
  String get firstUseMediaPickerNudgeTitle;

  /// No description provided for @firstUseMediaPickerNudgeBody.
  ///
  /// In en, this message translates to:
  /// **'Record the issue or choose a short video that shows what needs to be done.'**
  String get firstUseMediaPickerNudgeBody;

  /// No description provided for @firstUsePostDetailsNudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Review before posting'**
  String get firstUsePostDetailsNudgeTitle;

  /// No description provided for @firstUsePostDetailsNudgeBody.
  ///
  /// In en, this message translates to:
  /// **'Check the title, description, location, urgency, and budget. You can edit anything before it goes live.'**
  String get firstUsePostDetailsNudgeBody;

  /// No description provided for @firstUseInboxNudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep work chats here'**
  String get firstUseInboxNudgeTitle;

  /// No description provided for @firstUseInboxNudgeBody.
  ///
  /// In en, this message translates to:
  /// **'Questions, offers, and accepted jobs stay in Inbox so both sides can track the conversation.'**
  String get firstUseInboxNudgeBody;

  /// No description provided for @firstUseQuotesNudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Track offers and quotes'**
  String get firstUseQuotesNudgeTitle;

  /// No description provided for @firstUseQuotesNudgeBody.
  ///
  /// In en, this message translates to:
  /// **'Use Received to compare offers on your requests. Use Sent to manage quotes you have sent.'**
  String get firstUseQuotesNudgeBody;

  /// No description provided for @firstUseProfileTrustNudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Build trust faster'**
  String get firstUseProfileTrustNudgeTitle;

  /// No description provided for @firstUseProfileTrustNudgeBody.
  ///
  /// In en, this message translates to:
  /// **'Add a photo, profile details, and work videos so people feel confident choosing you.'**
  String get firstUseProfileTrustNudgeBody;

  /// No description provided for @firstUseProfileTrustNudgeCta.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get firstUseProfileTrustNudgeCta;

  /// No description provided for @workflowActionRequestStart.
  ///
  /// In en, this message translates to:
  /// **'Start work'**
  String get workflowActionRequestStart;

  /// No description provided for @workflowActionApproveStart.
  ///
  /// In en, this message translates to:
  /// **'Approve start'**
  String get workflowActionApproveStart;

  /// No description provided for @workflowActionImFinished.
  ///
  /// In en, this message translates to:
  /// **'I\'m finished'**
  String get workflowActionImFinished;

  /// No description provided for @workflowActionPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get workflowActionPay;

  /// No description provided for @workflowActionPayAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String workflowActionPayAmount(String amount);

  /// No description provided for @workflowActionLeaveReview.
  ///
  /// In en, this message translates to:
  /// **'Leave review'**
  String get workflowActionLeaveReview;

  /// No description provided for @workflowActionViewGig.
  ///
  /// In en, this message translates to:
  /// **'View gig'**
  String get workflowActionViewGig;

  /// No description provided for @workflowActionDeclineQuote.
  ///
  /// In en, this message translates to:
  /// **'Decline quote'**
  String get workflowActionDeclineQuote;

  /// No description provided for @workflowActionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get workflowActionContinue;

  /// No description provided for @workflowHeadlineQuoteAccepted.
  ///
  /// In en, this message translates to:
  /// **'Quote accepted'**
  String get workflowHeadlineQuoteAccepted;

  /// No description provided for @workflowHeadlineHireConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Hire confirmed'**
  String get workflowHeadlineHireConfirmed;

  /// No description provided for @workflowHeadlineStartRequested.
  ///
  /// In en, this message translates to:
  /// **'Start requested'**
  String get workflowHeadlineStartRequested;

  /// No description provided for @workflowHeadlineInProgress.
  ///
  /// In en, this message translates to:
  /// **'Work in progress'**
  String get workflowHeadlineInProgress;

  /// No description provided for @workflowHeadlineWorkFinished.
  ///
  /// In en, this message translates to:
  /// **'Work finished'**
  String get workflowHeadlineWorkFinished;

  /// No description provided for @workflowHeadlineCompleted.
  ///
  /// In en, this message translates to:
  /// **'Gig completed'**
  String get workflowHeadlineCompleted;

  /// No description provided for @workflowHeadlineCancelled.
  ///
  /// In en, this message translates to:
  /// **'Gig cancelled'**
  String get workflowHeadlineCancelled;

  /// No description provided for @workflowHeadlineCancellationRequested.
  ///
  /// In en, this message translates to:
  /// **'Cancellation requested'**
  String get workflowHeadlineCancellationRequested;

  /// No description provided for @workflowHeadlineSuperseded.
  ///
  /// In en, this message translates to:
  /// **'Another pro hired'**
  String get workflowHeadlineSuperseded;

  /// No description provided for @workflowHeadlineUpdate.
  ///
  /// In en, this message translates to:
  /// **'Gig update'**
  String get workflowHeadlineUpdate;

  /// No description provided for @workflowBodyAwaitingHireClient.
  ///
  /// In en, this message translates to:
  /// **'You shortlisted {name}\'s quote. Chat to confirm details, then hire them or decline.'**
  String workflowBodyAwaitingHireClient(String name);

  /// No description provided for @workflowBodyAwaitingHirePro.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted your quote. Waiting for them to hire you.'**
  String workflowBodyAwaitingHirePro(String name);

  /// No description provided for @workflowBodyAwaitingStartPro.
  ///
  /// In en, this message translates to:
  /// **'{name} hired you. Start the work when you\'re ready.'**
  String workflowBodyAwaitingStartPro(String name);

  /// No description provided for @workflowBodyAwaitingStartClient.
  ///
  /// In en, this message translates to:
  /// **'{name} is hired. Waiting for them to start the work.'**
  String workflowBodyAwaitingStartClient(String name);

  /// No description provided for @workflowBodyStartApprovalClient.
  ///
  /// In en, this message translates to:
  /// **'{name} is ready to start. Approve start when you\'re ready.'**
  String workflowBodyStartApprovalClient(String name);

  /// No description provided for @workflowBodyStartApprovalPro.
  ///
  /// In en, this message translates to:
  /// **'Start requested. Waiting for {name} to approve.'**
  String workflowBodyStartApprovalPro(String name);

  /// No description provided for @workflowBodyInProgressPro.
  ///
  /// In en, this message translates to:
  /// **'{name} approved the start. Tap I\'m finished when the work is ready to check.'**
  String workflowBodyInProgressPro(String name);

  /// No description provided for @workflowBodyInProgressClient.
  ///
  /// In en, this message translates to:
  /// **'{name} started the work. They\'ll let you know when it\'s finished.'**
  String workflowBodyInProgressClient(String name);

  /// No description provided for @workflowBodyFinishedClient.
  ///
  /// In en, this message translates to:
  /// **'{name} says the work is finished. Check it, then pay to complete the gig.'**
  String workflowBodyFinishedClient(String name);

  /// No description provided for @workflowBodyFinishedClientWithPrice.
  ///
  /// In en, this message translates to:
  /// **'{name} says the work is finished. Check it, then pay {price} to complete the gig.'**
  String workflowBodyFinishedClientWithPrice(String name, String price);

  /// No description provided for @workflowBodyFinishedPro.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to check the work and finish the gig.'**
  String workflowBodyFinishedPro(String name);

  /// No description provided for @workflowBodyCompletedReview.
  ///
  /// In en, this message translates to:
  /// **'The gig is complete. Leave a review when you\'re ready.'**
  String get workflowBodyCompletedReview;

  /// No description provided for @workflowBodyCompleted.
  ///
  /// In en, this message translates to:
  /// **'The gig is complete.'**
  String get workflowBodyCompleted;

  /// No description provided for @workflowBodyCancelled.
  ///
  /// In en, this message translates to:
  /// **'This gig was cancelled.'**
  String get workflowBodyCancelled;

  /// No description provided for @workflowBodyCancellationRequestedSelf.
  ///
  /// In en, this message translates to:
  /// **'Cancellation requested. Waiting for support to review it.'**
  String get workflowBodyCancellationRequestedSelf;

  /// No description provided for @workflowBodyCancellationRequestedPeer.
  ///
  /// In en, this message translates to:
  /// **'{name} requested to cancel this gig. Waiting for support to review it.'**
  String workflowBodyCancellationRequestedPeer(String name);

  /// No description provided for @workflowBodySuperseded.
  ///
  /// In en, this message translates to:
  /// **'{name} hired another pro for this gig.'**
  String workflowBodySuperseded(String name);

  /// No description provided for @workflowBodyFallback.
  ///
  /// In en, this message translates to:
  /// **'Open the gig for the latest update.'**
  String get workflowBodyFallback;

  /// No description provided for @workflowPriceQuote.
  ///
  /// In en, this message translates to:
  /// **'Quote price: {price}'**
  String workflowPriceQuote(String price);

  /// No description provided for @workflowPriceFinal.
  ///
  /// In en, this message translates to:
  /// **'Final price: {price}'**
  String workflowPriceFinal(String price);

  /// No description provided for @workflowPriceYourQuote.
  ///
  /// In en, this message translates to:
  /// **'Your quote: {price}'**
  String workflowPriceYourQuote(String price);

  /// No description provided for @workflowPriceThisQuote.
  ///
  /// In en, this message translates to:
  /// **'This quote: {price}'**
  String workflowPriceThisQuote(String price);

  /// No description provided for @workflowPriceGeneric.
  ///
  /// In en, this message translates to:
  /// **'Price: {price}'**
  String workflowPriceGeneric(String price);

  /// No description provided for @workflowPeerFallbackName.
  ///
  /// In en, this message translates to:
  /// **'They'**
  String get workflowPeerFallbackName;

  /// No description provided for @workflowSnackbarHired.
  ///
  /// In en, this message translates to:
  /// **'Hired {name}'**
  String workflowSnackbarHired(String name);

  /// No description provided for @workflowSnackbarQuoteDeclined.
  ///
  /// In en, this message translates to:
  /// **'Quote declined'**
  String get workflowSnackbarQuoteDeclined;

  /// No description provided for @workflowSnackbarStartRequested.
  ///
  /// In en, this message translates to:
  /// **'Start request sent'**
  String get workflowSnackbarStartRequested;

  /// No description provided for @workflowSnackbarStarted.
  ///
  /// In en, this message translates to:
  /// **'Gig started'**
  String get workflowSnackbarStarted;

  /// No description provided for @workflowSnackbarFinishRequested.
  ///
  /// In en, this message translates to:
  /// **'Marked as finished. Waiting for {name}.'**
  String workflowSnackbarFinishRequested(String name);

  /// No description provided for @workflowSnackbarUpdated.
  ///
  /// In en, this message translates to:
  /// **'Gig updated'**
  String get workflowSnackbarUpdated;

  /// No description provided for @workflowPayConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}?'**
  String workflowPayConfirmTitle(String amount);

  /// No description provided for @workflowPayConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This releases {amount} from escrow to {name} and completes the booking.'**
  String workflowPayConfirmBody(String amount, String name);

  /// No description provided for @escrowBookingTitle.
  ///
  /// In en, this message translates to:
  /// **'Secure this booking'**
  String get escrowBookingTitle;

  /// No description provided for @escrowBookingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pay the advance now to confirm {name}. It\'s held safely in escrow.'**
  String escrowBookingSubtitle(String name);

  /// No description provided for @escrowBookingServiceRow.
  ///
  /// In en, this message translates to:
  /// **'Service price'**
  String get escrowBookingServiceRow;

  /// No description provided for @escrowBookingFeeRow.
  ///
  /// In en, this message translates to:
  /// **'Platform fee'**
  String get escrowBookingFeeRow;

  /// No description provided for @escrowBookingTotalRow.
  ///
  /// In en, this message translates to:
  /// **'Total to pay now'**
  String get escrowBookingTotalRow;

  /// No description provided for @escrowBookingProtection.
  ///
  /// In en, this message translates to:
  /// **'Your money is held by ViHi and released to {name} only after the work is done.'**
  String escrowBookingProtection(String name);

  /// No description provided for @escrowBookingPayCta.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} securely'**
  String escrowBookingPayCta(String amount);

  /// No description provided for @mockCheckoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Secure checkout'**
  String get mockCheckoutTitle;

  /// No description provided for @mockCheckoutTestModeBanner.
  ///
  /// In en, this message translates to:
  /// **'Test mode — no real money moves'**
  String get mockCheckoutTestModeBanner;

  /// No description provided for @mockCheckoutAmountCaption.
  ///
  /// In en, this message translates to:
  /// **'Amount to pay'**
  String get mockCheckoutAmountCaption;

  /// No description provided for @mockCheckoutPayCta.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String mockCheckoutPayCta(String amount);

  /// No description provided for @mockCheckoutCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel payment'**
  String get mockCheckoutCancel;

  /// No description provided for @escrowCheckoutCancelled.
  ///
  /// In en, this message translates to:
  /// **'Payment cancelled — your booking isn\'t confirmed yet.'**
  String get escrowCheckoutCancelled;

  /// No description provided for @escrowAdvancePaid.
  ///
  /// In en, this message translates to:
  /// **'Advance paid — {name} can now start the work.'**
  String escrowAdvancePaid(String name);

  /// No description provided for @workflowActionPayAdvance.
  ///
  /// In en, this message translates to:
  /// **'Pay advance'**
  String get workflowActionPayAdvance;

  /// No description provided for @workflowActionPayAdvanceAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay advance {amount}'**
  String workflowActionPayAdvanceAmount(String amount);

  /// No description provided for @workflowActionRaiseDispute.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get workflowActionRaiseDispute;

  /// No description provided for @workflowSnackbarDisputeRaised.
  ///
  /// In en, this message translates to:
  /// **'Reported — our team will review it.'**
  String get workflowSnackbarDisputeRaised;

  /// No description provided for @workflowDisputeTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get workflowDisputeTitle;

  /// No description provided for @workflowDisputeHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us what went wrong with {name}. Your payment stays safe in escrow while we look into it.'**
  String workflowDisputeHint(String name);

  /// No description provided for @workflowDisputeFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the issue'**
  String get workflowDisputeFieldHint;

  /// No description provided for @workflowDisputeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get workflowDisputeSubmit;

  /// No description provided for @workflowHeadlineAwaitingAdvance.
  ///
  /// In en, this message translates to:
  /// **'Pay to confirm'**
  String get workflowHeadlineAwaitingAdvance;

  /// No description provided for @workflowHeadlineDisputeRaised.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get workflowHeadlineDisputeRaised;

  /// No description provided for @workflowBodyAwaitingAdvanceClient.
  ///
  /// In en, this message translates to:
  /// **'Pay the advance to confirm {name} and lock in the booking.'**
  String workflowBodyAwaitingAdvanceClient(String name);

  /// No description provided for @workflowBodyAwaitingAdvanceClientWithPrice.
  ///
  /// In en, this message translates to:
  /// **'Pay {price} to confirm {name} and lock in the booking.'**
  String workflowBodyAwaitingAdvanceClientWithPrice(String name, String price);

  /// No description provided for @workflowBodyAwaitingAdvancePro.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to pay the advance and confirm the booking.'**
  String workflowBodyAwaitingAdvancePro(String name);

  /// No description provided for @workflowBodyDisputeRaised.
  ///
  /// In en, this message translates to:
  /// **'Our team is reviewing this booking with {name}. Your payment stays in escrow until it\'s resolved.'**
  String workflowBodyDisputeRaised(String name);

  /// No description provided for @escrowChipPending.
  ///
  /// In en, this message translates to:
  /// **'Advance pending'**
  String get escrowChipPending;

  /// No description provided for @escrowChipHeld.
  ///
  /// In en, this message translates to:
  /// **'In escrow'**
  String get escrowChipHeld;

  /// No description provided for @escrowChipReleasing.
  ///
  /// In en, this message translates to:
  /// **'Releasing'**
  String get escrowChipReleasing;

  /// No description provided for @escrowChipPaidOut.
  ///
  /// In en, this message translates to:
  /// **'Paid out'**
  String get escrowChipPaidOut;

  /// No description provided for @escrowChipRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get escrowChipRefunded;

  /// No description provided for @escrowChipFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed'**
  String get escrowChipFailed;

  /// No description provided for @categoryMakeup.
  ///
  /// In en, this message translates to:
  /// **'Makeup'**
  String get categoryMakeup;

  /// No description provided for @categoryDecor.
  ///
  /// In en, this message translates to:
  /// **'Décor'**
  String get categoryDecor;

  /// No description provided for @becomeProviderTitle.
  ///
  /// In en, this message translates to:
  /// **'Become a provider'**
  String get becomeProviderTitle;

  /// No description provided for @becomeProviderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your provider profile to start receiving event bookings. You can edit everything later.'**
  String get becomeProviderSubtitle;

  /// No description provided for @becomeProviderCategoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'What do you offer?'**
  String get becomeProviderCategoriesLabel;

  /// No description provided for @becomeProviderHeadlineLabel.
  ///
  /// In en, this message translates to:
  /// **'Your headline'**
  String get becomeProviderHeadlineLabel;

  /// No description provided for @becomeProviderHeadlineHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Bridal makeup artist · 8 years'**
  String get becomeProviderHeadlineHint;

  /// No description provided for @becomeProviderServiceAreaNote.
  ///
  /// In en, this message translates to:
  /// **'You\'ll receive bookings in {city}.'**
  String becomeProviderServiceAreaNote(String city);

  /// No description provided for @becomeProviderKycNote.
  ///
  /// In en, this message translates to:
  /// **'Your ViHi verification carries over — no extra paperwork.'**
  String get becomeProviderKycNote;

  /// No description provided for @becomeProviderCta.
  ///
  /// In en, this message translates to:
  /// **'Go live'**
  String get becomeProviderCta;

  /// No description provided for @becomeProviderError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t set up your provider profile. Please try again.'**
  String get becomeProviderError;

  /// No description provided for @becomeProviderSuccess.
  ///
  /// In en, this message translates to:
  /// **'You\'re live! Clients can now find and book you.'**
  String get becomeProviderSuccess;

  /// No description provided for @modeSwitchSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Working as'**
  String get modeSwitchSectionTitle;

  /// No description provided for @modeSwitchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Switch between booking services and providing them.'**
  String get modeSwitchSubtitle;

  /// No description provided for @modeClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get modeClient;

  /// No description provided for @modeProvider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get modeProvider;

  /// No description provided for @modeSwitchToClient.
  ///
  /// In en, this message translates to:
  /// **'Client view'**
  String get modeSwitchToClient;

  /// No description provided for @providerStatusLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get providerStatusLive;

  /// No description provided for @providerStatusOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Setting up'**
  String get providerStatusOnboarding;

  /// No description provided for @providerDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get providerDashboardTitle;

  /// No description provided for @providerDashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi {name} 👋'**
  String providerDashboardGreeting(String name);

  /// No description provided for @providerDashboardGreetingPlain.
  ///
  /// In en, this message translates to:
  /// **'Welcome back 👋'**
  String get providerDashboardGreetingPlain;

  /// No description provided for @providerDashboardCompletedBookings.
  ///
  /// In en, this message translates to:
  /// **'Completed bookings'**
  String get providerDashboardCompletedBookings;

  /// No description provided for @providerDashboardCategories.
  ///
  /// In en, this message translates to:
  /// **'Service categories'**
  String get providerDashboardCategories;

  /// No description provided for @providerDashboardYourWork.
  ///
  /// In en, this message translates to:
  /// **'Your work'**
  String get providerDashboardYourWork;

  /// No description provided for @providerDashboardBrowseRequests.
  ///
  /// In en, this message translates to:
  /// **'Open requests'**
  String get providerDashboardBrowseRequests;

  /// No description provided for @providerDashboardBrowseRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'Find new events to quote on'**
  String get providerDashboardBrowseRequestsHint;

  /// No description provided for @providerDashboardMyQuotes.
  ///
  /// In en, this message translates to:
  /// **'My quotes'**
  String get providerDashboardMyQuotes;

  /// No description provided for @providerDashboardMyQuotesHint.
  ///
  /// In en, this message translates to:
  /// **'Quotes you\'ve sent'**
  String get providerDashboardMyQuotesHint;

  /// No description provided for @providerDashboardMyJobs.
  ///
  /// In en, this message translates to:
  /// **'My jobs'**
  String get providerDashboardMyJobs;

  /// No description provided for @providerDashboardMyJobsHint.
  ///
  /// In en, this message translates to:
  /// **'Active and completed bookings'**
  String get providerDashboardMyJobsHint;

  /// No description provided for @providerDashboardEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit my profile'**
  String get providerDashboardEditProfile;

  /// No description provided for @providerDashboardEditProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Headline, photo and details'**
  String get providerDashboardEditProfileHint;

  /// No description provided for @providerDashboardMyStorefront.
  ///
  /// In en, this message translates to:
  /// **'My storefront'**
  String get providerDashboardMyStorefront;

  /// No description provided for @providerDashboardMyStorefrontHint.
  ///
  /// In en, this message translates to:
  /// **'Preview and share your public page'**
  String get providerDashboardMyStorefrontHint;

  /// No description provided for @storefrontLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this storefront. Please try again.'**
  String get storefrontLoadError;

  /// No description provided for @storefrontNotProvider.
  ///
  /// In en, this message translates to:
  /// **'This user isn\'t offering services yet.'**
  String get storefrontNotProvider;

  /// No description provided for @storefrontReviewCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String storefrontReviewCount(int count);

  /// No description provided for @storefrontPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get storefrontPortfolio;

  /// No description provided for @storefrontBookCta.
  ///
  /// In en, this message translates to:
  /// **'Book this provider'**
  String get storefrontBookCta;

  /// No description provided for @categoryBrowseTitle.
  ///
  /// In en, this message translates to:
  /// **'Browse providers'**
  String get categoryBrowseTitle;

  /// No description provided for @categoryBrowseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find trusted providers for your celebration.'**
  String get categoryBrowseSubtitle;

  /// No description provided for @clientAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get clientAccountTitle;

  /// No description provided for @clientAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your bookings and saved providers'**
  String get clientAccountSubtitle;

  /// No description provided for @clientAccountBookings.
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get clientAccountBookings;

  /// No description provided for @clientAccountSavedProviders.
  ///
  /// In en, this message translates to:
  /// **'Saved providers'**
  String get clientAccountSavedProviders;

  /// No description provided for @clientAccountMyReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews I\'ve left'**
  String get clientAccountMyReviews;

  /// No description provided for @clientAccountEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get clientAccountEditProfile;

  /// No description provided for @clientAccountMyStorefront.
  ///
  /// In en, this message translates to:
  /// **'My storefront'**
  String get clientAccountMyStorefront;

  /// No description provided for @savedProvidersError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load saved providers. Please try again.'**
  String get savedProvidersError;

  /// No description provided for @savedProvidersEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t saved any providers yet. Tap the heart on a storefront to save it here.'**
  String get savedProvidersEmpty;

  /// No description provided for @untitledGig.
  ///
  /// In en, this message translates to:
  /// **'Untitled gig'**
  String get untitledGig;

  /// No description provided for @noDescriptionProvided.
  ///
  /// In en, this message translates to:
  /// **'No description provided.'**
  String get noDescriptionProvided;

  /// No description provided for @unableToLoadQuote.
  ///
  /// In en, this message translates to:
  /// **'Unable to load quote'**
  String get unableToLoadQuote;

  /// No description provided for @quotesReceivedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 quote received} other{{count} quotes received}}'**
  String quotesReceivedCount(int count);

  /// No description provided for @quoteActionShortlist.
  ///
  /// In en, this message translates to:
  /// **'Shortlist & chat'**
  String get quoteActionShortlist;

  /// No description provided for @declineQuoteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline this quote?'**
  String get declineQuoteConfirmTitle;

  /// No description provided for @declineQuoteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This closes this quote.'**
  String get declineQuoteConfirmBody;

  /// No description provided for @hireConfirmSafetyNote.
  ///
  /// In en, this message translates to:
  /// **'Pay only in cash, after the work is done. Never pay an advance.'**
  String get hireConfirmSafetyNote;

  /// No description provided for @quoteRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'{rating} ★'**
  String quoteRatingLabel(String rating);

  /// No description provided for @workflowCompletionCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Completion code: {code}'**
  String workflowCompletionCodeLabel(String code);

  /// No description provided for @workflowCompletionCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Give this code to {name} once the work is done so they can mark it finished. You\'ll pay after that.'**
  String workflowCompletionCodeHint(String name);

  /// No description provided for @workflowActionEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter completion code'**
  String get workflowActionEnterCode;

  /// No description provided for @workflowEnterCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Ask {name} for the 4-digit code after they check the work and pay.'**
  String workflowEnterCodeHint(String name);

  /// No description provided for @workflowEnterCodeError.
  ///
  /// In en, this message translates to:
  /// **'That code is not correct. Check with {name} and try again.'**
  String workflowEnterCodeError(String name);

  /// No description provided for @workflowEnterCodeLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong attempts. Contact support to complete this gig.'**
  String get workflowEnterCodeLocked;

  /// No description provided for @workflowActionReportNotPaid.
  ///
  /// In en, this message translates to:
  /// **'Report not paid'**
  String get workflowActionReportNotPaid;

  /// No description provided for @workflowNotPaidConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Report payment not received?'**
  String get workflowNotPaidConfirmTitle;

  /// No description provided for @workflowNotPaidConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Use this only if the work is done but {name} has not paid. Support will review.'**
  String workflowNotPaidConfirmBody(String name);

  /// No description provided for @workflowBodyNotPaidPro.
  ///
  /// In en, this message translates to:
  /// **'You reported the payment as not received. Support will review. {name} can still pay and share the code to finish.'**
  String workflowBodyNotPaidPro(String name);

  /// No description provided for @workflowBodyNotPaidClient.
  ///
  /// In en, this message translates to:
  /// **'{name} reported the payment as not received. Pay in cash and share your completion code to finish, or contact support.'**
  String workflowBodyNotPaidClient(String name);

  /// No description provided for @workflowSnackbarNotPaidReported.
  ///
  /// In en, this message translates to:
  /// **'Report sent. Support will review.'**
  String get workflowSnackbarNotPaidReported;

  /// No description provided for @gigPostBlockedUnpaid.
  ///
  /// In en, this message translates to:
  /// **'A gig you posted has payment reported as not received. Resolve it before posting a new gig.'**
  String get gigPostBlockedUnpaid;

  /// No description provided for @workflowActionProposePrice.
  ///
  /// In en, this message translates to:
  /// **'Propose new price'**
  String get workflowActionProposePrice;

  /// No description provided for @workflowActionAcceptPrice.
  ///
  /// In en, this message translates to:
  /// **'Accept new price'**
  String get workflowActionAcceptPrice;

  /// No description provided for @workflowActionDeclinePrice.
  ///
  /// In en, this message translates to:
  /// **'Keep current price'**
  String get workflowActionDeclinePrice;

  /// No description provided for @workflowProposePriceTitle.
  ///
  /// In en, this message translates to:
  /// **'Propose a new price'**
  String get workflowProposePriceTitle;

  /// No description provided for @workflowProposePriceHint.
  ///
  /// In en, this message translates to:
  /// **'Both you and {name} must agree before the price changes.'**
  String workflowProposePriceHint(String name);

  /// No description provided for @workflowProposedPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Proposed price: {price}'**
  String workflowProposedPriceLabel(String price);

  /// No description provided for @workflowProposedPricePendingYou.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to respond to your proposed price.'**
  String workflowProposedPricePendingYou(String name);

  /// No description provided for @workflowProposedPricePendingPeer.
  ///
  /// In en, this message translates to:
  /// **'{name} proposed this price. Accept it or keep the current price.'**
  String workflowProposedPricePendingPeer(String name);

  /// No description provided for @workflowAcceptPriceConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The agreed price becomes {price}. Pay only in cash, after the work is done.'**
  String workflowAcceptPriceConfirmBody(String price);

  /// No description provided for @workflowSnackbarPriceProposed.
  ///
  /// In en, this message translates to:
  /// **'New price sent for approval'**
  String get workflowSnackbarPriceProposed;

  /// No description provided for @workflowSnackbarPriceAccepted.
  ///
  /// In en, this message translates to:
  /// **'Price updated'**
  String get workflowSnackbarPriceAccepted;

  /// No description provided for @workflowSnackbarPriceDeclined.
  ///
  /// In en, this message translates to:
  /// **'Current price kept'**
  String get workflowSnackbarPriceDeclined;

  /// No description provided for @workflowActionCancelPrice.
  ///
  /// In en, this message translates to:
  /// **'Cancel price change'**
  String get workflowActionCancelPrice;

  /// No description provided for @workflowSnackbarPriceCancelled.
  ///
  /// In en, this message translates to:
  /// **'Price change cancelled'**
  String get workflowSnackbarPriceCancelled;

  /// No description provided for @workflowPriceEventProposedTitle.
  ///
  /// In en, this message translates to:
  /// **'New price proposed'**
  String get workflowPriceEventProposedTitle;

  /// No description provided for @workflowPriceEventAcceptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Price updated'**
  String get workflowPriceEventAcceptedTitle;

  /// No description provided for @workflowPriceEventDeclinedTitle.
  ///
  /// In en, this message translates to:
  /// **'Price change declined'**
  String get workflowPriceEventDeclinedTitle;

  /// No description provided for @workflowPriceEventCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Price change cancelled'**
  String get workflowPriceEventCancelledTitle;

  /// No description provided for @workflowPriceEventProposedBody.
  ///
  /// In en, this message translates to:
  /// **'{name} proposed {price} for this gig.'**
  String workflowPriceEventProposedBody(String name, String price);

  /// No description provided for @workflowPriceEventProposedBodyPlain.
  ///
  /// In en, this message translates to:
  /// **'{name} proposed a new price for this gig.'**
  String workflowPriceEventProposedBodyPlain(String name);

  /// No description provided for @workflowPriceEventAcceptedBody.
  ///
  /// In en, this message translates to:
  /// **'The agreed price is now {price}.'**
  String workflowPriceEventAcceptedBody(String price);

  /// No description provided for @workflowPriceEventAcceptedBodyPlain.
  ///
  /// In en, this message translates to:
  /// **'The new price was accepted.'**
  String get workflowPriceEventAcceptedBodyPlain;

  /// No description provided for @workflowPriceEventDeclinedBody.
  ///
  /// In en, this message translates to:
  /// **'The current price stays in place.'**
  String get workflowPriceEventDeclinedBody;

  /// No description provided for @workflowPriceEventCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'The price change was cancelled — the current price stays in place.'**
  String get workflowPriceEventCancelledBody;

  /// No description provided for @workflowFinishCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Ask {name} for the completion code shown in their chat, then enter it to finish.'**
  String workflowFinishCodeHint(String name);

  /// No description provided for @workflowFinishCodeCooldown.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong codes. Wait a moment, then try again.'**
  String get workflowFinishCodeCooldown;

  /// No description provided for @workflowFinishCodeError.
  ///
  /// In en, this message translates to:
  /// **'That code doesn\'t match. Check it with {name} and try again.'**
  String workflowFinishCodeError(String name);

  /// No description provided for @workflowPaySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get workflowPaySheetTitle;

  /// No description provided for @workflowPaySheetTitleAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String workflowPaySheetTitleAmount(String amount);

  /// No description provided for @workflowPaySheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How did you pay {name}? This completes the gig.'**
  String workflowPaySheetSubtitle(String name);

  /// No description provided for @workflowPayOnline.
  ///
  /// In en, this message translates to:
  /// **'Pay via UPI / online'**
  String get workflowPayOnline;

  /// No description provided for @workflowPayOnlineHint.
  ///
  /// In en, this message translates to:
  /// **'Paid by UPI, card, or wallet'**
  String get workflowPayOnlineHint;

  /// No description provided for @workflowPayCash.
  ///
  /// In en, this message translates to:
  /// **'Pay cash'**
  String get workflowPayCash;

  /// No description provided for @workflowPayCashHint.
  ///
  /// In en, this message translates to:
  /// **'Paid in person with cash'**
  String get workflowPayCashHint;

  /// No description provided for @workflowProofLabel.
  ///
  /// In en, this message translates to:
  /// **'Work photos'**
  String get workflowProofLabel;

  /// No description provided for @chatOffPlatformWarning.
  ///
  /// In en, this message translates to:
  /// **'For your safety, keep chat and payments in ViHi. Pay in cash only after the work is done — never pay an advance.'**
  String get chatOffPlatformWarning;

  /// No description provided for @reportReviewReasonExtortion.
  ///
  /// In en, this message translates to:
  /// **'Review used as a threat or for extortion'**
  String get reportReviewReasonExtortion;

  /// No description provided for @workflowProofHint.
  ///
  /// In en, this message translates to:
  /// **'Add up to 3 photos of the finished work (optional). They help support if {name} reports a problem.'**
  String workflowProofHint(String name);

  /// No description provided for @workflowProofAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get workflowProofAddPhotos;

  /// No description provided for @workflowProofUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not upload the photos. Try again, or remove them and finish without photos.'**
  String get workflowProofUploadFailed;

  /// No description provided for @cancelBookingConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking?'**
  String get cancelBookingConfirmTitle;

  /// No description provided for @keepBookingAction.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepBookingAction;

  /// No description provided for @cancelBookingAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBookingAction;

  /// No description provided for @bookingScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get bookingScreenTitle;

  /// No description provided for @reviewNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Share how it went (optional)'**
  String get reviewNoteHint;

  /// No description provided for @jobScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get jobScreenTitle;

  /// No description provided for @completionCodeHint.
  ///
  /// In en, this message translates to:
  /// **'0000'**
  String get completionCodeHint;

  /// No description provided for @fromPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'from'**
  String get fromPriceLabel;

  /// No description provided for @cancelBookingPolicyBody.
  ///
  /// In en, this message translates to:
  /// **'Your escrow payment will be refunded per the cancellation policy.'**
  String get cancelBookingPolicyBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bn',
    'en',
    'gu',
    'hi',
    'kn',
    'ml',
    'mr',
    'or',
    'ta',
    'te',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
    case 'ml':
      return AppLocalizationsMl();
    case 'mr':
      return AppLocalizationsMr();
    case 'or':
      return AppLocalizationsOr();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
