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
  String get feedJobs => 'ಕೆಲಸಗಳು';

  @override
  String get bid => 'ಬಿಡ್';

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
  String get jobHistory => 'ಕೆಲಸದ ಇತಿಹಾಸ';

  @override
  String get bidHistory => 'ಬಿಡ್ ಇತಿಹಾಸ';

  @override
  String get profilePosts => 'ಪೋಸ್ಟ್‌ಗಳು';

  @override
  String get profileFollowers => 'ಫಾಲೋವರ್ಸ್';

  @override
  String get profileRatings => 'ರೇಟಿಂಗ್‌ಗಳು';

  @override
  String get profileJobsDone => 'ಮುಗಿಸಿದ ಕೆಲಸಗಳು';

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
  String get createJobPost => 'ಕೆಲಸದ ಪೋಸ್ಟ್ ರಚಿಸಿ';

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
  String get termsAndPrivacyPolicy => 'ನಿಯಮಗಳು ಮತ್ತು ಗೌಪ್ಯತೆ ನೀತಿ';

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
  String blockUsername(String username) {
    return 'ಬ್ಲಾಕ್ ಮಾಡಿ $username';
  }

  @override
  String get blockUser => 'ಬಳಕೆದಾರರನ್ನು ಬ್ಲಾಕ್ ಮಾಡಿ';

  @override
  String get blockUserMessage =>
      'ನೀವು ಖಚಿತವಾಗಿ ಈ ಬಳಕೆದಾರರನ್ನು ಬ್ಲಾಕ್ ಮಾಡಲು ಬಯಸುವಿರಾ? ಇನ್ನು ಮುಂದೆ ನೀವು ಅವರಿಂದ ಸಂದೇಶಗಳನ್ನು ಸ್ವೀಕರಿಸುವುದಿಲ್ಲ.';

  @override
  String get block => 'ಬ್ಲಾಕ್';

  @override
  String get shareProfile => 'ಪ್ರೊಫೈಲ್ ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String get profileTabVideos => 'ವೀಡಿಯೊಗಳು';

  @override
  String get profileTabJobsPosted => 'ಪ್ರಕಟಿಸಿದ ಕೆಲಸಗಳು';

  @override
  String get profileTabJobsDone => 'ಮುಗಿಸಿದ ಕೆಲಸಗಳು';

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
  String get jobRibbonView => 'ನೋಡಿ';

  @override
  String get jobDetailsUrgent => 'ತುರ್ತು';

  @override
  String get jobDetailsJobCompleted => 'ಕೆಲಸ ಪೂರ್ಣ';

  @override
  String get jobDetailsJobInProgress => 'ಕೆಲಸ ನಡೆಯುತ್ತಿದೆ';

  @override
  String get jobDetailsEngineerArriving => 'ಇಂಜಿನಿಯರ್ ಬರಲಿದ್ದಾರೆ';

  @override
  String get jobDetailsJobStartPending => 'ಕೆಲಸ ಪ್ರಾರಂಭಕ್ಕೆ ನಿರೀಕ್ಷಿಸಲಾಗಿದೆ';

  @override
  String get jobDetailsCancelJob => 'ಕೆಲಸ ರದ್ದುಮಾಡಿ';

  @override
  String get jobDetailsReject => 'ತಿರಸ್ಕರಿಸಿ';

  @override
  String get jobDetailsStart => 'ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get jobDetailsHire => 'ನೇಮಿಸಿ';

  @override
  String get jobDetailsMarkAsDone => 'ಪೂರ್ಣವಾಗಿದೆ ಎಂದು ಗುರುತಿಸಿ';

  @override
  String get jobHistoryAll => 'ಎಲ್ಲಾ';

  @override
  String get jobHistoryThisMonth => 'ಈ ತಿಂಗಳು';

  @override
  String get jobHistoryCompleted => 'ಪೂರ್ಣಗೊಂಡಿದೆ';

  @override
  String get jobHistoryEmpty => 'ಇನ್ನೂ ಯಾವುದೇ ಕೆಲಸಗಳಿಲ್ಲ.';

  @override
  String get bidHistoryAll => 'ಎಲ್ಲಾ';

  @override
  String get bidHistoryHired => 'ನೇಮಿಸಲಾಗಿದೆ';

  @override
  String get bidHistoryPending => 'ಬಾಕಿ';

  @override
  String get bidHistoryRejected => 'ತಿರಸ್ಕರಿಸಲಾಗಿದೆ';

  @override
  String get notificationsTitle => 'ಅಧಿಸೂಚನೆಗಳು';

  @override
  String get notificationsPauseAllTitle => 'ಎಲ್ಲವನ್ನೂ ವಿರಾಮಗೊಳಿಸಿ';

  @override
  String get notificationsPauseAllSubtitle =>
      'ಎಲ್ಲ ಅಧಿಸೂಚನೆಗಳನ್ನು ತಾತ್ಕಾಲಿಕವಾಗಿ ವಿರಾಮಗೊಳಿಸಿ';

  @override
  String get notificationsSystemAlerts => 'ಸಿಸ್ಟಮ್ ಎಚ್ಚರಿಕೆಗಳು';

  @override
  String get notificationsNewJobPostings => 'ಹೊಸ ಉದ್ಯೋಗ ಪ್ರಕಟಣೆಗಳು';

  @override
  String get notificationsBidStatusUpdates => 'ಬಿಡ್ ಸ್ಥಿತಿ ನವೀಕರಣಗಳು';

  @override
  String get notificationsMessagesSection => 'ಸಂದೇಶಗಳು';

  @override
  String get notificationsDirectMessages => 'ನೇರ ಸಂದೇಶಗಳು';

  @override
  String get notificationsComments => 'ಕಾಮೆಂಟ್‌ಗಳು';

  @override
  String get notificationsMentions => 'ಉಲ್ಲೇಖಗಳು';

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
      'ಫೀಡ್ ಟ್ಯಾಬ್‌ಗೆ ಹೋಗಿ + ಬಟನ್ ಒತ್ತಿ, ಅಥವಾ Jobs ವಿಭಾಗವನ್ನು ತೆರೆಯಿ ಮತ್ತು \"Post a job\" ಒತ್ತಿ. ವಿವರಗಳನ್ನು ಭರ್ತಿ ಮಾಡಿ ಮತ್ತು ಪ್ರಕಟಿಸಿ.';

  @override
  String get helpSupportFaqQ2 => 'ಯಾವ ಪಾವತಿ ವಿಧಾನಗಳನ್ನು ಬೆಂಬಲಿಸಲಾಗುತ್ತದೆ?';

  @override
  String get helpSupportFaqA2 =>
      'ನಾವು ಕಾರ್ಡ್ ಪಾವತಿಗಳು, UPI ಮತ್ತು ವಾಲೆಟ್ ಅನ್ನು ಬೆಂಬಲಿಸುತ್ತೇವೆ. ನೀವು ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಪಾವತಿ ವಿಧಾನಗಳನ್ನು ಸೇರಿಸಬಹುದು ಅಥವಾ ಬದಲಾಯಿಸಬಹುದು.';

  @override
  String get helpSupportFaqQ3 => 'ನನ್ನ ಖಾತೆಯನ್ನು ಹೇಗೆ ಪರಿಶೀಲಿಸಿಕೊಳ್ಳಬೇಕು?';

  @override
  String get helpSupportFaqA3 =>
      'ನಿಮ್ಮ ಪ್ರೊಫೈಲ್ ಪೂರ್ಣಗೊಳಿಸಿ ಮತ್ತು ಫೋನ್ ಸಂಖ್ಯೆ ಸೇರಿಸಿ. ನಿಮ್ಮ ಒಡಹುಟ್ಟಿದೆಯನ್ನು ಪರಿಶೀಲಿಸಲು ನಾವು ನಿಮಗೆ ಪರಿಶೀಲನಾ ಕೋಡ್ ಅಥವಾ ಲಿಂಕ್ ಕಳುಹಿಸಬಹುದು.';

  @override
  String get helpSupportFaqQ4 => 'ನಾನು ನೇಮಿಸಿದ ಸೇವೆಯನ್ನು ರದ್ದುಮಾಡಬಹುದೇ?';

  @override
  String get helpSupportFaqA4 =>
      'ಹೌದು. Job ಅಥವಾ Bid ವಿವರ ಪುಟವನ್ನು ತೆರೆಯಿ ಮತ್ತು ಕೆಲಸ ಪ್ರಾರಂಭವಾಗುವ ಮೊದಲು \"Cancel\" ಬಳಸಿ. ರಿಫಂಡ್‌ಗಳು ನಮ್ಮ ರದ್ದುಪಡಿಸುವ ನೀತಿ ಅನುಸರಿಸುತ್ತವೆ.';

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
  String get customerReviews => 'Customer reviews';

  @override
  String get termsOfServiceFullText =>
      '1. Acceptance of Terms\nWelcome to ViHi, a video-based gig hiring platform operated by Neosenth India Private Limited (“Company,” “we,” “us,” or “our”).\nBy accessing or using the ViHi platform, website, or mobile application (collectively, the “Service”), you agree to be bound by these Terms of Service (“Terms”).\nIf you do not agree to these Terms, you should not access or use the Service.\nWe may update these Terms from time to time. When we make material changes, we will update the “Last Updated” date and may notify users through the platform or email. Your continued use of the Service after such changes constitutes acceptance of the updated Terms.\nYour use of ViHi is also subject to our Privacy Policy.\n\n2. Description of Service\nViHi is a platform that enables freelancers (“Talent”) and clients (“Hirers”) to connect through video-based profiles and discovery tools.\nThe platform may provide features such as:\n• Video profile creation and hosting\n• Talent discovery and job posting\n• AI-powered recommendations and matching\n• In-platform messaging and communication\n• Payment facilitation through third-party providers\n\nPlatform Role\nViHi acts solely as a technology platform that facilitates connections between Talent and Hirers.\nNeosenth is not a party to any agreement between users, and we do not guarantee the quality, legality, or completion of services offered through the platform.\n\nIndependent Contractors\nTalent using the platform operate as independent contractors. Nothing in these Terms creates an employment, partnership, or agency relationship between Neosenth and any user.\n\n3. User Accounts\n3.1 Registration\nTo access certain features of ViHi, you must create an account.\nYou agree to:\n• Provide accurate and complete information\n• Maintain and update your information as necessary\n• Keep your login credentials secure\n• Notify us immediately of any unauthorized use of your account\n• Be responsible for activities that occur under your account\n\n3.2 Account Types\nViHi supports different account roles:\n• Talent Account – for freelancers seeking opportunities\n• Hirer Account – for individuals or organizations hiring talent\nUsers may operate as both Talent and Hirer within the same account.\n\n3.3 Age Requirement\nYou must be at least 18 years old to create an account or use the Service.\n\n4. User Content and Video Profiles\n4.1 Ownership of Content\nYou retain ownership of the content you upload to ViHi, including videos, images, and profile information.\nBy uploading content, you grant the Company a non-exclusive, worldwide, royalty-free license to host, display, reproduce, distribute, and promote such content for the purposes of operating and improving the platform.\n\n4.2 Content Guidelines\nYou agree that content you upload will not:\n• Contain false or misleading information\n• Include sexually explicit or pornographic material\n• Promote violence, harassment, discrimination, or hate\n• Infringe intellectual property rights of others\n• Violate privacy rights of individuals\n• Contain malware, viruses, or harmful code\n• Include spam or deceptive promotional content\n• Impersonate another person or organization\n\n4.3 Content Removal\nWe reserve the right to remove or restrict any content that violates these Terms or may harm users or the platform.\nRepeated violations may result in suspension or termination of your account.\n\n5. Platform Intellectual Property\nAll intellectual property related to the ViHi platform, including but not limited to:\n• software\n• product design\n• user interface\n• branding and trademarks\n• algorithms and technology\nis owned by Neosenth India Private Limited.\nUsers are granted a limited, non-exclusive, non-transferable license to access and use the platform in accordance with these Terms.\nYou may not copy, distribute, reverse engineer, or exploit any part of the platform without written permission.\n\n6. Payments and Fees\n6.1 Subscription Model\nViHi may operate on a subscription-based pricing model. Pricing and billing terms will be communicated within the platform.\nUnless otherwise stated, subscription fees are non-refundable, except where required by law.\n\n6.2 Payment Processing\nPayments are processed through secure third-party payment providers.\nFor certain services, the platform may facilitate escrow or payment holding until work is completed and approved.\nViHi does not guarantee payment performance or the successful completion of services between users.\n\n6.3 Payment Disputes\nIf a dispute arises regarding payment for services between users, we encourage users to attempt to resolve the issue directly.\nWhere necessary, ViHi may assist with mediation or temporarily hold funds while a dispute is reviewed.\n\n7. User Conduct\nWhen using ViHi, you agree not to:\n• Violate any applicable laws or regulations\n• Impersonate another person or entity\n• Harass, threaten, or abuse other users\n• Send spam or unsolicited communications\n• Upload malicious software or harmful content\n• Attempt to gain unauthorized access to our systems\n• Interfere with platform functionality\n• Scrape, harvest, or collect data from the platform without permission\n• Use bots, automation, or scripts to manipulate the platform\n• Circumvent platform algorithms or security features\n• Create multiple accounts to abuse promotions or services\n\n8. AI Features and Recommendations\nViHi may use automated systems and algorithms to recommend Talent or opportunities based on profile data and platform activity.\nThese recommendations are provided for convenience and do not guarantee outcomes, accuracy, or hiring decisions.\n\n9. Dispute Resolution\n9.1 Disputes Between Users\nViHi is not responsible for disputes between Talent and Hirers.\nUsers are encouraged to resolve disputes directly. In certain cases, our support team may assist in mediation.\n\n9.2 Disputes With the Company\nAny dispute arising out of these Terms shall first be attempted to be resolved through good faith negotiations.\nIf unresolved, the dispute shall be settled through arbitration in accordance with the Arbitration and Conciliation Act, 1996 (India).\nThe seat of arbitration shall be Bangalore, India and proceedings shall be conducted in English.\n\n10. Disclaimers\nThe Service is provided “as is” and “as available.”\nTo the maximum extent permitted by law, the Company disclaims all warranties, express or implied.\nWe do not guarantee:\n• the quality or accuracy of user content\n• the performance or reliability of Talent or Hirers\n• uninterrupted or error-free platform operation\n• results from AI-powered matching or recommendations\n\n11. Limitation of Liability\nTo the maximum extent permitted by law, Neosenth shall not be liable for any indirect, incidental, special, consequential, or punitive damages.\n\n12. Indemnification\nYou agree to indemnify and hold harmless Neosenth India Private Limited, its directors, employees, and affiliates from any claims, damages, liabilities, or expenses arising from:\n• your use of the platform\n• your violation of these Terms\n• infringement of any third-party rights\n• disputes between you and other users\n\n13. Account Suspension and Termination\nWe may suspend or terminate your account if:\n• you violate these Terms\n• your activity poses risk to other users or the platform\n• required by law or regulatory authorities\nUpon termination:\n• your access to the platform will cease\n• your content may be removed\n• outstanding disputes or payments may be held until resolved\nUsers may also delete their account through account settings.\n\n14. Force Majeure\nWe are not responsible for delays or failures in service caused by events beyond our reasonable control, including natural disasters, internet outages, or government actions.\n\n15. Governing Law\nThese Terms shall be governed by and interpreted in accordance with the laws of India.\n\n16. Survival\nThe following provisions shall survive termination of this Agreement:\n• Intellectual Property\n• Limitation of Liability\n• Indemnification\n• Dispute Resolution\n• Governing Law\n\n17. Contact Us\nIf you have questions about these Terms, please contact us at:\nGeneral Support\nhello@neosenth.com';

  @override
  String get jobDetailsAccept => 'ಸ್ವೀಕರಿಸಿ';

  @override
  String get jobBidUnavailable => 'ಬಿಡ್ (ಲಭ್ಯವಿಲ್ಲ)';

  @override
  String get jobViewBid => 'ಬಿಡ್ ನೋಡಿ';

  @override
  String get jobBidAction => 'ಬಿಡ್';

  @override
  String get selectedDate => 'ಆಯ್ಕೆಮಾಡಿದ ದಿನಾಂಕ';

  @override
  String get myBidsTitle => 'ನನ್ನ ಬಿಡ್‌ಗಳು';

  @override
  String get bidsFilterAll => 'ಎಲ್ಲಾ';

  @override
  String get bidsFilterHired => 'ನೇಮಕಗೊಂಡಿದೆ';

  @override
  String get bidsFilterPending => 'ಬಾಕಿ ಇದೆ';

  @override
  String get bidsFilterRejected => 'ತಿರಸ್ಕರಿಸಲಾಗಿದೆ';

  @override
  String get bidsNoBids => 'ಇನ್ನೂ ಯಾವುದೇ ಬಿಡ್‌ಗಳಿಲ್ಲ.';

  @override
  String get bidsCancelConfirmTitle => 'ಈ ಬಿಡ್ ಅನ್ನು ರದ್ದುಗೊಳಿಸುವುದೇ?';

  @override
  String get bidsCancelConfirmMessage =>
      'ನೀವು ಖಂಡಿತವಾಗಿಯೂ ಈ ಬಿಡ್ ಅನ್ನು ರದ್ದುಗೊಳಿಸಲು ಬಯಸುವಿರಾ? ಈ ಕ್ರಮವನ್ನು ಬದಲಾಯಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String get bidsKeepBid => 'ಬಿಡ್ ಇಟ್ಟುಕೊಳ್ಳಿ';

  @override
  String get bidsConfirmCancel => 'ರದ್ದತಿಯನ್ನು ಖಚಿತಪಡಿಸಿ';

  @override
  String get bidsCancelSuccess => 'ಬಿಡ್ ಯಶಸ್ವಿಯಾಗಿ ರದ್ದುಗೊಂಡಿದೆ';

  @override
  String get bidsCancelError => 'ಬಿಡ್ ರದ್ದುಗೊಳಿಸಲು ವಿಫಲವಾಗಿದೆ';

  @override
  String get bidsViewDetails => 'ವಿವರಗಳನ್ನು ನೋಡಿ';

  @override
  String get bidsCancelling => 'ರದ್ದುಗೊಳಿಸಲಾಗುತ್ತಿದೆ...';

  @override
  String get bidsCancelBid => 'ಬಿಡ್ ರದ್ದುಗೊಳಿಸಿ';

  @override
  String get bidsStatusPending => 'ಬಾಕಿ ಇದೆ';

  @override
  String get bidsStatusAccepted => 'ಅಂಗೀಕರಿಸಲಾಗಿದೆ';

  @override
  String get bidsStatusRejected => 'ತಿರಸ್ಕರಿಸಲಾಗಿದೆ';

  @override
  String get bidsStatusWithdrawn => 'ಹಿಂಪಡೆಯಲಾಗಿದೆ';

  @override
  String get bidsStatusHired => 'ನೇಮಕಗೊಂಡಿದೆ';

  @override
  String get bidsStatusUnknown => 'ಅಜ್ಞಾತ';

  @override
  String get bidDetailsYourAmount => 'ನಿಮ್ಮ ಬಿಡ್ ಮೊತ್ತ';

  @override
  String get bidDetailsJobDescription => 'ಕೆಲಸದ ವಿವರಣೆ';

  @override
  String bidDetailsSubmittedAt(Object time) {
    return '$time ಹಿಂದೆ ಸಲ್ಲಿಸಲಾಗಿದೆ';
  }

  @override
  String get bidDetailsEmployer => 'ಉದ್ಯೋಗದಾತ';

  @override
  String get bidDetailsRejectedMessage =>
      'ಈ ಬಿಡ್ ಆಯ್ಕೆಯಾಗಿಲ್ಲ. ಇತರ ಕೆಲಸಗಳನ್ನು ಅನ್ವೇಷಿಸಿ ಮತ್ತು ಅರ್ಜಿ ಸಲ್ಲಿಸುವುದನ್ನು ಮುಂದುವರಿಸಿ.';

  @override
  String get bidDetailsChatWithClient => 'ಕ್ಲೈಂಟ್‌ನೊಂದಿಗೆ ಚಾಟ್ ಮಾಡಿ';

  @override
  String get jobDetailTitle => 'ಕೆಲಸ';

  @override
  String get bidsSectionTitle => 'ಬಿಡ್‌ಗಳು';

  @override
  String get couldNotLoadBids => 'ಬಿಡ್‌ಗಳನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ';

  @override
  String get bidAcceptedMessage => 'ಬಿಡ್ ಸ್ವೀಕರಿಸಲಾಗಿದೆ';

  @override
  String get bidRejectedMessage => 'ಬಿಡ್ ತಿರಸ್ಕರಿಸಲಾಗಿದೆ';

  @override
  String get failedToAcceptBid => 'ಬಿಡ್ ಸ್ವೀಕರಿಸಲು ವಿಫಲವಾಗಿದೆ';

  @override
  String get failedToRejectBid => 'ಬಿಡ್ ತಿರಸ್ಕರಿಸಲು ವಿಫಲವಾಗಿದೆ';

  @override
  String get hiredSuccessMessage =>
      'ನೇಮಕಗೊಂಡಿದ್ದಾರೆ! ನೀವು ಸಂಭಾಷಣೆಯಲ್ಲಿ ಚಾಟ್ ಮಾಡಬಹುದು.';

  @override
  String get failedToHire => 'ನೇಮಿಸಿಕೊಳ್ಳಲು ವಿಫಲವಾಗಿದೆ';

  @override
  String get bidderLabel => 'ಬಿಡರ್';

  @override
  String get chatAction => 'ಚಾಟ್';

  @override
  String get jobNotFound => 'ಕೆಲಸ ಕಂಡುಬಂದಿಲ್ಲ';

  @override
  String jobBidCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಬಿಡ್‌ಗಳು',
      one: '1 ಬಿಡ್',
    );
    return '$_temp0';
  }

  @override
  String get jobPostedByYou =>
      'ನೀವು ಈ ಕೆಲಸವನ್ನು ಪೋಸ್ಟ್ ಮಾಡಿದ್ದೀರಿ. ಕೆಲಸದ ವಿವರಗಳಿಂದ ಬಿಡ್‌ಗಳನ್ನು ನೋಡಿ.';

  @override
  String get jobBiddingClosed => 'ಈ ಕೆಲಸಕ್ಕೆ ಬಿಡ್ಡಿಂಗ್ ಮುಚ್ಚಲಾಗಿದೆ.';

  @override
  String bidsLeftToday(int count) {
    return 'ಇಂದು ಬಾಕಿ ಇರುವ ಬಿಡ್‌ಗಳು: $count';
  }

  @override
  String get noBidsLeftToday =>
      'ನಿಮಗೆ ಇಂದು ಯಾವುದೇ ಬಿಡ್‌ಗಳು ಬಾಕಿ ಇಲ್ಲ. ನಾಳೆ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get bidAmountLabel => 'ಮೊತ್ತ (INR)';

  @override
  String get bidPitchLabel => 'ಪಿಚ್ (ಐಚ್ಛಿಕ)';

  @override
  String get submitBidAction => 'ಬಿಡ್ ಸಲ್ಲಿಸಿ';

  @override
  String get enterValidAmount => 'ಮಾನ್ಯವಾದ ಮೊತ್ತವನ್ನು ನಮೂದಿಸಿ';

  @override
  String get pitchTooLong => 'ಪಿಚ್ ತುಂಬಾ ಉದ್ದವಾಗಿದೆ';

  @override
  String get bidQueuedOffline => 'ಆನ್‌ಲೈನ್ ಬಂದಾಗ ಬಿಡ್ ಸಲ್ಲಿಸಲಾಗುತ್ತದೆ';

  @override
  String get bidPlacedSuccess => 'ಬಿಡ್ ಯಶಸ್ವಿಯಾಗಿ ಸಲ್ಲಿಸಲಾಗಿದೆ';

  @override
  String get bidSourceUnavailable =>
      'ಮೂಲ ವೀಡಿಯೊ ಲಭ್ಯವಿಲ್ಲ. ಈ ಕೆಲಸ ಇನ್ನು ಮುಂದೆ ಬಿಡ್‌ಗಳನ್ನು ಸ್ವೀಕರಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String get bidPlaceError => 'ಬಿಡ್ ಸಲ್ಲಿಸಲು ವಿಫಲವಾಗಿದೆ';

  @override
  String get bidsQuotaUnavailable => 'ಕೋಟಾ ಲಭ್ಯವಿಲ್ಲ';

  @override
  String get bidsTimeJustNow => 'ಈಗಷ್ಟೇ';

  @override
  String bidsTimeMinsAgo(int minutes) {
    return '$minutes ನಿಮಿಷಗಳ ಹಿಂದೆ';
  }

  @override
  String bidsTimeHrsAgo(int hours) {
    return '$hours ಗಂಟೆಗಳ ಹಿಂದೆ';
  }

  @override
  String bidsTimeDaysAgo(int days) {
    return '$days ದಿನಗಳ ಹಿಂದೆ';
  }

  @override
  String bidsLeft(int left, int total) {
    return '$left/$total ಬಾಕಿ ಇದೆ';
  }

  @override
  String get jobLabel => 'ಕೆಲಸ';

  @override
  String bidCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಬಿಡ್‌ಗಳು',
      one: '1 ಬಿಡ್',
    );
    return '$_temp0';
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
  String get alertsFilterBids => 'ಬಿಡ್‌ಗಳು';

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
  String get alertTitleBidAlert => 'ಬಿಡ್ ಎಚ್ಚರಿಕೆ';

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
  String get alertBidBestMatch => 'ಉತ್ತಮ ಹೊಂದಾಣಿಕೆ';

  @override
  String alertBidSubtitle(String actor) {
    return '$actor ಬಿಡ್ করেছেন.';
  }

  @override
  String get alertBidAccepted => 'ಅಂಗೀಕರಿಸಲಾಗಿದೆ';

  @override
  String get alertBidDenied => 'ನಿರಾಕರಿಸಲಾಗಿದೆ';

  @override
  String get alertBidCompleted => 'ಪೂರ್ಣಗೊಂಡಿದೆ';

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
}
