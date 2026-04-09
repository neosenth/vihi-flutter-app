// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kannada (`kn`).
class AppLocalizationsKn extends AppLocalizations {
  AppLocalizationsKn([String locale = 'kn']) : super(locale);

  @override
  String get appName => 'ViHi';

  @override
  String get continueButton => 'ಮುಂದುವರಿಸಿ';

  @override
  String get cancel => 'ರದ್ದುಮಾಡಿ';

  @override
  String get skip => 'ಬಿಟ್ಟುಬಿಡಿ';

  @override
  String get save => 'ಉಳಿಸಿ';

  @override
  String get done => 'ಮುಗಿದಿದೆ';

  @override
  String get next => 'ಮುಂದೆ';

  @override
  String get back => 'ಹಿಂದಕ್ಕೆ';

  @override
  String get search => 'ಹುಡುಕಿ';

  @override
  String get home => 'ಹೋಮ್';

  @override
  String get discover => 'ಕಂಡುಹಿಡಿಯಿರಿ';

  @override
  String get retry => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get chooseLanguageTitle => 'ನಿಮ್ಮ ಭಾಷೆಯನ್ನು\nಆಯ್ಕೆಮಾಡಿ';

  @override
  String get chooseLanguageSubtitle =>
      'ಮುಂದುವರಿಯಲು ನಿಮ್ಮ ಆದ್ಯತೆಯ ಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ. ಇದು ಅಪ್ಲಿಕೇಶನ್ ವಿಷಯವನ್ನು ನವೀಕರಿಸುತ್ತದೆ.';

  @override
  String get searchLanguage => 'ಭಾಷೆಯನ್ನು ಹುಡುಕಿ';

  @override
  String get phoneScreenTitle => 'ನಿಮ್ಮ ಫೋನ್ ಸಂಖ್ಯೆಯನ್ನು\nನಮೂದಿಸಿ';

  @override
  String get phoneScreenSubtitle =>
      'ನಾವು ನಿಮಗೆ ಪರಿಶೀಲನಾ ಕೋಡ್ ಅನ್ನು ಕಳುಹಿಸುತ್ತೇವೆ';

  @override
  String get otpTitle => 'OTP ನಮೂದಿಸಿ';

  @override
  String get otpSubtitle => 'ನಿಮ್ಮ ಫೋನ್‌ಗೆ 6 ಅಂಕಿಯ ಕೋಡ್ ಬಂದಿದೆ';

  @override
  String get resendCode => 'ಕೋಡ್ ಅನ್ನು ಮತ್ತೆ ಕಳುಹಿಸಿ';

  @override
  String resendCodeIn(int seconds) {
    return '$seconds ಸೆಕೆಂಡುಗಳಲ್ಲಿ ಕೋಡ್ ಅನ್ನು ಮತ್ತೆ ಕಳುಹಿಸಿ';
  }

  @override
  String get didNotReceiveCode => 'ಕೋಡ್ ಸ್ವೀಕರಿಸಿಲ್ಲವೇ?';

  @override
  String get splashTitle => 'ViHi ಗೆ ಸುಸ್ವಾಗತ';

  @override
  String get splashSubtitle => 'ಸಂಪರ್ಕಿಸಿ, ಹಂಚಿಕೊಳ್ಳಿ, ಸ್ಫೂರ್ತಿ ಪಡೆಯಿರಿ';

  @override
  String get getStarted => 'ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get onboardingNameTitle => 'ನಿಮ್ಮ ಹೆಸರೇನು?';

  @override
  String get onboardingNameSubtitle =>
      'ಇತರರು ನಿಮ್ಮನ್ನು ಹುಡುಕಲು ಸಹಾಯ ಮಾಡಲು ನಿಮ್ಮ ಹೆಸರನ್ನು ಸೇರಿಸಿ';

  @override
  String get firstName => 'ಮೊದಲ ಹೆಸರು';

  @override
  String get lastName => 'ಕೊನೆಯ ಹೆಸರು';

  @override
  String get onboardingDobTitle => 'ನಿಮ್ಮ ಜನ್ಮದಿನ ಯಾವಾಗ?';

  @override
  String get onboardingDobSubtitle =>
      'ನಿಮ್ಮ ಅನುಭವವನ್ನು ಕಸ್ಟಮೈಸ್ ಮಾಡಲು ನಿಮ್ಮ ಜನ್ಮದಿನವು ನಮಗೆ ಸಹಾಯ ಮಾಡುತ್ತದೆ';

  @override
  String get selectDate => 'ದಿನಾಂಕವನ್ನು ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get onboardingProfileTitle => 'ನಿಮ್ಮ ಪ್ರೊಫೈಲ್ ಅನ್ನು ಹೊಂದಿಸಿ';

  @override
  String get onboardingProfileSubtitle =>
      'ನಿಮ್ಮ ಪ್ರೊಫೈಲ್ ಅನ್ನು ಪೂರ್ಣಗೊಳಿಸಲು ಫೋಟೋ ಮತ್ತು ಬಳಕೆದಾರ ಹೆಸರನ್ನು ಸೇರಿಸಿ';

  @override
  String get username => 'ಬಳಕೆದಾರ ಹೆಸರು';

  @override
  String get usernameAvailable => 'ಬಳಕೆದಾರ ಹೆಸರು ಲಭ್ಯವಿದೆ';

  @override
  String get usernameTaken => 'ಬಳಕೆದಾರ ಹೆಸರನ್ನು ಈಗಾಗಲೇ ತೆಗೆದುಕೊಳ್ಳಲಾಗಿದೆ';

  @override
  String get addPhoto => 'ಫೋಟೋ ಸೇರಿಸಿ';

  @override
  String get changePhoto => 'ಫೋಟೋ ಬದಲಾಯಿಸಿ';

  @override
  String get onboardingPermissionsTitle => 'ಅನುಮತಿಗಳನ್ನು ಸಕ್ರಿಯಗೊಳಿಸಿ';

  @override
  String get onboardingPermissionsSubtitle =>
      'ಈ ಅನುಮತಿಗಳು ನಿಮಗೆ ಉತ್ತಮ ಅನುಭವವನ್ನು ನೀಡಲು ಸಹಾಯ ಮಾಡುತ್ತವೆ';

  @override
  String get cameraPermission => 'ಕ್ಯಾಮೆರಾ';

  @override
  String get cameraPermissionDesc => 'ಫೋಟೋಗಳು ಮತ್ತು ವೀಡಿಯೊಗಳನ್ನು ತೆಗೆದುಕೊಳ್ಳಿ';

  @override
  String get microphonePermission => 'ಮೈಕ್ರೊಫೋನ್';

  @override
  String get microphonePermissionDesc => 'ವೀಡಿಯೊಗಳಿಗಾಗಿ ಆಡಿಯೊ ರೆಕಾರ್ಡ್ ಮಾಡಿ';

  @override
  String get notificationPermission => 'ಅಧಿಸೂಚನೆಗಳು';

  @override
  String get notificationPermissionDesc =>
      'ಇತ್ತೀಚಿನ ಚಟುವಟಿಕೆಗಳೊಂದಿಗೆ ನವೀಕೃತರಾಗಿರಿ';

  @override
  String get allowAll => 'ಎಲ್ಲವನ್ನೂ ಅನುಮತಿಸಿ';

  @override
  String get onboardingFollowTitle => 'ನಿಮಗೆ ತಿಳಿದಿರುವವರು ಇರಬಹುದು';

  @override
  String get onboardingFollowSubtitle =>
      'ಪ್ರಾರಂಭಿಸಲು ಕೆಲವು ಖಾತೆಗಳನ್ನು ಫಾಲೋ ಮಾಡಿ';

  @override
  String get follow => 'ಫಾಲೋ ಮಾಡಿ';

  @override
  String get following => 'ಫಾಲೋ ಮಾಡುತ್ತಿದ್ದೀರಿ';

  @override
  String get profileTitle => 'ಪ್ರೊಫೈಲ್';

  @override
  String get settings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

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
  String get helpSupport => 'ಸಹಾಯ ಮತ್ತು ಬೆಂಬಲ';

  @override
  String get about => 'ಬಗ್ಗೆ';

  @override
  String get welcomeToVihi => 'ViHi ಗೆ ಸುಸ್ವಾಗತ!';

  @override
  String get logout => 'ಲಾಗ್ ಔಟ್';

  @override
  String get logoutConfirmTitle => 'ಲಾಗ್ ಔಟ್';

  @override
  String get logoutConfirmMessage => 'ನೀವು ಖಚಿತವಾಗಿ ಲಾಗ್ ಔಟ್ ಮಾಡಲು ಬಯಸುವಿರಾ?';

  @override
  String get feedForYou => 'ನಿಮಗಾಗಿ';

  @override
  String get feedFollowing => 'ಫಾಲೋ ಮಾಡುತ್ತಿದ್ದೀರಿ';

  @override
  String get feedGigs => 'ಕೆಲಸಗಳು';

  @override
  String get quote => 'ಬಿಡ್';

  @override
  String get errorGeneric => 'ಏನೋ ತಪ್ಪಾಗಿದೆ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorNetwork => 'ಸಂಪರ್ಕ ದೋಷ. ದಯವಿಟ್ಟು ನಿಮ್ಮ ಇಂಟರ್ನೆಟ್ ಪರಿಶೀಲಿಸಿ.';

  @override
  String get offlineBannerMessage =>
      'ನೀವು ಆಫ್‌ಲೈನ್‌ನಲ್ಲಿದ್ದೀರಿ. ಕೆಲವು ವೈಶಿಷ್ಟ್ಯಗಳು ಸೀಮಿತವಾಗಿರಬಹುದು.';

  @override
  String get errorInvalidOtp => 'ಅಮಾನ್ಯವಾದ OTP. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get pageNotFound => 'ಪುಟ ಕಂಡುಬಂದಿಲ್ಲ';

  @override
  String get phoneNumber => 'ಫೋನ್ ಸಂಖ್ಯೆ';

  @override
  String get or => 'ಅಥವಾ';

  @override
  String get signWithGoogle => 'Google ನೊಂದಿಗೆ ಸೈನ್ ಇನ್ ಮಾಡಿ';

  @override
  String get wrongCodeTryAgain => 'ತಪ್ಪು ಕೋಡ್, ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get failedToGetIdToken => 'ID ಟೋಕನ್ ಪಡೆಯಲು ವಿಫಲವಾಗಿದೆ';

  @override
  String get phoneNumberNotSet => 'ಫೋನ್ ಸಂಖ್ಯೆಯನ್ನು ಹೊಂದಿಸಲಾಗಿಲ್ಲ';

  @override
  String get blockedAccounts => 'ಬ್ಲಾಕ್ ಮಾಡಲಾದ ಖಾತೆಗಳು';

  @override
  String get unblock => 'ಅನ್‌ಬ್ಲಾಕ್ ಮಾಡಿ';

  @override
  String get editProfile => 'ಪ್ರೊಫೈಲ್ ಅನ್ನು ಸಂಪಾದಿಸಿ';

