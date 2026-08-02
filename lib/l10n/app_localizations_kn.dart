// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kannada (`kn`).
class AppLocalizationsKn extends AppLocalizations {
  AppLocalizationsKn([String locale = 'kn']) : super(locale);

  @override
  String get edit => 'ಸಂಪಾದಿಸಿ';

  @override
  String get clear => 'ತೆರವುಗೊಳಿಸಿ';

  @override
  String get backToHome => 'ಹೋಮ್‌ಗೆ ಹಿಂತಿರುಗಿ';

  @override
  String get addNewAddress => 'ಹೊಸ ವಿಳಾಸ ಸೇರಿಸಿ';

  @override
  String get addAnotherAddress => 'ಇನ್ನೊಂದು ವಿಳಾಸ ಸೇರಿಸಿ';

  @override
  String get addressDeleteTitle => 'ವಿಳಾಸ ಅಳಿಸಬೇಕೆ?';

  @override
  String get addressDeleteError => 'ವಿಳಾಸವನ್ನು ಅಳಿಸಲಾಗಲಿಲ್ಲ.';

  @override
  String get addressesLoadError => 'ವಿಳಾಸಗಳನ್ನು ಲೋಡ್ ಮಾಡಲಾಗಲಿಲ್ಲ.';

  @override
  String get addressesEmpty => 'ಇನ್ನೂ ಯಾವುದೇ ಉಳಿಸಿದ ವಿಳಾಸಗಳಿಲ್ಲ.';

  @override
  String get appearance => 'ಗೋಚರಿಕೆ';

  @override
  String get appearanceSubtitle => 'ನಿಮ್ಮ ಇಷ್ಟದ ಥೀಮ್ ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get themeSystemDefault => 'ಸಿಸ್ಟಮ್ ಡೀಫಾಲ್ಟ್';

  @override
  String get themeLight => 'ಲೈಟ್';

  @override
  String get themeDark => 'ಡಾರ್ಕ್';

  @override
  String get appName => 'ViHi';

  @override
  String get continueButton => 'ಮುಂದುವರಿಸಿ';

  @override
  String get browseWithoutLogin => 'Browse without logging in';

  @override
  String get logInOrSignUp => 'Log in or sign up';

  @override
  String get guestBookingsTitle => 'Sign in to see your bookings';

  @override
  String get guestBookingsMessage =>
      'Your booked services and their status appear here once you\'re signed in.';

  @override
  String get guestAccountTitle => 'Sign in to ViHi';

  @override
  String get guestAccountMessage =>
      'Log in to manage your profile, addresses, and bookings.';

  @override
  String get guestTakesTitle => 'Sign in to watch Takes';

  @override
  String get guestTakesMessage =>
      'Log in to watch pros at work and shop their featured services.';

  @override
  String get guestTakesPreviewHeader => 'Watch pros at work';

  @override
  String get guestTakesPreviewSubhead =>
      'A peek at top pros. Sign in to watch and book.';

  @override
  String get guestTakesWatchCta => 'Sign in to watch & book';

  @override
  String get guestVideoLimitTitle => 'Log in to keep watching';

  @override
  String get guestVideoLimitMessage =>
      'Sign up or log in to like, comment, and watch more pros at work.';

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
  String get discover => 'Discover';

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
      'ನಾವು ನಿಮಗೆ ಪರಿಶೀಲನೆಯನ್ನು ಕಳುಹಿಸುತ್ತೇವೆ code';

  @override
  String get otpTitle => 'OTP ನಮೂದಿಸಿ';

  @override
  String get otpSubtitle =>
      'ನಿಮ್ಮ ಫೋನ್‌ನಲ್ಲಿ ನೀವು 6 ಅಂಕಿಯ code ಅನ್ನು ಸ್ವೀಕರಿಸಿದ್ದೀರಿ';

  @override
  String otpSentTo(String number) {
    return 'Sent to $number';
  }

  @override
  String get otpChangeNumber => 'Change number';

  @override
  String get selectCountryCode => 'Select country code';

  @override
  String get authEyebrowSecureSignIn => 'Secure sign-in';

  @override
  String get authEyebrowAlmostThere => 'Almost there';

  @override
  String get authWordmarkTagline => 'Book beauty, anywhere';

  @override
  String get resendCode => 'Code ಮರುಕಳುಹಿಸಿ';

  @override
  String resendCodeIn(int seconds) {
    return '${seconds}s ನಲ್ಲಿ code ಅನ್ನು ಮರುಕಳುಹಿಸಿ';
  }

  @override
  String get didNotReceiveCode => 'code ಸ್ವೀಕರಿಸಲಿಲ್ಲವೇ?';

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
      '18+ ಅವಶ್ಯಕತೆಗಳನ್ನು ನೀವು ಪೂರೈಸಿರುವಿರಿ ಮತ್ತು ನಿಮ್ಮ ಅನುಭವವನ್ನು ವೈಯಕ್ತೀಕರಿಸಲು ViHi ನಿಮ್ಮ birthday ಅನ್ನು ಬಳಸುತ್ತದೆ.';

  @override
  String get minimumAgeRequirement =>
      'ViHi ಬಳಸಲು ನೀವು ಕನಿಷ್ಟ 18 ವರ್ಷ ವಯಸ್ಸಿನವರಾಗಿರಬೇಕು.';

  @override
  String get selectDate => 'ದಿನಾಂಕವನ್ನು ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get onboardingProfileTitle => 'ನಿಮ್ಮ profile ಹೊಂದಿಸಿ';

  @override
  String get onboardingProfileSubtitle =>
      'ನಿಮ್ಮ profile ಅನ್ನು ಪೂರ್ಣಗೊಳಿಸಲು ಫೋಟೋ ಮತ್ತು ಬಳಕೆದಾರ ಹೆಸರನ್ನು ಸೇರಿಸಿ';

  @override
  String get username => 'ಬಳಕೆದಾರ ಹೆಸರು';

  @override
  String get usernameAvailable => 'ಬಳಕೆದಾರಹೆಸರು available ಆಗಿದೆ';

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
  String get profileTitle => 'Profile';

  @override
  String get settings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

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
  String get captionPreview => 'ಶೀರ್ಷಿಕೆ preview';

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
  String get errorGeneric => 'ಏನೋ ತಪ್ಪಾಗಿದೆ. ದಯವಿಟ್ಟು again ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get errorNetwork => 'ಸಂಪರ್ಕ ದೋಷ. ದಯವಿಟ್ಟು ನಿಮ್ಮ ಇಂಟರ್ನೆಟ್ ಪರಿಶೀಲಿಸಿ.';

  @override
  String get offlineBannerMessage =>
      'ನೀವು ಆಫ್‌ಲೈನ್‌ನಲ್ಲಿದ್ದೀರಿ. ಕೆಲವು ವೈಶಿಷ್ಟ್ಯಗಳು ಸೀಮಿತವಾಗಿರಬಹುದು.';

  @override
  String get errorInvalidOtp => 'ಅಮಾನ್ಯ OTP. ದಯವಿಟ್ಟು again ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get pageNotFound => 'ಪುಟ ಕಂಡುಬಂದಿಲ್ಲ';

  @override
  String get phoneNumber => 'ಫೋನ್ ಸಂಖ್ಯೆ';

  @override
  String get or => 'ಅಥವಾ';

  @override
  String get signWithGoogle => 'Google ನೊಂದಿಗೆ ಸೈನ್ ಇನ್ ಮಾಡಿ';

  @override
  String get wrongCodeTryAgain => 'ತಪ್ಪಾಗಿದೆ Code, ದಯವಿಟ್ಟು again ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get failedToGetIdToken => 'ID ಟೋಕನ್ ಪಡೆಯಲು Fai ಮುಂದಾಯಿತು';

  @override
  String get phoneNumberNotSet => 'ಫೋನ್ ಸಂಖ್ಯೆಯನ್ನು ಹೊಂದಿಸಲಾಗಿಲ್ಲ';

  @override
  String get blockedAccounts => 'ಬ್ಲಾಕ್ ಮಾಡಲಾದ ಖಾತೆಗಳು';

  @override
  String get unblock => 'ಅನ್‌ಬ್ಲಾಕ್ ಮಾಡಿ';

  @override
  String get editProfile => 'Profile ಸಂಪಾದಿಸಿ';

  @override
  String get fullName => 'ಪೂರ್ಣ ಹೆಸರು';

  @override
  String get gender => 'ಲಿಂಗ';

  @override
  String get bioAbout => 'ಬಯೋ / ಬಗ್ಗೆ';

  @override
  String get phoneNo => 'ಫೋನ್ ಸಂಖ್ಯೆ.';

  @override
  String get profilePosts => 'ಪೋಸ್ಟ್';

  @override
  String get profileFollowers => 'ಫಾಲೋವರ್ಸ್';

  @override
  String get profileRatings => 'ರೇಟಿಂಗ್';

  @override
  String get postUploadedSuccess => 'ಪೋಸ್ಟ್ ಯಶಸ್ವಿಯಾಗಿ ಅಪ್‌ಲೋಡ್ ಮಾಡಲಾಗಿದೆ!';

  @override
  String get videoFeedComingSoon => 'ವೀಡಿಯೊ Feed ಶೀಘ್ರದಲ್ಲೇ ಬರಲಿದೆ';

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
  String get failedToRenderVideo => 'Faiವೀಡಿಯೊವನ್ನು ನಿರೂಪಿಸಲು ಕಾರಣವಾಯಿತು';

  @override
  String get processingVideo => 'ವೀಡಿಯೊ ಪ್ರಕ್ರಿಯೆಗೊಳಿಸಲಾಗುತ್ತಿದೆ...';

  @override
  String get exporting => 'ರಫ್ತು ಮಾಡಲಾಗುತ್ತಿದೆ...';

  @override
  String get failedToDownloadMusic =>
      'Fai ಸಂಗೀತವನ್ನು ಡೌನ್‌ಲೋಡ್ ಮಾಡಲು ಕಾರಣವಾಯಿತು. again ಪ್ರಯತ್ನಿಸಿ.';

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
      'ViHi ನಿಮ್ಮ ಕ್ಯಾಮರಾವನ್ನು ಬಳಸುತ್ತದೆ ಆದ್ದರಿಂದ ನೀವು ಆಯ್ಕೆ ಮಾಡಿದಾಗ profile ಫೋಟೋ ತೆಗೆದುಕೊಳ್ಳಬಹುದು. ಇದು ಇತರರು ನಿಮ್ಮನ್ನು ಗುರುತಿಸಲು ಸಹಾಯ ಮಾಡುತ್ತದೆ.';

  @override
  String get photoLibraryAccessMessage =>
      'ViHi ನಿಮ್ಮ ಫೋಟೋ ಲೈಬ್ರರಿಯನ್ನು ಬಳಸುತ್ತದೆ ಆದ್ದರಿಂದ ನೀವು ಆಯ್ಕೆ ಮಾಡಿದಾಗ ನೀವು profile ಫೋಟೋವನ್ನು ಆಯ್ಕೆ ಮಾಡಬಹುದು. ಇದು ಇತರರು ನಿಮ್ಮನ್ನು ಗುರುತಿಸಲು ಸಹಾಯ ಮಾಡುತ್ತದೆ.';

  @override
  String get openSettings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಿರಿ';

  @override
  String get cameraDisabled => 'ಕ್ಯಾಮೆರಾ ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ';

  @override
  String get photosDisabled => 'ಫೋಟೋಗಳನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ';

  @override
  String get cameraDisabledMessage =>
      'ಕ್ಯಾಮರಾ ಪ್ರವೇಶವನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ. ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಿರಿ, ViHi ಗಾಗಿ ಕ್ಯಾಮರಾವನ್ನು ಅನುಮತಿಸಿ, ನಂತರ ಫೋಟೋಗಳನ್ನು ತೆಗೆದುಕೊಳ್ಳಲು ಇಲ್ಲಿಗೆ ಹಿಂತಿರುಗಿ.';

  @override
  String get photosDisabledMessage =>
      'ಫೋಟೋ ಲೈಬ್ರರಿ ಪ್ರವೇಶವನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ. ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಿರಿ, ViHi ಗಾಗಿ ಫೋಟೋಗಳನ್ನು ಅನುಮತಿಸಿ, ನಂತರ ಫೋಟೋಗಳನ್ನು ಆಯ್ಕೆ ಮಾಡಲು ಇಲ್ಲಿಗೆ ಹಿಂತಿರುಗಿ.';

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
  String get inboxWorkflowStartRequested => 'ಪ್ರಾರಂಭಿಸಲು ವಿನಂತಿಸಲಾಗಿದೆ';

  @override
  String get inboxWorkflowInProgress => 'ಪ್ರಗತಿಯಲ್ಲಿದೆ';

  @override
  String get inboxWorkflowCompletionRequested => 'ಪೂರ್ಣಗೊಳಿಸಲು ವಿನಂತಿಸಲಾಗಿದೆ';

  @override
  String get inboxWorkflowReviewPending => 'ರಿವ್ಯೂ ಬಾಕಿಯಿದೆ';

  @override
  String get inboxWorkflowCancellationPending => 'ರದ್ದುಪಡಿಸುವಿಕೆ ಬಾಕಿಯಿದೆ';

  @override
  String get typeAMessage => 'message ಟೈಪ್ ಮಾಡಿ...';

  @override
  String get messages => 'Messages';

  @override
  String get noChatsYet => 'ಇನ್ನೂ chats ಇಲ್ಲ';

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
  String get viewProfile => 'ವೀಕ್ಷಿಸಿ Profile';

  @override
  String get addPost => 'ಪೋಸ್ಟ್ ಸೇರಿಸಿ';

  @override
  String get newPost => 'ಹೊಸ ಪೋಸ್ಟ್';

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
  String get ratingsAndReviews => 'ರೇಟಿಂಗ್ & ರಿವ್ಯೂ';

  @override
  String get notificationSettings => 'ಅಧಿಸೂಚನೆ ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

  @override
  String get notification => 'ಅಧಿಸೂಚನೆ';

  @override
  String get privacy => 'ಗೌಪ್ಯತೆ';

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
  String get developerSettingsSectionTitle => 'ಡೆವಲಪರ್';

  @override
  String get restartOnboardingFlow => 'ಆನ್‌ಬೋರ್ಡಿಂಗ್ ಫ್ಲೋ ಮತ್ತೆ ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get continueToChat => 'ಚಾಟ್ ಗೆ ಮುಂದುವರಿಯಿರಿ';

  @override
  String get notificationsDisabled => 'ಅಧಿಸೂಚನೆಗಳನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ';

  @override
  String get notificationsDisabledMessage =>
      'ಅಧಿಸೂಚನೆಗಳನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ. ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಿರಿ, ViHi ಗಾಗಿ ಅಧಿಸೂಚನೆಗಳನ್ನು ಅನುಮತಿಸಿ, ನಂತರ ನವೀಕರಣಗಳನ್ನು ಸ್ವೀಕರಿಸಲು ಇಲ್ಲಿಗೆ ಹಿಂತಿರುಗಿ.';

  @override
  String get notificationsDisabledInlineMessage =>
      'message, ಬುಕಿಂಗ್ ಮತ್ತು ಚಟುವಟಿಕೆ ಅಪ್‌ಡೇಟ್‌ಗಳಿಗಾಗಿ ಇವನ್ನು ಆನ್ ಮಾಡಿ.';

  @override
  String get locationDisabled => 'ಸ್ಥಳವನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ';

  @override
  String get locationDisabledMessage =>
      'ಸ್ಥಳ ಪ್ರವೇಶವನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ. ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಿರಿ, ViHi ಗಾಗಿ ಸ್ಥಳವನ್ನು ಅನುಮತಿಸಿ, ನಂತರ ಈ ವೈಶಿಷ್ಟ್ಯವನ್ನು ಬಳಸಲು ಇಲ್ಲಿಗೆ ಹಿಂತಿರುಗಿ.';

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
      'ನಿಮ್ಮ ವರದಿಯು ಅನಾಮಧೇಯವಾಗಿದೆ ಮತ್ತು ViHi ಅನ್ನು ಸುರಕ್ಷಿತವಾಗಿರಿಸಲು ಸಹಾಯ ಮಾಡುತ್ತದೆ.';

  @override
  String get reportWhyPostTitle =>
      'ನೀವು ಇದನ್ನು ಪೋಸ್ಟ್ ಏಕೆ ವರದಿ ಮಾಡುತ್ತಿದ್ದೀರಿ?';

  @override
  String get reportWhyPostSubtitle =>
      'ನಿಮ್ಮ ವರದಿಯು ಅನಾಮಧೇಯವಾಗಿದೆ ಮತ್ತು ViHi ಅನ್ನು ಸುರಕ್ಷಿತವಾಗಿರಿಸಲು ಸಹಾಯ ಮಾಡುತ್ತದೆ.';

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
      'ನಮಗೆ ತಿಳಿಸಿದ್ದಕ್ಕಾಗಿ ಧನ್ಯವಾದಗಳು. ನಮ್ಮ ತಂಡವು ಇದನ್ನು ಶೀಘ್ರದಲ್ಲೇ ರಿವ್ಯೂ ಮಾಡುತ್ತದೆ. ನಿಮ್ಮ ವರದಿ ಗೌಪ್ಯವಾಗಿದೆ.';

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
      'ಈ ಬಳಕೆದಾರರನ್ನು ನಿರ್ಬಂಧಿಸಲು ನೀವು ಖಚಿತವಾಗಿ ಬಯಸುವಿರಾ? ನೀವು ಅವರಿಂದ messages ಅನ್ನು ಇನ್ನು ಮುಂದೆ ಸ್ವೀಕರಿಸುವುದಿಲ್ಲ.';

  @override
  String get chatSafetyActionError =>
      'ಈ ಕ್ರಿಯೆಯನ್ನು ಇದೀಗ ಪೂರ್ಣಗೊಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get chatSafetyStatusError =>
      'ಈ ಸಂಭಾಷಣೆಯ ಬ್ಲಾಕ್ ಸ್ಥಿತಿಯನ್ನು ಪರಿಶೀಲಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get chatDeleteChat => 'ಚಾಟ್ ಅಳಿಸಿ';

  @override
  String get chatDeleteChatTitle => 'ಇದನ್ನು ಅಳಿಸುವುದೇ ಚಾಟ್?';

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
  String get chatUnblockMessage => 'ಅವರು message ನೀವು again ಗೆ ಸಾಧ್ಯವಾಗುತ್ತದೆ.';

  @override
  String get chatBlockedByPeerTitle =>
      'ನೀವು ಈ ಖಾತೆಯನ್ನು message ಮಾಡಲು ಸಾಧ್ಯವಿಲ್ಲ';

  @override
  String get chatBlockedByPeerMessage =>
      'ಈ ಖಾತೆಯು ಈ ಸಂಭಾಷಣೆಯನ್ನು ನಿರ್ಬಂಧಿಸಿದೆ.';

  @override
  String get chatBlockedByYouMessage =>
      'ನೀವು ಈ ಖಾತೆಯನ್ನು ನಿರ್ಬಂಧಿಸಿರುವಿರಿ. messages again ಕಳುಹಿಸಲು ಅವರನ್ನು ಅನಿರ್ಬಂಧಿಸಿ.';

  @override
  String get chatBlockedSendMessageError =>
      'ಈ ಸಂವಾದದಲ್ಲಿ ನೀವು ಇನ್ನು ಮುಂದೆ messages ಅನ್ನು ಕಳುಹಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ.';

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
  String get shareProfile => 'profile ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String get profileTabVideos => 'ವೀಡಿಯೊಗಳು';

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
  String get tapAgainToExit => 'ನಿರ್ಗಮಿಸಲು again ಟ್ಯಾಪ್ ಮಾಡಿ';

  @override
  String get stopExportTitle => 'ರಫ್ತು ಮಾಡುವುದನ್ನು ನಿಲ್ಲಿಸಬೇಕೆ?';

  @override
  String get backToEditorExportMessage =>
      'ನೀವು ಸಂಪಾದಕಕ್ಕೆ ಹಿಂತಿರುಗಿದರೆ, ಪ್ರಸ್ತುತ ರಫ್ತು ನಿಲ್ಲಿಸಲಾಗುತ್ತದೆ ಮತ್ತು ನೀವು again ರಫ್ತು ಮಾಡಬೇಕಾಗುತ್ತದೆ. ಹಿಂತಿರುಗಿ ಹೋಗುವುದೇ?';

  @override
  String get backExportGoBackMessage =>
      'ನೀವು ಹಿಂತಿರುಗಿದರೆ, ರಫ್ತು ಮಾಡುವುದನ್ನು ನಿಲ್ಲಿಸಲಾಗುತ್ತದೆ ಮತ್ತು ನೀವು again ರಫ್ತು ಮಾಡಬೇಕಾಗುತ್ತದೆ. ಮುಂದುವರಿಸುವುದೇ?';

  @override
  String get goBack => 'ಹಿಂತಿರುಗಿ';

  @override
  String get stay => 'ಉಳಿಯಿರಿ';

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
  String get updateAvailableTitle => 'available ಅನ್ನು ನವೀಕರಿಸಿ';

  @override
  String get updateAvailableMessage =>
      'ಹೊಸ ಆವೃತ್ತಿಯು Play Store ನಲ್ಲಿ available ಆಗಿದೆ. ಇತ್ತೀಚಿನ ವೈಶಿಷ್ಟ್ಯಗಳನ್ನು ಪಡೆಯಲು ಈಗಲೇ ನವೀಕರಿಸಿ.';

  @override
  String get update => 'ಅಪ್‌ಡೇಟ್ ಮಾಡಿ';

  @override
  String get appUpdate => 'ಆಪ್ ಅಪ್‌ಡೇಟ್';

  @override
  String get appStore => 'App Store';

  @override
  String get playStore => 'Play Store';

  @override
  String get shorebird => 'ಶೋರ್‌ಬರ್ಡ್';

  @override
  String get appUpdateInstalledVersion => 'ಪ್ರಸ್ತುತ ಆವೃತ್ತಿ';

  @override
  String get appUpdateCheckAgain => 'again ಪರಿಶೀಲಿಸಿ';

  @override
  String appUpdateCheckAgainCountdown(int seconds) {
    return '${seconds}s ನಲ್ಲಿ again ಅನ್ನು ಪರಿಶೀಲಿಸಿ';
  }

  @override
  String get appUpdateStatusNotChecked => 'ಇನ್ನೂ ಪರಿಶೀಲಿಸಿಲ್ಲ';

  @override
  String get appUpdateStatusUnsupported => 'Unavailable';

  @override
  String get appUpdateStatusChecking => 'ಅಪ್‌ಡೇಟ್‌ಗಳನ್ನು ಪರಿಶೀಲಿಸಲಾಗುತ್ತಿದೆ...';

  @override
  String get appUpdateStatusUpToDate => 'ಇತ್ತೀಚಿನ ಆವೃತ್ತಿಯಲ್ಲಿದೆ';

  @override
  String get appUpdateStatusAvailable => 'available ಅನ್ನು ನವೀಕರಿಸಿ';

  @override
  String get appUpdateStatusInProgress => 'ಅಪ್‌ಡೇಟ್ ನಡೆಯುತ್ತಿದೆ';

  @override
  String get appUpdateStatusDownloaded => 'ಪೂರ್ಣಗೊಳಿಸಲು ಸಿದ್ಧವಾಗಿದೆ';

  @override
  String get appUpdateStatusOpenStore => 'Play Store ನಲ್ಲಿ ತೆರೆಯಿರಿ';

  @override
  String get appUpdateStatusError => 'ಈಗಲೇ ಪರಿಶೀಲಿಸಲಾಗಲಿಲ್ಲ';

  @override
  String get appUpdateDownloadUpdate => 'ಈಗ ಅಪ್‌ಡೇಟ್ ಮಾಡಿ';

  @override
  String get appUpdateRestartToInstall => 'ಪೂರ್ಣಗೊಳಿಸಲು ಪುನಃ ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get appUpdateOpenPlayStore => 'Play Store ತೆರೆಯಿರಿ';

  @override
  String get appUpdateDownloadPatch => 'ಈಗ ಅಪ್‌ಡೇಟ್ ಮಾಡಿ';

  @override
  String get appUpdateInstallNow => 'ಈಗ ಇನ್‌ಸ್ಟಾಲ್ ಮಾಡಿ';

  @override
  String get appUpdateRequiredFromPlayStore => 'Play Store ನಿಂದ ಅಗತ್ಯವಿದೆ';

  @override
  String get appUpdatePatchForCurrentVersion => 'ಪ್ರಸ್ತುತ ಆವೃತ್ತಿಗಾಗಿ ಪ್ಯಾಚ್';

  @override
  String get appUpdateShorebirdOutdated => 'ಪ್ಯಾಚ್ available';

  @override
  String get appUpdateShorebirdRestartRequired => 'ಪುನಃ ಪ್ರಾರಂಭಿಸಬೇಕು';

  @override
  String get appUpdateShorebirdUnavailable => 'ಈ ನಿರ್ಮಾಣದಲ್ಲಿ Unavailable';

  @override
  String get appUpdateShorebirdBlockedByPlayStore =>
      'Play Store ನವೀಕರಣವು ಆದ್ಯತೆಯನ್ನು ತೆಗೆದುಕೊಳ್ಳುತ್ತದೆ';

  @override
  String get appUpdateIosTitle => 'ನವೀಕರಣಗಳು App Store ಮೂಲಕ ಬರುತ್ತವೆ';

  @override
  String get appUpdateIosPlaceholder =>
      'iPhone ನಲ್ಲಿ App Store ನಿಂದ ಹೊಸ ಆವೃತ್ತಿಗಳನ್ನು ಸ್ಥಾಪಿಸಿ. ಈಗಾಗಲೇ ಡೌನ್‌ಲೋಡ್ ಆಗಿರುವ ಅಪ್‌ಡೇಟ್‌ಗೆ ಮರುಪ್ರಾರಂಭದ ಅಗತ್ಯವಿದ್ದರೆ, ನೀವು ಅದನ್ನು ಇಲ್ಲಿ ಮುಗಿಸಬಹುದು.';

  @override
  String get appUpdateCheckingMessage =>
      'ನಿಮ್ಮ ಅಪ್ಲಿಕೇಶನ್‌ಗೆ ಹೊಸ ಆವೃತ್ತಿ available ಆಗಿದೆಯೇ ಎಂಬುದನ್ನು ನಾವು ಪರಿಶೀಲಿಸುತ್ತಿದ್ದೇವೆ.';

  @override
  String get appUpdateUpToDateMessage =>
      'ನೀವು ಈಗಾಗಲೇ ಅಪ್ಲಿಕೇಶನ್‌ನ ಇತ್ತೀಚಿನ available ಆವೃತ್ತಿಯನ್ನು ಹೊಂದಿರುವಿರಿ.';

  @override
  String get appUpdateAvailableMessageSimple =>
      'ಆಪ್‌ನ ಹೊಸ ಆವೃತ್ತಿ ಸಿದ್ಧವಾಗಿದೆ. ಎಲ್ಲವೂ ಇತ್ತೀಚಿನದಾಗಿರಲು ಈಗ ಅಪ್‌ಡೇಟ್ ಮಾಡಿ.';

  @override
  String get appUpdateStoreRequiredCardMessage =>
      'ಅಗತ್ಯವಿರುವ ಹೊಸ ಆವೃತ್ತಿಯು Play Store ನಲ್ಲಿ available ಆಗಿದೆ. ಇದೀಗ ಅದನ್ನು ಸ್ಥಾಪಿಸಿ ಆದ್ದರಿಂದ ಸ್ಟೋರ್ ಬಿಡುಗಡೆಗಳು ಯಾವಾಗಲೂ ಪ್ಯಾಚ್‌ಗಳಿಗಿಂತ ಮುಂದೆ ಇರುತ್ತವೆ.';

  @override
  String get appUpdateStoreInProgressCardMessage =>
      'ಅಗತ್ಯವಿರುವ Play Store ನವೀಕರಣವು ಈಗಾಗಲೇ ಪ್ರಗತಿಯಲ್ಲಿದೆ. ಅಪ್ಲಿಕೇಶನ್ ಮುಗಿಯುವವರೆಗೆ ಅದನ್ನು ತೆರೆದಿಡಿ.';

