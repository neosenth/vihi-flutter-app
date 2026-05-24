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
      'ViHi uses your birthday to confirm you meet the 18+ requirement and personalize your experience.';

  @override
  String get minimumAgeRequirement => 'You must be at least 18 to use ViHi.';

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
  String get gigRadius => 'ಗಿಗ್ ವ್ಯಾಪ್ತಿ';

  @override
  String get showOnlyNearbyGigs => 'ಹತ್ತಿರದ ಗಿಗ್‌ಗಳನ್ನು ಮಾತ್ರ ತೋರಿಸಿ';

  @override
  String get gigRadiusPreferenceSubtitle =>
      'ವೇಗವಾದ ಪ್ರಯಾಣಕ್ಕಾಗಿ ನಿಮ್ಮ ಕೆಲಸ ಹುಡುಕಾಟವನ್ನು ಹತ್ತಿರದ ಪ್ರದೇಶಕ್ಕೆ ಮಿತಿ ಮಾಡುತ್ತದೆ.';

  @override
  String gigRadiusValue(int value) {
    return '$value ಕಿಮೀ';
  }

  @override
  String get turnOnCaptions => 'ಕ್ಯಾಪ್ಷನ್‌ಗಳನ್ನು ಆನ್ ಮಾಡಿ';

  @override
  String get showCaptionsWhileWatchingVideos =>
      'ವೀಡಿಯೊಗಳನ್ನು ನೋಡುವಾಗ ಕ್ಯಾಪ್ಷನ್‌ಗಳನ್ನು ತೋರಿಸಿ';

  @override
  String get captionSize => 'ಕ್ಯಾಪ್ಷನ್ ಗಾತ್ರ';

  @override
  String get captionSizeSmall => 'ಚಿಕ್ಕದು';

  @override
  String get captionSizeDefault => 'ಡೀಫಾಲ್ಟ್';

  @override
  String get captionSizeMedium => 'ಮಧ್ಯಮ';

  @override
  String get captionSizeLarge => 'ದೊಡ್ಡದು';

  @override
  String get captionSizeExtraLarge => 'ತುಂಬಾ ದೊಡ್ಡದು';

  @override
  String get captionPreview => 'ಕ್ಯಾಪ್ಷನ್ ಪೂರ್ವವೀಕ್ಷಣೆ';

  @override
  String get captionsPreparingTitle => 'ಕ್ಯಾಪ್ಷನ್‌ಗಳು ಸಿದ್ಧವಾಗುತ್ತಿವೆ';

  @override
  String get captionsPreparingMessage =>
      'ಕ್ಯಾಪ್ಷನ್‌ಗಳು ಸಿದ್ಧವಾದ ತಕ್ಷಣ ಆಯ್ಕೆಗಳು ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತವೆ.';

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
  String get profileGigs => 'ಕೆಲಸಗಳು';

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
      'ViHi uses your camera so you can take a profile photo when you choose. This helps others recognize you.';

  @override
  String get photoLibraryAccessMessage =>
      'ViHi uses your photo library so you can choose a profile photo when you choose. This helps others recognize you.';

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
  String get deny => 'ನಿರಾಕರಿಸಿ';

  @override
  String get ok => 'ಸರಿ';

  @override
  String get inbox => 'ಇನ್‌ಬಾಕ್ಸ್';

  @override
  String get searchInbox => 'ಇನ್‌ಬಾಕ್ಸ್‌ನಲ್ಲಿ ಹುಡುಕಿ...';

  @override
  String get inboxFilterAll => 'ಎಲ್ಲಾ';

  @override
  String get inboxFilterUnread => 'ಓದದವು';

  @override
  String get inboxFilterGigs => 'ಗಿಗ್ಸ್';

  @override
  String get inboxWorkflowQuoteAccepted => 'ಕೋಟ್ ಸ್ವೀಕರಿಸಲಾಗಿದೆ';

  @override
  String get inboxWorkflowHired => 'ಹೈರ್ ಮಾಡಲಾಗಿದೆ';

  @override
  String get inboxWorkflowStartRequested => 'ಪ್ರಾರಂಭಿಸಲು ವಿನಂತಿಸಲಾಗಿದೆ';

  @override
  String get inboxWorkflowInProgress => 'ಪ್ರಗತಿಯಲ್ಲಿದೆ';

  @override
  String get inboxWorkflowCompletionRequested => 'ಪೂರ್ಣಗೊಳಿಸಲು ವಿನಂತಿಸಲಾಗಿದೆ';

  @override
  String get inboxWorkflowReviewPending => 'ವಿಮರ್ಶೆ ಬಾಕಿಯಿದೆ';

  @override
  String get inboxWorkflowCancellationPending => 'ರದ್ದುಪಡಿಸುವಿಕೆ ಬಾಕಿಯಿದೆ';

  @override
  String get inboxWorkflowGigUpdate => 'ಗಿಗ್ ಅಪ್ಡೇಟ್';

  @override
  String inboxWorkflowActiveGigs(int count) {
    return '$count ಸಕ್ರಿಯ ಗಿಗ್ಸ್';
  }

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
      'ನಿಮ್ಮ ವರದಿ ಅನಾಮಧೇಯವಾಗಿದೆ ಮತ್ತು ViHi ಅನ್ನು ಸುರಕ್ಷಿತವಾಗಿರಿಸಲು ಸಹಾಯ ಮಾಡುತ್ತದೆ.';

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
      'ViHi ಅನ್ನು ಸುರಕ್ಷಿತವಾಗಿ ಇರಿಸಲು ಸಹಾಯ ಮಾಡಿದ್ದಕ್ಕೆ ಧನ್ಯವಾದಗಳು. ನಮ್ಮ ತಂಡ ಈ ವರದಿಯನ್ನು ಪರಿಶೀಲಿಸಿ ಅಗತ್ಯವಿದ್ದರೆ ಸೂಕ್ತ ಕ್ರಮ ತೆಗೆದುಕೊಳ್ಳುತ್ತದೆ.';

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
      'ಈ ಕ್ರಿಯೆಯನ್ನು ಇದೀಗ ಪೂರ್ಣಗೊಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get chatSafetyStatusError =>
      'ಈ ಸಂಭಾಷಣೆಯ ಬ್ಲಾಕ್ ಸ್ಥಿತಿಯನ್ನು ಪರಿಶೀಲಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get chatDeleteChat => 'ಚಾಟ್ ಅಳಿಸಿ';

  @override
  String get chatDeleteChatTitle => 'ಈ ಚಾಟ್ ಅಳಿಸಬೇಕೇ?';

  @override
  String get chatDeleteChatMessage =>
      'ಈ ಸಂಭಾಷಣೆಯನ್ನು ನಿಮ್ಮ ಇನ್‌ಬಾಕ್ಸ್‌ನಿಂದ ತೆಗೆದುಹಾಕಲಾಗುತ್ತದೆ.';

  @override
  String get chatDeleteChatSuccess => 'ಚಾಟ್ ಅಳಿಸಲಾಗಿದೆ';

  @override
  String chatUnblockTitle(String username) {
    return '$username ಅವರನ್ನು ಅನ್‌ಬ್ಲಾಕ್ ಮಾಡಬೇಕೇ?';
  }

  @override
  String get chatUnblockMessage =>
      'ಅವರು ಮತ್ತೆ ನಿಮಗೆ ಸಂದೇಶ ಕಳುಹಿಸಲು ಸಾಧ್ಯವಾಗುತ್ತದೆ.';

  @override
  String get chatBlockedByPeerTitle =>
      'ಈ ಖಾತೆಗೆ ನೀವು ಸಂದೇಶ ಕಳುಹಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ';

  @override
  String get chatBlockedByPeerMessage =>
      'ಈ ಖಾತೆಯು ಈ ಸಂಭಾಷಣೆಯನ್ನು ನಿರ್ಬಂಧಿಸಿದೆ.';

  @override
  String get chatBlockedByYouMessage =>
      'ನೀವು ಈ ಖಾತೆಯನ್ನು ಬ್ಲಾಕ್ ಮಾಡಿದ್ದೀರಿ. ಮತ್ತೆ ಸಂದೇಶ ಕಳುಹಿಸಲು ಅನ್‌ಬ್ಲಾಕ್ ಮಾಡಿ.';

  @override
  String get chatBlockedSendMessageError =>
      'ಈ ಸಂಭಾಷಣೆಯಲ್ಲಿ ಇನ್ನು ಮುಂದೆ ಸಂದೇಶ ಕಳುಹಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String chatBlockSuccess(String username) {
    return '$username ಅವರನ್ನು ಬ್ಲಾಕ್ ಮಾಡಲಾಗಿದೆ';
  }

  @override
  String chatUnblockSuccess(String username) {
    return '$username ಅವರನ್ನು ಅನ್‌ಬ್ಲಾಕ್ ಮಾಡಲಾಗಿದೆ';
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
  String get appUpdateInstallNow => 'ಈಗ ಇನ್‌ಸ್ಟಾಲ್ ಮಾಡಿ';

  @override
  String get appUpdateRequiredFromPlayStore => 'Play Storeನಿಂದ ಅಗತ್ಯ';

  @override
  String get appUpdatePatchForCurrentVersion => 'ಪ್ರಸ್ತುತ ಆವೃತ್ತಿಗಾಗಿ ಪ್ಯಾಚ್';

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
  String get appUpdateStoreRequiredCardMessage =>
      'Play Storeನಲ್ಲಿ ಹೊಸ ಅಗತ್ಯ ಆವೃತ್ತಿ ಲಭ್ಯವಿದೆ. ಪ್ಯಾಚ್‌ಗಳಿಗಿಂತ ಸ್ಟೋರ್ ಬಿಡುಗಡೆಗಳು ಮುಂದೆ ಇರಲು ಈಗಲೇ ಇನ್‌ಸ್ಟಾಲ್ ಮಾಡಿ.';

  @override
  String get appUpdateStoreInProgressCardMessage =>
      'ಅಗತ್ಯ Play Store ಅಪ್ಡೇಟ್ ಈಗಾಗಲೇ ನಡೆಯುತ್ತಿದೆ. ಅದು ಮುಗಿಯುವವರೆಗೆ ಆಪ್ ತೆರೆದಿರಲಿ.';

  @override
  String get appUpdateStoreInstallReadyCardMessage =>
      'ಅಗತ್ಯ Play Store ಅಪ್ಡೇಟ್ ಇನ್‌ಸ್ಟಾಲ್ ಪೂರ್ಣಗೊಳಿಸಲು ಸಿದ್ಧವಾಗಿದೆ.';

  @override
  String get appUpdateInProgressMessage =>
      'ನಿಮ್ಮ ಅಪ್‌ಡೇಟ್ ಸಿದ್ಧಗೊಳ್ಳುತ್ತಿದೆ. ಅದು ಪೂರ್ಣಗೊಳ್ಳುವವರೆಗೆ ಆಪ್ ತೆರೆದೆಯೇ ಇಡಿ.';

  @override
  String get appUpdateReadyMessage =>
      'ಅಪ್‌ಡೇಟ್ ಡೌನ್‌ಲೋಡ್ ಆಗಿದೆ. ಇನ್‌ಸ್ಟಾಲೇಶನ್ ಪೂರ್ಣಗೊಳಿಸಲು ಆಪ್ ಅನ್ನು ಪುನಃ ಪ್ರಾರಂಭಿಸಿ.';

  @override
  String get appUpdatePatchAvailableMessage =>
      'ಈ ಸಾಧನದಲ್ಲಿ ಈಗಾಗಲೇ ಇನ್‌ಸ್ಟಾಲ್ ಆಗಿರುವ ಆವೃತ್ತಿಗೆ ಪ್ಯಾಚ್ ಲಭ್ಯವಿದೆ.';

  @override
  String get appUpdatePatchReadyAutoRestartMessage =>
      'ಪ್ಯಾಚ್ ಸಿದ್ಧವಾಗಿದೆ. ಈಗ ರೀಸ್ಟಾರ್ಟ್ ಮಾಡಿದರೆ ಆಪ್ ಸ್ವಯಂಚಾಲಿತವಾಗಿ ಮತ್ತೆ ಆರಂಭವಾಗುತ್ತದೆ.';

  @override
  String get appUpdateCloseAppToApply => 'ಅನ್ವಯಿಸಲು ಆಪ್ ಮುಚ್ಚಿ';

  @override
  String get appUpdateReopenManuallyMessage =>
      'ಅಪ್ಡೇಟ್ ಡೌನ್‌ಲೋಡ್ ಆಗಿದೆ. ಅದನ್ನು ಅನ್ವಯಿಸಲು ಆಪ್ ಮುಚ್ಚಿ ಮತ್ತೆ ತೆರೆಯಿರಿ.';

  @override
  String get appUpdateOpenStoreMessage =>
      'ಪ್ಲೇ ಸ್ಟೋರ್‌ನಿಂದ ಆಪ್‌ನ ಇತ್ತೀಚಿನ ಆವೃತ್ತಿಯನ್ನು ಪಡೆಯಿರಿ.';

  @override
  String get appUpdateStoreRequiredTitle => 'Play Storeನಿಂದ ಅಗತ್ಯ';

  @override
  String get appUpdateStoreRequiredMessage =>
      'ಈ ಆಪ್ ಸರಿಯಾದ ಅಪ್ಡೇಟ್‌ಗಳನ್ನು ಮುಂದುವರಿಸಿ ಪಡೆಯಲು ಹೊಸ ಸ್ಟೋರ್ ಆವೃತ್ತಿ ಅಗತ್ಯ. ಮುಂದುವರಿಸಲು Google Playನಿಂದ ಅಪ್ಡೇಟ್ ಮಾಡಿ.';

  @override
  String get appUpdateStoreInstallRequiredTitle =>
      'ಅಗತ್ಯ Play Store ಅಪ್ಡೇಟ್ ಪೂರ್ಣಗೊಳಿಸಿ';

  @override
  String get appUpdateStoreInstallRequiredMessage =>
      'ಅಗತ್ಯ Play Store ಅಪ್ಡೇಟ್ ಇನ್‌ಸ್ಟಾಲ್ ಮಾಡಲು ಸಿದ್ಧವಾಗಿದೆ. ಈ ಸಾಧನವನ್ನು ಇತ್ತೀಚಿನ ಬೆಂಬಲಿತ ಆವೃತ್ತಿಯಲ್ಲಿ ಇರಿಸಲು ಈಗಲೇ ಇನ್‌ಸ್ಟಾಲ್ ಪೂರ್ಣಗೊಳಿಸಿ.';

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
  String get whatsapp => 'WhatsApp';

  @override
  String get whatsappStatus => 'WhatsApp ಸ್ಟೇಟಸ್';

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
  String get remoteLabel => 'ರಿಮೋಟ್';

  @override
  String distanceAwayLabel(int km) {
    return '$km ಕಿಮೀ ದೂರ';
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
  String get whatsappLabel => 'WhatsApp';

  @override
  String get smsLabel => 'SMS';

  @override
  String get facebookLabel => 'Facebook';

  @override
  String get threadsLabel => 'Threads';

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
  String get searchHintShort => 'ಹುಡುಕಿ';

  @override
  String get recentSearchesTitle => 'ಇತ್ತೀಚಿನ';

  @override
  String get suggestionsTitle => 'ಸಲಹೆಗಳು';

  @override
  String get continueTypingPrompt => 'ಸಲಹೆಗಳನ್ನು ನೋಡಲು ಟೈಪ್ ಮಾಡುತ್ತಿರಿ.';

  @override
  String get searchOverlayEmptyMessage =>
      'ಕೆಲಸಗಳು, ಜನರು ಅಥವಾ ವಿಷಯಗಳನ್ನು ಹುಡುಕಿ.';

  @override
  String get seeAllLabel => 'ಎಲ್ಲವನ್ನೂ ನೋಡಿ';

  @override
  String get searchActionLabel => 'ಹುಡುಕಿ';

  @override
  String get retryLabel => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get noResultsFoundLabel => 'ಯಾವುದೇ ಫಲಿತಾಂಶಗಳು ಸಿಕ್ಕಿಲ್ಲ';

  @override
  String get videosTabLabel => 'ವೀಡಿಯೊಗಳು';

  @override
  String get peopleTabLabel => 'ಜನರು';

  @override
  String get topicsTabLabel => 'ವಿಷಯಗಳು';

  @override
  String get urgentJobsTitle => 'ತುರ್ತು ಕೆಲಸಗಳು';

  @override
  String get nearbyJobsTitle => 'ಹತ್ತಿರದ ಕೆಲಸಗಳು';

  @override
  String get remoteHybridJobsTitle => 'ರಿಮೋಟ್ ಮತ್ತು ಹೈಬ್ರಿಡ್';

  @override
  String get discoverEmptyStateMessage =>
      'ಇಲ್ಲಿ ತೋರಿಸಲು ಇನ್ನೂ ಯಾವುದೂ ಸಿಕ್ಕಿಲ್ಲ.';

  @override
  String get discoverPeopleEmptyMessage => 'ಇನ್ನೂ ಜನರ ಸಲಹೆಗಳು ಇಲ್ಲ.';

  @override
  String get discoverTopicsEmptyMessage => 'ಇನ್ನೂ ವಿಷಯಗಳ ಸಲಹೆಗಳು ಇಲ್ಲ.';

  @override
  String get locationPermissionNeededTitle =>
      'ಹತ್ತಿರದ ಕೆಲಸಗಳಿಗಾಗಿ ಸ್ಥಳ ಸೇವೆ ಆನ್ ಮಾಡಿ';

  @override
  String get locationPermissionNeededMessage =>
      'ಹತ್ತಿರದ ಆನ್-ಸೈಟ್ ಗಿಗ್‌ಗಳು ಮತ್ತು ಉತ್ತಮ ಸ್ಥಳೀಯ ಸಲಹೆಗಳನ್ನು ಪಡೆಯಲು ಸ್ಥಳ ಅನುಮತಿ ನೀಡಿ.';

  @override
  String get locationServiceOffTitle => 'ಸ್ಥಳ ಸೇವೆಗಳನ್ನು ಆನ್ ಮಾಡಿ';

  @override
  String get locationServiceOffMessage =>
      'ಸ್ಥಳ ಸೇವೆಗಳು ಈಗ ಆಫ್ ಆಗಿರುವುದರಿಂದ ಹತ್ತಿರದ ಕೆಲಸ ವಿಭಾಗಗಳು ಮಿತವಾಗಿರಬಹುದು.';

  @override
  String kmAwayLabel(int count) {
    return '$count ಕಿಮೀ ದೂರ';
  }

  @override
  String postsCountLabel(String count) {
    return '$count ಪೋಸ್ಟ್‌ಗಳು';
  }

  @override
  String viewsCountLabel(String count) {
    return '$count ವೀಕ್ಷಣೆಗಳು';
  }

  @override
  String likesCountLabel(String count) {
    return '$count ಇಷ್ಟಗಳು';
  }

  @override
  String get tryAgain => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get useCamera => 'ಕ್ಯಾಮೆರಾ ಬಳಸಿ';

  @override
  String get useGallery => 'ಗ್ಯಾಲರಿ ಬಳಸಿ';

  @override
  String get photosTab => 'ಫೋಟೋಗಳು';

  @override
  String get albumsTab => 'ಆಲ್ಬಂಗಳು';

  @override
  String get permissionNotificationPrimerMessage =>
      'ViHi uses notifications to keep you updated about messages, quotes, and activity that matters to you.';

  @override
  String get permissionNotificationPrimerFooter =>
      'ಗೌಪ್ಯತೆ ಮೊದಲು: ಇದನ್ನು ನೀವು ಯಾವಾಗ ಬೇಕಾದರೂ ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಬದಲಾಯಿಸಬಹುದು.';

  @override
  String get permissionMicrophonePrimerMessage =>
      'ViHi uses your microphone when you record voiceovers or videos with sound.';

  @override
  String get permissionMicrophonePrimerFooter =>
      'ಗೌಪ್ಯತೆ ಮೊದಲು: ನೀವು ದಾಖಲಿಸಲು ಆಯ್ಕೆ ಮಾಡಿದಾಗ ಮಾತ್ರ ಧ್ವನಿ ದಾಖಲಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get permissionPhotosPrimerMessage =>
      'ViHi uses your photo library so you can browse photos and videos when you choose to share or update content.';

  @override
  String get permissionCameraPrimerMessage =>
      'ViHi uses your camera so you can capture photos and videos when you choose to create content.';

  @override
  String get permissionLocationTitle => 'ಸ್ಥಳ ಪ್ರವೇಶ';

  @override
  String get permissionLocationPrimerMessage =>
      'ViHi uses your location to tag posts, improve nearby matches, and support location-based features when you use them.';

  @override
  String get permissionMicrophoneBlockedTitle => 'ಮೈಕ್ರೋಫೋನ್ ನಿಷ್ಕ್ರಿಯಗೊಂಡಿದೆ';

  @override
  String get permissionMicrophoneBlockedMessage =>
      'ಮೈಕ್ರೋಫೋನ್ ಪ್ರವೇಶವನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ. ಧ್ವನಿ ದಾಖಲಿಸಲು ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಇದನ್ನು ಸಕ್ರಿಯಗೊಳಿಸಿ.';

  @override
  String get permissionMicrophoneRequired =>
      'ಧ್ವನಿ ದಾಖಲಿಸಲು ಮೈಕ್ರೋಫೋನ್ ಪ್ರವೇಶ ಅಗತ್ಯವಿದೆ.';

  @override
  String get mediaPickerPermissionMessage =>
      'ViHi uses your photo library so you can browse photos and videos.';

  @override
  String get mediaPickerPermissionBlockedMessage =>
      'ಫೋಟೋ ಪ್ರವೇಶವನ್ನು ಆಫ್ ಮಾಡಲಾಗಿದೆ. ನಿಮ್ಮ ಲೈಬ್ರರಿಯನ್ನು ವೀಕ್ಷಿಸಲು ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಿರಿ.';

  @override
  String get mediaPickerNoAlbumsFound => 'ಯಾವುದೇ ಆಲ್ಬಂಗಳು ಸಿಕ್ಕಿಲ್ಲ.';

  @override
  String get cameraScreenPermissionMessage =>
      'ViHi uses your camera so you can capture photos and videos in ViHi.';

  @override
  String mediaPickerSelectedCount(int count) {
    return '$count ಆಯ್ಕೆ ಮಾಡಲಾಗಿದೆ';
  }

  @override
  String get mediaPickerHdLabel => 'HD';

  @override
  String get cameraModeVideo => 'ವೀಡಿಯೊ';

  @override
  String get cameraModePhoto => 'ಫೋಟೋ';

  @override
  String get createPostLocationPermissionRequiredMessage =>
      'ಪೋಸ್ಟ್‌ಗಳನ್ನು ರಚಿಸಲು ಮತ್ತು AI ವಿಶ್ಲೇಷಣೆ ನಡೆಸಲು ಸ್ಥಳ ಪ್ರವೇಶ ಅಗತ್ಯವಿದೆ.';

  @override
  String get createPostInProgressMessage =>
      'ಪ್ರಸ್ತುತ ಪೋಸ್ಟ್ ಪೂರ್ಣಗೊಳ್ಳುವವರೆಗೆ ದಯವಿಟ್ಟು ಕಾಯಿರಿ.';

  @override
  String get createPostDialogTitle => 'ನೀವು ಏನು\nಪೋಸ್ಟ್ ಮಾಡಲು ಬಯಸುತ್ತೀರಿ?';

  @override
  String get createPostNormalOptionTitle => 'ಸಾಮಾನ್ಯ ಪೋಸ್ಟ್';

  @override
  String get createPostNormalOptionSubtitle => 'ಸಾಮಾನ್ಯ ವೀಡಿಯೊವನ್ನು ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String get createPostGigOptionTitle => 'ಗಿಗ್ ಪೋಸ್ಟ್';

  @override
  String get createPostGigOptionSubtitle => 'ಗಿಗ್ ವೀಡಿಯೊವನ್ನು ಹಂಚಿಕೊಳ್ಳಿ';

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

/// The translations for Kannada, as used in India (`kn_IN`).
class AppLocalizationsKnIn extends AppLocalizationsKn {
  AppLocalizationsKnIn() : super('kn_IN');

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
      'ViHi uses your birthday to confirm you meet the 18+ requirement and personalize your experience.';

  @override
  String get minimumAgeRequirement => 'You must be at least 18 to use ViHi.';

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
  String get gigRadius => 'ಗಿಗ್ ವ್ಯಾಪ್ತಿ';

  @override
  String get showOnlyNearbyGigs => 'ಹತ್ತಿರದ ಗಿಗ್‌ಗಳನ್ನು ಮಾತ್ರ ತೋರಿಸಿ';

  @override
  String get gigRadiusPreferenceSubtitle =>
      'ವೇಗವಾದ ಪ್ರಯಾಣಕ್ಕಾಗಿ ನಿಮ್ಮ ಕೆಲಸ ಹುಡುಕಾಟವನ್ನು ಹತ್ತಿರದ ಪ್ರದೇಶಕ್ಕೆ ಮಿತಿ ಮಾಡುತ್ತದೆ.';

  @override
  String gigRadiusValue(int value) {
    return '$value ಕಿಮೀ';
  }

  @override
  String get turnOnCaptions => 'ಕ್ಯಾಪ್ಷನ್‌ಗಳನ್ನು ಆನ್ ಮಾಡಿ';

  @override
  String get showCaptionsWhileWatchingVideos =>
      'ವೀಡಿಯೊಗಳನ್ನು ನೋಡುವಾಗ ಕ್ಯಾಪ್ಷನ್‌ಗಳನ್ನು ತೋರಿಸಿ';

  @override
  String get captionSize => 'ಕ್ಯಾಪ್ಷನ್ ಗಾತ್ರ';

  @override
  String get captionSizeSmall => 'ಚಿಕ್ಕದು';

  @override
  String get captionSizeDefault => 'ಡೀಫಾಲ್ಟ್';

  @override
  String get captionSizeMedium => 'ಮಧ್ಯಮ';

  @override
  String get captionSizeLarge => 'ದೊಡ್ಡದು';

  @override
  String get captionSizeExtraLarge => 'ತುಂಬಾ ದೊಡ್ಡದು';

  @override
  String get captionPreview => 'ಕ್ಯಾಪ್ಷನ್ ಪೂರ್ವವೀಕ್ಷಣೆ';

  @override
  String get captionsPreparingTitle => 'ಕ್ಯಾಪ್ಷನ್‌ಗಳು ಸಿದ್ಧವಾಗುತ್ತಿವೆ';

  @override
  String get captionsPreparingMessage =>
      'ಕ್ಯಾಪ್ಷನ್‌ಗಳು ಸಿದ್ಧವಾದ ತಕ್ಷಣ ಆಯ್ಕೆಗಳು ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತವೆ.';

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
  String get profileGigs => 'ಕೆಲಸಗಳು';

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
      'ViHi uses your camera so you can take a profile photo when you choose. This helps others recognize you.';

  @override
  String get photoLibraryAccessMessage =>
      'ViHi uses your photo library so you can choose a profile photo when you choose. This helps others recognize you.';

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
  String get deny => 'ನಿರಾಕರಿಸಿ';

  @override
  String get ok => 'ಸರಿ';

  @override
  String get inbox => 'ಇನ್‌ಬಾಕ್ಸ್';

  @override
  String get searchInbox => 'ಇನ್‌ಬಾಕ್ಸ್‌ನಲ್ಲಿ ಹುಡುಕಿ...';

  @override
  String get inboxFilterAll => 'ಎಲ್ಲಾ';

  @override
  String get inboxFilterUnread => 'ಓದದವು';

  @override
  String get inboxFilterGigs => 'ಗಿಗ್ಸ್';

  @override
  String get inboxWorkflowQuoteAccepted => 'ಕೋಟ್ ಸ್ವೀಕರಿಸಲಾಗಿದೆ';

  @override
  String get inboxWorkflowHired => 'ಹೈರ್ ಮಾಡಲಾಗಿದೆ';

  @override
  String get inboxWorkflowStartRequested => 'ಪ್ರಾರಂಭಿಸಲು ವಿನಂತಿಸಲಾಗಿದೆ';

  @override
  String get inboxWorkflowInProgress => 'ಪ್ರಗತಿಯಲ್ಲಿದೆ';

  @override
  String get inboxWorkflowCompletionRequested => 'ಪೂರ್ಣಗೊಳಿಸಲು ವಿನಂತಿಸಲಾಗಿದೆ';

  @override
  String get inboxWorkflowReviewPending => 'ವಿಮರ್ಶೆ ಬಾಕಿಯಿದೆ';

  @override
  String get inboxWorkflowCancellationPending => 'ರದ್ದುಪಡಿಸುವಿಕೆ ಬಾಕಿಯಿದೆ';

  @override
  String get inboxWorkflowGigUpdate => 'ಗಿಗ್ ಅಪ್ಡೇಟ್';

  @override
  String inboxWorkflowActiveGigs(int count) {
    return '$count ಸಕ್ರಿಯ ಗಿಗ್ಸ್';
  }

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
      'ನಿಮ್ಮ ವರದಿ ಅನಾಮಧೇಯವಾಗಿದೆ ಮತ್ತು ViHi ಅನ್ನು ಸುರಕ್ಷಿತವಾಗಿರಿಸಲು ಸಹಾಯ ಮಾಡುತ್ತದೆ.';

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
      'ViHi ಅನ್ನು ಸುರಕ್ಷಿತವಾಗಿ ಇರಿಸಲು ಸಹಾಯ ಮಾಡಿದ್ದಕ್ಕೆ ಧನ್ಯವಾದಗಳು. ನಮ್ಮ ತಂಡ ಈ ವರದಿಯನ್ನು ಪರಿಶೀಲಿಸಿ ಅಗತ್ಯವಿದ್ದರೆ ಸೂಕ್ತ ಕ್ರಮ ತೆಗೆದುಕೊಳ್ಳುತ್ತದೆ.';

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
      'ಈ ಕ್ರಿಯೆಯನ್ನು ಇದೀಗ ಪೂರ್ಣಗೊಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get chatSafetyStatusError =>
      'ಈ ಸಂಭಾಷಣೆಯ ಬ್ಲಾಕ್ ಸ್ಥಿತಿಯನ್ನು ಪರಿಶೀಲಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get chatDeleteChat => 'ಚಾಟ್ ಅಳಿಸಿ';

  @override
  String get chatDeleteChatTitle => 'ಈ ಚಾಟ್ ಅಳಿಸಬೇಕೇ?';

  @override
  String get chatDeleteChatMessage =>
      'ಈ ಸಂಭಾಷಣೆಯನ್ನು ನಿಮ್ಮ ಇನ್‌ಬಾಕ್ಸ್‌ನಿಂದ ತೆಗೆದುಹಾಕಲಾಗುತ್ತದೆ.';

  @override
  String get chatDeleteChatSuccess => 'ಚಾಟ್ ಅಳಿಸಲಾಗಿದೆ';

  @override
  String chatUnblockTitle(String username) {
    return '$username ಅವರನ್ನು ಅನ್‌ಬ್ಲಾಕ್ ಮಾಡಬೇಕೇ?';
  }

  @override
  String get chatUnblockMessage =>
      'ಅವರು ಮತ್ತೆ ನಿಮಗೆ ಸಂದೇಶ ಕಳುಹಿಸಲು ಸಾಧ್ಯವಾಗುತ್ತದೆ.';

  @override
  String get chatBlockedByPeerTitle =>
      'ಈ ಖಾತೆಗೆ ನೀವು ಸಂದೇಶ ಕಳುಹಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ';

  @override
  String get chatBlockedByPeerMessage =>
      'ಈ ಖಾತೆಯು ಈ ಸಂಭಾಷಣೆಯನ್ನು ನಿರ್ಬಂಧಿಸಿದೆ.';

  @override
  String get chatBlockedByYouMessage =>
      'ನೀವು ಈ ಖಾತೆಯನ್ನು ಬ್ಲಾಕ್ ಮಾಡಿದ್ದೀರಿ. ಮತ್ತೆ ಸಂದೇಶ ಕಳುಹಿಸಲು ಅನ್‌ಬ್ಲಾಕ್ ಮಾಡಿ.';

  @override
  String get chatBlockedSendMessageError =>
      'ಈ ಸಂಭಾಷಣೆಯಲ್ಲಿ ಇನ್ನು ಮುಂದೆ ಸಂದೇಶ ಕಳುಹಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String chatBlockSuccess(String username) {
    return '$username ಅವರನ್ನು ಬ್ಲಾಕ್ ಮಾಡಲಾಗಿದೆ';
  }

  @override
  String chatUnblockSuccess(String username) {
    return '$username ಅವರನ್ನು ಅನ್‌ಬ್ಲಾಕ್ ಮಾಡಲಾಗಿದೆ';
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
  String get appUpdateInstallNow => 'ಈಗ ಇನ್‌ಸ್ಟಾಲ್ ಮಾಡಿ';

  @override
  String get appUpdateRequiredFromPlayStore => 'Play Storeನಿಂದ ಅಗತ್ಯ';

  @override
  String get appUpdatePatchForCurrentVersion => 'ಪ್ರಸ್ತುತ ಆವೃತ್ತಿಗಾಗಿ ಪ್ಯಾಚ್';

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
  String get appUpdateStoreRequiredCardMessage =>
      'Play Storeನಲ್ಲಿ ಹೊಸ ಅಗತ್ಯ ಆವೃತ್ತಿ ಲಭ್ಯವಿದೆ. ಪ್ಯಾಚ್‌ಗಳಿಗಿಂತ ಸ್ಟೋರ್ ಬಿಡುಗಡೆಗಳು ಮುಂದೆ ಇರಲು ಈಗಲೇ ಇನ್‌ಸ್ಟಾಲ್ ಮಾಡಿ.';

  @override
  String get appUpdateStoreInProgressCardMessage =>
      'ಅಗತ್ಯ Play Store ಅಪ್ಡೇಟ್ ಈಗಾಗಲೇ ನಡೆಯುತ್ತಿದೆ. ಅದು ಮುಗಿಯುವವರೆಗೆ ಆಪ್ ತೆರೆದಿರಲಿ.';

  @override
  String get appUpdateStoreInstallReadyCardMessage =>
      'ಅಗತ್ಯ Play Store ಅಪ್ಡೇಟ್ ಇನ್‌ಸ್ಟಾಲ್ ಪೂರ್ಣಗೊಳಿಸಲು ಸಿದ್ಧವಾಗಿದೆ.';

  @override
  String get appUpdateInProgressMessage =>
      'ನಿಮ್ಮ ಅಪ್‌ಡೇಟ್ ಸಿದ್ಧಗೊಳ್ಳುತ್ತಿದೆ. ಅದು ಪೂರ್ಣಗೊಳ್ಳುವವರೆಗೆ ಆಪ್ ತೆರೆದೆಯೇ ಇಡಿ.';

  @override
  String get appUpdateReadyMessage =>
      'ಅಪ್‌ಡೇಟ್ ಡೌನ್‌ಲೋಡ್ ಆಗಿದೆ. ಇನ್‌ಸ್ಟಾಲೇಶನ್ ಪೂರ್ಣಗೊಳಿಸಲು ಆಪ್ ಅನ್ನು ಪುನಃ ಪ್ರಾರಂಭಿಸಿ.';

  @override
  String get appUpdatePatchAvailableMessage =>
      'ಈ ಸಾಧನದಲ್ಲಿ ಈಗಾಗಲೇ ಇನ್‌ಸ್ಟಾಲ್ ಆಗಿರುವ ಆವೃತ್ತಿಗೆ ಪ್ಯಾಚ್ ಲಭ್ಯವಿದೆ.';

  @override
  String get appUpdatePatchReadyAutoRestartMessage =>
      'ಪ್ಯಾಚ್ ಸಿದ್ಧವಾಗಿದೆ. ಈಗ ರೀಸ್ಟಾರ್ಟ್ ಮಾಡಿದರೆ ಆಪ್ ಸ್ವಯಂಚಾಲಿತವಾಗಿ ಮತ್ತೆ ಆರಂಭವಾಗುತ್ತದೆ.';

  @override
  String get appUpdateCloseAppToApply => 'ಅನ್ವಯಿಸಲು ಆಪ್ ಮುಚ್ಚಿ';

  @override
  String get appUpdateReopenManuallyMessage =>
      'ಅಪ್ಡೇಟ್ ಡೌನ್‌ಲೋಡ್ ಆಗಿದೆ. ಅದನ್ನು ಅನ್ವಯಿಸಲು ಆಪ್ ಮುಚ್ಚಿ ಮತ್ತೆ ತೆರೆಯಿರಿ.';

  @override
  String get appUpdateOpenStoreMessage =>
      'ಪ್ಲೇ ಸ್ಟೋರ್‌ನಿಂದ ಆಪ್‌ನ ಇತ್ತೀಚಿನ ಆವೃತ್ತಿಯನ್ನು ಪಡೆಯಿರಿ.';

  @override
  String get appUpdateStoreRequiredTitle => 'Play Storeನಿಂದ ಅಗತ್ಯ';

  @override
  String get appUpdateStoreRequiredMessage =>
      'ಈ ಆಪ್ ಸರಿಯಾದ ಅಪ್ಡೇಟ್‌ಗಳನ್ನು ಮುಂದುವರಿಸಿ ಪಡೆಯಲು ಹೊಸ ಸ್ಟೋರ್ ಆವೃತ್ತಿ ಅಗತ್ಯ. ಮುಂದುವರಿಸಲು Google Playನಿಂದ ಅಪ್ಡೇಟ್ ಮಾಡಿ.';

  @override
  String get appUpdateStoreInstallRequiredTitle =>
      'ಅಗತ್ಯ Play Store ಅಪ್ಡೇಟ್ ಪೂರ್ಣಗೊಳಿಸಿ';

  @override
  String get appUpdateStoreInstallRequiredMessage =>
      'ಅಗತ್ಯ Play Store ಅಪ್ಡೇಟ್ ಇನ್‌ಸ್ಟಾಲ್ ಮಾಡಲು ಸಿದ್ಧವಾಗಿದೆ. ಈ ಸಾಧನವನ್ನು ಇತ್ತೀಚಿನ ಬೆಂಬಲಿತ ಆವೃತ್ತಿಯಲ್ಲಿ ಇರಿಸಲು ಈಗಲೇ ಇನ್‌ಸ್ಟಾಲ್ ಪೂರ್ಣಗೊಳಿಸಿ.';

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
  String get whatsapp => 'WhatsApp';

  @override
  String get whatsappStatus => 'WhatsApp ಸ್ಟೇಟಸ್';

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
  String get remoteLabel => 'ರಿಮೋಟ್';

  @override
  String distanceAwayLabel(int km) {
    return '$km ಕಿಮೀ ದೂರ';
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
  String get whatsappLabel => 'WhatsApp';

  @override
  String get smsLabel => 'SMS';

  @override
  String get facebookLabel => 'Facebook';

  @override
  String get threadsLabel => 'Threads';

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
  String get searchHintShort => 'ಹುಡುಕಿ';

  @override
  String get recentSearchesTitle => 'ಇತ್ತೀಚಿನ';

  @override
  String get suggestionsTitle => 'ಸಲಹೆಗಳು';

  @override
  String get continueTypingPrompt => 'ಸಲಹೆಗಳನ್ನು ನೋಡಲು ಟೈಪ್ ಮಾಡುತ್ತಿರಿ.';

  @override
  String get searchOverlayEmptyMessage =>
      'ಕೆಲಸಗಳು, ಜನರು ಅಥವಾ ವಿಷಯಗಳನ್ನು ಹುಡುಕಿ.';

  @override
  String get seeAllLabel => 'ಎಲ್ಲವನ್ನೂ ನೋಡಿ';

  @override
  String get searchActionLabel => 'ಹುಡುಕಿ';

  @override
  String get retryLabel => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get noResultsFoundLabel => 'ಯಾವುದೇ ಫಲಿತಾಂಶಗಳು ಸಿಕ್ಕಿಲ್ಲ';

  @override
  String get videosTabLabel => 'ವೀಡಿಯೊಗಳು';

  @override
  String get peopleTabLabel => 'ಜನರು';

  @override
  String get topicsTabLabel => 'ವಿಷಯಗಳು';

  @override
  String get urgentJobsTitle => 'ತುರ್ತು ಕೆಲಸಗಳು';

  @override
  String get nearbyJobsTitle => 'ಹತ್ತಿರದ ಕೆಲಸಗಳು';

  @override
  String get remoteHybridJobsTitle => 'ರಿಮೋಟ್ ಮತ್ತು ಹೈಬ್ರಿಡ್';

  @override
  String get discoverEmptyStateMessage =>
      'ಇಲ್ಲಿ ತೋರಿಸಲು ಇನ್ನೂ ಯಾವುದೂ ಸಿಕ್ಕಿಲ್ಲ.';

  @override
  String get discoverPeopleEmptyMessage => 'ಇನ್ನೂ ಜನರ ಸಲಹೆಗಳು ಇಲ್ಲ.';

  @override
  String get discoverTopicsEmptyMessage => 'ಇನ್ನೂ ವಿಷಯಗಳ ಸಲಹೆಗಳು ಇಲ್ಲ.';

  @override
  String get locationPermissionNeededTitle =>
      'ಹತ್ತಿರದ ಕೆಲಸಗಳಿಗಾಗಿ ಸ್ಥಳ ಸೇವೆ ಆನ್ ಮಾಡಿ';

  @override
  String get locationPermissionNeededMessage =>
      'ಹತ್ತಿರದ ಆನ್-ಸೈಟ್ ಗಿಗ್‌ಗಳು ಮತ್ತು ಉತ್ತಮ ಸ್ಥಳೀಯ ಸಲಹೆಗಳನ್ನು ಪಡೆಯಲು ಸ್ಥಳ ಅನುಮತಿ ನೀಡಿ.';

  @override
  String get locationServiceOffTitle => 'ಸ್ಥಳ ಸೇವೆಗಳನ್ನು ಆನ್ ಮಾಡಿ';

  @override
  String get locationServiceOffMessage =>
      'ಸ್ಥಳ ಸೇವೆಗಳು ಈಗ ಆಫ್ ಆಗಿರುವುದರಿಂದ ಹತ್ತಿರದ ಕೆಲಸ ವಿಭಾಗಗಳು ಮಿತವಾಗಿರಬಹುದು.';

  @override
  String kmAwayLabel(int count) {
    return '$count ಕಿಮೀ ದೂರ';
  }

  @override
  String postsCountLabel(String count) {
    return '$count ಪೋಸ್ಟ್‌ಗಳು';
  }

  @override
  String viewsCountLabel(String count) {
    return '$count ವೀಕ್ಷಣೆಗಳು';
  }

  @override
  String likesCountLabel(String count) {
    return '$count ಇಷ್ಟಗಳು';
  }

  @override
  String get tryAgain => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get useCamera => 'ಕ್ಯಾಮೆರಾ ಬಳಸಿ';

  @override
  String get useGallery => 'ಗ್ಯಾಲರಿ ಬಳಸಿ';

  @override
  String get photosTab => 'ಫೋಟೋಗಳು';

  @override
  String get albumsTab => 'ಆಲ್ಬಂಗಳು';

  @override
  String get permissionNotificationPrimerMessage =>
      'ViHi uses notifications to keep you updated about messages, quotes, and activity that matters to you.';

  @override
  String get permissionNotificationPrimerFooter =>
      'ಗೌಪ್ಯತೆ ಮೊದಲು: ಇದನ್ನು ನೀವು ಯಾವಾಗ ಬೇಕಾದರೂ ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಬದಲಾಯಿಸಬಹುದು.';

  @override
  String get permissionMicrophonePrimerMessage =>
      'ViHi uses your microphone when you record voiceovers or videos with sound.';

  @override
  String get permissionMicrophonePrimerFooter =>
      'ಗೌಪ್ಯತೆ ಮೊದಲು: ನೀವು ದಾಖಲಿಸಲು ಆಯ್ಕೆ ಮಾಡಿದಾಗ ಮಾತ್ರ ಧ್ವನಿ ದಾಖಲಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get permissionPhotosPrimerMessage =>
      'ViHi uses your photo library so you can browse photos and videos when you choose to share or update content.';

  @override
  String get permissionCameraPrimerMessage =>
      'ViHi uses your camera so you can capture photos and videos when you choose to create content.';

  @override
  String get permissionLocationTitle => 'ಸ್ಥಳ ಪ್ರವೇಶ';

  @override
  String get permissionLocationPrimerMessage =>
      'ViHi uses your location to tag posts, improve nearby matches, and support location-based features when you use them.';

  @override
  String get permissionMicrophoneBlockedTitle => 'ಮೈಕ್ರೋಫೋನ್ ನಿಷ್ಕ್ರಿಯಗೊಂಡಿದೆ';

  @override
  String get permissionMicrophoneBlockedMessage =>
      'ಮೈಕ್ರೋಫೋನ್ ಪ್ರವೇಶವನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ. ಧ್ವನಿ ದಾಖಲಿಸಲು ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಇದನ್ನು ಸಕ್ರಿಯಗೊಳಿಸಿ.';

  @override
  String get permissionMicrophoneRequired =>
      'ಧ್ವನಿ ದಾಖಲಿಸಲು ಮೈಕ್ರೋಫೋನ್ ಪ್ರವೇಶ ಅಗತ್ಯವಿದೆ.';

  @override
  String get mediaPickerPermissionMessage =>
      'ViHi uses your photo library so you can browse photos and videos.';

  @override
  String get mediaPickerPermissionBlockedMessage =>
      'ಫೋಟೋ ಪ್ರವೇಶವನ್ನು ಆಫ್ ಮಾಡಲಾಗಿದೆ. ನಿಮ್ಮ ಲೈಬ್ರರಿಯನ್ನು ವೀಕ್ಷಿಸಲು ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಿರಿ.';

  @override
  String get mediaPickerNoAlbumsFound => 'ಯಾವುದೇ ಆಲ್ಬಂಗಳು ಸಿಕ್ಕಿಲ್ಲ.';

  @override
  String get cameraScreenPermissionMessage =>
      'ViHi uses your camera so you can capture photos and videos in ViHi.';

  @override
  String mediaPickerSelectedCount(int count) {
    return '$count ಆಯ್ಕೆ ಮಾಡಲಾಗಿದೆ';
  }

  @override
  String get mediaPickerHdLabel => 'HD';

  @override
  String get cameraModeVideo => 'ವೀಡಿಯೊ';

  @override
  String get cameraModePhoto => 'ಫೋಟೋ';

  @override
  String get createPostLocationPermissionRequiredMessage =>
      'ಪೋಸ್ಟ್‌ಗಳನ್ನು ರಚಿಸಲು ಮತ್ತು AI ವಿಶ್ಲೇಷಣೆ ನಡೆಸಲು ಸ್ಥಳ ಪ್ರವೇಶ ಅಗತ್ಯವಿದೆ.';

  @override
  String get createPostInProgressMessage =>
      'ಪ್ರಸ್ತುತ ಪೋಸ್ಟ್ ಪೂರ್ಣಗೊಳ್ಳುವವರೆಗೆ ದಯವಿಟ್ಟು ಕಾಯಿರಿ.';

  @override
  String get createPostDialogTitle => 'ನೀವು ಏನು\nಪೋಸ್ಟ್ ಮಾಡಲು ಬಯಸುತ್ತೀರಿ?';

  @override
  String get createPostNormalOptionTitle => 'ಸಾಮಾನ್ಯ ಪೋಸ್ಟ್';

  @override
  String get createPostNormalOptionSubtitle => 'ಸಾಮಾನ್ಯ ವೀಡಿಯೊವನ್ನು ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String get createPostGigOptionTitle => 'ಗಿಗ್ ಪೋಸ್ಟ್';

  @override
  String get createPostGigOptionSubtitle => 'ಗಿಗ್ ವೀಡಿಯೊವನ್ನು ಹಂಚಿಕೊಳ್ಳಿ';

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