  @override
  String get fullName => 'ಪೂರ್ಣ ಹೆಸರು';

  @override
  String get gender => 'ಲಿಂಗ';

  @override
  String get bioAbout => 'ಬಯೋ / ಬಗ್ಗೆ';

  @override
  String get phoneNo => 'ಫೋನ್ ಸಂಖ್ಯೆ.';

  @override
  String get gigHistory => 'ಕೆಲಸದ ಇತಿಹಾಸ';

  @override
  String get quoteHistory => 'ಬಿಡ್ ಇತಿಹಾಸ';

  @override
  String get profilePosts => 'ಪೋಸ್ಟ್‌ಗಳು';

  @override
  String get profileFollowers => 'ಫಾಲೋವರ್ಸ್';

  @override
  String get profileRatings => 'ರೇಟಿಂಗ್‌ಗಳು';

  @override
  String get profileGigsDone => 'ಮುಗಿಸಿದ ಕೆಲಸಗಳು';

  @override
  String get postUploadedSuccess =>
      'ಪೋಸ್ಟ್ ಅನ್ನು ಯಶಸ್ವಿಯಾಗಿ ಅಪ್‌ಲೋಡ್ ಮಾಡಲಾಗಿದೆ!';

  @override
  String get videoFeedComingSoon => 'ವೀಡಿಯೊ ಫೀಡ್ ಶೀಘ್ರದಲ್ಲೇ ಬರಲಿದೆ';

  @override
  String get connectBackendToLoadVideos =>
      'ವೀಡಿಯೊಗಳನ್ನು ಲೋಡ್ ಮಾಡಲು ಬ್ಯಾಕೆಂಡ್‌ಗೆ ಸಂಪರ್ಕಪಡಿಸಿ';

  @override
  String get addAudio => 'ಆಡಿಯೊ ಸೇರಿಸಿ';

  @override
  String get royaltyFreeMusic => 'ರಾಯಧನ ಮುಕ್ತ ಸಂಗೀತ';

  @override
  String get browseBuiltInLibrary =>
      'ನಮ್ಮ ಅಂತರ್ನಿರ್ಮಿತ ಲೈಬ್ರರಿಯನ್ನು ಬ್ರೌಸ್ ಮಾಡಿ';

  @override
  String get yourMusic => 'ನಿಮ್ಮ ಸಂಗೀತ';

  @override
  String get pickFromDevice => 'ನಿಮ್ಮ ಸಾಧನದಿಂದ ಆರಿಸಿ';

  @override
  String get recordVoice => 'ಧ್ವನಿಯನ್ನು ರೆಕಾರ್ಡ್ ಮಾಡಿ';

  @override
  String get recordYourOwnNarration => 'ನಿಮ್ಮ ಸ್ವಂತ ನಿರೂಪಣೆಯನ್ನು ರೆಕಾರ್ಡ್ ಮಾಡಿ';

  @override
  String get add => 'ಸೇರಿಸಿ';

  @override
  String get segmentRemoved => 'ಭಾಗವನ್ನು ತೆಗೆದುಹಾಕಲಾಗಿದೆ';

  @override
  String get segmentAdded => 'ಭಾಗವನ್ನು ಸೇರಿಸಲಾಗಿದೆ!';

  @override
  String get audioRemoved => 'ಆಡಿಯೊ ತೆಗೆದುಹಾಕಲಾಗಿದೆ';

  @override
  String get exportError => 'ರಫ್ತು ದೋಷ';

  @override
  String get failedToRenderVideo => 'ವೀಡಿಯೊ ರೆಂಡರ್ ಮಾಡಲು ವಿಫಲವಾಗಿದೆ';

  @override
  String get processingVideo => 'ವೀಡಿಯೊ ಪ್ರಕ್ರಿಯೆಗೊಳಿಸಲಾಗುತ್ತಿದೆ...';

  @override
  String get exporting => 'ರಫ್ತು ಮಾಡಲಾಗುತ್ತಿದೆ...';

  @override
  String get failedToDownloadMusic =>
      'ಸಂಗೀತವನ್ನು ಡೌನ್‌ಲೋಡ್ ಮಾಡಲು ವಿಫಲವಾಗಿದೆ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get libraryMusicApplied => 'ಲೈಬ್ರರಿ ಸಂಗೀತವನ್ನು ಅನ್ವಯಿಸಲಾಗಿದೆ';

  @override
  String get camera => 'ಕ್ಯಾಮೆರಾ';

  @override
  String get gallery => 'ಗ್ಯಾಲರಿ';

  @override
  String get cameraAccess => 'ಕ್ಯಾಮೆರಾ ಪ್ರವೇಶ';

  @override
  String get photoLibraryAccess => 'ಫೋಟೋ ಲೈಬ್ರರಿ ಪ್ರವೇಶ';

  @override
  String get cameraAccessMessage =>
      'ನಿಮ್ಮ ಪ್ರೊಫೈಲ್ ಚಿತ್ರವನ್ನು ತೆಗೆದುಕೊಳ್ಳಲು ViHi ಗೆ ಕ್ಯಾಮೆರಾ ಪ್ರವೇಶದ ಅಗತ್ಯವಿದೆ. ಇದು ಇತರರು ನಿಮ್ಮನ್ನು ಗುರುತಿಸಲು ಸಹಾಯ ಮಾಡುತ್ತದೆ.';

  @override
  String get photoLibraryAccessMessage =>
      'ಪ್ರೊಫೈಲ್ ಚಿತ್ರವನ್ನು ಆಯ್ಕೆ ಮಾಡಲು ViHi ಗೆ ನಿಮ್ಮ ಫೋಟೋಗಳ ಪ್ರವೇಶದ ಅಗತ್ಯವಿದೆ. ಇದು ಇತರರು ನಿಮ್ಮನ್ನು ಗುರುತಿಸಲು ಸಹಾಯ ಮಾಡುತ್ತದೆ.';

  @override
  String get allowAccess => 'ಪ್ರವೇಶವನ್ನು ಅನುಮತಿಸಿ';

  @override
  String get notNow => 'ಈಗ ಬೇಡ';

  @override
  String get openSettings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಿರಿ';

  @override
  String get cameraDisabled => 'ಕ್ಯಾಮೆರಾ ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ';

  @override
  String get photosDisabled => 'ಫೋಟೋಗಳನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ';

  @override
  String get cameraDisabledMessage =>
      'ಕ್ಯಾಮೆರಾ ಪ್ರವೇಶವನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ. ಫೋಟೋಗಳನ್ನು ತೆಗೆದುಕೊಳ್ಳಲು ದಯವಿಟ್ಟು ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಅದನ್ನು ಸಕ್ರಿಯಗೊಳಿಸಿ.';

  @override
  String get photosDisabledMessage =>
      'ಫೋಟೋ ಲೈಬ್ರರಿ ಪ್ರವೇಶವನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ. ಫೋಟೋಗಳನ್ನು ಆಯ್ಕೆ ಮಾಡಲು ದಯವಿಟ್ಟು ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಅದನ್ನು ಸಕ್ರಿಯಗೊಳಿಸಿ.';

  @override
  String get allowVihiCameraGallery =>
      'ಈ ಸಾಧನದ ಕ್ಯಾಮೆರಾ ಮತ್ತು ಗ್ಯಾಲರಿಯನ್ನು ಪ್ರವೇಶಿಸಲು ViHi ಗೆ ಅನುಮತಿ ನೀಡಬೇಕೆ?';

  @override
  String get allowAllTheTime => 'ಯಾವಾಗಲೂ ಅನುಮತಿಸಿ';

  @override
  String get allowOnlyWhileUsing => 'ಅಪ್ಲಿಕೇಶನ್ ಬಳಸುವಾಗ ಮಾತ್ರ ಅನುಮತಿಸಿ';

  @override
  String get deny => 'ನಿರಾಕರಿಸಿ';

  @override
  String get ok => 'ಸರಿ';

  @override
  String get inbox => 'ಇನ್‌ಬಾಕ್ಸ್';

  @override
  String get searchInbox => 'ಇನ್‌ಬಾಕ್ಸ್‌ನಲ್ಲಿ ಹುಡುಕಿ...';

  @override
  String get typeAMessage => 'ಸಂದೇಶವನ್ನು ಟೈಪ್ ಮಾಡಿ...';

  @override
  String get messages => 'ಸಂದೇಶಗಳು';

  @override
  String get noChatsYet => 'ಇನ್ನೂ ಯಾವುದೇ ಚಾಟ್‌ಗಳಿಲ್ಲ';

  @override
  String get noChatsDescription =>
      'ನೀವು ಯಾರೊಂದಿಗಾದರೂ ಸಂಪರ್ಕ ಹೊಂದಿದಾಗ, ನಿಮ್ಮ ಸಂಭಾಷಣೆಗಳು ಇಲ್ಲಿ ಗೋಚರಿಸುತ್ತವೆ.';

  @override
  String get accept => 'ಸ್ವೀಕರಿಸಿ';

  @override
  String get reject => 'ನಿರಾಕರಿಸಿ';

  @override
  String get decline => 'ನಿರಾಕರಿಸಿ';

  @override
  String get connectionRequest => 'ಸಂಪರ್ಕ ವಿನಂತಿ';

  @override
  String get viewProfile => 'ಪ್ರೊಫೈಲ್ ವೀಕ್ಷಿಸಿ';

  @override
  String get hired => 'ನೇಮಕಗೊಂಡಿದ್ದಾರೆ';

  @override
  String get confirmHiring => 'ನೇಮಕಾತಿಯನ್ನು ಖಚಿತಪಡಿಸಿ';

  @override
  String get confirmHiringTitle => 'ನೀವು ನೇಮಿಸಿಕೊಳ್ಳಲಿದ್ದೀರಿ';

  @override
  String get addPost => 'ಪೋಸ್ಟ್ ಸೇರಿಸಿ';

  @override
  String get newPost => 'ಹೊಸ ಪೋಸ್ಟ್';

  @override
  String get createGigPost => 'ಕೆಲಸದ ಪೋಸ್ಟ್ ರಚಿಸಿ';

  @override
  String get selectMedia => 'ಮಾಧ್ಯಮವನ್ನು ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get nextStep => 'ಮುಂದೆ';

  @override
  String get alerts => 'ಅಲರ್ಟ್‌ಗಳು';

  @override
  String get noNotifications => 'ಇನ್ನೂ ಯಾವುದೇ ಅಧಿಸೂಚನೆಗಳಿಲ್ಲ';

  @override
  String get noNotificationsDescription =>
      'ನೀವು ಅಧಿಸೂಚನೆಗಳನ್ನು ಸ್ವೀಕರಿಸಿದಾಗ, ಅವು ಇಲ್ಲಿ ಗೋಚರಿಸುತ್ತವೆ.';

  @override
  String get ratingsAndReviews => 'ರೇಟಿಂಗ್‌ಗಳು ಮತ್ತು ವಿಮರ್ಶೆಗಳು';

  @override
  String get notificationSettings => 'ಅಧಿಸೂಚನೆ ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

  @override
  String get language => 'ಭಾಷೆ';