  @override
  String get appUpdateStoreInstallReadyCardMessage =>
      'ಅಗತ್ಯವಿರುವ Play Store ನವೀಕರಣವು ಸ್ಥಾಪನೆಯನ್ನು ಪೂರ್ಣಗೊಳಿಸಲು ಸಿದ್ಧವಾಗಿದೆ.';

  @override
  String get appUpdateInProgressMessage =>
      'ನಿಮ್ಮ ಅಪ್‌ಡೇಟ್ ಸಿದ್ಧಗೊಳ್ಳುತ್ತಿದೆ. ಅದು ಪೂರ್ಣಗೊಳ್ಳುವವರೆಗೆ ಆಪ್ ತೆರೆದೆಯೇ ಇಡಿ.';

  @override
  String get appUpdateReadyMessage =>
      'ಅಪ್‌ಡೇಟ್ ಡೌನ್‌ಲೋಡ್ ಆಗಿದೆ. ಇನ್‌ಸ್ಟಾಲೇಶನ್ ಪೂರ್ಣಗೊಳಿಸಲು ಆಪ್ ಅನ್ನು ಪುನಃ ಪ್ರಾರಂಭಿಸಿ.';

  @override
  String get appUpdatePatchAvailableMessage =>
      'ಈ ಸಾಧನದಲ್ಲಿ ಈಗಾಗಲೇ ಸ್ಥಾಪಿಸಲಾದ ಆವೃತ್ತಿಗೆ ಪ್ಯಾಚ್ available ಆಗಿದೆ.';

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
      'Play Store ನಿಂದ ಇತ್ತೀಚಿನ ಆವೃತ್ತಿಯನ್ನು ಪಡೆಯಿರಿ.';

  @override
  String get appUpdateStoreRequiredTitle => 'Play Store ನಿಂದ ಅಗತ್ಯವಿದೆ';

  @override
  String get appUpdateStoreRequiredMessage =>
      'ಈ ಆಪ್ ಸರಿಯಾದ ಅಪ್ಡೇಟ್‌ಗಳನ್ನು ಮುಂದುವರಿಸಿ ಪಡೆಯಲು ಹೊಸ ಸ್ಟೋರ್ ಆವೃತ್ತಿ ಅಗತ್ಯ. ಮುಂದುವರಿಸಲು Google Playನಿಂದ ಅಪ್ಡೇಟ್ ಮಾಡಿ.';

  @override
  String get appUpdateStoreInstallRequiredTitle =>
      'ಪೂರ್ಣಗೊಳಿಸಲು ಅಗತ್ಯವಿದೆ Play Store ನವೀಕರಣ';

  @override
  String get appUpdateStoreInstallRequiredMessage =>
      'ಅಗತ್ಯವಿರುವ Play Store ನವೀಕರಣವು ಸ್ಥಾಪಿಸಲು ಸಿದ್ಧವಾಗಿದೆ. ಇದೀಗ ಅದನ್ನು ಸ್ಥಾಪಿಸುವುದನ್ನು ಪೂರ್ಣಗೊಳಿಸಿ ಇದರಿಂದ ಈ ಸಾಧನವು ಇತ್ತೀಚಿನ ಬೆಂಬಲಿತ ಆವೃತ್ತಿಯಲ್ಲಿ ಉಳಿಯುತ್ತದೆ.';

  @override
  String get appUpdateUnsupportedBuildTitle =>
      'ಈ ಬಿಲ್ಡ್‌ನಲ್ಲಿ ನವೀಕರಣಗಳು available ಆಗಿಲ್ಲ';

  @override
  String get appUpdateUnsupportedBuildMessage =>
      'ಇಲ್ಲಿ ನವೀಕರಣಗಳನ್ನು ಸ್ವೀಕರಿಸಲು ಈ ಸಾಧನದಲ್ಲಿ ಅಪ್ಲಿಕೇಶನ್‌ನ Play Store ಆವೃತ್ತಿಯನ್ನು ಸ್ಥಾಪಿಸಿ.';

