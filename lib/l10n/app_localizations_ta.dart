// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appName => 'ViHi';

  @override
  String get continueButton => 'தொடரவும்';

  @override
  String get cancel => 'ரத்துசெய்';

  @override
  String get skip => 'தவிர்';

  @override
  String get save => 'சேமி';

  @override
  String get done => 'முடிந்தது';

  @override
  String get next => 'அடுத்து';

  @override
  String get back => 'பின்னால்';

  @override
  String get search => 'தேடு';

  @override
  String get home => 'முகப்பு';

  @override
  String get discover => 'கண்டறிக';

  @override
  String get retry => 'மீண்டும் முயற்சி செய்';

  @override
  String get chooseLanguageTitle => 'உங்கள் மொழியைத்\nதேர்ந்தெடுக்கவும்';

  @override
  String get chooseLanguageSubtitle =>
      'தொடர உங்களுக்கு விருப்பமான மொழியைத் தேர்ந்தெடுக்கவும். இது பயன்பாட்டின் உள்ளடக்கத்தைப் புதுப்பிக்கும்.';

  @override
  String get searchLanguage => 'மொழியைத் தேடு';

  @override
  String get phoneScreenTitle => 'உங்கள் மொபைல் எண்ணை\nஉள்ளிடவும்';

  @override
  String get phoneScreenSubtitle =>
      'நாங்கள் உங்களுக்கு ஒரு சரிபார்ப்புக் குறியீட்டை அனுப்புவோம்';

  @override
  String get otpTitle => 'OTP ஐ உள்ளிடவும்';

  @override
  String get otpSubtitle =>
      'உங்கள் மொபைலில் 6 இலக்கக் குறியீட்டைப் பெற்றிருப்பீர்கள்';

  @override
  String get resendCode => 'குறியீட்டை மீண்டும் அனுப்பு';

  @override
  String resendCodeIn(int seconds) {
    return '$seconds வினாடிகளில் குறியீட்டை மீண்டும் அனுப்பு';
  }

  @override
  String get didNotReceiveCode => 'குறியீடு கிடைக்கவில்லையா?';

  @override
  String get splashTitle => 'ViHi-க்கு உங்களை வரவேற்கிறோம்';

  @override
  String get splashSubtitle => 'இணையுங்கள், பகிருங்கள், ஊக்கப்படுத்துங்கள்';

  @override
  String get getStarted => 'தொடங்குங்கள்';

  @override
  String get onboardingNameTitle => 'உங்கள் பெயர் என்ன?';

  @override
  String get onboardingNameSubtitle =>
      'மற்றவர்கள் உங்களைக் கண்டுபிடிக்கும் வகையில் உங்கள் பெயரைப் பதிவிடவும்';

  @override
  String get firstName => 'முதல் பெயர்';

  @override
  String get lastName => 'குடும்பப் பெயர்';

  @override
  String get onboardingDobTitle => 'உங்கள் பிறந்தநாள் எப்போது?';

  @override
  String get onboardingDobSubtitle =>
      'உங்கள் அனுபவத்தைத் தனிப்பயனாக்க உங்கள் பிறந்தநாள் எங்களுக்கு உதவுகிறது';

  @override
  String get selectDate => 'தேதியைத் தேர்ந்தெடு';

  @override
  String get onboardingProfileTitle => 'உங்கள் சுயவிவரத்தை அமைக்கவும்';

  @override
  String get onboardingProfileSubtitle =>
      'உங்கள் சுயவிவரத்தைப் பூர்த்தி செய்ய ஒரு புகைப்படம் மற்றும் பயனர்பெயரைச் சேர்க்கவும்';

  @override
  String get username => 'பயனர்பெயர்';

  @override
  String get usernameAvailable => 'பயனர்பெயர் கிடைக்கிறது';

  @override
  String get usernameTaken => 'பயனர்பெயர் ஏற்கனவே எடுக்கப்பட்டது';

  @override
  String get addPhoto => 'புகைப்படத்தைச் சேர்';

  @override
  String get changePhoto => 'புகைப்படத்தை மாற்று';

  @override
  String get onboardingPermissionsTitle => 'அனுமதிகளை இயக்கவும்';

  @override
  String get onboardingPermissionsSubtitle =>
      'சிறந்த அனுபவத்தை வழங்க இந்த அனுமதிகள் எங்களுக்கு உதவுகின்றன';

  @override
  String get cameraPermission => 'கேமரா';

  @override
  String get cameraPermissionDesc =>
      'புகைப்படங்கள் மற்றும் வீடியோக்களை எடுக்கவும்';

  @override
  String get microphonePermission => 'மைக்க்ரோஃபோன்';

  @override
  String get microphonePermissionDesc =>
      'வீடியோக்களுக்காக ஆடியோவை பதிவு செய்யவும்';

  @override
  String get notificationPermission => 'அறிவிப்புகள்';

  @override
  String get notificationPermissionDesc =>
      'சமீபத்திய செயல்பாடுகளுடன் இணக்கமாக இருங்கள்';

  @override
  String get allowAll => 'அனைத்தையும் அனுமதி';

  @override
  String get onboardingFollowTitle => 'உங்களுக்குத் தெரிந்தவர்கள்';

  @override
  String get onboardingFollowSubtitle =>
      'தொடங்குவதற்கு சில கணக்குகளைப் பின்தொடரவும்';

  @override
  String get follow => 'பின்தொடர்';

  @override
  String get following => 'பின்தொடர்கிறீர்கள்';

  @override
  String get profileTitle => 'சுயவிவரம்';

  @override
  String get settings => 'அமைப்புகள்';

  @override
  String get helpSupport => 'உதவி மற்றும் ஆதரவு';

  @override
  String get about => 'பற்றி';

  @override
  String get welcomeToVihi => 'ViHi-க்கு உங்களை வரவேற்கிறோம்!';

  @override
  String get logout => 'வெளியேறு';

  @override
  String get logoutConfirmTitle => 'வெளியேறு';

  @override
  String get logoutConfirmMessage =>
      'நிச்சயமாக நீங்கள் வெளியேற விரும்புகிறீர்களா?';

  @override
  String get feedForYou => 'உங்களுக்காக';

  @override
  String get feedFollowing => 'பின்தொடர்கிறீர்கள்';

  @override
  String get feedJobs => 'பணிகள்';

  @override
  String get bid => 'ஏலம்';

  @override
  String get errorGeneric => 'ஏதோ தவறு நடந்துவிட்டது. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errorNetwork => 'இணைப்பு பிழை. உங்கள் இணையத்தை சரிபார்க்கவும்.';

  @override
  String get offlineBannerMessage =>
      'You\'re offline. Some features may be limited.';

  @override
  String get errorInvalidOtp => 'தவறான OTP. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get pageNotFound => 'பக்கம் காணப்படவில்லை';

  @override
  String get phoneNumber => 'மொபைல் எண்';

  @override
  String get or => 'அல்லது';

  @override
  String get signWithGoogle => 'Google மூலம் உள்நுழைக';

  @override
  String get wrongCodeTryAgain => 'தவறான குறியீடு, மீண்டும் முயற்சிக்கவும்';

  @override
  String get failedToGetIdToken => 'ID டோக்கனைப் பெறுவதில் தோல்வி';

  @override
  String get phoneNumberNotSet => 'மொபைல் எண் அமைக்கப்படவில்லை';

  @override
  String get blockedAccounts => 'தடுக்கப்பட்ட கணக்குகள்';

  @override
  String get unblock => 'தடையை நீக்கு';

  @override
  String get editProfile => 'சுயவிவரத்தைத் திருத்து';

  @override
  String get fullName => 'முழு பெயர்';

  @override
  String get gender => 'பாலினம்';

  @override
  String get bioAbout => 'சுயவிவரம் / பற்றி';

  @override
  String get phoneNo => 'தொலைபேசி எண்.';

  @override
  String get jobHistory => 'பணி வரலாறு';

  @override
  String get bidHistory => 'ஏல வரலாறு';

  @override
  String get profilePosts => 'பதிவுகள்';

  @override
  String get profileFollowers => 'பின்தொடர்பவர்கள்';

  @override
  String get profileRatings => 'மதிப்பீடுகள்';

  @override
  String get profileJobsDone => 'முடித்த பணிகள்';

  @override
  String get postUploadedSuccess => 'பதிவு வெற்றிகரமாக பதிவேற்றப்பட்டது!';

  @override
  String get videoFeedComingSoon => 'வீடியோ ஃபீட் விரைவில் வருகிறது';

  @override
  String get connectBackendToLoadVideos =>
      'வீடியோக்களை ஏற்ற பேக்கெண்டுடன் இணைக்கவும்';

  @override
  String get addAudio => 'ஆடியோவைச் சேர்';

  @override
  String get royaltyFreeMusic => 'ராயல்டி இல்லாத இசை';

  @override
  String get browseBuiltInLibrary => 'எங்கள் உள்ளமைக்கப்பட்ட நூலகத்தை உலாவவும்';

  @override
  String get yourMusic => 'உங்கள் இசை';

  @override
  String get pickFromDevice => 'உங்கள் சாதனத்திலிருந்து தேர்ந்தெடுக்கவும்';

  @override
  String get recordVoice => 'குரலைப் பதிவு செய்';

  @override
  String get recordYourOwnNarration =>
      'உங்கள் சொந்த விவரிப்பைப் பதிவு செய்யுங்கள்';

  @override
  String get add => 'சேர்';

  @override
  String get segmentRemoved => 'பகுதி அகற்றப்பட்டது';

  @override
  String get segmentAdded => 'பகுதி சேர்க்கப்பட்டது!';

  @override
  String get audioRemoved => 'ஆடியோ அகற்றப்பட்டது';

  @override
  String get exportError => 'ஏற்றுமதி பிழை';

  @override
  String get failedToRenderVideo => 'வீடியோ வழங்கத் தவறிவிட்டது';

  @override
  String get processingVideo => 'வீடியோ செயலாக்கப்படிகிறது...';

  @override
  String get exporting => 'ஏற்றுமதி செய்யப்படுகிறது...';

  @override
  String get failedToDownloadMusic =>
      'இசையைப் பதிவிறக்குவதில் தோல்வி. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get libraryMusicApplied => 'நூலக இசை பயன்படுத்தப்பட்டது';

  @override
  String get camera => 'கேமரா';

  @override
  String get gallery => 'கேலரி';

  @override
  String get cameraAccess => 'கேமரா அணுகல்';

  @override
  String get photoLibraryAccess => 'புகைப்பட நூலக அணுகல்';

  @override
  String get cameraAccessMessage =>
      'உங்கள் சுயவிவரப் படத்தை எடுக்க ViHi-க்கு கேமரா அணுகல் தேவை. இது மற்றவர்கள் உங்களை அடையாளம் காண உதவுகிறது.';

  @override
  String get photoLibraryAccessMessage =>
      'சுயவிவரப் படத்தைத் தேர்ந்தெடுக்க ViHi-க்கு உங்கள் புகைப்படங்களுக்கான அணுகல் தேவை. இது மற்றவர்கள் உங்களை அடையாளம் காண உதவுகிறது.';

  @override
  String get allowAccess => 'அணுகலை அனுமதி';

  @override
  String get notNow => 'இப்போது வேண்டாம்';

  @override
  String get openSettings => 'அமைப்புகளைத் திறக்கவும்';

  @override
  String get cameraDisabled => 'கேமரா முடக்கப்பட்டது';

  @override
  String get photosDisabled => 'புகைப்படங்கள் முடக்கப்பட்டன';

  @override
  String get cameraDisabledMessage =>
      'கேமரா அணுகல் முடக்கப்பட்டுள்ளது. புகைப்படங்களை எடுக்க அமைப்புகளில் அதை இயக்கவும்.';

  @override
  String get photosDisabledMessage =>
      'புகைப்பட நூலக அணுகல் முடக்கப்பட்டுள்ளது. புகைப்படங்களைத் தேர்ந்தெடுக்க அமைப்புகளில் அதை இயக்கவும்.';

  @override
  String get allowVihiCameraGallery =>
      'இந்தச் சாதனத்தின் கேமரா மற்றும் கேலரியை அணுக ViHi-ஐ அனுமதிக்கவா?';

  @override
  String get allowAllTheTime => 'எல்லா நேரமும் அனுமதி';

  @override
  String get allowOnlyWhileUsing =>
      'பயன்பாட்டைப் பயன்படுத்தும் போது மட்டும் அனுமதி';

  @override
  String get deny => 'மறுக்கவும்';

  @override
  String get ok => 'சரி';

  @override
  String get inbox => 'இன்பாக்ஸ்';

  @override
  String get searchInbox => 'இன்பாக்ஸைத் தேடு...';

  @override
  String get typeAMessage => 'செய்தியைத் தட்டச்சு செய்க...';

  @override
  String get messages => 'செய்திகள்';

  @override
  String get noChatsYet => 'இன்னும் அரட்டைகள் இல்லை';

  @override
  String get noChatsDescription =>
      'நீங்கள் ஒருவருடன் இணைந்தால், உங்கள் உரையாடல்கள் இங்கே தோன்றும்.';

  @override
  String get accept => 'ஏற்றுக்கொள்';

  @override
  String get decline => 'நிராகரி';

  @override
  String get connectionRequest => 'இணைப்பு கோரிக்கை';

  @override
  String get viewProfile => 'சுயவிவரத்தைப் பார்';

  @override
  String get hired => 'பணிக்கு அமர்த்தப்பட்டார்';

  @override
  String get confirmHiring => 'பணிக்கு அமர்த்தப்படுவதை உறுதி செய்';

  @override
  String get confirmHiringTitle => 'நீங்கள் பணிக்கு அமர்த்தப் போகிறீர்கள்';

  @override
  String get addPost => 'பதிவைச் சேர்';

  @override
  String get newPost => 'புதிய பதிவு';

  @override
  String get createJobPost => 'பணிப் பதிவை உருவாக்கு';

  @override
  String get selectMedia => 'மீடியாவைத் தேர்ந்தெடு';

  @override
  String get nextStep => 'அடுத்து';

  @override
  String get alerts => 'எச்சரிக்கைகள்';

  @override
  String get noNotifications => 'இன்னும் அறிவிப்புகள் இல்லை';

  @override
  String get noNotificationsDescription =>
      'உங்களுக்கு அறிவிப்புகள் வரும்போது, அவை இங்கே காண்பிக்கப்படும்.';

  @override
  String get ratingsAndReviews => 'மதிப்பீடுகள் & விமர்சனங்கள்';

  @override
  String get notificationSettings => 'அறிவிப்பு அமைப்புகள்';

  @override
  String get language => 'மொழி';

  @override
  String get locationSettings => 'இருப்பிட அமைப்புகள்';

  @override
  String get clearCache => 'கேச்-ஐத் துடைக்கவும்';

  @override
  String get cacheCleared => 'கேச் துடைக்கப்பட்டது';

  @override
  String get reportProblem => 'சிக்கலைப் புகாரளி';

  @override
  String get termsAndPrivacyPolicy => 'விதிமுறைகள் & தனியுரிமைக் கொள்கை';

  @override
  String get account => 'கணக்கு';

  @override
  String get preferences => 'விருப்பத்தேர்வுகள்';

  @override
  String get support => 'ஆதரவு';

  @override
  String get continueToChat => 'அரட்டைக்குச் செல்';

  @override
  String get youAreHired => 'நீங்கள் பணிக்கு அமர்த்தப்பட்டீர்கள்!';

  @override
  String get hiredExclamation => 'பணிக்கு அமர்த்தப்பட்டார்!';

  @override
  String youHaveBeenHiredBy(String name) {
    return 'நீங்கள் $name என்பவரால் பணிக்கு அமர்த்தப்பட்டீர்கள்!\nவேலையை முடிக்க இதுவே நேரம்.';
  }

  @override
  String hiringOfConfirmed(String name) {
    return '$name-இன் பணி நியமனம் உறுதி செய்யப்பட்டது!\nஉதவி வரவிருக்கிறது.';
  }

  @override
  String get yesHire => 'ஆம், பணிக்கு அமர்த்து';

  @override
  String get confirmHiringQuestion =>
      'பணிக்கு அமர்த்தப்படுவதை உறுதி செய்கிறீர்களா?';

  @override
  String areYouSureWantToHire(String name) {
    return '$name-ஐ பணிக்கு அமர்த்த விரும்புகிறீர்களா?';
  }

  @override
  String get notificationsDisabled => 'அறிவிப்புகள் முடக்கப்பட்டன';

  @override
  String get notificationsDisabledMessage =>
      'அறிவிப்புகள் முடக்கப்பட்டுள்ளன. அறிவிப்புகளைப் பெற அமைப்புகளில் அவற்றை இயக்கவும்.';

  @override
  String get locationDisabled => 'இருப்பிடம் முடக்கப்பட்டது';

  @override
  String get locationDisabledMessage =>
      'இருப்பிட அணுகல் முடக்கப்பட்டுள்ளது. இந்த அம்சத்தைப் பயன்படுத்த அமைப்புகளில் அதை இயக்கவும்.';

  @override
  String get reportUser => 'பயனரைப் புகாரளி';

  @override
  String get reportUserMessage =>
      'இந்தப் பயனரைப் புகாரளிப்பதற்கான காரணத்தைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get report => 'புகார்';

  @override
  String get reportWhyTitle => 'இந்த கணக்கை ஏன் புகாரளிக்கிறீர்கள்?';

  @override
  String get reportWhySubtitle =>
      'உங்கள் புகர் அடையாளமறையானது; ஆபத்து ஏற்பட்டால் உள்ளூர் அவசர சேவைகளைத் தொடர்பு கொள்ளுங்கள்.';

  @override
  String get reportReasonFake => 'போலி அல்லது ஒருவரைப் பிரதிபலித்தல்';

  @override
  String get reportReasonScam => 'மோசடி அல்லது மோசடி நடவடிக்கை';

  @override
  String get reportReasonMisleading => 'தவறாக வழிநடத்தும் சேவை வழங்குநர் தகவல்';

  @override
  String get reportReasonHarassment => 'துன்புறுத்தல் அல்லது துஷ்பிரயோக நடத்தை';

  @override
  String get reportReasonSpam => 'ஸ்பேம் கணக்கு';

  @override
  String get reportReasonIllegal =>
      'சட்டவிரோத அல்லது பாதுகாப்பற்ற சேவைகளை வழங்குதல்';

  @override
  String get reportReasonSuspicious => 'சந்தேகத்திற்குரிய நடவடிக்கை';

  @override
  String get reportReasonOther => 'மற்றவை';

  @override
  String get reportOtherPlaceholder =>
      'உங்கள் புகரின் காரணத்தை இங்கே எழுதுங்கள்.';

  @override
  String get reportThanksTitle => 'உங்கள் கருத்துக்கு நன்றி';

  @override
  String get reportThanksMessage =>
      'Vihi பாதுகாப்பாக வைத்திருக்க உதவியதற்கு நன்றி. எங்கள் குழு இந்த புகாரை மதிப்பாய்வு செய்து தேவைப்பட்டால் பொருத்தமான நடவடிக்கை எடுக்கும்.';

  @override
  String blockUsername(String username) {
    return 'தடு $username';
  }

  @override
  String get blockUser => 'பயனரைத் தடு';

  @override
  String get blockUserMessage =>
      'நிச்சயமாக இந்தப் பயனரைத் தடுக்க விரும்புகிறீர்களா? இனி அவர்களிடமிருந்து உங்களுக்குச் செய்திகள் வராது.';

  @override
  String get block => 'தடு';

  @override
  String get shareProfile => 'சுயவிவரத்தைப் பகிர்';

  @override
  String get profileTabVideos => 'வீடியோக்கள்';

  @override
  String get profileTabJobsPosted => 'வெளியிடப்பட்ட வேலைகள்';

  @override
  String get profileTabJobsDone => 'நிறைவு செய்த வேலைகள்';

  @override
  String get profileTabSaved => 'சேமிக்கப்பட்டவை';

  @override
  String get genderMale => 'ஆண்';

  @override
  String get genderFemale => 'பெண்';

  @override
  String get genderOther => 'மற்றவை';

  @override
  String get genderPreferNotToSay => 'சொல்ல விரும்பவில்லை';

  @override
  String get dateOfBirth => 'பிறந்த தேதி';

  @override
  String get country => 'நாடு';

  @override
  String get change => 'மாற்று';

  @override
  String nextUsernameChange(String date) {
    return 'அடுத்த மாற்றம்: $date';
  }

  @override
  String get tapAgainToExit => 'வெளியேற மீண்டும் தட்டவும்';

  @override
  String get stopExportTitle => 'ஏற்றுமதியை நிறுத்தவா?';

  @override
  String get backToEditorExportMessage =>
      'நீங்கள் எடிட்டருக்குத் திரும்பினால், தற்போதைய ஏற்றுமதி நிறுத்தப்படும், நீங்கள் மீண்டும் ஏற்றுமதி செய்ய வேண்டியிருக்கும். திரும்பவா?';

  @override
  String get backExportGoBackMessage =>
      'நீங்கள் திரும்பிச் சென்றால், ஏற்றுமதி நிறுத்தப்படும், நீங்கள் மீண்டும் ஏற்றுமதி செய்ய வேண்டியிருக்கும். தொடரவா?';

  @override
  String get goBack => 'திரும்பிச் செல்';

  @override
  String get stay => 'தங்கியிரு';

  @override
  String get select => 'தேர்ந்தெடு';

  @override
  String get mediaPickerRecents => 'சமீபத்தியவை';

  @override
  String get mediaPickerPhotos => 'புகைப்படங்கள்';

  @override
  String get mediaPickerVideos => 'வீடியோக்கள்';

  @override
  String get mediaPickerAllAlbums => 'அனைத்து ஆல்பங்கள்';

  @override
  String get mediaPickerSelectAlbum => 'ஆல்பத்தைத் தேர்ந்தெடு';

  @override
  String get updateReadyTitle => 'புதுப்பிப்பு தயார்';

  @override
  String get updateReadyMessage =>
      'சமீபத்திய மாற்றங்களைப் பயன்படுத்த இப்போதே மீண்டும் தொடங்குங்கள்.';

  @override
  String get restartNow => 'இப்போதே மீண்டும் தொடங்கு';

  @override
  String get remindMeIn5Min => '5 நிமிடங்களுக்குப் பிறகு நினைவூட்டு';

  @override
  String get updateAvailableTitle => 'புதுப்பிப்பு கிடைக்கிறது';

  @override
  String get updateAvailableMessage =>
      'பிளே ஸ்டோரில் புதிய பதிப்பு கிடைக்கிறது. சமீபத்திய அம்சங்களைப் பெற இப்போதே புதுப்பிக்கவும்.';

  @override
  String get update => 'புதுப்பிக்கவும்';

  @override
  String get shareWith => 'பகிர்';

  @override
  String get whatsapp => 'Whatsapp';

  @override
  String get whatsappStatus => 'Whatsapp Status';

  @override
  String get snapchat => 'Snapchat';

  @override
  String get copyLink => 'இணைப்பை நகலெடு';

  @override
  String get share => 'பகிர்';

  @override
  String get send => 'அனுப்பு';

  @override
  String get linkCopied => 'இணைப்பு கிளிப்போர்டுக்கு நகலெடுக்கப்பட்டது';

  @override
  String get jobRibbonView => 'காண்க';

  @override
  String get jobDetailsUrgent => 'அவசரம்';

  @override
  String get jobDetailsJobCompleted => 'வேலை முடிந்தது';

  @override
  String get jobDetailsJobInProgress => 'வேலை நடக்கிறது';

  @override
  String get jobDetailsEngineerArriving => 'பொறியாளர் வருகிறார்';

  @override
  String get jobDetailsJobStartPending => 'வேலை தொடங்குவதற்கு காத்திருக்கிறது';

  @override
  String get jobDetailsCancelJob => 'வேலையை ரத்து செய்';

  @override
  String get jobDetailsReject => 'நிராகரி';

  @override
  String get jobDetailsStart => 'தொடங்கு';

  @override
  String get jobDetailsHire => 'நியமி';

  @override
  String get jobDetailsMarkAsDone => 'முடிந்ததாகக் குறி';
}