  @override
  String get locationSettings => 'ಸ್ಥಳ ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

  @override
  String get clearCache => 'ಕ್ಯಾಶೆ ತೆರವುಗೊಳಿಸಿ';

  @override
  String get cacheCleared => 'ಕ್ಯಾಶೆ ತೆರವುಗೊಳಿಸಲಾಗಿದೆ';

  @override
  String get reportProblem => 'ಸಮಸ್ಯೆಯನ್ನು ವರದಿ ಮಾಡಿ';

  @override
  String get account => 'ಖಾತೆ';

  @override
  String get preferences => 'ಆದ್ಯತೆಗಳು';

  @override
  String get support => 'ಬೆಂಬಲ';

  @override
  String get continueToChat => 'ಚಾಟ್ ಮುಂದುವರಿಸಿ';

  @override
  String get youAreHired => 'ನೀವು ನೇಮಕಗೊಂಡಿದ್ದೀರಿ!';

  @override
  String get hiredExclamation => 'ನೇಮಕಗೊಂಡಿದ್ದಾರೆ!';

  @override
  String youHaveBeenHiredBy(String name) {
    return 'ನಮ್ಮಿಂದ ನೀವು $name ನೇಮಕಗೊಂಡಿದ್ದೀರಿ!\nಕೆಲಸ ಪ್ರಾರಂಭಿಸುವ ಸಮಯ ಬಂದಿದೆ.';
  }

  @override
  String hiringOfConfirmed(String name) {
    return '$name ಅವರ ನೇಮಕಾತಿಯನ್ನು ಖಚಿತಪಡಿಸಲಾಗಿದೆ!\nಸಹಾಯ ಬರಲಿದೆ.';
  }

  @override
  String get yesHire => 'ಹೌದು, ನೇಮಿಸಿಕೊಳ್ಳಿ';

  @override
  String get confirmHiringQuestion => 'ನೇಮಕಾತಿಯನ್ನು ಖಚಿತಪಡಿಸುತ್ತೀರಾ?';

  @override
  String areYouSureWantToHire(String name) {
    return 'ನೀವು ಖಚಿತವಾಗಿ $name ಅವರನ್ನು\nನೇಮಿಸಿಕೊಳ್ಳಲು ಬಯಸುವಿರಾ?';
  }

  @override
  String get notificationsDisabled => 'ಅಧಿಸೂಚನೆಗಳನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ';

  @override
  String get notificationsDisabledMessage =>
      'ಅಧಿಸೂಚನೆಗಳನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ. ನವೀಕರಣಗಳನ್ನು ಪಡೆಯಲು ದಯವಿಟ್ಟು ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಅವುಗಳನ್ನು ಸಕ್ರಿಯಗೊಳಿಸಿ.';

  @override
  String get locationDisabled => 'ಸ್ಥಳವನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ';

  @override
  String get locationDisabledMessage =>
      'ಸ್ಥಳ ಪ್ರವೇಶವನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ. ಈ ವೈಶಿಷ್ಟ್ಯವನ್ನು ಬಳಸಲು ದಯವಿಟ್ಟು ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಅದನ್ನು ಸಕ್ರಿಯಗೊಳಿಸಿ.';

  @override
  String get reportUser => 'ಬಳಕೆದಾರರನ್ನು ವರದಿ ಮಾಡಿ';

  @override
  String get reportUserMessage =>
      'ದಯವಿಟ್ಟು ಈ ಬಳಕೆದಾರರನ್ನು ವರದಿ ಮಾಡಲು ಕಾರಣವನ್ನು ಆಯ್ಕೆಮಾಡಿ.';

  @override
  String get report => 'ವರದಿ';

  @override
  String get reportWhyTitle => 'ಈ ಖಾತೆಯನ್ನು ಏಕೆ ವರದಿ ಮಾಡುತ್ತಿದ್ದೀರಿ?';

  @override
  String get reportWhySubtitle =>
      'ನಿಮ್ಮ ವರದಿ ಅನಾಮಧೇಯವಾಗಿದೆ; ಅಪಾಯದ ಸಂದರ್ಭದಲ್ಲಿ ಸ್ಥಳೀಯ ತುರ್ತು ಸೇವೆಗಳನ್ನು ಸಂಪರ್ಕಿಸಿ.';

  @override
  String get reportWhyPostTitle =>
      'ನೀವು ಈ ಪೋಸ್ಟ್ ಅನ್ನು ಏಕೆ ವರದಿ ಮಾಡುತ್ತಿದ್ದೀರಿ?';

  @override
  String get reportWhyPostSubtitle =>
      'ನಿಮ್ಮ ವರದಿ ಅನಾಮಧೇಯವಾಗಿದೆ ಮತ್ತು Vihi ಅನ್ನು ಸುರಕ್ಷಿತವಾಗಿರಿಸಲು ಸಹಾಯ ಮಾಡುತ್ತದೆ.';

  @override
  String get reportReasonFake => 'ನಕಲಿ ಅಥವಾ ಯಾರನ್ನಾದರೂ ಅನುಕರಿಸುವುದು';

  @override
  String get reportReasonScam => 'ಮೋಸ ಅಥವಾ ವಂಚನಾ ಚಟುವಟಿಕೆ';

  @override
  String get reportReasonMisleading => 'ದಾರಿತಪ್ಪಿಸುವ ಸೇವಾ ಒದಗಿಸುವವರ ಮಾಹಿತಿ';

  @override
  String get reportReasonHarassment => 'ಕಿರುಕುಳ ಅಥವಾ ಅತ್ಯಾಚಾರಿ ನಡವಳಿಕೆ';

  @override
  String get reportReasonSpam => 'ಸ್ಪ್ಯಾಮ್ ಖಾತೆ';

  @override
  String get reportReasonIllegal =>
      'ಕಾನೂನುಬಾಹಿರ ಅಥವಾ ಅಸುರಕ್ಷಿತ ಸೇವೆಗಳನ್ನು ಒದಗಿಸುವುದು';

  @override
  String get reportReasonSuspicious => 'ಸಂಶಯಾಸ್ಪದ ಚಟುವಟಿಕೆ';

  @override
  String get reportReasonOther => 'ಇತರೆ';

  @override
  String get reportOtherPlaceholder => 'ನಿಮ್ಮ ವರದಿಯ ಕಾರಣವನ್ನು ಇಲ್ಲಿ ಬರೆಯಿರಿ.';

  @override
  String get reportThanksTitle => 'ನಿಮ್ಮ ಅಭಿಪ್ರಾಯಕ್ಕೆ ಧನ್ಯವಾದಗಳು';

  @override
  String get reportThanksMessage =>
      'Vihi ಅನ್ನು ಸುರಕ್ಷಿತವಾಗಿ ಇರಿಸಲು ಸಹಾಯ ಮಾಡಿದ್ದಕ್ಕೆ ಧನ್ಯವಾದಗಳು. ನಮ್ಮ ತಂಡ ಈ ವರದಿಯನ್ನು ಪರಿಶೀಲಿಸಿ ಅಗತ್ಯವಿದ್ದರೆ ಸೂಕ್ತ ಕ್ರಮ ತೆಗೆದುಕೊಳ್ಳುತ್ತದೆ.';

  @override
  String get reportThanksButton => 'ಮುಖಪುಟ';

  @override
  String get reportAndBlock => 'ರಿಪೋರ್ಟ್ ಮಾಡಿ ಮತ್ತು ಬ್ಲಾಕ್ ಮಾಡಿ';

  @override
  String blockUsername(String username) {
    return 'ಬ್ಲಾಕ್ ಮಾಡಿ $username';
  }

  @override
  String get blockUser => 'ಬಳಕೆದಾರರನ್ನು ಬ್ಲಾಕ್ ಮಾಡಿ';

  @override
  String get blockUserMessage =>
      'ನೀವು ಖಚಿತವಾಗಿ ಈ ಬಳಕೆದಾರರನ್ನು ಬ್ಲಾಕ್ ಮಾಡಲು ಬಯಸುವಿರಾ? ಇನ್ನು ಮುಂದೆ ನೀವು ಅವರಿಂದ ಸಂದೇಶಗಳನ್ನು ಸ್ವೀಕರಿಸುವುದಿಲ್ಲ.';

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
  String get block => 'ಬ್ಲಾಕ್';

  @override
  String get shareProfile => 'ಪ್ರೊಫೈಲ್ ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String get profileTabVideos => 'ವೀಡಿಯೊಗಳು';

  @override
  String get profileTabGigsPosted => 'ಪ್ರಕಟಿಸಿದ ಕೆಲಸಗಳು';

  @override
  String get profileTabGigsDone => 'ಮುಗಿಸಿದ ಕೆಲಸಗಳು';

  @override
  String get profileTabSaved => 'ಉಳಿಸಿದವು';

  @override
  String get genderMale => 'ಪುರುಷ';

  @override
  String get genderFemale => 'ಮಹಿಳೆ';

  @override
  String get genderOther => 'ಇತರೆ';

  @override
  String get genderPreferNotToSay => 'ಹೇಳಲು ಇಷ್ಟವಿಲ್ಲ';

  @override
  String get dateOfBirth => 'ಜನ್ಮ ದಿನಾಂಕ';

  @override
  String get country => 'ದೇಶ';

  @override
  String get change => 'ಬದಲಿಸಿ';

  @override
  String nextUsernameChange(String date) {
    return 'ಮುಂದಿನ ಬದಲಾವಣೆ: $date';
  }

  @override
  String get tapAgainToExit => 'ಹೊರಹೋಗಲು ಮತ್ತೆ ಟ್ಯಾಪ್ ಮಾಡಿ';

  @override
  String get stopExportTitle => 'ರಫ್ತು ಮಾಡುವುದನ್ನು ನಿಲ್ಲಿಸಬೇಕೆ?';

  @override
  String get backToEditorExportMessage =>
      'ನೀವು ಎಡಿಟರ್‌ಗೆ ಹಿಂತಿರುಗಿದರೆ, ಪ್ರಸ್ತುತ ರಫ್ತು ನಿಲ್ಲುತ್ತದೆ ಮತ್ತು ನೀವು ಮತ್ತೆ ರಫ್ತು ಮಾಡಬೇಕಾಗುತ್ತದೆ. ಹಿಂತಿರುಗಬೇಕೆ?';

  @override
  String get backExportGoBackMessage =>
      'ನೀವು ಹಿಂತಿರುಗಿದರೆ, ರಫ್ತು ನಿಲ್ಲುತ್ತದೆ ಮತ್ತು ನೀವು ಮತ್ತೆ ರಫ್ತು ಮಾಡಬೇಕಾಗುತ್ತದೆ. ಮುಂದುವರಿಸಬೇಕೆ?';

  @override
  String get goBack => 'ಹಿಂದಕ್ಕೆ ಹೋಗಿ';

  @override
  String get stay => 'ಇಲ್ಲೇ ಇರಿ';

  @override
  String get select => 'ಆಯ್ಕೆ ಮಾಡಿ';

  @override
  String get mediaPickerRecents => 'ಇತ್ತೀಚಿನವುಗಳು';