  @override
  String get appUpdateErrorMessage =>
      'ಇದೀಗ ನವೀಕರಣ ಪರಿಶೀಲನೆಯನ್ನು ಪೂರ್ಣಗೊಳಿಸಲು ನಮಗೆ ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಒಂದು ಕ್ಷಣದಲ್ಲಿ again ಪ್ರಯತ್ನಿಸಿ.';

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
    return 'Available ಆವೃತ್ತಿ code: $code';
  }

  @override
  String appUpdateStalenessDays(int days) {
    return 'Available $days ದಿನ(ಗಳು)';
  }

  @override
  String get shareWith => 'ಜೊತೆ ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get whatsappStatus => 'WhatsApp ಸ್ಟೇಟಸ್';

  @override
  String get snapchat => 'ಸ್ನ್ಯಾಪ್ಚಾಟ್';

  @override
  String get copyLink => 'ಲಿಂಕ್ ನಕಲು ಮಾಡಿ';

  @override
  String get share => 'ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String get send => 'ಕಳುಹಿಸಿ';

  @override
  String get writeAMessageHint => 'message ಬರೆಯಿರಿ…';

  @override
  String get linkCopied => 'ಲಿಂಕ್ ಕ್ಲಿಪ್‌ಬೋರ್ಡ್‌ಗೆ ನಕಲು ಮಾಡಲಾಗಿದೆ';

  @override
  String get quoteHistoryAll => 'ಎಲ್ಲಾ';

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
      'ಈ ಸೆಟ್ಟಿಂಗ್‌ಗಳು ಪುಶ್ ಅಧಿಸೂಚನೆಗಳ ಮೇಲೆ ಮಾತ್ರ ಪರಿಣಾಮ ಬೀರುತ್ತವೆ. ಅಪ್ಲಿಕೇಶನ್‌ನಲ್ಲಿ ಎಚ್ಚರಿಕೆಗಳು ಮತ್ತು ಚಾಟ್ ಬ್ಯಾನರ್‌ಗಳು ಇನ್ನೂ ಕಾಣಿಸಿಕೊಳ್ಳುತ್ತವೆ.';

  @override
  String get notificationsSystemAlerts => 'ಸಿಸ್ಟಮ್ ಎಚ್ಚರಿಕೆಗಳು';

  @override
  String get notificationsSocialSection => 'ಸಾಮಾಜಿಕ';

  @override
  String get notificationsLikes => 'ಇಷ್ಟಗಳು';

  @override
  String get notificationsFollows => 'ಫಾಲೋಗಳು';

  @override
  String get notificationsMessagesSection => 'Messages';

  @override
  String get notificationsDirectMessages => 'ನೇರ Messages';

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
  String get contactSupportEmailLabel => 'Email ವಿಳಾಸ';

  @override
  String get contactSupportEmailValue => 'hello@neosenth.com';

  @override
  String get contactSupportReportProblemSubtitle =>
      'ಸಮಸ್ಯೆ ಅಥವಾ ತಾಂತ್ರಿಕ complaint ಅನ್ನು ಇಲ್ಲಿ ಸಲ್ಲಿಸಿ';

  @override
  String get helpSupportSectionContactUs => 'ಸಂಪರ್ಕಿಸಿ';

  @override
  String get helpSupportSectionFaq => 'ಅವಕಾಶವಿರುವ ಪ್ರಶ್ನೆಗಳು';

  @override
  String get helpSupportContactSupportButton => 'ಸಪೋರ್ಟ್ ಅನ್ನು ಸಂಪರ್ಕಿಸಿ';

  @override
  String get helpSupportFaqQ1 => 'ನಾನು ಸೇವೆಯನ್ನು ಹೇಗೆ ಬುಕ್ ಮಾಡುವುದು?';

  @override
  String get helpSupportFaqA1 =>
      'ಹೋಮ್ ಟ್ಯಾಬ್‌ನಿಂದ ಸೇವೆಗಳನ್ನು ಬ್ರೌಸ್ ಮಾಡಿ, ನಿಮಗಿಷ್ಟವಾದ ಪ್ರೊ ಆಯ್ಕೆಮಾಡಿ, ಸಮಯ ಸ್ಲಾಟ್ ಆರಿಸಿ ಮತ್ತು ಸುರಕ್ಷಿತವಾಗಿ ಪಾವತಿಸಿ - ನಿಮ್ಮ ಬುಕಿಂಗ್ ತಕ್ಷಣ ಖಚಿತವಾಗುತ್ತದೆ.';

  @override
  String get helpSupportFaqQ2 => 'ಯಾವ ಪಾವತಿ ವಿಧಾನಗಳನ್ನು ಬೆಂಬಲಿಸಲಾಗುತ್ತದೆ?';

  @override
  String get helpSupportFaqA2 =>
      'ನಾವು ಕಾರ್ಡ್ ಪಾವತಿಗಳು, UPI ಮತ್ತು ವಾಲೆಟ್ ಅನ್ನು ಬೆಂಬಲಿಸುತ್ತೇವೆ. ನೀವು ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಪಾವತಿ ವಿಧಾನಗಳನ್ನು ಸೇರಿಸಬಹುದು ಅಥವಾ ಬದಲಾಯಿಸಬಹುದು.';

  @override
  String get helpSupportFaqQ3 => 'ನನ್ನ ಖಾತೆಯನ್ನು ಹೇಗೆ ಪರಿಶೀಲಿಸಿಕೊಳ್ಳಬೇಕು?';

  @override
  String get helpSupportFaqA3 =>
      'ನಿಮ್ಮ profile ಅನ್ನು ಪೂರ್ಣಗೊಳಿಸಿ ಮತ್ತು ಫೋನ್ ಸಂಖ್ಯೆಯನ್ನು ಸೇರಿಸಿ. ನಿಮ್ಮ ಗುರುತನ್ನು ಪರಿಶೀಲಿಸಲು ನಾವು ಪರಿಶೀಲನೆ code ಅಥವಾ ಲಿಂಕ್ ಅನ್ನು ಕಳುಹಿಸಬಹುದು.';

  @override
  String get helpSupportFaqQ4 => 'ನಾನು ಬುಕಿಂಗ್ ರದ್ದುಗೊಳಿಸಬಹುದೇ?';

  @override
  String get helpSupportFaqA4 =>
      'ಹೌದು. ಬುಕಿಂಗ್ ತೆರೆದು ನಿಗದಿತ ಸಮಯದ ಮೊದಲು \"ರದ್ದುಮಾಡಿ\" ಬಳಸಿ. ಮರುಪಾವತಿ ನಮ್ಮ ರದ್ದತಿ ನೀತಿಯಂತೆ ಆಗುತ್ತದೆ.';

  @override
  String get reportProblemIssueTitleLabel => 'ಇಶ್ಯೂ ಶೀರ್ಷಿಕೆ';

  @override
  String get reportProblemIssueTitleHint =>
      'ಉದಾ: ಬುಕಿಂಗ್ ಖಚಿತಪಡಿಸಲು ಆಗುತ್ತಿಲ್ಲ';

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
  String get reportProblemUploadMoreButtonTitle =>
      'ಇನ್ನಷ್ಟು ಚಿತ್ರಗಳು ಅಥವಾ ವೀಡಿಯೊಗಳನ್ನು ಸೇರಿಸಿ';

  @override
  String reportProblemAttachmentsSelected(int current, int max) {
    return '$current/$max ಆಯ್ಕೆಮಾಡಲಾಗಿದೆ';
  }

  @override
  String get reportProblemVideoAttachment => 'ವೀಡಿಯೊ ಅಟ್ಯಾಚ್‌ಮೆಂಟ್';

  @override
  String get reportProblemImageAttachment => 'ಚಿತ್ರ ಅಟ್ಯಾಚ್‌ಮೆಂಟ್';

  @override
  String get reportProblemUploadButtonSubtitle =>
      'ಗರಿಷ್ಠ 3 ಫೈಲುಗಳು (ಪ್ರತಿ 100MB ವರೆಗೆ)';

  @override
  String get reportProblemSubmitButton => 'ಸಬ್ಮಿಟ್';

  @override
  String get customerReviews => 'ಗ್ರಾಹಕ ರಿವ್ಯೂ';

  @override
  String get selectedDate => 'ಆಯ್ಕೆಮಾಡಿದ ದಿನಾಂಕ';

  @override
  String get quotesFilterAll => 'ಎಲ್ಲಾ';

  @override
  String get quotesFilterPending => 'ಬಾಕಿ ಇದೆ';

  @override
  String get quotesFilterRejected => 'ತಿರಸ್ಕರಿಸಲಾಗಿದೆ';

  @override
  String get quotesConfirmCancel => 'ರದ್ದತಿಯನ್ನು ಖಚಿತಪಡಿಸಿ';

  @override
  String get quotesViewDetails => 'Details ವೀಕ್ಷಿಸಿ';

  @override
  String get quotesCancelling => 'ರದ್ದುಗೊಳಿಸಲಾಗುತ್ತಿದೆ...';

  @override
  String get quotesStatusPending => 'ಬಾಕಿ ಇದೆ';

  @override
  String get quotesStatusAccepted => 'ಅಂಗೀಕರಿಸಲಾಗಿದೆ';

  @override
  String get quotesStatusRejected => 'ತಿರಸ್ಕರಿಸಲಾಗಿದೆ';

  @override
  String get quotesStatusWithdrawn => 'ಹಿಂಪಡೆಯಲಾಗಿದೆ';

  @override
  String get quotesStatusUnknown => 'ಅಜ್ಞಾತ';

  @override
  String quoteDetailsSubmittedAt(String time) {
    return '$time ಹಿಂದೆ ಸಲ್ಲಿಸಲಾಗಿದೆ';
  }

  @override
  String get quoteDetailsChatWithClient => 'ಕ್ಲೈಂಟ್ ಜೊತೆಗೆ ಚಾಟ್';

  @override
  String get quoterLabel => 'ಪ್ರೊ';

  @override
  String get chatAction => 'ಚಾಟ್';

  @override
  String get quoteAmountLabel => 'ಮೊತ್ತ (INR)';

  @override
  String get quotePitchLabel => 'ಪಿಚ್ (ಐಚ್ಛಿಕ)';

  @override
  String get enterValidAmount => 'ಮಾನ್ಯವಾದ ಮೊತ್ತವನ್ನು ನಮೂದಿಸಿ';

  @override
  String get pitchTooLong => 'ಪಿಚ್ ತುಂಬಾ ಉದ್ದವಾಗಿದೆ';

  @override
  String get quotesQuotaUnavailable => 'ಕೋಟಾ unavailable';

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
  String get editPostLabel => 'ಪೋಸ್ಟ್ ಸಂಪಾದಿಸಿ';

  @override
  String get deletePostLabel => 'ಅಳಿಸಿ';

  @override
  String get deleteVideoTitle => 'ವೀಡಿಯೊ ಅಳಿಸಿ';

  @override
  String get deleteVideoConfirmation =>
      'ನೀವು ಖಚಿತವಾಗಿ ಈ ವೀಡಿಯೊವನ್ನು ಅಳಿಸಲು ಬಯಸುವಿರಾ? ಈ ಕ್ರಮವನ್ನು ಬದಲಾಯಿಸಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String get notInterestedInPost => 'ಇದರಲ್ಲಿ ಆಸಕ್ತಿ ಇಲ್ಲ ಪೋಸ್ಟ್';

  @override
  String get reportLabel => 'ವರದಿ';

  @override
  String get interestedInPost => 'ಇದರಲ್ಲಿ ಆಸಕ್ತಿ ಇದೆ ಪೋಸ್ಟ್';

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
  String get searchHint => 'ಹುಡುಕು';

  @override
  String get copyLinkLabel => 'ಲಿಂಕ್ ಕಾಪಿ ಮಾಡಿ';

  @override
  String get whatsappLabel => 'WhatsApp';

  @override
  String get smsLabel => 'SMS';

  @override
  String get facebookLabel => 'ಫೇಸ್ಬುಕ್';

  @override
  String get threadsLabel => 'ಎಳೆಗಳು';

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
      other: '$count replies',
      one: '1 reply',
    );
    return 'View $_temp0';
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
  String get alertTitleNewMessage => 'ಹೊಸ Message';

  @override
  String get alertTitleVideoReady => 'ವೀಡಿಯೊ ಸಿದ್ಧವಾಗಿದೆ';

  @override
  String get alertTitleMilestone => 'ಮೈಲಿಗಲ್ಲು';

  @override
  String get alertTitleAlert => 'ಎಚ್ಚರಿಕೆ';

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
  String get alertTailSharedYourVideo => 'ನಿಮ್ಮ ವಿಡಿಯೋವನ್ನು ಹಂಚಿಕೊಂಡಿದ್ದಾರೆ';

  @override
  String get alertQuoteAccepted => 'ಅಂಗೀಕರಿಸಲಾಗಿದೆ';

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
  String get alertActionProfile => 'Profile';

  @override
  String get alertActionDefault => 'ಕ್ರಿಯೆ';

  @override
  String get alertActionMessage => 'Message';

  @override
  String get alertActionFollowBack => 'ಮರಳಿ ಅನುಸರಿಸಿ';

  @override
  String get viewQuoteQuotedPrice => 'ಕ್ವೋಟ್ ಮಾಡಿದ ಬೆಲೆ';

  @override
  String get viewQuoteWithdrawn => 'ಹಿಂತೆಗೆದುಕೊಳ್ಳಲಾಗಿದೆ';

  @override
  String get chatUnknownUser => 'ಅಜ್ಞಾತ';

  @override
  String get chatPeerUnknown => 'ಚಾಟ್';

  @override
  String get chatPeerLoadFailed => 'profile ಅನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ';

  @override
  String get chatPeerOnline => 'ಆನ್‌ಲೈನ್';

  @override
  String chatPeerLastSeen(String time) {
    return 'ಕೊನೆಯ ಬಾರಿ ಕಂಡಿದ್ದು $time';
  }

  @override
  String get searchPeopleOrServices => 'ಜನರು ಅಥವಾ ಸೇವೆಗಳನ್ನು ಹುಡುಕಿ...';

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
    return '$count ಪೋಸ್ಟ್';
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
  String get tryAgain => 'Again ಪ್ರಯತ್ನಿಸಿ';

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
      'ViHi ನಿಮ್ಮನ್ನು message, ಬುಕಿಂಗ್ ಮತ್ತು ನಿಮಗೆ ಮುಖ್ಯವಾದ ಚಟುವಟಿಕೆಗಳ ಬಗ್ಗೆ ಅಪ್‌ಡೇಟ್ ಆಗಿರಿಸಲು notification ಬಳಸುತ್ತದೆ.';

  @override
  String get permissionNotificationPrimerFooter =>
      'ಗೌಪ್ಯತೆ ಮೊದಲು: ಇದನ್ನು ನೀವು ಯಾವಾಗ ಬೇಕಾದರೂ ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಬದಲಾಯಿಸಬಹುದು.';

  @override
  String get permissionMicrophonePrimerMessage =>
      'ನೀವು ವಾಯ್ಸ್‌ಓವರ್‌ಗಳು ಅಥವಾ ವೀಡಿಯೊಗಳನ್ನು ಧ್ವನಿಯೊಂದಿಗೆ ರೆಕಾರ್ಡ್ ಮಾಡಿದಾಗ ViHi ನಿಮ್ಮ ಮೈಕ್ರೊಫೋನ್ ಅನ್ನು ಬಳಸುತ್ತದೆ.';

  @override
  String get permissionMicrophonePrimerFooter =>
      'ಗೌಪ್ಯತೆ ಮೊದಲು: ನೀವು ದಾಖಲಿಸಲು ಆಯ್ಕೆ ಮಾಡಿದಾಗ ಮಾತ್ರ ಧ್ವನಿ ದಾಖಲಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get permissionPhotosPrimerMessage =>
      'ViHi ನಿಮ್ಮ ಫೋಟೋ ಲೈಬ್ರರಿಯನ್ನು ಬಳಸುತ್ತದೆ ಆದ್ದರಿಂದ ನೀವು ವಿಷಯವನ್ನು ಹಂಚಿಕೊಳ್ಳಲು ಅಥವಾ ನವೀಕರಿಸಲು ಆಯ್ಕೆಮಾಡಿದಾಗ ನೀವು ಫೋಟೋಗಳು ಮತ್ತು ವೀಡಿಯೊಗಳನ್ನು ಬ್ರೌಸ್ ಮಾಡಬಹುದು.';

  @override
  String get permissionCameraPrimerMessage =>
      'ViHi ನಿಮ್ಮ ಕ್ಯಾಮರಾವನ್ನು ಬಳಸುತ್ತದೆ ಆದ್ದರಿಂದ ನೀವು ವಿಷಯವನ್ನು ರಚಿಸಲು ಆಯ್ಕೆ ಮಾಡಿದಾಗ ನೀವು ಫೋಟೋಗಳು ಮತ್ತು ವೀಡಿಯೊಗಳನ್ನು ಸೆರೆಹಿಡಿಯಬಹುದು.';

  @override
  String get permissionLocationTitle => 'ಸ್ಥಳ ಪ್ರವೇಶ';

  @override
  String get permissionLocationPrimerMessage =>
      'ViHi ನಿಮ್ಮ ಸ್ಥಳವನ್ನು ಪೋಸ್ಟ್ ಅನ್ನು ಟ್ಯಾಗ್ ಮಾಡಲು, ಹತ್ತಿರದ ಹೊಂದಾಣಿಕೆಗಳನ್ನು ಸುಧಾರಿಸಲು ಮತ್ತು ನೀವು ಅವುಗಳನ್ನು ಬಳಸುವಾಗ ಸ್ಥಳ-ಆಧಾರಿತ ವೈಶಿಷ್ಟ್ಯಗಳನ್ನು ಬೆಂಬಲಿಸಲು ಬಳಸುತ್ತದೆ.';

  @override
  String get permissionMicrophoneBlockedTitle => 'ಮೈಕ್ರೋಫೋನ್ ನಿಷ್ಕ್ರಿಯಗೊಂಡಿದೆ';

  @override
  String get permissionMicrophoneBlockedMessage =>
      'ಮೈಕ್ರೊಫೋನ್ ಪ್ರವೇಶವನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ. ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಿರಿ, ViHi ಗಾಗಿ ಮೈಕ್ರೊಫೋನ್ ಅನ್ನು ಅನುಮತಿಸಿ, ನಂತರ ಆಡಿಯೊವನ್ನು ರೆಕಾರ್ಡ್ ಮಾಡಲು ಇಲ್ಲಿಗೆ ಹಿಂತಿರುಗಿ.';

  @override
  String get permissionMicrophoneRequired =>
      'ಧ್ವನಿ ದಾಖಲಿಸಲು ಮೈಕ್ರೋಫೋನ್ ಪ್ರವೇಶ ಅಗತ್ಯವಿದೆ.';

  @override
  String get mediaPickerPermissionMessage =>
      'ViHi ನಿಮ್ಮ ಫೋಟೋ ಲೈಬ್ರರಿಯನ್ನು ಬಳಸುತ್ತದೆ ಆದ್ದರಿಂದ ನೀವು ಫೋಟೋಗಳು ಮತ್ತು ವೀಡಿಯೊಗಳನ್ನು ಬ್ರೌಸ್ ಮಾಡಬಹುದು.';

  @override
  String get mediaPickerPermissionBlockedMessage =>
      'ಫೋಟೋ ಪ್ರವೇಶವನ್ನು ಆಫ್ ಮಾಡಲಾಗಿದೆ. ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಿರಿ, ViHi ಗಾಗಿ ಫೋಟೋಗಳನ್ನು ಅನುಮತಿಸಿ, ನಂತರ ನಿಮ್ಮ ಲೈಬ್ರರಿಯನ್ನು ಬ್ರೌಸ್ ಮಾಡಲು ಇಲ್ಲಿಗೆ ಹಿಂತಿರುಗಿ.';

  @override
  String get mediaPickerNoAlbumsFound => 'ಯಾವುದೇ ಆಲ್ಬಂಗಳು ಸಿಕ್ಕಿಲ್ಲ.';

  @override
  String get cameraScreenPermissionMessage =>
      'ViHi ನಿಮ್ಮ ಕ್ಯಾಮರಾವನ್ನು ಬಳಸುತ್ತದೆ ಆದ್ದರಿಂದ ನೀವು ViHi ನಲ್ಲಿ ಫೋಟೋಗಳು ಮತ್ತು ವೀಡಿಯೊಗಳನ್ನು ಸೆರೆಹಿಡಿಯಬಹುದು.';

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
      'ಪೋಸ್ಟ್ ರಚಿಸಲು ಮತ್ತು AI ವಿಶ್ಲೇಷಣೆಯನ್ನು ಚಲಾಯಿಸಲು ಸ್ಥಳ ಪ್ರವೇಶದ ಅಗತ್ಯವಿದೆ.';

  @override
  String get createPostInProgressMessage =>
      'ಪ್ರಸ್ತುತ ಪೋಸ್ಟ್ ಮುಗಿಸಲು ದಯವಿಟ್ಟು wait.';

  @override
  String get createPostDialogTitle => 'ನೀವು ಏನು ಬಯಸುತ್ತೀರಿ\nಪೋಸ್ಟ್?';

  @override
  String get createPostNormalOptionTitle => 'ವೀಡಿಯೊ ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String get createPostNormalOptionSubtitle =>
      'ಅಪ್‌ಡೇಟ್, ಕೆಲಸದ ಮಾದರಿ, ಸಲಹೆ ಅಥವಾ ಸಾಮಾನ್ಯ ವೀಡಿಯೊ ಪೋಸ್ಟ್ ಮಾಡಿ.';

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
  String get alertGenericSharedYourVideo => 'ನಿಮ್ಮ ವಿಡಿಯೋವನ್ನು ಹಂಚಿಕೊಳ್ಳಲಾಗಿದೆ';

  @override
  String chatBlockTitle(String username) {
    return '$username ಅವರನ್ನು ಬ್ಲಾಕ್ ಮಾಡಬೇಕೆ?';
  }

  @override
  String get chatBlockDescription =>
      'ಅವರಿಗೆ message ನಿಮಗೆ, ಕರೆ ಮಾಡಲು ಅಥವಾ ನಿಮ್ಮ profile ಅನ್ನು ಚಾಟ್ ರಲ್ಲಿ ಹುಡುಕಲು ಸಾಧ್ಯವಾಗುವುದಿಲ್ಲ.';

  @override
  String get chatAlsoReportLabel => 'ಒಟ್ಟಿಗೆ ವರದಿ ಮಾಡಿ';

  @override
  String get chatAlsoReportMessage =>
      'ವರದಿಯನ್ನು ಕಳುಹಿಸಿ ಇದರಿಂದ ನಮ್ಮ ತಂಡವು ರಿವ್ಯೂ ಈ ಖಾತೆಯನ್ನು ಮಾಡಬಹುದು.';

  @override
  String chatAlsoBlockLabel(String username) {
    return '$username ಅವರನ್ನು ಕೂಡ ಬ್ಲಾಕ್ ಮಾಡಿ';
  }

  @override
  String get chatAlsoBlockMessage =>
      'ಅವರು ViHi ನಲ್ಲಿ again ನಿಮ್ಮನ್ನು ಸಂಪರ್ಕಿಸಲು ಸಾಧ್ಯವಾಗುವುದಿಲ್ಲ.';

  @override
  String get chatReportAndBlock => 'ವರದಿ ಮಾಡಿ ಮತ್ತು ಬ್ಲಾಕ್ ಮಾಡಿ';

  @override
  String get chatBlockRestrictedByActiveBooking =>
      'ನಿಮ್ಮಿಬ್ಬರ ನಡುವೆ ಸಕ್ರಿಯ ಬುಕಿಂಗ್ ಇರುವಾಗ ಈ ಬಳಕೆದಾರರನ್ನು block ಮಾಡಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String get seeOriginal => 'ಮೂಲವನ್ನು ನೋಡಿ';

  @override
  String get seeTranslated => 'ಅನುವಾದಿಸಲಾಗಿದೆ ನೋಡಿ';

  @override
  String get identityVerificationTitle => 'ಗುರುತಿನ ಪರಿಶೀಲನೆ';

  @override
  String get verificationStatusVerified => 'ಪರಿಶೀಲಿಸಲಾಗಿದೆ';

  @override
  String get verificationStatusFailed => 'Failed';

  @override
  String get verificationStatusInProgress => 'ಪ್ರಗತಿಯಲ್ಲಿದೆ';

  @override
  String get verificationStatusReviewing => 'Reviewing';

  @override
  String get verificationStatusExpired => 'ಅವಧಿ ಮೀರಿದೆ';

  @override
  String get verificationStatusRevoked => 'ಹಿಂಪಡೆಯಲಾಗಿದೆ';

  @override
  String get verificationStatusNotStarted => 'ಆರಂಭಿಸಿಲ್ಲ';

  @override
  String get verificationStatusPreparing => 'ತಯಾರಾಗುತ್ತಿದೆ';

  @override
  String get verificationStatusReady => 'ಸಿದ್ಧವಾಗಿದೆ';

  @override
  String get verificationStatusCheckingResult =>
      'ಫಲಿತಾಂಶವನ್ನು ಪರಿಶೀಲಿಸಲಾಗುತ್ತಿದೆ';

  @override
  String get verificationStatusChecking => 'ಪರಿಶೀಲಿಸಲಾಗುತ್ತಿದೆ';

  @override
  String get verificationStatusDigiLocker => 'DigiLocker';

  @override
  String get verifyNow => 'ಈಗ ಪರಿಶೀಲಿಸಿ';

  @override
  String get agreeAndStart => 'ಒಪ್ಪಿಕೊಳ್ಳಿ ಮತ್ತು ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get verificationCancelled => 'ಪರಿಶೀಲನೆಯನ್ನು ರದ್ದುಗೊಳಿಸಲಾಗಿದೆ.';

  @override
  String get verificationTimedOut =>
      'ಪರಿಶೀಲನೆ ಸಮಯಕ್ಕೆ ಮುಗಿದಿಲ್ಲ. ದಯವಿಟ್ಟು ನಿಮ್ಮ ಸಂಪರ್ಕವನ್ನು ಪರಿಶೀಲಿಸಿ ಮತ್ತು again ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get verificationFailedTitle => 'ಪರಿಶೀಲನೆ failed';

  @override
  String get identitySelfieVerificationTitle => 'ಸೆಲ್ಫಿ ಪರಿಶೀಲನೆ';

  @override
  String get identityRetryAfterCooldown => 'ಕೂಲ್‌ಡೌನ್ ನಂತರ again ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get identityVerifySelfie => 'ಸೆಲ್ಫಿ ಪರಿಶೀಲಿಸಿ';

  @override
  String get identityAadhaarVerificationTitle => 'Aadhaar ಪರಿಶೀಲನೆ';

  @override
  String get identityCompleteSelfieFirst =>
      'ಮೊದಲು ಸೆಲ್ಫಿ ಪರಿಶೀಲನೆಯನ್ನು ಪೂರ್ಣಗೊಳಿಸಿ.';

  @override
  String get identityVerifyAadhaar => 'ಪರಿಶೀಲಿಸಿ Aadhaar';

  @override
  String get identityRequiredBadge => 'ಅಗತ್ಯವಿದೆ';

  @override
  String get identityOverviewVerifiedTitle =>
      'ಪರಿಶೀಲಿಸಲಾಗಿದೆ ಮತ್ತು ಸಿದ್ಧವಾಗಿದೆ';

  @override
  String get identityOverviewVerifiedMessage =>
      'ನಿಮ್ಮ ಗುರುತಿನ ಪರಿಶೀಲನೆಗಳು ಪೂರ್ಣಗೊಂಡಿವೆ. ನಿಮ್ಮ profile ಪರಿಶೀಲಿಸಿದ ಬ್ಯಾಡ್ಜ್ ಅನ್ನು ತೋರಿಸಬಹುದು.';

  @override
  String get identityOverviewAadhaarProcessingTitle =>
      'Aadhaar ಪರಿಶೀಲನೆ ಪ್ರಗತಿಯಲ್ಲಿದೆ';

  @override
  String get identityOverviewAadhaarProcessingMessage =>
      'ನಿಮ್ಮ Aadhaar ಪರಿಶೀಲನೆ ಫಲಿತಾಂಶವನ್ನು ನಾವು ಪರಿಶೀಲಿಸುತ್ತಿದ್ದೇವೆ.';

  @override
  String get identityOverviewAadhaarFailedTitle => 'Aadhaar ಪರಿಶೀಲನೆ failed';

  @override
  String get identityOverviewAadhaarRequiredTitle =>
      'Aadhaar ಪರಿಶೀಲನೆ ಅಗತ್ಯವಿದೆ';

  @override
  String get identityOverviewSelfieProcessingTitle =>
      'ಸೆಲ್ಫಿ ಪರಿಶೀಲನೆ ಪ್ರಗತಿಯಲ್ಲಿದೆ';

  @override
  String get identityOverviewSelfieProcessingMessage =>
      'ನಿಮ್ಮ ಸೆಲ್ಫಿ ಪರಿಶೀಲನೆ ಫಲಿತಾಂಶವನ್ನು ನಾವು ಪರಿಶೀಲಿಸುತ್ತಿದ್ದೇವೆ.';

  @override
  String get identityOverviewSelfieCooldownTitle =>
      'ಸೆಲ್ಫಿ ಮರುಪ್ರಯತ್ನ ಕೂಲ್‌ಡೌನ್';

  @override
  String get identityOverviewSelfieCooldownMessage =>
      'ಸೆಲ್ಫಿ ಪರಿಶೀಲನೆಯನ್ನು ಪ್ರಯತ್ನಿಸುವ ಮೊದಲು ದಯವಿಟ್ಟು wait again.';

  @override
  String get identityOverviewSelfieFailedTitle => 'ಸೆಲ್ಫಿ ಪರಿಶೀಲನೆ failed';

  @override
  String get identityOverviewSelfieFailedMessage =>
      'ಮುಂದುವರೆಯಲು again ಸೆಲ್ಫಿ ಚೆಕ್ ಅನ್ನು ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get identitySelfieVerifiedSubtitle => 'ಸೆಲ್ಫಿ ಪರಿಶೀಲನೆ ಪೂರ್ಣಗೊಂಡಿದೆ.';

  @override
  String get identitySelfieCheckingSubtitle =>
      'ನಿಮ್ಮ ಸೆಲ್ಫಿ ಪರಿಶೀಲನೆಯನ್ನು ಪರಿಶೀಲಿಸಲಾಗುತ್ತಿದೆ.';

  @override
  String get identitySelfieCooldownSubtitle =>
      'ಕೂಲ್‌ಡೌನ್ ನಂತರ ನೀವು ಸೆಲ್ಫಿ ಪರಿಶೀಲನೆಯನ್ನು ಮರುಪ್ರಯತ್ನಿಸಬಹುದು.';

  @override
  String get identitySelfieFailedSubtitle =>
      'ಸೆಲ್ಫಿ ಪರಿಶೀಲನೆಗೆ ಮತ್ತೊಂದು ಪ್ರಯತ್ನದ ಅಗತ್ಯವಿದೆ.';

  @override
  String get identityAadhaarVerifiedSubtitle =>
      'Aadhaar ಪರಿಶೀಲನೆ ಪೂರ್ಣಗೊಂಡಿದೆ.';

  @override
  String get identityAadhaarCheckingSubtitle =>
      'ನಿಮ್ಮ Aadhaar ಪರಿಶೀಲನೆಯನ್ನು ಪರಿಶೀಲಿಸಲಾಗುತ್ತಿದೆ.';

  @override
  String get identityAadhaarFailedSubtitle =>
      'Aadhaar ಪರಿಶೀಲನೆಗೆ ಮತ್ತೊಂದು ಪ್ರಯತ್ನದ ಅಗತ್ಯವಿದೆ.';

  @override
  String get identityAadhaarLockedSubtitle =>
      'Aadhaar ಮೊದಲು ಸೆಲ್ಫಿ ಪರಿಶೀಲನೆಯನ್ನು ಪೂರ್ಣಗೊಳಿಸಿ.';

  @override
  String get identityAadhaarMilestoneTitle => 'Aadhaar ಮೈಲಿಗಲ್ಲು';

  @override
  String get identityAadhaarMilestoneVerified => 'Aadhaar ಪರಿಶೀಲಿಸಲಾಗಿದೆ';

  @override
  String get identityAadhaarMilestoneRequiredNow => 'Aadhaar ಈಗ ಅಗತ್ಯವಿದೆ';

  @override
  String get identityAadhaarMilestoneNoServices =>
      'ಯಾವುದೇ ಸೇವೆ ಇನ್ನೂ ಪೂರ್ಣಗೊಂಡಿಲ್ಲ';

  @override
  String get identityAadhaarMilestoneVerifiedDescription =>
      'ನಿಮ್ಮ Aadhaar ಪರಿಶೀಲನೆ ಪೂರ್ಣಗೊಂಡಿದೆ.';

  @override
  String get selfieStageCheckingVideo => 'ವೀಡಿಯೊವನ್ನು ಪರಿಶೀಲಿಸಲಾಗುತ್ತಿದೆ';

  @override
  String get selfieProcessingAsyncMessage =>
      'ನಿಮ್ಮ ಸೆಲ್ಫಿ ಪರಿಶೀಲನೆಯನ್ನು ನಾವು ಪ್ರಕ್ರಿಯೆಗೊಳಿಸುವಾಗ ನೀವು ಈ ಪರದೆಯನ್ನು ತೊರೆಯಬಹುದು.';

  @override
  String get selfieStageUploadingSecurely =>
      'ಸುರಕ್ಷಿತವಾಗಿ ಅಪ್‌ಲೋಡ್ ಮಾಡಲಾಗುತ್ತಿದೆ';

  @override
  String get selfieStageRecordingChallenge => 'ಸೆಲ್ಫಿ ರೆಕಾರ್ಡಿಂಗ್';

  @override
  String get selfieStageCheckingFace => 'ಮುಖ ಪರಿಶೀಲಿಸಲಾಗುತ್ತಿದೆ';

  @override
  String get selfiePreparingTitle => 'ಪರಿಶೀಲನೆಯನ್ನು ಸಿದ್ಧಪಡಿಸಲಾಗುತ್ತಿದೆ';

  @override
  String get selfiePreparingMessage =>
      'ಅನುಮತಿಗಳು, ಸ್ಥಳ ಮತ್ತು ಸುರಕ್ಷಿತ ಅಪ್‌ಲೋಡ್ ಗುರಿಗಳನ್ನು ಪರಿಶೀಲಿಸಲಾಗುತ್ತಿದೆ.';

  @override
  String get selfieCheckingFaceMessage =>
      'ನಾವು ರೆಕಾರ್ಡಿಂಗ್ ಸಿದ್ಧಪಡಿಸುವಾಗ ನಿಮ್ಮ ಮುಖವನ್ನು ಸ್ಪಷ್ಟವಾಗಿ ಕಾಣುವಂತೆ ಇರಿಸಿಕೊಳ್ಳಿ.';

  @override
  String selfieUploadingMessage(int percent) {
    return 'ಸೆಲ್ಫಿ ಕಲಾಕೃತಿಗಳನ್ನು ಅಪ್‌ಲೋಡ್ ಮಾಡಲಾಗುತ್ತಿದೆ. $percent%';
  }

  @override
  String selfieProcessingMessage(int attempt) {
    return 'AI ಪರಿಶೀಲನೆಯು ನಿಮ್ಮ ಸೆಲ್ಫಿ ವೀಡಿಯೊವನ್ನು ಪರಿಶೀಲಿಸುತ್ತಿದೆ. ಪ್ರಯತ್ನ $attempt.';
  }

  @override
  String get selfieVerifiedTitle => 'ಸೆಲ್ಫಿ ಪರಿಶೀಲಿಸಲಾಗಿದೆ';

  @override
  String get selfieVerifiedMessage =>
      'ನಿಮ್ಮ selfie ಪರಿಶೀಲನೆ ಆಗಿದೆ - ಪ್ರೊ ಆಗಿ ಲೈವ್ ಆಗಲು ಇನ್ನೊಂದು ಹೆಜ್ಜೆ ಹತ್ತಿರ.';

  @override
  String get selfieFailedMessage =>
      'ಸೆಲ್ಫಿ ಚೆಕ್ ಪಾಸ್ ಆಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಉತ್ತಮ ಬೆಳಕಿನಲ್ಲಿ again ಅನ್ನು ರೆಕಾರ್ಡ್ ಮಾಡಿ.';

  @override
  String get selfieRecordVideo => 'ಸೆಲ್ಫಿ ವಿಡಿಯೋ ರೆಕಾರ್ಡ್ ಮಾಡಿ';

  @override
  String get selfieKeepFaceCentered => 'ನಿಮ್ಮ ಮುಖವನ್ನು ಮಧ್ಯದಲ್ಲಿ ಇರಿಸಿ';

  @override
  String get selfieCameraPermissionRequired =>
      'ಸೆಲ್ಫಿ ಪರಿಶೀಲನೆಗಾಗಿ ಕ್ಯಾಮರಾ ಅನುಮತಿ ಅಗತ್ಯವಿದೆ.';

  @override
  String get selfieCouldNotStart =>
      'ಸೆಲ್ಫಿ ಪರಿಶೀಲನೆಯನ್ನು ಪ್ರಾರಂಭಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get selfieLocationPermissionRequired =>
      'ಸೆಲ್ಫಿ ಪರಿಶೀಲನೆಗೆ ಸ್ಥಳದ ಅನುಮತಿ ಅಗತ್ಯವಿದೆ.';

  @override
  String get selfieNoCameraAvailable =>
      'ಈ ಸಾಧನದಲ್ಲಿ ಯಾವುದೇ ಕ್ಯಾಮರಾ available ಇಲ್ಲ.';

  @override
  String get selfieOneFaceRequired =>
      'ದಯವಿಟ್ಟು ಒಂದು ಮುಖವನ್ನು ಸ್ಪಷ್ಟವಾಗಿ ಗೋಚರಿಸುವಂತೆ ಇರಿಸಿ, ನಂತರ again ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get selfieVideoTooShort =>
      'ಸೆಲ್ಫಿ ವೀಡಿಯೊ ತುಂಬಾ ಚಿಕ್ಕದಾಗಿದೆ. ದಯವಿಟ್ಟು again ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get selfieRecordingInterrupted =>
      'ರೆಕಾರ್ಡಿಂಗ್ ಅಡಚಣೆಯಾಯಿತು. ದಯವಿಟ್ಟು again ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get selfieVideoNotRecorded => 'ಸೆಲ್ಫಿ ವಿಡಿಯೋ ರೆಕಾರ್ಡ್ ಮಾಡಲಾಗಲಿಲ್ಲ.';

  @override
  String get selfieVideoUploadTargetMissing =>
      'ಸೆಲ್ಫಿ ವೀಡಿಯೊ ಅಪ್‌ಲೋಡ್ ಗುರಿ ಕಾಣೆಯಾಗಿದೆ.';

  @override
  String get selfieImageUploadFailed => 'ಚಿತ್ರ ಅಪ್‌ಲೋಡ್ failed.';

  @override
  String get selfieVideoUploadFailed => 'ವೀಡಿಯೊ ಅಪ್‌ಲೋಡ್ failed.';

  @override
  String get selfieCouldNotSubmit => 'ಸೆಲ್ಫಿ ಪರಿಶೀಲನೆಯನ್ನು ಸಲ್ಲಿಸಲಾಗಲಿಲ್ಲ.';

  @override
  String get selfieChecklistFrontCamera => 'ಮುಂಭಾಗದ ಕ್ಯಾಮರಾ ಸೆಲ್ಫಿ ವಿಡಿಯೋ';

  @override
  String get selfieChecklistOneFace => 'ಉತ್ತಮ ಬೆಳಕಿನಲ್ಲಿ ಒಂದು ಸ್ಪಷ್ಟವಾದ ಮುಖ';

  @override
  String get selfieChecklistLocation => 'ಪ್ರಯತ್ನದೊಂದಿಗೆ ಸ್ಥಳವನ್ನು ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get selfieConsentText =>
      'ViHi ಗುರುತಿನ ಪರಿಶೀಲನೆಗಾಗಿ ಸೆಲ್ಫಿ ಚಿತ್ರ, ಸೆಲ್ಫಿ ವೀಡಿಯೊ, ಸ್ಥಳೀಯ ಮುಖ ಪತ್ತೆ ಟೆಲಿಮೆಟ್ರಿ ಮತ್ತು ಕ್ಯಾಪ್ಚರ್ ಸ್ಥಳವನ್ನು ರೆಕಾರ್ಡ್ ಮಾಡಲು ಮತ್ತು ಅಪ್‌ಲೋಡ್ ಮಾಡಲು ನಾನು ಸಮ್ಮತಿಸುತ್ತೇನೆ.';

  @override
  String get selfieRecordingAutoStops =>
      'ರೆಕಾರ್ಡಿಂಗ್ ಸ್ವಯಂಚಾಲಿತವಾಗಿ ನಿಲ್ಲುವವರೆಗೆ ನಿಮ್ಮ ಮುಖವನ್ನು ಮಧ್ಯದಲ್ಲಿ ಇರಿಸಿ.';

  @override
  String get selfieDuringRecordingTitle => 'ರೆಕಾರ್ಡಿಂಗ್ ಸಮಯದಲ್ಲಿ';

  @override
  String get selfieStartVerification => 'ಪರಿಶೀಲನೆಯನ್ನು ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get selfiePreparingCamera => 'ಕ್ಯಾಮೆರಾವನ್ನು ಸಿದ್ಧಪಡಿಸಲಾಗುತ್ತಿದೆ';

  @override
  String get selfieInstructionPositionFace => 'ನಿಮ್ಮ ಮುಖವನ್ನು ಇರಿಸಿ';

  @override
  String get selfieInstructionMoveCloser => 'Move ಹತ್ತಿರದಲ್ಲಿದೆ';

  @override
  String get selfieInstructionMoveFarther => 'Move ದೂರ';

  @override
  String get selfieInstructionCenterFace => 'ನಿಮ್ಮ ಮುಖವನ್ನು ಕೇಂದ್ರೀಕರಿಸಿ';

  @override
  String get selfieInstructionLookStraight => 'straight ನೋಡಿ';

  @override
  String get selfieInstructionHoldStill => 'ಇನ್ನೂ ಹಿಡಿದುಕೊಳ್ಳಿ';

  @override
  String get selfieInstructionBlinkOnce => 'ಒಮ್ಮೆ ಕಣ್ಣು ಮಿಟುಕಿಸಿ';

  @override
  String get selfieInstructionRecording => 'ರೆಕಾರ್ಡಿಂಗ್';

  @override
  String get selfiePassiveIntroHelper =>
      'ವೃತ್ತದ ಒಳಗೆ ಒಂದು ಸ್ಪಷ್ಟ ಮುಖವನ್ನು ಇರಿಸಿ. ನಿಮ್ಮ ಮುಖವು ಸ್ಥಿರವಾದ ನಂತರ ನಾವು ಚಿಕ್ಕ ವೀಡಿಯೊವನ್ನು ರೆಕಾರ್ಡ್ ಮಾಡುತ್ತೇವೆ.';

  @override
  String get selfiePassivePositioningHelper =>
      'ವೃತ್ತದ ಒಳಗೆ ಒಂದು ಮುಖವನ್ನು ಉತ್ತಮ ಬೆಳಕಿನಲ್ಲಿ ಇರಿಸಿ.';

  @override
  String get selfiePassiveRecordingHelper =>
      'ನಾವು ಚಿಕ್ಕ ವೀಡಿಯೊವನ್ನು ರೆಕಾರ್ಡ್ ಮಾಡುವಾಗ ಕ್ಯಾಮರಾವನ್ನು ನೋಡುತ್ತಿರಿ.';

  @override
  String get selfieUploadingHelper =>
      'ನಿಮ್ಮ ಸೆಲ್ಫಿ ವೀಡಿಯೊ ಮತ್ತು ಫೋಟೋವನ್ನು ಸುರಕ್ಷಿತವಾಗಿ ಅಪ್‌ಲೋಡ್ ಮಾಡಲಾಗುತ್ತಿದೆ.';

  @override
  String get selfiePositioningTimedOut =>
      'ನಾವು ಸಮಯಕ್ಕೆ ಸ್ಪಷ್ಟವಾದ ಮುಖವನ್ನು ಪಡೆಯಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು again ಅನ್ನು ಉತ್ತಮ ಬೆಳಕಿನಲ್ಲಿ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get selfieMultipleFacesRestart =>
      'ಚೌಕಟ್ಟಿನಲ್ಲಿ ಒಂದು ಮುಖ ಮಾತ್ರ ಇರಬಹುದು. again ನಿಂದ ಪ್ರಾರಂಭವಾಗುತ್ತಿದೆ.';

  @override
  String get selfieFramingLostRestart =>
      'ನಿಮ್ಮ ಮುಖ movಫ್ರೇಮ್‌ನಿಂದ ಹೊರಗಿದೆ. again ನಿಂದ ಪ್ರಾರಂಭವಾಗುತ್ತಿದೆ.';

  @override
  String get selfiePassiveCheckFailed =>
      'ನಮಗೆ ಜೀವಂತಿಕೆಯನ್ನು ಖಚಿತಪಡಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು again ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get selfieImageNotCaptured => 'ಸೆಲ್ಫಿ ಫೋಟೋ ಸೆರೆಹಿಡಿಯಲಾಗಲಿಲ್ಲ.';

  @override
  String get selfieImageUploadTargetMissing =>
      'ಸೆಲ್ಫಿ ಫೋಟೋ ಅಪ್‌ಲೋಡ್ ಗುರಿ ಕಾಣೆಯಾಗಿದೆ.';

  @override
  String get selfiePreviewTitle => 'ಸ್ಥಳೀಯ ಕ್ಯಾಪ್ಚರ್ preview';

  @override
  String get selfiePreviewHelper =>
      'ರಿವ್ಯೂ ಸರ್ವರ್ ಅಪ್‌ಲೋಡ್ ಅನ್ನು ಸಕ್ರಿಯಗೊಳಿಸುವ ಮೊದಲು ರೆಕಾರ್ಡ್ ಮಾಡಿದ ಕ್ಲಿಪ್ ಮತ್ತು ಟೆಲಿಮೆಟ್ರಿ.';

  @override
  String get selfiePreviewLocalOnly =>
      'ತಾತ್ಕಾಲಿಕ ಪರೀಕ್ಷಾ ಮೋಡ್: ಯಾವುದನ್ನೂ ಅಪ್‌ಲೋಡ್ ಮಾಡಲಾಗಿಲ್ಲ ಅಥವಾ ಸಲ್ಲಿಸಲಾಗಿಲ್ಲ.';

  @override
  String get selfiePreviewMetadataTitle => 'ಮೆಟಾಡೇಟಾವನ್ನು ಸೆರೆಹಿಡಿಯಿರಿ';

  @override
  String get selfiePreviewLocalPass => 'ಸ್ಥಳೀಯ ಪಾಸ್';

  @override
  String get selfiePreviewVideoFile => 'ವೀಡಿಯೊ';

  @override
  String get selfiePreviewStillFile => 'ಫೋಟೋ';

  @override
  String get selfiePreviewRetake => 'ರೆಕಾರ್ಡ್ again';

  @override
  String get selfiePreviewYes => 'ಹೌದು';

  @override
  String get selfiePreviewNo => 'ಸಂ';

  @override
  String get governmentIdHeroSubtitle =>
      'Aadhaar ಪರಿಶೀಲನೆ ನಿಮ್ಮ ಗುರುತನ್ನು ಖಚಿತಪಡಿಸುತ್ತದೆ, ಇದರಿಂದ ಕ್ಲೈಂಟ್‌ಗಳು ವಿಶ್ವಾಸದಿಂದ ನಿಮ್ಮನ್ನು ಬುಕ್ ಮಾಡಬಹುದು.';

  @override
  String get aadhaarStartingTitle => 'ಪರಿಶೀಲನೆಯನ್ನು ಪ್ರಾರಂಭಿಸಲಾಗುತ್ತಿದೆ';

  @override
  String get aadhaarStartingMessage =>
      'ಸುರಕ್ಷಿತ DigiLocker ಸೆಶನ್ ಅನ್ನು ರಚಿಸಲಾಗುತ್ತಿದೆ.';

  @override
  String get aadhaarConfirmingTitle => 'ಡಿಜಿಯೊದೊಂದಿಗೆ ದೃಢೀಕರಿಸಲಾಗುತ್ತಿದೆ';

  @override
  String get aadhaarWaitingResult => 'ಅಂತಿಮ ಪರಿಶೀಲನೆ ಫಲಿತಾಂಶಕ್ಕಾಗಿ Waiting.';

  @override
  String get aadhaarStillCheckingResult =>
      'ಅಂತಿಮ ಫಲಿತಾಂಶವನ್ನು ಇನ್ನೂ ಪರಿಶೀಲಿಸಲಾಗುತ್ತಿದೆ.';

  @override
  String get aadhaarVerifiedTitle => 'Aadhaar ಪರಿಶೀಲಿಸಲಾಗಿದೆ';

  @override
  String get aadhaarVerifiedMessage =>
      'ನಿಮ್ಮ profile ಈಗ ಸರ್ಕಾರಕ್ಕೆ ID ಪರಿಶೀಲಿಸಿದ ಬ್ಯಾಡ್ಜ್ ಅನ್ನು ತೋರಿಸಬಹುದು.';

  @override
  String get aadhaarFailedMessage =>
      'ಪರಿಶೀಲನೆಯನ್ನು ಪೂರ್ಣಗೊಳಿಸಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ain ಅನ್ನು DigiLocker ನೊಂದಿಗೆ ಪ್ರಾರಂಭಿಸಿ.';

  @override
  String get aadhaarDigiLockerOnlyTitle => 'DigiLocker ಮಾತ್ರ';

  @override
  String get aadhaarDigiLockerOnlySubtitle =>
      'Aadhaar ಅನ್ನು ನಿಮ್ಮ DigiLocker ಖಾತೆಯ ಮೂಲಕ ಪಡೆಯಲಾಗಿದೆ.';

  @override
  String get aadhaarLimitedStorageTitle => 'ಸೀಮಿತ ಸಂಗ್ರಹಣೆ';

  @override
  String get aadhaarLimitedStorageSubtitle =>
      'ViHi ಫಲಿತಾಂಶವನ್ನು ಸಂಗ್ರಹಿಸುತ್ತದೆ ಮತ್ತು ID ಮೆಟಾಡೇಟಾವನ್ನು ಕಡಿಮೆ ಮಾಡುತ್ತದೆ.';

  @override
  String get aadhaarLocationCapturedTitle => 'ಸ್ಥಳವನ್ನು ಸೆರೆಹಿಡಿಯಲಾಗಿದೆ';

  @override
  String get aadhaarLocationCapturedSubtitle =>
      'ಈ ಪರಿಶೀಲನೆ ಪ್ರಯತ್ನಕ್ಕೆ ಸ್ಥಳವನ್ನು ಲಗತ್ತಿಸಲಾಗಿದೆ.';

  @override
  String get aadhaarConsentText =>
      'Digio ಬಳಸಿಕೊಂಡು DigiLocker ಮೂಲಕ ನನ್ನ Aadhaar ಅನ್ನು ಪರಿಶೀಲಿಸಲು ನಾನು ಸಮ್ಮತಿಸುತ್ತೇನೆ ಮತ್ತು ಪರಿಶೀಲನೆ ಫಲಿತಾಂಶವನ್ನು ಸಂಗ್ರಹಿಸಲು ViHi ಅನ್ನು ಅನುಮತಿಸುತ್ತೇನೆ ಮತ್ತು ವಂಚನೆ ತಡೆಗಟ್ಟುವಿಕೆಗಾಗಿ ಡಾಕ್ಯುಮೆಂಟ್ ಮೆಟಾಡೇಟಾವನ್ನು ಕಡಿಮೆ ಮಾಡಿದ್ದೇನೆ.';

  @override
  String get aadhaarLoadingDigiLockerTitle => 'ಲೋಡ್ ಆಗುತ್ತಿದೆ DigiLocker';

  @override
  String get aadhaarLoadingDigiLockerMessage =>
      'ಸುರಕ್ಷಿತ ಪರಿಶೀಲನೆ ಪರದೆಯನ್ನು ತೆರೆಯಲಾಗುತ್ತಿದೆ.';

  @override
  String get aadhaarCompletedVerification => 'ನಾನು ಪರಿಶೀಲನೆಯನ್ನು ಪೂರ್ಣಗೊಳಿಸಿದೆ';

  @override
  String get aadhaarCouldNotStart => 'Aadhaar ಪರಿಶೀಲನೆಯನ್ನು ಪ್ರಾರಂಭಿಸಲಾಗಲಿಲ್ಲ.';

  @override
  String get aadhaarDigiLockerLoadFailed =>
      'DigiLocker ಅನ್ನು ಲೋಡ್ ಮಾಡಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ನಿಮ್ಮ ಸಂಪರ್ಕವನ್ನು ಪರಿಶೀಲಿಸಿ ಮತ್ತು again ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get aadhaarLocationPermissionRequired =>
      'Aadhaar ಪರಿಶೀಲನೆಗಾಗಿ ಸ್ಥಳ ಅನುಮತಿ ಅಗತ್ಯವಿದೆ.';

  @override
  String get aadhaarAttemptUnavailable =>
      'Aadhaar ಪರಿಶೀಲನೆ ಪ್ರಯತ್ನ unavailable ಆಗಿದೆ.';

  @override
  String get aadhaarNotApproved => 'Aadhaar ಪರಿಶೀಲನೆಯನ್ನು ಅನುಮೋದಿಸಲಾಗಿಲ್ಲ.';

  @override
  String get aadhaarCouldNotBeStarted =>
      'Aadhaar ಪರಿಶೀಲನೆಯನ್ನು ಪ್ರಾರಂಭಿಸಲಾಗಲಿಲ್ಲ.';

  @override
  String get profileGovernmentIdVerifiedTitle => 'ಸರ್ಕಾರ ID ಪರಿಶೀಲಿಸಲಾಗಿದೆ';

  @override
  String get profileGovernmentIdVerifiedMessage =>
      'ಈ ವ್ಯಕ್ತಿಯ ಗುರುತನ್ನು ಸರ್ಕಾರ ID ಪರಿಶೀಲಿಸಿದೆ.';

  @override
  String get quoteAadhaarVerificationRequiredTitle =>
      'Aadhaar ಪರಿಶೀಲನೆ ಅಗತ್ಯವಿದೆ';

  @override
  String get quoteSelfieVerificationRequiredTitle =>
      'ಸೆಲ್ಫಿ ಪರಿಶೀಲನೆ ಅಗತ್ಯವಿದೆ';

  @override
  String get identityCouldNotLoadVerificationStatus =>
      'ಪರಿಶೀಲನೆ ಸ್ಥಿತಿಯನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.';

  @override
  String get verificationStatusUnavailable =>
      'ಪರಿಶೀಲನೆ ಸ್ಥಿತಿ ಇನ್ನೂ available ಆಗಿಲ್ಲ.';

  @override
  String get verificationFileUnavailable => 'ಪರಿಶೀಲನಾ ಫೈಲ್ unavailable ಆಗಿದೆ.';

  @override
  String get verificationFileTooLarge =>
      'ಪರಿಶೀಲನೆ ಫೈಲ್ ತುಂಬಾ ದೊಡ್ಡದಾಗಿದೆ. ದಯವಿಟ್ಟು again ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String verificationUploadFailed(String statusCode) {
    return 'ಪರಿಶೀಲನೆ ಅಪ್‌ಲೋಡ್ failed ($statusCode).';
  }

  @override
  String get verificationUploadTimedOut =>
      'ಪರಿಶೀಲನೆ ಅಪ್‌ಲೋಡ್ ಸಮಯ ಮೀರಿದೆ. ದಯವಿಟ್ಟು again ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get verificationResultUnavailable =>
      'ಪರಿಶೀಲನೆ ಫಲಿತಾಂಶವು ಇನ್ನೂ available ಆಗಿಲ್ಲ.';

  @override
  String get selfieBackendOnlyRecordingHelper =>
      'ನಾವು ರೆಕಾರ್ಡ್ ಮಾಡುವಾಗ ಕ್ಯಾಮರಾವನ್ನು ನೋಡುತ್ತಿರಿ. ಸರ್ವರ್ ಪೂರ್ಣ ವೀಡಿಯೊವನ್ನು ಪರಿಶೀಲಿಸುತ್ತದೆ.';

  @override
  String get selfiePreviewCaptureMode => 'ಮೋಡ್';

  @override
  String get selfiePreviewQuality => 'ಗುಣಮಟ್ಟ';

  @override
  String get selfiePreviewLocalCheck => 'ಸ್ಥಳೀಯ ತಪಾಸಣೆ';

  @override
  String get selfieCaptureModeParallel => 'ಲೈವ್ ಚೆಕ್ + ಸರ್ವರ್ ರಿವ್ಯೂ';

  @override
  String get selfieCaptureModeBackendOnly => 'ಸರ್ವರ್ ರಿವ್ಯೂ';

  @override
  String get selfieCaptureModeUnsupported => 'ಬೆಂಬಲಿತವಾಗಿಲ್ಲ';

  @override
  String get selfieLocalCheckPassed => 'ಉತ್ತೀರ್ಣರಾದರು';

  @override
  String get selfieLocalCheckNeedsServer => 'ಸರ್ವರ್ ನಿರ್ಧರಿಸುತ್ತದೆ';

  @override
  String get deleteAccountMenuTitle => 'ಖಾತೆಯನ್ನು ಅಳಿಸಿ';

  @override
  String get showActivityStatusTitle => 'ಚಟುವಟಿಕೆಯ ಸ್ಥಿತಿಯನ್ನು ತೋರಿಸಿ';

  @override
  String get showActivityStatusSubtitle =>
      'ನೀವು ಆನ್‌ಲೈನ್‌ನಲ್ಲಿರುವಾಗ ಪರಸ್ಪರ ಅನುಯಾಯಿಗಳು ಮಾತ್ರ ನೋಡಬಹುದು.';

  @override
  String get termsPrivacyMenuTitle => 'ನಿಯಮಗಳು ಮತ್ತು ಗೌಪ್ಯತೆ ನೀತಿ';

  @override
  String get noUserFound => 'ಬಳಕೆದಾರರಿಲ್ಲ';

  @override
  String get userNotFound => 'ಬಳಕೆದಾರ ಕಂಡುಬಂದಿಲ್ಲ';

  @override
  String get messageAction => 'Message';

  @override
  String get followBack => 'ಹಿಂಬಾಲಿಸಿ';

  @override
  String get requested => 'ಕೋರಲಾಗಿದೆ';

  @override
  String get profileReviewsTitle => 'ರಿವ್ಯೂ';

  @override
  String get profileReviewsLoadError =>
      'ಇದೀಗ ರಿವ್ಯೂ ಅನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗುತ್ತಿಲ್ಲ.';

  @override
  String get profileNoReviewsTitle => 'ಇನ್ನೂ ರಿವ್ಯೂ ಇಲ್ಲ';

  @override
  String get profileNoReviewsSubtitle =>
      'ಪೂರ್ಣಗೊಂಡ ಬುಕಿಂಗ್‌ಗಳ ವಿಮರ್ಶೆಗಳು ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತವೆ.';

  @override
  String get reviewFallbackMedia => 'ಹಂಚಿದ ಫೋಟೋ/ವೀಡಿಯೋ feedback.';

  @override
  String get reviewFallbackRatingOnly => 'ಒಂದು ರೇಟಿಂಗ್ ಬಿಟ್ಟು.';

  @override
  String get reviewDeleteTitle => 'ರಿವ್ಯೂ ಅಳಿಸುವುದೇ?';

  @override
  String get reviewDeletedMessage => 'ರಿವ್ಯೂ ಅಳಿಸಲಾಗಿದೆ';

  @override
  String get reviewsLoadError => 'ರಿವ್ಯೂ ಅನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗುತ್ತಿಲ್ಲ.';

  @override
  String get reviewsSortNewest => 'ಹೊಸತು';

  @override
  String get reviewsSortOldest => 'ಅತ್ಯಂತ ಹಳೆಯದು';

  @override
  String get reviewAttachmentLimitReached => 'ಲಗತ್ತು ಮಿತಿಯನ್ನು ತಲುಪಿದೆ';

  @override
  String get reviewUnsupportedAttachmentSingle =>
      'ಒಂದು ಲಗತ್ತನ್ನು ಬಳಸಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು JPG, PNG, WEBP, HEIC, MP4, MOV, ಅಥವಾ WEBM ಫೈಲ್ ಆಯ್ಕೆಮಾಡಿ.';

  @override
  String reviewUnsupportedAttachmentMultiple(int count) {
    return '$count ಲಗತ್ತುಗಳನ್ನು ಬಳಸಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು JPG, PNG, WEBP, HEIC, MP4, MOV, ಅಥವಾ WEBM ಫೈಲ್‌ಗಳನ್ನು ಆಯ್ಕೆಮಾಡಿ.';
  }

  @override
  String get reviewSubmitFailed => 'Fai ಸಲ್ಲಿಸಲು ಕಾರಣವಾಯಿತು ರಿವ್ಯೂ';

  @override
  String get reviewRateExperienceTitle => 'ನಿಮ್ಮ ಅನುಭವವನ್ನು ರೇಟ್ ಮಾಡಿ';

  @override
  String get reviewEditTitle => 'ನಿಮ್ಮ ರಿವ್ಯೂ ಎಡಿಟ್ ಮಾಡಿ';

  @override
  String get reviewProfessionalFallback => 'ವೃತ್ತಿಪರ';

  @override
  String get reviewExperiencePrompt => 'HOW WAS THE EXPERIENCE?';

  @override
  String get reviewSelectRatingSemantic => 'ರಿವ್ಯೂ ರೇಟಿಂಗ್ ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get reviewWriteHint => 'ರಿವ್ಯೂ (ಐಚ್ಛಿಕ) ಬರೆಯಿರಿ...';

  @override
  String get reviewAddPhotosVideos => 'ಫೋಟೋಗಳು / ವೀಡಿಯೊಗಳನ್ನು ಸೇರಿಸಿ';

  @override
  String get reviewSubmitAction => 'ರಿವ್ಯೂ ಸಲ್ಲಿಸಿ';

  @override
  String get reviewUpdateAction => 'ರಿವ್ಯೂ ನವೀಕರಿಸಿ';

  @override
  String get reviewEditAction => 'ರಿವ್ಯೂ ಸಂಪಾದಿಸಿ';

  @override
  String get reviewDeleteAction => 'ರಿವ್ಯೂ ಅಳಿಸಿ';

  @override
  String get reviewReportAction => 'ವರದಿ ರಿವ್ಯೂ';

  @override
  String get reviewEditedLabel => 'ಸಂಪಾದಿಸಲಾಗಿದೆ';

  @override
  String get readMore => 'ಹೆಚ್ಚು ಓದಿ';

  @override
  String get showLess => 'ಕಡಿಮೆ ತೋರಿಸು';

  @override
  String get helpful => 'ಸಹಾಯಕವಾಗಿದೆ';

  @override
  String get notHelpful => 'ಸಹಾಯಕವಾಗಿಲ್ಲ';

  @override
  String get searchCountryHint => 'ದೇಶವನ್ನು ಹುಡುಕಿ...';

  @override
  String get searchCurrencyHint => 'ಕರೆನ್ಸಿ ಹುಡುಕಿ';

  @override
  String get noCurrenciesMatchSearch =>
      'ನಿಮ್ಮ ಹುಡುಕಾಟಕ್ಕೆ ಯಾವುದೇ ಕರೆನ್ಸಿಗಳು ಹೊಂದಿಕೆಯಾಗುವುದಿಲ್ಲ.';

  @override
  String get locationAccessTitle => 'ಸ್ಥಳ ಪ್ರವೇಶವನ್ನು ಆನ್ ಮಾಡಿ';

  @override
  String get locationAccessMessage =>
      'ನಿಮ್ಮ ಪ್ರಸ್ತುತ ಸ್ಥಳಕ್ಕೆ ಹೋಗಲು, ಸೆಟ್ಟಿಂಗ್‌ಗಳನ್ನು ತೆರೆಯಿರಿ ಮತ್ತು ViHi ಗಾಗಿ ಸ್ಥಳವನ್ನು ಅನುಮತಿಸಿ. ನಂತರ ಇಲ್ಲಿಗೆ ಹಿಂತಿರುಗಿ ಮತ್ತು ಪ್ರಸ್ತುತ ಸ್ಥಳ ಬಟನ್ again ಅನ್ನು ಟ್ಯಾಪ್ ಮಾಡಿ.';

  @override
  String get locationResolveCurrentAreaError =>
      'ನಿಮ್ಮ ಪ್ರಸ್ತುತ ಪ್ರದೇಶವನ್ನು ಪರಿಹರಿಸಲು ನಮಗೆ ಇನ್ನೂ ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. again ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String locationUnavailableWithError(String error) {
    return 'ಸ್ಥಳ unavailable: $error';
  }

  @override
  String get locationOpenPlaceError =>
      'ಆ ಸ್ಥಳವನ್ನು ತೆರೆಯಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಇನ್ನೊಂದು ಫಲಿತಾಂಶವನ್ನು ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get searchAddressHint => 'ಹುಡುಕಿ ಅಥವಾ ವಿಳಾಸವನ್ನು ನಮೂದಿಸಿ';

  @override
  String get limitedPhotoAccessTitle => 'ಆಯ್ದ ಮಾಧ್ಯಮ ಮಾತ್ರ';

  @override
  String get limitedPhotoAccessBody =>
      'ನಿಮ್ಮ ಆಯ್ಕೆಮಾಡಿದ ಲೈಬ್ರರಿಗೆ ಹೆಚ್ಚಿನ ಫೋಟೋಗಳು ಮತ್ತು ವೀಡಿಯೊಗಳನ್ನು ಸೇರಿಸಿ.';

  @override
  String get addMore => 'ಇನ್ನಷ್ಟು ಸೇರಿಸಿ';

  @override
  String get locationTitle => 'ಸ್ಥಳ';

  @override
  String get notificationPermissionStillOff =>
      'ಅನುಮತಿಯನ್ನು ಸಕ್ರಿಯಗೊಳಿಸುವವರೆಗೆ ಅಧಿಸೂಚನೆಗಳು ಆಫ್ ಆಗಿರುತ್ತವೆ.';

  @override
  String get currentUsernameLabel => 'ಪ್ರಸ್ತುತ ಬಳಕೆದಾರ ಹೆಸರು';

  @override
  String get newUsernameLabel => 'ಹೊಸ ಬಳಕೆದಾರ ಹೆಸರು';

  @override
  String get removeAttachmentTooltip => 'Remove ಲಗತ್ತು';

  @override
  String get cancelDeletion => 'ಅಳಿಸುವಿಕೆಯನ್ನು ರದ್ದುಮಾಡಿ';

  @override
  String get cropAvatarTitle => 'ಕ್ರಾಪ್ ಅವತಾರ';

  @override
  String get cropAvatarAction => 'ಬೆಳೆ';

  @override
  String get imageNotFound => 'ಚಿತ್ರ ಕಂಡುಬಂದಿಲ್ಲ';

  @override
  String cropFailedWithError(String error) {
    return 'ಕ್ರಾಪ್ failed: $error';
  }

  @override
  String get deleteAccountDialogTitle => 'ಖಾತೆಯನ್ನು ಅಳಿಸುವುದೇ?';

  @override
  String get deleteAccountAction => 'ಖಾತೆಯನ್ನು ಅಳಿಸಿ';

  @override
  String get postDeletedMessage => 'ಪೋಸ್ಟ್ ಅಳಿಸಲಾಗಿದೆ';

  @override
  String deleteFailedWithError(String error) {
    return 'failed: $error ಅಳಿಸಿ';
  }

  @override
  String get couldNotLoadVideoForEditing =>
      'ಸಂಪಾದನೆಗಾಗಿ ವೀಡಿಯೊವನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ';

  @override
  String get chooseCoverTitle => 'ಕವರ್ ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get useDetectedArea => 'ಪತ್ತೆಯಾದ ಪ್ರದೇಶವನ್ನು ಬಳಸಿ';

  @override
  String get adjustOnMap => 'ನಕ್ಷೆಯಲ್ಲಿ ಹೊಂದಿಸಿ';

  @override
  String get voiceRecordingComingSoon =>
      'ಧ್ವನಿ ರೆಕಾರ್ಡಿಂಗ್ ವೈಶಿಷ್ಟ್ಯ ಶೀಘ್ರದಲ್ಲೇ ಬರಲಿದೆ!';

  @override
  String get pleaseAddDescription => 'ದಯವಿಟ್ಟು ವಿವರಣೆಯನ್ನು ಸೇರಿಸಿ';

  @override
  String updateFailedWithError(String error) {
    return 'ನವೀಕರಿಸಿ failed: $error';
  }

  @override
  String get postUpdatedMessage => 'ಪೋಸ್ಟ್ ಯಶಸ್ವಿಯಾಗಿ ನವೀಕರಿಸಲಾಗಿದೆ';

  @override
  String get exportingVideoPleaseWait =>
      'ವೀಡಿಯೊವನ್ನು ರಫ್ತು ಮಾಡಲಾಗುತ್ತಿದೆ... ದಯವಿಟ್ಟು wait';

  @override
  String get aiAnalysisRequiredBeforePosting =>
      'ಈ ವೀಡಿಯೊವನ್ನು ಪೋಸ್ಟ್ ಮಾಡುವ ಮೊದಲು AI ವಿಶ್ಲೇಷಣೆ ಅಗತ್ಯವಿದೆ.';

  @override
  String get preparingCoverTryAgain =>
      'ಕವರ್ ಸಿದ್ಧಪಡಿಸಲಾಗುತ್ತಿದೆ... waiಒಂದು ಕ್ಷಣ ಮತ್ತು again ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get selectLocationBeforePosting =>
      'ದಯವಿಟ್ಟು posting ಮೊದಲು ಸ್ಥಳವನ್ನು ಆಯ್ಕೆಮಾಡಿ.';

  @override
  String get preparedVideoNotFound =>
      'ಸಿದ್ಧಪಡಿಸಿದ ವೀಡಿಯೊ ಕಂಡುಬಂದಿಲ್ಲ. ದಯವಿಟ್ಟು again ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get editVideoLabel => 'ವೀಡಿಯೊ ಸಂಪಾದಿಸಿ';

  @override
  String get exportingYourVideo => 'ನಿಮ್ಮ ವೀಡಿಯೊವನ್ನು ರಫ್ತು ಮಾಡಲಾಗುತ್ತಿದೆ...';

  @override
  String get waitingForExport => 'ರಫ್ತಿಗಾಗಿ ನಿರೀಕ್ಷಿಸಲಾಗುತ್ತಿದೆ...';

  @override
  String get couldNotPrepareVideoRetry =>
      'ಈ ವೀಡಿಯೊವನ್ನು ಸಿದ್ಧಪಡಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಹಿಂತಿರುಗಿ ಮತ್ತು ಮರುಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get locationDetectAreaAdjustOnMap =>
      'ನಿಮ್ಮ ಪ್ರದೇಶವನ್ನು ಪತ್ತೆಹಚ್ಚಲು ನಮಗೆ ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಅದನ್ನು ನಕ್ಷೆಯಲ್ಲಿ ಹೊಂದಿಸಿ.';

  @override
  String get doNotCloseAppTitle => 'ದಯವಿಟ್ಟು ಅಪ್ಲಿಕೇಶನ್ ಅನ್ನು ಮುಚ್ಚಬೇಡಿ';

  @override
  String get doNotCloseAppSubtitle =>
      'ಅಪ್ಲಿಕೇಶನ್ ಅನ್ನು ಮುಚ್ಚುವುದರಿಂದ ಈ ಹಂತವನ್ನು ನಿಲ್ಲಿಸಬಹುದು.';

  @override
  String get aiErrorTitle => 'ನಾವು ಒಂದು ಬಂಪ್ ಅನ್ನು ಹೊಡೆದಿದ್ದೇವೆ';

  @override
  String get aiErrorSubtitle =>
      'ನಿಮ್ಮ ವೀಡಿಯೊ ಸುರಕ್ಷಿತವಾಗಿದೆ. ನೀವು ಸಿದ್ಧರಾದಾಗ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get aiErrorOverlayReady => 'ನೀವು ಇದ್ದಾಗ ಸಿದ್ಧ';

  @override
  String get aiErrorOverlaySubtitle => 'ನಾವು ಇಲ್ಲಿಂದ ಮುಂದುವರಿಯಬಹುದು.';

  @override
  String get aiErrorTipTitle => 'ಇನ್ನೂ ಏನನ್ನೂ ಪೋಸ್ಟ್ ಮಾಡಲಾಗಿಲ್ಲ.';

  @override
  String get aiErrorTipBody =>
      'ನಿಮ್ಮ ವೀಡಿಯೊವನ್ನು ಎಡಿಟ್ ಮಾಡಲು ನೀವು ಮರುಪ್ರಯತ್ನಿಸಬಹುದು ಅಥವಾ ಹಿಂತಿರುಗಬಹುದು.';

  @override
  String get aiRetryingTitle => 'ಸ್ಪಷ್ಟ ಕ್ಷಣವನ್ನು ಕಂಡುಹಿಡಿಯುವುದು';

  @override
  String get aiRetryingSubtitle => 'ನಾವು ಸ್ವಯಂಚಾಲಿತವಾಗಿ ಮುಂದುವರಿಯುತ್ತೇವೆ.';

  @override
  String get aiRetryOverlayFinding => 'ಸ್ಪಷ್ಟ ಕ್ಷಣವನ್ನು ಹುಡುಕಲಾಗುತ್ತಿದೆ...';

  @override
  String get aiRetryOverlayKeepingReady =>
      'ನಿಮ್ಮ ವೀಡಿಯೊವನ್ನು ಸಿದ್ಧವಾಗಿರಿಸಲಾಗುತ್ತಿದೆ...';

  @override
  String get aiRetryOverlayAlmostBack => 'ಬಹುತೇಕ ಹಿಂತಿರುಗಿದೆ...';

  @override
  String get aiRetryOverlaySubtitle =>
      'ಇದು ಸಾಮಾನ್ಯವಾಗಿ ಕೆಲವು ಸೆಕೆಂಡುಗಳಲ್ಲಿ ತೆರವುಗೊಳಿಸುತ್ತದೆ.';

  @override
  String get aiRetryTipTitle => 'ಮರುಪ್ರಾರಂಭಿಸುವ ಅಗತ್ಯವಿಲ್ಲ.';

  @override
  String get aiRetryTipBody =>
      'ಅಪ್ಲಿಕೇಶನ್ ಅನ್ನು ತೆರೆಯಿರಿ ಮತ್ತು ನಾವು ನಿಮಗಾಗಿ ಮುಂದುವರಿಯುತ್ತೇವೆ.';

  @override
  String get aiAnalysisMayTakeMoments =>
      'ಇದು ಕೆಲವು ಕ್ಷಣಗಳನ್ನು ತೆಗೆದುಕೊಳ್ಳಬಹುದು.';

  @override
  String get aiPostTitle => 'ನಿಮ್ಮ ಪೋಸ್ಟ್ ಅನ್ನು ಸಿದ್ಧಪಡಿಸಲಾಗುತ್ತಿದೆ';

  @override
  String get aiPostSubtitleExporting =>
      'ಸ್ಮಾರ್ಟ್ ಸಲಹೆಗಳಿಗಾಗಿ ನಾವು ನಿಮ್ಮ ವೀಡಿಯೊವನ್ನು ಸಿದ್ಧಪಡಿಸುತ್ತಿದ್ದೇವೆ.';

  @override
  String get aiPostSubtitleAnalysing =>
      'ಶೀರ್ಷಿಕೆ, ವಿಷಯಗಳು ಮತ್ತು ಆಡಿಯೊ ವಿವರಗಳನ್ನು ಸೂಚಿಸಲು ನಾವು ನಿಮ್ಮ ವೀಡಿಯೊವನ್ನು ಓದುತ್ತಿದ್ದೇವೆ.';

  @override
  String get aiPostOverlayReadingScene => 'ದೃಶ್ಯವನ್ನು ಓದುವುದು...';

  @override
  String get aiPostOverlayCaptionIdeas =>
      'ಶೀರ್ಷಿಕೆ ಕಲ್ಪನೆಗಳನ್ನು ಹುಡುಕಲಾಗುತ್ತಿದೆ...';

  @override
  String get aiPostOverlayListeningSpeech => 'ಭಾಷಣ ಕೇಳುತ್ತಿದೆ...';

  @override
  String get aiPostOverlayPickingTags =>
      'ಉಪಯುಕ್ತ ಟ್ಯಾಗ್‌ಗಳನ್ನು ಆರಿಸಲಾಗುತ್ತಿದೆ...';

  @override
  String get aiPostTipTitle => 'ಸಲಹೆ: ಉತ್ತಮ ಸಂದರ್ಭ, ಉತ್ತಮ ಪೋಸ್ಟ್.';

  @override
  String get aiPostTipBody =>
      'ಶೀರ್ಷಿಕೆ ಕಲ್ಪನೆಗಳು, ವಿಷಯಗಳು ಮತ್ತು ಭಾಷೆಯ ಸುಳಿವುಗಳೊಂದಿಗೆ ನಾವು ಸಹಾಯ ಮಾಡುತ್ತೇವೆ.';

  @override
  String get backToEditorTitle => 'ಸಂಪಾದಕಕ್ಕೆ ಹಿಂತಿರುಗುವುದೇ?';

  @override
  String get backToEditorPreparingMessage =>
      'ನಿಮ್ಮ ವೀಡಿಯೊವನ್ನು ಇನ್ನೂ ಸಿದ್ಧಪಡಿಸಲಾಗುತ್ತಿದೆ. ನೀವು ಈಗ ಹಿಂತಿರುಗಿದರೆ, ನಾವು ಈ ಹಂತವನ್ನು ನಿಲ್ಲಿಸುತ್ತೇವೆ ಮತ್ತು ಪೋಸ್ಟ್ ಮಾಡುವ ಮೊದಲು ನೀವು ಮತ್ತೆ ವೀಡಿಯೊವನ್ನು ಸಿದ್ಧಪಡಿಸಬೇಕಾಗುತ್ತದೆ.';

  @override
  String get backToEditorExportErrorMessage =>
      'ವೀಡಿಯೊ ತಯಾರಿಯನ್ನು ಪೂರ್ಣಗೊಳಿಸಲಿಲ್ಲ. ನೀವು ಇಲ್ಲಿಯೇ ಉಳಿಯಬಹುದು ಮತ್ತು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಬಹುದು ಅಥವಾ ನಿಮ್ಮ ವೀಡಿಯೊವನ್ನು ಎಡಿಟ್ ಮಾಡಲು ಹಿಂತಿರುಗಿ.';

  @override
  String get backToEditorReadyMessage =>
      'ನಿಮ್ಮ ವೀಡಿಯೊ ಪೋಸ್ಟ್ ಮಾಡಲು ಸಿದ್ಧವಾಗಿದೆ. ಹಿಂತಿರುಗುವುದು ಈ ಸಿದ್ಧಪಡಿಸಿದ ಆವೃತ್ತಿಯನ್ನು ತ್ಯಜಿಸುತ್ತದೆ, ಆದ್ದರಿಂದ ನೀವು ಸಂಪಾದಿಸಿದ ನಂತರ ಅದನ್ನು ಮತ್ತೆ ಸಿದ್ಧಪಡಿಸಬೇಕಾಗುತ್ತದೆ.';

  @override
  String get backToEditorNotReadyMessage =>
      'ನಿಮ್ಮ ವೀಡಿಯೊ ಇನ್ನೂ ಸಿದ್ಧವಾಗಿಲ್ಲ. ಹಿಂತಿರುಗುವುದು ನಿಮ್ಮನ್ನು ಸಂಪಾದಕರಿಗೆ ಹಿಂತಿರುಗಿಸುತ್ತದೆ ಮತ್ತು ಪೋಸ್ಟ್ ಮಾಡುವ ಮೊದಲು ನೀವು ಅದನ್ನು ಮತ್ತೆ ಸಿದ್ಧಪಡಿಸಬೇಕಾಗುತ್ತದೆ.';

  @override
  String get stayHere => 'ಇಲ್ಲೇ ಇರು';

  @override
  String get stopAndGoBack => 'ನಿಲ್ಲಿಸಿ ಹಿಂತಿರುಗಿ';

  @override
  String get keepEditingPost => 'ಪೋಸ್ಟ್ ಸಂಪಾದಿಸುವುದನ್ನು ಮುಂದುವರಿಸಿ';

  @override
  String get couldNotStartKeepAppOpen =>
      'ಪ್ರಾರಂಭಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಅಪ್ಲಿಕೇಶನ್ ಅನ್ನು ತೆರೆದಿಡಿ ಮತ್ತು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get couldNotFinishPreparingVideoTryAgain =>
      'ನಿಮ್ಮ ವೀಡಿಯೊವನ್ನು ಸಿದ್ಧಪಡಿಸುವುದನ್ನು ಪೂರ್ಣಗೊಳಿಸಲು ನಮಗೆ ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get aiSuggestionsApplied =>
      'AI ಸಲಹೆಗಳನ್ನು ಅನ್ವಯಿಸಲಾಗಿದೆ. ಪೋಸ್ಟ್ ಮಾಡುವ ಮೊದಲು ನೀವು ಎಲ್ಲವನ್ನೂ ಸಂಪಾದಿಸಬಹುದು.';

  @override
  String get aiPreparingPostSuggestions =>
      'AI ಈ ಪೋಸ್ಟ್ ಗಾಗಿ ಸಲಹೆಗಳನ್ನು ಸಿದ್ಧಪಡಿಸುತ್ತಿದೆ.';

  @override
  String get aiAnalysed => 'AI ವಿಶ್ಲೇಷಿಸಲಾಗಿದೆ';

  @override
  String get estimatedAmountLabel => 'ಅಂದಾಜು ಮೊತ್ತ';

  @override
  String aiSuggestsAmount(String amount) {
    return 'AI $amount ಅನ್ನು ಸೂಚಿಸುತ್ತದೆ';
  }

  @override
  String get chooseUrgency => 'ತುರ್ತು ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get postAction => 'ಪೋಸ್ಟ್';

  @override
  String publicPostsCount(int count) {
    return '$count ಸಾರ್ವಜನಿಕ ಪೋಸ್ಟ್';
  }

  @override
  String couldNotResolveMentions(String mentions) {
    return 'ಪರಿಹರಿಸಲಾಗಲಿಲ್ಲ: $mentions';
  }

  @override
  String mentionMaxCountError(int count) {
    return 'ನೀವು $count ಜನರನ್ನು ಉಲ್ಲೇಖಿಸಬಹುದು.';
  }

  @override
  String get couldNotVerifyVideoLength =>
      'ವೀಡಿಯೊ ಉದ್ದವನ್ನು ಪರಿಶೀಲಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಸಂಪಾದಕವನ್ನು ಪುನಃ ತೆರೆಯಿರಿ ಹಾಗೂ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get changeCover => 'ಕವರ್ ಬದಲಾಯಿಸಿ';

  @override
  String get serviceDescriptionHint => 'ಸಮಸ್ಯೆಯನ್ನು ಸಂಕ್ಷಿಪ್ತವಾಗಿ ವಿವರಿಸಿ';

  @override
  String get cannotRemoveLastClip =>
      'ಕೊನೆಯ ಕ್ಲಿಪ್ ಅನ್ನು ಮರುmove ಮಾಡಲು ಸಾಧ್ಯವಿಲ್ಲ.';

  @override
  String get splitPlayheadInsideSegment =>
      'ವಿಭಜಿಸಲು ಆಯ್ಕೆಮಾಡಿದ ವಿಭಾಗದಲ್ಲಿ Move ಪ್ಲೇಹೆಡ್.';

  @override
  String get trimWithTimelineHandles =>
      'ಟ್ರಿಮ್ ಮಾಡಲು ಟೈಮ್‌ಲೈನ್‌ನಲ್ಲಿ ಬಿಳಿ ಹ್ಯಾಂಡಲ್‌ಗಳನ್ನು ಬಳಸಿ.';

  @override
  String get splitComingSoon => 'ವಿಭಜನೆ ಶೀಘ್ರದಲ್ಲೇ ಬರಲಿದೆ';

  @override
  String get reorderSingleClipUnavailable =>
      'ಒಂದೇ ಕ್ಲಿಪ್‌ನೊಂದಿಗೆ ಮರುಕ್ರಮಗೊಳಿಸುವುದು available ಅಲ್ಲ.';

  @override
  String get addVideoFirst => 'ಮೊದಲು ವೀಡಿಯೊ ಸೇರಿಸಿ';

  @override
  String get preparing => 'ತಯಾರಾಗುತ್ತಿದೆ...';

  @override
  String get exitEditorTitle => 'ಸಂಪಾದಕದಿಂದ ನಿರ್ಗಮಿಸುವುದೇ?';

  @override
  String get exit => 'ನಿರ್ಗಮಿಸಿ';

  @override
  String get videoTooLongTitle => 'ವೀಡಿಯೊ ತುಂಬಾ ಉದ್ದವಾಗಿದೆ';

  @override
  String get maximumOverlayLimitReached => 'ಗರಿಷ್ಠ ಓವರ್‌ಲೇ ಮಿತಿಯನ್ನು ತಲುಪಿದೆ';

  @override
  String get comingSoon => 'ಶೀಘ್ರದಲ್ಲೇ ಬರಲಿದೆ';

  @override
  String get videoEditorTypeSomethingHint => 'ಏನಾದರೂ ಟೈಪ್ ಮಾಡಿ...';

  @override
  String get videoEditorTrimTitle => 'ಟ್ರಿಮ್ ಮಾಡಿ';

  @override
  String get videoEditorYourDeviceTitle => 'ನಿಮ್ಮ ಸಾಧನ';

  @override
  String get apply => 'ಅನ್ವಯಿಸು';

  @override
  String get typeMessageHint => 'message ಟೈಪ್ ಮಾಡಿ...';

  @override
  String get addCaptionHint => 'ಶೀರ್ಷಿಕೆಯನ್ನು ಸೇರಿಸಿ...';

  @override
  String failedToLoadVideoWithError(String error) {
    return 'Faiವೀಡಿಯೊವನ್ನು ಲೋಡ್ ಮಾಡಲು ಕಾರಣವಾಯಿತು: $error';
  }

  @override
  String get noMedia => 'ಮಾಧ್ಯಮವಿಲ್ಲ';

  @override
  String get discardRecordingTitle => 'ರೆಕಾರ್ಡಿಂಗ್ ತ್ಯಜಿಸುವುದೇ?';

  @override
  String get discard => 'ತಿರಸ್ಕರಿಸು';

  @override
  String failedToOpenFileWithError(String error) {
    return 'Faiಈ ಫೈಲ್ ತೆರೆಯಲು ಕಾರಣವಾಯಿತು: $error';
  }

  @override
  String get couldNotPrepareMedia =>
      'ಮಾಧ್ಯಮವನ್ನು ಸಿದ್ಧಪಡಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು again ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String failedToOpenGalleryWithError(String error) {
    return 'Fai ತೆರೆದ ಗ್ಯಾಲರಿಗೆ ಕಾರಣವಾಯಿತು: $error';
  }

  @override
  String uploadFailedWithError(String error) {
    return 'ಅಪ್‌ಲೋಡ್ failed: $error';
  }

  @override
  String get unsupportedMediaType => 'ಬೆಂಬಲವಿಲ್ಲದ ಮಾಧ್ಯಮ ಪ್ರಕಾರ';

  @override
  String unsupportedFileTypeWithName(String fileName) {
    return 'ಬೆಂಬಲಿಸದ ಫೈಲ್ ಪ್ರಕಾರ: $fileName';
  }

  @override
  String get confirmed => 'ದೃಢೀಕರಿಸಲಾಗಿದೆ!';

  @override
  String failedToUpdateLikeWithError(String error) {
    return 'Faiಈ ರೀತಿ ನವೀಕರಿಸಲು ಕಾರಣವಾಯಿತು: $error';
  }

  @override
  String failedToUpdateBookmarkWithError(String error) {
    return 'Fai ಬುಕ್‌ಮಾರ್ಕ್ ಅನ್ನು ನವೀಕರಿಸಲು ಕಾರಣವಾಯಿತು: $error';
  }

  @override
  String failedToPostCommentWithError(String error) {
    return 'Fai ಪೋಸ್ಟ್ ಕಾಮೆಂಟ್‌ಗೆ ಕಾರಣವಾಯಿತು: $error';
  }

  @override
  String failedToUpdateCommentWithError(String error) {
    return 'Fai ಕಾಮೆಂಟ್ ಅನ್ನು ನವೀಕರಿಸಲು ಕಾರಣವಾಯಿತು: $error';
  }

  @override
  String failedToDeleteCommentWithError(String error) {
    return 'Faiಕಾಮೆಂಟ್ ಅಳಿಸಲು ಕಾರಣವಾಯಿತು: $error';
  }

  @override
  String get videoReportedThanks => 'ವೀಡಿಯೊ ವರದಿಯಾಗಿದೆ. ಧನ್ಯವಾದಗಳು.';

  @override
  String get commentReportedThanks => 'ಕಾಮೆಂಟ್ ವರದಿಯಾಗಿದೆ. ಧನ್ಯವಾದಗಳು.';

  @override
  String failedToFollowWithError(String error) {
    return 'Fai ಅನುಸರಿಸಲು ಕಾರಣವಾಯಿತು: $error';
  }

  @override
  String failedToUnfollowWithError(String error) {
    return 'Fai ಅನುಸರಿಸದಿರಲು ಕಾರಣವಾಯಿತು: $error';
  }

  @override
  String get errorNoImagePath => 'ದೋಷ: ಯಾವುದೇ ಚಿತ್ರ ಮಾರ್ಗವಿಲ್ಲ';

  @override
  String get addHashtagsLabel => 'ಹ್ಯಾಶ್‌ಟ್ಯಾಗ್‌ಗಳನ್ನು ಸೇರಿಸಿ';

  @override
  String get allReviews => 'ಎಲ್ಲಾ ರಿವ್ಯೂ';

  @override
  String get deleteAccountCleanupBody =>
      'ನಿಮ್ಮ profile, ಪೋಸ್ಟ್, ರಿವ್ಯೂ, messages, ಮತ್ತು ಉಳಿಸಿದ ಚಟುವಟಿಕೆಯನ್ನು ಗ್ರೇಸ್ ಅವಧಿಯ ನಂತರ ತೆಗೆದುಹಾಕಲಾಗುತ್ತದೆ.';

  @override
  String get deleteAccountCleanupTitle => 'ಏನು ಅಳಿಸಲಾಗುತ್ತದೆ';

  @override
  String get deleteAccountConfirmationMessage =>
      'ಇದು 30 ದಿನಗಳ ಗ್ರೇಸ್ ಅವಧಿಯ ನಂತರ ಖಾತೆ ಅಳಿಸುವಿಕೆಯನ್ನು ನಿಗದಿಪಡಿಸುತ್ತದೆ. ಅದಕ್ಕೂ ಮೊದಲು ನೀವು ರದ್ದುಗೊಳಿಸಬಹುದು.';

  @override
  String get deleteAccountGracePeriodBody =>
      'ಮುಂದಿನ 30 ದಿನಗಳವರೆಗೆ, ನೀವು ಮರಳಿ ಸೈನ್ ಇನ್ ಮಾಡಿದರೆ ಮತ್ತು ಅಳಿಸುವಿಕೆಯನ್ನು ರದ್ದುಗೊಳಿಸಿದರೆ ನಿಮ್ಮ ಖಾತೆಯನ್ನು ಮರುಸ್ಥಾಪಿಸಬಹುದು.';

  @override
  String get deleteAccountGracePeriodTitle => '30-ದಿನಗಳ ಗ್ರೇಸ್ ಅವಧಿ';

  @override
  String get deleteAccountNewAccountBody =>
      'ಅಳಿಸುವಿಕೆ ಮುಗಿದ ನಂತರ, ನೀವು ಅದೇ ಫೋನ್ ಸಂಖ್ಯೆಯೊಂದಿಗೆ ಹೊಸ ViHi ಖಾತೆಯನ್ನು ರಚಿಸಬಹುದು.';

  @override
  String get deleteAccountNewAccountTitle => 'ಮತ್ತೆ ಶುರುವಾಗುತ್ತಿದೆ';

  @override
  String get deleteAccountScheduling => 'ಅಳಿಸುವಿಕೆಯನ್ನು ನಿಗದಿಪಡಿಸಲಾಗುತ್ತಿದೆ...';

  @override
  String get deleteAccountSignInAgain =>
      'ನಿಮ್ಮ ಖಾತೆಯನ್ನು ಅಳಿಸಲು ದಯವಿಟ್ಟು ಮತ್ತೊಮ್ಮೆ ಸೈನ್ ಇನ್ ಮಾಡಿ.';

  @override
  String get deleteAccountStartError =>
      'ಖಾತೆ ಅಳಿಸುವಿಕೆಯನ್ನು ಪ್ರಾರಂಭಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get deleteAccountWarningBody =>
      'ಈ ಕ್ರಿಯೆಯು ಗ್ರೇಸ್ ಅವಧಿಯ ನಂತರ ನಿಮ್ಮ ಖಾತೆಯನ್ನು ತೆಗೆದುಹಾಕುತ್ತದೆ. ಇದು ಪೂರ್ಣಗೊಳ್ಳುವ ಮೊದಲು ನೀವು ಅಳಿಸುವಿಕೆಯನ್ನು ರದ್ದುಗೊಳಿಸಬಹುದು.';

  @override
  String get deleteAccountWarningTitle => 'ನೀವು ಅಳಿಸುವ ಮೊದಲು';

  @override
  String get descriptionLabel => 'ವಿವರಣೆ';

  @override
  String descriptionMaxLengthError(int maxLength) {
    return 'ವಿವರಣೆಯು $maxLength ಅಕ್ಷರಗಳು ಅಥವಾ ಕಡಿಮೆ ಇರಬೇಕು.';
  }

  @override
  String get estimatedDurationLabel => 'ಅಂದಾಜು ಅವಧಿ';

  @override
  String get generatedWithAi => 'AI ನೊಂದಿಗೆ ರಚಿಸಲಾಗಿದೆ';

  @override
  String get eventCategoryLabel => 'ವರ್ಗ';

  @override
  String get eventCategoryMakeup => 'ಮೇಕಪ್';

  @override
  String get eventCategoryDecor => 'ಅಲಂಕಾರ';

  @override
  String get eventCategoryRequired =>
      'ನಿಮ್ಮ ಕಾರ್ಯಕ್ರಮಕ್ಕೆ ಒಂದು ವರ್ಗವನ್ನು ಆಯ್ಕೆಮಾಡಿ.';

  @override
  String get eventTypeLabel => 'ಕಾರ್ಯಕ್ರಮದ ಬಗೆ';

  @override
  String get eventTypeHint => 'ಉದಾ. ಮದುವೆ, ಹುಟ್ಟುಹಬ್ಬ, ಸ್ವಾಗತ ಸಮಾರಂಭ';

  @override
  String get eventDateLabel => 'ಕಾರ್ಯಕ್ರಮದ ದಿನಾಂಕ';

  @override
  String get eventDateHint => 'ಒಂದು ದಿನಾಂಕ ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get eventDateRequired => 'ನಿಮ್ಮ ಕಾರ್ಯಕ್ರಮದ ದಿನಾಂಕವನ್ನು ಆಯ್ಕೆಮಾಡಿ.';

  @override
  String get budgetRangeLabel => 'ಬಜೆಟ್ ಶ್ರೇಣಿ';

  @override
  String get budgetMinHint => 'ಕನಿಷ್ಠ';

  @override
  String get budgetMaxHint => 'ಗರಿಷ್ಠ';

  @override
  String get budgetMinInvalid =>
      '0 ಕ್ಕಿಂತ ಹೆಚ್ಚಿನ ಮಾನ್ಯ ಕನಿಷ್ಠ ಬಜೆಟ್ ಅನ್ನು ನಮೂದಿಸಿ.';

  @override
  String get budgetMaxInvalid =>
      'ಗರಿಷ್ಠ ಬಜೆಟ್ ಕನಿಷ್ಠಕ್ಕಿಂತ ಹೆಚ್ಚು ಅಥವಾ ಸಮ ಆಗಿರಬೇಕು.';

  @override
  String hashtagMaxCountError(int maxCount) {
    return '$maxCount ಹ್ಯಾಶ್‌ಟ್ಯಾಗ್‌ಗಳನ್ನು ಸೇರಿಸಿ.';
  }

  @override
  String hashtagMaxLengthError(int maxLength) {
    return 'ಪ್ರತಿಯೊಂದು ಹ್ಯಾಶ್‌ಟ್ಯಾಗ್ $maxLength ಅಕ್ಷರಗಳು ಅಥವಾ ಕಡಿಮೆ ಇರಬೇಕು.';
  }

  @override
  String get highPriority => 'ಹೆಚ್ಚಿನ ಆದ್ಯತೆ';

  @override
  String get hybrid => 'ಹೈಬ್ರಿಡ್';

  @override
  String get newPostTitle => 'ಹೊಸ ಪೋಸ್ಟ್';

  @override
  String get onsite => 'ಆನ್-ಸೈಟ್';

  @override
  String phoneEnterDigitRange(int minLength, int maxLength) {
    return '$minLength-$maxLength ಅಂಕೆಗಳನ್ನು ನಮೂದಿಸಿ';
  }

  @override
  String phoneEnterDigits(int count) {
    return '$count ಅಂಕೆಗಳನ್ನು ನಮೂದಿಸಿ';
  }

  @override
  String get phoneEnterMobileNumber => 'ನಿಮ್ಮ ಮೊಬೈಲ್ ಸಂಖ್ಯೆಯನ್ನು ನಮೂದಿಸಿ';

  @override
  String postDurationOverLimit(String duration) {
    return 'ಈ ಪೋಸ್ಟ್ ಅವಧಿಯ ಮಿತಿಗಿಂತ $duration ಆಗಿದೆ.';
  }

  @override
  String get profileNoSavedVideosSubtitle =>
      'ನೀವು ಉಳಿಸುವ ವೀಡಿಯೊಗಳು ಇಲ್ಲಿ ಗೋಚರಿಸುತ್ತವೆ.';

  @override
  String get profileNoSavedVideosTitle => 'ಇನ್ನೂ ಯಾವುದೇ ಉಳಿಸಿದ ವೀಡಿಯೊಗಳಿಲ್ಲ';

  @override
  String get profileNoVideosSubtitle =>
      'ಈ profile ನಿಂದ ಪೋಸ್ಟ್ ಇಲ್ಲಿ ಗೋಚರಿಸುತ್ತವೆ.';

  @override
  String get profileNoVideosTitle => 'ಇನ್ನೂ ಯಾವುದೇ ವೀಡಿಯೊಗಳಿಲ್ಲ';

  @override
  String get ratingSummaryLoadError =>
      'ರೇಟಿಂಗ್ ಸಾರಾಂಶವನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗುತ್ತಿಲ್ಲ.';

  @override
  String get recordOwnNarration => 'ನಿಮ್ಮ ಸ್ವಂತ ನಿರೂಪಣೆಯನ್ನು ರೆಕಾರ್ಡ್ ಮಾಡಿ';

  @override
  String get regular => 'ನಿಯಮಿತ';

  @override
  String get reviewDeleteFailed =>
      'ರಿವ್ಯೂ ಅನ್ನು ಅಳಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get reviewDeleteMessage => 'ಈ ರಿವ್ಯೂ ಅನ್ನು ಶಾಶ್ವತವಾಗಿ ಅಳಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get signOut => 'ಸೈನ್ ಔಟ್ ಮಾಡಿ';

  @override
  String get signingOut => 'ಸೈನ್ ಔಟ್ ಮಾಡಲಾಗುತ್ತಿದೆ...';

  @override
  String get thisPost => 'ಇದು ಪೋಸ್ಟ್';

  @override
  String get thisPostUpdate => 'ಈ ಪೋಸ್ಟ್ ನವೀಕರಣ';

  @override
  String usingLocation(String label) {
    return '$label ಅನ್ನು ಬಳಸುವುದು';
  }

  @override
  String locationDetectAreaForContext(String contextLabel) {
    return 'ನಾವು $contextLabel ಗಾಗಿ ಪ್ರದೇಶವನ್ನು ಪತ್ತೆ ಮಾಡಬೇಕಾಗಿದೆ.';
  }

  @override
  String get locatingYourArea => 'ನಿಮ್ಮ ಪ್ರದೇಶವನ್ನು ಪತ್ತೆ ಮಾಡಲಾಗುತ್ತಿದೆ...';

  @override
  String get addLocation => 'ಸ್ಥಳವನ್ನು ಸೇರಿಸಿ';

  @override
  String get detectedAreaOldHelper =>
      'ಪತ್ತೆಯಾದ ಪ್ರದೇಶವು ಸ್ವಲ್ಪ ಹಳೆಯದು. ನೀವು ಅದನ್ನು ನಕ್ಷೆಯಲ್ಲಿ ಇರಿಸಬಹುದು ಅಥವಾ ಸಂಸ್ಕರಿಸಬಹುದು.';

  @override
  String get locationBroadHelper =>
      'ಸ್ಥಳವು ವಿಶಾಲವಾಗಿರಬಹುದು. ನೀವು ಈ ಪ್ರದೇಶವನ್ನು ಇರಿಸಬಹುದು ಅಥವಾ ನಕ್ಷೆಯಲ್ಲಿ ಪರಿಷ್ಕರಿಸಬಹುದು.';

  @override
  String get detectedAreaLabel => 'ಪತ್ತೆಯಾದ ಪ್ರದೇಶ';

  @override
  String get detectedAreaOldTitle => 'ಪತ್ತೆಯಾದ ಪ್ರದೇಶವು ಸ್ವಲ್ಪ ಹಳೆಯದು';

  @override
  String get locationMayBeBroadTitle => 'ಸ್ಥಳವು ವಿಶಾಲವಾಗಿರಬಹುದು';

  @override
  String detectedAreaOldMessage(String label) {
    return 'ನಾವು $label ಅನ್ನು ಕಂಡುಕೊಂಡಿದ್ದೇವೆ, ಆದರೆ ಸ್ಥಳ ಫಿಕ್ಸ್ ಸ್ವಲ್ಪ ಹಳೆಯದಾಗಿದೆ. ನೀವು ಅದನ್ನು ನಕ್ಷೆಯಲ್ಲಿ ಇರಿಸಬಹುದು ಅಥವಾ ಸಂಸ್ಕರಿಸಬಹುದು.';
  }

  @override
  String approximateRadius(String radius) {
    return 'ಅಂದಾಜು $radius ತ್ರಿಜ್ಯ';
  }

  @override
  String locationMayBeBroadMessage(String label) {
    return 'ನಾವು $label ಅನ್ನು ಪತ್ತೆಹಚ್ಚಿದ್ದೇವೆ, ಆದರೆ ಸ್ಥಳವು ಇನ್ನೂ ಸ್ವಲ್ಪ ವಿಸ್ತಾರವಾಗಿದೆ. ನೀವು ಈ ಪ್ರದೇಶವನ್ನು ಇರಿಸಬಹುದು ಅಥವಾ ನಕ್ಷೆಯಲ್ಲಿ ಪರಿಷ್ಕರಿಸಬಹುದು.';
  }

  @override
  String get approximateLocationWarning =>
      'ನಿಮ್ಮ ಫೋನ್ ಪ್ರಸ್ತುತ ಅಂದಾಜು ಸ್ಥಳವನ್ನು ಹಂಚಿಕೊಳ್ಳುತ್ತಿದೆ, ಆದ್ದರಿಂದ ಈ ಪ್ರದೇಶವು ಸಾಮಾನ್ಯಕ್ಕಿಂತ ವಿಶಾಲವಾಗಿರಬಹುದು.';

  @override
  String get uploadFailed => 'ಅಪ್‌ಲೋಡ್ ವಿಫಲವಾಗಿದೆ';

  @override
  String get confirmContinueMessage => 'ನೀವು ಮುಂದುವರಿಸಲು ಬಯಸುವಿರಾ?';

  @override
  String get notNow => 'ಈಗಲ್ಲ';

  @override
  String get discardRecordingMessage =>
      'ನಿಮ್ಮ ಪ್ರಸ್ತುತ ರೆಕಾರ್ಡಿಂಗ್ ಅನ್ನು ಅಳಿಸಲಾಗುತ್ತದೆ ಮತ್ತು ಕಳುಹಿಸಲಾಗುವುದಿಲ್ಲ.';

  @override
  String get exitEditorProcessingMessage =>
      'ಸಂಸ್ಕರಣೆ ಪ್ರಗತಿಯಲ್ಲಿದೆ. ನೀವು ಈಗ ತೊರೆದರೆ, ರಫ್ತು ಸ್ಥಗಿತಗೊಳ್ಳುತ್ತದೆ ಮತ್ತು ಬದಲಾವಣೆಗಳನ್ನು ತಿರಸ್ಕರಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get exitEditorDiscardMessage =>
      'ನೀವು ಈಗ ತೊರೆದರೆ, ನಿಮ್ಮ ಎಡಿಟರ್ ಬದಲಾವಣೆಗಳನ್ನು ತಿರಸ್ಕರಿಸಲಾಗುತ್ತದೆ.';

  @override
  String videoTooLongMessage(int seconds) {
    return 'ನಿಮ್ಮ ವೀಡಿಯೊ $seconds ಸೆಕೆಂಡುಗಳಿಗಿಂತ ಉದ್ದವಾಗಿದೆ. ಮುಂದುವರಿಸಲು ದಯವಿಟ್ಟು ಅದನ್ನು ಟ್ರಿಮ್ ಮಾಡಿ.';
  }

  @override
  String get videoEditorDragHandlesSubtitle =>
      'ಟೈಮ್‌ಲೈನ್‌ನಲ್ಲಿ ಹ್ಯಾಂಡಲ್‌ಗಳನ್ನು ಎಳೆಯಿರಿ';

  @override
  String get textStylePresetNone => 'ಯಾವುದೂ ಇಲ್ಲ';

  @override
  String get textStylePresetHardShadow => 'ಗಟ್ಟಿಯಾದ ನೆರಳು';

  @override
  String get textStylePresetNeon => 'ನಿಯಾನ್';

  @override
  String get textStylePresetShimmer => 'ಮಿನುಗುವ';

  @override
  String get textStylePresetHalo => 'ಹಾಲೋ';

  @override
  String get textStylePresetBlockOffset => 'ಬ್ಲಾಕ್ ಆಫ್‌ಸೆಟ್';

  @override
  String get filterPresetNone => 'ಯಾವುದೂ ಇಲ್ಲ';

  @override
  String get filterPresetVintage => 'ವಿಂಟೇಜ್';

  @override
  String get filterPresetBlackAndWhite => 'B&W';

  @override
  String get filterPresetVivid => 'ವಿವಿಡ್';

  @override
  String get filterPresetWarm => 'ವಾರ್ಮ್';

  @override
  String get filterPresetCool => 'ಕೂಲ್';

  @override
  String get splashStartupSlowTitle =>
      'ViHi ಪ್ರಾರಂಭಿಸಲು ತುಂಬಾ ಸಮಯ ತೆಗೆದುಕೊಳ್ಳುತ್ತಿದೆ';

  @override
  String get splashStartupSlowMessage =>
      'ದಯವಿಟ್ಟು ನಿಮ್ಮ ಇಂಟರ್ನೆಟ್ ಸಂಪರ್ಕವನ್ನು ಪರಿಶೀಲಿಸಿ ಹಾಗೂ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ. ಅದು ಇನ್ನೂ ಸಿಲುಕಿಕೊಂಡರೆ, ಆ್ಯಪ್ ಅನ್ನು ಮುಚ್ಚಿ ಮತ್ತು ಪುನಃ ತೆರೆಯಿರಿ.';

  @override
  String get closeApp => 'ಅಪ್ಲಿಕೇಶನ್ ಮುಚ್ಚಿ';

  @override
  String get loading => 'ಲೋಡ್ ಆಗುತ್ತಿದೆ';

  @override
  String get chatUploadStartFailed =>
      'ಅಪ್‌ಲೋಡ್ ಪ್ರಾರಂಭಿಸಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಅಪ್ಲಿಕೇಶನ್ ಅನ್ನು ತೆರೆಯಿರಿ ಮತ್ತು ಮರುಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get chooseDocument => 'ಡಾಕ್ಯುಮೆಂಟ್ ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get chooseFromFiles => 'ಫೈಲ್‌ಗಳಿಂದ ಆರಿಸಿ';

  @override
  String get choosePhotoOrVideo => 'ಫೋಟೋ ಅಥವಾ ವೀಡಿಯೊ ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get messageSendFailed => 'Message ಕಳುಹಿಸಲು ವಿಫಲವಾಗಿದೆ';

  @override
  String get startConversation => 'ಸಂವಾದವನ್ನು ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get unreadMessages => 'ಓದದಿರುವ messages';

  @override
  String sendingMediaProgress(int current, int total) {
    return '$total ನ $current ಅನ್ನು ಕಳುಹಿಸಲಾಗುತ್ತಿದೆ';
  }

  @override
  String get quickChatTitle => 'ತ್ವರಿತ ಚಾಟ್';

  @override
  String get quickChatReachedLocation => 'ನಾನು ಸ್ಥಳವನ್ನು ತಲುಪಿದ್ದೇನೆ';

  @override
  String get quickChatWhenShouldArrive => 'ನಾನು ಯಾವಾಗ ಬರಬೇಕು?';

  @override
  String get quickChatShareExactAddress =>
      'ದಯವಿಟ್ಟು ನಿಖರವಾದ ವಿಳಾಸವನ್ನು ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String get quickChatCanYouFixSink => 'ನೀವು ನನ್ನ ಸಿಂಕ್ ಅನ್ನು ಸರಿಪಡಿಸಬಹುದೇ?';

  @override
  String get quickChatCanYouComeTomorrow => 'ನೀವು ನಾಳೆ ಬರಬಹುದೇ?';

  @override
  String get quickChatSimilarWorkBefore =>
      'ನೀವು ಮೊದಲು ಇದೇ ರೀತಿಯ ಕೆಲಸವನ್ನು ಮಾಡಿದ್ದೀರಾ?';

  @override
  String get sendCurrentLocation => 'ಪ್ರಸ್ತುತ ಸ್ಥಳವನ್ನು ಕಳುಹಿಸಿ';

  @override
  String get scheduleTiming => 'ವೇಳಾಪಟ್ಟಿ ಸಮಯ';

  @override
  String get chatBannerDetailsUnavailable => 'ವಿವರಗಳು ಲಭ್ಯವಿಲ್ಲ';

  @override
  String get view => 'ವೀಕ್ಷಿಸಿ';

  @override
  String get connectionRequestMessage =>
      'ನೀವು ಮತ್ತು ಈ ಬಳಕೆದಾರರು ಪ್ಲಾಟ್‌ಫಾರ್ಮ್‌ನಲ್ಲಿ ಯಾವುದೇ ಸಕ್ರಿಯ ಬುಕಿಂಗ್ ಮೂಲಕ ಸಂಪರ್ಕ ಹೊಂದಿಲ್ಲ.';

  @override
  String get allow => 'ಅನುಮತಿಸಿ';

  @override
  String get scheduledArrival => 'ನಿಗದಿತ ಆಗಮನ';

  @override
  String get yesConfirm => 'ಹೌದು, ಖಚಿತಪಡಿಸಿ';

  @override
  String get changeTime => 'ಸಮಯವನ್ನು ಬದಲಾಯಿಸಿ';

  @override
  String get selectDateTime => 'ದಿನಾಂಕ ಮತ್ತು ಸಮಯವನ್ನು ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get scheduleDialogSubtitle =>
      'ಸೇವೆಗೆ ಸೂಕ್ತ ಸಮಯ ಮತ್ತು ದಿನಾಂಕ ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get date => 'ದಿನಾಂಕ';

  @override
  String get time => 'ಸಮಯ';

  @override
  String get setScheduleAction => 'ಹೊಂದಿಸಿ';

  @override
  String get openCamera => 'ಕ್ಯಾಮರಾ ತೆರೆಯಿರಿ';

  @override
  String get location => 'ಸ್ಥಳ';

  @override
  String get file => 'ಫೈಲ್';

  @override
  String get couldNotLoadConversations =>
      'ಸಂಭಾಷಣೆಗಳನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ';

  @override
  String get postPublishedSuccessfully => 'ಪೋಸ್ಟ್ ಯಶಸ್ವಿಯಾಗಿ ಪ್ರಕಟಿಸಲಾಗಿದೆ.';

  @override
  String get postPublishRetryFailed =>
      'ಪೋಸ್ಟ್ ಮಾಡುವುದನ್ನು ಮರುಪ್ರಯತ್ನಿಸಲು ವಿಫಲವಾಗಿದೆ.';

  @override
  String get unableToLoadSharedVideos =>
      'ಹೆಚ್ಚು ಹಂಚಿಕೊಂಡ ವೀಡಿಯೊಗಳನ್ನು ಲೋಡ್ ಮಾಡಲು ಸಾಧ್ಯವಾಗುತ್ತಿಲ್ಲ';

  @override
  String get sharedListSyncFailed => 'ಹಂಚಿದ ಪಟ್ಟಿ ಸಿಂಕ್ ವಿಫಲವಾಗಿದೆ';

  @override
  String get trendingHashtags => 'ಟ್ರೆಂಡಿಂಗ್ ಹ್ಯಾಶ್‌ಟ್ಯಾಗ್‌ಗಳು';

  @override
  String get trendingSearches => 'ಟ್ರೆಂಡಿಂಗ್ ಹುಡುಕಾಟಗಳು';

  @override
  String get tryDifferentSearchTerm => 'ಬೇರೆ ಹುಡುಕಾಟ ಪದವನ್ನು ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get useDeviceLocation => 'ನಿಮ್ಮ ಸಾಧನದ ಸ್ಥಳವನ್ನು ಬಳಸಿ';

  @override
  String get noNearbyPlacesFound => 'ಯಾವುದೇ ಹತ್ತಿರದ ಸ್ಥಳಗಳು ಕಂಡುಬಂದಿಲ್ಲ';

  @override
  String get tryMovingMapOrSearchArea =>
      'ನಕ್ಷೆಯನ್ನು ಸರಿಸಲು ಅಥವಾ ಬೇರೆ ಪ್ರದೇಶವನ್ನು ಹುಡುಕಲು ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get selected => 'ಆಯ್ಕೆ ಮಾಡಲಾಗಿದೆ';

  @override
  String get googleMapsNotConfigured =>
      'Google Maps ಅನ್ನು ಕಾನ್ಫಿಗರ್ ಮಾಡಲಾಗಿಲ್ಲ.';

  @override
  String get googleMapsConfigInstructions =>
      'Add a Google Maps API key and rebuild the app.\n\nAndroid: set GOOGLE_MAPS_ANDROID_API_KEY in .env or android/local.properties.\niOS: set GOOGLE_MAPS_IOS_API_KEY in .env or ios/Flutter/Secrets.xcconfig.';

  @override
  String get musicLibraryTitle => 'ಸಂಗೀತ ಗ್ರಂಥಾಲಯ';

  @override
  String get useAction => 'ಬಳಸಿ';

  @override
  String get mediaPickerNoAlbumsMessage =>
      'ನಿಮ್ಮ ಸಾಧನದಿಂದ ಆಲ್ಬಮ್‌ಗಳು ಇಲ್ಲಿ ತೋರಿಸುತ್ತವೆ.';

  @override
  String get textTool => 'ಪಠ್ಯ';

  @override
  String get editTool => 'ಸಂಪಾದಿಸು';

  @override
  String get audioTool => 'ಆಡಿಯೋ';

  @override
  String get filterTool => 'ಫಿಲ್ಟರ್';

  @override
  String get addClipsTool => 'ಕ್ಲಿಪ್‌ಗಳನ್ನು ಸೇರಿಸಿ';

  @override
  String get close => 'ಮುಚ್ಚಿ';

  @override
  String get seePost => 'ಪೋಸ್ಟ್ ನೋಡಿ';

  @override
  String get whatHappensNext => 'ಮುಂದೆ ಏನಾಗುತ್ತದೆ?';

  @override
  String get reportReviewStep => 'ನಮ್ಮ ತಂಡ ರಿವ್ಯೂ ನಿಮ್ಮ ವರದಿ';

  @override
  String get reportActionStep => 'ಅಗತ್ಯವಿದ್ದರೆ ಕ್ರಮ ಕೈಗೊಳ್ಳಲಾಗುತ್ತದೆ';

  @override
  String get linkNotFound => 'ಲಿಂಕ್ ಕಂಡುಬಂದಿಲ್ಲ';

  @override
  String get reviewSubmittedTitle => 'ರಿವ್ಯೂ ಸಲ್ಲಿಸಲಾಗಿದೆ!';

  @override
  String get reviewSubmittedMessage =>
      'ನಿಮ್ಮ ಪ್ರತಿಕ್ರಿಯೆಗಾಗಿ ಧನ್ಯವಾದಗಳು. ಇದು ಇತರರಿಗೆ ಉತ್ತಮವಾಗಿ ಆಯ್ಕೆ ಮಾಡಲು ಸಹಾಯ ಮಾಡುತ್ತದೆ.';

  @override
  String get submittedStatus => 'ಸಲ್ಲಿಸಲಾಗಿದೆ';

  @override
  String get noPeopleFound => 'ಯಾವುದೇ ಜನರು ಕಂಡುಬಂದಿಲ್ಲ';

  @override
  String get tryDifferentNameOrUsername =>
      'ಬೇರೆ ಹೆಸರು ಅಥವಾ ಬಳಕೆದಾರ ಹೆಸರನ್ನು ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get accountDeletionPendingTitle => 'ಖಾತೆ ಅಳಿಸುವಿಕೆ ಬಾಕಿಯಿದೆ';

  @override
  String accountDeletionPendingMessage(String date) {
    return 'ನಿಮ್ಮ ಖಾತೆಯನ್ನು $date ನಲ್ಲಿ ಶಾಶ್ವತ ಅಳಿಸುವಿಕೆಗೆ ನಿಗದಿಪಡಿಸಲಾಗಿದೆ. ಈ ಗ್ರೇಸ್ ಅವಧಿಯಲ್ಲಿ ಸಾಮಾನ್ಯ ಅಪ್ಲಿಕೇಶನ್ ಪ್ರವೇಶವನ್ನು ವಿರಾಮಗೊಳಿಸಲಾಗಿದೆ.';
  }

  @override
  String get noBlockedAccounts => 'ನಿರ್ಬಂಧಿಸಿದ ಖಾತೆಗಳಿಲ್ಲ';

  @override
  String get noBlockedAccountsMessage =>
      'ನೀವು ನಿರ್ಬಂಧಿಸಿದ ಖಾತೆಗಳನ್ನು ಇಲ್ಲಿ ತೋರಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get viewDetails => 'ವಿವರಗಳನ್ನು ವೀಕ್ಷಿಸಿ';

  @override
  String chatWithUser(String userName) {
    return '$userName ಜೊತೆಗೆ ಚಾಟ್';
  }

  @override
  String ratingsReviewsSummary(int totalRatings, int totalReviews) {
    return '$totalRatings ರೇಟಿಂಗ್ ಮತ್ತು $totalReviews ರಿವ್ಯೂ ಆಧರಿಸಿ';
  }

  @override
  String get changeUsername => 'ಬಳಕೆದಾರ ಹೆಸರನ್ನು ಬದಲಾಯಿಸಿ';

  @override
  String get usernameChangeLimitMessage =>
      'ನೀವು ಪ್ರತಿ 30 ದಿನಗಳಿಗೊಮ್ಮೆ ಮಾತ್ರ ನಿಮ್ಮ ಬಳಕೆದಾರ ಹೆಸರನ್ನು ಬದಲಾಯಿಸಬಹುದು.';

  @override
  String nextUsernameChangeAllowed(String date) {
    return 'ಮುಂದಿನ ಬದಲಾವಣೆಯನ್ನು ಅನುಮತಿಸಲಾಗಿದೆ: $date';
  }

  @override
  String get profileNotFound => 'Profile ಕಂಡುಬಂದಿಲ್ಲ';

  @override
  String get sortByNewest => 'ವಿಂಗಡಿಸಿ: ಹೊಸದು';

  @override
  String get couldNotOpenEditor =>
      'ಸಂಪಾದಕವನ್ನು ತೆರೆಯಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೊಮ್ಮೆ ವೀಡಿಯೊ ಆಯ್ಕೆಮಾಡಿ.';

  @override
  String get couldNotOpenPostDetails =>
      'ಪೋಸ್ಟ್ ವಿವರಗಳನ್ನು ತೆರೆಯಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String reportReviewSubtitle(String reviewerName) {
    return '$reviewerName ನ ರಿವ್ಯೂ ನಲ್ಲಿ ಏನು ತಪ್ಪಾಗಿದೆ ಎಂದು ನಮಗೆ ತಿಳಿಸಿ.';
  }

  @override
  String get addCommentHint => 'ಕಾಮೆಂಟ್ ಸೇರಿಸಿ...';

  @override
  String get startConversationFirstComment =>
      'ಮೊದಲ ಕಾಮೆಂಟ್ ಅನ್ನು ಬಿಡುವ ಮೂಲಕ ಸಂಭಾಷಣೆಯನ್ನು ಪ್ರಾರಂಭಿಸಿ.';

  @override
  String get videoPlayerNoVideosTitle => 'ಇನ್ನೂ ಯಾವುದೇ ವೀಡಿಯೊಗಳಿಲ್ಲ';

  @override
  String get videoPlayerNoVideosMessage =>
      'ನಂತರ ಮತ್ತೆ ಪರಿಶೀಲಿಸಿ ಅಥವಾ ಅವರ ಪೋಸ್ಟ್ ಅನ್ನು ನೋಡಲು ಜನರನ್ನು ಅನುಸರಿಸಿ.';

  @override
  String get videoPlayerFeedLoadErrorTitle => 'feed ಲೋಡ್ ಆಗಲಿಲ್ಲ';

  @override
  String get findingMoreVideos => 'ಹೆಚ್ಚಿನ ವೀಡಿಯೊಗಳನ್ನು ಹುಡುಕಲಾಗುತ್ತಿದೆ...';

  @override
  String postingToUser(String username) {
    return '@$username ಗೆ ಪೋಸ್ಟ್ ಮಾಡಲಾಗುತ್ತಿದೆ';
  }

  @override
  String get replaceVideo => 'video ಅನ್ನು ಬದಲಾಯಿಸಿ';

  @override
  String get trimBeforeAddingClip =>
      'ಮತ್ತೊಂದು ಕ್ಲಿಪ್ ಸೇರಿಸುವ ಮೊದಲು 60s ಗೆ ಟ್ರಿಮ್ ಮಾಡಿ.';

  @override
  String get videoLimitReachedAddClip =>
      'ನೀವು 60s ಮಿತಿಯನ್ನು ತಲುಪಿರುವಿರಿ. ಮತ್ತೊಂದು ಕ್ಲಿಪ್ ಸೇರಿಸಲು ಟ್ರಿಮ್ ಮಾಡಿ ಅಥವಾ ಅಳಿಸಿ.';

  @override
  String get editClips => 'ಕ್ಲಿಪ್‌ಗಳನ್ನು ಸಂಪಾದಿಸಿ';

  @override
  String get exploreAudio => 'ಆಡಿಯೋ ಎಕ್ಸ್‌ಪ್ಲೋರ್ ಮಾಡಿ';

  @override
  String get tapToBrowse => 'ಬ್ರೌಸ್ ಮಾಡಲು ಟ್ಯಾಪ್ ಮಾಡಿ';

  @override
  String get swipeUpToEdit => 'ಸಂಪಾದಿಸಲು ಮೇಲಕ್ಕೆ ಸ್ವೈಪ್ ಮಾಡಿ';

  @override
  String get timelineTrimHint =>
      'ಟ್ರಿಮ್ ಮಾಡಲು ಟ್ರ್ಯಾಕ್ ಮೇಲೆ ಟ್ಯಾಪ್ ಮಾಡಿ. ಜೂಮ್ ಮಾಡಲು ಪಿಂಚ್ ಮಾಡಿ.';

  @override
  String get editorTooltipPlay => 'ಪ್ಲೇ ಮಾಡಿ';

  @override
  String get editorTooltipPause => 'ವಿರಾಮ';

  @override
  String get editorTooltipUndo => 'ರದ್ದುಮಾಡಿ';

  @override
  String get editorTooltipRedo => 'ಮತ್ತೆಮಾಡಿ';

  @override
  String get editorTooltipClose => 'ಎಡಿಟರ್ ಮುಚ್ಚಿ';

  @override
  String get editorTooltipCollapse => 'ಪೂರ್ವವೀಕ್ಷಣೆ ಕುಗ್ಗಿಸಿ';

  @override
  String get editorTooltipExport => 'ವೀಡಿಯೊ ರಫ್ತು ಮಾಡಿ';

  @override
  String get editorTooltipDelete => 'ಅಳಿಸಿ';

  @override
  String get voiceoverTool => 'ಧ್ವನಿಮುದ್ರಿಕೆ';

  @override
  String get dragToReorder => 'ಮರುಕ್ರಮಗೊಳಿಸಲು ಎಳೆಯಿರಿ';

  @override
  String get addVoiceover => 'voiceover ಸೇರಿಸಿ';

  @override
  String get addText => 'ಪಠ್ಯವನ್ನು ಸೇರಿಸಿ';

  @override
  String get noVideo => 'video ಇಲ್ಲ';

  @override
  String get filtersTool => 'ಶೋಧಕಗಳು';

  @override
  String get browseRoyaltyFreeTracks =>
      'ರಾಯಲ್ಟಿ-ಮುಕ್ತ ಟ್ರ್ಯಾಕ್‌ಗಳನ್ನು ಬ್ರೌಸ್ ಮಾಡಿ';

  @override
  String get recordVoiceover => 'ರೆಕಾರ್ಡ್ voiceover';

  @override
  String get pickFromDeviceGallery => 'ಸಾಧನ ಗ್ಯಾಲರಿಯಿಂದ ಆರಿಸಿ';

  @override
  String get redo => 'ಮತ್ತೆಮಾಡು';

  @override
  String get useRecording => 'ರೆಕಾರ್ಡಿಂಗ್ ಬಳಸಿ';

  @override
  String get adjust => 'ಹೊಂದಿಸಿ';

  @override
  String get brightness => 'ಹೊಳಪು';

  @override
  String get contrast => 'ಕಾಂಟ್ರಾಸ್ಟ್';

  @override
  String get addTool => 'ಸೇರಿಸಿ';

  @override
  String get stickersTool => 'ಸ್ಟಿಕ್ಕರ್‌ಗಳು';

  @override
  String get reorderTool => 'ಮರುಕ್ರಮಗೊಳಿಸಿ';

  @override
  String get captionsTool => 'ಶೀರ್ಷಿಕೆಗಳು';

  @override
  String get drawTool => 'ಎಳೆಯಿರಿ';

  @override
  String get adjustTool => 'ಹೊಂದಿಸಿ';

  @override
  String get linksTool => 'ಲಿಂಕ್‌ಗಳು';

  @override
  String get delete => 'ಅಳಿಸಿ';

  @override
  String get cropTool => 'ಬೆಳೆ';

  @override
  String get splitTool => 'ವಿಭಜನೆ';

  @override
  String get replaceTool => 'ಬದಲಾಯಿಸಿ';

  @override
  String get currentLocationSection => 'ಪ್ರಸ್ತುತ ಸ್ಥಳ';

  @override
  String get defaultAddress => 'ಡೀಫಾಲ್ಟ್ ವಿಳಾಸ';

  @override
  String get workRadiusSection => 'ಕೆಲಸದ ತ್ರಿಜ್ಯ';

  @override
  String get savedAddressesSection => 'ಉಳಿಸಿದ ವಿಳಾಸಗಳು';

  @override
  String get addNew => 'ಹೊಸದನ್ನು ಸೇರಿಸಿ';

  @override
  String get work => 'ಕೆಲಸ';

  @override
  String get accountSetupTitle => 'ನಿಮ್ಮ ಖಾತೆಯನ್ನು ಸೆಟ್ ಅಪ್ ಮಾಡಿ';

  @override
  String get accountSetupSubtitle =>
      'ಜನರು ಯಾರೊಂದಿಗೆ ಮಾತನಾಡುತ್ತಿದ್ದಾರೆಂದು ತಿಳಿಯಲು ಬೇಕಾದ ಕೆಲವೇ ವಿವರಗಳು.';

  @override
  String get accountSetupDisplayNameLabel => 'ತೋರಿಸುವ ಹೆಸರು';

  @override
  String get accountSetupDisplayNameHint => 'ನಿಮ್ಮ ಹೆಸರು';

  @override
  String get accountSetupDisplayNameHelper =>
      'ಇದು ನಿಮ್ಮ profile ನಲ್ಲಿ ಕಾಣಿಸುತ್ತದೆ. ನಂತರ ನೀವು ಇದನ್ನು ಬದಲಾಯಿಸಬಹುದು.';

  @override
  String get accountSetupBirthdayLabel => 'ಹುಟ್ಟುಹಬ್ಬ';

  @override
  String get accountSetupBirthdayHelper =>
      'ನೀವು ಆಪ್ ಬಳಸಲು ಸಾಕಷ್ಟು ವಯಸ್ಸಿನವರೇ ಎಂದು ದೃಢಪಡಿಸಲು ViHi ಇದನ್ನು ಬಳಸುತ್ತದೆ.';

  @override
  String get accountSetupDisplayNameError =>
      'ದಯವಿಟ್ಟು ನಿಮ್ಮ ತೋರಿಸುವ ಹೆಸರನ್ನು ನಮೂದಿಸಿ.';

  @override
  String get accountSetupUsernameError =>
      'ಬಳಕೆದಾರ ಹೆಸರನ್ನು ರಚಿಸಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get firstUseChoiceTitle => 'ViHi ದಿನನಿತ್ಯದ ಸಹಾಯವನ್ನು ಸುಲಭಗೊಳಿಸುತ್ತದೆ';

  @override
  String get firstUseChoiceSubtitle =>
      'ನೀವು ಮಾಡಿಸಬೇಕಾದ ಕೆಲಸದ ಚಿಕ್ಕ ವೀಡಿಯೊ ಪೋಸ್ಟ್ ಮಾಡಿ, ಅಥವಾ ಹತ್ತಿರದಲ್ಲಿ ನೀವು ಮಾಡಬಹುದಾದ ಕೆಲಸ ನೋಡಿ.';

  @override
  String get firstUseGetHelpBody =>
      'ನೀವು ಮಾಡಿಸಬೇಕಾದ ಕೆಲಸವನ್ನು ಚಿಕ್ಕ ವೀಡಿಯೊದಲ್ಲಿ ತೋರಿಸಿ. ಹತ್ತಿರದ ಪ್ರೊ ಆಫರ್‌ಗಳನ್ನು ಕಳುಹಿಸಬಹುದು.';

  @override
  String get firstUseFindWorkTitle => 'ಹತ್ತಿರದಲ್ಲಿ ಕೆಲಸ ಹುಡುಕಿ';

  @override
  String get firstUseServiceAcRepair => 'AC ದುರಸ್ತಿ';

  @override
  String get firstUseServiceHomeCleaning => 'ಮನೆ ಸ್ವಚ್ಛತೆ';

  @override
  String get firstUseServiceWaterPurifier => 'ವಾಟರ್ ಪ್ಯುರಿಫೈಯರ್';

  @override
  String get firstUseClientIntroTitle =>
      'ನೀವು ಮಾಡಿಸಬೇಕಾದ ಕೆಲಸವನ್ನು ತೋರಿಸಿ. ಆಫರ್‌ಗಳನ್ನು ವೇಗವಾಗಿ ಪಡೆಯಿರಿ.';

  @override
  String get firstUseClientIntroBody =>
      'ಚಿಕ್ಕ ವೀಡಿಯೊವನ್ನು ರೆಕಾರ್ಡ್ ಅಥವಾ ಅಪ್‌ಲೋಡ್ ಮಾಡಿ, ಹೀಗಾಗಿ ಹತ್ತಿರದ ಪ್ರೊ task ಅರ್ಥಮಾಡಿಕೊಂಡು ಸ್ಪಷ್ಟವಾಗಿ ಉತ್ತರಿಸಬಹುದು.';

  @override
  String get firstUseClientInfoTitle => 'ಮುಂದೇನು ಆಗುತ್ತದೆ';

  @override
  String get firstUseClientInfoBody =>
      'ಪೋಸ್ಟ್ ಮಾಡುವ ಮೊದಲು ಸ್ಥಳ, ತುರ್ತುತನ ಮತ್ತು ಬಜೆಟ್ ಮುಂತಾದ ವಿವರಗಳನ್ನು ಸೇರಿಸಲು ನಾವು ನಿಮಗೆ ಸಹಾಯ ಮಾಡುತ್ತೇವೆ.';

  @override
  String get firstUseClientCta => 'ಆ್ಯಪ್ ತೋರಿಸಿ';

  @override
  String get firstUseProIntroTitle => 'ಹತ್ತಿರದಲ್ಲಿ ನೀವು ಮಾಡಬಹುದಾದ ಕೆಲಸ ಹುಡುಕಿ';

  @override
  String get firstUseProTrustBody =>
      'ನಿಮ್ಮ profile ಪೂರ್ಣಗೊಳಿಸಿ ಮತ್ತು ನಂತರ ಕೆಲಸದ ವೀಡಿಯೊಗಳನ್ನು ಸೇರಿಸಿ, ಹೀಗಾಗಿ ಜನರು ನಿಮ್ಮನ್ನು ಆಯ್ಕೆ ಮಾಡಬಹುದು.';

  @override
  String get firstUseProCta => 'ವಿನಂತಿಗಳನ್ನು ನೋಡಿ';

  @override
  String get acceptedChatSafetyTitle => 'ಕೆಲಸ ಆರಂಭವಾಗುವ ಮೊದಲು';

  @override
  String get acceptedChatSafetyClientStep2Title => 'ಕೆಲಸ ಮುಗಿದ ನಂತರ ಪಾವತಿಸಿ';

  @override
  String get acceptedChatSafetyClientStep2Body =>
      'ಕೆಲಸ ಪೂರ್ಣಗೊಂಡು ನೀವು ತೃಪ್ತರಾಗಿದ್ದಾಗ ಮಾತ್ರ ಹಣ ವರ್ಗಾಯಿಸಿ.';

  @override
  String get acceptedChatSafetyClientStep3Title => 'ತೃಪ್ತಿಯಾದಾಗ ಮಾತ್ರ ಪಾವತಿಸಿ';

  @override
  String get acceptedChatSafetyClientStep3Body =>
      'ಎಂದಿಗೂ ಮುಂಗಡ ನೀಡಬೇಡಿ. ಕೆಲಸ ಮುಗಿದು ಪಾವತಿಸಿದ ನಂತರವೇ ನಿಮ್ಮ ಕಂಪ್ಲೀಶನ್ ಕೋಡ್ ಹಂಚಿಕೊಳ್ಳಿ.';

  @override
  String get acceptedChatSafetyProStep1Title => 'ಕೆಲಸದ ವಿವರಗಳನ್ನು ದೃಢಪಡಿಸಿ';

  @override
  String get acceptedChatSafetyProStep1Body =>
      'ಆರಂಭಿಸುವ ಮೊದಲು ಚಾಟ್ ನಲ್ಲಿ ಸಮಯ, ಸ್ಥಳ, ಕೆಲಸದ ವ್ಯಾಪ್ತಿ ಮತ್ತು ಬೆಲೆಯನ್ನು ದೃಢಪಡಿಸಿ.';

  @override
  String get acceptedChatSafetyProStep2Title => 'ಮೊದಲು ಕೆಲಸವನ್ನು ಪೂರ್ಣಗೊಳಿಸಿ';

  @override
  String get acceptedChatSafetyProStep2Body =>
      'ಕೆಲಸ ಮುಗಿದ ನಂತರ ಮಾತ್ರ ಪೂರ್ಣಗೊಳಿಸುವ ದೃಢೀಕರಣವನ್ನು ಕೇಳಿ.';

  @override
  String get acceptedChatSafetyProStep3Title => 'ಎಲ್ಲವನ್ನೂ ViHi ಯಲ್ಲೇ ಇರಿಸಿ';

  @override
  String get acceptedChatSafetyProStep3Body =>
      'ViHi ಚಾಟ್ ಬಳಸಿ, ಹೀಗಾಗಿ ಎರಡು ಕಡೆಗಳೂ ಕೆಲಸವನ್ನು ಸ್ಪಷ್ಟವಾಗಿ ಟ್ರ್ಯಾಕ್ ಮಾಡಬಹುದು.';

  @override
  String get acceptedChatSafetyGotIt => 'ಅರ್ಥವಾಯಿತು';

  @override
  String get createPostHelpMeChoose => 'ಆಯ್ಕೆ ಮಾಡಲು ನನಗೆ ಸಹಾಯ ಮಾಡಿ';

  @override
  String get createPostHelpTitle => 'ನಾನು ಯಾವುದನ್ನು ಆಯ್ಕೆ ಮಾಡಬೇಕು?';

  @override
  String get createPostHelpShareVideoTitle => 'ವೀಡಿಯೊ ಹಂಚಿಕೊಳ್ಳಿ';

  @override
  String get createPostHelpShareVideoBody =>
      'ಅಪ್‌ಡೇಟ್‌ಗಳು, ಕೆಲಸದ ಮಾದರಿಗಳು, ಸಲಹೆಗಳು ಅಥವಾ ಸಾಮಾನ್ಯ ವೀಡಿಯೊಗಳಿಗೆ ಇದನ್ನು ಬಳಸಿ. ಜನರು ನೋಡಬಹುದು, ಲೈಕ್ ಮಾಡಬಹುದು, ಕಾಮೆಂಟ್ ಮಾಡಬಹುದು ಮತ್ತು ಹಂಚಿಕೊಳ್ಳಬಹುದು.';

  @override
  String get createPostHelpShareVideoExamples =>
      'ಚಿಕ್ಕ repair tip, ಕೆಲಸದ sample, ಮೊದಲು-ನಂತರದ ವೀಡಿಯೊ, ಅಥವಾ ಸಾಮಾನ್ಯ update.';

  @override
  String get createPostHelpRequestHelpTitle => 'task ಪೋಸ್ಟ್ ಮಾಡಿ';

  @override
  String get createPostHelpExamplesLabel => 'ಉದಾಹರಣೆಗಳು';

  @override
  String get firstUseFeedClientNudgeTitle => 'task ಪೋಸ್ಟ್ ಮಾಡಲು ಸಿದ್ಧವೇ?';

  @override
  String get firstUseFeedClientNudgeBody =>
      'ಚಿಕ್ಕ ವೀಡಿಯೊ task ಪೋಸ್ಟ್ ಮಾಡಲು ಪ್ಲಸ್ ಟ್ಯಾಪ್ ಮಾಡಿ. ಹತ್ತಿರದ ಪ್ರೊ ಆಫರ್‌ಗಳನ್ನು ಕಳುಹಿಸಬಹುದು.';

  @override
  String get firstUseFeedClientNudgeCta => 'task ಪೋಸ್ಟ್ ಮಾಡಿ';

  @override
  String get firstUseFeedProNudgeTitle => 'feed ನಿಂದ ಕೆಲಸ ಹುಡುಕಿ';

  @override
  String firstUseCoachStepOf(int current, int total) {
    return '$totalರಲ್ಲಿ ಹಂತ $current';
  }

  @override
  String get firstUseCoachGotIt => 'ಅರ್ಥವಾಯಿತು';

  @override
  String get firstUseCoachClientPostTitle => 'task ಪೋಸ್ಟ್ ಮಾಡಿ';

  @override
  String get firstUseCoachClientPostBody =>
      'ಕೆಲಸ ಮಾಡಿಸಬೇಕಾದಾಗ ಪ್ಲಸ್ ಟ್ಯಾಪ್ ಮಾಡಿ. task ಪೋಸ್ಟ್ ಮಾಡಿ ಆಯ್ಕೆ ಮಾಡಿ, ಹತ್ತಿರದ ಪ್ರೊ ಗಾಗಿ ಚಿಕ್ಕ ವೀಡಿಯೊ ಹಂಚಿಕೊಳ್ಳಿ.';

  @override
  String get firstUseCoachClientInboxTitle => 'ಉತ್ತರಗಳನ್ನು ಗಮನಿಸಿ';

  @override
  String get firstUseCoachClientInboxBody =>
      'messages ಮತ್ತು ಸ್ವೀಕರಿಸಿದ ಕೆಲಸದ ಚಾಟ್ ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತವೆ.';

  @override
  String get firstUseCoachClientQuotesTitle => 'ಆಫರ್‌ಗಳನ್ನು ಹೋಲಿಸಿ';

  @override
  String get firstUseCoachProLanguageTitle => 'ಭಾಷಾ ಸಹಾಯ ಬಳಸಿ';

  @override
  String get firstUseCoachProLanguageBody =>
      'ವಿನಂತಿಯನ್ನು ಸ್ಪಷ್ಟವಾಗಿ ಅರ್ಥಮಾಡಿಕೊಳ್ಳಲು captions ಅಥವಾ ಮೂಲವನ್ನು ನೋಡಿ ಬಳಸಿ.';

  @override
  String get firstUseCoachProInboxTitle => 'ಪೋಸ್ಟರ್ ಜೊತೆ ಚಾಟ್ ಮಾಡಿ';

  @override
  String get firstUseMediaPickerNudgeTitle => 'ಸ್ಪಷ್ಟ ವೀಡಿಯೊದಿಂದ ಆರಂಭಿಸಿ';

  @override
  String get firstUseMediaPickerNudgeBody =>
      'ಸಮಸ್ಯೆಯನ್ನು ರೆಕಾರ್ಡ್ ಮಾಡಿ ಅಥವಾ ಮಾಡಬೇಕಾದ ಕೆಲಸವನ್ನು ತೋರಿಸುವ ಚಿಕ್ಕ ವೀಡಿಯೊವನ್ನು ಆಯ್ಕೆ ಮಾಡಿ.';

  @override
  String get firstUsePostDetailsNudgeTitle => 'ಪೋಸ್ಟ್ ಮಾಡುವ ಮೊದಲು ರಿವ್ಯೂ ಮಾಡಿ';

  @override
  String get firstUsePostDetailsNudgeBody =>
      'ಶೀರ್ಷಿಕೆ, ವಿವರಣೆ, ಸ್ಥಳ, ತುರ್ತುತನ ಮತ್ತು ಬಜೆಟ್ ಪರಿಶೀಲಿಸಿ. ಲೈವ್ ಆಗುವ ಮೊದಲು ಯಾವುದನ್ನಾದರೂ ಸಂಪಾದಿಸಬಹುದು.';

  @override
  String get firstUseInboxNudgeTitle => 'ಕೆಲಸದ ಚಾಟ್‌ಗಳನ್ನು ಇಲ್ಲಿ ಇರಿಸಿ';

  @override
  String get firstUseInboxNudgeBody =>
      'ಪ್ರಶ್ನೆಗಳು, ಆಫರ್‌ಗಳು ಮತ್ತು ಸ್ವೀಕರಿಸಿದ ಕೆಲಸಗಳು ಇನ್‌ಬಾಕ್ಸ್‌ನಲ್ಲಿ ಉಳಿಯುತ್ತವೆ, ಹೀಗಾಗಿ ಎರಡು ಕಡೆಗಳೂ ಸಂಭಾಷಣೆಯನ್ನು ಟ್ರ್ಯಾಕ್ ಮಾಡಬಹುದು.';

  @override
  String get firstUseProfileTrustNudgeTitle => 'ವಿಶ್ವಾಸವನ್ನು ವೇಗವಾಗಿ ನಿರ್ಮಿಸಿ';

  @override
  String get firstUseProfileTrustNudgeBody =>
      'ಫೋಟೋ, profile ವಿವರಗಳು ಮತ್ತು ಕೆಲಸದ ವೀಡಿಯೊಗಳನ್ನು ಸೇರಿಸಿ, ಹೀಗಾಗಿ ಜನರು ನಿಮ್ಮನ್ನು ಆಯ್ಕೆ ಮಾಡಲು ವಿಶ್ವಾಸಪಡುತ್ತಾರೆ.';

  @override
  String get firstUseProfileTrustNudgeCta => 'profile ಸಂಪಾದಿಸಿ';

  @override
  String get workflowActionRequestStart => 'ಕೆಲಸ ಪ್ರಾರಂಭಿಸಿ';

  @override
  String get workflowActionApproveStart => 'ಪ್ರಾರಂಭ ಅನುಮೋದಿಸಿ';

  @override
  String get workflowActionImFinished => 'ಕೆಲಸ ಮುಗಿದಿದೆ';

  @override
  String get workflowActionPay => 'ಪಾವತಿಸಿ';

  @override
  String workflowActionPayAmount(String amount) {
    return '$amount ಪಾವತಿಸಿ';
  }

  @override
  String get workflowActionLeaveReview => 'ರಿವ್ಯೂ ಬರೆಯಿರಿ';

  @override
  String get workflowActionContinue => 'ಮುಂದುವರಿಸಿ';

  @override
  String get workflowHeadlineStartRequested => 'ಪ್ರಾರಂಭದ ವಿನಂತಿ';

  @override
  String get workflowHeadlineInProgress => 'ಕೆಲಸ ನಡೆಯುತ್ತಿದೆ';

  @override
  String get workflowHeadlineWorkFinished => 'ಕೆಲಸ ಮುಗಿದಿದೆ';

  @override
  String get workflowHeadlineCancellationRequested => 'ರದ್ದತಿ ವಿನಂತಿ';

  @override
  String workflowBodyStartApprovalClient(String name) {
    return '$name ಪ್ರಾರಂಭಿಸಲು ಸಿದ್ಧ. ಸಿದ್ಧವಾದಾಗ ಪ್ರಾರಂಭ ಅನುಮೋದಿಸಿ.';
  }

  @override
  String workflowBodyStartApprovalPro(String name) {
    return 'ಪ್ರಾರಂಭದ ವಿನಂತಿ ಕಳುಹಿಸಲಾಗಿದೆ. $name ಅವರ ಅನುಮೋದನೆಗಾಗಿ ಕಾಯಲಾಗುತ್ತಿದೆ.';
  }

  @override
  String workflowBodyInProgressPro(String name) {
    return '$name ಪ್ರಾರಂಭ ಅನುಮೋದಿಸಿದ್ದಾರೆ. ಕೆಲಸ ಪರಿಶೀಲನೆಗೆ ಸಿದ್ಧವಾದಾಗ \'ಕೆಲಸ ಮುಗಿದಿದೆ\' ಒತ್ತಿ.';
  }

  @override
  String workflowBodyInProgressClient(String name) {
    return '$name ಕೆಲಸ ಪ್ರಾರಂಭಿಸಿದ್ದಾರೆ. ಮುಗಿದಾಗ ಅವರು ನಿಮಗೆ ತಿಳಿಸುತ್ತಾರೆ.';
  }

  @override
  String get workflowBodyCancellationRequestedSelf =>
      'ರದ್ದತಿ ವಿನಂತಿ ಕಳುಹಿಸಲಾಗಿದೆ. ಸಪೋರ್ಟ್ ಪರಿಶೀಲನೆಗಾಗಿ ಕಾಯಲಾಗುತ್ತಿದೆ.';

  @override
  String workflowPriceFinal(String price) {
    return 'ಅಂತಿಮ ಬೆಲೆ: $price';
  }

  @override
  String workflowPriceGeneric(String price) {
    return 'ಬೆಲೆ: $price';
  }

  @override
  String get workflowPeerFallbackName => 'ಅವರು';

  @override
  String get workflowSnackbarStartRequested => 'ಪ್ರಾರಂಭದ ವಿನಂತಿ ಕಳುಹಿಸಲಾಗಿದೆ';

  @override
  String workflowSnackbarFinishRequested(String name) {
    return 'ಕೆಲಸ ಮುಗಿದಿದೆ ಎಂದು ಗುರುತಿಸಲಾಗಿದೆ. $name ಅವರಿಗಾಗಿ ಕಾಯಲಾಗುತ್ತಿದೆ.';
  }

  @override
  String workflowPayConfirmTitle(String amount) {
    return '$amount ಪಾವತಿಸುವುದೇ?';
  }

  @override
  String workflowPayConfirmBody(String amount, String name) {
    return 'ಇದರಿಂದ ಎಸ್ಕ್ರೋದಿಂದ $amount ಮೊತ್ತವನ್ನು $name ಅವರಿಗೆ ಬಿಡುಗಡೆ ಮಾಡಲಾಗುತ್ತದೆ ಮತ್ತು ಬುಕ್ಕಿಂಗ್ ಪೂರ್ಣಗೊಳ್ಳುತ್ತದೆ.';
  }

  @override
  String get escrowBookingTitle => 'ಈ ಬುಕ್ಕಿಂಗ್ ಅನ್ನು ಸುರಕ್ಷಿತಗೊಳಿಸಿ';

  @override
  String escrowBookingSubtitle(String name) {
    return '$name ಅವರನ್ನು ದೃಢೀಕರಿಸಲು ಈಗ ಮುಂಗಡ ಪಾವತಿಸಿ. ಅದನ್ನು ಎಸ್ಕ್ರೋದಲ್ಲಿ ಸುರಕ್ಷಿತವಾಗಿ ಇರಿಸಲಾಗುತ್ತದೆ.';
  }

  @override
  String get escrowBookingServiceRow => 'ಸೇವೆಯ ಬೆಲೆ';

  @override
  String get escrowBookingFeeRow => 'ಪ್ಲಾಟ್‌ಫಾರ್ಮ್ ಶುಲ್ಕ';

  @override
  String get escrowBookingTotalRow => 'ಈಗ ಪಾವತಿಸಬೇಕಾದ ಒಟ್ಟು';

  @override
  String escrowBookingProtection(String name) {
    return 'ನಿಮ್ಮ ಹಣವನ್ನು ViHi ಇರಿಸಿಕೊಳ್ಳುತ್ತದೆ ಮತ್ತು ಕೆಲಸ ಮುಗಿದ ನಂತರವೇ $name ಅವರಿಗೆ ಬಿಡುಗಡೆ ಮಾಡಲಾಗುತ್ತದೆ.';
  }

  @override
  String escrowBookingPayCta(String amount) {
    return '$amount ಸುರಕ್ಷಿತವಾಗಿ ಪಾವತಿಸಿ';
  }

  @override
  String get mockCheckoutTitle => 'ಸುರಕ್ಷಿತ ಚೆಕ್‌ಔಟ್';

  @override
  String get mockCheckoutTestModeBanner =>
      'ಟೆಸ್ಟ್ ಮೋಡ್ - ನಿಜವಾದ ಹಣ ವರ್ಗಾವಣೆಯಾಗುವುದಿಲ್ಲ';

  @override
  String get mockCheckoutAmountCaption => 'ಪಾವತಿಸಬೇಕಾದ ಮೊತ್ತ';

  @override
  String mockCheckoutPayCta(String amount) {
    return '$amount ಪಾವತಿಸಿ';
  }

  @override
  String get mockCheckoutCancel => 'ಪಾವತಿ ರದ್ದುಮಾಡಿ';

  @override
  String get escrowCheckoutCancelled =>
      'ಪಾವತಿ ರದ್ದಾಗಿದೆ - ನಿಮ್ಮ ಬುಕ್ಕಿಂಗ್ ಇನ್ನೂ ದೃಢೀಕರಿಸಿಲ್ಲ.';

  @override
  String escrowAdvancePaid(String name) {
    return 'ಮುಂಗಡ ಪಾವತಿಸಲಾಗಿದೆ - $name ಈಗ ಕೆಲಸ ಪ್ರಾರಂಭಿಸಬಹುದು.';
  }

  @override
  String get workflowActionPayAdvance => 'ಮುಂಗಡ ಪಾವತಿಸಿ';

  @override
  String workflowActionPayAdvanceAmount(String amount) {
    return 'ಮುಂಗಡ $amount ಪಾವತಿಸಿ';
  }

  @override
  String get workflowActionRaiseDispute => 'ಸಮಸ್ಯೆಯನ್ನು ವರದಿ ಮಾಡಿ';

  @override
  String get workflowSnackbarDisputeRaised =>
      'ವರದಿ ಮಾಡಲಾಗಿದೆ - ನಮ್ಮ ತಂಡ ಇದನ್ನು ರಿವ್ಯೂ ಮಾಡುತ್ತದೆ.';

  @override
  String get workflowDisputeTitle => 'ಸಮಸ್ಯೆಯನ್ನು ವರದಿ ಮಾಡಿ';

  @override
  String workflowDisputeHint(String name) {
    return '$name ಅವರೊಂದಿಗೆ ಏನು ತಪ್ಪಾಯಿತು ಎಂದು ನಮಗೆ ತಿಳಿಸಿ. ನಾವು ಪರಿಶೀಲಿಸುವವರೆಗೆ ನಿಮ್ಮ ಪಾವತಿ ಎಸ್ಕ್ರೋದಲ್ಲಿ ಸುರಕ್ಷಿತವಾಗಿ ಉಳಿಯುತ್ತದೆ.';
  }

  @override
  String get workflowDisputeFieldHint => 'ಸಮಸ್ಯೆಯನ್ನು ವಿವರಿಸಿ';

  @override
  String get workflowDisputeSubmit => 'ವರದಿ ಸಲ್ಲಿಸಿ';

  @override
  String get workflowHeadlineAwaitingAdvance => 'ದೃಢೀಕರಿಸಲು ಪಾವತಿಸಿ';

  @override
  String get workflowHeadlineDisputeRaised => 'ರಿವ್ಯೂದಲ್ಲಿದೆ';

  @override
  String workflowBodyAwaitingAdvanceClient(String name) {
    return '$name ಅವರನ್ನು ದೃಢೀಕರಿಸಿ ಬುಕ್ಕಿಂಗ್ ಖಚಿತಪಡಿಸಲು ಮುಂಗಡ ಪಾವತಿಸಿ.';
  }

  @override
  String workflowBodyAwaitingAdvanceClientWithPrice(String name, String price) {
    return '$name ಅವರನ್ನು ದೃಢೀಕರಿಸಿ ಬುಕ್ಕಿಂಗ್ ಖಚಿತಪಡಿಸಲು $price ಪಾವತಿಸಿ.';
  }

  @override
  String workflowBodyAwaitingAdvancePro(String name) {
    return '$name ಮುಂಗಡ ಪಾವತಿಸಿ ಬುಕ್ಕಿಂಗ್ ದೃಢೀಕರಿಸಲು ಕಾಯಲಾಗುತ್ತಿದೆ.';
  }

  @override
  String workflowBodyDisputeRaised(String name) {
    return 'ನಮ್ಮ ತಂಡವು $name ಅವರೊಂದಿಗಿನ ಈ ಬುಕ್ಕಿಂಗ್ ಅನ್ನು ರಿವ್ಯೂ ಮಾಡುತ್ತಿದೆ. ಇದು ಬಗೆಹರಿಯುವವರೆಗೆ ನಿಮ್ಮ ಪಾವತಿ ಎಸ್ಕ್ರೋದಲ್ಲಿ ಉಳಿಯುತ್ತದೆ.';
  }

  @override
  String get escrowChipPending => 'ಮುಂಗಡ ಬಾಕಿ ಇದೆ';

  @override
  String get escrowChipHeld => 'ಎಸ್ಕ್ರೋದಲ್ಲಿದೆ';

  @override
  String get escrowChipReleasing => 'ಬಿಡುಗಡೆಯಾಗುತ್ತಿದೆ';

  @override
  String get escrowChipPaidOut => 'ಪಾವತಿಸಲಾಗಿದೆ';

  @override
  String get escrowChipRefunded => 'ಮರುಪಾವತಿಸಲಾಗಿದೆ';

  @override
  String get escrowChipFailed => 'ಪಾವತಿ ವಿಫಲವಾಗಿದೆ';

  @override
  String get categoryMakeup => 'ಮೇಕಪ್';

  @override
  String get categoryHair => 'Hair';

  @override
  String get categorySalon => 'Salon';

  @override
  String get categorySpa => 'Spa';

  @override
  String get categoryDecor => 'ಅಲಂಕಾರ';

  @override
  String get becomeProviderTitle => 'ಸೇವಾದಾತರಾಗಿ';

  @override
  String get becomeProviderSubtitle =>
      'ಕಾರ್ಯಕ್ರಮ ಬುಕಿಂಗ್‌ಗಳನ್ನು ಸ್ವೀಕರಿಸಲು ಪ್ರಾರಂಭಿಸಲು ನಿಮ್ಮ ಸೇವಾದಾತ profile ಅನ್ನು ಹೊಂದಿಸಿ. ಎಲ್ಲವನ್ನೂ ನೀವು ನಂತರ ಸಂಪಾದಿಸಬಹುದು.';

  @override
  String get becomeProviderCategoriesLabel => 'ನೀವು ಏನು ನೀಡುತ್ತೀರಿ?';

  @override
  String get becomeProviderHeadlineLabel => 'ನಿಮ್ಮ ಶೀರ್ಷಿಕೆ';

  @override
  String get becomeProviderHeadlineHint =>
      'ಉದಾ. ವಧುವಿನ ಮೇಕಪ್ ಕಲಾವಿದೆ · 8 ವರ್ಷಗಳು';

  @override
  String becomeProviderServiceAreaNote(String city) {
    return 'ನೀವು $city ನಲ್ಲಿ ಬುಕಿಂಗ್‌ಗಳನ್ನು ಸ್ವೀಕರಿಸುತ್ತೀರಿ.';
  }

  @override
  String get becomeProviderKycNote =>
      'ನಿಮ್ಮ ViHi ಪರಿಶೀಲನೆ ಮುಂದುವರಿಯುತ್ತದೆ - ಯಾವುದೇ ಹೆಚ್ಚುವರಿ ದಾಖಲೆಗಳಿಲ್ಲ.';

  @override
  String get becomeProviderCta => 'ಲೈವ್ ಆಗಿ';

  @override
  String get becomeProviderError =>
      'ನಿಮ್ಮ ಸೇವಾದಾತ profile ಹೊಂದಿಸಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get becomeProviderSuccess =>
      'ನೀವು ಲೈವ್ ಆಗಿದ್ದೀರಿ! ಗ್ರಾಹಕರು ಈಗ ನಿಮ್ಮನ್ನು ಹುಡುಕಿ ಬುಕ್ ಮಾಡಬಹುದು.';

  @override
  String get becomeProviderSubmitCta => 'Submit application';

  @override
  String get becomeProviderSubmitted =>
      'Application submitted! We\'ll review it and let you know.';

  @override
  String get becomeProviderVerifyTitle => 'Verify your identity';

  @override
  String get becomeProviderVerifySubtitle =>
      'Complete both checks to submit your application. We use these to keep ViHi safe for clients.';

  @override
  String get becomeProviderVerifySelfieStep => 'Selfie check';

  @override
  String get becomeProviderVerifyAadhaarStep => 'Aadhaar verification';

  @override
  String get becomeProviderGateDetails =>
      'Add your services and a headline to continue.';

  @override
  String get becomeProviderGateSelfie =>
      'Complete the selfie check to continue.';

  @override
  String get becomeProviderGateAadhaar =>
      'Complete Aadhaar verification to submit.';

  @override
  String get becomeProCardStartTitle => 'Become a pro';

  @override
  String get becomeProCardStartSubtitle =>
      'Offer your services and start earning on ViHi.';

  @override
  String get becomeProCardResumeTitle => 'Finish your application';

  @override
  String get becomeProCardResumeSubtitle =>
      'Pick up where you left off and submit for review.';

  @override
  String get becomeProCardPendingTitle => 'Application under review';

  @override
  String get becomeProCardPendingSubtitle =>
      'We\'re reviewing your details. You\'ll be notified once it\'s approved.';

  @override
  String get becomeProCardRejectedTitle => 'Application needs changes';

  @override
  String get becomeProCardRejectedSubtitle =>
      'Update your details and resubmit your application.';

  @override
  String get becomeProCardRejectedCta => 'Edit & resubmit';

  @override
  String get becomeProCardBlockedTitle => 'Application closed';

  @override
  String get becomeProCardBlockedSubtitle =>
      'Your provider application can\'t be resubmitted. Contact support if you think this is a mistake.';

  @override
  String get becomeProCardSuspendedTitle => 'Pro account suspended';

  @override
  String get becomeProCardSuspendedSubtitle =>
      'Your provider profile is temporarily unavailable.';

  @override
  String get becomeProCardSwitchTitle => 'Switch to pro mode';

  @override
  String get becomeProCardSwitchSubtitle =>
      'Manage your jobs, storefront and availability.';

  @override
  String get becomeProCardReasonLabel => 'Reason';

  @override
  String get providerWelcomeEyebrow => 'YOU\'RE APPROVED';

  @override
  String get providerWelcomeTitle => 'Welcome to ViHi Pro';

  @override
  String get providerWelcomeBody =>
      'Your provider profile is live. Set your availability, add packages, and start receiving bookings.';

  @override
  String get providerWelcomeStepAvailability => 'Set your working hours';

  @override
  String get providerWelcomeStepPackages => 'Add your service packages';

  @override
  String get providerWelcomeStepStorefront => 'Polish your storefront';

  @override
  String get providerWelcomeCta => 'Go to dashboard';

  @override
  String get providerJourneyHeadline => 'Become a ViHi Pro';

  @override
  String get providerJourneySubtitle =>
      'Set up your profile, verify your identity, and start taking bookings. About 5 minutes - pause anytime, we save your progress.';

  @override
  String providerJourneyProgress(int done, int total) {
    return '$done of $total steps done';
  }

  @override
  String get providerJourneyStepServices => 'Your services';

  @override
  String get providerJourneyStepServicesDesc => 'What you offer';

  @override
  String get providerJourneyStepProfile => 'Your profile';

  @override
  String get providerJourneyStepProfileDesc => 'Headline & work area';

  @override
  String get providerJourneyStepSelfie => 'Selfie check';

  @override
  String get providerJourneyStepSelfieDesc => 'A quick liveness video';

  @override
  String get providerJourneyStepAadhaar => 'Aadhaar verification';

  @override
  String get providerJourneyStepAadhaarDesc => 'Verify your ID securely';

  @override
  String get providerJourneyStepReview => 'Review & submit';

  @override
  String get providerJourneyStepReviewDesc => 'Check everything and apply';

  @override
  String get providerJourneyStepLockedSelfie => 'Finish the selfie check first';

  @override
  String get providerJourneyCtaStart => 'Get started';

  @override
  String get providerJourneyCtaContinue => 'Continue';

  @override
  String get providerJourneyCtaRetry => 'Try again';

  @override
  String get providerJourneyStepVerifying =>
      'Verifying… this can take a moment';

  @override
  String get providerJourneyStepNeedsRetry => 'Needs another try';

  @override
  String get providerJourneyVerifyingTitle => 'Verifying your details';

  @override
  String get providerJourneyVerifyingNote =>
      'This usually takes a few moments. You can leave - your progress updates here automatically.';

  @override
  String get providerJourneyWhyVerify =>
      'Why we verify: it keeps ViHi safe for clients and builds trust in your profile.';

  @override
  String get providerJourneyStartOver => 'Start over';

  @override
  String get providerJourneyStartOverTitle => 'Start over?';

  @override
  String get providerJourneyStartOverBody =>
      'This clears your saved details and takes you back to the beginning. Your identity verification is kept.';

  @override
  String get providerJourneyResetError =>
      'Couldn\'t reset right now. Please try again.';

  @override
  String get providerStepContinue => 'Continue';

  @override
  String get providerStepSaveError =>
      'Couldn\'t save your progress. Please try again.';

  @override
  String get providerStepServicesTitle => 'What do you offer?';

  @override
  String get providerStepServicesHelp =>
      'Pick the services you provide. You can add more later.';

  @override
  String get providerStepHeadlineTitle => 'Introduce yourself';

  @override
  String get providerStepHeadlineHelp =>
      'A short line clients see first - make it count.';

  @override
  String get providerStepAreaTitle => 'Where do you work?';

  @override
  String get providerStepAreaHelp =>
      'Set your base and how far you\'ll travel.';

  @override
  String providerStepAreaWithin(int km) {
    return 'Clients within $km km will see you';
  }

  @override
  String get providerReviewTitle => 'Review your application';

  @override
  String get providerReviewHelp =>
      'Check everything looks right, then submit for review.';

  @override
  String get providerReviewServices => 'Services';

  @override
  String get providerReviewHeadline => 'Headline';

  @override
  String get providerReviewArea => 'Work area';

  @override
  String get providerReviewIdentity => 'Identity verification';

  @override
  String get providerReviewSelfieDone => 'Selfie verified';

  @override
  String get providerReviewAadhaarDone => 'Aadhaar verified';

  @override
  String get providerReviewEdit => 'Edit';

  @override
  String get modeSwitchSectionTitle => 'ಕೆಲಸ ಮಾಡುತ್ತಿರುವುದು';

  @override
  String get modeSwitchSubtitle =>
      'ಸೇವೆಗಳನ್ನು ಬುಕ್ ಮಾಡುವುದು ಮತ್ತು ಅವುಗಳನ್ನು ಒದಗಿಸುವುದರ ನಡುವೆ ಬದಲಾಯಿಸಿ.';

  @override
  String get modeClient => 'ಗ್ರಾಹಕ';

  @override
  String get modeProvider => 'ಸೇವಾದಾತ';

  @override
  String get providerStatusLive => 'ಲೈವ್';

  @override
  String get providerStatusOnboarding => 'ಹೊಂದಿಸುತ್ತಿದೆ';

  @override
  String get providerStatusPendingReview => 'ಪರಿಶೀಲನೆಯಲ್ಲಿದೆ';

  @override
  String get proTodayWelcomeBack => 'Welcome back';

  @override
  String get proTodayAvailableTitle => 'You\'re available';

  @override
  String get proTodayAvailableSub => 'Accepting new bookings near you';

  @override
  String get proTodayOfflineTitle => 'You\'re offline';

  @override
  String get proTodayOfflineSub => 'Clients can\'t book you right now';

  @override
  String get proTodayAvailabilityFailed =>
      'Could not update your availability - try again.';

  @override
  String get proTodayEarningsToday => 'Today\'s earnings';

  @override
  String get proTodayJobsDone => 'jobs done';

  @override
  String get proTodayUpcomingLabel => 'upcoming';

  @override
  String get proTodayThisWeek => 'this week';

  @override
  String get proTodayRating => 'rating';

  @override
  String get proTodayRatingNew => 'New';

  @override
  String get proTodayCompleted => 'completed';

  @override
  String get proTodayNewBookings => 'New bookings';

  @override
  String proTodayPendingCount(int count) {
    return '$count pending';
  }

  @override
  String get proTodayUpNext => 'Up next';

  @override
  String get proTodayUpNextEmpty =>
      'Nothing scheduled yet. Post a Take from Studio to win your next booking.';

  @override
  String get proTodayChat => 'Chat';

  @override
  String get proTodayNavigate => 'Navigate';

  @override
  String get proJobsClientFallback => 'Client';

  @override
  String get proJobCancelCta => 'Can\'t make it - cancel this job';

  @override
  String get proJobCancelConfirmTitle => 'Cancel this job?';

  @override
  String get proJobCancelConfirmBody =>
      'The client will be notified and their payment fully refunded. Frequent cancellations hurt your visibility.';

  @override
  String get proJobCancelKeep => 'Keep the job';

  @override
  String get proJobCancelConfirmCta => 'Cancel job';

  @override
  String get proJobCancelFailed => 'Could not cancel - try again.';

  @override
  String get proJobCancelDone =>
      'Job cancelled - the client has been refunded.';

  @override
  String get proStudioTitle => 'Studio';

  @override
  String get proStudioSubtitle => 'Your Takes win you bookings - post often.';

  @override
  String get proStudioUpload => 'Upload a Take';

  @override
  String get proStudioUploadSub => 'Show off a recent before / after';

  @override
  String get proStudioYourTakes => 'Your Takes';

  @override
  String proStudioPostedCount(int count) {
    return '$count posted';
  }

  @override
  String get proStudioNoTakes =>
      'No Takes yet - post your first video and it becomes your portfolio here.';

  @override
  String get proStudioLoadMore => 'Show more';

  @override
  String get proStudioSeeAll => 'See all';

  @override
  String get proStudioUploadingTitle => 'Uploading your Take';

  @override
  String get proStudioProcessingTitle => 'Processing your Take';

  @override
  String get proStudioProcessingNote =>
      'Almost there - it will appear in Your Takes once it\'s ready.';

  @override
  String get proStudioTakeLiveTitle => 'Your Take is live';

  @override
  String get proStudioTakeLiveNote =>
      'It\'s now part of your portfolio and can win you bookings.';

  @override
  String get proStudioUploadFailedTitle => 'Upload didn\'t finish';

  @override
  String get proStudioPublishFailedTitle =>
      'Uploaded - one tap left to publish';

  @override
  String get proStudioDismiss => 'Dismiss';

  @override
  String get proStudioServices => 'Services & pricing';

  @override
  String proStudioFromPrice(String price) {
    return 'from $price';
  }

  @override
  String get proStudioAddService => 'Add a service';

  @override
  String get proStudioNoServices =>
      'No services yet - add your first service so clients can book you.';

  @override
  String get proStudioServicesError =>
      'Could not load your services - pull to refresh.';

  @override
  String get proStudioServiceUpdateFailed =>
      'Could not update the service - try again.';

  @override
  String proEditServiceTitle(String name) {
    return 'Edit $name';
  }

  @override
  String get proEditServiceSave => 'Save changes';

  @override
  String get proEditServiceDelete => 'Remove service';

  @override
  String proEditServiceDeleteConfirmTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get proEditServiceDeleteConfirmBody =>
      'Clients will no longer see or book this service.';

  @override
  String proAddServiceStep(int step) {
    return 'Step $step of 2';
  }

  @override
  String get proAddServiceTitle => 'Add a service';

  @override
  String proAddServiceTypical(String price, int minutes) {
    return 'typical $price · $minutes min';
  }

  @override
  String get proAddServiceYourPrice => 'Your price';

  @override
  String proAddServiceAvg(String price) {
    return 'avg $price';
  }

  @override
  String proAddServicePriceCap(String min, String max) {
    return 'Price must be between $min and $max';
  }

  @override
  String get proAddServiceDuration => 'Duration';

  @override
  String proAddServiceMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get proAddServiceIncluded => 'What\'s included';

  @override
  String get proAddServiceDescription => 'Description (optional)';

  @override
  String get proAddServiceDescriptionHint =>
      'Tell clients what makes your service special…';

  @override
  String proAddServiceCta(String name, String price) {
    return 'Add $name · $price';
  }

  @override
  String get proAddServiceFailed => 'Could not add the service - try again.';

  @override
  String get proAddServiceLoadFailedTitle => 'Could not load the catalog';

  @override
  String get proAddServiceLoadFailedMessage =>
      'Check your connection and try again.';

  @override
  String get proAddServiceAllAddedTitle => 'You offer everything';

  @override
  String get proAddServiceAllAddedMessage =>
      'You already offer every service in our catalog.';

  @override
  String get proEarningsTitle => 'Earnings';

  @override
  String get proEarningsThisWeek => 'This week';

  @override
  String proEarningsJobsThisWeek(int count) {
    return '$count jobs completed';
  }

  @override
  String get proEarningsThisMonth => 'this month';

  @override
  String get proEarningsJobsDone => 'jobs done';

  @override
  String get proEarningsAvgPerJob => 'avg / job';

  @override
  String get proEarningsTransactions => 'Transactions';

  @override
  String get proEarningsEmpty =>
      'Complete your first booking and your earnings will appear here.';

  @override
  String get proEarningsErrorTitle => 'Could not load earnings';

  @override
  String get proEarningsErrorMessage => 'Pull to refresh and try again.';

  @override
  String get proProfileTitle => 'Profile';

  @override
  String get proProfileViewPublic => 'View public profile';

  @override
  String proProfileJobsCount(int count) {
    return '$count jobs';
  }

  @override
  String get proProfileVerifiedTitle => 'Verified pro';

  @override
  String get proProfileVerifiedSub => 'Identity checked with selfie + Aadhaar';

  @override
  String get proProfileEditPublicProfile => 'Edit public profile';

  @override
  String get proProfileWorkingHours => 'Working hours';

  @override
  String get proProfileServiceArea => 'Service area';

  @override
  String get proProfileNotifications => 'Notifications';

  @override
  String get proProfileHelp => 'Help & support';

  @override
  String get proProfileSwitchToClient => 'Switch to client';

  @override
  String get proProfileFooter => 'ViHi Pro';

  @override
  String get proWorkingHoursSubtitle =>
      'When clients can book you - slots are offered only inside these hours.';

  @override
  String get proWorkingHoursDayOff => 'Day off';

  @override
  String get proWorkingHoursTip =>
      'Clients can only book slots inside your working hours - keep them current.';

  @override
  String get proWorkingHoursSaveFailed =>
      'Could not save your hours - try again.';

  @override
  String get proWorkingHoursErrorTitle => 'Could not load working hours';

  @override
  String get proWorkingHoursErrorMessage => 'Pull back and try again.';

  @override
  String get proServiceAreaSubtitle =>
      'Where you\'ll travel for jobs - clients within your radius can find and book you.';

  @override
  String get proServiceAreaPickerTitle => 'Your base location';

  @override
  String get proServiceAreaPickerCta => 'Use this as my base';

  @override
  String get proServiceAreaBaseSet => 'Base location set';

  @override
  String get proServiceAreaBaseUnset => 'Set your base location';

  @override
  String get proServiceAreaBaseHint => 'Tap to drop a pin where you\'re based.';

  @override
  String proServiceAreaRadius(int km) {
    return 'Travel radius · $km km';
  }

  @override
  String get proServiceAreaRadiusHint =>
      'Clients within this distance of your base will see you in search and can book you.';

  @override
  String get proServiceAreaSave => 'Save service area';

  @override
  String get proServiceAreaSaveFailed =>
      'Could not save your service area - try again.';

  @override
  String get proPublicProfilePhotoName => 'Photo & name';

  @override
  String get proPublicProfileHeadline => 'Headline';

  @override
  String get proPublicProfileAbout => 'About';

  @override
  String get proPublicProfileAboutHint =>
      'Tell clients about your experience, training and signature looks…';

  @override
  String get proPublicProfileSpecialties => 'Specialties';

  @override
  String get proPublicProfileSave => 'Save profile';

  @override
  String get proPublicProfileSaveFailed =>
      'Could not save your profile - try again.';

  @override
  String get proUnavailableChip => 'Currently unavailable';

  @override
  String get proUnavailableBanner =>
      'This pro isn\'t taking new bookings right now - check back soon or browse similar pros.';

  @override
  String get proUnavailableSnack =>
      'This pro isn\'t taking new bookings right now.';

  @override
  String get storefrontLoadError =>
      'ಈ ಸ್ಟೋರ್‌ಫ್ರಂಟ್ ಅನ್ನು ಲೋಡ್ ಮಾಡಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get storefrontNotProvider =>
      'ಈ ಬಳಕೆದಾರರು ಇನ್ನೂ ಸೇವೆಗಳನ್ನು ನೀಡುತ್ತಿಲ್ಲ.';

  @override
  String storefrontReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ವಿಮರ್ಶೆಗಳು',
      one: '1 ವಿಮರ್ಶೆ',
    );
    return '$_temp0';
  }

  @override
  String get storefrontPortfolio => 'ಪೋರ್ಟ್‌ಫೋಲಿಯೋ';

  @override
  String get storefrontBookCta => 'ಈ ಸೇವಾದಾತರನ್ನು ಬುಕ್ ಮಾಡಿ';

  @override
  String get categoryBrowseTitle => 'ಸೇವಾದಾತರನ್ನು ಬ್ರೌಸ್ ಮಾಡಿ';

  @override
  String get categoryBrowseSubtitle =>
      'ನಿಮ್ಮ ಪ್ರತಿ ಅಗತ್ಯಕ್ಕೂ ವಿಶ್ವಾಸಾರ್ಹ ಬ್ಯೂಟಿ ಪ್ರೊಗಳನ್ನು ಹುಡುಕಿ.';

  @override
  String get clientAccountTitle => 'ಖಾತೆ';

  @override
  String get clientAccountSubtitle =>
      'ನಿಮ್ಮ ಬುಕಿಂಗ್‌ಗಳು ಮತ್ತು ಉಳಿಸಿದ ಸೇವಾದಾತರು';

  @override
  String get clientAccountMyCart => 'ನನ್ನ ಕಾರ್ಟ್';

  @override
  String get clientAccountBookings => 'ನನ್ನ ಬುಕಿಂಗ್‌ಗಳು';

  @override
  String get clientAccountSavedProviders => 'ಉಳಿಸಿದ ಸೇವಾದಾತರು';

  @override
  String get clientAccountMyReviews => 'ನಾನು ಬಿಟ್ಟ ವಿಮರ್ಶೆಗಳು';

  @override
  String get clientAccountEditProfile => 'profile ಸಂಪಾದಿಸಿ';

  @override
  String get clientAccountMyStorefront => 'ನನ್ನ ಸ್ಟೋರ್‌ಫ್ರಂಟ್';

  @override
  String get savedProvidersError =>
      'ಉಳಿಸಿದ ಸೇವಾದಾತರನ್ನು ಲೋಡ್ ಮಾಡಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get savedProvidersEmpty =>
      'ನೀವು ಇನ್ನೂ ಯಾವುದೇ ಸೇವಾದಾತರನ್ನು ಉಳಿಸಿಲ್ಲ. ಇಲ್ಲಿ ಉಳಿಸಲು ಸ್ಟೋರ್‌ಫ್ರಂಟ್‌ನಲ್ಲಿ ಹೃದಯ ಗುರುತನ್ನು ಒತ್ತಿ.';

  @override
  String get noDescriptionProvided => 'ಯಾವುದೇ ವಿವರಣೆ ನೀಡಿಲ್ಲ.';

  @override
  String get quoteActionShortlist => 'ಶಾರ್ಟ್‌ಲಿಸ್ಟ್ ಮಾಡಿ ಚಾಟ್ ಮಾಡಿ';

  @override
  String get hireConfirmSafetyNote =>
      'ಕೆಲಸ ಮುಗಿದ ನಂತರ ನಗದಿನಲ್ಲಿ ಮಾತ್ರ ಪಾವತಿಸಿ. ಎಂದಿಗೂ ಮುಂಗಡ ನೀಡಬೇಡಿ.';

  @override
  String quoteRatingLabel(String rating) {
    return '$rating ★';
  }

  @override
  String workflowCompletionCodeLabel(String code) {
    return 'ಕಂಪ್ಲೀಶನ್ ಕೋಡ್: $code';
  }

  @override
  String workflowCompletionCodeHint(String name) {
    return 'ಕೆಲಸ ಮುಗಿದು ಪಾವತಿಸಿದ ನಂತರವೇ ಈ ಕೋಡ್ ಅನ್ನು $name ಅವರಿಗೆ ತಿಳಿಸಿ.';
  }

  @override
  String get workflowActionEnterCode => 'ಕಂಪ್ಲೀಶನ್ ಕೋಡ್ ನಮೂದಿಸಿ';

  @override
  String workflowEnterCodeHint(String name) {
    return 'ಕೆಲಸ ಪರಿಶೀಲಿಸಿ ಪಾವತಿಸಿದ ನಂತರ $name ಅವರಿಂದ 4-ಅಂಕಿಯ ಕೋಡ್ ಕೇಳಿ.';
  }

  @override
  String workflowEnterCodeError(String name) {
    return 'ಈ ಕೋಡ್ ಸರಿಯಿಲ್ಲ. $name ಅವರೊಂದಿಗೆ ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';
  }

  @override
  String get workflowActionReportNotPaid => 'ಪಾವತಿ ಸಿಕ್ಕಿಲ್ಲ ಎಂದು ವರದಿ ಮಾಡಿ';

  @override
  String get workflowNotPaidConfirmTitle =>
      'ಪಾವತಿ ಸಿಕ್ಕಿಲ್ಲ ಎಂದು ವರದಿ ಮಾಡುವುದೇ?';

  @override
  String workflowNotPaidConfirmBody(String name) {
    return 'ಕೆಲಸ ಮುಗಿದಿದ್ದರೂ $name ಪಾವತಿಸದಿದ್ದರೆ ಮಾತ್ರ ಇದನ್ನು ಬಳಸಿ. ಸಪೋರ್ಟ್ ಪರಿಶೀಲಿಸುತ್ತದೆ.';
  }

  @override
  String workflowBodyNotPaidPro(String name) {
    return 'ಪಾವತಿ ಸಿಕ್ಕಿಲ್ಲ ಎಂದು ನೀವು ವರದಿ ಮಾಡಿದ್ದೀರಿ. ಸಪೋರ್ಟ್ ಪರಿಶೀಲಿಸುತ್ತದೆ. $name ಇನ್ನೂ ಪಾವತಿಸಿ ಕೋಡ್ ಹಂಚಿ ಮುಗಿಸಬಹುದು.';
  }

  @override
  String workflowBodyNotPaidClient(String name) {
    return 'ಪಾವತಿ ಸಿಕ್ಕಿಲ್ಲ ಎಂದು $name ವರದಿ ಮಾಡಿದ್ದಾರೆ. ನಗದು ಪಾವತಿಸಿ ನಿಮ್ಮ ಕಂಪ್ಲೀಶನ್ ಕೋಡ್ ಹಂಚಿಕೊಳ್ಳಿ, ಅಥವಾ ಸಪೋರ್ಟ್ ಸಂಪರ್ಕಿಸಿ.';
  }

  @override
  String get workflowSnackbarNotPaidReported =>
      'ವರದಿ ಕಳುಹಿಸಲಾಗಿದೆ. ಸಪೋರ್ಟ್ ಪರಿಶೀಲಿಸುತ್ತದೆ.';

  @override
  String get workflowActionProposePrice => 'ಹೊಸ ಬೆಲೆ ಪ್ರಸ್ತಾಪಿಸಿ';

  @override
  String get workflowActionAcceptPrice => 'ಹೊಸ ಬೆಲೆ ಒಪ್ಪಿಕೊಳ್ಳಿ';

  @override
  String get workflowActionDeclinePrice => 'ಈಗಿನ ಬೆಲೆ ಇಟ್ಟುಕೊಳ್ಳಿ';

  @override
  String get workflowProposePriceTitle => 'ಹೊಸ ಬೆಲೆ ಪ್ರಸ್ತಾಪಿಸಿ';

  @override
  String workflowProposePriceHint(String name) {
    return 'ಬೆಲೆ ಬದಲಾಗುವ ಮೊದಲು ನೀವು ಮತ್ತು $name ಇಬ್ಬರೂ ಒಪ್ಪಬೇಕು.';
  }

  @override
  String workflowProposedPriceLabel(String price) {
    return 'ಪ್ರಸ್ತಾಪಿತ ಬೆಲೆ: $price';
  }

  @override
  String workflowProposedPricePendingYou(String name) {
    return 'ನಿಮ್ಮ ಪ್ರಸ್ತಾಪಿತ ಬೆಲೆಗೆ $name ಉತ್ತರಕ್ಕಾಗಿ ಕಾಯಲಾಗುತ್ತಿದೆ.';
  }

  @override
  String workflowProposedPricePendingPeer(String name) {
    return '$name ಈ ಬೆಲೆ ಪ್ರಸ್ತಾಪಿಸಿದ್ದಾರೆ. ಒಪ್ಪಿಕೊಳ್ಳಿ ಅಥವಾ ಈಗಿನ ಬೆಲೆ ಇಟ್ಟುಕೊಳ್ಳಿ.';
  }

  @override
  String workflowAcceptPriceConfirmBody(String price) {
    return 'ಒಪ್ಪಿದ ಬೆಲೆ $price ಆಗುತ್ತದೆ. ಕೆಲಸ ಮುಗಿದ ನಂತರ ನಗದಿನಲ್ಲಿ ಮಾತ್ರ ಪಾವತಿಸಿ.';
  }

  @override
  String get workflowSnackbarPriceProposed =>
      'ಹೊಸ ಬೆಲೆ ಅನುಮೋದನೆಗೆ ಕಳುಹಿಸಲಾಗಿದೆ';

  @override
  String get workflowSnackbarPriceAccepted => 'ಬೆಲೆ ಅಪ್ಡೇಟ್ ಆಗಿದೆ';

  @override
  String get workflowSnackbarPriceDeclined => 'ಈಗಿನ ಬೆಲೆ ಉಳಿಸಿಕೊಳ್ಳಲಾಗಿದೆ';

  @override
  String get workflowActionCancelPrice => 'ಬೆಲೆ ಬದಲಾವಣೆ ರದ್ದುಮಾಡಿ';

  @override
  String get workflowSnackbarPriceCancelled => 'ಬೆಲೆ ಬದಲಾವಣೆ ರದ್ದಾಗಿದೆ';

  @override
  String get workflowPriceEventProposedTitle => 'ಹೊಸ ಬೆಲೆ ಪ್ರಸ್ತಾಪಿಸಲಾಗಿದೆ';

  @override
  String get workflowPriceEventAcceptedTitle => 'ಬೆಲೆ ನವೀಕರಿಸಲಾಗಿದೆ';

  @override
  String get workflowPriceEventDeclinedTitle => 'ಬೆಲೆ ಬದಲಾವಣೆ ನಿರಾಕರಿಸಲಾಗಿದೆ';

  @override
  String get workflowPriceEventCancelledTitle => 'ಬೆಲೆ ಬದಲಾವಣೆ ರದ್ದಾಗಿದೆ';

  @override
  String workflowPriceEventAcceptedBody(String price) {
    return 'ಒಪ್ಪಿತ ಬೆಲೆ ಈಗ $price ಆಗಿದೆ.';
  }

  @override
  String get workflowPriceEventAcceptedBodyPlain =>
      'ಹೊಸ ಬೆಲೆಯನ್ನು ಸ್ವೀಕರಿಸಲಾಯಿತು.';

  @override
  String get workflowPriceEventDeclinedBody =>
      'ಪ್ರಸ್ತುತ ಬೆಲೆ ಹಾಗೆಯೇ ಉಳಿಯುತ್ತದೆ.';

  @override
  String get workflowPriceEventCancelledBody =>
      'ಬೆಲೆ ಬದಲಾವಣೆ ರದ್ದಾಗಿದೆ - ಪ್ರಸ್ತುತ ಬೆಲೆ ಹಾಗೆಯೇ ಉಳಿಯುತ್ತದೆ.';

  @override
  String workflowFinishCodeHint(String name) {
    return '$name ಅವರ ಚಾಟ್‌ನಲ್ಲಿ ತೋರಿಸಲಾದ ಪೂರ್ಣಗೊಳಿಸುವ ಕೋಡ್‌ಗಾಗಿ ಕೇಳಿ, ನಂತರ ಮುಗಿಸಲು ಅದನ್ನು ನಮೂದಿಸಿ.';
  }

  @override
  String get workflowFinishCodeCooldown =>
      'ತುಂಬಾ ತಪ್ಪು ಕೋಡ್‌ಗಳು. ಸ್ವಲ್ಪ ಕಾಯಿರಿ, ನಂತರ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String workflowFinishCodeError(String name) {
    return 'ಆ ಕೋಡ್ ಹೊಂದಿಕೆಯಾಗುತ್ತಿಲ್ಲ. $name ಅವರೊಂದಿಗೆ ಪರಿಶೀಲಿಸಿ ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';
  }

  @override
  String get workflowPaySheetTitle => 'ಪಾವತಿ ದಾಖಲಿಸಿ';

  @override
  String workflowPaySheetTitleAmount(String amount) {
    return '$amount ಪಾವತಿಸಿ';
  }

  @override
  String get workflowPayOnline => 'UPI / ಆನ್‌ಲೈನ್ ಮೂಲಕ ಪಾವತಿಸಿ';

  @override
  String get workflowPayOnlineHint =>
      'UPI, ಕಾರ್ಡ್ ಅಥವಾ ವಾಲೆಟ್ ಮೂಲಕ ಪಾವತಿಸಲಾಗಿದೆ';

  @override
  String get workflowPayCash => 'ನಗದು ಪಾವತಿಸಿ';

  @override
  String get workflowPayCashHint => 'ನೇರವಾಗಿ ನಗದಿನಲ್ಲಿ ಪಾವತಿಸಲಾಗಿದೆ';

  @override
  String get workflowProofLabel => 'ಕೆಲಸದ ಫೋಟೋಗಳು';

  @override
  String get chatOffPlatformWarning =>
      'ನಿಮ್ಮ ಸುರಕ್ಷತೆಗಾಗಿ ಚಾಟ್ ಮತ್ತು ಪಾವತಿ ViHiನಲ್ಲೇ ಇರಲಿ. ಕೆಲಸ ಮುಗಿದ ನಂತರ ನಗದಿನಲ್ಲಿ ಮಾತ್ರ ಪಾವತಿಸಿ - ಎಂದಿಗೂ ಮುಂಗಡ ನೀಡಬೇಡಿ.';

  @override
  String get reportReviewReasonExtortion =>
      'ರಿವ್ಯೂ ಬೆದರಿಕೆ ಅಥವಾ ಸುಲಿಗೆಗಾಗಿ ಬಳಸಲಾಗಿದೆ';

  @override
  String workflowProofHint(String name) {
    return 'ಮುಗಿದ ಕೆಲಸದ 3ರವರೆಗೆ ಫೋಟೋ ಸೇರಿಸಿ (ಐಚ್ಛಿಕ). $name ಸಮಸ್ಯೆ ವರದಿ ಮಾಡಿದರೆ ಇವು ಸಪೋರ್ಟ್‌ಗೆ ನೆರವಾಗುತ್ತವೆ.';
  }

  @override
  String get workflowProofAddPhotos => 'ಫೋಟೋ ಸೇರಿಸಿ';

  @override
  String get workflowProofUploadFailed =>
      'ಫೋಟೋ ಅಪ್ಲೋಡ್ ಆಗಲಿಲ್ಲ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ, ಅಥವಾ ಅವನ್ನು ತೆಗೆದು ಫೋಟೋ ಇಲ್ಲದೆ ಮುಗಿಸಿ.';

  @override
  String get cancelBookingConfirmTitle => 'ಬುಕಿಂಗ್ ರದ್ದುಗೊಳಿಸಬೇಕೆ?';

  @override
  String get keepBookingAction => 'ಬೇಡ';

  @override
  String get cancelBookingAction => 'ಬುಕಿಂಗ್ ರದ್ದುಗೊಳಿಸಿ';

  @override
  String get bookingScreenTitle => 'ಬುಕಿಂಗ್';

  @override
  String get reviewNoteHint => 'ಹೇಗಿತ್ತು ಎಂದು ಹಂಚಿಕೊಳ್ಳಿ (ಐಚ್ಛಿಕ)';

  @override
  String get jobScreenTitle => 'ಕೆಲಸ';

  @override
  String get completionCodeHint => '0000';

  @override
  String get fromPriceLabel => 'ಇಂದ';

  @override
  String get cancelBookingPolicyBody =>
      'ರದ್ದತಿ ನೀತಿಯ ಪ್ರಕಾರ ನಿಮ್ಮ ಎಸ್ಕ್ರೋ ಪಾವತಿ ಮರುಪಾವತಿಸಲಾಗುತ್ತದೆ.';

  @override
  String get catalogMenuHeading => 'ಒಂದು ಪ್ಯಾಕೇಜ್ ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get catalogBrowseProviders => 'ಎಲ್ಲಾ ಪೂರೈಕೆದಾರರನ್ನು ವೀಕ್ಷಿಸಿ';

  @override
  String get catalogComboBadge => 'ಕಾಂಬೋ';

  @override
  String get catalogNoItems =>
      'ಇಲ್ಲಿ ಇನ್ನೂ ಯಾವುದೇ ಪ್ರಮಾಣಿತ ಪ್ಯಾಕೇಜ್‌ಗಳಿಲ್ಲ - ನೇರವಾಗಿ ಪೂರೈಕೆದಾರರನ್ನು ವೀಕ್ಷಿಸಿ.';

  @override
  String get catalogItemsError =>
      'ಪ್ಯಾಕೇಜ್‌ಗಳನ್ನು ಲೋಡ್ ಮಾಡಲಾಗಲಿಲ್ಲ. ನೇರವಾಗಿ ಪೂರೈಕೆದಾರರನ್ನು ವೀಕ್ಷಿಸಿ.';
}
