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
      'ViHi uses your birthday to confirm you meet the 18+ requirement and personalize your experience.';

  @override
  String get minimumAgeRequirement => 'You must be at least 18 to use ViHi.';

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
  String get gigRadius => 'கிக் வரம்பு';

  @override
  String get showOnlyNearbyGigs => 'அருகிலுள்ள கிக்களை மட்டும் காட்டு';

  @override
  String get gigRadiusPreferenceSubtitle =>
      'வேகமான பயணத்திற்காக உங்கள் வேலை தேடலை அருகிலுள்ள பகுதிக்குள் மட்டுப்படுத்துகிறது.';

  @override
  String gigRadiusValue(int value) {
    return '$value கிமீ';
  }

  @override
  String get turnOnCaptions => 'வசனங்களை இயக்கவும்';

  @override
  String get showCaptionsWhileWatchingVideos =>
      'வீடியோக்கள் பார்க்கும் போது வசனங்களைக் காண்பி';

  @override
  String get captionSize => 'வசன அளவு';

  @override
  String get captionSizeSmall => 'சிறியது';

  @override
  String get captionSizeDefault => 'இயல்புநிலை';

  @override
  String get captionSizeMedium => 'நடுத்தரம்';

  @override
  String get captionSizeLarge => 'பெரியது';

  @override
  String get captionSizeExtraLarge => 'மிகப் பெரியது';

  @override
  String get captionPreview => 'வசன முன்னோட்டம்';

  @override
  String get captionsPreparingTitle => 'வசனங்கள் தயாராகின்றன';

  @override
  String get captionsPreparingMessage =>
      'வசனங்கள் தயார் ஆனவுடன் விருப்பங்கள் இங்கே தோன்றும்.';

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
  String get feedGigs => 'பணிகள்';

  @override
  String get quote => 'ஏலம்';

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
  String get gigHistory => 'பணி வரலாறு';

  @override
  String get quoteHistory => 'ஏல வரலாறு';

  @override
  String get profilePosts => 'பதிவுகள்';

  @override
  String get profileFollowers => 'பின்தொடர்பவர்கள்';

  @override
  String get profileRatings => 'மதிப்பீடுகள்';

  @override
  String get profileGigs => 'பணிகள்';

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
      'ViHi uses your camera so you can take a profile photo when you choose. This helps others recognize you.';

  @override
  String get photoLibraryAccessMessage =>
      'ViHi uses your photo library so you can choose a profile photo when you choose. This helps others recognize you.';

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
  String get deny => 'மறுக்கவும்';

  @override
  String get ok => 'சரி';

  @override
  String get inbox => 'இன்பாக்ஸ்';

  @override
  String get searchInbox => 'இன்பாக்ஸைத் தேடு...';

  @override
  String get inboxFilterAll => 'அனைத்தும்';

  @override
  String get inboxFilterUnread => 'படிக்காதவை';

  @override
  String get inboxFilterGigs => 'கிக்ஸ்';

  @override
  String get inboxWorkflowQuoteAccepted => 'கோட் ஏற்கப்பட்டது';

  @override
  String get inboxWorkflowHired => 'ஹையர் செய்யப்பட்டது';

  @override
  String get inboxWorkflowStartRequested => 'தொடங்க கோரப்பட்டது';

  @override
  String get inboxWorkflowInProgress => 'நடைபெறுகிறது';

  @override
  String get inboxWorkflowCompletionRequested => 'நிறைவு கோரப்பட்டது';

  @override
  String get inboxWorkflowReviewPending => 'ரிவ்யூ நிலுவையில் உள்ளது';

  @override
  String get inboxWorkflowCancellationPending => 'ரத்து நிலுவையில் உள்ளது';

  @override
  String get inboxWorkflowGigUpdate => 'கிக் அப்டேட்';

  @override
  String inboxWorkflowActiveGigs(int count) {
    return '$count செயலிலுள்ள கிக்ஸ்';
  }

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
  String get reject => 'நிராகரிக்கவும்';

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
  String get createGigPost => 'பணிப் பதிவை உருவாக்கு';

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
  String get reportWhyPostTitle => 'இந்தப் பதிவை ஏன் புகாரளிக்கிறீர்கள்?';

  @override
  String get reportWhyPostSubtitle =>
      'உங்கள் புகார் அநாமதேயமானது மற்றும் ViHi பாதுகாப்பாக இருக்க உதவுகிறது.';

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
      'ViHi பாதுகாப்பாக வைத்திருக்க உதவியதற்கு நன்றி. எங்கள் குழு இந்த புகாரை மதிப்பாய்வு செய்து தேவைப்பட்டால் பொருத்தமான நடவடிக்கை எடுக்கும்.';

  @override
  String get reportThanksButton => 'முகப்பு';

  @override
  String get reportAndBlock => 'புகாரளி மற்றும் முடக்கு';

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
  String get chatSafetyActionError => 'இந்த செயலை இப்போது முடிக்க முடியவில்லை.';

  @override
  String get chatSafetyStatusError =>
      'இந்த உரையாடலின் தடை நிலையை சரிபார்க்க முடியவில்லை.';

  @override
  String get chatDeleteChat => 'அரட்டையை நீக்கு';

  @override
  String get chatDeleteChatTitle => 'இந்த அரட்டையை நீக்கவா?';

  @override
  String get chatDeleteChatMessage =>
      'இந்த உரையாடல் உங்கள் இன்பாக்ஸில் இருந்து நீக்கப்படும்.';

  @override
  String get chatDeleteChatSuccess => 'அரட்டை நீக்கப்பட்டது';

  @override
  String chatUnblockTitle(String username) {
    return '$username ஐ தடை நீக்கவா?';
  }

  @override
  String get chatUnblockMessage =>
      'அவர்கள் மீண்டும் உங்களுக்கு செய்தி அனுப்ப முடியும்.';

  @override
  String get chatBlockedByPeerTitle =>
      'இந்த கணக்குக்கு நீங்கள் செய்தி அனுப்ப முடியாது';

  @override
  String get chatBlockedByPeerMessage =>
      'இந்த கணக்கு இந்த உரையாடலைக் கட்டுப்படுத்தியுள்ளது.';

  @override
  String get chatBlockedByYouMessage =>
      'நீங்கள் இந்த கணக்கை தடை செய்துள்ளீர்கள். மீண்டும் செய்தி அனுப்ப தடை நீக்கவும்.';

  @override
  String get chatBlockedSendMessageError =>
      'இந்த உரையாடலில் இனி நீங்கள் செய்தி அனுப்ப முடியாது.';

  @override
  String chatBlockSuccess(String username) {
    return '$username தடுக்கப்பட்டார்';
  }

  @override
  String chatUnblockSuccess(String username) {
    return '$username தடை நீக்கப்பட்டார்';
  }

  @override
  String get block => 'தடு';

  @override
  String get shareProfile => 'சுயவிவரத்தைப் பகிர்';

  @override
  String get profileTabVideos => 'வீடியோக்கள்';

  @override
  String get profileTabGigsPosted => 'வெளியிடப்பட்ட வேலைகள்';

  @override
  String get profileTabGigsDone => 'நிறைவு செய்த வேலைகள்';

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
  String get appUpdate => 'ஆப் புதுப்பிப்பு';

  @override
  String get appStore => 'ஆப் ஸ்டோர்';

  @override
  String get playStore => 'பிளே ஸ்டோர்';

  @override
  String get shorebird => 'ஷோர்பேர்ட்';

  @override
  String get appUpdateInstalledVersion => 'தற்போதைய பதிப்பு';

  @override
  String get appUpdateCheckAgain => 'மீண்டும் சரிபார்க்கவும்';

  @override
  String appUpdateCheckAgainCountdown(int seconds) {
    return '$seconds விநாடிகளில் மீண்டும் சரிபார்க்கவும்';
  }

  @override
  String get appUpdateStatusNotChecked => 'இன்னும் சரிபார்க்கப்படவில்லை';

  @override
  String get appUpdateStatusUnsupported => 'கிடைக்கவில்லை';

  @override
  String get appUpdateStatusChecking =>
      'புதுப்பிப்புகள் சரிபார்க்கப்படுகின்றன...';

  @override
  String get appUpdateStatusUpToDate => 'சமீபத்திய பதிப்பில் உள்ளது';

  @override
  String get appUpdateStatusAvailable => 'புதுப்பிப்பு கிடைக்கிறது';

  @override
  String get appUpdateStatusInProgress => 'புதுப்பிப்பு நடைபெற்று வருகிறது';

  @override
  String get appUpdateStatusDownloaded => 'முடிக்க தயாராக உள்ளது';

  @override
  String get appUpdateStatusOpenStore => 'பிளே ஸ்டோரில் திறக்கவும்';

  @override
  String get appUpdateStatusError => 'இப்போது சரிபார்க்க முடியவில்லை';

  @override
  String get appUpdateDownloadUpdate => 'இப்போதே புதுப்பிக்கவும்';

  @override
  String get appUpdateRestartToInstall => 'முடிக்க மீண்டும் தொடங்கவும்';

  @override
  String get appUpdateOpenPlayStore => 'பிளே ஸ்டோர் திறக்கவும்';

  @override
  String get appUpdateDownloadPatch => 'இப்போதே புதுப்பிக்கவும்';

  @override
  String get appUpdateInstallNow => 'இப்போது நிறுவு';

  @override
  String get appUpdateRequiredFromPlayStore => 'Play Store-இலிருந்து தேவை';

  @override
  String get appUpdatePatchForCurrentVersion => 'தற்போதைய பதிப்பிற்கான பேட்ச்';

  @override
  String get appUpdateShorebirdOutdated => 'பேச் கிடைக்கிறது';

  @override
  String get appUpdateShorebirdRestartRequired => 'மீண்டும் தொடங்க வேண்டும்';

  @override
  String get appUpdateShorebirdUnavailable => 'இந்த பில்டில் கிடைக்கவில்லை';

  @override
  String get appUpdateShorebirdBlockedByPlayStore =>
      'பிளே ஸ்டோர் புதுப்பிப்புக்கு முன்னுரிமை';

  @override
  String get appUpdateIosTitle => 'புதுப்பிப்புகள் ஆப் ஸ்டோர் மூலம் கிடைக்கும்';

  @override
  String get appUpdateIosPlaceholder =>
      'iPhone-ல் புதிய பதிப்புகளை நிறுவ ஆப் ஸ்டோரைக் பயன்படுத்தவும். ஏற்கனவே பதிவிறக்கம் செய்யப்பட்ட புதுப்பிப்பை முடிக்க மீண்டும் தொடங்க வேண்டுமெனில், அதை இங்கிருந்து செய்யலாம்.';

  @override
  String get appUpdateCheckingMessage =>
      'உங்கள் ஆப்பிற்கு புதிய பதிப்பு கிடைக்கிறதா என்பதை நாங்கள் சரிபார்க்கிறோம்.';

  @override
  String get appUpdateUpToDateMessage =>
      'உங்களிடம் ஏற்கனவே ஆப்பின் சமீபத்திய கிடைக்கக்கூடிய பதிப்பு உள்ளது.';

  @override
  String get appUpdateAvailableMessageSimple =>
      'ஆப்பின் புதிய பதிப்பு தயாராக உள்ளது. அனைத்தும் புதுப்பித்த நிலையில் இருக்க இப்போதே புதுப்பிக்கவும்.';

  @override
  String get appUpdateStoreRequiredCardMessage =>
      'Play Store-இல் புதிய கட்டாய பதிப்பு கிடைக்கிறது. பேட்ச்களைவிட ஸ்டோர் வெளியீடுகள் எப்போதும் முன்னிலையில் இருக்க இதை இப்போது நிறுவவும்.';

  @override
  String get appUpdateStoreInProgressCardMessage =>
      'தேவையான Play Store அப்டேட் ஏற்கனவே நடைபெறுகிறது. அது முடியும் வரை ஆப்பை திறந்தே வைத்திருங்கள்.';

  @override
  String get appUpdateStoreInstallReadyCardMessage =>
      'தேவையான Play Store அப்டேட் நிறுவலை முடிக்க தயாராக உள்ளது.';

  @override
  String get appUpdateInProgressMessage =>
      'உங்கள் புதுப்பிப்பு தயாராகிக் கொண்டிருக்கிறது. அது முடியும் வரை ஆப்பை திறந்தே வைத்திருங்கள்.';

  @override
  String get appUpdateReadyMessage =>
      'புதுப்பிப்பு பதிவிறக்கம் செய்யப்பட்டுள்ளது. நிறுவலை முடிக்க ஆப்பை மீண்டும் தொடங்கவும்.';

  @override
  String get appUpdatePatchAvailableMessage =>
      'இந்த சாதனத்தில் ஏற்கனவே நிறுவப்பட்டுள்ள பதிப்பிற்கு ஒரு பேட்ச் கிடைக்கிறது.';

  @override
  String get appUpdatePatchReadyAutoRestartMessage =>
      'பேட்ச் தயாராக உள்ளது. இப்போது ரீஸ்டார்ட் செய்தால் ஆப் தானாக மீண்டும் திறக்கும்.';

  @override
  String get appUpdateCloseAppToApply => 'பயன்படுத்த ஆப்பை மூடு';

  @override
  String get appUpdateReopenManuallyMessage =>
      'அப்டேட் பதிவிறக்கம் செய்யப்பட்டது. அதை பயன்படுத்த ஆப்பை மூடி மீண்டும் திறக்கவும்.';

  @override
  String get appUpdateOpenStoreMessage =>
      'பிளே ஸ்டோரிலிருந்து ஆப்பின் சமீபத்திய பதிப்பைப் பெறுங்கள்.';

  @override
  String get appUpdateStoreRequiredTitle => 'Play Store-இலிருந்து தேவை';

  @override
  String get appUpdateStoreRequiredMessage =>
      'இந்த ஆப்பிற்கு சரியான அப்டேட்கள் தொடர்ந்து கிடைக்க புதிய ஸ்டோர் பதிப்பு அவசியம். தொடர Google Play-இலிருந்து அப்டேட் செய்யவும்.';

  @override
  String get appUpdateStoreInstallRequiredTitle =>
      'தேவையான Play Store அப்டேட்டை முடிக்கவும்';

  @override
  String get appUpdateStoreInstallRequiredMessage =>
      'தேவையான Play Store அப்டேட் நிறுவ தயாராக உள்ளது. இந்த சாதனம் சமீபத்திய ஆதரிக்கப்பட்ட பதிப்பில் இருக்க இப்போது நிறுவலை முடிக்கவும்.';

  @override
  String get appUpdateUnsupportedBuildTitle =>
      'இந்த பில்டில் புதுப்பிப்புகள் கிடைக்கவில்லை';

  @override
  String get appUpdateUnsupportedBuildMessage =>
      'இங்கே புதுப்பிப்புகளைப் பெற இந்த சாதனத்தில் ஆப்பின் பிளே ஸ்டோர் பதிப்பை நிறுவவும்.';

  @override
  String get appUpdateErrorMessage =>
      'இப்போது புதுப்பிப்பு சரிபார்ப்பை முடிக்க முடியவில்லை. சிறிது நேரம் கழித்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String appUpdateCurrentPatch(int number) {
    return 'தற்போதைய பேச்: $number';
  }

  @override
  String appUpdateNextPatch(int number) {
    return 'பதிவிறக்கம் செய்யப்பட்ட பேச்: $number';
  }

  @override
  String appUpdateAvailableVersionCode(int code) {
    return 'கிடைக்கக்கூடிய பதிப்பு குறியீடு: $code';
  }

  @override
  String appUpdateStalenessDays(int days) {
    return '$days நாளாக கிடைக்கிறது';
  }

  @override
  String get shareWith => 'பகிர்';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get whatsappStatus => 'WhatsApp நிலை';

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
  String get gigRibbonView => 'காண்க';

  @override
  String get gigDetailsUrgent => 'அவசரம்';

  @override
  String get gigDetailsGigCompleted => 'வேலை முடிந்தது';

  @override
  String get gigDetailsGigInProgress => 'வேலை நடக்கிறது';

  @override
  String get gigDetailsEngineerArriving => 'பொறியாளர் வருகிறார்';

  @override
  String get gigDetailsGigStartPending => 'வேலை தொடங்குவதற்கு காத்திருக்கிறது';

  @override
  String get gigDetailsCancelGig => 'வேலையை ரத்து செய்';

  @override
  String get gigDetailsReject => 'நிராகரி';

  @override
  String get gigDetailsStart => 'தொடங்கு';

  @override
  String get gigDetailsHire => 'நியமி';

  @override
  String get gigDetailsMarkAsDone => 'முடிந்ததாகக் குறி';

  @override
  String get gigHistoryAll => 'அனைத்தும்';

  @override
  String get gigHistoryThisMonth => 'இந்த மாதம்';

  @override
  String get gigHistoryCompleted => 'முடிந்தது';

  @override
  String get gigHistoryEmpty => 'இன்னும் வேலைகள் இல்லை.';

  @override
  String get quoteHistoryAll => 'அனைத்தும்';

  @override
  String get quoteHistoryHired => 'நியமிக்கப்பட்டது';

  @override
  String get quoteHistoryPending => 'நிலுவையில்';

  @override
  String get quoteHistoryRejected => 'நிராகரிக்கப்பட்டது';

  @override
  String get notificationsTitle => 'அறிவிப்புகள்';

  @override
  String get notificationsPauseAllTitle => 'அனைத்தையும் நிறுத்து';

  @override
  String get notificationsPauseAllSubtitle =>
      'அனைத்து அறிவிப்புகளையும் தற்காலிகமாக நிறுத்தவும்';

  @override
  String get notificationsPushOnlyInfo =>
      'இந்த அமைப்புகள் புஷ் அறிவிப்புகளை மட்டுமே பாதிக்கும். ஆப் உள்ளேயான அலெர்ட்களும் அரட்டை பேனர்களும் தொடர்ந்து தோன்றும்.';

  @override
  String get notificationsSystemAlerts => 'கணினி எச்சரிக்கைகள்';

  @override
  String get notificationsSocialSection => 'சமூக';

  @override
  String get notificationsNewGigPostings => 'புதிய வேலை அறிவிப்புகள்';

  @override
  String get notificationsQuoteStatusUpdates => 'பிட் நிலை புதுப்பிப்புகள்';

  @override
  String get notificationsLikes => 'விருப்பங்கள்';

  @override
  String get notificationsFollows => 'பின்தொடர்வுகள்';

  @override
  String get notificationsMessagesSection => 'செய்திகள்';

  @override
  String get notificationsDirectMessages => 'நேரடி செய்திகள்';

  @override
  String get notificationsComments => 'கருத்துகள்';

  @override
  String get notificationsMentions => 'குறிப்புகள்';

  @override
  String get notificationsReplies => 'பதில்கள்';

  @override
  String get notificationsVideoSection => 'வீடியோ';

  @override
  String get notificationsVideoUpdates => 'வீடியோ புதுப்பிப்புகள்';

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
      'ஃபீட் டேபில் + பட்டனைத் தட்டவும், அல்லது வேலைகள் பகுதியைத் திறந்து \"வேலையை இடுகையிடு\" என்பதைத் தட்டவும். விவரங்களை நிரப்பி வெளியிடவும்.';

  @override
  String get helpSupportFaqQ2 => 'எந்த கட்டண முறைகள் ஆதரிக்கப்படுகின்றன?';

  @override
  String get helpSupportFaqA2 =>
      'நாங்கள் கார்டு, UPI மற்றும் டிஜிட்டல் வாலெட் வழி கட்டணத்தை ஏற்கிறோம். அமைப்புகளிலிருந்து கட்டண முறைகளைச் சேர்க்கவும் அல்லது மாற்றவும் முடியும்.';

  @override
  String get helpSupportFaqQ3 => 'என் கணக்கை எப்படி சரிபார்ப்பது?';

  @override
  String get helpSupportFaqA3 =>
      'சுயவிவரத்தை நிறைவு செய்து மொபைൽ எண்ணைச் சேர்க்கவும். அடையாளத்தை உறுதிப்படுத்த நாங்கள் OTP அல்லது இணைப்பை அனுப்பலாம்.';

  @override
  String get helpSupportFaqQ4 =>
      'நான் ஹையர் செய்த சேவையை ரத்து செய்ய முடியுமா?';

  @override
  String get helpSupportFaqA4 =>
      'ஆம். வேலை தொடங்கும் முன் சம்பந்தப்பட்ட வேலை அல்லது பிட் விவரப் பக்கத்தைத் திறந்து \"Cancel\" ஐப் பயன்படுத்தவும். பணத்திருப்பம் எங்கள் ரத்துசெய்தல் கொள்கைக்கேற்ப அமையும்.';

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
  String get customerReviews => 'வாடிக்கையாளர் மதிப்புரைகள்';

  @override
  String get gigDetailsAccept => 'ஏற்றுக்கொள்';

  @override
  String get gigQuoteUnavailable => 'ஏலம் (கிடைக்கவில்லை)';

  @override
  String get gigViewQuote => 'ஏலத்தைப் பார்க்கவும்';

  @override
  String get gigQuoteAction => 'ஏலம்';

  @override
  String get selectedDate => 'தேர்ந்தெடுக்கப்பட்ட தேதி';

  @override
  String get myQuotesTitle => 'எனது ஏலங்கள்';

  @override
  String get quotesFilterAll => 'அனைத்தும்';

  @override
  String get quotesFilterHired => 'பணியமர்த்தப்பட்டார்';

  @override
  String get quotesFilterPending => 'நிலுவையில் உள்ளது';

  @override
  String get quotesFilterRejected => 'நிராகரிக்கப்பட்டது';

  @override
  String get quotesNoQuotes => 'இன்னும் ஏலங்கள் இல்லை.';

  @override
  String get quotesCancelConfirmTitle => 'இந்த ஏலத்தை ரத்து செய்யவா?';

  @override
  String get quotesCancelConfirmMessage =>
      'நிச்சயமாக இந்த ஏலத்தை ரத்து செய்ய விரும்புகிறீர்களா? இந்தச் செயலை மாற்ற முடியாது.';

  @override
  String get quotesKeepQuote => 'ஏலத்தை வைத்திருங்கள்';

  @override
  String get quotesConfirmCancel => 'ரத்து செய்வதை உறுதிப்படுத்தவும்';

  @override
  String get quotesCancelSuccess => 'ஏலம் வெற்றிகரமாக ரத்து செய்யப்பட்டது';

  @override
  String get quotesCancelError => 'ஏலத்தை ரத்து செய்ய முடியவில்லை';

  @override
  String get quotesViewDetails => 'விவரங்களைக் காண்க';

  @override
  String get quotesCancelling => 'ரத்து செய்யப்படுகிறது...';

  @override
  String get quotesCancelQuote => 'ஏலத்தை ரத்து செய்';

  @override
  String get quotesStatusPending => 'நிலுவையில் உள்ளது';

  @override
  String get quotesStatusAccepted => 'ஏற்கப்பட்டது';

  @override
  String get quotesStatusRejected => 'நிராகரிக்கப்பட்டது';

  @override
  String get quotesStatusWithdrawn => 'திரும்பப் பெறப்பட்டது';

  @override
  String get quotesStatusHired => 'பணியமர்த்தப்பட்டார்';

  @override
  String get quotesStatusUnknown => 'தெரியவில்லை';

  @override
  String get quoteDetailsYourAmount => 'உங்கள் ஏலத் தொகை';

  @override
  String get quoteDetailsGigDescription => 'பணி விளக்கம்';

  @override
  String quoteDetailsSubmittedAt(String time) {
    return '$time முன்பு சமர்ப்பிக்கப்பட்டது';
  }

  @override
  String get quoteDetailsEmployer => 'வேலை வழங்குபவர்';

  @override
  String get quoteDetailsRejectedMessage =>
      'இந்த ஏலம் தேர்ந்தெடுக்கப்படவில்லை. மற்ற வேலைகளை ஆராய்ந்து தொடர்ந்து விண்ணப்பிக்கவும்.';

  @override
  String get quoteDetailsChatWithClient => 'வாடிக்கையாளருடன் அரட்டை அடிக்கவும்';

  @override
  String get gigDetailTitle => 'வேலை';

  @override
  String get quotesSectionTitle => 'ஏலங்கள்';

  @override
  String get couldNotLoadQuotes => 'ஏலங்களை ஏற்ற முடியவில்லை';

  @override
  String get quoteAcceptedMessage => 'ஏலம் ஏற்றுக்கொள்ளப்பட்டது';

  @override
  String get quoteRejectedMessage => 'ஏலம் நிராகரிக்கப்பட்டது';

  @override
  String get failedToAcceptQuote => 'ஏலத்தை ஏற்பதில் தோல்வி';

  @override
  String get failedToRejectQuote => 'ஏலத்தை நிராகரிப்பதில் தோல்வி';

  @override
  String get hiredSuccessMessage =>
      'பணியமர்த்தப்பட்டார்! நீங்கள் உரையாடலில் அரட்டை அடிக்கலாம்.';

  @override
  String get failedToHire => 'பணியமர்த்துவதில் தோல்வி';

  @override
  String get quoterLabel => 'ஏலதாரர்';

  @override
  String get chatAction => 'அரட்டை';

  @override
  String get gigNotFound => 'வேலை காணப்படவில்லை';

  @override
  String gigQuoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பிட்கள்',
      one: '1 பிட்',
    );
    return '$_temp0';
  }

  @override
  String get gigPostedByYou =>
      'இந்த வேலையை நீங்கள் பதிவிட்டுள்ளீர்கள். வேலை விவரங்களிலிருந்து பிட்களைக் காணவும்.';

  @override
  String get gigQuotedingClosed => 'இந்த வேலைக்கான பிடிங் முடிவடைந்தது.';

  @override
  String quotesLeftToday(int count) {
    return 'இன்று மீதமுள்ள பிட்கள்: $count';
  }

  @override
  String get noQuotesLeftToday =>
      'இன்று உங்களுக்கு பிட்கள் எதுவும் மீதமில்லை. நாளை மீண்டும் முயற்சிக்கவும்.';

  @override
  String get quoteAmountLabel => 'தொகை (INR)';

  @override
  String get quotePitchLabel => 'பிட்ச் (விருப்பமானது)';

  @override
  String get submitQuoteAction => 'பிட் சமர்ப்பி';

  @override
  String get enterValidAmount => 'சரியான தொகையை உள்ளிடவும்';

  @override
  String get pitchTooLong => 'பிட்ச் மிகவும் நீளமாக உள்ளது';

  @override
  String get quoteQueuedOffline =>
      'ஆன்லைனில் வரும்போது பிட் சமர்ப்பிக்கப்படும்';

  @override
  String get quotePlacedSuccess => 'பிட் வெற்றிகரமாக சமர்ப்பிக்கப்பட்டது';

  @override
  String get quoteSourceUnavailable =>
      'ஆதார வீடியோ கிடைக்கவில்லை. இந்த வேலைக்கு இனி பிட்களை ஏற்க முடியாது.';

  @override
  String get quotePlaceError => 'பிட் சமர்ப்பிப்பதில் தோல்வி';

  @override
  String get quotesQuotaUnavailable => 'கோட்டா கிடைக்கவில்லை';

  @override
  String get quotesTimeJustNow => 'இப்பொழுது';

  @override
  String quotesTimeMinsAgo(int minutes) {
    return '$minutes நிமிடங்களுக்கு முன்';
  }

  @override
  String quotesTimeHrsAgo(int hours) {
    return '$hours மணிநேரங்களுக்கு முன்';
  }

  @override
  String quotesTimeDaysAgo(int days) {
    return '$days நாட்களுக்கு முன்';
  }

  @override
  String quotesLeft(int left, int total) {
    return '$left/$total மீதமுள்ளது';
  }

  @override
  String get gigLabel => 'பணி';

  @override
  String quoteCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ஏலங்கள்',
      one: '1 ஏலம்',
    );
    return '$_temp0';
  }

  @override
  String get remoteLabel => 'ரிமோட்';

  @override
  String distanceAwayLabel(int km) {
    return '$km கிமீ தூரத்தில்';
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
  String get reportVideoReasonFake => 'போலியானது அல்லது தவறாக வழிநடத்துவது';

  @override
  String get reportVideoReasonScam => 'மோசடி அல்லது ஊழல்';

  @override
  String get reportVideoReasonInappropriate =>
      'பொருத்தமற்ற அல்லது ஆட்சேபனைக்குரிய உள்ளடக்கம்';

  @override
  String get reportVideoReasonDangerous =>
      'ஆபத்தான அல்லது சட்டவிரோதமான செயல்பாடு';

  @override
  String get reportVideoReasonHarassment => 'துன்புறுத்தல் அல்லது தவறான மொழி';

  @override
  String get reportVideoReasonNudity => 'நிர்வாணம் அல்லது பாலியல் செயல்பாடு';

  @override
  String get reportVideoReasonPrivacy => 'தனியுரிமை மீறல்';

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
  String get whatsappLabel => 'WhatsApp';

  @override
  String get smsLabel => 'SMS';

  @override
  String get facebookLabel => 'Facebook';

  @override
  String get threadsLabel => 'Threads';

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
  String get alertsFilterQuotes => 'கோட்';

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
  String get alertTitleQuoteAlert => 'கோட் அலர்ட்';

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
  String get alertQuoteBestMatch => 'சிறந்த பொருத்தம்';

  @override
  String get alertQuoteHighlyRated => 'உயர் மதிப்பீடு';

  @override
  String alertQuoteSubtitle(String actor) {
    return '$actor ஒரு கோட் அனுப்பியுள்ளார்.';
  }

  @override
  String get alertQuoteSubtitleFallback => 'யாரோ ஒரு கோட் அனுப்பியுள்ளார்.';

  @override
  String get alertQuoteOutcomeAccepted => 'உங்கள் கோட் ஏற்கப்பட்டது.';

  @override
  String get alertQuoteOutcomeRejected => 'உங்கள் கோட் தேர்வு செய்யப்படவில்லை.';

  @override
  String get alertQuoteQuotaRefunded => 'உங்கள் கோட்டா திருப்பி வழங்கப்பட்டது.';

  @override
  String get alertSectionToday => 'இன்று';

  @override
  String get alertSectionYesterday => 'நேற்று';

  @override
  String get alertSectionLast7Days => 'கடந்த 7 நாட்கள்';

  @override
  String get alertSectionOlder => 'பழையவை';

  @override
  String get alertActorAnd => 'மற்றும்';

  @override
  String alertActorOthers(int count) {
    return '$count பேர்';
  }

  @override
  String get alertTailLikedYourVideo => 'உங்கள் வீடியோவை விரும்பினார்';

  @override
  String get alertTailStartedFollowingYou => 'உங்களைப் பின்தொடரத் தொடங்கினார்';

  @override
  String get alertTailCommented => 'கருத்திட்டார்:';

  @override
  String get alertTailCommentedOnYourVideo => 'உங்கள் வீடியோவில் கருத்திட்டார்';

  @override
  String get alertTailMentionedYou => 'உங்களை குறிப்பிட்டார்:';

  @override
  String get alertTailMentionedYouInComments =>
      'கருத்துகளில் உங்களை குறிப்பிட்டார்';

  @override
  String get alertTailRepliedToYourComment =>
      'உங்கள் கருத்துக்கு பதிலளித்தார்.';

  @override
  String get alertTailRepliedToYourCommentGrouped =>
      'உங்கள் கருத்துக்கு பதிலளித்தார்';

  @override
  String get alertTailSentAQuote => 'ஒரு கோட் அனுப்பியுள்ளார்.';

  @override
  String get alertTailSharedYourVideo => 'உங்கள் வீடியோவைப் பகிர்ந்தார்';

  @override
  String get alertQuoteAccepted => 'ஏற்கப்பட்டது';

  @override
  String get alertQuoteDenied => 'மறுக்கப்பட்டது';

  @override
  String get alertQuoteCompleted => 'முடிந்தது';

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

  @override
  String get viewQuoteTitle => 'கோட்டை பார்க்க';

  @override
  String get viewQuoteQuotedPrice => 'கோட் செய்யப்பட்ட விலை';

  @override
  String get viewQuoteWithdrawn => 'திரும்பப் பெறப்பட்டது';

  @override
  String get chatUnknownUser => 'அறியப்படாதவர்';

  @override
  String get chatPeerUnknown => 'அரட்டை';

  @override
  String get chatPeerLoadFailed => 'சுயவிவரத்தை ஏற்ற முடியவில்லை';

  @override
  String get chatPeerOnline => 'ஆன்லைன்';

  @override
  String chatPeerLastSeen(String time) {
    return 'கடைசியாக பார்த்தது $time';
  }

  @override
  String get searchGigsPeopleOrServices =>
      'வேலைகள், நபர்கள் அல்லது சேவைகளைத் தேடுங்கள்...';

  @override
  String get searchHintShort => 'தேடுக';

  @override
  String get recentSearchesTitle => 'அண்மையவை';

  @override
  String get suggestionsTitle => 'பரிந்துரைகள்';

  @override
  String get continueTypingPrompt =>
      'பரிந்துரைகளை பார்க்க தொடர்ந்து தட்டச்சு செய்யுங்கள்.';

  @override
  String get searchOverlayEmptyMessage =>
      'பணிகள், மக்கள் அல்லது தலைப்புகளைத் தேடுங்கள்.';

  @override
  String get seeAllLabel => 'அனைத்தையும் காண்க';

  @override
  String get searchActionLabel => 'தேடுக';

  @override
  String get retryLabel => 'மீண்டும் முயற்சிக்கவும்';

  @override
  String get noResultsFoundLabel => 'முடிவுகள் எதுவும் கிடைக்கவில்லை';

  @override
  String get videosTabLabel => 'வீடியோக்கள்';

  @override
  String get peopleTabLabel => 'மக்கள்';

  @override
  String get topicsTabLabel => 'தலைப்புகள்';

  @override
  String get urgentJobsTitle => 'அவசர பணிகள்';

  @override
  String get nearbyJobsTitle => 'அருகிலுள்ள பணிகள்';

  @override
  String get remoteHybridJobsTitle => 'ரிமோட் மற்றும் ஹைபிரிட்';

  @override
  String get discoverEmptyStateMessage =>
      'இங்கு காட்டுவதற்கு இன்னும் எதுவும் கிடைக்கவில்லை.';

  @override
  String get discoverPeopleEmptyMessage => 'இன்னும் மக்கள் பரிந்துரைகள் இல்லை.';

  @override
  String get discoverTopicsEmptyMessage =>
      'இன்னும் தலைப்பு பரிந்துரைகள் இல்லை.';

  @override
  String get locationPermissionNeededTitle =>
      'அருகிலுள்ள பணிகளுக்கு இருப்பிடத்தை இயக்கவும்';

  @override
  String get locationPermissionNeededMessage =>
      'அருகிலுள்ள நேரடி கிக்கள் மற்றும் சிறந்த உள்ளூர் பரிந்துரைகளை பெற இருப்பிட அணுகலை இயக்கவும்.';

  @override
  String get locationServiceOffTitle => 'இருப்பிட சேவைகளை இயக்கவும்';

  @override
  String get locationServiceOffMessage =>
      'இருப்பிட சேவைகள் தற்போது முடக்கப்பட்டுள்ளன, அதனால் அருகிலுள்ள வேலை பிரிவுகள் குறைக்கப்படலாம்.';

  @override
  String kmAwayLabel(int count) {
    return '$count கிமீ தூரத்தில்';
  }

  @override
  String postsCountLabel(String count) {
    return '$count பதிவுகள்';
  }

  @override
  String viewsCountLabel(String count) {
    return '$count பார்வைகள்';
  }

  @override
  String likesCountLabel(String count) {
    return '$count லைக்குகள்';
  }

  @override
  String get tryAgain => 'மீண்டும் முயற்சிக்கவும்';

  @override
  String get useCamera => 'கேமராவைப் பயன்படுத்து';

  @override
  String get useGallery => 'கேலரியைப் பயன்படுத்து';

  @override
  String get photosTab => 'புகைப்படங்கள்';

  @override
  String get albumsTab => 'ஆல்பங்கள்';

  @override
  String get permissionNotificationPrimerMessage =>
      'ViHi uses notifications to keep you updated about messages, quotes, and activity that matters to you.';

  @override
  String get permissionNotificationPrimerFooter =>
      'தனியுரிமை முதலில்: இதை நீங்கள் எப்போது வேண்டுமானாலும் அமைப்புகளில் மாற்றலாம்.';

  @override
  String get permissionMicrophonePrimerMessage =>
      'ViHi uses your microphone when you record voiceovers or videos with sound.';

  @override
  String get permissionMicrophonePrimerFooter =>
      'தனியுரிமை முதலில்: நீங்கள் பதிவு செய்யத் தேர்வு செய்தால் மட்டுமே ஒலி பதிவு செய்யப்படும்.';

  @override
  String get permissionPhotosPrimerMessage =>
      'ViHi uses your photo library so you can browse photos and videos when you choose to share or update content.';

  @override
  String get permissionCameraPrimerMessage =>
      'ViHi uses your camera so you can capture photos and videos when you choose to create content.';

  @override
  String get permissionLocationTitle => 'இருப்பிட அணுகல்';

  @override
  String get permissionLocationPrimerMessage =>
      'ViHi uses your location to tag posts, improve nearby matches, and support location-based features when you use them.';

  @override
  String get permissionMicrophoneBlockedTitle =>
      'மைக்ரோஃபோன் முடக்கப்பட்டுள்ளது';

  @override
  String get permissionMicrophoneBlockedMessage =>
      'மைக்ரோஃபோன் அணுகல் முடக்கப்பட்டுள்ளது. ஒலியை பதிவு செய்ய அமைப்புகளில் இதை இயக்கவும்.';

  @override
  String get permissionMicrophoneRequired =>
      'ஒலியை பதிவு செய்ய மைக்ரோஃபோன் அணுகல் அவசியம்.';

  @override
  String get mediaPickerPermissionMessage =>
      'ViHi uses your photo library so you can browse photos and videos.';

  @override
  String get mediaPickerPermissionBlockedMessage =>
      'புகைப்பட அணுகல் முடக்கப்பட்டுள்ளது. நூலகத்தைத் தொடர அமைப்புகளைத் திறக்கவும்.';

  @override
  String get mediaPickerNoAlbumsFound => 'ஆல்பங்கள் எதுவும் கிடைக்கவில்லை.';

  @override
  String get cameraScreenPermissionMessage =>
      'ViHi uses your camera so you can capture photos and videos in ViHi.';

  @override
  String mediaPickerSelectedCount(int count) {
    return '$count தேர்ந்தெடுக்கப்பட்டது';
  }

  @override
  String get mediaPickerHdLabel => 'HD';

  @override
  String get cameraModeVideo => 'வீடியோ';

  @override
  String get cameraModePhoto => 'புகைப்படம்';

  @override
  String get createPostLocationPermissionRequiredMessage =>
      'பதிவுகளை உருவாக்கவும் AI பகுப்பாய்வை இயக்கவும் இருப்பிட அணுகல் அவசியம்.';

  @override
  String get createPostInProgressMessage =>
      'தற்போதைய பதிவு முடியும் வரை தயவுசெய்து காத்திருக்கவும்.';

  @override
  String get createPostDialogTitle => 'நீங்கள் எதை\nபதிவிட விரும்புகிறீர்கள்?';

  @override
  String get createPostNormalOptionTitle => 'சாதாரண பதிவு';

  @override
  String get createPostNormalOptionSubtitle => 'ஒரு சாதாரண வீடியோவை பகிரவும்';

  @override
  String get createPostGigOptionTitle => 'கிக் பதிவு';

  @override
  String get createPostGigOptionSubtitle => 'கிக் வீடியோவை பகிரவும்';

  @override
  String get alertGenericLikedYourVideo => 'உங்கள் வீடியோ விரும்பப்பட்டது';

  @override
  String get alertGenericStartedFollowingYou =>
      'உங்களுக்கு புதிய பின்தொடர்பவர் உள்ளார்';

  @override
  String get alertGenericCommented => 'புதிய கருத்து:';

  @override
  String get alertGenericCommentedOnYourVideo =>
      'உங்கள் வீடியோவில் புதிய கருத்து வந்துள்ளது';

  @override
  String get alertGenericMentionedYou => 'உங்களை குறிப்பிட்டுள்ளனர்:';

  @override
  String get alertGenericMentionedYouInComments =>
      'கருத்துகளில் உங்களை குறிப்பிட்டுள்ளனர்';

  @override
  String get alertGenericRepliedToYourComment =>
      'உங்கள் கருத்துக்கு புதிய பதில் வந்துள்ளது.';

  @override
  String get alertGenericRepliedToYourCommentGrouped =>
      'உங்கள் கருத்துக்கு புதிய பதில் வந்துள்ளது';

  @override
  String get alertGenericSentAQuote => 'யாரோ ஒரு கோட் அனுப்பியுள்ளார்.';

  @override
  String get alertGenericSharedYourVideo => 'உங்கள் வீடியோ பகிரப்பட்டது';

  @override
  String chatBlockTitle(String username) {
    return '$username ஐ தடுக்கவா?';
  }

  @override
  String get chatBlockDescription =>
      'அவர்கள் இனி உங்களுக்கு செய்தி அனுப்பவும், அழைக்கவும், அல்லது அரட்டையில் உங்கள் சுயவிவரத்தை கண்டுபிடிக்கவும் முடியாது.';

  @override
  String get chatAlsoReportLabel => 'இதையும் புகாரளிக்கவும்';

  @override
  String get chatAlsoReportMessage =>
      'எங்கள் குழு இந்த கணக்கை மதிப்பாய்வு செய்ய ஒரு புகாரை அனுப்புங்கள்.';

  @override
  String chatAlsoBlockLabel(String username) {
    return '$username ஐயும் தடுக்கவும்';
  }

  @override
  String get chatAlsoBlockMessage =>
      'அவர்கள் இனி ViHi-ல் உங்களை தொடர்புகொள்ள முடியாது.';

  @override
  String get chatReportAndBlock => 'புகாரளித்து தடுக்கவும்';

  @override
  String get chatBlockRestrictedByWorkflow =>
      'உங்களுக்குள் செயலில் இருக்கும் ஹயர் செய்யப்பட்ட கிக் இருக்கும் போது இந்த பயனரை தடுக்க முடியாது.';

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
      'This person has completed government ID verification.';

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

/// The translations for Tamil, as used in India (`ta_IN`).
class AppLocalizationsTaIn extends AppLocalizationsTa {
  AppLocalizationsTaIn() : super('ta_IN');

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
      'ViHi uses your birthday to confirm you meet the 18+ requirement and personalize your experience.';

  @override
  String get minimumAgeRequirement => 'You must be at least 18 to use ViHi.';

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
  String get gigRadius => 'கிக் வரம்பு';

  @override
  String get showOnlyNearbyGigs => 'அருகிலுள்ள கிக்களை மட்டும் காட்டு';

  @override
  String get gigRadiusPreferenceSubtitle =>
      'வேகமான பயணத்திற்காக உங்கள் வேலை தேடலை அருகிலுள்ள பகுதிக்குள் மட்டுப்படுத்துகிறது.';

  @override
  String gigRadiusValue(int value) {
    return '$value கிமீ';
  }

  @override
  String get turnOnCaptions => 'வசனங்களை இயக்கவும்';

  @override
  String get showCaptionsWhileWatchingVideos =>
      'வீடியோக்கள் பார்க்கும் போது வசனங்களைக் காண்பி';

  @override
  String get captionSize => 'வசன அளவு';

  @override
  String get captionSizeSmall => 'சிறியது';

  @override
  String get captionSizeDefault => 'இயல்புநிலை';

  @override
  String get captionSizeMedium => 'நடுத்தரம்';

  @override
  String get captionSizeLarge => 'பெரியது';

  @override
  String get captionSizeExtraLarge => 'மிகப் பெரியது';

  @override
  String get captionPreview => 'வசன முன்னோட்டம்';

  @override
  String get captionsPreparingTitle => 'வசனங்கள் தயாராகின்றன';

  @override
  String get captionsPreparingMessage =>
      'வசனங்கள் தயார் ஆனவுடன் விருப்பங்கள் இங்கே தோன்றும்.';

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
  String get feedGigs => 'பணிகள்';

  @override
  String get quote => 'ஏலம்';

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
  String get gigHistory => 'பணி வரலாறு';

  @override
  String get quoteHistory => 'ஏல வரலாறு';

  @override
  String get profilePosts => 'பதிவுகள்';

  @override
  String get profileFollowers => 'பின்தொடர்பவர்கள்';

  @override
  String get profileRatings => 'மதிப்பீடுகள்';

  @override
  String get profileGigs => 'பணிகள்';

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
      'ViHi uses your camera so you can take a profile photo when you choose. This helps others recognize you.';

  @override
  String get photoLibraryAccessMessage =>
      'ViHi uses your photo library so you can choose a profile photo when you choose. This helps others recognize you.';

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
  String get deny => 'மறுக்கவும்';

  @override
  String get ok => 'சரி';

  @override
  String get inbox => 'இன்பாக்ஸ்';

  @override
  String get searchInbox => 'இன்பாக்ஸைத் தேடு...';

  @override
  String get inboxFilterAll => 'அனைத்தும்';

  @override
  String get inboxFilterUnread => 'படிக்காதவை';

  @override
  String get inboxFilterGigs => 'கிக்ஸ்';

  @override
  String get inboxWorkflowQuoteAccepted => 'கோட் ஏற்கப்பட்டது';

  @override
  String get inboxWorkflowHired => 'ஹையர் செய்யப்பட்டது';

  @override
  String get inboxWorkflowStartRequested => 'தொடங்க கோரப்பட்டது';

  @override
  String get inboxWorkflowInProgress => 'நடைபெறுகிறது';

  @override
  String get inboxWorkflowCompletionRequested => 'நிறைவு கோரப்பட்டது';

  @override
  String get inboxWorkflowReviewPending => 'ரிவ்யூ நிலுவையில் உள்ளது';

  @override
  String get inboxWorkflowCancellationPending => 'ரத்து நிலுவையில் உள்ளது';

  @override
  String get inboxWorkflowGigUpdate => 'கிக் அப்டேட்';

  @override
  String inboxWorkflowActiveGigs(int count) {
    return '$count செயலிலுள்ள கிக்ஸ்';
  }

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
  String get reject => 'நிராகரிக்கவும்';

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
  String get createGigPost => 'பணிப் பதிவை உருவாக்கு';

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
  String get reportWhyPostTitle => 'இந்தப் பதிவை ஏன் புகாரளிக்கிறீர்கள்?';

  @override
  String get reportWhyPostSubtitle =>
      'உங்கள் புகார் அநாமதேயமானது மற்றும் ViHi பாதுகாப்பாக இருக்க உதவுகிறது.';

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
      'ViHi பாதுகாப்பாக வைத்திருக்க உதவியதற்கு நன்றி. எங்கள் குழு இந்த புகாரை மதிப்பாய்வு செய்து தேவைப்பட்டால் பொருத்தமான நடவடிக்கை எடுக்கும்.';

  @override
  String get reportThanksButton => 'முகப்பு';

  @override
  String get reportAndBlock => 'புகாரளி மற்றும் முடக்கு';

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
  String get chatSafetyActionError => 'இந்த செயலை இப்போது முடிக்க முடியவில்லை.';

  @override
  String get chatSafetyStatusError =>
      'இந்த உரையாடலின் தடை நிலையை சரிபார்க்க முடியவில்லை.';

  @override
  String get chatDeleteChat => 'அரட்டையை நீக்கு';

  @override
  String get chatDeleteChatTitle => 'இந்த அரட்டையை நீக்கவா?';

  @override
  String get chatDeleteChatMessage =>
      'இந்த உரையாடல் உங்கள் இன்பாக்ஸில் இருந்து நீக்கப்படும்.';

  @override
  String get chatDeleteChatSuccess => 'அரட்டை நீக்கப்பட்டது';

  @override
  String chatUnblockTitle(String username) {
    return '$username ஐ தடை நீக்கவா?';
  }

  @override
  String get chatUnblockMessage =>
      'அவர்கள் மீண்டும் உங்களுக்கு செய்தி அனுப்ப முடியும்.';

  @override
  String get chatBlockedByPeerTitle =>
      'இந்த கணக்குக்கு நீங்கள் செய்தி அனுப்ப முடியாது';

  @override
  String get chatBlockedByPeerMessage =>
      'இந்த கணக்கு இந்த உரையாடலைக் கட்டுப்படுத்தியுள்ளது.';

  @override
  String get chatBlockedByYouMessage =>
      'நீங்கள் இந்த கணக்கை தடை செய்துள்ளீர்கள். மீண்டும் செய்தி அனுப்ப தடை நீக்கவும்.';

  @override
  String get chatBlockedSendMessageError =>
      'இந்த உரையாடலில் இனி நீங்கள் செய்தி அனுப்ப முடியாது.';

  @override
  String chatBlockSuccess(String username) {
    return '$username தடுக்கப்பட்டார்';
  }

  @override
  String chatUnblockSuccess(String username) {
    return '$username தடை நீக்கப்பட்டார்';
  }

  @override
  String get block => 'தடு';

  @override
  String get shareProfile => 'சுயவிவரத்தைப் பகிர்';

  @override
  String get profileTabVideos => 'வீடியோக்கள்';

  @override
  String get profileTabGigsPosted => 'வெளியிடப்பட்ட வேலைகள்';

  @override
  String get profileTabGigsDone => 'நிறைவு செய்த வேலைகள்';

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
  String get appUpdate => 'ஆப் புதுப்பிப்பு';

  @override
  String get appStore => 'ஆப் ஸ்டோர்';

  @override
  String get playStore => 'பிளே ஸ்டோர்';

  @override
  String get shorebird => 'ஷோர்பேர்ட்';

  @override
  String get appUpdateInstalledVersion => 'தற்போதைய பதிப்பு';

  @override
  String get appUpdateCheckAgain => 'மீண்டும் சரிபார்க்கவும்';

  @override
  String appUpdateCheckAgainCountdown(int seconds) {
    return '$seconds விநாடிகளில் மீண்டும் சரிபார்க்கவும்';
  }

  @override
  String get appUpdateStatusNotChecked => 'இன்னும் சரிபார்க்கப்படவில்லை';

  @override
  String get appUpdateStatusUnsupported => 'கிடைக்கவில்லை';

  @override
  String get appUpdateStatusChecking =>
      'புதுப்பிப்புகள் சரிபார்க்கப்படுகின்றன...';

  @override
  String get appUpdateStatusUpToDate => 'சமீபத்திய பதிப்பில் உள்ளது';

  @override
  String get appUpdateStatusAvailable => 'புதுப்பிப்பு கிடைக்கிறது';

  @override
  String get appUpdateStatusInProgress => 'புதுப்பிப்பு நடைபெற்று வருகிறது';

  @override
  String get appUpdateStatusDownloaded => 'முடிக்க தயாராக உள்ளது';

  @override
  String get appUpdateStatusOpenStore => 'பிளே ஸ்டோரில் திறக்கவும்';

  @override
  String get appUpdateStatusError => 'இப்போது சரிபார்க்க முடியவில்லை';

  @override
  String get appUpdateDownloadUpdate => 'இப்போதே புதுப்பிக்கவும்';

  @override
  String get appUpdateRestartToInstall => 'முடிக்க மீண்டும் தொடங்கவும்';

  @override
  String get appUpdateOpenPlayStore => 'பிளே ஸ்டோர் திறக்கவும்';

  @override
  String get appUpdateDownloadPatch => 'இப்போதே புதுப்பிக்கவும்';

  @override
  String get appUpdateInstallNow => 'இப்போது நிறுவு';

  @override
  String get appUpdateRequiredFromPlayStore => 'Play Store-இலிருந்து தேவை';

  @override
  String get appUpdatePatchForCurrentVersion => 'தற்போதைய பதிப்பிற்கான பேட்ச்';

  @override
  String get appUpdateShorebirdOutdated => 'பேச் கிடைக்கிறது';

  @override
  String get appUpdateShorebirdRestartRequired => 'மீண்டும் தொடங்க வேண்டும்';

  @override
  String get appUpdateShorebirdUnavailable => 'இந்த பில்டில் கிடைக்கவில்லை';

  @override
  String get appUpdateShorebirdBlockedByPlayStore =>
      'பிளே ஸ்டோர் புதுப்பிப்புக்கு முன்னுரிமை';

  @override
  String get appUpdateIosTitle => 'புதுப்பிப்புகள் ஆப் ஸ்டோர் மூலம் கிடைக்கும்';

  @override
  String get appUpdateIosPlaceholder =>
      'iPhone-ல் புதிய பதிப்புகளை நிறுவ ஆப் ஸ்டோரைக் பயன்படுத்தவும். ஏற்கனவே பதிவிறக்கம் செய்யப்பட்ட புதுப்பிப்பை முடிக்க மீண்டும் தொடங்க வேண்டுமெனில், அதை இங்கிருந்து செய்யலாம்.';

  @override
  String get appUpdateCheckingMessage =>
      'உங்கள் ஆப்பிற்கு புதிய பதிப்பு கிடைக்கிறதா என்பதை நாங்கள் சரிபார்க்கிறோம்.';

  @override
  String get appUpdateUpToDateMessage =>
      'உங்களிடம் ஏற்கனவே ஆப்பின் சமீபத்திய கிடைக்கக்கூடிய பதிப்பு உள்ளது.';

  @override
  String get appUpdateAvailableMessageSimple =>
      'ஆப்பின் புதிய பதிப்பு தயாராக உள்ளது. அனைத்தும் புதுப்பித்த நிலையில் இருக்க இப்போதே புதுப்பிக்கவும்.';

  @override
  String get appUpdateStoreRequiredCardMessage =>
      'Play Store-இல் புதிய கட்டாய பதிப்பு கிடைக்கிறது. பேட்ச்களைவிட ஸ்டோர் வெளியீடுகள் எப்போதும் முன்னிலையில் இருக்க இதை இப்போது நிறுவவும்.';

  @override
  String get appUpdateStoreInProgressCardMessage =>
      'தேவையான Play Store அப்டேட் ஏற்கனவே நடைபெறுகிறது. அது முடியும் வரை ஆப்பை திறந்தே வைத்திருங்கள்.';

  @override
  String get appUpdateStoreInstallReadyCardMessage =>
      'தேவையான Play Store அப்டேட் நிறுவலை முடிக்க தயாராக உள்ளது.';

  @override
  String get appUpdateInProgressMessage =>
      'உங்கள் புதுப்பிப்பு தயாராகிக் கொண்டிருக்கிறது. அது முடியும் வரை ஆப்பை திறந்தே வைத்திருங்கள்.';

  @override
  String get appUpdateReadyMessage =>
      'புதுப்பிப்பு பதிவிறக்கம் செய்யப்பட்டுள்ளது. நிறுவலை முடிக்க ஆப்பை மீண்டும் தொடங்கவும்.';

  @override
  String get appUpdatePatchAvailableMessage =>
      'இந்த சாதனத்தில் ஏற்கனவே நிறுவப்பட்டுள்ள பதிப்பிற்கு ஒரு பேட்ச் கிடைக்கிறது.';

  @override
  String get appUpdatePatchReadyAutoRestartMessage =>
      'பேட்ச் தயாராக உள்ளது. இப்போது ரீஸ்டார்ட் செய்தால் ஆப் தானாக மீண்டும் திறக்கும்.';

  @override
  String get appUpdateCloseAppToApply => 'பயன்படுத்த ஆப்பை மூடு';

  @override
  String get appUpdateReopenManuallyMessage =>
      'அப்டேட் பதிவிறக்கம் செய்யப்பட்டது. அதை பயன்படுத்த ஆப்பை மூடி மீண்டும் திறக்கவும்.';

  @override
  String get appUpdateOpenStoreMessage =>
      'பிளே ஸ்டோரிலிருந்து ஆப்பின் சமீபத்திய பதிப்பைப் பெறுங்கள்.';

  @override
  String get appUpdateStoreRequiredTitle => 'Play Store-இலிருந்து தேவை';

  @override
  String get appUpdateStoreRequiredMessage =>
      'இந்த ஆப்பிற்கு சரியான அப்டேட்கள் தொடர்ந்து கிடைக்க புதிய ஸ்டோர் பதிப்பு அவசியம். தொடர Google Play-இலிருந்து அப்டேட் செய்யவும்.';

  @override
  String get appUpdateStoreInstallRequiredTitle =>
      'தேவையான Play Store அப்டேட்டை முடிக்கவும்';

  @override
  String get appUpdateStoreInstallRequiredMessage =>
      'தேவையான Play Store அப்டேட் நிறுவ தயாராக உள்ளது. இந்த சாதனம் சமீபத்திய ஆதரிக்கப்பட்ட பதிப்பில் இருக்க இப்போது நிறுவலை முடிக்கவும்.';

  @override
  String get appUpdateUnsupportedBuildTitle =>
      'இந்த பில்டில் புதுப்பிப்புகள் கிடைக்கவில்லை';

  @override
  String get appUpdateUnsupportedBuildMessage =>
      'இங்கே புதுப்பிப்புகளைப் பெற இந்த சாதனத்தில் ஆப்பின் பிளே ஸ்டோர் பதிப்பை நிறுவவும்.';

  @override
  String get appUpdateErrorMessage =>
      'இப்போது புதுப்பிப்பு சரிபார்ப்பை முடிக்க முடியவில்லை. சிறிது நேரம் கழித்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String appUpdateCurrentPatch(int number) {
    return 'தற்போதைய பேச்: $number';
  }

  @override
  String appUpdateNextPatch(int number) {
    return 'பதிவிறக்கம் செய்யப்பட்ட பேச்: $number';
  }

  @override
  String appUpdateAvailableVersionCode(int code) {
    return 'கிடைக்கக்கூடிய பதிப்பு குறியீடு: $code';
  }

  @override
  String appUpdateStalenessDays(int days) {
    return '$days நாளாக கிடைக்கிறது';
  }

  @override
  String get shareWith => 'பகிர்';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get whatsappStatus => 'WhatsApp நிலை';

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
  String get gigRibbonView => 'காண்க';

  @override
  String get gigDetailsUrgent => 'அவசரம்';

  @override
  String get gigDetailsGigCompleted => 'வேலை முடிந்தது';

  @override
  String get gigDetailsGigInProgress => 'வேலை நடக்கிறது';

  @override
  String get gigDetailsEngineerArriving => 'பொறியாளர் வருகிறார்';

  @override
  String get gigDetailsGigStartPending => 'வேலை தொடங்குவதற்கு காத்திருக்கிறது';

  @override
  String get gigDetailsCancelGig => 'வேலையை ரத்து செய்';

  @override
  String get gigDetailsReject => 'நிராகரி';

  @override
  String get gigDetailsStart => 'தொடங்கு';

  @override
  String get gigDetailsHire => 'நியமி';

  @override
  String get gigDetailsMarkAsDone => 'முடிந்ததாகக் குறி';

  @override
  String get gigHistoryAll => 'அனைத்தும்';

  @override
  String get gigHistoryThisMonth => 'இந்த மாதம்';

  @override
  String get gigHistoryCompleted => 'முடிந்தது';

  @override
  String get gigHistoryEmpty => 'இன்னும் வேலைகள் இல்லை.';

  @override
  String get quoteHistoryAll => 'அனைத்தும்';

  @override
  String get quoteHistoryHired => 'நியமிக்கப்பட்டது';

  @override
  String get quoteHistoryPending => 'நிலுவையில்';

  @override
  String get quoteHistoryRejected => 'நிராகரிக்கப்பட்டது';

  @override
  String get notificationsTitle => 'அறிவிப்புகள்';

  @override
  String get notificationsPauseAllTitle => 'அனைத்தையும் நிறுத்து';

  @override
  String get notificationsPauseAllSubtitle =>
      'அனைத்து அறிவிப்புகளையும் தற்காலிகமாக நிறுத்தவும்';

  @override
  String get notificationsPushOnlyInfo =>
      'இந்த அமைப்புகள் புஷ் அறிவிப்புகளை மட்டுமே பாதிக்கும். ஆப் உள்ளேயான அலெர்ட்களும் அரட்டை பேனர்களும் தொடர்ந்து தோன்றும்.';

  @override
  String get notificationsSystemAlerts => 'கணினி எச்சரிக்கைகள்';

  @override
  String get notificationsSocialSection => 'சமூக';

  @override
  String get notificationsNewGigPostings => 'புதிய வேலை அறிவிப்புகள்';

  @override
  String get notificationsQuoteStatusUpdates => 'பிட் நிலை புதுப்பிப்புகள்';

  @override
  String get notificationsLikes => 'விருப்பங்கள்';

  @override
  String get notificationsFollows => 'பின்தொடர்வுகள்';

  @override
  String get notificationsMessagesSection => 'செய்திகள்';

  @override
  String get notificationsDirectMessages => 'நேரடி செய்திகள்';

  @override
  String get notificationsComments => 'கருத்துகள்';

  @override
  String get notificationsMentions => 'குறிப்புகள்';

  @override
  String get notificationsReplies => 'பதில்கள்';

  @override
  String get notificationsVideoSection => 'வீடியோ';

  @override
  String get notificationsVideoUpdates => 'வீடியோ புதுப்பிப்புகள்';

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
      'ஃபீட் டேபில் + பட்டனைத் தட்டவும், அல்லது வேலைகள் பகுதியைத் திறந்து \"வேலையை இடுகையிடு\" என்பதைத் தட்டவும். விவரங்களை நிரப்பி வெளியிடவும்.';

  @override
  String get helpSupportFaqQ2 => 'எந்த கட்டண முறைகள் ஆதரிக்கப்படுகின்றன?';

  @override
  String get helpSupportFaqA2 =>
      'நாங்கள் கார்டு, UPI மற்றும் டிஜிட்டல் வாலெட் வழி கட்டணத்தை ஏற்கிறோம். அமைப்புகளிலிருந்து கட்டண முறைகளைச் சேர்க்கவும் அல்லது மாற்றவும் முடியும்.';

  @override
  String get helpSupportFaqQ3 => 'என் கணக்கை எப்படி சரிபார்ப்பது?';

  @override
  String get helpSupportFaqA3 =>
      'சுயவிவரத்தை நிறைவு செய்து மொபைൽ எண்ணைச் சேர்க்கவும். அடையாளத்தை உறுதிப்படுத்த நாங்கள் OTP அல்லது இணைப்பை அனுப்பலாம்.';

  @override
  String get helpSupportFaqQ4 =>
      'நான் ஹையர் செய்த சேவையை ரத்து செய்ய முடியுமா?';

  @override
  String get helpSupportFaqA4 =>
      'ஆம். வேலை தொடங்கும் முன் சம்பந்தப்பட்ட வேலை அல்லது பிட் விவரப் பக்கத்தைத் திறந்து \"Cancel\" ஐப் பயன்படுத்தவும். பணத்திருப்பம் எங்கள் ரத்துசெய்தல் கொள்கைக்கேற்ப அமையும்.';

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
  String get customerReviews => 'வாடிக்கையாளர் மதிப்புரைகள்';

  @override
  String get gigDetailsAccept => 'ஏற்றுக்கொள்';

  @override
  String get gigQuoteUnavailable => 'ஏலம் (கிடைக்கவில்லை)';

  @override
  String get gigViewQuote => 'ஏலத்தைப் பார்க்கவும்';

  @override
  String get gigQuoteAction => 'ஏலம்';

  @override
  String get selectedDate => 'தேர்ந்தெடுக்கப்பட்ட தேதி';

  @override
  String get myQuotesTitle => 'எனது ஏலங்கள்';

  @override
  String get quotesFilterAll => 'அனைத்தும்';

  @override
  String get quotesFilterHired => 'பணியமர்த்தப்பட்டார்';

  @override
  String get quotesFilterPending => 'நிலுவையில் உள்ளது';

  @override
  String get quotesFilterRejected => 'நிராகரிக்கப்பட்டது';

  @override
  String get quotesNoQuotes => 'இன்னும் ஏலங்கள் இல்லை.';

  @override
  String get quotesCancelConfirmTitle => 'இந்த ஏலத்தை ரத்து செய்யவா?';

  @override
  String get quotesCancelConfirmMessage =>
      'நிச்சயமாக இந்த ஏலத்தை ரத்து செய்ய விரும்புகிறீர்களா? இந்தச் செயலை மாற்ற முடியாது.';

  @override
  String get quotesKeepQuote => 'ஏலத்தை வைத்திருங்கள்';

  @override
  String get quotesConfirmCancel => 'ரத்து செய்வதை உறுதிப்படுத்தவும்';

  @override
  String get quotesCancelSuccess => 'ஏலம் வெற்றிகரமாக ரத்து செய்யப்பட்டது';

  @override
  String get quotesCancelError => 'ஏலத்தை ரத்து செய்ய முடியவில்லை';

  @override
  String get quotesViewDetails => 'விவரங்களைக் காண்க';

  @override
  String get quotesCancelling => 'ரத்து செய்யப்படுகிறது...';

  @override
  String get quotesCancelQuote => 'ஏலத்தை ரத்து செய்';

  @override
  String get quotesStatusPending => 'நிலுவையில் உள்ளது';

  @override
  String get quotesStatusAccepted => 'ஏற்கப்பட்டது';

  @override
  String get quotesStatusRejected => 'நிராகரிக்கப்பட்டது';

  @override
  String get quotesStatusWithdrawn => 'திரும்பப் பெறப்பட்டது';

  @override
  String get quotesStatusHired => 'பணியமர்த்தப்பட்டார்';

  @override
  String get quotesStatusUnknown => 'தெரியவில்லை';

  @override
  String get quoteDetailsYourAmount => 'உங்கள் ஏலத் தொகை';

  @override
  String get quoteDetailsGigDescription => 'பணி விளக்கம்';

  @override
  String quoteDetailsSubmittedAt(String time) {
    return '$time முன்பு சமர்ப்பிக்கப்பட்டது';
  }

  @override
  String get quoteDetailsEmployer => 'வேலை வழங்குபவர்';

  @override
  String get quoteDetailsRejectedMessage =>
      'இந்த ஏலம் தேர்ந்தெடுக்கப்படவில்லை. மற்ற வேலைகளை ஆராய்ந்து தொடர்ந்து விண்ணப்பிக்கவும்.';

  @override
  String get quoteDetailsChatWithClient => 'வாடிக்கையாளருடன் அரட்டை அடிக்கவும்';

  @override
  String get gigDetailTitle => 'வேலை';

  @override
  String get quotesSectionTitle => 'ஏலங்கள்';

  @override
  String get couldNotLoadQuotes => 'ஏலங்களை ஏற்ற முடியவில்லை';

  @override
  String get quoteAcceptedMessage => 'ஏலம் ஏற்றுக்கொள்ளப்பட்டது';

  @override
  String get quoteRejectedMessage => 'ஏலம் நிராகரிக்கப்பட்டது';

  @override
  String get failedToAcceptQuote => 'ஏலத்தை ஏற்பதில் தோல்வி';

  @override
  String get failedToRejectQuote => 'ஏலத்தை நிராகரிப்பதில் தோல்வி';

  @override
  String get hiredSuccessMessage =>
      'பணியமர்த்தப்பட்டார்! நீங்கள் உரையாடலில் அரட்டை அடிக்கலாம்.';

  @override
  String get failedToHire => 'பணியமர்த்துவதில் தோல்வி';

  @override
  String get quoterLabel => 'ஏலதாரர்';

  @override
  String get chatAction => 'அரட்டை';

  @override
  String get gigNotFound => 'வேலை காணப்படவில்லை';

  @override
  String gigQuoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பிட்கள்',
      one: '1 பிட்',
    );
    return '$_temp0';
  }

  @override
  String get gigPostedByYou =>
      'இந்த வேலையை நீங்கள் பதிவிட்டுள்ளீர்கள். வேலை விவரங்களிலிருந்து பிட்களைக் காணவும்.';

  @override
  String get gigQuotedingClosed => 'இந்த வேலைக்கான பிடிங் முடிவடைந்தது.';

  @override
  String quotesLeftToday(int count) {
    return 'இன்று மீதமுள்ள பிட்கள்: $count';
  }

  @override
  String get noQuotesLeftToday =>
      'இன்று உங்களுக்கு பிட்கள் எதுவும் மீதமில்லை. நாளை மீண்டும் முயற்சிக்கவும்.';

  @override
  String get quoteAmountLabel => 'தொகை (INR)';

  @override
  String get quotePitchLabel => 'பிட்ச் (விருப்பமானது)';

  @override
  String get submitQuoteAction => 'பிட் சமர்ப்பி';

  @override
  String get enterValidAmount => 'சரியான தொகையை உள்ளிடவும்';

  @override
  String get pitchTooLong => 'பிட்ச் மிகவும் நீளமாக உள்ளது';

  @override
  String get quoteQueuedOffline =>
      'ஆன்லைனில் வரும்போது பிட் சமர்ப்பிக்கப்படும்';

  @override
  String get quotePlacedSuccess => 'பிட் வெற்றிகரமாக சமர்ப்பிக்கப்பட்டது';

  @override
  String get quoteSourceUnavailable =>
      'ஆதார வீடியோ கிடைக்கவில்லை. இந்த வேலைக்கு இனி பிட்களை ஏற்க முடியாது.';

  @override
  String get quotePlaceError => 'பிட் சமர்ப்பிப்பதில் தோல்வி';

  @override
  String get quotesQuotaUnavailable => 'கோட்டா கிடைக்கவில்லை';

  @override
  String get quotesTimeJustNow => 'இப்பொழுது';

  @override
  String quotesTimeMinsAgo(int minutes) {
    return '$minutes நிமிடங்களுக்கு முன்';
  }

  @override
  String quotesTimeHrsAgo(int hours) {
    return '$hours மணிநேரங்களுக்கு முன்';
  }

  @override
  String quotesTimeDaysAgo(int days) {
    return '$days நாட்களுக்கு முன்';
  }

  @override
  String quotesLeft(int left, int total) {
    return '$left/$total மீதமுள்ளது';
  }

  @override
  String get gigLabel => 'பணி';

  @override
  String quoteCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ஏலங்கள்',
      one: '1 ஏலம்',
    );
    return '$_temp0';
  }

  @override
  String get remoteLabel => 'ரிமோட்';

  @override
  String distanceAwayLabel(int km) {
    return '$km கிமீ தூரத்தில்';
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
  String get reportVideoReasonFake => 'போலியானது அல்லது தவறாக வழிநடத்துவது';

  @override
  String get reportVideoReasonScam => 'மோசடி அல்லது ஊழல்';

  @override
  String get reportVideoReasonInappropriate =>
      'பொருத்தமற்ற அல்லது ஆட்சேபனைக்குரிய உள்ளடக்கம்';

  @override
  String get reportVideoReasonDangerous =>
      'ஆபத்தான அல்லது சட்டவிரோதமான செயல்பாடு';

  @override
  String get reportVideoReasonHarassment => 'துன்புறுத்தல் அல்லது தவறான மொழி';

  @override
  String get reportVideoReasonNudity => 'நிர்வாணம் அல்லது பாலியல் செயல்பாடு';

  @override
  String get reportVideoReasonPrivacy => 'தனியுரிமை மீறல்';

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
  String get whatsappLabel => 'WhatsApp';

  @override
  String get smsLabel => 'SMS';

  @override
  String get facebookLabel => 'Facebook';

  @override
  String get threadsLabel => 'Threads';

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
  String get alertsFilterQuotes => 'கோட்';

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
  String get alertTitleQuoteAlert => 'கோட் அலர்ட்';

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
  String get alertQuoteBestMatch => 'சிறந்த பொருத்தம்';

  @override
  String get alertQuoteHighlyRated => 'உயர் மதிப்பீடு';

  @override
  String alertQuoteSubtitle(String actor) {
    return '$actor ஒரு கோட் அனுப்பியுள்ளார்.';
  }

  @override
  String get alertQuoteSubtitleFallback => 'யாரோ ஒரு கோட் அனுப்பியுள்ளார்.';

  @override
  String get alertQuoteOutcomeAccepted => 'உங்கள் கோட் ஏற்கப்பட்டது.';

  @override
  String get alertQuoteOutcomeRejected => 'உங்கள் கோட் தேர்வு செய்யப்படவில்லை.';

  @override
  String get alertQuoteQuotaRefunded => 'உங்கள் கோட்டா திருப்பி வழங்கப்பட்டது.';

  @override
  String get alertSectionToday => 'இன்று';

  @override
  String get alertSectionYesterday => 'நேற்று';

  @override
  String get alertSectionLast7Days => 'கடந்த 7 நாட்கள்';

  @override
  String get alertSectionOlder => 'பழையவை';

  @override
  String get alertActorAnd => 'மற்றும்';

  @override
  String alertActorOthers(int count) {
    return '$count பேர்';
  }

  @override
  String get alertTailLikedYourVideo => 'உங்கள் வீடியோவை விரும்பினார்';

  @override
  String get alertTailStartedFollowingYou => 'உங்களைப் பின்தொடரத் தொடங்கினார்';

  @override
  String get alertTailCommented => 'கருத்திட்டார்:';

  @override
  String get alertTailCommentedOnYourVideo => 'உங்கள் வீடியோவில் கருத்திட்டார்';

  @override
  String get alertTailMentionedYou => 'உங்களை குறிப்பிட்டார்:';

  @override
  String get alertTailMentionedYouInComments =>
      'கருத்துகளில் உங்களை குறிப்பிட்டார்';

  @override
  String get alertTailRepliedToYourComment =>
      'உங்கள் கருத்துக்கு பதிலளித்தார்.';

  @override
  String get alertTailRepliedToYourCommentGrouped =>
      'உங்கள் கருத்துக்கு பதிலளித்தார்';

  @override
  String get alertTailSentAQuote => 'ஒரு கோட் அனுப்பியுள்ளார்.';

  @override
  String get alertTailSharedYourVideo => 'உங்கள் வீடியோவைப் பகிர்ந்தார்';

  @override
  String get alertQuoteAccepted => 'ஏற்கப்பட்டது';

  @override
  String get alertQuoteDenied => 'மறுக்கப்பட்டது';

  @override
  String get alertQuoteCompleted => 'முடிந்தது';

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

  @override
  String get viewQuoteTitle => 'கோட்டை பார்க்க';

  @override
  String get viewQuoteQuotedPrice => 'கோட் செய்யப்பட்ட விலை';

  @override
  String get viewQuoteWithdrawn => 'திரும்பப் பெறப்பட்டது';

  @override
  String get chatUnknownUser => 'அறியப்படாதவர்';

  @override
  String get chatPeerUnknown => 'அரட்டை';

  @override
  String get chatPeerLoadFailed => 'சுயவிவரத்தை ஏற்ற முடியவில்லை';

  @override
  String get chatPeerOnline => 'ஆன்லைன்';

  @override
  String chatPeerLastSeen(String time) {
    return 'கடைசியாக பார்த்தது $time';
  }

  @override
  String get searchGigsPeopleOrServices =>
      'வேலைகள், நபர்கள் அல்லது சேவைகளைத் தேடுங்கள்...';

  @override
  String get searchHintShort => 'தேடுக';

  @override
  String get recentSearchesTitle => 'அண்மையவை';

  @override
  String get suggestionsTitle => 'பரிந்துரைகள்';

  @override
  String get continueTypingPrompt =>
      'பரிந்துரைகளை பார்க்க தொடர்ந்து தட்டச்சு செய்யுங்கள்.';

  @override
  String get searchOverlayEmptyMessage =>
      'பணிகள், மக்கள் அல்லது தலைப்புகளைத் தேடுங்கள்.';

  @override
  String get seeAllLabel => 'அனைத்தையும் காண்க';

  @override
  String get searchActionLabel => 'தேடுக';

  @override
  String get retryLabel => 'மீண்டும் முயற்சிக்கவும்';

  @override
  String get noResultsFoundLabel => 'முடிவுகள் எதுவும் கிடைக்கவில்லை';

  @override
  String get videosTabLabel => 'வீடியோக்கள்';

  @override
  String get peopleTabLabel => 'மக்கள்';

  @override
  String get topicsTabLabel => 'தலைப்புகள்';

  @override
  String get urgentJobsTitle => 'அவசர பணிகள்';

  @override
  String get nearbyJobsTitle => 'அருகிலுள்ள பணிகள்';

  @override
  String get remoteHybridJobsTitle => 'ரிமோட் மற்றும் ஹைபிரிட்';

  @override
  String get discoverEmptyStateMessage =>
      'இங்கு காட்டுவதற்கு இன்னும் எதுவும் கிடைக்கவில்லை.';

  @override
  String get discoverPeopleEmptyMessage => 'இன்னும் மக்கள் பரிந்துரைகள் இல்லை.';

  @override
  String get discoverTopicsEmptyMessage =>
      'இன்னும் தலைப்பு பரிந்துரைகள் இல்லை.';

  @override
  String get locationPermissionNeededTitle =>
      'அருகிலுள்ள பணிகளுக்கு இருப்பிடத்தை இயக்கவும்';

  @override
  String get locationPermissionNeededMessage =>
      'அருகிலுள்ள நேரடி கிக்கள் மற்றும் சிறந்த உள்ளூர் பரிந்துரைகளை பெற இருப்பிட அணுகலை இயக்கவும்.';

  @override
  String get locationServiceOffTitle => 'இருப்பிட சேவைகளை இயக்கவும்';

  @override
  String get locationServiceOffMessage =>
      'இருப்பிட சேவைகள் தற்போது முடக்கப்பட்டுள்ளன, அதனால் அருகிலுள்ள வேலை பிரிவுகள் குறைக்கப்படலாம்.';

  @override
  String kmAwayLabel(int count) {
    return '$count கிமீ தூரத்தில்';
  }

  @override
  String postsCountLabel(String count) {
    return '$count பதிவுகள்';
  }

  @override
  String viewsCountLabel(String count) {
    return '$count பார்வைகள்';
  }

  @override
  String likesCountLabel(String count) {
    return '$count லைக்குகள்';
  }

  @override
  String get tryAgain => 'மீண்டும் முயற்சிக்கவும்';

  @override
  String get useCamera => 'கேமராவைப் பயன்படுத்து';

  @override
  String get useGallery => 'கேலரியைப் பயன்படுத்து';

  @override
  String get photosTab => 'புகைப்படங்கள்';

  @override
  String get albumsTab => 'ஆல்பங்கள்';

  @override
  String get permissionNotificationPrimerMessage =>
      'ViHi uses notifications to keep you updated about messages, quotes, and activity that matters to you.';

  @override
  String get permissionNotificationPrimerFooter =>
      'தனியுரிமை முதலில்: இதை நீங்கள் எப்போது வேண்டுமானாலும் அமைப்புகளில் மாற்றலாம்.';

  @override
  String get permissionMicrophonePrimerMessage =>
      'ViHi uses your microphone when you record voiceovers or videos with sound.';

  @override
  String get permissionMicrophonePrimerFooter =>
      'தனியுரிமை முதலில்: நீங்கள் பதிவு செய்யத் தேர்வு செய்தால் மட்டுமே ஒலி பதிவு செய்யப்படும்.';

  @override
  String get permissionPhotosPrimerMessage =>
      'ViHi uses your photo library so you can browse photos and videos when you choose to share or update content.';

  @override
  String get permissionCameraPrimerMessage =>
      'ViHi uses your camera so you can capture photos and videos when you choose to create content.';

  @override
  String get permissionLocationTitle => 'இருப்பிட அணுகல்';

  @override
  String get permissionLocationPrimerMessage =>
      'ViHi uses your location to tag posts, improve nearby matches, and support location-based features when you use them.';

  @override
  String get permissionMicrophoneBlockedTitle =>
      'மைக்ரோஃபோன் முடக்கப்பட்டுள்ளது';

  @override
  String get permissionMicrophoneBlockedMessage =>
      'மைக்ரோஃபோன் அணுகல் முடக்கப்பட்டுள்ளது. ஒலியை பதிவு செய்ய அமைப்புகளில் இதை இயக்கவும்.';

  @override
  String get permissionMicrophoneRequired =>
      'ஒலியை பதிவு செய்ய மைக்ரோஃபோன் அணுகல் அவசியம்.';

  @override
  String get mediaPickerPermissionMessage =>
      'ViHi uses your photo library so you can browse photos and videos.';

  @override
  String get mediaPickerPermissionBlockedMessage =>
      'புகைப்பட அணுகல் முடக்கப்பட்டுள்ளது. நூலகத்தைத் தொடர அமைப்புகளைத் திறக்கவும்.';

  @override
  String get mediaPickerNoAlbumsFound => 'ஆல்பங்கள் எதுவும் கிடைக்கவில்லை.';

  @override
  String get cameraScreenPermissionMessage =>
      'ViHi uses your camera so you can capture photos and videos in ViHi.';

  @override
  String mediaPickerSelectedCount(int count) {
    return '$count தேர்ந்தெடுக்கப்பட்டது';
  }

  @override
  String get mediaPickerHdLabel => 'HD';

  @override
  String get cameraModeVideo => 'வீடியோ';

  @override
  String get cameraModePhoto => 'புகைப்படம்';

  @override
  String get createPostLocationPermissionRequiredMessage =>
      'பதிவுகளை உருவாக்கவும் AI பகுப்பாய்வை இயக்கவும் இருப்பிட அணுகல் அவசியம்.';

  @override
  String get createPostInProgressMessage =>
      'தற்போதைய பதிவு முடியும் வரை தயவுசெய்து காத்திருக்கவும்.';

  @override
  String get createPostDialogTitle => 'நீங்கள் எதை\nபதிவிட விரும்புகிறீர்கள்?';

  @override
  String get createPostNormalOptionTitle => 'சாதாரண பதிவு';

  @override
  String get createPostNormalOptionSubtitle => 'ஒரு சாதாரண வீடியோவை பகிரவும்';

  @override
  String get createPostGigOptionTitle => 'கிக் பதிவு';

  @override
  String get createPostGigOptionSubtitle => 'கிக் வீடியோவை பகிரவும்';

  @override
  String get alertGenericLikedYourVideo => 'உங்கள் வீடியோ விரும்பப்பட்டது';

  @override
  String get alertGenericStartedFollowingYou =>
      'உங்களுக்கு புதிய பின்தொடர்பவர் உள்ளார்';

  @override
  String get alertGenericCommented => 'புதிய கருத்து:';

  @override
  String get alertGenericCommentedOnYourVideo =>
      'உங்கள் வீடியோவில் புதிய கருத்து வந்துள்ளது';

  @override
  String get alertGenericMentionedYou => 'உங்களை குறிப்பிட்டுள்ளனர்:';

  @override
  String get alertGenericMentionedYouInComments =>
      'கருத்துகளில் உங்களை குறிப்பிட்டுள்ளனர்';

  @override
  String get alertGenericRepliedToYourComment =>
      'உங்கள் கருத்துக்கு புதிய பதில் வந்துள்ளது.';

  @override
  String get alertGenericRepliedToYourCommentGrouped =>
      'உங்கள் கருத்துக்கு புதிய பதில் வந்துள்ளது';

  @override
  String get alertGenericSentAQuote => 'யாரோ ஒரு கோட் அனுப்பியுள்ளார்.';

  @override
  String get alertGenericSharedYourVideo => 'உங்கள் வீடியோ பகிரப்பட்டது';

  @override
  String chatBlockTitle(String username) {
    return '$username ஐ தடுக்கவா?';
  }

  @override
  String get chatBlockDescription =>
      'அவர்கள் இனி உங்களுக்கு செய்தி அனுப்பவும், அழைக்கவும், அல்லது அரட்டையில் உங்கள் சுயவிவரத்தை கண்டுபிடிக்கவும் முடியாது.';

  @override
  String get chatAlsoReportLabel => 'இதையும் புகாரளிக்கவும்';

  @override
  String get chatAlsoReportMessage =>
      'எங்கள் குழு இந்த கணக்கை மதிப்பாய்வு செய்ய ஒரு புகாரை அனுப்புங்கள்.';

  @override
  String chatAlsoBlockLabel(String username) {
    return '$username ஐயும் தடுக்கவும்';
  }

  @override
  String get chatAlsoBlockMessage =>
      'அவர்கள் இனி ViHi-ல் உங்களை தொடர்புகொள்ள முடியாது.';

  @override
  String get chatReportAndBlock => 'புகாரளித்து தடுக்கவும்';

  @override
  String get chatBlockRestrictedByWorkflow =>
      'உங்களுக்குள் செயலில் இருக்கும் ஹயர் செய்யப்பட்ட கிக் இருக்கும் போது இந்த பயனரை தடுக்க முடியாது.';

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
      'This person has completed government ID verification.';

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