  @override
  String get mediaPickerPhotos => 'ಫೋಟೋಗಳು';

  @override
  String get mediaPickerVideos => 'ವೀಡಿಯೊಗಳು';

  @override
  String get mediaPickerAllAlbums => 'ಎಲ್ಲಾ ಆಲ್ಬಮ್‌ಗಳು';

  @override
  String get mediaPickerSelectAlbum => 'ಆಲ್ಬಮ್ ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get updateReadyTitle => 'ಅಪ್‌ಡೇಟ್ ಸಿದ್ಧವಾಗಿದೆ';

  @override
  String get updateReadyMessage =>
      'ಇತ್ತೀಚಿನ ಬದಲಾವಣೆಗಳನ್ನು ಅನ್ವಯಿಸಲು ಈಗ ಪುನಃ ಪ್ರಾರಂಭಿಸಿ.';

  @override
  String get restartNow => 'ಈಗ ಪುನಃ ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get remindMeIn5Min => '5 ನಿಮಿಷಗಳ ನಂತರ ನೆನಪಿಸಿ';

  @override
  String get updateAvailableTitle => 'ಅಪ್‌ಡೇಟ್ ಲಭ್ಯವಿದೆ';

  @override
  String get updateAvailableMessage =>
      'ಪ್ಲೇ ಸ್ಟೋರ್‌ನಲ್ಲಿ ಹೊಸ ಆವೃತ್ತಿ ಲಭ್ಯವಿದೆ. ಇತ್ತೀಚಿನ ವೈಶಿಷ್ಟ್ಯಗಳನ್ನು ಪಡೆಯಲು ಈಗ ಅಪ್‌ಡೇಟ್ ಮಾಡಿ.';

  @override
  String get update => 'ಅಪ್‌ಡೇಟ್ ಮಾಡಿ';

  @override
  String get appUpdate => 'ಆಪ್ ಅಪ್‌ಡೇಟ್';

  @override
  String get appStore => 'ಆಪ್ ಸ್ಟೋರ್';

  @override
  String get playStore => 'ಪ್ಲೇ ಸ್ಟೋರ್';

  @override
  String get shorebird => 'ಶೋರ್‌ಬರ್ಡ್';

  @override
  String get appUpdateInstalledVersion => 'ಪ್ರಸ್ತುತ ಆವೃತ್ತಿ';

  @override
  String get appUpdateCheckAgain => 'ಮತ್ತೊಮ್ಮೆ ಪರಿಶೀಲಿಸಿ';

  @override
  String appUpdateCheckAgainCountdown(int seconds) {
    return '$seconds ಸೆಕೆಂಡುಗಳಲ್ಲಿ ಮತ್ತೆ ಪರಿಶೀಲಿಸಿ';
  }

  @override
  String get appUpdateStatusNotChecked => 'ಇನ್ನೂ ಪರಿಶೀಲಿಸಿಲ್ಲ';

  @override
  String get appUpdateStatusUnsupported => 'ಲಭ್ಯವಿಲ್ಲ';

  @override
  String get appUpdateStatusChecking => 'ಅಪ್‌ಡೇಟ್‌ಗಳನ್ನು ಪರಿಶೀಲಿಸಲಾಗುತ್ತಿದೆ...';

  @override
  String get appUpdateStatusUpToDate => 'ಇತ್ತೀಚಿನ ಆವೃತ್ತಿಯಲ್ಲಿದೆ';

  @override
  String get appUpdateStatusAvailable => 'ಅಪ್‌ಡೇಟ್ ಲಭ್ಯವಿದೆ';

  @override
  String get appUpdateStatusInProgress => 'ಅಪ್‌ಡೇಟ್ ನಡೆಯುತ್ತಿದೆ';

  @override
  String get appUpdateStatusDownloaded => 'ಪೂರ್ಣಗೊಳಿಸಲು ಸಿದ್ಧವಾಗಿದೆ';

  @override
  String get appUpdateStatusOpenStore => 'ಪ್ಲೇ ಸ್ಟೋರ್‌ನಲ್ಲಿ ತೆರೆಯಿರಿ';

  @override
  String get appUpdateStatusError => 'ಈಗಲೇ ಪರಿಶೀಲಿಸಲಾಗಲಿಲ್ಲ';

  @override
  String get appUpdateDownloadUpdate => 'ಈಗ ಅಪ್‌ಡೇಟ್ ಮಾಡಿ';

  @override
  String get appUpdateRestartToInstall => 'ಪೂರ್ಣಗೊಳಿಸಲು ಪುನಃ ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get appUpdateOpenPlayStore => 'ಪ್ಲೇ ಸ್ಟೋರ್ ತೆರೆಯಿರಿ';

  @override
  String get appUpdateDownloadPatch => 'ಈಗ ಅಪ್‌ಡೇಟ್ ಮಾಡಿ';

  @override
  String get appUpdateShorebirdOutdated => 'ಪ್ಯಾಚ್ ಲಭ್ಯವಿದೆ';

  @override
  String get appUpdateShorebirdRestartRequired => 'ಪುನಃ ಪ್ರಾರಂಭಿಸಬೇಕು';

  @override
  String get appUpdateShorebirdUnavailable => 'ಈ ಬಿಲ್ಡ್‌ನಲ್ಲಿ ಲಭ್ಯವಿಲ್ಲ';

  @override
  String get appUpdateShorebirdBlockedByPlayStore =>
      'ಪ್ಲೇ ಸ್ಟೋರ್ ಅಪ್‌ಡೇಟ್‌ಗೆ ಆದ್ಯತೆ ಇದೆ';

  @override
  String get appUpdateIosTitle => 'ಅಪ್‌ಡೇಟ್‌ಗಳು ಆಪ್ ಸ್ಟೋರ್ ಮೂಲಕ ಬರುತ್ತವೆ';

  @override
  String get appUpdateIosPlaceholder =>
      'iPhone‌ನಲ್ಲಿ ಹೊಸ ಆವೃತ್ತಿಗಳನ್ನು ಇನ್‌ಸ್ಟಾಲ್ ಮಾಡಲು ಆಪ್ ಸ್ಟೋರ್ ಬಳಸಿ. ಈಗಾಗಲೇ ಡೌನ್‌ಲೋಡ್ ಆಗಿರುವ ಅಪ್‌ಡೇಟ್ ಅನ್ನು ಪೂರ್ಣಗೊಳಿಸಲು ಪುನಃ ಪ್ರಾರಂಭಿಸಬೇಕಾದರೆ, ಅದನ್ನು ಇಲ್ಲಿ ಮಾಡಬಹುದು.';

  @override
  String get appUpdateCheckingMessage =>
      'ನಿಮ್ಮ ಆಪ್‌ಗೆ ಹೊಸ ಆವೃತ್ತಿ ಲಭ್ಯವಿದೆಯೇ ಎಂದು ನಾವು ಪರಿಶೀಲಿಸುತ್ತಿದ್ದೇವೆ.';

  @override
  String get appUpdateUpToDateMessage =>
      'ನಿಮ್ಮ ಬಳಿ ಈಗಾಗಲೇ ಆಪ್‌ನ ಇತ್ತೀಚಿನ ಲಭ್ಯವಿರುವ ಆವೃತ್ತಿಯಿದೆ.';

  @override
  String get appUpdateAvailableMessageSimple =>
      'ಆಪ್‌ನ ಹೊಸ ಆವೃತ್ತಿ ಸಿದ್ಧವಾಗಿದೆ. ಎಲ್ಲವೂ ಇತ್ತೀಚಿನದಾಗಿರಲು ಈಗ ಅಪ್‌ಡೇಟ್ ಮಾಡಿ.';

  @override
  String get appUpdateInProgressMessage =>
      'ನಿಮ್ಮ ಅಪ್‌ಡೇಟ್ ಸಿದ್ಧಗೊಳ್ಳುತ್ತಿದೆ. ಅದು ಪೂರ್ಣಗೊಳ್ಳುವವರೆಗೆ ಆಪ್ ತೆರೆದೆಯೇ ಇಡಿ.';

  @override
  String get appUpdateReadyMessage =>
      'ಅಪ್‌ಡೇಟ್ ಡೌನ್‌ಲೋಡ್ ಆಗಿದೆ. ಇನ್‌ಸ್ಟಾಲೇಶನ್ ಪೂರ್ಣಗೊಳಿಸಲು ಆಪ್ ಅನ್ನು ಪುನಃ ಪ್ರಾರಂಭಿಸಿ.';

  @override
  String get appUpdateOpenStoreMessage =>
      'ಪ್ಲೇ ಸ್ಟೋರ್‌ನಿಂದ ಆಪ್‌ನ ಇತ್ತೀಚಿನ ಆವೃತ್ತಿಯನ್ನು ಪಡೆಯಿರಿ.';

  @override
  String get appUpdateUnsupportedBuildTitle =>
      'ಈ ಬಿಲ್ಡ್‌ನಲ್ಲಿ ಅಪ್‌ಡೇಟ್‌ಗಳು ಲಭ್ಯವಿಲ್ಲ';

  @override
  String get appUpdateUnsupportedBuildMessage =>
      'ಇಲ್ಲಿ ಅಪ್‌ಡೇಟ್‌ಗಳನ್ನು ಪಡೆಯಲು ಈ ಸಾಧನದಲ್ಲಿ ಆಪ್‌ನ ಪ್ಲೇ ಸ್ಟೋರ್ ಆವೃತ್ತಿಯನ್ನು ಇನ್‌ಸ್ಟಾಲ್ ಮಾಡಿ.';

