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
      'Your birthday helps us customize your experience';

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
  String get feedFollowing => 'Following';

  @override
  String get feedJobs => 'Jobs';

  @override
  String get bid => 'Bid';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorNetwork => 'Connection error. Please check your internet.';

  @override
  String get errorInvalidOtp => 'Invalid OTP. Please try again.';
}
