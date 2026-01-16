// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'ViHi';

  @override
  String get continueButton => 'जारी रखें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get skip => 'छोड़ें';

  @override
  String get save => 'सहेजें';

  @override
  String get done => 'हो गया';

  @override
  String get next => 'अगला';

  @override
  String get back => 'वापस';

  @override
  String get search => 'खोजें';

  @override
  String get retry => 'पुनः प्रयास करें';

  @override
  String get chooseLanguageTitle => 'अपनी भाषा\nचुनें';

  @override
  String get chooseLanguageSubtitle =>
      'कृपया जारी रखने के लिए अपनी पसंदीदा भाषा चुनें। इससे ऐप की सामग्री अपडेट होगी।';

  @override
  String get searchLanguage => 'भाषा खोजें';

  @override
  String get phoneScreenTitle => 'अपना फ़ोन नंबर\nदर्ज करें';

  @override
  String get phoneScreenSubtitle => 'हम आपको एक सत्यापन कोड भेजेंगे';

  @override
  String get otpTitle => 'OTP दर्ज करें';

  @override
  String get otpSubtitle => 'आपके फ़ोन पर 6 अंकों का कोड आया होगा';

  @override
  String get resendCode => 'कोड पुनः भेजें';

  @override
  String resendCodeIn(int seconds) {
    return '$seconds सेकंड में पुनः भेजें';
  }

  @override
  String get didNotReceiveCode => 'कोड नहीं मिला?';

  @override
  String get splashTitle => 'ViHi में आपका स्वागत है';

  @override
  String get splashSubtitle => 'जुड़ें, साझा करें, प्रेरित करें';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get onboardingNameTitle => 'आपका नाम क्या है?';

  @override
  String get onboardingNameSubtitle =>
      'अपना नाम जोड़ें ताकि अन्य लोग आपको ढूंढ सकें';

  @override
  String get firstName => 'पहला नाम';

  @override
  String get lastName => 'उपनाम';

  @override
  String get onboardingDobTitle => 'आपका जन्मदिन कब है?';

  @override
  String get onboardingDobSubtitle =>
      'आपका जन्मदिन आपके अनुभव को अनुकूलित करने में मदद करता है';

  @override
  String get selectDate => 'तारीख चुनें';

  @override
  String get onboardingProfileTitle => 'अपनी प्रोफाइल सेट करें';

  @override
  String get onboardingProfileSubtitle =>
      'अपनी प्रोफाइल पूरी करने के लिए फोटो और यूज़रनेम जोड़ें';

  @override
  String get username => 'यूज़रनेम';

  @override
  String get usernameAvailable => 'यूज़रनेम उपलब्ध है';

  @override
  String get usernameTaken => 'यूज़रनेम पहले से लिया गया है';

  @override
  String get addPhoto => 'फोटो जोड़ें';

  @override
  String get changePhoto => 'फोटो बदलें';

  @override
  String get onboardingPermissionsTitle => 'अनुमतियाँ सक्षम करें';

  @override
  String get onboardingPermissionsSubtitle =>
      'ये अनुमतियाँ हमें बेहतर अनुभव प्रदान करने में मदद करती हैं';

  @override
  String get cameraPermission => 'कैमरा';

  @override
  String get cameraPermissionDesc => 'फोटो और वीडियो लें';

  @override
  String get microphonePermission => 'माइक्रोफ़ोन';

  @override
  String get microphonePermissionDesc => 'वीडियो के लिए ऑडियो रिकॉर्ड करें';

  @override
  String get notificationPermission => 'सूचनाएं';

  @override
  String get notificationPermissionDesc => 'नवीनतम गतिविधि से अपडेट रहें';

  @override
  String get allowAll => 'सभी को अनुमति दें';

  @override
  String get onboardingFollowTitle => 'जिन्हें आप जानते हों';

  @override
  String get onboardingFollowSubtitle =>
      'शुरू करने के लिए कुछ खातों को फॉलो करें';

  @override
  String get follow => 'फॉलो करें';

  @override
  String get following => 'फॉलो कर रहे हैं';

  @override
  String get profileTitle => 'प्रोफाइल';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get helpSupport => 'मदद और सहायता';

  @override
  String get about => 'जानकारी';

  @override
  String get welcomeToVihi => 'ViHi में आपका स्वागत है!';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get logoutConfirmTitle => 'लॉग आउट';

  @override
  String get logoutConfirmMessage => 'क्या आप वाकई लॉग आउट करना चाहते हैं?';

  @override
  String get feedFollowing => 'फॉलोइंग';

  @override
  String get feedJobs => 'नौकरियां';

  @override
  String get bid => 'बोली लगाएं';

  @override
  String get errorGeneric => 'कुछ गलत हो गया। कृपया पुनः प्रयास करें।';

  @override
  String get errorNetwork => 'कनेक्शन त्रुटि। कृपया अपना इंटरनेट जांचें।';

  @override
  String get errorInvalidOtp => 'अमान्य OTP। कृपया पुनः प्रयास करें।';
}
