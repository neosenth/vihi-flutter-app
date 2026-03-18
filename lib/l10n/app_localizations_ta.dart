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
      'நீங்கள் ஆஃப்லைனில் உள்ளீர்கள். சில அம்சங்கள் குறைவாக இருக்கலாம்.';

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

  @override
  String get jobHistoryAll => 'அனைத்தும்';

  @override
  String get jobHistoryThisMonth => 'இந்த மாதம்';

  @override
  String get jobHistoryCompleted => 'முடிந்தது';

  @override
  String get jobHistoryEmpty => 'இன்னும் வேலைகள் இல்லை.';

  @override
  String get bidHistoryAll => 'அனைத்தும்';

  @override
  String get bidHistoryHired => 'நியமிக்கப்பட்டது';

  @override
  String get bidHistoryPending => 'நிலுவையில்';

  @override
  String get bidHistoryRejected => 'நிராகரிக்கப்பட்டது';

  @override
  String get notificationsTitle => 'அறிவிப்புகள்';

  @override
  String get notificationsPauseAllTitle => 'அனைத்தையும் நிறுத்து';

  @override
  String get notificationsPauseAllSubtitle =>
      'அனைத்து அறிவிப்புகளையும் தற்காலிகமாக நிறுத்தவும்';

  @override
  String get notificationsSystemAlerts => 'கணினி எச்சரிக்கைகள்';

  @override
  String get notificationsNewJobPostings => 'புதிய வேலை அறிவிப்புகள்';

  @override
  String get notificationsBidStatusUpdates => 'பிட் நிலை புதுப்பிப்புகள்';

  @override
  String get notificationsMessagesSection => 'செய்திகள்';

  @override
  String get notificationsDirectMessages => 'நேரடி செய்திகள்';

  @override
  String get notificationsComments => 'கருத்துகள்';

  @override
  String get notificationsMentions => 'குறிப்புகள்';

  @override
  String get notificationsPromotionSection => 'ப்ரமோஷன்';

  @override
  String get notificationsPersonalizedOffers => 'தனிப்பயன் சலுகைகள்';

  @override
  String get notificationsNewsletter => 'செய்திமடல்';

  @override
  String get contactSupportIntro =>
      'கீழே எங்களை தொடர்பு கொள்ளவும் அல்லது பிரச்சினையை புகாரளிக்கவும். எங்கள் குழு இயன்றவரை விரைவில் உங்களை தொடர்பு கொள்ளும்.';

  @override
  String get contactSupportSectionCustomerSupport => 'வாடிக்கையாளர் ஆதரம்';

  @override
  String get contactSupportEmailLabel => 'மின்னஞ்சல் முகவரி';

  @override
  String get contactSupportEmailValue => 'hello@neosenth.com';

  @override
  String get contactSupportReportProblemSubtitle =>
      'இங்கு ஏதேனும் பிரச்சினை அல்லது தொழில்நுட்ப புகாரை சமர்ப்பிக்கவும்';

  @override
  String get helpSupportSectionContactUs => 'எங்களை தொடர்பு கொள்ளவும்';

  @override
  String get helpSupportSectionFaq => 'அடிக்கடி கேட்கப்படும் கேள்விகள்';

  @override
  String get helpSupportContactSupportButton => 'சப்போர்ட்டை தொடர்பு கொள்ளவும்';

  @override
  String get helpSupportFaqQ1 => 'ஒரு வேலை எப்படி போஸ்ட் செய்வது?';

  @override
  String get helpSupportFaqA1 =>
      'ஃபீட் டேபுக்கு சென்று + பட்டனைத் தட்டவும், அல்லது Jobs பகுதியைத் திறந்து \"Post a job\" என்பதைத் தட்டவும். விவரங்களை நிரப்பி வெளியிடவும்.';

  @override
  String get helpSupportFaqQ2 => 'எந்த கட்டண முறைகள் ஆதரிக்கப்படுகின்றன?';

  @override
  String get helpSupportFaqA2 =>
      'நாங்கள் கார்டு கட்டணங்கள், UPI மற்றும் வாலெட் ஆகியவற்றை ஆதரிக்கிறோம். நீங்கள் கட்டண முறைகளை அமைப்புகளில் இருந்து சேர்க்கவும் அல்லது மாற்றவும் முடியும்.';

  @override
  String get helpSupportFaqQ3 => 'என் கணக்கை எப்படி சரிபார்ப்பது?';

  @override
  String get helpSupportFaqA3 =>
      'உங்கள் சுயவிவரத்தை பூர்த்தி செய்து ஒரு தொலைபேசி எண்ணைச் சேர்க்கவும். உங்கள் அடையாளத்தை உறுதிப்படுத்த நாங்கள் உங்களுக்கு சரிபார்ப்பு குறியீடு அல்லது இணைப்பை அனுப்பலாம்.';

  @override
  String get helpSupportFaqQ4 =>
      'நான் ஹையர் செய்த சேவையை ரத்து செய்ய முடியுமா?';

  @override
  String get helpSupportFaqA4 =>
      'ஆம். Job அல்லது Bid விவரப் பக்கத்தைத் திறந்து வேலை ஆரம்பிக்கும் முன் \"Cancel\" ஐ பயன்படுத்தவும். பணம் திருப்புதல் எங்கள் ரத்து கொள்கையின் அடிப்படையில் இருக்கும்.';

  @override
  String get reportProblemIssueTitleLabel => 'சிக்கலின் தலைப்பு';

  @override
  String get reportProblemIssueTitleHint =>
      'எ.கா.: ஜாப் வீடியோ அப்லோடு ஆகவில்லை';

  @override
  String get reportProblemDescriptionLabel => 'விளக்கம்';

  @override
  String get reportProblemDescriptionHint =>
      'உங்கள் பிரச்சினையை இங்கே எழுதுங்கள்';

  @override
  String get reportProblemSupportingText => 'உதவிக் குறிப்புகள்';

  @override
  String get reportProblemUploadProofLabel => 'ப்ரூஃஃஃஃஃஃஃஃஃ்அப் ஏற்றவும்';

  @override
  String get reportProblemUploadButtonTitle =>
      'படங்கள் அல்லது வீடியோக்களைச் சேர்க்கவும்';

  @override
  String get reportProblemUploadButtonSubtitle =>
      'அதிகபட்சம் 3 கோப்புகள் (ஒவ்வொன்றும் 100MB வரை)';

  @override
  String get reportProblemSubmitButton => 'சமர்ப்பிக்கவும்';

  @override
  String get customerReviews => 'Customer reviews';

  @override
  String get termsOfServiceFullText =>
      '1. Acceptance of Terms\nWelcome to ViHi, a video-based gig hiring platform operated by Neosenth India Private Limited (“Company,” “we,” “us,” or “our”).\nBy accessing or using the ViHi platform, website, or mobile application (collectively, the “Service”), you agree to be bound by these Terms of Service (“Terms”).\nIf you do not agree to these Terms, you should not access or use the Service.\nWe may update these Terms from time to time. When we make material changes, we will update the “Last Updated” date and may notify users through the platform or email. Your continued use of the Service after such changes constitutes acceptance of the updated Terms.\nYour use of ViHi is also subject to our Privacy Policy.\n\n2. Description of Service\nViHi is a platform that enables freelancers (“Talent”) and clients (“Hirers”) to connect through video-based profiles and discovery tools.\nThe platform may provide features such as:\n• Video profile creation and hosting\n• Talent discovery and job posting\n• AI-powered recommendations and matching\n• In-platform messaging and communication\n• Payment facilitation through third-party providers\n\nPlatform Role\nViHi acts solely as a technology platform that facilitates connections between Talent and Hirers.\nNeosenth is not a party to any agreement between users, and we do not guarantee the quality, legality, or completion of services offered through the platform.\n\nIndependent Contractors\nTalent using the platform operate as independent contractors. Nothing in these Terms creates an employment, partnership, or agency relationship between Neosenth and any user.\n\n3. User Accounts\n3.1 Registration\nTo access certain features of ViHi, you must create an account.\nYou agree to:\n• Provide accurate and complete information\n• Maintain and update your information as necessary\n• Keep your login credentials secure\n• Notify us immediately of any unauthorized use of your account\n• Be responsible for activities that occur under your account\n\n3.2 Account Types\nViHi supports different account roles:\n• Talent Account – for freelancers seeking opportunities\n• Hirer Account – for individuals or organizations hiring talent\nUsers may operate as both Talent and Hirer within the same account.\n\n3.3 Age Requirement\nYou must be at least 18 years old to create an account or use the Service.\n\n4. User Content and Video Profiles\n4.1 Ownership of Content\nYou retain ownership of the content you upload to ViHi, including videos, images, and profile information.\nBy uploading content, you grant the Company a non-exclusive, worldwide, royalty-free license to host, display, reproduce, distribute, and promote such content for the purposes of operating and improving the platform.\n\n4.2 Content Guidelines\nYou agree that content you upload will not:\n• Contain false or misleading information\n• Include sexually explicit or pornographic material\n• Promote violence, harassment, discrimination, or hate\n• Infringe intellectual property rights of others\n• Violate privacy rights of individuals\n• Contain malware, viruses, or harmful code\n• Include spam or deceptive promotional content\n• Impersonate another person or organization\n\n4.3 Content Removal\nWe reserve the right to remove or restrict any content that violates these Terms or may harm users or the platform.\nRepeated violations may result in suspension or termination of your account.\n\n5. Platform Intellectual Property\nAll intellectual property related to the ViHi platform, including but not limited to:\n• software\n• product design\n• user interface\n• branding and trademarks\n• algorithms and technology\nis owned by Neosenth India Private Limited.\nUsers are granted a limited, non-exclusive, non-transferable license to access and use the platform in accordance with these Terms.\nYou may not copy, distribute, reverse engineer, or exploit any part of the platform without written permission.\n\n6. Payments and Fees\n6.1 Subscription Model\nViHi may operate on a subscription-based pricing model. Pricing and billing terms will be communicated within the platform.\nUnless otherwise stated, subscription fees are non-refundable, except where required by law.\n\n6.2 Payment Processing\nPayments are processed through secure third-party payment providers.\nFor certain services, the platform may facilitate escrow or payment holding until work is completed and approved.\nViHi does not guarantee payment performance or the successful completion of services between users.\n\n6.3 Payment Disputes\nIf a dispute arises regarding payment for services between users, we encourage users to attempt to resolve the issue directly.\nWhere necessary, ViHi may assist with mediation or temporarily hold funds while a dispute is reviewed.\n\n7. User Conduct\nWhen using ViHi, you agree not to:\n• Violate any applicable laws or regulations\n• Impersonate another person or entity\n• Harass, threaten, or abuse other users\n• Send spam or unsolicited communications\n• Upload malicious software or harmful content\n• Attempt to gain unauthorized access to our systems\n• Interfere with platform functionality\n• Scrape, harvest, or collect data from the platform without permission\n• Use bots, automation, or scripts to manipulate the platform\n• Circumvent platform algorithms or security features\n• Create multiple accounts to abuse promotions or services\n\n8. AI Features and Recommendations\nViHi may use automated systems and algorithms to recommend Talent or opportunities based on profile data and platform activity.\nThese recommendations are provided for convenience and do not guarantee outcomes, accuracy, or hiring decisions.\n\n9. Dispute Resolution\n9.1 Disputes Between Users\nViHi is not responsible for disputes between Talent and Hirers.\nUsers are encouraged to resolve disputes directly. In certain cases, our support team may assist in mediation.\n\n9.2 Disputes With the Company\nAny dispute arising out of these Terms shall first be attempted to be resolved through good faith negotiations.\nIf unresolved, the dispute shall be settled through arbitration in accordance with the Arbitration and Conciliation Act, 1996 (India).\nThe seat of arbitration shall be Bangalore, India and proceedings shall be conducted in English.\n\n10. Disclaimers\nThe Service is provided “as is” and “as available.”\nTo the maximum extent permitted by law, the Company disclaims all warranties, express or implied.\nWe do not guarantee:\n• the quality or accuracy of user content\n• the performance or reliability of Talent or Hirers\n• uninterrupted or error-free platform operation\n• results from AI-powered matching or recommendations\n\n11. Limitation of Liability\nTo the maximum extent permitted by law, Neosenth shall not be liable for any indirect, incidental, special, consequential, or punitive damages.\n\n12. Indemnification\nYou agree to indemnify and hold harmless Neosenth India Private Limited, its directors, employees, and affiliates from any claims, damages, liabilities, or expenses arising from:\n• your use of the platform\n• your violation of these Terms\n• infringement of any third-party rights\n• disputes between you and other users\n\n13. Account Suspension and Termination\nWe may suspend or terminate your account if:\n• you violate these Terms\n• your activity poses risk to other users or the platform\n• required by law or regulatory authorities\nUpon termination:\n• your access to the platform will cease\n• your content may be removed\n• outstanding disputes or payments may be held until resolved\nUsers may also delete their account through account settings.\n\n14. Force Majeure\nWe are not responsible for delays or failures in service caused by events beyond our reasonable control, including natural disasters, internet outages, or government actions.\n\n15. Governing Law\nThese Terms shall be governed by and interpreted in accordance with the laws of India.\n\n16. Survival\nThe following provisions shall survive termination of this Agreement:\n• Intellectual Property\n• Limitation of Liability\n• Indemnification\n• Dispute Resolution\n• Governing Law\n\n17. Contact Us\nIf you have questions about these Terms, please contact us at:\nGeneral Support\nhello@neosenth.com';

  @override
  String get jobDetailsAccept => 'ஏற்றுக்கொள்';

  @override
  String get jobBidUnavailable => 'ஏலம் (கிடைக்கவில்லை)';

  @override
  String get jobViewBid => 'ஏலத்தைப் பார்க்கவும்';

  @override
  String get jobBidAction => 'ஏலம்';

  @override
  String get selectedDate => 'தேர்ந்தெடுக்கப்பட்ட தேதி';

  @override
  String get myBidsTitle => 'எனது ஏலங்கள்';

  @override
  String get bidsFilterAll => 'அனைத்தும்';

  @override
  String get bidsFilterHired => 'பணியமர்த்தப்பட்டார்';

  @override
  String get bidsFilterPending => 'நிலுவையில் உள்ளது';

  @override
  String get bidsFilterRejected => 'நிராகரிக்கப்பட்டது';

  @override
  String get bidsNoBids => 'இன்னும் ஏலங்கள் இல்லை.';

  @override
  String get bidsCancelConfirmTitle => 'இந்த ஏலத்தை ரத்து செய்யவா?';

  @override
  String get bidsCancelConfirmMessage =>
      'நிச்சயமாக இந்த ஏலத்தை ரத்து செய்ய விரும்புகிறீர்களா? இந்தச் செயலை மாற்ற முடியாது.';

  @override
  String get bidsKeepBid => 'ஏலத்தை வைத்திருங்கள்';

  @override
  String get bidsConfirmCancel => 'ரத்து செய்வதை உறுதிப்படுத்தவும்';

  @override
  String get bidsCancelSuccess => 'ஏலம் வெற்றிகரமாக ரத்து செய்யப்பட்டது';

  @override
  String get bidsCancelError => 'ஏலத்தை ரத்து செய்ய முடியவில்லை';

  @override
  String get bidsViewDetails => 'விவரங்களைக் காண்க';

  @override
  String get bidsCancelling => 'ரத்து செய்யப்படுகிறது...';

  @override
  String get bidsCancelBid => 'ஏலத்தை ரத்து செய்';

  @override
  String get bidsStatusPending => 'நிலுவையில் உள்ளது';

  @override
  String get bidsStatusAccepted => 'ஏற்கப்பட்டது';

  @override
  String get bidsStatusRejected => 'நிராகரிக்கப்பட்டது';

  @override
  String get bidsStatusWithdrawn => 'திரும்பப் பெறப்பட்டது';

  @override
  String get bidsStatusHired => 'பணியமர்த்தப்பட்டார்';

  @override
  String get bidsStatusUnknown => 'தெரியவில்லை';

  @override
  String get bidDetailsYourAmount => 'உங்கள் ஏலத் தொகை';

  @override
  String get bidDetailsJobDescription => 'பணி விளக்கம்';

  @override
  String bidDetailsSubmittedAt(Object time) {
    return '$time முன்பு சமர்ப்பிக்கப்பட்டது';
  }

  @override
  String get bidDetailsEmployer => 'வேலை வழங்குபவர்';

  @override
  String get bidDetailsRejectedMessage =>
      'இந்த ஏலம் தேர்ந்தெடுக்கப்படவில்லை. மற்ற வேலைகளை ஆராய்ந்து தொடர்ந்து விண்ணப்பிக்கவும்.';

  @override
  String get bidDetailsChatWithClient => 'வாடிக்கையாளருடன் அரட்டை அடிக்கவும்';

  @override
  String get jobDetailTitle => 'வேலை';

  @override
  String get bidsSectionTitle => 'ஏலங்கள்';

  @override
  String get couldNotLoadBids => 'ஏலங்களை ஏற்ற முடியவில்லை';

  @override
  String get bidAcceptedMessage => 'ஏலம் ஏற்றுக்கொள்ளப்பட்டது';

  @override
  String get bidRejectedMessage => 'ஏலம் நிராகரிக்கப்பட்டது';

  @override
  String get failedToAcceptBid => 'ஏலத்தை ஏற்பதில் தோல்வி';

  @override
  String get failedToRejectBid => 'ஏலத்தை நிராகரிப்பதில் தோல்வி';

  @override
  String get hiredSuccessMessage =>
      'பணியமர்த்தப்பட்டார்! நீங்கள் உரையாடலில் அரட்டை அடிக்கலாம்.';

  @override
  String get failedToHire => 'பணியமர்த்துவதில் தோல்வி';

  @override
  String get bidderLabel => 'ஏலதாரர்';

  @override
  String get chatAction => 'அரட்டை';

  @override
  String get jobNotFound => 'வேலை காணப்படவில்லை';

  @override
  String jobBidCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பிட்கள்',
      one: '1 பிட்',
    );
    return '$_temp0';
  }

  @override
  String get jobPostedByYou =>
      'இந்த வேலையை நீங்கள் பதிவிட்டுள்ளீர்கள். வேலை விவரங்களிலிருந்து பிட்களைக் காணவும்.';

  @override
  String get jobBiddingClosed => 'இந்த வேலைக்கான பிடிங் முடிவடைந்தது.';

  @override
  String bidsLeftToday(int count) {
    return 'இன்று மீதமுள்ள பிட்கள்: $count';
  }

  @override
  String get noBidsLeftToday =>
      'இன்று உங்களுக்கு பிட்கள் எதுவும் மீதமில்லை. நாளை மீண்டும் முயற்சிக்கவும்.';

  @override
  String get bidAmountLabel => 'தொகை (INR)';

  @override
  String get bidPitchLabel => 'பிட்ச் (விருப்பமானது)';

  @override
  String get submitBidAction => 'பிட் சமர்ப்பி';

  @override
  String get enterValidAmount => 'சரியான தொகையை உள்ளிடவும்';

  @override
  String get pitchTooLong => 'பிட்ச் மிகவும் நீளமாக உள்ளது';

  @override
  String get bidQueuedOffline => 'ஆன்லைனில் வரும்போது பிட் சமர்ப்பிக்கப்படும்';

  @override
  String get bidPlacedSuccess => 'பிட் வெற்றிகரமாக சமர்ப்பிக்கப்பட்டது';

  @override
  String get bidSourceUnavailable =>
      'ஆதார வீடியோ கிடைக்கவில்லை. இந்த வேலைக்கு இனி பிட்களை ஏற்க முடியாது.';

  @override
  String get bidPlaceError => 'பிட் சமர்ப்பிப்பதில் தோல்வி';

  @override
  String get bidsQuotaUnavailable => 'கோட்டா கிடைக்கவில்லை';

  @override
  String get bidsTimeJustNow => 'இப்பொழுது';

  @override
  String bidsTimeMinsAgo(int minutes) {
    return '$minutes நிமிடங்களுக்கு முன்';
  }

  @override
  String bidsTimeHrsAgo(int hours) {
    return '$hours மணிநேரங்களுக்கு முன்';
  }

  @override
  String bidsTimeDaysAgo(int days) {
    return '$days நாட்களுக்கு முன்';
  }

  @override
  String bidsLeft(int left, int total) {
    return '$left/$total மீதமுள்ளது';
  }

  @override
  String get jobLabel => 'பணி';

  @override
  String bidCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ஏலங்கள்',
      one: '1 ஏலம்',
    );
    return '$_temp0';
  }

  @override
  String get moreLabel => 'மேலும்';

  @override
  String get lessLabel => 'குறைவாக';

  @override
  String get editPostLabel => 'பதிவைத் திருத்து';

  @override
  String get deletePostLabel => 'நீக்கு';

  @override
  String get deleteVideoTitle => 'வீடியோவை நீக்கு';

  @override
  String get deleteVideoConfirmation =>
      'நிச்சயமாக இந்த வீடியோவை நீக்க விரும்புகிறீர்களா? இந்தச் செயலை மாற்ற முடியாது.';

  @override
  String get notInterestedInPost => 'இந்தப் பதிவில் விருப்பமில்லை';

  @override
  String get reportLabel => 'புகார்';

  @override
  String get interestedInPost => 'இந்தப் பதிவில் விருப்பம் உள்ளது';

  @override
  String get notInterestedInVideo => 'எனக்கு இந்த வீடியோவில் விருப்பமில்லை';

  @override
  String notInterestedInCreator(String username) {
    return 'எனக்கு @$username மீது விருப்பமில்லை';
  }

  @override
  String get alreadySeenVideo =>
      'நான் ஏற்கனவே இந்த வீடியோவைப் பார்த்துவிட்டேன்';

  @override
  String get otherLabel => 'மற்றவை';

  @override
  String get notInterestedTitle => 'விருப்பமில்லை';

  @override
  String get reportReasonHateSpeech => 'வெறுப்புப் பேச்சு';

  @override
  String get reportReasonViolence => 'வன்முறை';

  @override
  String get reportReasonNudity => 'நிர்வாணம்';

  @override
  String get reportReasonMisinformation => 'தவறான தகவல்';

  @override
  String get reportReasonCopyright => 'பதிப்புரிமை';

  @override
  String get reportReasonSelfHarm => 'சுய-தீங்கு';

  @override
  String get originalSoundLabel => 'அசல் ஒலி';

  @override
  String get creatorLabel => 'உருவாக்கியவர்';

  @override
  String get userLabel => 'பயனர்';

  @override
  String get searchHint => 'தேடுக';

  @override
  String get copyLinkLabel => 'லிங்க் காப்பி செய்க';

  @override
  String get whatsappLabel => 'வாட்ஸ்அப்';

  @override
  String get smsLabel => 'எஸ்எம்எஸ்';

  @override
  String get facebookLabel => 'பேஸ்புக்';

  @override
  String get threadsLabel => 'த்ரெட்ஸ்';

  @override
  String get moreShareLabel => 'மேலும்';

  @override
  String get linkCopiedMessage => 'லிங்க் கிளிப்போர்டில் காப்பி செய்யப்பட்டது';

  @override
  String get commentsTitle => 'கருத்துகள்';

  @override
  String get noCommentsMessage => 'இன்னும் கருத்துகள் எதுவும் இல்லை.';

  @override
  String get writeCommentHint => 'இதைப்பற்றி நீங்கள் என்ன நினைக்கிறீர்கள்?';

  @override
  String get replyAction => 'பதிலளி';

  @override
  String viewReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பதில்களைக் காண்க',
      one: '1 பதிலைப் காண்க',
    );
    return '$_temp0';
  }

  @override
  String get hideReplies => 'பதில்களை மறை';

  @override
  String get editCommentAction => 'கருத்தைத் தொகு';

  @override
  String get deleteCommentAction => 'கருத்தை நீக்கு';

  @override
  String get deleteCommentTitle => 'கருத்தை நீக்கவா?';

  @override
  String get deleteCommentConfirmation => 'இந்தக் கருத்து அகற்றப்படும்.';

  @override
  String get reportCommentTitle => 'கருத்தைப் புகாரளி';

  @override
  String get commentReportedMessage =>
      'கருத்து புகாரளிக்கப்பட்டது. சமூகத்தைப் பாதுகாப்பாக வைக்க உதவியதற்கு நன்றி.';

  @override
  String get alreadyReportedComment =>
      'நீங்கள் ஏற்கனவே இந்தக் கருத்தைப் புகாரளித்துள்ளீர்கள்.';

  @override
  String commentTooLongError(int max) {
    return 'கருத்து $max எழுத்துகளுக்கு மிகாமல் இருக்க வேண்டும்';
  }

  @override
  String replyingToLabel(String username) {
    return '@$username என்பவருக்குப் பதிலளிக்கிறீர்கள்';
  }

  @override
  String get editingCommentLabel => 'கருத்தைத் தொகுக்கிறீர்கள்';

  @override
  String get alertsFilterAll => 'அனைத்தும்';

  @override
  String get alertsFilterBids => 'ஏலங்கள்';

  @override
  String get alertsFilterLikes => 'விருப்பங்கள்';

  @override
  String get alertsFilterComments => 'கருத்துகள்';

  @override
  String get alertsFilterFollowers => 'பின்தொடர்பவர்கள்';

  @override
  String get alertTitleNewLike => 'புதிய விருப்பம்';

  @override
  String get alertTitleNewComment => 'புதிய கருத்து';

  @override
  String get alertTitleMention => 'குறிப்பிடுதல்';

  @override
  String get alertTitleReply => 'பதில்';

  @override
  String get alertTitleNewFollower => 'புதிய பின்தொடர்பவர்';

  @override
  String get alertTitleNewMessage => 'புதிய செய்தி';

  @override
  String get alertTitleVideoReady => 'வீடியோ தயார்';

  @override
  String get alertTitleMilestone => 'மைல்கல்';

  @override
  String get alertTitleAlert => 'எச்சரிக்கை';

  @override
  String get alertTitleBidAlert => 'ஏல எச்சரிக்கை';

  @override
  String get alertSubtitleNewFollowerNoActor =>
      'உங்களுக்கு புதிய பின்தொடர்பவர் உள்ளார்.';

  @override
  String alertSubtitleNewFollowerActor(String actor) {
    return '$actor உங்களை பின்தொடர தொடங்கினார்.';
  }

  @override
  String get alertSubtitleDefaultNoActor => 'உங்களுக்கு புதிய அப்டேட் உள்ளது.';

  @override
  String alertSubtitleDefaultActor(String actor) {
    return '$actor அப்டேட் அனுப்பியுள்ளார்.';
  }

  @override
  String get alertBidBestMatch => 'சிறந்த பொருத்தம்';

  @override
  String alertBidSubtitle(String actor) {
    return '$actor ஏலம் கேட்டுள்ளார்.';
  }

  @override
  String get alertBidAccepted => 'ஏற்கப்பட்டது';

  @override
  String get alertBidDenied => 'மறுக்கப்பட்டது';

  @override
  String get alertBidCompleted => 'முடிந்தது';

  @override
  String get alertActionAccept => 'ஏற்க';

  @override
  String get alertActionDeny => 'மறுக்க';

  @override
  String get alertActionChat => 'அரட்டை';

  @override
  String get alertActionOpen => 'திறக்க';

  @override
  String get alertActionView => 'பார்க்க';

  @override
  String get alertActionProfile => 'சுயவிவரம்';

  @override
  String get alertActionDefault => 'செயல்';

  @override
  String get alertActionMessage => 'செய்தி';

  @override
  String get alertActionFollowBack => 'பின்தொடரவும்';
}