  @override
  String get appUpdateErrorMessage =>
      'ಈಗ ಅಪ್‌ಡೇಟ್ ಪರಿಶೀಲನೆಯನ್ನು ಪೂರ್ಣಗೊಳಿಸಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಸ್ವಲ್ಪ ಹೊತ್ತಿನ ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String appUpdateCurrentPatch(int number) {
    return 'ಪ್ರಸ್ತುತ ಪ್ಯಾಚ್: $number';
  }

  @override
  String appUpdateNextPatch(int number) {
    return 'ಡೌನ್‌ಲೋಡ್ ಮಾಡಿದ ಪ್ಯಾಚ್: $number';
  }

  @override
  String appUpdateAvailableVersionCode(int code) {
    return 'ಲಭ್ಯವಿರುವ ಆವೃತ್ತಿ ಕೋಡ್: $code';
  }

  @override
  String appUpdateStalenessDays(int days) {
    return '$days ದಿನಗಳಿಂದ ಲಭ್ಯ';
  }

  @override
  String get shareWith => 'ಜೊತೆ ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String get whatsapp => 'Whatsapp';

  @override
  String get whatsappStatus => 'Whatsapp Status';

  @override
  String get snapchat => 'Snapchat';

  @override
  String get copyLink => 'ಲಿಂಕ್ ನಕಲು ಮಾಡಿ';

  @override
  String get share => 'ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String get send => 'ಕಳುಹಿಸಿ';

  @override
  String get linkCopied => 'ಲಿಂಕ್ ಕ್ಲಿಪ್‌ಬೋರ್ಡ್‌ಗೆ ನಕಲು ಮಾಡಲಾಗಿದೆ';

  @override
  String get gigRibbonView => 'ನೋಡಿ';

  @override
  String get gigDetailsUrgent => 'ತುರ್ತು';

  @override
  String get gigDetailsGigCompleted => 'ಕೆಲಸ ಪೂರ್ಣ';

  @override
  String get gigDetailsGigInProgress => 'ಕೆಲಸ ನಡೆಯುತ್ತಿದೆ';

  @override
  String get gigDetailsEngineerArriving => 'ಇಂಜಿನಿಯರ್ ಬರಲಿದ್ದಾರೆ';

  @override
  String get gigDetailsGigStartPending => 'ಕೆಲಸ ಪ್ರಾರಂಭಕ್ಕೆ ನಿರೀಕ್ಷಿಸಲಾಗಿದೆ';

  @override
  String get gigDetailsCancelGig => 'ಕೆಲಸ ರದ್ದುಮಾಡಿ';

  @override
  String get gigDetailsReject => 'ತಿರಸ್ಕರಿಸಿ';

  @override
  String get gigDetailsStart => 'ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get gigDetailsHire => 'ನೇಮಿಸಿ';

  @override
  String get gigDetailsMarkAsDone => 'ಪೂರ್ಣವಾಗಿದೆ ಎಂದು ಗುರುತಿಸಿ';

  @override
  String get gigHistoryAll => 'ಎಲ್ಲಾ';

  @override
  String get gigHistoryThisMonth => 'ಈ ತಿಂಗಳು';

  @override
  String get gigHistoryCompleted => 'ಪೂರ್ಣಗೊಂಡಿದೆ';

  @override
  String get gigHistoryEmpty => 'ಇನ್ನೂ ಯಾವುದೇ ಕೆಲಸಗಳಿಲ್ಲ.';

  @override
  String get quoteHistoryAll => 'ಎಲ್ಲಾ';

  @override
  String get quoteHistoryHired => 'ನೇಮಿಸಲಾಗಿದೆ';

  @override
  String get quoteHistoryPending => 'ಬಾಕಿ';

  @override
  String get quoteHistoryRejected => 'ತಿರಸ್ಕರಿಸಲಾಗಿದೆ';

  @override
  String get notificationsTitle => 'ಅಧಿಸೂಚನೆಗಳು';

  @override
  String get notificationsPauseAllTitle => 'ಎಲ್ಲವನ್ನೂ ವಿರಾಮಗೊಳಿಸಿ';

  @override
  String get notificationsPauseAllSubtitle =>
      'ಎಲ್ಲ ಅಧಿಸೂಚನೆಗಳನ್ನು ತಾತ್ಕಾಲಿಕವಾಗಿ ವಿರಾಮಗೊಳಿಸಿ';

  @override
  String get notificationsPushOnlyInfo =>
      'ಈ ಸೆಟ್ಟಿಂಗ್‌ಗಳು ಪುಶ್ ಅಧಿಸೂಚನೆಗಳಿಗೆ ಮಾತ್ರ ಅನ್ವಯಿಸುತ್ತವೆ. ಆಪ್ ಒಳಗಿನ ಅಲರ್ಟ್‌ಗಳು ಮತ್ತು ಚಾಟ್ ಬ್ಯಾನರ್‌ಗಳು ಹಾಗೆಯೇ ಕಾಣಿಸುತ್ತವೆ.';

  @override
  String get notificationsSystemAlerts => 'ಸಿಸ್ಟಮ್ ಎಚ್ಚರಿಕೆಗಳು';

  @override
  String get notificationsSocialSection => 'ಸಾಮಾಜಿಕ';

  @override
  String get notificationsNewGigPostings => 'ಹೊಸ ಉದ್ಯೋಗ ಪ್ರಕಟಣೆಗಳು';

  @override
  String get notificationsQuoteStatusUpdates => 'ಬಿಡ್ ಸ್ಥಿತಿ ನವೀಕರಣಗಳು';

  @override
  String get notificationsLikes => 'ಇಷ್ಟಗಳು';

  @override
  String get notificationsFollows => 'ಫಾಲೋಗಳು';

  @override
  String get notificationsMessagesSection => 'ಸಂದೇಶಗಳು';

  @override
  String get notificationsDirectMessages => 'ನೇರ ಸಂದೇಶಗಳು';

  @override
  String get notificationsComments => 'ಕಾಮೆಂಟ್‌ಗಳು';

  @override
  String get notificationsMentions => 'ಉಲ್ಲೇಖಗಳು';

  @override
  String get notificationsReplies => 'ಪ್ರತ್ಯುತ್ತರಗಳು';

  @override
  String get notificationsVideoSection => 'ವಿಡಿಯೋ';

  @override
  String get notificationsVideoUpdates => 'ವಿಡಿಯೋ ನವೀಕರಣಗಳು';

  @override
  String get notificationsPromotionSection => 'ಪ್ರಮೋಶನ್';

  @override
  String get notificationsPersonalizedOffers => 'ವೈಯಕ್ತಿಕ ಆಫರ್‌ಗಳು';

  @override
  String get notificationsNewsletter => 'ನವೀನ ಪತ್ರಿಕೆ';

  @override
  String get contactSupportIntro =>
      'ಕೆಳಗೆ ನಮ್ಮನ್ನು ಸಂಪರ್ಕಿಸಿ ಅಥವಾ ಸಮಸ್ಯೆಯನ್ನು ವರದಿ ಮಾಡಿ. ಸಾಧ್ಯವಾದಷ್ಟು ಬೇಗ ನಮ್ಮ ತಂಡ ನಿಮ್ಮನ್ನು ಸಂಪರ್ಕಿಸುತ್ತದೆ.';

  @override
  String get contactSupportSectionCustomerSupport => 'ಕಸ್ಟಮರ್ ಸಪೋರ್ಟ್';

  @override
  String get contactSupportEmailLabel => 'ಇಮೇಲ್ ವಿಳಾಸ';

  @override
  String get contactSupportEmailValue => 'hello@neosenth.com';

  @override
  String get contactSupportReportProblemSubtitle =>
      'ಇಲ್ಲಿ ಯಾವುದೇ ಸಮಸ್ಯೆ ಅಥವಾ ತಾಂತ್ರಿಕ ದೂರು ಸಲ್ಲಿಸಿ';

  @override
  String get helpSupportSectionContactUs => 'ಸಂಪರ್ಕಿಸಿ';

  @override
  String get helpSupportSectionFaq => 'ಅವಕಾಶವಿರುವ ಪ್ರಶ್ನೆಗಳು';

  @override
  String get helpSupportContactSupportButton => 'ಸಪೋರ್ಟ್ ಅನ್ನು ಸಂಪರ್ಕಿಸಿ';

  @override
  String get helpSupportFaqQ1 => 'ಜಾಬ್ ಅನ್ನು ಹೇಗೆ ಪೋಸ್ಟ್ ಮಾಡುವುದು?';

  @override
  String get helpSupportFaqA1 =>
      'ಫೀಡ್ ಟ್ಯಾಬ್‌ಗೆ ಹೋಗಿ + ಬಟನ್ ಒತ್ತಿ, ಅಥವಾ ಕೆಲಸಗಳ ವಿಭಾಗವನ್ನು ತೆರೆದು \"ಕೆಲಸ ಪೋಸ್ಟ್ ಮಾಡಿ\" ಆಯ್ಕೆಯನ್ನು ಟ್ಯಾಪ್ ಮಾಡಿ. ವಿವರಗಳನ್ನು ಭರ್ತಿ ಮಾಡಿ ಪ್ರಕಟಿಸಿ.';

  @override
  String get helpSupportFaqQ2 => 'ಯಾವ ಪಾವತಿ ವಿಧಾನಗಳನ್ನು ಬೆಂಬಲಿಸಲಾಗುತ್ತದೆ?';

  @override
  String get helpSupportFaqA2 =>
      'ನಾವು ಕಾರ್ಡ್ ಪಾವತಿಗಳು, UPI ಮತ್ತು ವಾಲೆಟ್ ಅನ್ನು ಬೆಂಬಲಿಸುತ್ತೇವೆ. ನೀವು ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಪಾವತಿ ವಿಧಾನಗಳನ್ನು ಸೇರಿಸಬಹುದು ಅಥವಾ ಬದಲಾಯಿಸಬಹುದು.';

  @override
  String get helpSupportFaqQ3 => 'ನನ್ನ ಖಾತೆಯನ್ನು ಹೇಗೆ ಪರಿಶೀಲಿಸಿಕೊಳ್ಳಬೇಕು?';

  @override
  String get helpSupportFaqA3 =>
      'ನಿಮ್ಮ ಪ್ರೊಫೈಲ್ ಪೂರ್ಣಗೊಳಿಸಿ ಮತ್ತು ಫೋನ್ ಸಂಖ್ಯೆಯನ್ನು ಸೇರಿಸಿ. ನಿಮ್ಮ ಗುರುತನ್ನು ದೃಢೀಕರಿಸಲು ನಾವು ಪರಿಶೀಲನಾ ಕೋಡ್ ಅಥವಾ ಲಿಂಕ್ ಕಳುಹಿಸಬಹುದು.';

  @override
  String get helpSupportFaqQ4 => 'ನಾನು ನೇಮಿಸಿದ ಸೇವೆಯನ್ನು ರದ್ದುಮಾಡಬಹುದೇ?';

  @override
  String get helpSupportFaqA4 =>
      'ಹೌದು. ಕೆಲಸ ಅಥವಾ ಬಿಡ್ ವಿವರ ಪುಟವನ್ನು ತೆರೆದು ಕೆಲಸ ಪ್ರಾರಂಭವಾಗುವ ಮೊದಲು \"Cancel\" ಬಳಸಿ. ಮರುಪಾವತಿಗಳು ನಮ್ಮ ರದ್ದತಿ ನೀತಿಗೆ ಒಳಪಡುತ್ತವೆ.';

  @override
  String get reportProblemIssueTitleLabel => 'ಇಶ್ಯೂ ಶೀರ್ಷಿಕೆ';

  @override
  String get reportProblemIssueTitleHint =>
      'ಉದಾ: ಜಾಬ್ ವಿಡಿಯೋ ಅಪ್‌ಲೋಡ್ ಆಗುತ್ತಿಲ್ಲ';

  @override
  String get reportProblemDescriptionLabel => 'ವಿವರಣೆ';

  @override
  String get reportProblemDescriptionHint => 'ನಿಮ್ಮ ಸಮಸ್ಯೆಯನ್ನು ಇಲ್ಲಿ ಬರೆಯಿರಿ';

  @override
  String get reportProblemSupportingText => 'ಸಹಾಯಕ ಪಠ್ಯ';

  @override
  String get reportProblemUploadProofLabel => 'ಪ್ರೂಫ್ ಅಪ್‌ಲೋಡ್ ಮಾಡಿ';

  @override
  String get reportProblemUploadButtonTitle =>
      'ಇಮೇಜ್‌ಗಳು ಅಥವಾ ವಿಡಿಯೋಗಳನ್ನು ಸೇರಿಸಿ';

  @override
  String get reportProblemUploadButtonSubtitle =>
      'ಗರಿಷ್ಠ 3 ಫೈಲುಗಳು (ಪ್ರತಿ 100MB ವರೆಗೆ)';

  @override
  String get reportProblemSubmitButton => 'ಸಬ್ಮಿಟ್';

  @override
  String get customerReviews => 'ಗ್ರಾಹಕ ವಿಮರ್ಶೆಗಳು';

  @override
  String get gigDetailsAccept => 'ಸ್ವೀಕರಿಸಿ';

  @override
  String get gigQuoteUnavailable => 'ಬಿಡ್ (ಲಭ್ಯವಿಲ್ಲ)';

  @override
  String get gigViewQuote => 'ಬಿಡ್ ನೋಡಿ';

  @override
  String get gigQuoteAction => 'ಬಿಡ್';

  @override
  String get selectedDate => 'ಆಯ್ಕೆಮಾಡಿದ ದಿನಾಂಕ';

  @override
  String get myQuotesTitle => 'ನನ್ನ ಬಿಡ್‌ಗಳು';

  @override
  String get quotesFilterAll => 'ಎಲ್ಲಾ';

  @override
  String get quotesFilterHired => 'ನೇಮಕಗೊಂಡಿದೆ';

  @override
  String get quotesFilterPending => 'ಬಾಕಿ ಇದೆ';

  @override
  String get quotesFilterRejected => 'ತಿರಸ್ಕರಿಸಲಾಗಿದೆ';

  @override
  String get quotesNoQuotes => 'ಇನ್ನೂ ಯಾವುದೇ ಬಿಡ್‌ಗಳಿಲ್ಲ.';

  @override
  String get quotesCancelConfirmTitle => 'ಈ ಬಿಡ್ ಅನ್ನು ರದ್ದುಗೊಳಿಸುವುದೇ?';

  @override
  String get quotesCancelConfirmMessage =>
      'ನೀವು ಖಂಡಿತವಾಗಿಯೂ ಈ ಬಿಡ್ ಅನ್ನು ರದ್ದುಗೊಳಿಸಲು ಬಯಸುವಿರಾ? ಈ ಕ್ರಮವನ್ನು ಬದಲಾಯಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String get quotesKeepQuote => 'ಬಿಡ್ ಇಟ್ಟುಕೊಳ್ಳಿ';

  @override
  String get quotesConfirmCancel => 'ರದ್ದತಿಯನ್ನು ಖಚಿತಪಡಿಸಿ';

  @override
  String get quotesCancelSuccess => 'ಬಿಡ್ ಯಶಸ್ವಿಯಾಗಿ ರದ್ದುಗೊಂಡಿದೆ';

  @override
  String get quotesCancelError => 'ಬಿಡ್ ರದ್ದುಗೊಳಿಸಲು ವಿಫಲವಾಗಿದೆ';

  @override
  String get quotesViewDetails => 'ವಿವರಗಳನ್ನು ನೋಡಿ';

  @override
  String get quotesCancelling => 'ರದ್ದುಗೊಳಿಸಲಾಗುತ್ತಿದೆ...';

  @override
  String get quotesCancelQuote => 'ಬಿಡ್ ರದ್ದುಗೊಳಿಸಿ';

  @override
  String get quotesStatusPending => 'ಬಾಕಿ ಇದೆ';

  @override
  String get quotesStatusAccepted => 'ಅಂಗೀಕರಿಸಲಾಗಿದೆ';

  @override
  String get quotesStatusRejected => 'ತಿರಸ್ಕರಿಸಲಾಗಿದೆ';

  @override
  String get quotesStatusWithdrawn => 'ಹಿಂಪಡೆಯಲಾಗಿದೆ';

  @override
  String get quotesStatusHired => 'ನೇಮಕಗೊಂಡಿದೆ';

  @override
  String get quotesStatusUnknown => 'ಅಜ್ಞಾತ';

  @override
  String get quoteDetailsYourAmount => 'ನಿಮ್ಮ ಬಿಡ್ ಮೊತ್ತ';

  @override
  String get quoteDetailsGigDescription => 'ಕೆಲಸದ ವಿವರಣೆ';

  @override
  String quoteDetailsSubmittedAt(String time) {
    return '$time ಹಿಂದೆ ಸಲ್ಲಿಸಲಾಗಿದೆ';
  }

  @override
  String get quoteDetailsEmployer => 'ಉದ್ಯೋಗದಾತ';

  @override
  String get quoteDetailsRejectedMessage =>
      'ಈ ಬಿಡ್ ಆಯ್ಕೆಯಾಗಿಲ್ಲ. ಇತರ ಕೆಲಸಗಳನ್ನು ಅನ್ವೇಷಿಸಿ ಮತ್ತು ಅರ್ಜಿ ಸಲ್ಲಿಸುವುದನ್ನು ಮುಂದುವರಿಸಿ.';

  @override
  String get quoteDetailsChatWithClient => 'ಕ್ಲೈಂಟ್‌ನೊಂದಿಗೆ ಚಾಟ್ ಮಾಡಿ';

  @override
  String get gigDetailTitle => 'ಕೆಲಸ';

  @override
  String get quotesSectionTitle => 'ಬಿಡ್‌ಗಳು';

  @override
  String get couldNotLoadQuotes => 'ಬಿಡ್‌ಗಳನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ';

  @override
  String get quoteAcceptedMessage => 'ಬಿಡ್ ಸ್ವೀಕರಿಸಲಾಗಿದೆ';

  @override
  String get quoteRejectedMessage => 'ಬಿಡ್ ತಿರಸ್ಕರಿಸಲಾಗಿದೆ';

  @override
  String get failedToAcceptQuote => 'ಬಿಡ್ ಸ್ವೀಕರಿಸಲು ವಿಫಲವಾಗಿದೆ';

  @override
  String get failedToRejectQuote => 'ಬಿಡ್ ತಿರಸ್ಕರಿಸಲು ವಿಫಲವಾಗಿದೆ';

  @override
  String get hiredSuccessMessage =>
      'ನೇಮಕಗೊಂಡಿದ್ದಾರೆ! ನೀವು ಸಂಭಾಷಣೆಯಲ್ಲಿ ಚಾಟ್ ಮಾಡಬಹುದು.';

  @override
  String get failedToHire => 'ನೇಮಿಸಿಕೊಳ್ಳಲು ವಿಫಲವಾಗಿದೆ';

  @override
  String get quoterLabel => 'ಬಿಡರ್';

  @override
  String get chatAction => 'ಚಾಟ್';

  @override
  String get gigNotFound => 'ಕೆಲಸ ಕಂಡುಬಂದಿಲ್ಲ';

  @override
  String gigQuoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಬಿಡ್‌ಗಳು',
      one: '1 ಬಿಡ್',
    );
    return '$_temp0';
  }

  @override
  String get gigPostedByYou =>
      'ನೀವು ಈ ಕೆಲಸವನ್ನು ಪೋಸ್ಟ್ ಮಾಡಿದ್ದೀರಿ. ಕೆಲಸದ ವಿವರಗಳಿಂದ ಬಿಡ್‌ಗಳನ್ನು ನೋಡಿ.';

  @override
  String get gigQuotedingClosed => 'ಈ ಕೆಲಸಕ್ಕೆ ಬಿಡ್ಡಿಂಗ್ ಮುಚ್ಚಲಾಗಿದೆ.';

  @override
  String quotesLeftToday(int count) {
    return 'ಇಂದು ಬಾಕಿ ಇರುವ ಬಿಡ್‌ಗಳು: $count';
  }

  @override
  String get noQuotesLeftToday =>
      'ನಿಮಗೆ ಇಂದು ಯಾವುದೇ ಬಿಡ್‌ಗಳು ಬಾಕಿ ಇಲ್ಲ. ನಾಳೆ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get quoteAmountLabel => 'ಮೊತ್ತ (INR)';

  @override
  String get quotePitchLabel => 'ಪಿಚ್ (ಐಚ್ಛಿಕ)';

  @override
  String get submitQuoteAction => 'ಬಿಡ್ ಸಲ್ಲಿಸಿ';

  @override
  String get enterValidAmount => 'ಮಾನ್ಯವಾದ ಮೊತ್ತವನ್ನು ನಮೂದಿಸಿ';

  @override
  String get pitchTooLong => 'ಪಿಚ್ ತುಂಬಾ ಉದ್ದವಾಗಿದೆ';

  @override
  String get quoteQueuedOffline => 'ಆನ್‌ಲೈನ್ ಬಂದಾಗ ಬಿಡ್ ಸಲ್ಲಿಸಲಾಗುತ್ತದೆ';

  @override
  String get quotePlacedSuccess => 'ಬಿಡ್ ಯಶಸ್ವಿಯಾಗಿ ಸಲ್ಲಿಸಲಾಗಿದೆ';

  @override
  String get quoteSourceUnavailable =>
      'ಮೂಲ ವೀಡಿಯೊ ಲಭ್ಯವಿಲ್ಲ. ಈ ಕೆಲಸ ಇನ್ನು ಮುಂದೆ ಬಿಡ್‌ಗಳನ್ನು ಸ್ವೀಕರಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String get quotePlaceError => 'ಬಿಡ್ ಸಲ್ಲಿಸಲು ವಿಫಲವಾಗಿದೆ';

  @override
  String get quotesQuotaUnavailable => 'ಕೋಟಾ ಲಭ್ಯವಿಲ್ಲ';

  @override
  String get quotesTimeJustNow => 'ಈಗಷ್ಟೇ';

  @override
  String quotesTimeMinsAgo(int minutes) {
    return '$minutes ನಿಮಿಷಗಳ ಹಿಂದೆ';
  }

  @override
  String quotesTimeHrsAgo(int hours) {
    return '$hours ಗಂಟೆಗಳ ಹಿಂದೆ';
  }

  @override
  String quotesTimeDaysAgo(int days) {
    return '$days ದಿನಗಳ ಹಿಂದೆ';
  }

  @override
  String quotesLeft(int left, int total) {
    return '$left/$total ಬಾಕಿ ಇದೆ';
  }

  @override
  String get gigLabel => 'ಕೆಲಸ';

  @override
  String quoteCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಬಿಡ್‌ಗಳು',
      one: '1 ಬಿಡ್',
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
  String get moreLabel => 'ಹೆಚ್ಚು';

  @override
  String get lessLabel => 'ಕಡಿಮೆ';

  @override
  String get editPostLabel => 'ಪೋಸ್ಟ್ ಅನ್ನು ಸಂಪಾದಿಸಿ';

  @override
  String get deletePostLabel => 'ಅಳಿಸಿ';

  @override
  String get deleteVideoTitle => 'ವೀಡಿಯೊ ಅಳಿಸಿ';

  @override
  String get deleteVideoConfirmation =>
      'ನೀವು ಖಚಿತವಾಗಿ ಈ ವೀಡಿಯೊವನ್ನು ಅಳಿಸಲು ಬಯಸುವಿರಾ? ಈ ಕ್ರಮವನ್ನು ಬದಲಾಯಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String get notInterestedInPost => 'ಈ ಪೋಸ್ಟ್‌ನಲ್ಲಿ ಆಸಕ್ತಿ ಇಲ್ಲ';

  @override
  String get reportLabel => 'ವರದಿ';

  @override
  String get interestedInPost => 'ಈ ಪೋಸ್ಟ್‌ನಲ್ಲಿ ಆಸಕ್ತಿ ಇದೆ';

  @override
  String get notInterestedInVideo => 'ನನಗೆ ಈ ವೀಡಿಯೊದಲ್ಲಿ ಆಸಕ್ತಿ ಇಲ್ಲ';

  @override
  String notInterestedInCreator(String username) {
    return 'ನನಗೆ @$username ಅವರಲ್ಲಿ ಆಸಕ್ತಿ ಇಲ್ಲ';
  }

  @override
  String get alreadySeenVideo => 'ನಾನು ಈಗಾಗಲೇ ಈ ವీಡಿಯೊವನ್ನು ನೋಡಿದ್ದೇನೆ';

  @override
  String get otherLabel => 'ಇತರೆ';

  @override
  String get notInterestedTitle => 'ಆಸಕ್ತಿ ಇಲ್ಲ';

  @override
  String get reportReasonHateSpeech => 'ದ್ವೇಷపూరిత ಮಾತು';

  @override
  String get reportReasonViolence => 'ಹಿಂಸೆ';

  @override
  String get reportReasonNudity => 'ನಗ್ನತೆ';

  @override
  String get reportReasonMisinformation => 'ತಪ್ಪು ಮಾಹಿತಿ';

  @override
  String get reportReasonCopyright => 'ಕಾಪಿರೈಟ್';

  @override
  String get reportReasonSelfHarm => 'ಸ್ವಯಂ ಹಾನಿ';

  @override
  String get reportVideoReasonFake => 'ನಕಲಿ ಅಥವಾ ದಾರಿತಪ್ಪಿಸುವ';

  @override
  String get reportVideoReasonScam => 'ವಂಚನೆ ಅಥವಾ ಸ್ಕ್ಯಾಮ್';

  @override
  String get reportVideoReasonInappropriate => 'ಅನುಚಿತ ಅಥವಾ ಆಕ್ಷೇಪಾರ್ಹ ವಿಷಯ';

  @override
  String get reportVideoReasonDangerous => 'ಅಪಾಯಕಾರಿ ಅಥವಾ ಕಾನೂನುಬಾಹಿರ ಚಟುವಟಿಕೆ';

  @override
  String get reportVideoReasonHarassment => 'ಕಿರುಕುಳ ಅಥವಾ ನಿಂದನೀಯ ಭಾಷೆ';

  @override
  String get reportVideoReasonNudity => 'ನಗ್ನತೆ ಅಥವಾ ಲೈಂಗಿಕ ಚಟುವಟಿಕೆ';

  @override
  String get reportVideoReasonPrivacy => 'ಗೌಪ್ಯತೆಯ ಉಲ್ಲಂಘನೆ';

  @override
  String get originalSoundLabel => 'ಮೂಲ ಧ್ವನಿ';

  @override
  String get creatorLabel => 'ಸೃಷ್ಟಿಕರ್ತ';

  @override
  String get userLabel => 'ಬಳಕೆದಾರ';

  @override
  String get searchHint => 'ಹುಡುಕಿ';

  @override
  String get copyLinkLabel => 'ಲಿಂಕ್ ಕಾಪಿ ಮಾಡಿ';

  @override
  String get whatsappLabel => 'ವಾಟ್ಸಾಪ್';

  @override
  String get smsLabel => 'ಎಸ್‌ಎಂಎಸ್';

  @override
  String get facebookLabel => 'ಫೇಸ್‌ಬುಕ್';

  @override
  String get threadsLabel => 'ಥ್ರೆಡ್ಸ್';

  @override
  String get moreShareLabel => 'ಇನ್ನಷ್ಟು';

  @override
  String get linkCopiedMessage => 'ಲಿಂಕ್ ಕ್ಲಿಪ್‌ಬೋರ್ಡ್‌ಗೆ ಕಾಪಿ ಮಾಡಲಾಗಿದೆ';

  @override
  String get commentsTitle => 'ಕಾಮೆಂಟ್‌ಗಳು';

  @override
  String get noCommentsMessage => 'ಇನ್ನೂ ಯಾವುದೇ ಕಾಮೆಂಟ್‌ಗಳಿಲ್ಲ.';

  @override
  String get writeCommentHint => 'ನೀವು ಇದರ ಬಗ್ಗೆ ಏನೆಂದು ಯೋಚಿಸುತ್ತೀರಿ?';

  @override
  String get replyAction => 'ಪ್ರತಿಕ್ರಿಯಿಸಿ';

  @override
  String viewReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಪ್ರತಿಕ್ರಿಯೆಗಳನ್ನು ನೋಡಿ',
      one: '1 ಪ್ರತಿಕ್ರಿಯೆ ನೋಡಿ',
    );
    return '$_temp0';
  }

  @override
  String get hideReplies => 'ಪ್ರತಿಕ್ರಿಯೆಗಳನ್ನು ಮರೆಮಾಡಿ';

  @override
  String get editCommentAction => 'ಕಾಮೆಂಟ್ ತಿದ್ದುಪಡಿ ಮಾಡಿ';

  @override
  String get deleteCommentAction => 'ಕಾಮೆಂಟ್ ಅಳಿಸಿ';

  @override
  String get deleteCommentTitle => 'ಕಾಮೆಂಟ್ ಅಳಿಸಬೇಕೆ?';

  @override
  String get deleteCommentConfirmation => 'ಈ ಕಾಮೆಂಟ್ ಅನ್ನು ತೆಗೆದುಹಾಕಲಾಗುತ್ತದೆ.';

  @override
  String get reportCommentTitle => 'ಕಾಮೆಂಟ್ ವರದಿ ಮಾಡಿ';

  @override
  String get commentReportedMessage =>
      'ಕಾಮೆಂಟ್ ವರದಿ ಮಾಡಲಾಗಿದೆ. ಸಮುದಾಯವನ್ನು ಸುರಕ್ಷಿತವಾಗಿರಿಸಲು ಸಹಾಯ ಮಾಡಿದ್ದಕ್ಕಾಗಿ ಧನ್ಯವಾದಗಳು.';

  @override
  String get alreadyReportedComment =>
      'ನೀವು ಈಗಾಗಲೇ ಈ ಕಾಮೆಂಟ್ ಅನ್ನು ವರದಿ ಮಾಡಿದ್ದೀರಿ.';

  @override
  String commentTooLongError(int max) {
    return 'ಕಾಮೆಂಟ್ $max ಅಕ್ಷರಗಳಿಗಿಂತ ಕಡಿಮೆ ಇರಬೇಕು';
  }

  @override
  String replyingToLabel(String username) {
    return '@$username ಅವರಿಗೆ ಪ್ರತಿಕ್ರಿಯಿಸುತ್ತಿದ್ದೀರಿ';
  }

  @override
  String get editingCommentLabel => 'ಕಾಮೆಂಟ್ ತಿದ್ದುಪಡಿ ಮಾಡುತ್ತಿದ್ದೀರಿ';

  @override
  String get alertsFilterAll => 'ಎಲ್ಲಾ';

  @override
  String get alertsFilterQuotes => 'ಕೋಟ್';

  @override
  String get alertsFilterLikes => 'ಇಷ್ಟಗಳು';

  @override
  String get alertsFilterComments => 'ಕಾಮೆಂಟ್‌ಗಳು';

  @override
  String get alertsFilterFollowers => 'ಅನುಯಾಯಿಗಳು';

  @override
  String get alertTitleNewLike => 'ಹೊಸ ಇಷ್ಟ';

  @override
  String get alertTitleNewComment => 'ಹೊಸ ಕಾಮೆಂಟ್';

  @override
  String get alertTitleMention => 'ಪ್ರಸ್ತಾಪ';

  @override
  String get alertTitleReply => 'ಪ್ರತ್ಯುತ್ತರ';

  @override
  String get alertTitleNewFollower => 'ಹೊಸ ಅನುಯಾಯಿ';

  @override
  String get alertTitleNewMessage => 'ಹೊಸ ಸಂದೇಶ';

  @override
  String get alertTitleVideoReady => 'ವೀಡಿಯೊ ಸಿದ್ಧವಾಗಿದೆ';

  @override
  String get alertTitleMilestone => 'ಮೈಲಿಗಲ್ಲು';

  @override
  String get alertTitleAlert => 'ಎಚ್ಚರಿಕೆ';

  @override
  String get alertTitleQuoteAlert => 'ಕೋಟ್ ಎಚ್ಚರಿಕೆ';

  @override
  String get alertSubtitleNewFollowerNoActor =>
      'ನೀವು ಹೊಸ ಅನುಯಾಯಿಯನ್ನು ಹೊಂದಿದ್ದೀರಿ.';

  @override
  String alertSubtitleNewFollowerActor(String actor) {
    return '$actor ನಿಮ್ಮನ್ನು ಹಿಂಬಾಲಿಸಲು ಪ್ರಾರಂಭಿಸಿದ್ದಾರೆ.';
  }

  @override
  String get alertSubtitleDefaultNoActor => 'ನೀವು ಹೊಸ ಅಪ್‌ಡೇಟ್ ಹೊಂದಿದ್ದೀರಿ.';

  @override
  String alertSubtitleDefaultActor(String actor) {
    return '$actor ಅಪ್‌ಡೇಟ್ ಕಳುಹಿಸಿದ್ದಾರೆ.';
  }

  @override
  String get alertQuoteBestMatch => 'ಉತ್ತಮ ಹೊಂದಾಣಿಕೆ';

  @override
  String get alertQuoteHighlyRated => 'ಉನ್ನತ ರೇಟಿಂಗ್';

  @override
  String alertQuoteSubtitle(String actor) {
    return '$actor ಕೋಟ್ ಕಳುಹಿಸಿದ್ದಾರೆ.';
  }

  @override
  String get alertQuoteSubtitleFallback => 'ಯಾರೋ ಒಂದು ಕೋಟ್ ಕಳುಹಿಸಿದ್ದಾರೆ.';

  @override
  String get alertQuoteOutcomeAccepted => 'ನಿಮ್ಮ ಕೋಟ್ ಅಂಗೀಕರಿಸಲಾಗಿದೆ.';

  @override
  String get alertQuoteOutcomeRejected => 'ನಿಮ್ಮ ಕೋಟ್ ಆಯ್ಕೆಯಾಗಲಿಲ್ಲ.';

  @override
  String get alertQuoteQuotaRefunded => 'ನಿಮ್ಮ ಕೋಟಾವನ್ನು ಮರುಪಾವತಿಸಲಾಗಿದೆ.';

  @override
  String get alertSectionToday => 'ಇಂದು';

  @override
  String get alertSectionYesterday => 'ನಿನ್ನೆ';

  @override
  String get alertSectionLast7Days => 'ಕಳೆದ 7 ದಿನಗಳು';

  @override
  String get alertSectionOlder => 'ಹಳೆಯವು';

  @override
  String get alertActorAnd => 'ಮತ್ತು';

  @override
  String alertActorOthers(int count) {
    return 'ಇನ್ನೂ $count ಜನ';
  }

  @override
  String get alertTailLikedYourVideo => 'ನಿಮ್ಮ ವಿಡಿಯೋವನ್ನು ಇಷ್ಟಪಟ್ಟಿದ್ದಾರೆ';

  @override
  String get alertTailStartedFollowingYou =>
      'ನಿಮ್ಮನ್ನು ಅನುಸರಿಸಲು ಪ್ರಾರಂಭಿಸಿದ್ದಾರೆ';

  @override
  String get alertTailCommented => 'ಕಾಮೆಂಟ್ ಮಾಡಿದ್ದಾರೆ:';

  @override
  String get alertTailCommentedOnYourVideo =>
      'ನಿಮ್ಮ ವಿಡಿಯೋಗೆ ಕಾಮೆಂಟ್ ಮಾಡಿದ್ದಾರೆ';

  @override
  String get alertTailMentionedYou => 'ನಿಮ್ಮನ್ನು ಉಲ್ಲೇಖಿಸಿದ್ದಾರೆ:';

  @override
  String get alertTailMentionedYouInComments =>
      'ಕಾಮೆಂಟ್‌ಗಳಲ್ಲಿ ನಿಮ್ಮನ್ನು ಉಲ್ಲೇಖಿಸಿದ್ದಾರೆ';

  @override
  String get alertTailRepliedToYourComment =>
      'ನಿಮ್ಮ ಕಾಮೆಂಟ್‌ಗೆ ಉತ್ತರಿಸಿದ್ದಾರೆ.';

  @override
  String get alertTailRepliedToYourCommentGrouped =>
      'ನಿಮ್ಮ ಕಾಮೆಂಟ್‌ಗೆ ಉತ್ತರಿಸಿದ್ದಾರೆ';

  @override
  String get alertTailSentAQuote => 'ಕೋಟ್ ಕಳುಹಿಸಿದ್ದಾರೆ.';

  @override
  String get alertTailSharedYourVideo => 'ನಿಮ್ಮ ವಿಡಿಯೋವನ್ನು ಹಂಚಿಕೊಂಡಿದ್ದಾರೆ';

  @override
  String get alertQuoteAccepted => 'ಅಂಗೀಕರಿಸಲಾಗಿದೆ';

  @override
  String get alertQuoteDenied => 'ನಿರಾಕರಿಸಲಾಗಿದೆ';

  @override
  String get alertQuoteCompleted => 'ಪೂರ್ಣಗೊಂಡಿದೆ';

  @override
  String get alertActionAccept => 'ಅಂಗೀಕರಿಸಿ';

  @override
  String get alertActionDeny => 'ನಿರಾಕರಿಸಿ';

  @override
  String get alertActionChat => 'ಚಾಟ್';

  @override
  String get alertActionOpen => 'ತೆರೆಯಿರಿ';

  @override
  String get alertActionView => 'ವೀಕ್ಷಿಸಿ';

  @override
  String get alertActionProfile => 'ಪ್ರೊಫೈಲ್';

  @override
  String get alertActionDefault => 'ಕ್ರಿಯೆ';

  @override
  String get alertActionMessage => 'ಸಂದೇಶ';

  @override
  String get alertActionFollowBack => 'ಮರಳಿ ಅನುಸರಿಸಿ';

  @override
  String get viewQuoteTitle => 'ಕೋಟ್ ನೋಡಿ';

  @override
  String get viewQuoteSeeOriginal => 'ಮೂಲವನ್ನು ನೋಡಿ';

  @override
  String get viewQuoteQuotedPrice => 'ಉಲ್ಲೇಖಿತ ಬೆಲೆ';

  @override
  String get viewQuoteWithdrawn => 'ಹಿಂತೆಗೆದುಕೊಳ್ಳಲಾಗಿದೆ';

  @override
  String get chatUnknownUser => 'ಅಜ್ಞಾತ';

  @override
  String get chatPeerUnknown => 'ಚಾಟ್';

  @override
  String get chatPeerLoadFailed => 'ಪ್ರೊಫೈಲ್ ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ';

  @override
  String get chatPeerOnline => 'ಆನ್‌ಲೈನ್';

  @override
  String chatPeerLastSeen(String time) {
    return 'ಕೊನೆಯ ಬಾರಿ ಕಂಡಿದ್ದು $time';
  }

  @override
  String get searchGigsPeopleOrServices =>
      'ಉದ್ಯೋಗಗಳು, ಜನರು ಅಥವಾ ಸೇವೆಗಳನ್ನು ಹುಡುಕಿ...';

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
      'Turn on notifications to stay on top of messages, quotes, and activity that matters to you.';

  @override
  String get permissionNotificationPrimerFooter =>
      'PRIVACY FIRST: YOU CAN CHANGE THIS ANYTIME IN SETTINGS.';

  @override
  String get permissionMicrophonePrimerMessage =>
      'Allow microphone access when you want to record voiceovers or capture video with sound.';

  @override
  String get permissionMicrophonePrimerFooter =>
      'PRIVACY FIRST: AUDIO IS ONLY CAPTURED WHEN YOU CHOOSE TO RECORD.';

  @override
  String get permissionPhotosPrimerMessage =>
      'Allow photo access to browse images and videos from your library when you want to share or update content.';

  @override
  String get permissionCameraPrimerMessage =>
      'Allow camera access to capture photos and videos in Vihi whenever you choose to create new content.';

  @override
  String get permissionLocationTitle => 'Location Access';

  @override
  String get permissionLocationPrimerMessage =>
      'Allow location access to tag posts, improve nearby matches, and power location-based features when you use them.';

  @override
  String get permissionMicrophoneBlockedTitle => 'Microphone Disabled';

  @override
  String get permissionMicrophoneBlockedMessage =>
      'Microphone access is disabled. Please enable it in Settings to record audio.';

  @override
  String get permissionMicrophoneRequired =>
      'Microphone access is required to record audio.';

  @override
  String get mediaPickerPermissionMessage =>
      'Allow photo access to browse images and videos from your library.';

  @override
  String get mediaPickerPermissionBlockedMessage =>
      'Photo access is turned off. Open Settings to continue browsing your library.';

  @override
  String get mediaPickerNoAlbumsFound => 'No albums found.';

  @override
  String get cameraScreenPermissionMessage =>
      'Allow camera access to capture photos and videos in Vihi.';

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
  String get alertGenericLikedYourVideo => 'ನಿಮ್ಮ ವಿಡಿಯೋವನ್ನು ಇಷ್ಟಪಡಲಾಗಿದೆ';

  @override
  String get alertGenericStartedFollowingYou => 'ನಿಮಗೆ ಹೊಸ ಅನುಯಾಯಿ ಇದ್ದಾರೆ';

  @override
  String get alertGenericCommented => 'ಹೊಸ ಕಾಮೆಂಟ್:';

  @override
  String get alertGenericCommentedOnYourVideo =>
      'ನಿಮ್ಮ ವಿಡಿಯೋಗೆ ಹೊಸ ಕಾಮೆಂಟ್ ಬಂದಿದೆ';

  @override
  String get alertGenericMentionedYou => 'ನಿಮ್ಮನ್ನು ಉಲ್ಲೇಖಿಸಲಾಗಿದೆ:';

  @override
  String get alertGenericMentionedYouInComments =>
      'ಕಾಮೆಂಟ್‌ಗಳಲ್ಲಿ ನಿಮ್ಮನ್ನು ಉಲ್ಲೇಖಿಸಲಾಗಿದೆ';

  @override
  String get alertGenericRepliedToYourComment =>
      'ನಿಮ್ಮ ಕಾಮೆಂಟ್‌ಗೆ ಹೊಸ ಉತ್ತರ ಬಂದಿದೆ.';

  @override
  String get alertGenericRepliedToYourCommentGrouped =>
      'ನಿಮ್ಮ ಕಾಮೆಂಟ್‌ಗೆ ಹೊಸ ಉತ್ತರ ಬಂದಿದೆ';

  @override
  String get alertGenericSentAQuote => 'ಯಾರೋ ಒಂದು ಕೋಟ್ ಕಳುಹಿಸಿದ್ದಾರೆ.';

  @override
  String get alertGenericSharedYourVideo => 'ನಿಮ್ಮ ವಿಡಿಯೋವನ್ನು ಹಂಚಿಕೊಳ್ಳಲಾಗಿದೆ';

  @override
  String chatBlockTitle(String username) {
    return '$username ಅವರನ್ನು ಬ್ಲಾಕ್ ಮಾಡಬೇಕೆ?';
  }

  @override
  String get chatBlockDescription =>
      'ಅವರು ಇನ್ನು ಮುಂದೆ ನಿಮಗೆ ಸಂದೇಶ ಕಳುಹಿಸಲು, ಕರೆ ಮಾಡಲು ಅಥವಾ ಚಾಟ್‌ನಲ್ಲಿ ನಿಮ್ಮ ಪ್ರೊಫೈಲ್ ಹುಡುಕಲು ಸಾಧ್ಯವಾಗುವುದಿಲ್ಲ.';

  @override
  String get chatAlsoReportLabel => 'ಒಟ್ಟಿಗೆ ವರದಿ ಮಾಡಿ';

  @override
  String get chatAlsoReportMessage =>
      'ನಮ್ಮ ತಂಡ ಈ ಖಾತೆಯನ್ನು ಪರಿಶೀಲಿಸಲು ವರದಿ ಕಳುಹಿಸಿ.';

  @override
  String chatAlsoBlockLabel(String username) {
    return '$username ಅವರನ್ನು ಕೂಡ ಬ್ಲಾಕ್ ಮಾಡಿ';
  }

  @override
  String get chatAlsoBlockMessage =>
      'ಅವರು ಇನ್ನು ಮುಂದೆ ViHi ನಲ್ಲಿ ನಿಮ್ಮನ್ನು ಸಂಪರ್ಕಿಸಲು ಸಾಧ್ಯವಾಗುವುದಿಲ್ಲ.';

  @override
  String get chatReportAndBlock => 'ವರದಿ ಮಾಡಿ ಮತ್ತು ಬ್ಲಾಕ್ ಮಾಡಿ';

  @override
  String get chatBlockRestrictedByWorkflow =>
      'ನಿಮ್ಮ ನಡುವೆ ಸಕ್ರಿಯವಾಗಿ ಹೈರ್ ಮಾಡಲಾದ ಗಿಗ್ ಇರುವವರೆಗೆ ನೀವು ಈ ಬಳಕೆದಾರರನ್ನು ಬ್ಲಾಕ್ ಮಾಡಲು ಸಾಧ್ಯವಿಲ್ಲ.';
}
