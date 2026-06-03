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
    Locale('en', 'IN'),
    Locale('hi', 'IN'),
    Locale('ta', 'IN'),
    Locale('te', 'IN'),
    Locale('bn', 'IN'),
    Locale('or', 'IN'),
    Locale('mr', 'IN'),
    Locale('gu', 'IN'),
    Locale('kn', 'IN'),
    Locale('ml', 'IN'),
    Locale('bn'),
    Locale('en'),
    Locale('gu'),
    Locale('hi'),
    Locale('kn'),
    Locale('ml'),
    Locale('mr'),
    Locale('or'),
    Locale('ta'),
    Locale('te'),
  ];

  /// No description provided for @appName.
  ///
  /// In en_IN, this message translates to:
  /// **'ViHi'**
  String get appName;

  /// No description provided for @continueButton.
  ///
  /// In en_IN, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @cancel.
  ///
  /// In en_IN, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @skip.
  ///
  /// In en_IN, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @save.
  ///
  /// In en_IN, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en_IN, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @next.
  ///
  /// In en_IN, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en_IN, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @search.
  ///
  /// In en_IN, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @home.
  ///
  /// In en_IN, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @discover.
  ///
  /// In en_IN, this message translates to:
  /// **'Discover'**
  String get discover;

  /// No description provided for @retry.
  ///
  /// In en_IN, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @chooseLanguageTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Choose your\nlanguage'**
  String get chooseLanguageTitle;

  /// No description provided for @chooseLanguageSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Please choose your preferred language to continue. This will update app\'s content.'**
  String get chooseLanguageSubtitle;

  /// No description provided for @searchLanguage.
  ///
  /// In en_IN, this message translates to:
  /// **'Search Language'**
  String get searchLanguage;

  /// No description provided for @phoneScreenTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Enter your\nphone number'**
  String get phoneScreenTitle;

  /// No description provided for @phoneScreenSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'We will send you a verification code'**
  String get phoneScreenSubtitle;

  /// No description provided for @otpTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Enter OTP'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'You would\'ve received a 6 digit code on your phone'**
  String get otpSubtitle;

  /// No description provided for @resendCode.
  ///
  /// In en_IN, this message translates to:
  /// **'Resend Code'**
  String get resendCode;

  /// No description provided for @resendCodeIn.
  ///
  /// In en_IN, this message translates to:
  /// **'Resend code in {seconds}s'**
  String resendCodeIn(int seconds);

  /// No description provided for @didNotReceiveCode.
  ///
  /// In en_IN, this message translates to:
  /// **'Didn\'t receive the code?'**
  String get didNotReceiveCode;

  /// No description provided for @splashTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Welcome to ViHi'**
  String get splashTitle;

  /// No description provided for @splashSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Connect, Share, Inspire'**
  String get splashSubtitle;

  /// No description provided for @getStarted.
  ///
  /// In en_IN, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @onboardingNameTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'What\'s your name?'**
  String get onboardingNameTitle;

  /// No description provided for @onboardingNameSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Add your name so others can find you'**
  String get onboardingNameSubtitle;

  /// No description provided for @firstName.
  ///
  /// In en_IN, this message translates to:
  /// **'First Name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en_IN, this message translates to:
  /// **'Last Name'**
  String get lastName;

  /// No description provided for @onboardingDobTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'When\'s your birthday?'**
  String get onboardingDobTitle;

  /// No description provided for @onboardingDobSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'ViHi uses your birthday to confirm you meet the 18+ requirement and personalize your experience.'**
  String get onboardingDobSubtitle;

  /// No description provided for @minimumAgeRequirement.
  ///
  /// In en_IN, this message translates to:
  /// **'You must be at least 18 to use ViHi.'**
  String get minimumAgeRequirement;

  /// No description provided for @selectDate.
  ///
  /// In en_IN, this message translates to:
  /// **'Select Date'**
  String get selectDate;

  /// No description provided for @onboardingProfileTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Set up your profile'**
  String get onboardingProfileTitle;

  /// No description provided for @onboardingProfileSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Add a photo and username to complete your profile'**
  String get onboardingProfileSubtitle;

  /// No description provided for @username.
  ///
  /// In en_IN, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @usernameAvailable.
  ///
  /// In en_IN, this message translates to:
  /// **'Username is available'**
  String get usernameAvailable;

  /// No description provided for @usernameTaken.
  ///
  /// In en_IN, this message translates to:
  /// **'Username is already taken'**
  String get usernameTaken;

  /// No description provided for @addPhoto.
  ///
  /// In en_IN, this message translates to:
  /// **'Add Photo'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en_IN, this message translates to:
  /// **'Change Photo'**
  String get changePhoto;

  /// No description provided for @onboardingPermissionsTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Enable permissions'**
  String get onboardingPermissionsTitle;

  /// No description provided for @onboardingPermissionsSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'These permissions help us provide a better experience'**
  String get onboardingPermissionsSubtitle;

  /// No description provided for @cameraPermission.
  ///
  /// In en_IN, this message translates to:
  /// **'Camera'**
  String get cameraPermission;

  /// No description provided for @cameraPermissionDesc.
  ///
  /// In en_IN, this message translates to:
  /// **'Take photos and videos'**
  String get cameraPermissionDesc;

  /// No description provided for @microphonePermission.
  ///
  /// In en_IN, this message translates to:
  /// **'Microphone'**
  String get microphonePermission;

  /// No description provided for @microphonePermissionDesc.
  ///
  /// In en_IN, this message translates to:
  /// **'Record audio for videos'**
  String get microphonePermissionDesc;

  /// No description provided for @notificationPermission.
  ///
  /// In en_IN, this message translates to:
  /// **'Notifications'**
  String get notificationPermission;

  /// No description provided for @notificationPermissionDesc.
  ///
  /// In en_IN, this message translates to:
  /// **'Stay updated with latest activity'**
  String get notificationPermissionDesc;

  /// No description provided for @allowAll.
  ///
  /// In en_IN, this message translates to:
  /// **'Allow All'**
  String get allowAll;

  /// No description provided for @onboardingFollowTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'People you may know'**
  String get onboardingFollowTitle;

  /// No description provided for @onboardingFollowSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Follow some accounts to get started'**
  String get onboardingFollowSubtitle;

  /// No description provided for @follow.
  ///
  /// In en_IN, this message translates to:
  /// **'Follow'**
  String get follow;

  /// No description provided for @following.
  ///
  /// In en_IN, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @profileTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @settings.
  ///
  /// In en_IN, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @gigRadius.
  ///
  /// In en_IN, this message translates to:
  /// **'Gig Radius'**
  String get gigRadius;

  /// No description provided for @showOnlyNearbyGigs.
  ///
  /// In en_IN, this message translates to:
  /// **'Show only nearby gigs'**
  String get showOnlyNearbyGigs;

  /// No description provided for @gigRadiusPreferenceSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Limits your job discovery to the immediate local area for faster travel.'**
  String get gigRadiusPreferenceSubtitle;

  /// No description provided for @gigRadiusValue.
  ///
  /// In en_IN, this message translates to:
  /// **'{value} km'**
  String gigRadiusValue(int value);

  /// No description provided for @turnOnCaptions.
  ///
  /// In en_IN, this message translates to:
  /// **'Turn on Captions'**
  String get turnOnCaptions;

  /// No description provided for @showCaptionsWhileWatchingVideos.
  ///
  /// In en_IN, this message translates to:
  /// **'Show captions while watching videos'**
  String get showCaptionsWhileWatchingVideos;

  /// No description provided for @captionSize.
  ///
  /// In en_IN, this message translates to:
  /// **'Caption Size'**
  String get captionSize;

  /// No description provided for @captionSizeSmall.
  ///
  /// In en_IN, this message translates to:
  /// **'Small'**
  String get captionSizeSmall;

  /// No description provided for @captionSizeDefault.
  ///
  /// In en_IN, this message translates to:
  /// **'Default'**
  String get captionSizeDefault;

  /// No description provided for @captionSizeMedium.
  ///
  /// In en_IN, this message translates to:
  /// **'Medium'**
  String get captionSizeMedium;

  /// No description provided for @captionSizeLarge.
  ///
  /// In en_IN, this message translates to:
  /// **'Large'**
  String get captionSizeLarge;

  /// No description provided for @captionSizeExtraLarge.
  ///
  /// In en_IN, this message translates to:
  /// **'Extra Large'**
  String get captionSizeExtraLarge;

  /// No description provided for @captionPreview.
  ///
  /// In en_IN, this message translates to:
  /// **'Caption preview'**
  String get captionPreview;

  /// No description provided for @captionsPreparingTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Captions are being prepared'**
  String get captionsPreparingTitle;

  /// No description provided for @captionsPreparingMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Caption options will appear here as soon as they are ready.'**
  String get captionsPreparingMessage;

  /// No description provided for @helpSupport.
  ///
  /// In en_IN, this message translates to:
  /// **'Help & Support'**
  String get helpSupport;

  /// No description provided for @about.
  ///
  /// In en_IN, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @welcomeToVihi.
  ///
  /// In en_IN, this message translates to:
  /// **'Welcome to ViHi!'**
  String get welcomeToVihi;

  /// No description provided for @logout.
  ///
  /// In en_IN, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Logout'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirmMessage;

  /// No description provided for @feedForYou.
  ///
  /// In en_IN, this message translates to:
  /// **'For You'**
  String get feedForYou;

  /// No description provided for @feedFollowing.
  ///
  /// In en_IN, this message translates to:
  /// **'Following'**
  String get feedFollowing;

  /// No description provided for @feedGigs.
  ///
  /// In en_IN, this message translates to:
  /// **'Gigs'**
  String get feedGigs;

  /// No description provided for @quote.
  ///
  /// In en_IN, this message translates to:
  /// **'Quote'**
  String get quote;

  /// No description provided for @errorGeneric.
  ///
  /// In en_IN, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In en_IN, this message translates to:
  /// **'Connection error. Please check your internet.'**
  String get errorNetwork;

  /// No description provided for @offlineBannerMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'You\'re offline. Some features may be limited.'**
  String get offlineBannerMessage;

  /// No description provided for @errorInvalidOtp.
  ///
  /// In en_IN, this message translates to:
  /// **'Invalid OTP. Please try again.'**
  String get errorInvalidOtp;

  /// No description provided for @pageNotFound.
  ///
  /// In en_IN, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @phoneNumber.
  ///
  /// In en_IN, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @or.
  ///
  /// In en_IN, this message translates to:
  /// **'Or'**
  String get or;

  /// No description provided for @signWithGoogle.
  ///
  /// In en_IN, this message translates to:
  /// **'Sign with Google'**
  String get signWithGoogle;

  /// No description provided for @wrongCodeTryAgain.
  ///
  /// In en_IN, this message translates to:
  /// **'Wrong Code, please try again'**
  String get wrongCodeTryAgain;

  /// No description provided for @failedToGetIdToken.
  ///
  /// In en_IN, this message translates to:
  /// **'Failed to get ID token'**
  String get failedToGetIdToken;

  /// No description provided for @phoneNumberNotSet.
  ///
  /// In en_IN, this message translates to:
  /// **'Phone number not set'**
  String get phoneNumberNotSet;

  /// No description provided for @blockedAccounts.
  ///
  /// In en_IN, this message translates to:
  /// **'Blocked Accounts'**
  String get blockedAccounts;

  /// No description provided for @unblock.
  ///
  /// In en_IN, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @editProfile.
  ///
  /// In en_IN, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @fullName.
  ///
  /// In en_IN, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @gender.
  ///
  /// In en_IN, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @bioAbout.
  ///
  /// In en_IN, this message translates to:
  /// **'Bio / About'**
  String get bioAbout;

  /// No description provided for @phoneNo.
  ///
  /// In en_IN, this message translates to:
  /// **'Phone no.'**
  String get phoneNo;

  /// No description provided for @gigHistory.
  ///
  /// In en_IN, this message translates to:
  /// **'Gig History'**
  String get gigHistory;

  /// No description provided for @quoteHistory.
  ///
  /// In en_IN, this message translates to:
  /// **'Quote History'**
  String get quoteHistory;

  /// No description provided for @profilePosts.
  ///
  /// In en_IN, this message translates to:
  /// **'Posts'**
  String get profilePosts;

  /// No description provided for @profileFollowers.
  ///
  /// In en_IN, this message translates to:
  /// **'Followers'**
  String get profileFollowers;

  /// No description provided for @profileRatings.
  ///
  /// In en_IN, this message translates to:
  /// **'Ratings'**
  String get profileRatings;

  /// No description provided for @profileGigs.
  ///
  /// In en_IN, this message translates to:
  /// **'Gigs'**
  String get profileGigs;

  /// No description provided for @postUploadedSuccess.
  ///
  /// In en_IN, this message translates to:
  /// **'Post uploaded successfully!'**
  String get postUploadedSuccess;

  /// No description provided for @videoFeedComingSoon.
  ///
  /// In en_IN, this message translates to:
  /// **'Video Feed Coming Soon'**
  String get videoFeedComingSoon;

  /// No description provided for @connectBackendToLoadVideos.
  ///
  /// In en_IN, this message translates to:
  /// **'Connect to backend to load videos'**
  String get connectBackendToLoadVideos;

  /// No description provided for @addAudio.
  ///
  /// In en_IN, this message translates to:
  /// **'Add Voiceover'**
  String get addAudio;

  /// No description provided for @royaltyFreeMusic.
  ///
  /// In en_IN, this message translates to:
  /// **'Royalty Free Music'**
  String get royaltyFreeMusic;

  /// No description provided for @browseBuiltInLibrary.
  ///
  /// In en_IN, this message translates to:
  /// **'Browse our built-in library'**
  String get browseBuiltInLibrary;

  /// No description provided for @yourMusic.
  ///
  /// In en_IN, this message translates to:
  /// **'Your Music'**
  String get yourMusic;

  /// No description provided for @pickFromDevice.
  ///
  /// In en_IN, this message translates to:
  /// **'Pick from your device'**
  String get pickFromDevice;

  /// No description provided for @recordVoice.
  ///
  /// In en_IN, this message translates to:
  /// **'Record Voice'**
  String get recordVoice;

  /// No description provided for @recordYourOwnNarration.
  ///
  /// In en_IN, this message translates to:
  /// **'Record your own narration'**
  String get recordYourOwnNarration;

  /// No description provided for @add.
  ///
  /// In en_IN, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @segmentRemoved.
  ///
  /// In en_IN, this message translates to:
  /// **'Segment removed'**
  String get segmentRemoved;

  /// No description provided for @segmentAdded.
  ///
  /// In en_IN, this message translates to:
  /// **'Segment added!'**
  String get segmentAdded;

  /// No description provided for @audioRemoved.
  ///
  /// In en_IN, this message translates to:
  /// **'Audio removed'**
  String get audioRemoved;

  /// No description provided for @exportError.
  ///
  /// In en_IN, this message translates to:
  /// **'Export Error'**
  String get exportError;

  /// No description provided for @failedToRenderVideo.
  ///
  /// In en_IN, this message translates to:
  /// **'Failed to render video'**
  String get failedToRenderVideo;

  /// No description provided for @processingVideo.
  ///
  /// In en_IN, this message translates to:
  /// **'Processing Video...'**
  String get processingVideo;

  /// No description provided for @exporting.
  ///
  /// In en_IN, this message translates to:
  /// **'Exporting...'**
  String get exporting;

  /// No description provided for @failedToDownloadMusic.
  ///
  /// In en_IN, this message translates to:
  /// **'Failed to download music. Try again.'**
  String get failedToDownloadMusic;

  /// No description provided for @libraryMusicApplied.
  ///
  /// In en_IN, this message translates to:
  /// **'Library Music Applied'**
  String get libraryMusicApplied;

  /// No description provided for @camera.
  ///
  /// In en_IN, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en_IN, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @cameraAccess.
  ///
  /// In en_IN, this message translates to:
  /// **'Camera Access'**
  String get cameraAccess;

  /// No description provided for @photoLibraryAccess.
  ///
  /// In en_IN, this message translates to:
  /// **'Photo Library Access'**
  String get photoLibraryAccess;

  /// No description provided for @cameraAccessMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'ViHi uses your camera so you can take a profile photo when you choose. This helps others recognize you.'**
  String get cameraAccessMessage;

  /// No description provided for @photoLibraryAccessMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'ViHi uses your photo library so you can choose a profile photo when you choose. This helps others recognize you.'**
  String get photoLibraryAccessMessage;

  /// No description provided for @openSettings.
  ///
  /// In en_IN, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @cameraDisabled.
  ///
  /// In en_IN, this message translates to:
  /// **'Camera Disabled'**
  String get cameraDisabled;

  /// No description provided for @photosDisabled.
  ///
  /// In en_IN, this message translates to:
  /// **'Photos Disabled'**
  String get photosDisabled;

  /// No description provided for @cameraDisabledMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Camera access is disabled. Open Settings, allow Camera for ViHi, then return here to take photos.'**
  String get cameraDisabledMessage;

  /// No description provided for @photosDisabledMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Photo library access is disabled. Open Settings, allow Photos for ViHi, then return here to select photos.'**
  String get photosDisabledMessage;

  /// No description provided for @deny.
  ///
  /// In en_IN, this message translates to:
  /// **'Deny'**
  String get deny;

  /// No description provided for @ok.
  ///
  /// In en_IN, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @inbox.
  ///
  /// In en_IN, this message translates to:
  /// **'Inbox'**
  String get inbox;

  /// No description provided for @searchInbox.
  ///
  /// In en_IN, this message translates to:
  /// **'Search inbox...'**
  String get searchInbox;

  /// No description provided for @inboxFilterAll.
  ///
  /// In en_IN, this message translates to:
  /// **'All'**
  String get inboxFilterAll;

  /// No description provided for @inboxFilterUnread.
  ///
  /// In en_IN, this message translates to:
  /// **'Unread'**
  String get inboxFilterUnread;

  /// No description provided for @inboxFilterGigs.
  ///
  /// In en_IN, this message translates to:
  /// **'Gigs'**
  String get inboxFilterGigs;

  /// No description provided for @inboxWorkflowQuoteAccepted.
  ///
  /// In en_IN, this message translates to:
  /// **'Quote accepted'**
  String get inboxWorkflowQuoteAccepted;

  /// No description provided for @inboxWorkflowHired.
  ///
  /// In en_IN, this message translates to:
  /// **'Hired'**
  String get inboxWorkflowHired;

  /// No description provided for @inboxWorkflowStartRequested.
  ///
  /// In en_IN, this message translates to:
  /// **'Start requested'**
  String get inboxWorkflowStartRequested;

  /// No description provided for @inboxWorkflowInProgress.
  ///
  /// In en_IN, this message translates to:
  /// **'In progress'**
  String get inboxWorkflowInProgress;

  /// No description provided for @inboxWorkflowCompletionRequested.
  ///
  /// In en_IN, this message translates to:
  /// **'Completion requested'**
  String get inboxWorkflowCompletionRequested;

  /// No description provided for @inboxWorkflowReviewPending.
  ///
  /// In en_IN, this message translates to:
  /// **'Review pending'**
  String get inboxWorkflowReviewPending;

  /// No description provided for @inboxWorkflowCancellationPending.
  ///
  /// In en_IN, this message translates to:
  /// **'Cancellation pending'**
  String get inboxWorkflowCancellationPending;

  /// No description provided for @inboxWorkflowGigUpdate.
  ///
  /// In en_IN, this message translates to:
  /// **'Gig update'**
  String get inboxWorkflowGigUpdate;

  /// No description provided for @inboxWorkflowActiveGigs.
  ///
  /// In en_IN, this message translates to:
  /// **'{count} active gigs'**
  String inboxWorkflowActiveGigs(int count);

  /// No description provided for @typeAMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Type a message...'**
  String get typeAMessage;

  /// No description provided for @messages.
  ///
  /// In en_IN, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @noChatsYet.
  ///
  /// In en_IN, this message translates to:
  /// **'No chats yet'**
  String get noChatsYet;

  /// No description provided for @noChatsDescription.
  ///
  /// In en_IN, this message translates to:
  /// **'When you connect with someone, your conversations will appear here.'**
  String get noChatsDescription;

  /// No description provided for @accept.
  ///
  /// In en_IN, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In en_IN, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @decline.
  ///
  /// In en_IN, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @connectionRequest.
  ///
  /// In en_IN, this message translates to:
  /// **'Connection Request'**
  String get connectionRequest;

  /// No description provided for @viewProfile.
  ///
  /// In en_IN, this message translates to:
  /// **'View Profile'**
  String get viewProfile;

  /// No description provided for @hired.
  ///
  /// In en_IN, this message translates to:
  /// **'Hired'**
  String get hired;

  /// No description provided for @confirmHiring.
  ///
  /// In en_IN, this message translates to:
  /// **'Confirm Hiring'**
  String get confirmHiring;

  /// No description provided for @confirmHiringTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'You\'re about to hire'**
  String get confirmHiringTitle;

  /// No description provided for @addPost.
  ///
  /// In en_IN, this message translates to:
  /// **'Add Post'**
  String get addPost;

  /// No description provided for @newPost.
  ///
  /// In en_IN, this message translates to:
  /// **'New Post'**
  String get newPost;

  /// No description provided for @createGigPost.
  ///
  /// In en_IN, this message translates to:
  /// **'Create Gig Post'**
  String get createGigPost;

  /// No description provided for @selectMedia.
  ///
  /// In en_IN, this message translates to:
  /// **'Select Media'**
  String get selectMedia;

  /// No description provided for @nextStep.
  ///
  /// In en_IN, this message translates to:
  /// **'Next'**
  String get nextStep;

  /// No description provided for @alerts.
  ///
  /// In en_IN, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @noNotifications.
  ///
  /// In en_IN, this message translates to:
  /// **'No notifications yet'**
  String get noNotifications;

  /// No description provided for @noNotificationsDescription.
  ///
  /// In en_IN, this message translates to:
  /// **'When you get notifications, they\'ll show up here.'**
  String get noNotificationsDescription;

  /// No description provided for @ratingsAndReviews.
  ///
  /// In en_IN, this message translates to:
  /// **'Ratings & Reviews'**
  String get ratingsAndReviews;

  /// No description provided for @notificationSettings.
  ///
  /// In en_IN, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettings;

  /// No description provided for @language.
  ///
  /// In en_IN, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @locationSettings.
  ///
  /// In en_IN, this message translates to:
  /// **'Location Settings'**
  String get locationSettings;

  /// No description provided for @clearCache.
  ///
  /// In en_IN, this message translates to:
  /// **'Clear cache'**
  String get clearCache;

  /// No description provided for @cacheCleared.
  ///
  /// In en_IN, this message translates to:
  /// **'Cache cleared'**
  String get cacheCleared;

  /// No description provided for @reportProblem.
  ///
  /// In en_IN, this message translates to:
  /// **'Report Problem'**
  String get reportProblem;

  /// No description provided for @account.
  ///
  /// In en_IN, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @preferences.
  ///
  /// In en_IN, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @support.
  ///
  /// In en_IN, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @continueToChat.
  ///
  /// In en_IN, this message translates to:
  /// **'Continue to chat'**
  String get continueToChat;

  /// No description provided for @youAreHired.
  ///
  /// In en_IN, this message translates to:
  /// **'You are Hired!'**
  String get youAreHired;

  /// No description provided for @hiredExclamation.
  ///
  /// In en_IN, this message translates to:
  /// **'Hired!'**
  String get hiredExclamation;

  /// No description provided for @youHaveBeenHiredBy.
  ///
  /// In en_IN, this message translates to:
  /// **'You have been hired by {name}!\nTime to get to work.'**
  String youHaveBeenHiredBy(String name);

  /// No description provided for @hiringOfConfirmed.
  ///
  /// In en_IN, this message translates to:
  /// **'Hiring of {name} is confirmed!\nHelp is on the way.'**
  String hiringOfConfirmed(String name);

  /// No description provided for @yesHire.
  ///
  /// In en_IN, this message translates to:
  /// **'Yes, hire'**
  String get yesHire;

  /// No description provided for @confirmHiringQuestion.
  ///
  /// In en_IN, this message translates to:
  /// **'Confirm Hiring?'**
  String get confirmHiringQuestion;

  /// No description provided for @areYouSureWantToHire.
  ///
  /// In en_IN, this message translates to:
  /// **'Are you sure you want to hire\n{name}?'**
  String areYouSureWantToHire(String name);

  /// No description provided for @notificationsDisabled.
  ///
  /// In en_IN, this message translates to:
  /// **'Notifications Disabled'**
  String get notificationsDisabled;

  /// No description provided for @notificationsDisabledMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Notifications are disabled. Open Settings, allow Notifications for ViHi, then return here to receive updates.'**
  String get notificationsDisabledMessage;

  /// No description provided for @locationDisabled.
  ///
  /// In en_IN, this message translates to:
  /// **'Location Disabled'**
  String get locationDisabled;

  /// No description provided for @locationDisabledMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Location access is disabled. Open Settings, allow Location for ViHi, then return here to use this feature.'**
  String get locationDisabledMessage;

  /// No description provided for @reportUser.
  ///
  /// In en_IN, this message translates to:
  /// **'Report User'**
  String get reportUser;

  /// No description provided for @reportUserMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Please select the reason for reporting this user.'**
  String get reportUserMessage;

  /// No description provided for @report.
  ///
  /// In en_IN, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @reportWhyTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Why are you reporting this account?'**
  String get reportWhyTitle;

  /// No description provided for @reportWhySubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Your report is anonymous and helps keep ViHi safe.'**
  String get reportWhySubtitle;

  /// No description provided for @reportWhyPostTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Why are you reporting this post?'**
  String get reportWhyPostTitle;

  /// No description provided for @reportWhyPostSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Your report is anonymous and helps keep ViHi safe.'**
  String get reportWhyPostSubtitle;

  /// No description provided for @reportReasonFake.
  ///
  /// In en_IN, this message translates to:
  /// **'Fake or impersonating someone'**
  String get reportReasonFake;

  /// No description provided for @reportReasonScam.
  ///
  /// In en_IN, this message translates to:
  /// **'Scam or fraudulent activity'**
  String get reportReasonScam;

  /// No description provided for @reportReasonMisleading.
  ///
  /// In en_IN, this message translates to:
  /// **'Misleading service provider information'**
  String get reportReasonMisleading;

  /// No description provided for @reportReasonHarassment.
  ///
  /// In en_IN, this message translates to:
  /// **'Harassment or abusive behavior'**
  String get reportReasonHarassment;

  /// No description provided for @reportReasonSpam.
  ///
  /// In en_IN, this message translates to:
  /// **'Spam account'**
  String get reportReasonSpam;

  /// No description provided for @reportReasonIllegal.
  ///
  /// In en_IN, this message translates to:
  /// **'Offering illegal or unsafe services'**
  String get reportReasonIllegal;

  /// No description provided for @reportReasonSuspicious.
  ///
  /// In en_IN, this message translates to:
  /// **'Suspicious activity'**
  String get reportReasonSuspicious;

  /// No description provided for @reportReasonOther.
  ///
  /// In en_IN, this message translates to:
  /// **'Other'**
  String get reportReasonOther;

  /// No description provided for @reportOtherPlaceholder.
  ///
  /// In en_IN, this message translates to:
  /// **'Write your reason of report here.'**
  String get reportOtherPlaceholder;

  /// No description provided for @reportThanksTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Report Submitted!'**
  String get reportThanksTitle;

  /// No description provided for @reportThanksMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Thanks for letting us know. Our team will review this shortly. Your report is confidential.'**
  String get reportThanksMessage;

  /// No description provided for @reportThanksButton.
  ///
  /// In en_IN, this message translates to:
  /// **'Home'**
  String get reportThanksButton;

  /// No description provided for @reportAndBlock.
  ///
  /// In en_IN, this message translates to:
  /// **'Report and Block'**
  String get reportAndBlock;

  /// No description provided for @blockUsername.
  ///
  /// In en_IN, this message translates to:
  /// **'Block {username}'**
  String blockUsername(String username);

  /// No description provided for @blockUser.
  ///
  /// In en_IN, this message translates to:
  /// **'Block User'**
  String get blockUser;

  /// No description provided for @blockUserMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Are you sure you want to block this user? You will no longer receive messages from them.'**
  String get blockUserMessage;

  /// No description provided for @chatSafetyActionError.
  ///
  /// In en_IN, this message translates to:
  /// **'Unable to complete this action right now.'**
  String get chatSafetyActionError;

  /// No description provided for @chatSafetyStatusError.
  ///
  /// In en_IN, this message translates to:
  /// **'We couldn\'t verify the block status for this conversation.'**
  String get chatSafetyStatusError;

  /// No description provided for @chatDeleteChat.
  ///
  /// In en_IN, this message translates to:
  /// **'Delete chat'**
  String get chatDeleteChat;

  /// No description provided for @chatDeleteChatTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Delete this chat?'**
  String get chatDeleteChatTitle;

  /// No description provided for @chatDeleteChatMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'This conversation will be removed from your inbox.'**
  String get chatDeleteChatMessage;

  /// No description provided for @chatDeleteChatSuccess.
  ///
  /// In en_IN, this message translates to:
  /// **'Chat deleted'**
  String get chatDeleteChatSuccess;

  /// No description provided for @chatUnblockTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Unblock {username}?'**
  String chatUnblockTitle(String username);

  /// No description provided for @chatUnblockMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'They will be able to message you again.'**
  String get chatUnblockMessage;

  /// No description provided for @chatBlockedByPeerTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'You can\'t message this account'**
  String get chatBlockedByPeerTitle;

  /// No description provided for @chatBlockedByPeerMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'This account has restricted this conversation.'**
  String get chatBlockedByPeerMessage;

  /// No description provided for @chatBlockedByYouMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'You blocked this account. Unblock them to send messages again.'**
  String get chatBlockedByYouMessage;

  /// No description provided for @chatBlockedSendMessageError.
  ///
  /// In en_IN, this message translates to:
  /// **'You can no longer send messages in this conversation.'**
  String get chatBlockedSendMessageError;

  /// No description provided for @chatBlockSuccess.
  ///
  /// In en_IN, this message translates to:
  /// **'{username} blocked'**
  String chatBlockSuccess(String username);

  /// No description provided for @chatUnblockSuccess.
  ///
  /// In en_IN, this message translates to:
  /// **'{username} unblocked'**
  String chatUnblockSuccess(String username);

  /// No description provided for @block.
  ///
  /// In en_IN, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @shareProfile.
  ///
  /// In en_IN, this message translates to:
  /// **'Share profile'**
  String get shareProfile;

  /// No description provided for @profileTabVideos.
  ///
  /// In en_IN, this message translates to:
  /// **'Videos'**
  String get profileTabVideos;

  /// No description provided for @profileTabGigsPosted.
  ///
  /// In en_IN, this message translates to:
  /// **'Gigs Posted'**
  String get profileTabGigsPosted;

  /// No description provided for @profileTabGigsDone.
  ///
  /// In en_IN, this message translates to:
  /// **'Gigs Done'**
  String get profileTabGigsDone;

  /// No description provided for @profileTabSaved.
  ///
  /// In en_IN, this message translates to:
  /// **'Saved'**
  String get profileTabSaved;

  /// No description provided for @genderMale.
  ///
  /// In en_IN, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en_IN, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderOther.
  ///
  /// In en_IN, this message translates to:
  /// **'Other'**
  String get genderOther;

  /// No description provided for @genderPreferNotToSay.
  ///
  /// In en_IN, this message translates to:
  /// **'Prefer not to say'**
  String get genderPreferNotToSay;

  /// No description provided for @dateOfBirth.
  ///
  /// In en_IN, this message translates to:
  /// **'Date of birth'**
  String get dateOfBirth;

  /// No description provided for @country.
  ///
  /// In en_IN, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @change.
  ///
  /// In en_IN, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @nextUsernameChange.
  ///
  /// In en_IN, this message translates to:
  /// **'Next change: {date}'**
  String nextUsernameChange(String date);

  /// No description provided for @tapAgainToExit.
  ///
  /// In en_IN, this message translates to:
  /// **'Tap again to Exit'**
  String get tapAgainToExit;

  /// No description provided for @stopExportTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Stop export?'**
  String get stopExportTitle;

  /// No description provided for @backToEditorExportMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'If you go back to the editor, the current export will be stopped and you\'ll need to export again. Go back?'**
  String get backToEditorExportMessage;

  /// No description provided for @backExportGoBackMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'If you go back, export will be stopped and you\'ll need to export again. Continue?'**
  String get backExportGoBackMessage;

  /// No description provided for @goBack.
  ///
  /// In en_IN, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @stay.
  ///
  /// In en_IN, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @select.
  ///
  /// In en_IN, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @mediaPickerRecents.
  ///
  /// In en_IN, this message translates to:
  /// **'Recents'**
  String get mediaPickerRecents;

  /// No description provided for @mediaPickerPhotos.
  ///
  /// In en_IN, this message translates to:
  /// **'Photos'**
  String get mediaPickerPhotos;

  /// No description provided for @mediaPickerVideos.
  ///
  /// In en_IN, this message translates to:
  /// **'Videos'**
  String get mediaPickerVideos;

  /// No description provided for @mediaPickerAllAlbums.
  ///
  /// In en_IN, this message translates to:
  /// **'All Albums'**
  String get mediaPickerAllAlbums;

  /// No description provided for @mediaPickerSelectAlbum.
  ///
  /// In en_IN, this message translates to:
  /// **'Select album'**
  String get mediaPickerSelectAlbum;

  /// No description provided for @updateReadyTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Update ready'**
  String get updateReadyTitle;

  /// No description provided for @updateReadyMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Restart now to apply the latest changes.'**
  String get updateReadyMessage;

  /// No description provided for @restartNow.
  ///
  /// In en_IN, this message translates to:
  /// **'Restart Now'**
  String get restartNow;

  /// No description provided for @remindMeIn5Min.
  ///
  /// In en_IN, this message translates to:
  /// **'Remind me in 5 min'**
  String get remindMeIn5Min;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Update available'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'A new version is available on the Play Store. Update now to get the latest features.'**
  String get updateAvailableMessage;

  /// No description provided for @update.
  ///
  /// In en_IN, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @appUpdate.
  ///
  /// In en_IN, this message translates to:
  /// **'App update'**
  String get appUpdate;

  /// No description provided for @appStore.
  ///
  /// In en_IN, this message translates to:
  /// **'App Store'**
  String get appStore;

  /// No description provided for @playStore.
  ///
  /// In en_IN, this message translates to:
  /// **'Play Store'**
  String get playStore;

  /// No description provided for @shorebird.
  ///
  /// In en_IN, this message translates to:
  /// **'Shorebird'**
  String get shorebird;

  /// No description provided for @appUpdateInstalledVersion.
  ///
  /// In en_IN, this message translates to:
  /// **'Current version'**
  String get appUpdateInstalledVersion;

  /// No description provided for @appUpdateCheckAgain.
  ///
  /// In en_IN, this message translates to:
  /// **'Check again'**
  String get appUpdateCheckAgain;

  /// No description provided for @appUpdateCheckAgainCountdown.
  ///
  /// In en_IN, this message translates to:
  /// **'Check again in {seconds}s'**
  String appUpdateCheckAgainCountdown(int seconds);

  /// No description provided for @appUpdateStatusNotChecked.
  ///
  /// In en_IN, this message translates to:
  /// **'Not checked yet'**
  String get appUpdateStatusNotChecked;

  /// No description provided for @appUpdateStatusUnsupported.
  ///
  /// In en_IN, this message translates to:
  /// **'Unavailable'**
  String get appUpdateStatusUnsupported;

  /// No description provided for @appUpdateStatusChecking.
  ///
  /// In en_IN, this message translates to:
  /// **'Checking for updates...'**
  String get appUpdateStatusChecking;

  /// No description provided for @appUpdateStatusUpToDate.
  ///
  /// In en_IN, this message translates to:
  /// **'Up to date'**
  String get appUpdateStatusUpToDate;

  /// No description provided for @appUpdateStatusAvailable.
  ///
  /// In en_IN, this message translates to:
  /// **'Update available'**
  String get appUpdateStatusAvailable;

  /// No description provided for @appUpdateStatusInProgress.
  ///
  /// In en_IN, this message translates to:
  /// **'Update in progress'**
  String get appUpdateStatusInProgress;

  /// No description provided for @appUpdateStatusDownloaded.
  ///
  /// In en_IN, this message translates to:
  /// **'Ready to finish'**
  String get appUpdateStatusDownloaded;

  /// No description provided for @appUpdateStatusOpenStore.
  ///
  /// In en_IN, this message translates to:
  /// **'Open in Play Store'**
  String get appUpdateStatusOpenStore;

  /// No description provided for @appUpdateStatusError.
  ///
  /// In en_IN, this message translates to:
  /// **'Couldn\'t check right now'**
  String get appUpdateStatusError;

  /// No description provided for @appUpdateDownloadUpdate.
  ///
  /// In en_IN, this message translates to:
  /// **'Update now'**
  String get appUpdateDownloadUpdate;

  /// No description provided for @appUpdateRestartToInstall.
  ///
  /// In en_IN, this message translates to:
  /// **'Restart to finish'**
  String get appUpdateRestartToInstall;

  /// No description provided for @appUpdateOpenPlayStore.
  ///
  /// In en_IN, this message translates to:
  /// **'Open Play Store'**
  String get appUpdateOpenPlayStore;

  /// No description provided for @appUpdateDownloadPatch.
  ///
  /// In en_IN, this message translates to:
  /// **'Update now'**
  String get appUpdateDownloadPatch;

  /// No description provided for @appUpdateInstallNow.
  ///
  /// In en_IN, this message translates to:
  /// **'Install now'**
  String get appUpdateInstallNow;

  /// No description provided for @appUpdateRequiredFromPlayStore.
  ///
  /// In en_IN, this message translates to:
  /// **'Required from Play Store'**
  String get appUpdateRequiredFromPlayStore;

  /// No description provided for @appUpdatePatchForCurrentVersion.
  ///
  /// In en_IN, this message translates to:
  /// **'Patch for current version'**
  String get appUpdatePatchForCurrentVersion;

  /// No description provided for @appUpdateShorebirdOutdated.
  ///
  /// In en_IN, this message translates to:
  /// **'Patch available'**
  String get appUpdateShorebirdOutdated;

  /// No description provided for @appUpdateShorebirdRestartRequired.
  ///
  /// In en_IN, this message translates to:
  /// **'Restart required'**
  String get appUpdateShorebirdRestartRequired;

  /// No description provided for @appUpdateShorebirdUnavailable.
  ///
  /// In en_IN, this message translates to:
  /// **'Unavailable in this build'**
  String get appUpdateShorebirdUnavailable;

  /// No description provided for @appUpdateShorebirdBlockedByPlayStore.
  ///
  /// In en_IN, this message translates to:
  /// **'Play Store update takes priority'**
  String get appUpdateShorebirdBlockedByPlayStore;

  /// No description provided for @appUpdateIosTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Updates come through the App Store'**
  String get appUpdateIosTitle;

  /// No description provided for @appUpdateIosPlaceholder.
  ///
  /// In en_IN, this message translates to:
  /// **'Install new versions from the App Store on iPhone. If an already-downloaded update needs a restart, you can finish it here.'**
  String get appUpdateIosPlaceholder;

  /// No description provided for @appUpdateCheckingMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'We\'re checking whether a newer version is available for your app.'**
  String get appUpdateCheckingMessage;

  /// No description provided for @appUpdateUpToDateMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'You already have the latest available version of the app.'**
  String get appUpdateUpToDateMessage;

  /// No description provided for @appUpdateAvailableMessageSimple.
  ///
  /// In en_IN, this message translates to:
  /// **'A newer version of the app is ready. Update now to keep everything current.'**
  String get appUpdateAvailableMessageSimple;

  /// No description provided for @appUpdateStoreRequiredCardMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'A newer required version is available in the Play Store. Install it now so store releases always stay ahead of patches.'**
  String get appUpdateStoreRequiredCardMessage;

  /// No description provided for @appUpdateStoreInProgressCardMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'The required Play Store update is already in progress. Keep the app open until it finishes.'**
  String get appUpdateStoreInProgressCardMessage;

  /// No description provided for @appUpdateStoreInstallReadyCardMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'The required Play Store update is ready to finish installing.'**
  String get appUpdateStoreInstallReadyCardMessage;

  /// No description provided for @appUpdateInProgressMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Your update is being prepared. Keep the app open until it finishes.'**
  String get appUpdateInProgressMessage;

  /// No description provided for @appUpdateReadyMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'The update has been downloaded. Restart the app to finish installing it.'**
  String get appUpdateReadyMessage;

  /// No description provided for @appUpdatePatchAvailableMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'A patch is available for the version already installed on this device.'**
  String get appUpdatePatchAvailableMessage;

  /// No description provided for @appUpdatePatchReadyAutoRestartMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'The patch is ready. Restart now and the app will relaunch automatically.'**
  String get appUpdatePatchReadyAutoRestartMessage;

  /// No description provided for @appUpdateCloseAppToApply.
  ///
  /// In en_IN, this message translates to:
  /// **'Close app to apply'**
  String get appUpdateCloseAppToApply;

  /// No description provided for @appUpdateReopenManuallyMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Update downloaded. Close and reopen the app to apply it.'**
  String get appUpdateReopenManuallyMessage;

  /// No description provided for @appUpdateOpenStoreMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Get the latest version from the Play Store.'**
  String get appUpdateOpenStoreMessage;

  /// No description provided for @appUpdateStoreRequiredTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Required from Play Store'**
  String get appUpdateStoreRequiredTitle;

  /// No description provided for @appUpdateStoreRequiredMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'A newer store version is required before this app can keep receiving the right updates. Update from Google Play to continue.'**
  String get appUpdateStoreRequiredMessage;

  /// No description provided for @appUpdateStoreInstallRequiredTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Finish required Play Store update'**
  String get appUpdateStoreInstallRequiredTitle;

  /// No description provided for @appUpdateStoreInstallRequiredMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'The required Play Store update is ready to install. Finish installing it now so this device stays on the latest supported version.'**
  String get appUpdateStoreInstallRequiredMessage;

  /// No description provided for @appUpdateUnsupportedBuildTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Updates aren\'t available in this build'**
  String get appUpdateUnsupportedBuildTitle;

  /// No description provided for @appUpdateUnsupportedBuildMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Install the Play Store version of the app on this device to receive updates here.'**
  String get appUpdateUnsupportedBuildMessage;

  /// No description provided for @appUpdateErrorMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'We couldn\'t complete the update check right now. Please try again in a moment.'**
  String get appUpdateErrorMessage;

  /// No description provided for @appUpdateCurrentPatch.
  ///
  /// In en_IN, this message translates to:
  /// **'Current patch: {number}'**
  String appUpdateCurrentPatch(int number);

  /// No description provided for @appUpdateNextPatch.
  ///
  /// In en_IN, this message translates to:
  /// **'Downloaded patch: {number}'**
  String appUpdateNextPatch(int number);

  /// No description provided for @appUpdateAvailableVersionCode.
  ///
  /// In en_IN, this message translates to:
  /// **'Available version code: {code}'**
  String appUpdateAvailableVersionCode(int code);

  /// No description provided for @appUpdateStalenessDays.
  ///
  /// In en_IN, this message translates to:
  /// **'Available for {days} day(s)'**
  String appUpdateStalenessDays(int days);

  /// No description provided for @shareWith.
  ///
  /// In en_IN, this message translates to:
  /// **'Share with'**
  String get shareWith;

  /// No description provided for @whatsapp.
  ///
  /// In en_IN, this message translates to:
  /// **'Whatsapp'**
  String get whatsapp;

  /// No description provided for @whatsappStatus.
  ///
  /// In en_IN, this message translates to:
  /// **'Whatsapp Status'**
  String get whatsappStatus;

  /// No description provided for @snapchat.
  ///
  /// In en_IN, this message translates to:
  /// **'Snapchat'**
  String get snapchat;

  /// No description provided for @copyLink.
  ///
  /// In en_IN, this message translates to:
  /// **'Copy Link'**
  String get copyLink;

  /// No description provided for @share.
  ///
  /// In en_IN, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @send.
  ///
  /// In en_IN, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @linkCopied.
  ///
  /// In en_IN, this message translates to:
  /// **'Link copied to clipboard'**
  String get linkCopied;

  /// No description provided for @gigRibbonView.
  ///
  /// In en_IN, this message translates to:
  /// **'View'**
  String get gigRibbonView;

  /// No description provided for @gigDetailsUrgent.
  ///
  /// In en_IN, this message translates to:
  /// **'Urgent'**
  String get gigDetailsUrgent;

  /// No description provided for @gigDetailsGigCompleted.
  ///
  /// In en_IN, this message translates to:
  /// **'Gig Completed'**
  String get gigDetailsGigCompleted;

  /// No description provided for @gigDetailsGigInProgress.
  ///
  /// In en_IN, this message translates to:
  /// **'Gig In Progress'**
  String get gigDetailsGigInProgress;

  /// No description provided for @gigDetailsEngineerArriving.
  ///
  /// In en_IN, this message translates to:
  /// **'Engineer Arriving'**
  String get gigDetailsEngineerArriving;

  /// No description provided for @gigDetailsGigStartPending.
  ///
  /// In en_IN, this message translates to:
  /// **'Gig Start Pending'**
  String get gigDetailsGigStartPending;

  /// No description provided for @gigDetailsCancelGig.
  ///
  /// In en_IN, this message translates to:
  /// **'Cancel Gig'**
  String get gigDetailsCancelGig;

  /// No description provided for @gigDetailsReject.
  ///
  /// In en_IN, this message translates to:
  /// **'Reject'**
  String get gigDetailsReject;

  /// No description provided for @gigDetailsStart.
  ///
  /// In en_IN, this message translates to:
  /// **'Start'**
  String get gigDetailsStart;

  /// No description provided for @gigDetailsHire.
  ///
  /// In en_IN, this message translates to:
  /// **'Hire'**
  String get gigDetailsHire;

  /// No description provided for @gigDetailsMarkAsDone.
  ///
  /// In en_IN, this message translates to:
  /// **'Mark as Done'**
  String get gigDetailsMarkAsDone;

  /// No description provided for @gigHistoryAll.
  ///
  /// In en_IN, this message translates to:
  /// **'All'**
  String get gigHistoryAll;

  /// No description provided for @gigHistoryThisMonth.
  ///
  /// In en_IN, this message translates to:
  /// **'This month'**
  String get gigHistoryThisMonth;

  /// No description provided for @gigHistoryCompleted.
  ///
  /// In en_IN, this message translates to:
  /// **'Completed'**
  String get gigHistoryCompleted;

  /// No description provided for @gigHistoryEmpty.
  ///
  /// In en_IN, this message translates to:
  /// **'No gigs yet.'**
  String get gigHistoryEmpty;

  /// No description provided for @quoteHistoryAll.
  ///
  /// In en_IN, this message translates to:
  /// **'All'**
  String get quoteHistoryAll;

  /// No description provided for @quoteHistoryHired.
  ///
  /// In en_IN, this message translates to:
  /// **'Hired'**
  String get quoteHistoryHired;

  /// No description provided for @quoteHistoryPending.
  ///
  /// In en_IN, this message translates to:
  /// **'Pending'**
  String get quoteHistoryPending;

  /// No description provided for @quoteHistoryRejected.
  ///
  /// In en_IN, this message translates to:
  /// **'Rejected'**
  String get quoteHistoryRejected;

  /// No description provided for @notificationsTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsPauseAllTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Pause all'**
  String get notificationsPauseAllTitle;

  /// No description provided for @notificationsPauseAllSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Temporarily pause all notifications'**
  String get notificationsPauseAllSubtitle;

  /// No description provided for @notificationsPushOnlyInfo.
  ///
  /// In en_IN, this message translates to:
  /// **'These settings affect push notifications only. In-app alerts and chat banners will still appear.'**
  String get notificationsPushOnlyInfo;

  /// No description provided for @notificationsSystemAlerts.
  ///
  /// In en_IN, this message translates to:
  /// **'System Alerts'**
  String get notificationsSystemAlerts;

  /// No description provided for @notificationsSocialSection.
  ///
  /// In en_IN, this message translates to:
  /// **'Social'**
  String get notificationsSocialSection;

  /// No description provided for @notificationsNewGigPostings.
  ///
  /// In en_IN, this message translates to:
  /// **'New Gig Postings'**
  String get notificationsNewGigPostings;

  /// No description provided for @notificationsQuoteStatusUpdates.
  ///
  /// In en_IN, this message translates to:
  /// **'Quote Status Updates'**
  String get notificationsQuoteStatusUpdates;

  /// No description provided for @notificationsLikes.
  ///
  /// In en_IN, this message translates to:
  /// **'Likes'**
  String get notificationsLikes;

  /// No description provided for @notificationsFollows.
  ///
  /// In en_IN, this message translates to:
  /// **'Follows'**
  String get notificationsFollows;

  /// No description provided for @notificationsMessagesSection.
  ///
  /// In en_IN, this message translates to:
  /// **'Messages'**
  String get notificationsMessagesSection;

  /// No description provided for @notificationsDirectMessages.
  ///
  /// In en_IN, this message translates to:
  /// **'Direct Messages'**
  String get notificationsDirectMessages;

  /// No description provided for @notificationsComments.
  ///
  /// In en_IN, this message translates to:
  /// **'Comments'**
  String get notificationsComments;

  /// No description provided for @notificationsMentions.
  ///
  /// In en_IN, this message translates to:
  /// **'Mentions'**
  String get notificationsMentions;

  /// No description provided for @notificationsReplies.
  ///
  /// In en_IN, this message translates to:
  /// **'Replies'**
  String get notificationsReplies;

  /// No description provided for @notificationsVideoSection.
  ///
  /// In en_IN, this message translates to:
  /// **'Video'**
  String get notificationsVideoSection;

  /// No description provided for @notificationsVideoUpdates.
  ///
  /// In en_IN, this message translates to:
  /// **'Video Updates'**
  String get notificationsVideoUpdates;

  /// No description provided for @notificationsPromotionSection.
  ///
  /// In en_IN, this message translates to:
  /// **'Promotion'**
  String get notificationsPromotionSection;

  /// No description provided for @notificationsPersonalizedOffers.
  ///
  /// In en_IN, this message translates to:
  /// **'Personalized offers'**
  String get notificationsPersonalizedOffers;

  /// No description provided for @notificationsNewsletter.
  ///
  /// In en_IN, this message translates to:
  /// **'Newsletter'**
  String get notificationsNewsletter;

  /// No description provided for @contactSupportIntro.
  ///
  /// In en_IN, this message translates to:
  /// **'Contact us or report the issue below. Our team will reach out to you as soon as it would be possible.'**
  String get contactSupportIntro;

  /// No description provided for @contactSupportSectionCustomerSupport.
  ///
  /// In en_IN, this message translates to:
  /// **'Customer Support'**
  String get contactSupportSectionCustomerSupport;

  /// No description provided for @contactSupportEmailLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Email address'**
  String get contactSupportEmailLabel;

  /// No description provided for @contactSupportEmailValue.
  ///
  /// In en_IN, this message translates to:
  /// **'hello@neosenth.com'**
  String get contactSupportEmailValue;

  /// No description provided for @contactSupportReportProblemSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Submit an issue or a technical complaint here'**
  String get contactSupportReportProblemSubtitle;

  /// No description provided for @helpSupportSectionContactUs.
  ///
  /// In en_IN, this message translates to:
  /// **'Contact Us'**
  String get helpSupportSectionContactUs;

  /// No description provided for @helpSupportSectionFaq.
  ///
  /// In en_IN, this message translates to:
  /// **'Frequently Asked Questions'**
  String get helpSupportSectionFaq;

  /// No description provided for @helpSupportContactSupportButton.
  ///
  /// In en_IN, this message translates to:
  /// **'Contact Support'**
  String get helpSupportContactSupportButton;

  /// No description provided for @helpSupportFaqQ1.
  ///
  /// In en_IN, this message translates to:
  /// **'How to post a gig?'**
  String get helpSupportFaqQ1;

  /// No description provided for @helpSupportFaqA1.
  ///
  /// In en_IN, this message translates to:
  /// **'Go to the Feed tab and tap the + button, or open the Gigs section and tap \"Post a gig\". Fill in the details and publish.'**
  String get helpSupportFaqA1;

  /// No description provided for @helpSupportFaqQ2.
  ///
  /// In en_IN, this message translates to:
  /// **'What payment methods are supported?'**
  String get helpSupportFaqQ2;

  /// No description provided for @helpSupportFaqA2.
  ///
  /// In en_IN, this message translates to:
  /// **'We support card payments, UPI, and wallet. You can add or change payment methods in Settings.'**
  String get helpSupportFaqA2;

  /// No description provided for @helpSupportFaqQ3.
  ///
  /// In en_IN, this message translates to:
  /// **'How do I verify my account?'**
  String get helpSupportFaqQ3;

  /// No description provided for @helpSupportFaqA3.
  ///
  /// In en_IN, this message translates to:
  /// **'Complete your profile and add a phone number. We may send a verification code or link to verify your identity.'**
  String get helpSupportFaqA3;

  /// No description provided for @helpSupportFaqQ4.
  ///
  /// In en_IN, this message translates to:
  /// **'Can I cancel a hired service?'**
  String get helpSupportFaqQ4;

  /// No description provided for @helpSupportFaqA4.
  ///
  /// In en_IN, this message translates to:
  /// **'Yes. Open the gig or quote details and use \"Cancel\" before work starts. Refunds follow our cancellation policy.'**
  String get helpSupportFaqA4;

  /// No description provided for @reportProblemIssueTitleLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Issue Title'**
  String get reportProblemIssueTitleLabel;

  /// No description provided for @reportProblemIssueTitleHint.
  ///
  /// In en_IN, this message translates to:
  /// **'eg. Unable to upload gig video'**
  String get reportProblemIssueTitleHint;

  /// No description provided for @reportProblemDescriptionLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Description'**
  String get reportProblemDescriptionLabel;

  /// No description provided for @reportProblemDescriptionHint.
  ///
  /// In en_IN, this message translates to:
  /// **'Describe your problem here'**
  String get reportProblemDescriptionHint;

  /// No description provided for @reportProblemSupportingText.
  ///
  /// In en_IN, this message translates to:
  /// **'Supporting text'**
  String get reportProblemSupportingText;

  /// No description provided for @reportProblemUploadProofLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Upload Proof'**
  String get reportProblemUploadProofLabel;

  /// No description provided for @reportProblemUploadButtonTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Add Images or Videos'**
  String get reportProblemUploadButtonTitle;

  /// No description provided for @reportProblemUploadButtonSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Upto 3 files (Max 100MB each)'**
  String get reportProblemUploadButtonSubtitle;

  /// No description provided for @reportProblemSubmitButton.
  ///
  /// In en_IN, this message translates to:
  /// **'Submit'**
  String get reportProblemSubmitButton;

  /// No description provided for @customerReviews.
  ///
  /// In en_IN, this message translates to:
  /// **'Customer reviews'**
  String get customerReviews;

  /// No description provided for @gigDetailsAccept.
  ///
  /// In en_IN, this message translates to:
  /// **'Accept'**
  String get gigDetailsAccept;

  /// No description provided for @gigQuoteUnavailable.
  ///
  /// In en_IN, this message translates to:
  /// **'QUOTE (Unavailable)'**
  String get gigQuoteUnavailable;

  /// No description provided for @gigViewQuote.
  ///
  /// In en_IN, this message translates to:
  /// **'VIEW QUOTE'**
  String get gigViewQuote;

  /// No description provided for @gigQuoteAction.
  ///
  /// In en_IN, this message translates to:
  /// **'QUOTE'**
  String get gigQuoteAction;

  /// No description provided for @selectedDate.
  ///
  /// In en_IN, this message translates to:
  /// **'Selected Date'**
  String get selectedDate;

  /// No description provided for @myQuotesTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'My Quotes'**
  String get myQuotesTitle;

  /// No description provided for @quotesFilterAll.
  ///
  /// In en_IN, this message translates to:
  /// **'All'**
  String get quotesFilterAll;

  /// No description provided for @quotesFilterHired.
  ///
  /// In en_IN, this message translates to:
  /// **'Hired'**
  String get quotesFilterHired;

  /// No description provided for @quotesFilterPending.
  ///
  /// In en_IN, this message translates to:
  /// **'Pending'**
  String get quotesFilterPending;

  /// No description provided for @quotesFilterRejected.
  ///
  /// In en_IN, this message translates to:
  /// **'Rejected'**
  String get quotesFilterRejected;

  /// No description provided for @quotesNoQuotes.
  ///
  /// In en_IN, this message translates to:
  /// **'No quotes yet.'**
  String get quotesNoQuotes;

  /// No description provided for @quotesCancelConfirmTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Cancel this Quote?'**
  String get quotesCancelConfirmTitle;

  /// No description provided for @quotesCancelConfirmMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Are you sure you want to cancel this quote? This action cannot be undone.'**
  String get quotesCancelConfirmMessage;

  /// No description provided for @quotesKeepQuote.
  ///
  /// In en_IN, this message translates to:
  /// **'Keep Quote'**
  String get quotesKeepQuote;

  /// No description provided for @quotesConfirmCancel.
  ///
  /// In en_IN, this message translates to:
  /// **'Confirm Cancel'**
  String get quotesConfirmCancel;

  /// No description provided for @quotesCancelSuccess.
  ///
  /// In en_IN, this message translates to:
  /// **'Quote cancelled successfully'**
  String get quotesCancelSuccess;

  /// No description provided for @quotesCancelError.
  ///
  /// In en_IN, this message translates to:
  /// **'Failed to cancel quote'**
  String get quotesCancelError;

  /// No description provided for @quotesViewDetails.
  ///
  /// In en_IN, this message translates to:
  /// **'View Details'**
  String get quotesViewDetails;

  /// No description provided for @quotesCancelling.
  ///
  /// In en_IN, this message translates to:
  /// **'Cancelling...'**
  String get quotesCancelling;

  /// No description provided for @quotesCancelQuote.
  ///
  /// In en_IN, this message translates to:
  /// **'Cancel Quote'**
  String get quotesCancelQuote;

  /// No description provided for @quotesStatusPending.
  ///
  /// In en_IN, this message translates to:
  /// **'PENDING'**
  String get quotesStatusPending;

  /// No description provided for @quotesStatusAccepted.
  ///
  /// In en_IN, this message translates to:
  /// **'ACCEPTED'**
  String get quotesStatusAccepted;

  /// No description provided for @quotesStatusRejected.
  ///
  /// In en_IN, this message translates to:
  /// **'REJECTED'**
  String get quotesStatusRejected;

  /// No description provided for @quotesStatusWithdrawn.
  ///
  /// In en_IN, this message translates to:
  /// **'WITHDRAWN'**
  String get quotesStatusWithdrawn;

  /// No description provided for @quotesStatusHired.
  ///
  /// In en_IN, this message translates to:
  /// **'HIRED'**
  String get quotesStatusHired;

  /// No description provided for @quotesStatusUnknown.
  ///
  /// In en_IN, this message translates to:
  /// **'UNKNOWN'**
  String get quotesStatusUnknown;

  /// No description provided for @quoteDetailsYourAmount.
  ///
  /// In en_IN, this message translates to:
  /// **'YOUR QUOTE AMOUNT'**
  String get quoteDetailsYourAmount;

  /// No description provided for @quoteDetailsGigDescription.
  ///
  /// In en_IN, this message translates to:
  /// **'GIG DESCRIPTION'**
  String get quoteDetailsGigDescription;

  /// No description provided for @quoteDetailsSubmittedAt.
  ///
  /// In en_IN, this message translates to:
  /// **'Submitted {time}'**
  String quoteDetailsSubmittedAt(String time);

  /// No description provided for @quoteDetailsEmployer.
  ///
  /// In en_IN, this message translates to:
  /// **'Employer'**
  String get quoteDetailsEmployer;

  /// No description provided for @quoteDetailsRejectedMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'This quote was not selected. Explore other gigs and keep applying.'**
  String get quoteDetailsRejectedMessage;

  /// No description provided for @quoteDetailsChatWithClient.
  ///
  /// In en_IN, this message translates to:
  /// **'Chat with Client'**
  String get quoteDetailsChatWithClient;

  /// No description provided for @gigDetailTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Gig'**
  String get gigDetailTitle;

  /// No description provided for @quotesSectionTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Quotes'**
  String get quotesSectionTitle;

  /// No description provided for @couldNotLoadQuotes.
  ///
  /// In en_IN, this message translates to:
  /// **'Could not load quotes'**
  String get couldNotLoadQuotes;

  /// No description provided for @quoteAcceptedMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Quote accepted'**
  String get quoteAcceptedMessage;

  /// No description provided for @quoteRejectedMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Quote rejected'**
  String get quoteRejectedMessage;

  /// No description provided for @failedToAcceptQuote.
  ///
  /// In en_IN, this message translates to:
  /// **'Failed to accept quote'**
  String get failedToAcceptQuote;

  /// No description provided for @failedToRejectQuote.
  ///
  /// In en_IN, this message translates to:
  /// **'Failed to reject quote'**
  String get failedToRejectQuote;

  /// No description provided for @hiredSuccessMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Hired! You can chat in the conversation.'**
  String get hiredSuccessMessage;

  /// No description provided for @failedToHire.
  ///
  /// In en_IN, this message translates to:
  /// **'Failed to hire'**
  String get failedToHire;

  /// No description provided for @quoterLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Quoter'**
  String get quoterLabel;

  /// No description provided for @chatAction.
  ///
  /// In en_IN, this message translates to:
  /// **'Chat'**
  String get chatAction;

  /// No description provided for @gigNotFound.
  ///
  /// In en_IN, this message translates to:
  /// **'Gig not found'**
  String get gigNotFound;

  /// No description provided for @gigQuoteCount.
  ///
  /// In en_IN, this message translates to:
  /// **'{count, plural, =1{1 quote} other{{count} quotes}}'**
  String gigQuoteCount(int count);

  /// No description provided for @gigPostedByYou.
  ///
  /// In en_IN, this message translates to:
  /// **'You posted this gig. View quotes from the gig detail.'**
  String get gigPostedByYou;

  /// No description provided for @gigQuotedingClosed.
  ///
  /// In en_IN, this message translates to:
  /// **'Quoteding is closed for this gig.'**
  String get gigQuotedingClosed;

  /// No description provided for @quotesLeftToday.
  ///
  /// In en_IN, this message translates to:
  /// **'Quotes left today: {count}'**
  String quotesLeftToday(int count);

  /// No description provided for @noQuotesLeftToday.
  ///
  /// In en_IN, this message translates to:
  /// **'You have no quotes left today. Try again tomorrow.'**
  String get noQuotesLeftToday;

  /// No description provided for @quoteAmountLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Amount (INR)'**
  String get quoteAmountLabel;

  /// No description provided for @quotePitchLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Pitch (optional)'**
  String get quotePitchLabel;

  /// No description provided for @submitQuoteAction.
  ///
  /// In en_IN, this message translates to:
  /// **'Submit quote'**
  String get submitQuoteAction;

  /// No description provided for @enterValidAmount.
  ///
  /// In en_IN, this message translates to:
  /// **'Enter a valid amount'**
  String get enterValidAmount;

  /// No description provided for @pitchTooLong.
  ///
  /// In en_IN, this message translates to:
  /// **'Pitch is too long'**
  String get pitchTooLong;

  /// No description provided for @quoteQueuedOffline.
  ///
  /// In en_IN, this message translates to:
  /// **'Quote will be placed when online'**
  String get quoteQueuedOffline;

  /// No description provided for @quotePlacedSuccess.
  ///
  /// In en_IN, this message translates to:
  /// **'Quote placed successfully'**
  String get quotePlacedSuccess;

  /// No description provided for @quoteSourceUnavailable.
  ///
  /// In en_IN, this message translates to:
  /// **'Source video is unavailable. This gig can no longer accept quotes.'**
  String get quoteSourceUnavailable;

  /// No description provided for @quotePlaceError.
  ///
  /// In en_IN, this message translates to:
  /// **'Failed to place quote'**
  String get quotePlaceError;

  /// No description provided for @quotesQuotaUnavailable.
  ///
  /// In en_IN, this message translates to:
  /// **'Quota unavailable'**
  String get quotesQuotaUnavailable;

  /// No description provided for @quotesTimeJustNow.
  ///
  /// In en_IN, this message translates to:
  /// **'Just now'**
  String get quotesTimeJustNow;

  /// No description provided for @quotesTimeMinsAgo.
  ///
  /// In en_IN, this message translates to:
  /// **'{minutes} mins ago'**
  String quotesTimeMinsAgo(int minutes);

  /// No description provided for @quotesTimeHrsAgo.
  ///
  /// In en_IN, this message translates to:
  /// **'{hours} hrs ago'**
  String quotesTimeHrsAgo(int hours);

  /// No description provided for @quotesTimeDaysAgo.
  ///
  /// In en_IN, this message translates to:
  /// **'{days} days ago'**
  String quotesTimeDaysAgo(int days);

  /// No description provided for @quotesLeft.
  ///
  /// In en_IN, this message translates to:
  /// **'{left}/{total} Left'**
  String quotesLeft(int left, int total);

  /// No description provided for @gigLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Gig'**
  String get gigLabel;

  /// No description provided for @quoteCountLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'{count, plural, =1{1 quote} other{{count} quotes}}'**
  String quoteCountLabel(int count);

  /// No description provided for @remoteLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Remote'**
  String get remoteLabel;

  /// No description provided for @distanceAwayLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'{km} km away'**
  String distanceAwayLabel(int km);

  /// No description provided for @moreLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'more'**
  String get moreLabel;

  /// No description provided for @lessLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'less'**
  String get lessLabel;

  /// No description provided for @editPostLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Edit Post'**
  String get editPostLabel;

  /// No description provided for @deletePostLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Delete'**
  String get deletePostLabel;

  /// No description provided for @deleteVideoTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Delete Video'**
  String get deleteVideoTitle;

  /// No description provided for @deleteVideoConfirmation.
  ///
  /// In en_IN, this message translates to:
  /// **'Are you sure you want to delete this video? This action cannot be undone.'**
  String get deleteVideoConfirmation;

  /// No description provided for @notInterestedInPost.
  ///
  /// In en_IN, this message translates to:
  /// **'Not Interested in this post'**
  String get notInterestedInPost;

  /// No description provided for @reportLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Report'**
  String get reportLabel;

  /// No description provided for @interestedInPost.
  ///
  /// In en_IN, this message translates to:
  /// **'Interested in this post'**
  String get interestedInPost;

  /// No description provided for @notInterestedInVideo.
  ///
  /// In en_IN, this message translates to:
  /// **'I\'m not interested in this video'**
  String get notInterestedInVideo;

  /// No description provided for @notInterestedInCreator.
  ///
  /// In en_IN, this message translates to:
  /// **'I\'m not interested in @{username}'**
  String notInterestedInCreator(String username);

  /// No description provided for @alreadySeenVideo.
  ///
  /// In en_IN, this message translates to:
  /// **'I\'ve already seen this video'**
  String get alreadySeenVideo;

  /// No description provided for @otherLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Other'**
  String get otherLabel;

  /// No description provided for @notInterestedTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Not Interested'**
  String get notInterestedTitle;

  /// No description provided for @reportReasonHateSpeech.
  ///
  /// In en_IN, this message translates to:
  /// **'Hate Speech'**
  String get reportReasonHateSpeech;

  /// No description provided for @reportReasonViolence.
  ///
  /// In en_IN, this message translates to:
  /// **'Violence'**
  String get reportReasonViolence;

  /// No description provided for @reportReasonNudity.
  ///
  /// In en_IN, this message translates to:
  /// **'Nudity'**
  String get reportReasonNudity;

  /// No description provided for @reportReasonMisinformation.
  ///
  /// In en_IN, this message translates to:
  /// **'Misinformation'**
  String get reportReasonMisinformation;

  /// No description provided for @reportReasonCopyright.
  ///
  /// In en_IN, this message translates to:
  /// **'Copyright'**
  String get reportReasonCopyright;

  /// No description provided for @reportReasonSelfHarm.
  ///
  /// In en_IN, this message translates to:
  /// **'Self-Harm'**
  String get reportReasonSelfHarm;

  /// No description provided for @reportVideoReasonFake.
  ///
  /// In en_IN, this message translates to:
  /// **'Fake or misleading'**
  String get reportVideoReasonFake;

  /// No description provided for @reportVideoReasonScam.
  ///
  /// In en_IN, this message translates to:
  /// **'Scam or fraud attempt'**
  String get reportVideoReasonScam;

  /// No description provided for @reportVideoReasonInappropriate.
  ///
  /// In en_IN, this message translates to:
  /// **'Inappropriate or offensive content'**
  String get reportVideoReasonInappropriate;

  /// No description provided for @reportVideoReasonDangerous.
  ///
  /// In en_IN, this message translates to:
  /// **'Dangerous or illegal activity'**
  String get reportVideoReasonDangerous;

  /// No description provided for @reportVideoReasonHarassment.
  ///
  /// In en_IN, this message translates to:
  /// **'Harassment or abusive language'**
  String get reportVideoReasonHarassment;

  /// No description provided for @reportVideoReasonNudity.
  ///
  /// In en_IN, this message translates to:
  /// **'Nudity or sexual activity'**
  String get reportVideoReasonNudity;

  /// No description provided for @reportVideoReasonPrivacy.
  ///
  /// In en_IN, this message translates to:
  /// **'Privacy violation'**
  String get reportVideoReasonPrivacy;

  /// No description provided for @originalSoundLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Original Sound'**
  String get originalSoundLabel;

  /// No description provided for @creatorLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'creator'**
  String get creatorLabel;

  /// No description provided for @userLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'User'**
  String get userLabel;

  /// No description provided for @searchHint.
  ///
  /// In en_IN, this message translates to:
  /// **'Search'**
  String get searchHint;

  /// No description provided for @copyLinkLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Copy link'**
  String get copyLinkLabel;

  /// No description provided for @whatsappLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'WhatsApp'**
  String get whatsappLabel;

  /// No description provided for @smsLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'SMS'**
  String get smsLabel;

  /// No description provided for @facebookLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Facebook'**
  String get facebookLabel;

  /// No description provided for @threadsLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Threads'**
  String get threadsLabel;

  /// No description provided for @moreShareLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'More'**
  String get moreShareLabel;

  /// No description provided for @linkCopiedMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Link copied to clipboard'**
  String get linkCopiedMessage;

  /// No description provided for @commentsTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Comments'**
  String get commentsTitle;

  /// No description provided for @noCommentsMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'No comments yet.'**
  String get noCommentsMessage;

  /// No description provided for @writeCommentHint.
  ///
  /// In en_IN, this message translates to:
  /// **'What do you think of this?'**
  String get writeCommentHint;

  /// No description provided for @replyAction.
  ///
  /// In en_IN, this message translates to:
  /// **'Reply'**
  String get replyAction;

  /// No description provided for @viewReplies.
  ///
  /// In en_IN, this message translates to:
  /// **'View {count, plural, =1{1 reply} other{{count} replies}}'**
  String viewReplies(int count);

  /// No description provided for @hideReplies.
  ///
  /// In en_IN, this message translates to:
  /// **'Hide replies'**
  String get hideReplies;

  /// No description provided for @editCommentAction.
  ///
  /// In en_IN, this message translates to:
  /// **'Edit comment'**
  String get editCommentAction;

  /// No description provided for @deleteCommentAction.
  ///
  /// In en_IN, this message translates to:
  /// **'Delete comment'**
  String get deleteCommentAction;

  /// No description provided for @deleteCommentTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Delete comment?'**
  String get deleteCommentTitle;

  /// No description provided for @deleteCommentConfirmation.
  ///
  /// In en_IN, this message translates to:
  /// **'This comment will be removed.'**
  String get deleteCommentConfirmation;

  /// No description provided for @reportCommentTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Report Comment'**
  String get reportCommentTitle;

  /// No description provided for @commentReportedMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Comment reported. Thank you for keeping the community safe.'**
  String get commentReportedMessage;

  /// No description provided for @alreadyReportedComment.
  ///
  /// In en_IN, this message translates to:
  /// **'You\'ve already reported this comment.'**
  String get alreadyReportedComment;

  /// No description provided for @commentTooLongError.
  ///
  /// In en_IN, this message translates to:
  /// **'Comment must be {max} characters or fewer'**
  String commentTooLongError(int max);

  /// No description provided for @replyingToLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Replying to @{username}'**
  String replyingToLabel(String username);

  /// No description provided for @editingCommentLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Editing comment'**
  String get editingCommentLabel;

  /// No description provided for @alertsFilterAll.
  ///
  /// In en_IN, this message translates to:
  /// **'All'**
  String get alertsFilterAll;

  /// No description provided for @alertsFilterQuotes.
  ///
  /// In en_IN, this message translates to:
  /// **'Quotes'**
  String get alertsFilterQuotes;

  /// No description provided for @alertsFilterLikes.
  ///
  /// In en_IN, this message translates to:
  /// **'Likes'**
  String get alertsFilterLikes;

  /// No description provided for @alertsFilterComments.
  ///
  /// In en_IN, this message translates to:
  /// **'Comments'**
  String get alertsFilterComments;

  /// No description provided for @alertsFilterFollowers.
  ///
  /// In en_IN, this message translates to:
  /// **'Followers'**
  String get alertsFilterFollowers;

  /// No description provided for @alertTitleNewLike.
  ///
  /// In en_IN, this message translates to:
  /// **'New Like'**
  String get alertTitleNewLike;

  /// No description provided for @alertTitleNewComment.
  ///
  /// In en_IN, this message translates to:
  /// **'New Comment'**
  String get alertTitleNewComment;

  /// No description provided for @alertTitleMention.
  ///
  /// In en_IN, this message translates to:
  /// **'Mention'**
  String get alertTitleMention;

  /// No description provided for @alertTitleReply.
  ///
  /// In en_IN, this message translates to:
  /// **'Reply'**
  String get alertTitleReply;

  /// No description provided for @alertTitleNewFollower.
  ///
  /// In en_IN, this message translates to:
  /// **'New Follower'**
  String get alertTitleNewFollower;

  /// No description provided for @alertTitleNewMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'New Message'**
  String get alertTitleNewMessage;

  /// No description provided for @alertTitleVideoReady.
  ///
  /// In en_IN, this message translates to:
  /// **'Video Ready'**
  String get alertTitleVideoReady;

  /// No description provided for @alertTitleMilestone.
  ///
  /// In en_IN, this message translates to:
  /// **'Milestone'**
  String get alertTitleMilestone;

  /// No description provided for @alertTitleAlert.
  ///
  /// In en_IN, this message translates to:
  /// **'Alert'**
  String get alertTitleAlert;

  /// No description provided for @alertTitleQuoteAlert.
  ///
  /// In en_IN, this message translates to:
  /// **'Quote alert'**
  String get alertTitleQuoteAlert;

  /// No description provided for @alertSubtitleNewFollowerNoActor.
  ///
  /// In en_IN, this message translates to:
  /// **'You have a new follower.'**
  String get alertSubtitleNewFollowerNoActor;

  /// No description provided for @alertSubtitleNewFollowerActor.
  ///
  /// In en_IN, this message translates to:
  /// **'{actor} started following you.'**
  String alertSubtitleNewFollowerActor(String actor);

  /// No description provided for @alertSubtitleDefaultNoActor.
  ///
  /// In en_IN, this message translates to:
  /// **'You have a new update.'**
  String get alertSubtitleDefaultNoActor;

  /// No description provided for @alertSubtitleDefaultActor.
  ///
  /// In en_IN, this message translates to:
  /// **'{actor} sent an update.'**
  String alertSubtitleDefaultActor(String actor);

  /// No description provided for @alertQuoteBestMatch.
  ///
  /// In en_IN, this message translates to:
  /// **'Best match'**
  String get alertQuoteBestMatch;

  /// No description provided for @alertQuoteHighlyRated.
  ///
  /// In en_IN, this message translates to:
  /// **'Highly Rated'**
  String get alertQuoteHighlyRated;

  /// No description provided for @alertQuoteSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'{actor} sent a quote.'**
  String alertQuoteSubtitle(String actor);

  /// No description provided for @alertQuoteSubtitleFallback.
  ///
  /// In en_IN, this message translates to:
  /// **'Someone sent a quote.'**
  String get alertQuoteSubtitleFallback;

  /// No description provided for @alertQuoteOutcomeAccepted.
  ///
  /// In en_IN, this message translates to:
  /// **'Your quote was accepted.'**
  String get alertQuoteOutcomeAccepted;

  /// No description provided for @alertQuoteOutcomeRejected.
  ///
  /// In en_IN, this message translates to:
  /// **'Your quote was not selected.'**
  String get alertQuoteOutcomeRejected;

  /// No description provided for @alertQuoteQuotaRefunded.
  ///
  /// In en_IN, this message translates to:
  /// **'Your quote quota has been refunded.'**
  String get alertQuoteQuotaRefunded;

  /// No description provided for @alertSectionToday.
  ///
  /// In en_IN, this message translates to:
  /// **'Today'**
  String get alertSectionToday;

  /// No description provided for @alertSectionYesterday.
  ///
  /// In en_IN, this message translates to:
  /// **'Yesterday'**
  String get alertSectionYesterday;

  /// No description provided for @alertSectionLast7Days.
  ///
  /// In en_IN, this message translates to:
  /// **'Last 7 Days'**
  String get alertSectionLast7Days;

  /// No description provided for @alertSectionOlder.
  ///
  /// In en_IN, this message translates to:
  /// **'Older'**
  String get alertSectionOlder;

  /// No description provided for @alertActorAnd.
  ///
  /// In en_IN, this message translates to:
  /// **'and'**
  String get alertActorAnd;

  /// No description provided for @alertActorOthers.
  ///
  /// In en_IN, this message translates to:
  /// **'{count} others'**
  String alertActorOthers(int count);

  /// No description provided for @alertTailLikedYourVideo.
  ///
  /// In en_IN, this message translates to:
  /// **'liked your video'**
  String get alertTailLikedYourVideo;

  /// No description provided for @alertTailStartedFollowingYou.
  ///
  /// In en_IN, this message translates to:
  /// **'started following you'**
  String get alertTailStartedFollowingYou;

  /// No description provided for @alertTailCommented.
  ///
  /// In en_IN, this message translates to:
  /// **'commented:'**
  String get alertTailCommented;

  /// No description provided for @alertTailCommentedOnYourVideo.
  ///
  /// In en_IN, this message translates to:
  /// **'commented on your video'**
  String get alertTailCommentedOnYourVideo;

  /// No description provided for @alertTailMentionedYou.
  ///
  /// In en_IN, this message translates to:
  /// **'mentioned you:'**
  String get alertTailMentionedYou;

  /// No description provided for @alertTailMentionedYouInComments.
  ///
  /// In en_IN, this message translates to:
  /// **'mentioned you in comments'**
  String get alertTailMentionedYouInComments;

  /// No description provided for @alertTailRepliedToYourComment.
  ///
  /// In en_IN, this message translates to:
  /// **'replied to your comment.'**
  String get alertTailRepliedToYourComment;

  /// No description provided for @alertTailRepliedToYourCommentGrouped.
  ///
  /// In en_IN, this message translates to:
  /// **'replied to your comment'**
  String get alertTailRepliedToYourCommentGrouped;

  /// No description provided for @alertTailSentAQuote.
  ///
  /// In en_IN, this message translates to:
  /// **'sent a quote.'**
  String get alertTailSentAQuote;

  /// No description provided for @alertTailSharedYourVideo.
  ///
  /// In en_IN, this message translates to:
  /// **'shared your video'**
  String get alertTailSharedYourVideo;

  /// No description provided for @alertQuoteAccepted.
  ///
  /// In en_IN, this message translates to:
  /// **'Accepted'**
  String get alertQuoteAccepted;

  /// No description provided for @alertQuoteDenied.
  ///
  /// In en_IN, this message translates to:
  /// **'Denied'**
  String get alertQuoteDenied;

  /// No description provided for @alertQuoteCompleted.
  ///
  /// In en_IN, this message translates to:
  /// **'Completed'**
  String get alertQuoteCompleted;

  /// No description provided for @alertActionAccept.
  ///
  /// In en_IN, this message translates to:
  /// **'Accept'**
  String get alertActionAccept;

  /// No description provided for @alertActionDeny.
  ///
  /// In en_IN, this message translates to:
  /// **'Deny'**
  String get alertActionDeny;

  /// No description provided for @alertActionChat.
  ///
  /// In en_IN, this message translates to:
  /// **'Chat'**
  String get alertActionChat;

  /// No description provided for @alertActionOpen.
  ///
  /// In en_IN, this message translates to:
  /// **'Open'**
  String get alertActionOpen;

  /// No description provided for @alertActionView.
  ///
  /// In en_IN, this message translates to:
  /// **'View'**
  String get alertActionView;

  /// No description provided for @alertActionProfile.
  ///
  /// In en_IN, this message translates to:
  /// **'Profile'**
  String get alertActionProfile;

  /// No description provided for @alertActionDefault.
  ///
  /// In en_IN, this message translates to:
  /// **'Action'**
  String get alertActionDefault;

  /// No description provided for @alertActionMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Message'**
  String get alertActionMessage;

  /// No description provided for @alertActionFollowBack.
  ///
  /// In en_IN, this message translates to:
  /// **'Follow back'**
  String get alertActionFollowBack;

  /// No description provided for @viewQuoteTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'View Quote'**
  String get viewQuoteTitle;

  /// No description provided for @viewQuoteQuotedPrice.
  ///
  /// In en_IN, this message translates to:
  /// **'Quoted Price'**
  String get viewQuoteQuotedPrice;

  /// No description provided for @viewQuoteWithdrawn.
  ///
  /// In en_IN, this message translates to:
  /// **'Withdrawn'**
  String get viewQuoteWithdrawn;

  /// No description provided for @chatUnknownUser.
  ///
  /// In en_IN, this message translates to:
  /// **'Unknown'**
  String get chatUnknownUser;

  /// No description provided for @chatPeerUnknown.
  ///
  /// In en_IN, this message translates to:
  /// **'Chat'**
  String get chatPeerUnknown;

  /// No description provided for @chatPeerLoadFailed.
  ///
  /// In en_IN, this message translates to:
  /// **'Could not load profile'**
  String get chatPeerLoadFailed;

  /// No description provided for @chatPeerOnline.
  ///
  /// In en_IN, this message translates to:
  /// **'Online'**
  String get chatPeerOnline;

  /// No description provided for @chatPeerLastSeen.
  ///
  /// In en_IN, this message translates to:
  /// **'Last seen {time}'**
  String chatPeerLastSeen(String time);

  /// No description provided for @searchGigsPeopleOrServices.
  ///
  /// In en_IN, this message translates to:
  /// **'Search gigs, people, or services...'**
  String get searchGigsPeopleOrServices;

  /// No description provided for @searchHintShort.
  ///
  /// In en_IN, this message translates to:
  /// **'Search'**
  String get searchHintShort;

  /// No description provided for @recentSearchesTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Recent'**
  String get recentSearchesTitle;

  /// No description provided for @suggestionsTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Suggestions'**
  String get suggestionsTitle;

  /// No description provided for @continueTypingPrompt.
  ///
  /// In en_IN, this message translates to:
  /// **'Keep typing to see suggestions.'**
  String get continueTypingPrompt;

  /// No description provided for @searchOverlayEmptyMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Search for jobs, people, or topics.'**
  String get searchOverlayEmptyMessage;

  /// No description provided for @seeAllLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'See all'**
  String get seeAllLabel;

  /// No description provided for @searchActionLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Search'**
  String get searchActionLabel;

  /// No description provided for @retryLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Retry'**
  String get retryLabel;

  /// No description provided for @noResultsFoundLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'No results found'**
  String get noResultsFoundLabel;

  /// No description provided for @videosTabLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Videos'**
  String get videosTabLabel;

  /// No description provided for @peopleTabLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'People'**
  String get peopleTabLabel;

  /// No description provided for @topicsTabLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Topics'**
  String get topicsTabLabel;

  /// No description provided for @urgentJobsTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Urgent Jobs'**
  String get urgentJobsTitle;

  /// No description provided for @nearbyJobsTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Nearby Jobs'**
  String get nearbyJobsTitle;

  /// No description provided for @remoteHybridJobsTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Remote & Hybrid'**
  String get remoteHybridJobsTitle;

  /// No description provided for @discoverEmptyStateMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'We couldn\'t find anything to show here yet.'**
  String get discoverEmptyStateMessage;

  /// No description provided for @discoverPeopleEmptyMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'No people suggestions yet.'**
  String get discoverPeopleEmptyMessage;

  /// No description provided for @discoverTopicsEmptyMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'No topic suggestions yet.'**
  String get discoverTopicsEmptyMessage;

  /// No description provided for @locationPermissionNeededTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Enable location for nearby jobs'**
  String get locationPermissionNeededTitle;

  /// No description provided for @locationPermissionNeededMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Turn on location access to unlock nearby on-site gigs and better local suggestions.'**
  String get locationPermissionNeededMessage;

  /// No description provided for @locationServiceOffTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Turn on location services'**
  String get locationServiceOffTitle;

  /// No description provided for @locationServiceOffMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Location services are off right now, so nearby job sections may be limited.'**
  String get locationServiceOffMessage;

  /// No description provided for @kmAwayLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'{count} km away'**
  String kmAwayLabel(int count);

  /// No description provided for @postsCountLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'{count} posts'**
  String postsCountLabel(String count);

  /// No description provided for @viewsCountLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'{count} views'**
  String viewsCountLabel(String count);

  /// No description provided for @likesCountLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'{count} likes'**
  String likesCountLabel(String count);

  /// No description provided for @tryAgain.
  ///
  /// In en_IN, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @useCamera.
  ///
  /// In en_IN, this message translates to:
  /// **'Use Camera'**
  String get useCamera;

  /// No description provided for @useGallery.
  ///
  /// In en_IN, this message translates to:
  /// **'Use Gallery'**
  String get useGallery;

  /// No description provided for @photosTab.
  ///
  /// In en_IN, this message translates to:
  /// **'Photos'**
  String get photosTab;

  /// No description provided for @albumsTab.
  ///
  /// In en_IN, this message translates to:
  /// **'Albums'**
  String get albumsTab;

  /// No description provided for @permissionNotificationPrimerMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'ViHi uses notifications to keep you updated about messages, quotes, and activity that matters to you.'**
  String get permissionNotificationPrimerMessage;

  /// No description provided for @permissionNotificationPrimerFooter.
  ///
  /// In en_IN, this message translates to:
  /// **'PRIVACY FIRST: YOU CAN CHANGE THIS ANYTIME IN SETTINGS.'**
  String get permissionNotificationPrimerFooter;

  /// No description provided for @permissionMicrophonePrimerMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'ViHi uses your microphone when you record voiceovers or videos with sound.'**
  String get permissionMicrophonePrimerMessage;

  /// No description provided for @permissionMicrophonePrimerFooter.
  ///
  /// In en_IN, this message translates to:
  /// **'PRIVACY FIRST: AUDIO IS ONLY CAPTURED WHEN YOU CHOOSE TO RECORD.'**
  String get permissionMicrophonePrimerFooter;

  /// No description provided for @permissionPhotosPrimerMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'ViHi uses your photo library so you can browse photos and videos when you choose to share or update content.'**
  String get permissionPhotosPrimerMessage;

  /// No description provided for @permissionCameraPrimerMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'ViHi uses your camera so you can capture photos and videos when you choose to create content.'**
  String get permissionCameraPrimerMessage;

  /// No description provided for @permissionLocationTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Location Access'**
  String get permissionLocationTitle;

  /// No description provided for @permissionLocationPrimerMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'ViHi uses your location to tag posts, improve nearby matches, and support location-based features when you use them.'**
  String get permissionLocationPrimerMessage;

  /// No description provided for @permissionMicrophoneBlockedTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Microphone Disabled'**
  String get permissionMicrophoneBlockedTitle;

  /// No description provided for @permissionMicrophoneBlockedMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Microphone access is disabled. Open Settings, allow Microphone for ViHi, then return here to record audio.'**
  String get permissionMicrophoneBlockedMessage;

  /// No description provided for @permissionMicrophoneRequired.
  ///
  /// In en_IN, this message translates to:
  /// **'Microphone access is required to record audio.'**
  String get permissionMicrophoneRequired;

  /// No description provided for @mediaPickerPermissionMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'ViHi uses your photo library so you can browse photos and videos.'**
  String get mediaPickerPermissionMessage;

  /// No description provided for @mediaPickerPermissionBlockedMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Photo access is turned off. Open Settings, allow Photos for ViHi, then return here to browse your library.'**
  String get mediaPickerPermissionBlockedMessage;

  /// No description provided for @mediaPickerNoAlbumsFound.
  ///
  /// In en_IN, this message translates to:
  /// **'No albums found.'**
  String get mediaPickerNoAlbumsFound;

  /// No description provided for @cameraScreenPermissionMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'ViHi uses your camera so you can capture photos and videos in ViHi.'**
  String get cameraScreenPermissionMessage;

  /// No description provided for @mediaPickerSelectedCount.
  ///
  /// In en_IN, this message translates to:
  /// **'{count} selected'**
  String mediaPickerSelectedCount(int count);

  /// No description provided for @mediaPickerHdLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'HD'**
  String get mediaPickerHdLabel;

  /// No description provided for @cameraModeVideo.
  ///
  /// In en_IN, this message translates to:
  /// **'VIDEO'**
  String get cameraModeVideo;

  /// No description provided for @cameraModePhoto.
  ///
  /// In en_IN, this message translates to:
  /// **'PHOTO'**
  String get cameraModePhoto;

  /// No description provided for @createPostLocationPermissionRequiredMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Location access is required to create posts and run AI analysis.'**
  String get createPostLocationPermissionRequiredMessage;

  /// No description provided for @createPostInProgressMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Please wait for the current post to finish.'**
  String get createPostInProgressMessage;

  /// No description provided for @createPostDialogTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'What would you like to\npost?'**
  String get createPostDialogTitle;

  /// No description provided for @createPostNormalOptionTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Normal Post'**
  String get createPostNormalOptionTitle;

  /// No description provided for @createPostNormalOptionSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Share a regular video'**
  String get createPostNormalOptionSubtitle;

  /// No description provided for @createPostGigOptionTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Gig Post'**
  String get createPostGigOptionTitle;

  /// No description provided for @createPostGigOptionSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Share the gig video'**
  String get createPostGigOptionSubtitle;

  /// No description provided for @alertGenericLikedYourVideo.
  ///
  /// In en_IN, this message translates to:
  /// **'Your video was liked'**
  String get alertGenericLikedYourVideo;

  /// No description provided for @alertGenericStartedFollowingYou.
  ///
  /// In en_IN, this message translates to:
  /// **'You have a new follower'**
  String get alertGenericStartedFollowingYou;

  /// No description provided for @alertGenericCommented.
  ///
  /// In en_IN, this message translates to:
  /// **'New comment:'**
  String get alertGenericCommented;

  /// No description provided for @alertGenericCommentedOnYourVideo.
  ///
  /// In en_IN, this message translates to:
  /// **'New comment on your video'**
  String get alertGenericCommentedOnYourVideo;

  /// No description provided for @alertGenericMentionedYou.
  ///
  /// In en_IN, this message translates to:
  /// **'You were mentioned:'**
  String get alertGenericMentionedYou;

  /// No description provided for @alertGenericMentionedYouInComments.
  ///
  /// In en_IN, this message translates to:
  /// **'You were mentioned in comments'**
  String get alertGenericMentionedYouInComments;

  /// No description provided for @alertGenericRepliedToYourComment.
  ///
  /// In en_IN, this message translates to:
  /// **'You have a new reply to your comment.'**
  String get alertGenericRepliedToYourComment;

  /// No description provided for @alertGenericRepliedToYourCommentGrouped.
  ///
  /// In en_IN, this message translates to:
  /// **'You have a new reply to your comment'**
  String get alertGenericRepliedToYourCommentGrouped;

  /// No description provided for @alertGenericSentAQuote.
  ///
  /// In en_IN, this message translates to:
  /// **'Someone sent a quote.'**
  String get alertGenericSentAQuote;

  /// No description provided for @alertGenericSharedYourVideo.
  ///
  /// In en_IN, this message translates to:
  /// **'Your video was shared'**
  String get alertGenericSharedYourVideo;

  /// No description provided for @chatBlockTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Block {username}?'**
  String chatBlockTitle(String username);

  /// No description provided for @chatBlockDescription.
  ///
  /// In en_IN, this message translates to:
  /// **'They won\'t be able to message you, call you, or find your profile in chat.'**
  String get chatBlockDescription;

  /// No description provided for @chatAlsoReportLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Also report'**
  String get chatAlsoReportLabel;

  /// No description provided for @chatAlsoReportMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Send a report so our team can review this account.'**
  String get chatAlsoReportMessage;

  /// No description provided for @chatAlsoBlockLabel.
  ///
  /// In en_IN, this message translates to:
  /// **'Also block {username}'**
  String chatAlsoBlockLabel(String username);

  /// No description provided for @chatAlsoBlockMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'They won\'t be able to contact you again on ViHi.'**
  String get chatAlsoBlockMessage;

  /// No description provided for @chatReportAndBlock.
  ///
  /// In en_IN, this message translates to:
  /// **'Report and block'**
  String get chatReportAndBlock;

  /// No description provided for @chatBlockRestrictedByWorkflow.
  ///
  /// In en_IN, this message translates to:
  /// **'You can’t block this user while there is an active hired gig between you.'**
  String get chatBlockRestrictedByWorkflow;

  /// No description provided for @seeOriginal.
  ///
  /// In en_IN, this message translates to:
  /// **'See original'**
  String get seeOriginal;

  /// No description provided for @seeTranslated.
  ///
  /// In en_IN, this message translates to:
  /// **'See translated'**
  String get seeTranslated;

  /// No description provided for @identityVerificationTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Identity verification'**
  String get identityVerificationTitle;

  /// No description provided for @verificationStatusVerified.
  ///
  /// In en_IN, this message translates to:
  /// **'Verified'**
  String get verificationStatusVerified;

  /// No description provided for @verificationStatusFailed.
  ///
  /// In en_IN, this message translates to:
  /// **'Failed'**
  String get verificationStatusFailed;

  /// No description provided for @verificationStatusInProgress.
  ///
  /// In en_IN, this message translates to:
  /// **'In progress'**
  String get verificationStatusInProgress;

  /// No description provided for @verificationStatusReviewing.
  ///
  /// In en_IN, this message translates to:
  /// **'Reviewing'**
  String get verificationStatusReviewing;

  /// No description provided for @verificationStatusExpired.
  ///
  /// In en_IN, this message translates to:
  /// **'Expired'**
  String get verificationStatusExpired;

  /// No description provided for @verificationStatusRevoked.
  ///
  /// In en_IN, this message translates to:
  /// **'Revoked'**
  String get verificationStatusRevoked;

  /// No description provided for @verificationStatusNotStarted.
  ///
  /// In en_IN, this message translates to:
  /// **'Not started'**
  String get verificationStatusNotStarted;

  /// No description provided for @verificationStatusPreparing.
  ///
  /// In en_IN, this message translates to:
  /// **'Preparing'**
  String get verificationStatusPreparing;

  /// No description provided for @verificationStatusReady.
  ///
  /// In en_IN, this message translates to:
  /// **'Ready'**
  String get verificationStatusReady;

  /// No description provided for @verificationStatusCheckingResult.
  ///
  /// In en_IN, this message translates to:
  /// **'Checking result'**
  String get verificationStatusCheckingResult;

  /// No description provided for @verificationStatusChecking.
  ///
  /// In en_IN, this message translates to:
  /// **'Checking'**
  String get verificationStatusChecking;

  /// No description provided for @verificationStatusDigiLocker.
  ///
  /// In en_IN, this message translates to:
  /// **'DigiLocker'**
  String get verificationStatusDigiLocker;

  /// No description provided for @verifyNow.
  ///
  /// In en_IN, this message translates to:
  /// **'Verify now'**
  String get verifyNow;

  /// No description provided for @agreeAndStart.
  ///
  /// In en_IN, this message translates to:
  /// **'Agree and start'**
  String get agreeAndStart;

  /// No description provided for @verificationCancelled.
  ///
  /// In en_IN, this message translates to:
  /// **'Verification was cancelled.'**
  String get verificationCancelled;

  /// No description provided for @verificationTimedOut.
  ///
  /// In en_IN, this message translates to:
  /// **'Verification did not finish in time. Please check your connection and try again.'**
  String get verificationTimedOut;

  /// No description provided for @verificationFailedTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Verification failed'**
  String get verificationFailedTitle;

  /// No description provided for @identitySelfieVerificationTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Selfie verification'**
  String get identitySelfieVerificationTitle;

  /// No description provided for @identitySelfieVerificationSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'A quick video check before you place quotes.'**
  String get identitySelfieVerificationSubtitle;

  /// No description provided for @identityRetryAfterCooldown.
  ///
  /// In en_IN, this message translates to:
  /// **'Try again after the cooldown.'**
  String get identityRetryAfterCooldown;

  /// No description provided for @identityVerifySelfie.
  ///
  /// In en_IN, this message translates to:
  /// **'Verify selfie'**
  String get identityVerifySelfie;

  /// No description provided for @identityAadhaarVerificationTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Aadhaar verification'**
  String get identityAadhaarVerificationTitle;

  /// No description provided for @identityCompleteSelfieFirst.
  ///
  /// In en_IN, this message translates to:
  /// **'Complete selfie verification first.'**
  String get identityCompleteSelfieFirst;

  /// No description provided for @identityAadhaarRequiredNowSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Required now to keep quoting safely.'**
  String get identityAadhaarRequiredNowSubtitle;

  /// No description provided for @identityAadhaarLaterSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Secure DigiLocker check after your completed-gig milestone.'**
  String get identityAadhaarLaterSubtitle;

  /// No description provided for @identityVerifyAadhaar.
  ///
  /// In en_IN, this message translates to:
  /// **'Verify Aadhaar'**
  String get identityVerifyAadhaar;

  /// No description provided for @identityRequiredBadge.
  ///
  /// In en_IN, this message translates to:
  /// **'Required'**
  String get identityRequiredBadge;

  /// No description provided for @identityOverviewVerifiedTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Verified and ready'**
  String get identityOverviewVerifiedTitle;

  /// No description provided for @identityOverviewSelfieTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Ready to quote'**
  String get identityOverviewSelfieTitle;

  /// No description provided for @identityOverviewRequiredTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Verify to start quoting'**
  String get identityOverviewRequiredTitle;

  /// No description provided for @identityOverviewVerifiedMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Your identity checks are complete. Your profile can show the verified badge.'**
  String get identityOverviewVerifiedMessage;

  /// No description provided for @identityOverviewSelfieMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'You can place quotes now. Aadhaar verification is needed after your completed-gig milestone.'**
  String get identityOverviewSelfieMessage;

  /// No description provided for @identityOverviewRequiredMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Complete a quick selfie check before placing your first quote.'**
  String get identityOverviewRequiredMessage;

  /// No description provided for @identityOverviewAadhaarProcessingTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Aadhaar verification in progress'**
  String get identityOverviewAadhaarProcessingTitle;

  /// No description provided for @identityOverviewAadhaarProcessingMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'We are checking your Aadhaar verification result.'**
  String get identityOverviewAadhaarProcessingMessage;

  /// No description provided for @identityOverviewAadhaarFailedTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Aadhaar verification failed'**
  String get identityOverviewAadhaarFailedTitle;

  /// No description provided for @identityOverviewAadhaarFailedMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Try Aadhaar verification again to continue quoting.'**
  String get identityOverviewAadhaarFailedMessage;

  /// No description provided for @identityOverviewAadhaarRequiredTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Aadhaar verification required'**
  String get identityOverviewAadhaarRequiredTitle;

  /// No description provided for @identityOverviewAadhaarRequiredMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Complete Aadhaar verification to keep quoting.'**
  String get identityOverviewAadhaarRequiredMessage;

  /// No description provided for @identityOverviewSelfieProcessingTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Selfie verification in progress'**
  String get identityOverviewSelfieProcessingTitle;

  /// No description provided for @identityOverviewSelfieProcessingMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'We are checking your selfie verification result.'**
  String get identityOverviewSelfieProcessingMessage;

  /// No description provided for @identityOverviewSelfieCooldownTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Selfie retry cooldown'**
  String get identityOverviewSelfieCooldownTitle;

  /// No description provided for @identityOverviewSelfieCooldownMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Please wait before trying selfie verification again.'**
  String get identityOverviewSelfieCooldownMessage;

  /// No description provided for @identityOverviewSelfieFailedTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Selfie verification failed'**
  String get identityOverviewSelfieFailedTitle;

  /// No description provided for @identityOverviewSelfieFailedMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Try the selfie check again to continue.'**
  String get identityOverviewSelfieFailedMessage;

  /// No description provided for @identitySelfieVerifiedSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Selfie verification complete.'**
  String get identitySelfieVerifiedSubtitle;

  /// No description provided for @identitySelfieCheckingSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Checking your selfie verification.'**
  String get identitySelfieCheckingSubtitle;

  /// No description provided for @identitySelfieCooldownSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'You can retry selfie verification after the cooldown.'**
  String get identitySelfieCooldownSubtitle;

  /// No description provided for @identitySelfieFailedSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Selfie verification needs another attempt.'**
  String get identitySelfieFailedSubtitle;

  /// No description provided for @identityAadhaarVerifiedSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Aadhaar verification complete.'**
  String get identityAadhaarVerifiedSubtitle;

  /// No description provided for @identityAadhaarCheckingSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Checking your Aadhaar verification.'**
  String get identityAadhaarCheckingSubtitle;

  /// No description provided for @identityAadhaarFailedSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Aadhaar verification needs another attempt.'**
  String get identityAadhaarFailedSubtitle;

  /// No description provided for @identityAadhaarLockedSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Complete selfie verification before Aadhaar.'**
  String get identityAadhaarLockedSubtitle;

  /// No description provided for @identityAadhaarMilestoneTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Aadhaar milestone'**
  String get identityAadhaarMilestoneTitle;

  /// No description provided for @identityAadhaarMilestoneVerified.
  ///
  /// In en_IN, this message translates to:
  /// **'Aadhaar verified'**
  String get identityAadhaarMilestoneVerified;

  /// No description provided for @identityAadhaarMilestoneRequiredNow.
  ///
  /// In en_IN, this message translates to:
  /// **'Aadhaar needed now'**
  String get identityAadhaarMilestoneRequiredNow;

  /// No description provided for @identityAadhaarMilestoneNoGigs.
  ///
  /// In en_IN, this message translates to:
  /// **'No gigs completed yet'**
  String get identityAadhaarMilestoneNoGigs;

  /// No description provided for @identityAadhaarMilestoneProgress.
  ///
  /// In en_IN, this message translates to:
  /// **'{completed} of {total} gigs completed'**
  String identityAadhaarMilestoneProgress(int completed, int total);

  /// No description provided for @identityAadhaarMilestoneVerifiedDescription.
  ///
  /// In en_IN, this message translates to:
  /// **'Your Aadhaar check is complete.'**
  String get identityAadhaarMilestoneVerifiedDescription;

  /// No description provided for @identityAadhaarMilestoneRequiredDescription.
  ///
  /// In en_IN, this message translates to:
  /// **'Verify Aadhaar to continue quoting.'**
  String get identityAadhaarMilestoneRequiredDescription;

  /// No description provided for @identityAadhaarMilestoneOneRemaining.
  ///
  /// In en_IN, this message translates to:
  /// **'1 more completed gig before Aadhaar is required.'**
  String get identityAadhaarMilestoneOneRemaining;

  /// No description provided for @identityAadhaarMilestoneDescription.
  ///
  /// In en_IN, this message translates to:
  /// **'After {count} completed gigs, Aadhaar verification is required to keep quoting.'**
  String identityAadhaarMilestoneDescription(int count);

  /// No description provided for @selfieHeroSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'A short selfie video confirms the person quoting is real.'**
  String get selfieHeroSubtitle;

  /// No description provided for @selfieStageCheckingVideo.
  ///
  /// In en_IN, this message translates to:
  /// **'Checking video'**
  String get selfieStageCheckingVideo;

  /// No description provided for @selfieProcessingAsyncMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'You can leave this screen while we process your selfie verification.'**
  String get selfieProcessingAsyncMessage;

  /// No description provided for @selfieStageUploadingSecurely.
  ///
  /// In en_IN, this message translates to:
  /// **'Uploading securely'**
  String get selfieStageUploadingSecurely;

  /// No description provided for @selfieStageRecordingChallenge.
  ///
  /// In en_IN, this message translates to:
  /// **'Recording selfie'**
  String get selfieStageRecordingChallenge;

  /// No description provided for @selfieStageCheckingFace.
  ///
  /// In en_IN, this message translates to:
  /// **'Checking face'**
  String get selfieStageCheckingFace;

  /// No description provided for @selfieStageRequiredBeforeQuoting.
  ///
  /// In en_IN, this message translates to:
  /// **'Required before quoting'**
  String get selfieStageRequiredBeforeQuoting;

  /// No description provided for @selfiePreparingTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Preparing verification'**
  String get selfiePreparingTitle;

  /// No description provided for @selfiePreparingMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Checking permissions, location, and secure upload targets.'**
  String get selfiePreparingMessage;

  /// No description provided for @selfieCheckingFaceMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Keep your face clearly visible while we prepare recording.'**
  String get selfieCheckingFaceMessage;

  /// No description provided for @selfieUploadingMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Uploading selfie artifacts. {percent}%'**
  String selfieUploadingMessage(int percent);

  /// No description provided for @selfieProcessingMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'AI verification is checking your selfie video. Attempt {attempt}.'**
  String selfieProcessingMessage(int attempt);

  /// No description provided for @selfieVerifiedTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Selfie verified'**
  String get selfieVerifiedTitle;

  /// No description provided for @selfieVerifiedMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'You can now quote on gigs that require selfie verification.'**
  String get selfieVerifiedMessage;

  /// No description provided for @selfieFailedMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'The selfie check did not pass. Please record again in better lighting.'**
  String get selfieFailedMessage;

  /// No description provided for @selfieRecordVideo.
  ///
  /// In en_IN, this message translates to:
  /// **'Record selfie video'**
  String get selfieRecordVideo;

  /// No description provided for @selfieKeepFaceCentered.
  ///
  /// In en_IN, this message translates to:
  /// **'Keep your face centered'**
  String get selfieKeepFaceCentered;

  /// No description provided for @selfieCameraPermissionRequired.
  ///
  /// In en_IN, this message translates to:
  /// **'Camera permission is required for selfie verification.'**
  String get selfieCameraPermissionRequired;

  /// No description provided for @selfieCouldNotStart.
  ///
  /// In en_IN, this message translates to:
  /// **'Could not start selfie verification.'**
  String get selfieCouldNotStart;

  /// No description provided for @selfieLocationPermissionRequired.
  ///
  /// In en_IN, this message translates to:
  /// **'Location permission is required for selfie verification.'**
  String get selfieLocationPermissionRequired;

  /// No description provided for @selfieNoCameraAvailable.
  ///
  /// In en_IN, this message translates to:
  /// **'No camera is available on this device.'**
  String get selfieNoCameraAvailable;

  /// No description provided for @selfieOneFaceRequired.
  ///
  /// In en_IN, this message translates to:
  /// **'Please keep exactly one face clearly visible, then try again.'**
  String get selfieOneFaceRequired;

  /// No description provided for @selfieVideoTooShort.
  ///
  /// In en_IN, this message translates to:
  /// **'The selfie video was too short. Please try again.'**
  String get selfieVideoTooShort;

  /// No description provided for @selfieRecordingInterrupted.
  ///
  /// In en_IN, this message translates to:
  /// **'Recording was interrupted. Please try again.'**
  String get selfieRecordingInterrupted;

  /// No description provided for @selfieVideoNotRecorded.
  ///
  /// In en_IN, this message translates to:
  /// **'Selfie video could not be recorded.'**
  String get selfieVideoNotRecorded;

  /// No description provided for @selfieVideoUploadTargetMissing.
  ///
  /// In en_IN, this message translates to:
  /// **'Selfie video upload target is missing.'**
  String get selfieVideoUploadTargetMissing;

  /// No description provided for @selfieImageUploadFailed.
  ///
  /// In en_IN, this message translates to:
  /// **'Image upload failed.'**
  String get selfieImageUploadFailed;

  /// No description provided for @selfieVideoUploadFailed.
  ///
  /// In en_IN, this message translates to:
  /// **'Video upload failed.'**
  String get selfieVideoUploadFailed;

  /// No description provided for @selfieCouldNotSubmit.
  ///
  /// In en_IN, this message translates to:
  /// **'Selfie verification could not be submitted.'**
  String get selfieCouldNotSubmit;

  /// No description provided for @selfieChecklistFrontCamera.
  ///
  /// In en_IN, this message translates to:
  /// **'Front camera selfie video'**
  String get selfieChecklistFrontCamera;

  /// No description provided for @selfieChecklistOneFace.
  ///
  /// In en_IN, this message translates to:
  /// **'One clear face in good lighting'**
  String get selfieChecklistOneFace;

  /// No description provided for @selfieChecklistLocation.
  ///
  /// In en_IN, this message translates to:
  /// **'Location saved with the attempt'**
  String get selfieChecklistLocation;

  /// No description provided for @selfieConsentText.
  ///
  /// In en_IN, this message translates to:
  /// **'I consent to record and upload a selfie image, selfie video, local face detection telemetry, and capture location for ViHi identity verification.'**
  String get selfieConsentText;

  /// No description provided for @selfieRecordingAutoStops.
  ///
  /// In en_IN, this message translates to:
  /// **'Keep your face centered until recording stops automatically.'**
  String get selfieRecordingAutoStops;

  /// No description provided for @selfieDuringRecordingTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'During recording'**
  String get selfieDuringRecordingTitle;

  /// No description provided for @selfieStartVerification.
  ///
  /// In en_IN, this message translates to:
  /// **'Start verification'**
  String get selfieStartVerification;

  /// No description provided for @selfiePreparingCamera.
  ///
  /// In en_IN, this message translates to:
  /// **'Preparing camera'**
  String get selfiePreparingCamera;

  /// No description provided for @selfieInstructionPositionFace.
  ///
  /// In en_IN, this message translates to:
  /// **'Position your face'**
  String get selfieInstructionPositionFace;

  /// No description provided for @selfieInstructionMoveCloser.
  ///
  /// In en_IN, this message translates to:
  /// **'Move closer'**
  String get selfieInstructionMoveCloser;

  /// No description provided for @selfieInstructionMoveFarther.
  ///
  /// In en_IN, this message translates to:
  /// **'Move farther'**
  String get selfieInstructionMoveFarther;

  /// No description provided for @selfieInstructionCenterFace.
  ///
  /// In en_IN, this message translates to:
  /// **'Center your face'**
  String get selfieInstructionCenterFace;

  /// No description provided for @selfieInstructionLookStraight.
  ///
  /// In en_IN, this message translates to:
  /// **'Look straight'**
  String get selfieInstructionLookStraight;

  /// No description provided for @selfieInstructionHoldStill.
  ///
  /// In en_IN, this message translates to:
  /// **'Hold still'**
  String get selfieInstructionHoldStill;

  /// No description provided for @selfieInstructionBlinkOnce.
  ///
  /// In en_IN, this message translates to:
  /// **'Blink once'**
  String get selfieInstructionBlinkOnce;

  /// No description provided for @selfieInstructionRecording.
  ///
  /// In en_IN, this message translates to:
  /// **'Recording'**
  String get selfieInstructionRecording;

  /// No description provided for @selfiePassiveIntroHelper.
  ///
  /// In en_IN, this message translates to:
  /// **'Keep one clear face inside the circle. We will record a short video after your face is steady.'**
  String get selfiePassiveIntroHelper;

  /// No description provided for @selfiePassivePositioningHelper.
  ///
  /// In en_IN, this message translates to:
  /// **'Keep one face inside the circle in good light.'**
  String get selfiePassivePositioningHelper;

  /// No description provided for @selfiePassiveRecordingHelper.
  ///
  /// In en_IN, this message translates to:
  /// **'Keep looking at the camera while we record a short video.'**
  String get selfiePassiveRecordingHelper;

  /// No description provided for @selfieUploadingHelper.
  ///
  /// In en_IN, this message translates to:
  /// **'Uploading your selfie video and photo securely.'**
  String get selfieUploadingHelper;

  /// No description provided for @selfiePositioningTimedOut.
  ///
  /// In en_IN, this message translates to:
  /// **'We could not get a clear face in time. Please try again in good light.'**
  String get selfiePositioningTimedOut;

  /// No description provided for @selfieMultipleFacesRestart.
  ///
  /// In en_IN, this message translates to:
  /// **'Only one face can be in the frame. Starting again.'**
  String get selfieMultipleFacesRestart;

  /// No description provided for @selfieFramingLostRestart.
  ///
  /// In en_IN, this message translates to:
  /// **'Your face moved out of frame. Starting again.'**
  String get selfieFramingLostRestart;

  /// No description provided for @selfiePassiveCheckFailed.
  ///
  /// In en_IN, this message translates to:
  /// **'We could not confirm liveness. Please try again.'**
  String get selfiePassiveCheckFailed;

  /// No description provided for @selfieImageNotCaptured.
  ///
  /// In en_IN, this message translates to:
  /// **'Selfie photo could not be captured.'**
  String get selfieImageNotCaptured;

  /// No description provided for @selfieImageUploadTargetMissing.
  ///
  /// In en_IN, this message translates to:
  /// **'Selfie photo upload target is missing.'**
  String get selfieImageUploadTargetMissing;

  /// No description provided for @selfiePreviewTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Local capture preview'**
  String get selfiePreviewTitle;

  /// No description provided for @selfiePreviewHelper.
  ///
  /// In en_IN, this message translates to:
  /// **'Review the recorded clip and telemetry before server upload is enabled.'**
  String get selfiePreviewHelper;

  /// No description provided for @selfiePreviewLocalOnly.
  ///
  /// In en_IN, this message translates to:
  /// **'Temporary test mode: nothing is uploaded or submitted.'**
  String get selfiePreviewLocalOnly;

  /// No description provided for @selfiePreviewMetadataTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Capture metadata'**
  String get selfiePreviewMetadataTitle;

  /// No description provided for @selfiePreviewLocalPass.
  ///
  /// In en_IN, this message translates to:
  /// **'Local pass'**
  String get selfiePreviewLocalPass;

  /// No description provided for @selfiePreviewVideoFile.
  ///
  /// In en_IN, this message translates to:
  /// **'Video'**
  String get selfiePreviewVideoFile;

  /// No description provided for @selfiePreviewStillFile.
  ///
  /// In en_IN, this message translates to:
  /// **'Photo'**
  String get selfiePreviewStillFile;

  /// No description provided for @selfiePreviewRetake.
  ///
  /// In en_IN, this message translates to:
  /// **'Record again'**
  String get selfiePreviewRetake;

  /// No description provided for @selfiePreviewYes.
  ///
  /// In en_IN, this message translates to:
  /// **'Yes'**
  String get selfiePreviewYes;

  /// No description provided for @selfiePreviewNo.
  ///
  /// In en_IN, this message translates to:
  /// **'No'**
  String get selfiePreviewNo;

  /// No description provided for @governmentIdHeroSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Government ID verification unlocks continued quoting after completed gigs.'**
  String get governmentIdHeroSubtitle;

  /// No description provided for @aadhaarStartingTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Starting verification'**
  String get aadhaarStartingTitle;

  /// No description provided for @aadhaarStartingMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Creating a secure DigiLocker session.'**
  String get aadhaarStartingMessage;

  /// No description provided for @aadhaarConfirmingTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Confirming with Digio'**
  String get aadhaarConfirmingTitle;

  /// No description provided for @aadhaarWaitingResult.
  ///
  /// In en_IN, this message translates to:
  /// **'Waiting for the final verification result.'**
  String get aadhaarWaitingResult;

  /// No description provided for @aadhaarStillCheckingResult.
  ///
  /// In en_IN, this message translates to:
  /// **'Still checking the final result.'**
  String get aadhaarStillCheckingResult;

  /// No description provided for @aadhaarVerifiedTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Aadhaar verified'**
  String get aadhaarVerifiedTitle;

  /// No description provided for @aadhaarVerifiedMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Your profile can now show the government ID verified badge.'**
  String get aadhaarVerifiedMessage;

  /// No description provided for @aadhaarFailedMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'The verification could not be completed. Please start again with DigiLocker.'**
  String get aadhaarFailedMessage;

  /// No description provided for @aadhaarDigiLockerOnlyTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'DigiLocker only'**
  String get aadhaarDigiLockerOnlyTitle;

  /// No description provided for @aadhaarDigiLockerOnlySubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Aadhaar is fetched through your DigiLocker account.'**
  String get aadhaarDigiLockerOnlySubtitle;

  /// No description provided for @aadhaarLimitedStorageTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Limited storage'**
  String get aadhaarLimitedStorageTitle;

  /// No description provided for @aadhaarLimitedStorageSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'ViHi stores the result and minimized ID metadata.'**
  String get aadhaarLimitedStorageSubtitle;

  /// No description provided for @aadhaarLocationCapturedTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Location captured'**
  String get aadhaarLocationCapturedTitle;

  /// No description provided for @aadhaarLocationCapturedSubtitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Location is attached to this verification attempt.'**
  String get aadhaarLocationCapturedSubtitle;

  /// No description provided for @aadhaarConsentText.
  ///
  /// In en_IN, this message translates to:
  /// **'I consent to verify my Aadhaar through DigiLocker using Digio and allow ViHi to store the verification result and minimized document metadata for fraud prevention.'**
  String get aadhaarConsentText;

  /// No description provided for @aadhaarLoadingDigiLockerTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Loading DigiLocker'**
  String get aadhaarLoadingDigiLockerTitle;

  /// No description provided for @aadhaarLoadingDigiLockerMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Opening the secure verification screen.'**
  String get aadhaarLoadingDigiLockerMessage;

  /// No description provided for @aadhaarCompletedVerification.
  ///
  /// In en_IN, this message translates to:
  /// **'I completed verification'**
  String get aadhaarCompletedVerification;

  /// No description provided for @aadhaarCouldNotStart.
  ///
  /// In en_IN, this message translates to:
  /// **'Could not start Aadhaar verification.'**
  String get aadhaarCouldNotStart;

  /// No description provided for @aadhaarDigiLockerLoadFailed.
  ///
  /// In en_IN, this message translates to:
  /// **'DigiLocker could not be loaded. Please check your connection and try again.'**
  String get aadhaarDigiLockerLoadFailed;

  /// No description provided for @aadhaarLocationPermissionRequired.
  ///
  /// In en_IN, this message translates to:
  /// **'Location permission is required for Aadhaar verification.'**
  String get aadhaarLocationPermissionRequired;

  /// No description provided for @aadhaarAttemptUnavailable.
  ///
  /// In en_IN, this message translates to:
  /// **'Aadhaar verification attempt is unavailable.'**
  String get aadhaarAttemptUnavailable;

  /// No description provided for @aadhaarNotApproved.
  ///
  /// In en_IN, this message translates to:
  /// **'Aadhaar verification was not approved.'**
  String get aadhaarNotApproved;

  /// No description provided for @aadhaarCouldNotBeStarted.
  ///
  /// In en_IN, this message translates to:
  /// **'Aadhaar verification could not be started.'**
  String get aadhaarCouldNotBeStarted;

  /// No description provided for @profileGovernmentIdVerifiedTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Government ID verified'**
  String get profileGovernmentIdVerifiedTitle;

  /// No description provided for @profileGovernmentIdVerifiedMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'This person\'s identity is verified by government ID.'**
  String get profileGovernmentIdVerifiedMessage;

  /// No description provided for @quoteAadhaarVerificationRequiredTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Aadhaar verification required'**
  String get quoteAadhaarVerificationRequiredTitle;

  /// No description provided for @quoteSelfieVerificationRequiredTitle.
  ///
  /// In en_IN, this message translates to:
  /// **'Selfie verification required'**
  String get quoteSelfieVerificationRequiredTitle;

  /// No description provided for @quoteAadhaarVerificationRequiredMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Complete Aadhaar verification from DigiLocker before quoting again.'**
  String get quoteAadhaarVerificationRequiredMessage;

  /// No description provided for @quoteSelfieVerificationRequiredMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Complete selfie verification before placing this quote.'**
  String get quoteSelfieVerificationRequiredMessage;

  /// No description provided for @quoteSelfieVerificationPanelMessage.
  ///
  /// In en_IN, this message translates to:
  /// **'Complete selfie verification before placing quotes.'**
  String get quoteSelfieVerificationPanelMessage;

  /// No description provided for @identityCouldNotLoadVerificationStatus.
  ///
  /// In en_IN, this message translates to:
  /// **'Could not load verification status.'**
  String get identityCouldNotLoadVerificationStatus;

  /// No description provided for @verificationStatusUnavailable.
  ///
  /// In en_IN, this message translates to:
  /// **'Verification status is not available yet.'**
  String get verificationStatusUnavailable;

  /// No description provided for @verificationFileUnavailable.
  ///
  /// In en_IN, this message translates to:
  /// **'Verification file is unavailable.'**
  String get verificationFileUnavailable;

  /// No description provided for @verificationFileTooLarge.
  ///
  /// In en_IN, this message translates to:
  /// **'Verification file is too large. Please try again.'**
  String get verificationFileTooLarge;

  /// No description provided for @verificationUploadFailed.
  ///
  /// In en_IN, this message translates to:
  /// **'Verification upload failed ({statusCode}).'**
  String verificationUploadFailed(String statusCode);

  /// No description provided for @verificationUploadTimedOut.
  ///
  /// In en_IN, this message translates to:
  /// **'Verification upload timed out. Please try again.'**
  String get verificationUploadTimedOut;

  /// No description provided for @verificationResultUnavailable.
  ///
  /// In en_IN, this message translates to:
  /// **'Verification result is not available yet.'**
  String get verificationResultUnavailable;

  /// No description provided for @selfieBackendOnlyRecordingHelper.
  ///
  /// In en_IN, this message translates to:
  /// **'Keep looking at the camera while we record. The server will check the full video.'**
  String get selfieBackendOnlyRecordingHelper;

  /// No description provided for @selfiePreviewCaptureMode.
  ///
  /// In en_IN, this message translates to:
  /// **'Mode'**
  String get selfiePreviewCaptureMode;

  /// No description provided for @selfiePreviewQuality.
  ///
  /// In en_IN, this message translates to:
  /// **'Quality'**
  String get selfiePreviewQuality;

  /// No description provided for @selfiePreviewLocalCheck.
  ///
  /// In en_IN, this message translates to:
  /// **'Local check'**
  String get selfiePreviewLocalCheck;

  /// No description provided for @selfieCaptureModeParallel.
  ///
  /// In en_IN, this message translates to:
  /// **'Live check + server review'**
  String get selfieCaptureModeParallel;

  /// No description provided for @selfieCaptureModeBackendOnly.
  ///
  /// In en_IN, this message translates to:
  /// **'Server review'**
  String get selfieCaptureModeBackendOnly;

  /// No description provided for @selfieCaptureModeUnsupported.
  ///
  /// In en_IN, this message translates to:
  /// **'Unsupported'**
  String get selfieCaptureModeUnsupported;

  /// No description provided for @selfieLocalCheckPassed.
  ///
  /// In en_IN, this message translates to:
  /// **'Passed'**
  String get selfieLocalCheckPassed;

  /// No description provided for @selfieLocalCheckNeedsServer.
  ///
  /// In en_IN, this message translates to:
  /// **'Server decides'**
  String get selfieLocalCheckNeedsServer;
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
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'bn':
      {
        switch (locale.countryCode) {
          case 'IN':
            return AppLocalizationsBnIn();
        }
        break;
      }
    case 'en':
      {
        switch (locale.countryCode) {
          case 'IN':
            return AppLocalizationsEnIn();
        }
        break;
      }
    case 'gu':
      {
        switch (locale.countryCode) {
          case 'IN':
            return AppLocalizationsGuIn();
        }
        break;
      }
    case 'hi':
      {
        switch (locale.countryCode) {
          case 'IN':
            return AppLocalizationsHiIn();
        }
        break;
      }
    case 'kn':
      {
        switch (locale.countryCode) {
          case 'IN':
            return AppLocalizationsKnIn();
        }
        break;
      }
    case 'ml':
      {
        switch (locale.countryCode) {
          case 'IN':
            return AppLocalizationsMlIn();
        }
        break;
      }
    case 'mr':
      {
        switch (locale.countryCode) {
          case 'IN':
            return AppLocalizationsMrIn();
        }
        break;
      }
    case 'or':
      {
        switch (locale.countryCode) {
          case 'IN':
            return AppLocalizationsOrIn();
        }
        break;
      }
    case 'ta':
      {
        switch (locale.countryCode) {
          case 'IN':
            return AppLocalizationsTaIn();
        }
        break;
      }
    case 'te':
      {
        switch (locale.countryCode) {
          case 'IN':
            return AppLocalizationsTeIn();
        }
        break;
      }
  }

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
