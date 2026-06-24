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
  String get discover => 'Discover';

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
      'நாங்கள் உங்களுக்கு சரிபார்ப்பை அனுப்புவோம் code';

  @override
  String get otpTitle => 'OTP ஐ உள்ளிடவும்';

  @override
  String get otpSubtitle => 'உங்கள் மொபைலில் 6 இலக்க codeஐப் பெற்றிருப்பீர்கள்';

  @override
  String get resendCode => 'மீண்டும் அனுப்பு Code';

  @override
  String resendCodeIn(int seconds) {
    return '${seconds}s இல் code ஐ மீண்டும் அனுப்பவும்';
  }

  @override
  String get didNotReceiveCode => 'codeஐப் பெறவில்லையா?';

  @override
  String get splashTitle => 'ViHiக்கு வரவேற்கிறோம்';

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
      'ViHi உங்கள் birthday ஐப் பயன்படுத்தி 18+ தேவைகளைப் பூர்த்தி செய்து உங்கள் அனுபவத்தைத் தனிப்பயனாக்குகிறீர்கள்.';

  @override
  String get minimumAgeRequirement =>
      'ViHi ஐப் பயன்படுத்த உங்களுக்கு குறைந்தது 18 வயது இருக்க வேண்டும்.';

  @override
  String get selectDate => 'தேதியைத் தேர்ந்தெடு';

  @override
  String get onboardingProfileTitle => 'உங்கள் profile ஐ அமைக்கவும்';

  @override
  String get onboardingProfileSubtitle =>
      'உங்கள் profile ஐ முடிக்க புகைப்படம் மற்றும் பயனர் பெயரைச் சேர்க்கவும்';

  @override
  String get username => 'பயனர்பெயர்';

  @override
  String get usernameAvailable => 'பயனர் பெயர் available';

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
  String get profileTitle => 'Profile';

  @override
  String get settings => 'அமைப்புகள்';

  @override
  String get gigRadius => 'கிக் ஆரம்';

  @override
  String get showOnlyNearbyGigs => 'அருகிலுள்ள கிக் மட்டும் காட்டு';

  @override
  String get gigRadiusPreferenceSubtitle =>
      'விரைவான பயணத்திற்காக உங்கள் கிக் தேடலை அருகிலுள்ள பகுதிக்கு வரம்பிடுகிறது.';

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
  String get captionPreview => 'தலைப்பு preview';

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
  String get welcomeToVihi => 'ViHiக்கு வரவேற்கிறோம்!';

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
  String get feedGigs => 'கிக்';

  @override
  String get quote => 'குவோட்';

  @override
  String get errorGeneric => 'ஏதோ தவறாகிவிட்டது. again ஐ முயற்சிக்கவும்.';

  @override
  String get errorNetwork => 'இணைப்பு பிழை. உங்கள் இணையத்தை சரிபார்க்கவும்.';

  @override
  String get offlineBannerMessage =>
      'நீங்கள் ஆஃப்லைனில் உள்ளீர்கள். சில அம்சங்கள் குறைவாக இருக்கலாம்.';

  @override
  String get errorInvalidOtp => 'தவறான OTP. again முயற்சிக்கவும்.';

  @override
  String get pageNotFound => 'பக்கம் காணப்படவில்லை';

  @override
  String get phoneNumber => 'மொபைல் எண்';

  @override
  String get or => 'அல்லது';

  @override
  String get signWithGoogle => 'Google மூலம் உள்நுழைக';

  @override
  String get wrongCodeTryAgain => 'தவறான Code, again முயற்சிக்கவும்';

  @override
  String get failedToGetIdToken => 'ID டோக்கனைப் பெற Fai வழிவகுத்தது';

  @override
  String get phoneNumberNotSet => 'மொபைல் எண் அமைக்கப்படவில்லை';

  @override
  String get blockedAccounts => 'தடுக்கப்பட்ட கணக்குகள்';

  @override
  String get unblock => 'தடையை நீக்கு';

  @override
  String get editProfile => 'திருத்து Profile';

  @override
  String get fullName => 'முழு பெயர்';

  @override
  String get gender => 'பாலினம்';

  @override
  String get bioAbout => 'சுயவிவரம் / பற்றி';

  @override
  String get phoneNo => 'தொலைபேசி எண்.';

  @override
  String get gigHistory => 'கிக் வரலாறு';

  @override
  String get quoteHistory => 'குவோட் வரலாறு';

  @override
  String get profilePosts => 'போஸ்ட்';

  @override
  String get profileFollowers => 'பின்தொடர்பவர்கள்';

  @override
  String get profileRatings => 'ரேட்டிங்';

  @override
  String get profileGigs => 'கிக்';

  @override
  String get postUploadedSuccess => 'போஸ்ட் வெற்றிகரமாக பதிவேற்றப்பட்டது!';

  @override
  String get videoFeedComingSoon => 'வீடியோ Feed விரைவில்';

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
  String get failedToRenderVideo => 'Faiவீடியோவை வழங்க வழிவகுத்தது';

  @override
  String get processingVideo => 'வீடியோ செயலாக்கப்படிகிறது...';

  @override
  String get exporting => 'ஏற்றுமதி செய்யப்படுகிறது...';

  @override
  String get failedToDownloadMusic =>
      'Fai இசையைப் பதிவிறக்கியது. again ஐ முயற்சிக்கவும்.';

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
      'ViHi உங்கள் கேமராவைப் பயன்படுத்துகிறது, எனவே நீங்கள் தேர்வு செய்யும் போது profile புகைப்படம் எடுக்கலாம். இது மற்றவர்கள் உங்களை அடையாளம் காண உதவும்.';

  @override
  String get photoLibraryAccessMessage =>
      'ViHi உங்கள் புகைப்பட நூலகத்தைப் பயன்படுத்துகிறது, எனவே நீங்கள் தேர்ந்தெடுக்கும் போது profile புகைப்படத்தைத் தேர்வுசெய்யலாம். இது மற்றவர்கள் உங்களை அடையாளம் காண உதவும்.';

  @override
  String get openSettings => 'அமைப்புகளைத் திறக்கவும்';

  @override
  String get cameraDisabled => 'கேமரா முடக்கப்பட்டது';

  @override
  String get photosDisabled => 'புகைப்படங்கள் முடக்கப்பட்டன';

  @override
  String get cameraDisabledMessage =>
      'கேமரா அணுகல் முடக்கப்பட்டுள்ளது. அமைப்புகளைத் திறந்து, ViHiக்கு கேமராவை அனுமதித்து, பின்னர் புகைப்படங்களை எடுக்க இங்கே திரும்பவும்.';

  @override
  String get photosDisabledMessage =>
      'புகைப்பட நூலக அணுகல் முடக்கப்பட்டுள்ளது. அமைப்புகளைத் திறந்து, ViHiக்கான புகைப்படங்களை அனுமதிக்கவும், பின்னர் புகைப்படங்களைத் தேர்ந்தெடுக்க இங்கே திரும்பவும்.';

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
  String get inboxFilterGigs => 'கிக்';

  @override
  String get inboxWorkflowQuoteAccepted => 'குவோட் ஏற்றுக்கொள்ளப்பட்டது';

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
  String get inboxWorkflowGigUpdate => 'கிக் புதுப்பிப்பு';

  @override
  String inboxWorkflowActiveGigs(int count) {
    return '$count செயலில் கிக்';
  }

  @override
  String get typeAMessage => 'message என தட்டச்சு செய்க...';

  @override
  String get messages => 'Messages';

  @override
  String get noChatsYet => 'இதுவரை chatகள் இல்லை';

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
  String get viewProfile => 'பார்க்க Profile';

  @override
  String get hired => 'பணிக்கு அமர்த்தப்பட்டார்';

  @override
  String get confirmHiring => 'பணிக்கு அமர்த்தப்படுவதை உறுதி செய்';

  @override
  String get confirmHiringTitle => 'நீங்கள் பணிக்கு அமர்த்தப் போகிறீர்கள்';

  @override
  String get addPost => 'போஸ்ட் சேர்';

  @override
  String get newPost => 'புதிய போஸ்ட்';

  @override
  String get createGigPost => 'கிக் போஸ்ட் உருவாக்கு';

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
  String get ratingsAndReviews => 'ரேட்டிங் & ரிவ்யூ';

  @override
  String get notificationSettings => 'அறிவிப்பு அமைப்புகள்';

  @override
  String get notification => 'அறிவிப்பு';

  @override
  String get privacy => 'தனியுரிமை';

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
  String get developerSettingsSectionTitle => 'டெவலப்பர்';

  @override
  String get restartOnboardingFlow =>
      'ஆன்போர்டிங் ஃப்ளோவை மீண்டும் தொடங்குங்கள்';

  @override
  String get continueToChat => 'சாட் க்கு தொடரவும்';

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
      'அறிவிப்புகள் முடக்கப்பட்டுள்ளன. அமைப்புகளைத் திறந்து, ViHiக்கான அறிவிப்புகளை அனுமதித்து, புதுப்பிப்புகளைப் பெற இங்கே திரும்பவும்.';

  @override
  String get notificationsDisabledInlineMessage =>
      'Turn them on for messages, குவோட், and activity updates.';

  @override
  String get locationDisabled => 'இருப்பிடம் முடக்கப்பட்டது';

  @override
  String get locationDisabledMessage =>
      'இருப்பிட அணுகல் முடக்கப்பட்டுள்ளது. அமைப்புகளைத் திறந்து, ViHiக்கான இருப்பிடத்தை அனுமதிக்கவும், பின்னர் இந்த அம்சத்தைப் பயன்படுத்த இங்கே திரும்பவும்.';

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
      'உங்கள் அறிக்கை அநாமதேயமானது மற்றும் ViHi ஐப் பாதுகாப்பாக வைத்திருக்க உதவுகிறது.';

  @override
  String get reportWhyPostTitle => 'இதை ஏன் போஸ்ட் என்று புகாரளிக்கிறீர்கள்?';

  @override
  String get reportWhyPostSubtitle =>
      'உங்கள் அறிக்கை அநாமதேயமானது மற்றும் ViHi ஐப் பாதுகாப்பாக வைத்திருக்க உதவுகிறது.';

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
      'எங்களுக்குத் தெரியப்படுத்தியதற்கு நன்றி. எங்கள் குழு இதை விரைவில் ரிவ்யூ செய்யும். உங்கள் அறிக்கை ரகசியமானது.';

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
      'இந்தப் பயனரை நிச்சயமாகத் தடுக்க விரும்புகிறீர்களா? இனி அவர்களிடமிருந்து messagesஐப் பெறமாட்டீர்கள்.';

  @override
  String get chatSafetyActionError => 'இந்த செயலை இப்போது முடிக்க முடியவில்லை.';

  @override
  String get chatSafetyStatusError =>
      'இந்த உரையாடலின் தடை நிலையை சரிபார்க்க முடியவில்லை.';

  @override
  String get chatDeleteChat => 'சாட் ஐ நீக்கு';

  @override
  String get chatDeleteChatTitle => 'இதை சாட் நீக்கவா?';

  @override
  String get chatDeleteChatMessage =>
      'இந்த உரையாடல் உங்கள் இன்பாக்ஸில் இருந்து நீக்கப்படும்.';

  @override
  String get chatDeleteChatSuccess => 'சாட் நீக்கப்பட்டது';

  @override
  String chatUnblockTitle(String username) {
    return '$username ஐ தடை நீக்கவா?';
  }

  @override
  String get chatUnblockMessage => 'அவர்களால் message நீங்கள் again.';

  @override
  String get chatBlockedByPeerTitle =>
      'இந்தக் கணக்கை நீங்கள் message செய்ய முடியாது';

  @override
  String get chatBlockedByPeerMessage =>
      'இந்த கணக்கு இந்த உரையாடலைக் கட்டுப்படுத்தியுள்ளது.';

  @override
  String get chatBlockedByYouMessage =>
      'இந்தக் கணக்கைத் தடுத்துள்ளீர்கள். messages again ஐ அனுப்ப அவர்களைத் தடுக்கவும்.';

  @override
  String get chatBlockedSendMessageError =>
      'இந்த உரையாடலில் இனி messages ஐ அனுப்ப முடியாது.';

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
  String get shareProfile => 'பகிர் profile';

  @override
  String get profileTabVideos => 'வீடியோக்கள்';

  @override
  String get profileTabGigsPosted => 'கிக் Posted';

  @override
  String get profileTabGigsDone => 'கிக் முடிந்தது';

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
  String get tapAgainToExit => 'வெளியேற again ஐத் தட்டவும்';

  @override
  String get stopExportTitle => 'ஏற்றுமதியை நிறுத்தவா?';

  @override
  String get backToEditorExportMessage =>
      'நீங்கள் எடிட்டருக்குச் சென்றால், தற்போதைய ஏற்றுமதி நிறுத்தப்படும், மேலும் நீங்கள் again ஐ ஏற்றுமதி செய்ய வேண்டும். திரும்பிச் செல்லவா?';

  @override
  String get backExportGoBackMessage =>
      'நீங்கள் திரும்பிச் சென்றால், ஏற்றுமதி நிறுத்தப்படும், மேலும் நீங்கள் again ஏற்றுமதி செய்ய வேண்டும். தொடரவா?';

  @override
  String get goBack => 'திரும்பி போ';

  @override
  String get stay => 'இருங்கள்';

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
  String get updateAvailableTitle => 'available ஐப் புதுப்பிக்கவும்';

  @override
  String get updateAvailableMessage =>
      'Play Store இல் ஒரு புதிய பதிப்பு available. சமீபத்திய அம்சங்களைப் பெற இப்போதே புதுப்பிக்கவும்.';

  @override
  String get update => 'புதுப்பிக்கவும்';

  @override
  String get appUpdate => 'ஆப் புதுப்பிப்பு';

  @override
  String get appStore => 'App Store';

  @override
  String get playStore => 'Play Store';

  @override
  String get shorebird => 'ஷோர்பேர்ட்';

  @override
  String get appUpdateInstalledVersion => 'தற்போதைய பதிப்பு';

  @override
  String get appUpdateCheckAgain => 'again ஐச் சரிபார்க்கவும்';

  @override
  String appUpdateCheckAgainCountdown(int seconds) {
    return '${seconds}s இல் again ஐச் சரிபார்க்கவும்';
  }

  @override
  String get appUpdateStatusNotChecked => 'இன்னும் சரிபார்க்கப்படவில்லை';

  @override
  String get appUpdateStatusUnsupported => 'Unavailable';

  @override
  String get appUpdateStatusChecking =>
      'புதுப்பிப்புகள் சரிபார்க்கப்படுகின்றன...';

  @override
  String get appUpdateStatusUpToDate => 'சமீபத்திய பதிப்பில் உள்ளது';

  @override
  String get appUpdateStatusAvailable => 'available ஐப் புதுப்பிக்கவும்';

  @override
  String get appUpdateStatusInProgress => 'புதுப்பிப்பு நடைபெற்று வருகிறது';

  @override
  String get appUpdateStatusDownloaded => 'முடிக்க தயாராக உள்ளது';

  @override
  String get appUpdateStatusOpenStore => 'Play Store இல் திற';

  @override
  String get appUpdateStatusError => 'இப்போது சரிபார்க்க முடியவில்லை';

  @override
  String get appUpdateDownloadUpdate => 'இப்போதே புதுப்பிக்கவும்';

  @override
  String get appUpdateRestartToInstall => 'முடிக்க மீண்டும் தொடங்கவும்';

  @override
  String get appUpdateOpenPlayStore => 'திற Play Store';

  @override
  String get appUpdateDownloadPatch => 'இப்போதே புதுப்பிக்கவும்';

  @override
  String get appUpdateInstallNow => 'இப்போது நிறுவு';

  @override
  String get appUpdateRequiredFromPlayStore => 'Play Store இலிருந்து தேவை';

  @override
  String get appUpdatePatchForCurrentVersion => 'தற்போதைய பதிப்பிற்கான பேட்ச்';

  @override
  String get appUpdateShorebirdOutdated => 'பேட்ச் available';

  @override
  String get appUpdateShorebirdRestartRequired => 'மீண்டும் தொடங்க வேண்டும்';

  @override
  String get appUpdateShorebirdUnavailable => 'இந்த உருவாக்கத்தில் Unavailable';

  @override
  String get appUpdateShorebirdBlockedByPlayStore =>
      'Play Store புதுப்பிப்பு முன்னுரிமை பெறுகிறது';

  @override
  String get appUpdateIosTitle => 'App Store மூலம் புதுப்பிப்புகள் வருகின்றன';

  @override
  String get appUpdateIosPlaceholder =>
      'iPhone இல் App Store இலிருந்து புதிய பதிப்புகளை நிறுவவும். ஏற்கனவே பதிவிறக்கம் செய்யப்பட்ட புதுப்பிப்புக்கு மறுதொடக்கம் தேவைப்பட்டால், அதை இங்கே முடிக்கலாம்.';

  @override
  String get appUpdateCheckingMessage =>
      'உங்கள் பயன்பாட்டிற்கான புதிய பதிப்பு available உள்ளதா என்பதை நாங்கள் சோதித்து வருகிறோம்.';

  @override
  String get appUpdateUpToDateMessage =>
      'பயன்பாட்டின் சமீபத்திய available பதிப்பு ஏற்கனவே உங்களிடம் உள்ளது.';

  @override
  String get appUpdateAvailableMessageSimple =>
      'ஆப்பின் புதிய பதிப்பு தயாராக உள்ளது. அனைத்தும் புதுப்பித்த நிலையில் இருக்க இப்போதே புதுப்பிக்கவும்.';

  @override
  String get appUpdateStoreRequiredCardMessage =>
      'தேவையான புதிய பதிப்பு Play Store இல் available ஆகும். இப்போது அதை நிறுவவும், அதனால் ஸ்டோர் வெளியீடுகள் எப்போதும் இணைப்புகளுக்கு முன்னால் இருக்கும்.';

  @override
  String get appUpdateStoreInProgressCardMessage =>
      'தேவையான Play Store புதுப்பிப்பு ஏற்கனவே செயலில் உள்ளது. அது முடியும் வரை பயன்பாட்டைத் திறந்து வைக்கவும்.';

  @override
  String get appUpdateStoreInstallReadyCardMessage =>
      'தேவையான Play Store புதுப்பிப்பு நிறுவலை முடிக்க தயாராக உள்ளது.';

  @override
  String get appUpdateInProgressMessage =>
      'உங்கள் புதுப்பிப்பு தயாராகிக் கொண்டிருக்கிறது. அது முடியும் வரை ஆப்பை திறந்தே வைத்திருங்கள்.';

  @override
  String get appUpdateReadyMessage =>
      'புதுப்பிப்பு பதிவிறக்கம் செய்யப்பட்டுள்ளது. நிறுவலை முடிக்க ஆப்பை மீண்டும் தொடங்கவும்.';

  @override
  String get appUpdatePatchAvailableMessage =>
      'இந்தச் சாதனத்தில் ஏற்கனவே நிறுவப்பட்ட பதிப்பிற்கான பேட்ச் available ஆகும்.';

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
      'Play Store இலிருந்து சமீபத்திய பதிப்பைப் பெறவும்.';

  @override
  String get appUpdateStoreRequiredTitle => 'Play Store இலிருந்து தேவை';

  @override
  String get appUpdateStoreRequiredMessage =>
      'இந்த ஆப்பிற்கு சரியான அப்டேட்கள் தொடர்ந்து கிடைக்க புதிய ஸ்டோர் பதிப்பு அவசியம். தொடர Google Play-இலிருந்து அப்டேட் செய்யவும்.';

  @override
  String get appUpdateStoreInstallRequiredTitle =>
      'Play Store புதுப்பிப்பை முடிக்க வேண்டும்';

  @override
  String get appUpdateStoreInstallRequiredMessage =>
      'தேவையான Play Store புதுப்பிப்பு நிறுவ தயாராக உள்ளது. இப்போது அதை நிறுவுவதை முடிக்கவும், இந்தச் சாதனம் சமீபத்திய ஆதரிக்கப்படும் பதிப்பில் இருக்கும்.';

  @override
  String get appUpdateUnsupportedBuildTitle =>
      'இந்த உருவாக்கத்தில் புதுப்பிப்புகள் available இல்லை';

  @override
  String get appUpdateUnsupportedBuildMessage =>
      'புதுப்பிப்புகளை இங்கே பெற, இந்தச் சாதனத்தில் பயன்பாட்டின் Play Store பதிப்பை நிறுவவும்.';

  @override
  String get appUpdateErrorMessage =>
      'இப்போது புதுப்பிப்பு சரிபார்ப்பை முடிக்க முடியவில்லை. சிறிது நேரத்தில் again முயற்சிக்கவும்.';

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
    return 'Available பதிப்பு code: $code';
  }

  @override
  String appUpdateStalenessDays(int days) {
    return 'Available for $days நாள்(கள்)';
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
  String get writeAMessageHint => 'ஒரு message எழுதுங்கள்…';

  @override
  String get linkCopied => 'இணைப்பு கிளிப்போர்டுக்கு நகலெடுக்கப்பட்டது';

  @override
  String get gigRibbonView => 'காண்க';

  @override
  String get gigDetailsUrgent => 'அவசரம்';

  @override
  String get gigDetailsGigCompleted => 'கிக் முடிந்தது';

  @override
  String get gigDetailsCancelGig => 'ரத்துசெய் கிக்';

  @override
  String get gigDetailsReject => 'நிராகரி';

  @override
  String get gigDetailsHire => 'நியமி';

  @override
  String get gigHistoryAll => 'அனைத்தும்';

  @override
  String get gigHistoryThisMonth => 'இந்த மாதம்';

  @override
  String get gigHistoryCompleted => 'முடிந்தது';

  @override
  String get gigHistoryEmpty => 'இதுவரை கிக் இல்லை.';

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
      'இந்த அமைப்புகள் புஷ் அறிவிப்புகளை மட்டுமே பாதிக்கும். பயன்பாட்டில் விழிப்பூட்டல்கள் மற்றும் சாட் பேனர்கள் இன்னும் தோன்றும்.';

  @override
  String get notificationsSystemAlerts => 'கணினி எச்சரிக்கைகள்';

  @override
  String get notificationsSocialSection => 'சமூக';

  @override
  String get notificationsNewGigPostings => 'புதிய கிக்';

  @override
  String get notificationsQuoteStatusUpdates => 'குவோட் நிலை புதுப்பிப்புகள்';

  @override
  String get notificationsLikes => 'விருப்பங்கள்';

  @override
  String get notificationsFollows => 'பின்தொடர்வுகள்';

  @override
  String get notificationsMessagesSection => 'Messages';

  @override
  String get notificationsDirectMessages => 'நேரடி Messages';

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
  String get contactSupportEmailLabel => 'Email முகவரி';

  @override
  String get contactSupportEmailValue => 'hello@neosenth.com';

  @override
  String get contactSupportReportProblemSubtitle =>
      'ஒரு சிக்கலையோ அல்லது ஒரு தொழில்நுட்ப complaintஐயோ இங்கே சமர்ப்பிக்கவும்';

  @override
  String get helpSupportSectionContactUs => 'எங்களை தொடர்பு கொள்ளவும்';

  @override
  String get helpSupportSectionFaq => 'அடிக்கடி கேட்கப்படும் கேள்விகள்';

  @override
  String get helpSupportContactSupportButton => 'சப்போர்ட்டை தொடர்பு கொள்ளவும்';

  @override
  String get helpSupportFaqQ1 => 'கிக் எப்படி போஸ்ட் செய்வது?';

  @override
  String get helpSupportFaqA1 =>
      'Feed தாவலுக்குச் சென்று + பொத்தானைத் தட்டவும், அல்லது கிக் பிரிவைத் திறந்து \"போஸ்ட் a கிக்\" என்பதைத் தட்டவும். விவரங்களை நிரப்பி வெளியிடவும்.';

  @override
  String get helpSupportFaqQ2 => 'எந்த கட்டண முறைகள் ஆதரிக்கப்படுகின்றன?';

  @override
  String get helpSupportFaqA2 =>
      'நாங்கள் கார்டு, UPI மற்றும் டிஜிட்டல் வாலெட் வழி கட்டணத்தை ஏற்கிறோம். அமைப்புகளிலிருந்து கட்டண முறைகளைச் சேர்க்கவும் அல்லது மாற்றவும் முடியும்.';

  @override
  String get helpSupportFaqQ3 => 'என் கணக்கை எப்படி சரிபார்ப்பது?';

  @override
  String get helpSupportFaqA3 =>
      'உங்கள் profile ஐ முடித்து, ஃபோன் எண்ணைச் சேர்க்கவும். உங்கள் அடையாளத்தைச் சரிபார்க்க நாங்கள் சரிபார்ப்பு code அல்லது இணைப்பை அனுப்பலாம்.';

  @override
  String get helpSupportFaqQ4 =>
      'நான் ஹையர் செய்த சேவையை ரத்து செய்ய முடியுமா?';

  @override
  String get helpSupportFaqA4 =>
      'ஆம். பணி தொடங்கும் முன் கிக் அல்லது குவோட் details ஐத் திறந்து, \"ரத்துசெய்\" என்பதைப் பயன்படுத்தவும். பணத்தைத் திரும்பப்பெறுதல் எங்கள் ரத்துசெய்தல் கொள்கையைப் பின்பற்றுகிறது.';

  @override
  String get reportProblemIssueTitleLabel => 'சிக்கலின் தலைப்பு';

  @override
  String get reportProblemIssueTitleHint =>
      'எ.கா. கிக் வீடியோவைப் பதிவேற்ற முடியவில்லை';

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
  String get reportProblemUploadMoreButtonTitle =>
      'மேலும் படங்கள் அல்லது வீடியோக்களைச் சேர்க்கவும்';

  @override
  String reportProblemAttachmentsSelected(int current, int max) {
    return '$current/$max தேர்ந்தெடுக்கப்பட்டது';
  }

  @override
  String get reportProblemVideoAttachment => 'வீடியோ இணைப்பு';

  @override
  String get reportProblemImageAttachment => 'பட இணைப்பு';

  @override
  String get reportProblemUploadButtonSubtitle =>
      'அதிகபட்சம் 3 கோப்புகள் (ஒவ்வொன்றும் 100MB வரை)';

  @override
  String get reportProblemSubmitButton => 'சமர்ப்பிக்கவும்';

  @override
  String get customerReviews => 'வாடிக்கையாளர் ரிவ்யூ';

  @override
  String get gigDetailsAccept => 'ஏற்றுக்கொள்';

  @override
  String get gigQuoteUnavailable => 'குவோட் (Unavailable)';

  @override
  String get gigViewQuote => 'VIEW குவோட்';

  @override
  String get gigQuoteAction => 'குவோட்';

  @override
  String get selectedDate => 'தேர்ந்தெடுக்கப்பட்ட தேதி';

  @override
  String get myQuotesTitle => 'எனது குவோட்';

  @override
  String get quotesFilterAll => 'அனைத்தும்';

  @override
  String get quotesFilterHired => 'பணியமர்த்தப்பட்டார்';

  @override
  String get quotesFilterPending => 'நிலுவையில் உள்ளது';

  @override
  String get quotesFilterRejected => 'நிராகரிக்கப்பட்டது';

  @override
  String get quotesNoQuotes => 'இதுவரை குவோட் இல்லை.';

  @override
  String get quotesCancelConfirmTitle => 'இதை ரத்துசெய்யவா குவோட்?';

  @override
  String get quotesCancelConfirmMessage =>
      'இதை குவோட் ரத்துசெய்ய விரும்புகிறீர்களா? இந்தச் செயலைச் செயல்தவிர்க்க முடியாது.';

  @override
  String get quotesKeepQuote => 'குவோட் வைத்திரு';

  @override
  String get quotesConfirmCancel => 'ரத்து செய்வதை உறுதிப்படுத்தவும்';

  @override
  String get quotesCancelSuccess => 'குவோட் வெற்றிகரமாக ரத்து செய்யப்பட்டது';

  @override
  String get quotesCancelError => 'Fai ரத்து செய்ய வழிவகுத்தது குவோட்';

  @override
  String get quotesViewDetails => 'Details ஐக் காண்க';

  @override
  String get quotesCancelling => 'ரத்து செய்யப்படுகிறது...';

  @override
  String get quotesCancelQuote => 'ரத்துசெய் குவோட்';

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
  String get quoteDetailsYourAmount => 'உங்கள் குவோட் தொகை';

  @override
  String get quoteDetailsGigDescription => 'கிக் விளக்கம்';

  @override
  String quoteDetailsSubmittedAt(String time) {
    return '$time முன்பு சமர்ப்பிக்கப்பட்டது';
  }

  @override
  String get quoteDetailsRejectedMessage =>
      'இந்த குவோட் நிராகரிக்கப்பட்டது. மற்ற கிக் ஐ ஆராய்ந்து, தொடர்ந்து விண்ணப்பிக்கவும்.';

  @override
  String get quoteDetailsChatWithClient => 'கிளையண்டுடன் சாட்';

  @override
  String get gigDetailTitle => 'கிக்';

  @override
  String get quotesSectionTitle => 'குவோட்';

  @override
  String get couldNotLoadQuotes => 'குவோட் ஐ ஏற்ற முடியவில்லை';

  @override
  String get quoteAcceptedMessage =>
      'குவோட் ஷார்ட்லிஸ்ட் ஆனது. சாட்டில் விவரங்களை உறுதிசெய்யுங்கள்.';

  @override
  String get quoteRejectedMessage => 'குவோட் நிராகரிக்கப்பட்டது';

  @override
  String get failedToAcceptQuote => 'Faiஏற்கப்பட்டது குவோட்';

  @override
  String get failedToRejectQuote => 'குவோட் புதுப்பிக்க முடியவில்லை';

  @override
  String get hiredSuccessMessage =>
      'பணியமர்த்தப்பட்டார்! உரையாடலில் நீங்கள் சாட் முடியும்.';

  @override
  String get failedToHire => 'Fai பணியமர்த்தப்பட்டது';

  @override
  String get quoterLabel => 'புரோ';

  @override
  String get chatAction => 'சாட்';

  @override
  String get gigNotFound => 'கிக் கிடைக்கவில்லை';

  @override
  String gigQuoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count குவோட்',
      one: '1 குவோட்',
    );
    return '$_temp0';
  }

  @override
  String get gigPostedByYou =>
      'நீங்கள் போஸ்ட் இதை கிக் செய்தீர்கள். கிக் detail இலிருந்து குவோட் ஐக் காண்க.';

  @override
  String get gigQuotedingClosed => 'இந்த gigக்கு குவோட்டிங் மூடப்பட்டுள்ளது.';

  @override
  String get quoteAlreadyPlacedNotice =>
      'நீங்கள் ஏற்கனவே இந்த கிக்கில் ஒரு குவோட் வழங்கியுள்ளீர்கள்.';

  @override
  String quotesLeftToday(int count) {
    return 'குவோட் இன்று வெளியேறியது: $count';
  }

  @override
  String get noQuotesLeftToday =>
      'இன்று உங்களிடம் குவோட் எதுவும் இல்லை. நாளை again முயற்சிக்கவும்.';

  @override
  String get quoteAmountLabel => 'தொகை (INR)';

  @override
  String get quotePitchLabel => 'பிட்ச் (விருப்பமானது)';

  @override
  String get submitQuoteAction => 'குவோட் சமர்ப்பி';

  @override
  String get enterValidAmount => 'சரியான தொகையை உள்ளிடவும்';

  @override
  String get pitchTooLong => 'பிட்ச் மிகவும் நீளமாக உள்ளது';

  @override
  String get quoteQueuedOffline =>
      'ஆன்லைனில் இருக்கும்போது குவோட் வைக்கப்படும்';

  @override
  String get quotePlacedSuccess => 'குவோட் வெற்றிகரமாக வைக்கப்பட்டது';

  @override
  String get quoteSourceUnavailable =>
      'மூல வீடியோ unavailable. இந்த கிக் இனி குவோட் ஐ ஏற்க முடியாது.';

  @override
  String get quotePlaceError => 'Faiஇடத்திற்கு குவோட் வழிவகுத்தது';

  @override
  String get quotesQuotaUnavailable => 'ஒதுக்கீடு unavailable';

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
  String get gigLabel => 'கிக்';

  @override
  String quoteCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count குவோட்',
      one: '1 குவோட்',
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
  String get editPostLabel => 'திருத்து போஸ்ட்';

  @override
  String get deletePostLabel => 'நீக்கு';

  @override
  String get deleteVideoTitle => 'வீடியோவை நீக்கு';

  @override
  String get deleteVideoConfirmation =>
      'நிச்சயமாக இந்த வீடியோவை நீக்க விரும்புகிறீர்களா? இந்தச் செயலை மாற்ற முடியாது.';

  @override
  String get notInterestedInPost => 'இதில் ஆர்வம் இல்லை போஸ்ட்';

  @override
  String get reportLabel => 'புகார்';

  @override
  String get interestedInPost => 'இதில் ஆர்வம் போஸ்ட்';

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
  String get searchHint => 'தேடு';

  @override
  String get copyLinkLabel => 'லிங்க் காப்பி செய்க';

  @override
  String get whatsappLabel => 'வாட்ஸ்அப்';

  @override
  String get smsLabel => 'SMS';

  @override
  String get facebookLabel => 'Facebook';

  @override
  String get threadsLabel => 'நூல்கள்';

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
      other: '$count replies',
      one: '1 reply',
    );
    return 'View $_temp0';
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
  String get alertsFilterQuotes => 'குவோட்';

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
  String get alertTitleNewMessage => 'புதிய Message';

  @override
  String get alertTitleVideoReady => 'வீடியோ தயார்';

  @override
  String get alertTitleMilestone => 'மைல்கல்';

  @override
  String get alertTitleAlert => 'எச்சரிக்கை';

  @override
  String get alertTitleQuoteAlert => 'குவோட் எச்சரிக்கை';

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
    return '$actor ஒரு குவோட் ஐ அனுப்பினார்.';
  }

  @override
  String get alertQuoteSubtitleFallback =>
      'யாரோ ஒருவர் குவோட் ஐ அனுப்பியுள்ளார்.';

  @override
  String get alertQuoteOutcomeAccepted => 'உங்கள் குவோட் ஏற்றுக்கொள்ளப்பட்டது.';

  @override
  String get alertQuoteOutcomeRejected => 'உங்கள் குவோட் நிராகரிக்கப்பட்டது.';

  @override
  String get alertQuoteQuotaRefunded =>
      'உங்கள் குவோட் ஒதுக்கீடு திருப்பியளிக்கப்பட்டது.';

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
  String get alertTailSentAQuote => 'குவோட் அனுப்பப்பட்டது.';

  @override
  String get alertTailSharedYourVideo => 'உங்கள் வீடியோவைப் பகிர்ந்தார்';

  @override
  String get alertQuoteAccepted => 'ஏற்கப்பட்டது';

  @override
  String get alertQuoteCompleted => 'முடிந்தது';

  @override
  String get alertActionAccept => 'ஏற்க';

  @override
  String get alertActionDeny => 'மறுக்க';

  @override
  String get alertActionChat => 'சாட்';

  @override
  String get alertActionOpen => 'திறக்க';

  @override
  String get alertActionView => 'பார்க்க';

  @override
  String get alertActionProfile => 'Profile';

  @override
  String get alertActionDefault => 'செயல்';

  @override
  String get alertActionMessage => 'Message';

  @override
  String get alertActionFollowBack => 'பின்தொடரவும்';

  @override
  String get viewQuoteTitle => 'பார்க்க குவோட்';

  @override
  String get viewQuoteQuotedPrice => 'குவோட் செய்யப்பட்ட விலை';

  @override
  String get viewQuoteWithdrawn => 'திரும்பப் பெறப்பட்டது';

  @override
  String get chatUnknownUser => 'அறியப்படாதவர்';

  @override
  String get chatPeerUnknown => 'சாட்';

  @override
  String get chatPeerLoadFailed => 'profile ஐ ஏற்ற முடியவில்லை';

  @override
  String get chatPeerOnline => 'ஆன்லைன்';

  @override
  String chatPeerLastSeen(String time) {
    return 'கடைசியாக பார்த்தது $time';
  }

  @override
  String get searchGigsPeopleOrServices =>
      'கிக், நபர்கள் அல்லது சேவைகளைத் தேடுங்கள்...';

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
      'அருகிலுள்ள ஆன்-சைட் கிக் மற்றும் சிறந்த உள்ளூர் பரிந்துரைகளைத் திறக்க, இருப்பிட அணுகலை இயக்கவும்.';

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
    return '$count போஸ்ட்';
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
  String get tryAgain => 'Again ஐ முயற்சிக்கவும்';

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
      'ViHi, messages, குவோட் மற்றும் உங்களுக்கு முக்கியமான செயல்பாடுகளைப் பற்றிய அறிவிப்புகளைப் பயன்படுத்துகிறது.';

  @override
  String get permissionNotificationPrimerFooter =>
      'தனியுரிமை முதலில்: இதை நீங்கள் எப்போது வேண்டுமானாலும் அமைப்புகளில் மாற்றலாம்.';

  @override
  String get permissionMicrophonePrimerMessage =>
      'நீங்கள் குரல்வழிகள் அல்லது வீடியோக்களை ஒலியுடன் பதிவு செய்யும் போது ViHi உங்கள் மைக்ரோஃபோனைப் பயன்படுத்துகிறது.';

  @override
  String get permissionMicrophonePrimerFooter =>
      'தனியுரிமை முதலில்: நீங்கள் பதிவு செய்யத் தேர்வு செய்தால் மட்டுமே ஒலி பதிவு செய்யப்படும்.';

  @override
  String get permissionPhotosPrimerMessage =>
      'ViHi உங்கள் புகைப்பட நூலகத்தைப் பயன்படுத்துகிறது, எனவே நீங்கள் உள்ளடக்கத்தைப் பகிர அல்லது புதுப்பிக்கத் தேர்ந்தெடுக்கும்போது புகைப்படங்களையும் வீடியோக்களையும் உலாவலாம்.';

  @override
  String get permissionCameraPrimerMessage =>
      'ViHi உங்கள் கேமராவைப் பயன்படுத்துகிறது, எனவே நீங்கள் உள்ளடக்கத்தை உருவாக்கத் தேர்வுசெய்யும்போது புகைப்படங்களையும் வீடியோக்களையும் எடுக்கலாம்.';

  @override
  String get permissionLocationTitle => 'இருப்பிட அணுகல்';

  @override
  String get permissionLocationPrimerMessage =>
      'ViHi உங்கள் இருப்பிடத்தைப் பயன்படுத்தி postsஐக் குறியிடவும், அருகிலுள்ள பொருத்தங்களை மேம்படுத்தவும், இருப்பிட அடிப்படையிலான அம்சங்களை நீங்கள் பயன்படுத்தும் போது ஆதரிக்கவும்.';

  @override
  String get permissionMicrophoneBlockedTitle =>
      'மைக்ரோஃபோன் முடக்கப்பட்டுள்ளது';

  @override
  String get permissionMicrophoneBlockedMessage =>
      'மைக்ரோஃபோன் அணுகல் முடக்கப்பட்டுள்ளது. அமைப்புகளைத் திறந்து, ViHiக்கு மைக்ரோஃபோனை அனுமதித்து, ஆடியோவைப் பதிவுசெய்ய இங்கே திரும்பவும்.';

  @override
  String get permissionMicrophoneRequired =>
      'ஒலியை பதிவு செய்ய மைக்ரோஃபோன் அணுகல் அவசியம்.';

  @override
  String get mediaPickerPermissionMessage =>
      'ViHi உங்கள் புகைப்பட நூலகத்தைப் பயன்படுத்துகிறது, எனவே நீங்கள் புகைப்படங்களையும் வீடியோக்களையும் உலாவலாம்.';

  @override
  String get mediaPickerPermissionBlockedMessage =>
      'புகைப்பட அணுகல் முடக்கப்பட்டுள்ளது. அமைப்புகளைத் திறந்து, ViHiக்கான புகைப்படங்களை அனுமதிக்கவும், பின்னர் உங்கள் நூலகத்தை உலாவ இங்கே திரும்பவும்.';

  @override
  String get mediaPickerNoAlbumsFound => 'ஆல்பங்கள் எதுவும் கிடைக்கவில்லை.';

  @override
  String get cameraScreenPermissionMessage =>
      'ViHi உங்கள் கேமராவைப் பயன்படுத்துகிறது, எனவே நீங்கள் ViHi இல் புகைப்படங்களையும் வீடியோக்களையும் எடுக்கலாம்.';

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
      'போஸ்ட் ஐ உருவாக்க மற்றும் AI பகுப்பாய்வை இயக்க இருப்பிட அணுகல் தேவை.';

  @override
  String get createPostInProgressMessage => 'தற்போதைய போஸ்ட் முடிக்க wait.';

  @override
  String get createPostDialogTitle => 'நீங்கள் என்ன விரும்புகிறீர்கள்\nபோஸ்ட்?';

  @override
  String get createPostNormalOptionTitle => 'வீடியோவைப் பகிரவும்';

  @override
  String get createPostNormalOptionSubtitle =>
      'புதுப்பிப்பு, வேலை மாதிரி, குறிப்பு அல்லது சாதாரண வீடியோவை போஸ்ட் செய்யுங்கள்.';

  @override
  String get createPostGigOptionTitle => 'கிக்கை போஸ்ட் செய்யுங்கள்';

  @override
  String get createPostGigOptionSubtitle =>
      'செய்ய வேண்டிய வேலையை காட்டுங்கள், அருகிலுள்ள புரோ குவோட் அனுப்பலாம்.';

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
  String get alertGenericSentAQuote => 'யாரோ ஒருவர் குவோட் ஐ அனுப்பியுள்ளார்.';

  @override
  String get alertGenericSharedYourVideo => 'உங்கள் வீடியோ பகிரப்பட்டது';

  @override
  String chatBlockTitle(String username) {
    return '$username ஐ தடுக்கவா?';
  }

  @override
  String get chatBlockDescription =>
      'அவர்களால் message உங்களை அழைக்கவோ, உங்களை அழைக்கவோ அல்லது உங்கள் profileஐ சாட் இல் கண்டறியவோ முடியாது.';

  @override
  String get chatAlsoReportLabel => 'இதையும் புகாரளிக்கவும்';

  @override
  String get chatAlsoReportMessage =>
      'எங்கள் குழு ரிவ்யூ இந்தக் கணக்கைச் செய்ய ஒரு அறிக்கையை அனுப்பவும்.';

  @override
  String chatAlsoBlockLabel(String username) {
    return '$username ஐயும் தடுக்கவும்';
  }

  @override
  String get chatAlsoBlockMessage =>
      'ain ViHi இல் அவர்களால் உங்களைத் தொடர்பு கொள்ள முடியாது.';

  @override
  String get chatReportAndBlock => 'புகாரளித்து தடுக்கவும்';

  @override
  String get chatBlockRestrictedByWorkflow =>
      'உங்களுக்கிடையில் கிக் பணியமர்த்தப்பட்டவர் செயலில் இருக்கும்போது இந்தப் பயனரை உங்களால் தடுக்க முடியாது.';

  @override
  String get seeOriginal => 'அசல் பார்க்கவும்';

  @override
  String get seeTranslated => 'மொழிபெயர்க்கப்பட்டது பார்க்கவும்';

  @override
  String get identityVerificationTitle => 'அடையாள சரிபார்ப்பு';

  @override
  String get verificationStatusVerified => 'சரிபார்க்கப்பட்டது';

  @override
  String get verificationStatusFailed => 'Fai தலைமையில்';

  @override
  String get verificationStatusInProgress => 'நடந்து கொண்டிருக்கிறது';

  @override
  String get verificationStatusReviewing => 'Reviewing';

  @override
  String get verificationStatusExpired => 'காலாவதியானது';

  @override
  String get verificationStatusRevoked => 'ரத்து செய்யப்பட்டது';

  @override
  String get verificationStatusNotStarted => 'தொடங்கவில்லை';

  @override
  String get verificationStatusPreparing => 'தயாராகிறது';

  @override
  String get verificationStatusReady => 'தயார்';

  @override
  String get verificationStatusCheckingResult => 'முடிவைச் சரிபார்க்கிறது';

  @override
  String get verificationStatusChecking => 'சரிபார்க்கிறது';

  @override
  String get verificationStatusDigiLocker => 'DigiLocker';

  @override
  String get verifyNow => 'இப்போது சரிபார்க்கவும்';

  @override
  String get agreeAndStart => 'ஒப்புக்கொண்டு தொடங்குங்கள்';

  @override
  String get verificationCancelled => 'சரிபார்ப்பு ரத்து செய்யப்பட்டது.';

  @override
  String get verificationTimedOut =>
      'சரியான நேரத்தில் சரிபார்ப்பு முடிவடையவில்லை. உங்கள் இணைப்பைச் சரிபார்த்து, again முயற்சிக்கவும்.';

  @override
  String get verificationFailedTitle => 'சரிபார்ப்பு failed';

  @override
  String get identitySelfieVerificationTitle => 'செல்ஃபி சரிபார்ப்பு';

  @override
  String get identitySelfieVerificationSubtitle =>
      'குவோட் ஐ வைப்பதற்கு முன் விரைவான வீடியோ சோதனை.';

  @override
  String get identityRetryAfterCooldown =>
      'கூல்டவுனுக்குப் பிறகு again ஐ முயற்சிக்கவும்.';

  @override
  String get identityVerifySelfie => 'செல்ஃபியை சரிபார்க்கவும்';

  @override
  String get identityAadhaarVerificationTitle => 'Aadhaar சரிபார்ப்பு';

  @override
  String get identityCompleteSelfieFirst =>
      'முதலில் செல்ஃபி சரிபார்ப்பை முடிக்கவும்.';

  @override
  String get identityAadhaarRequiredNowSubtitle =>
      'குவோட்டிங் ஐ பாதுகாப்பாக வைத்திருக்க இப்போது தேவை.';

  @override
  String get identityAadhaarLaterSubtitle =>
      'உங்கள் நிறைவு-கிக் மைல்கல்லுக்குப் பிறகு பாதுகாப்பான DigiLocker சரிபார்க்கவும்.';

  @override
  String get identityVerifyAadhaar => 'சரிபார்க்கவும் Aadhaar';

  @override
  String get identityRequiredBadge => 'தேவை';

  @override
  String get identityOverviewVerifiedTitle => 'சரிபார்க்கப்பட்டு தயாராக உள்ளது';

  @override
  String get identityOverviewSelfieTitle => 'quoteக்கு தயார்';

  @override
  String get identityOverviewRequiredTitle =>
      'குவோட்டிங் ஐ தொடங்க சரிபார்க்கவும்';

  @override
  String get identityOverviewVerifiedMessage =>
      'உங்கள் அடையாளச் சரிபார்ப்பு முடிந்தது. உங்கள் profile சரிபார்க்கப்பட்ட பேட்ஜைக் காட்ட முடியும்.';

  @override
  String get identityOverviewSelfieMessage =>
      'நீங்கள் இப்போது குவோட் ஐ வைக்கலாம். கிக் மைல்கல் முடிந்த பிறகு Aadhaar சரிபார்ப்பு தேவை.';

  @override
  String get identityOverviewRequiredMessage =>
      'உங்கள் முதல் குவோட் ஐ வைப்பதற்கு முன் விரைவான செல்ஃபி சரிபார்ப்பை முடிக்கவும்.';

  @override
  String get identityOverviewAadhaarProcessingTitle =>
      'Aadhaar சரிபார்ப்பு செயலில் உள்ளது';

  @override
  String get identityOverviewAadhaarProcessingMessage =>
      'உங்கள் Aadhaar சரிபார்ப்பு முடிவை நாங்கள் சரிபார்க்கிறோம்.';

  @override
  String get identityOverviewAadhaarFailedTitle => 'Aadhaar சரிபார்ப்பு failed';

  @override
  String get identityOverviewAadhaarFailedMessage =>
      'குவோட்டிங் தொடர, Aadhaar சரிபார்ப்பை again முயற்சிக்கவும்.';

  @override
  String get identityOverviewAadhaarRequiredTitle => 'Aadhaar சரிபார்ப்பு தேவை';

  @override
  String get identityOverviewAadhaarRequiredMessage =>
      'குவோட்டிங் ஐ வைத்திருக்க Aadhaar சரிபார்ப்பை முடிக்கவும்.';

  @override
  String get identityOverviewSelfieProcessingTitle =>
      'செல்ஃபி சரிபார்ப்பு நடைபெறுகிறது';

  @override
  String get identityOverviewSelfieProcessingMessage =>
      'உங்கள் செல்ஃபி சரிபார்ப்பு முடிவை நாங்கள் சரிபார்க்கிறோம்.';

  @override
  String get identityOverviewSelfieCooldownTitle =>
      'செல்ஃபி மீண்டும் முயற்சிக்கவும்';

  @override
  String get identityOverviewSelfieCooldownMessage =>
      'செல்ஃபி சரிபார்ப்பை முயற்சிக்கும் முன் wait again.';

  @override
  String get identityOverviewSelfieFailedTitle => 'செல்ஃபி சரிபார்ப்பு failed';

  @override
  String get identityOverviewSelfieFailedMessage =>
      'தொடர செல்ஃபி சரிபார்ப்பை again முயற்சிக்கவும்.';

  @override
  String get identitySelfieVerifiedSubtitle => 'செல்ஃபி சரிபார்ப்பு முடிந்தது.';

  @override
  String get identitySelfieCheckingSubtitle =>
      'உங்கள் செல்ஃபி சரிபார்ப்பைச் சரிபார்க்கிறது.';

  @override
  String get identitySelfieCooldownSubtitle =>
      'கூல்டவுனுக்குப் பிறகு செல்ஃபி சரிபார்ப்பை மீண்டும் முயற்சிக்கலாம்.';

  @override
  String get identitySelfieFailedSubtitle =>
      'செல்ஃபி சரிபார்ப்புக்கு மற்றொரு முயற்சி தேவை.';

  @override
  String get identityAadhaarVerifiedSubtitle =>
      'Aadhaar சரிபார்ப்பு முடிந்தது.';

  @override
  String get identityAadhaarCheckingSubtitle =>
      'உங்கள் Aadhaar சரிபார்ப்பைச் சரிபார்க்கிறது.';

  @override
  String get identityAadhaarFailedSubtitle =>
      'Aadhaar சரிபார்ப்புக்கு மற்றொரு முயற்சி தேவை.';

  @override
  String get identityAadhaarLockedSubtitle =>
      'Aadhaarக்கு முன் செல்ஃபி சரிபார்ப்பை முடிக்கவும்.';

  @override
  String get identityAadhaarMilestoneTitle => 'Aadhaar மைல்கல்';

  @override
  String get identityAadhaarMilestoneVerified => 'Aadhaar சரிபார்க்கப்பட்டது';

  @override
  String get identityAadhaarMilestoneRequiredNow => 'Aadhaar இப்போது தேவை';

  @override
  String get identityAadhaarMilestoneNoGigs => 'கிக் இன்னும் முடிக்கப்படவில்லை';

  @override
  String identityAadhaarMilestoneProgress(int completed, int total) {
    return '$completed / $total கிக் முடிந்தது';
  }

  @override
  String get identityAadhaarMilestoneVerifiedDescription =>
      'உங்கள் Aadhaar சரிபார்ப்பு முடிந்தது.';

  @override
  String get identityAadhaarMilestoneRequiredDescription =>
      'தொடர Aadhaar ஐச் சரிபார்க்கவும் குவோட்டிங்.';

  @override
  String get identityAadhaarMilestoneOneRemaining =>
      'Aadhaar க்கு முன் கிக் இன்னும் 1 நிறைவு செய்யப்பட வேண்டும்.';

  @override
  String identityAadhaarMilestoneDescription(int count) {
    return '$count முடிந்ததும் கிக், குவோட்டிங் ஐ வைத்திருக்க Aadhaar சரிபார்ப்பு தேவை.';
  }

  @override
  String get selfieHeroSubtitle =>
      'ஒரு சிறிய செல்ஃபி வீடியோ குவோட்டிங் நபர் உண்மையானவர் என்பதை உறுதிப்படுத்துகிறது.';

  @override
  String get selfieStageCheckingVideo => 'வீடியோவைச் சரிபார்க்கிறது';

  @override
  String get selfieProcessingAsyncMessage =>
      'உங்கள் செல்ஃபி சரிபார்ப்பை நாங்கள் செயல்படுத்தும் போது நீங்கள் இந்தத் திரையை விட்டு வெளியேறலாம்.';

  @override
  String get selfieStageUploadingSecurely => 'பாதுகாப்பாக பதிவேற்றுகிறது';

  @override
  String get selfieStageRecordingChallenge => 'செல்ஃபி பதிவு';

  @override
  String get selfieStageCheckingFace => 'முகத்தை சரிபார்க்கிறது';

  @override
  String get selfieStageRequiredBeforeQuoting => 'quotingக்கு முன் தேவை';

  @override
  String get selfiePreparingTitle => 'சரிபார்ப்பைத் தயாரிக்கிறது';

  @override
  String get selfiePreparingMessage =>
      'அனுமதிகள், இருப்பிடம் மற்றும் பாதுகாப்பான பதிவேற்ற இலக்குகளை சரிபார்க்கிறது.';

  @override
  String get selfieCheckingFaceMessage =>
      'நாங்கள் ரெக்கார்டிங்கைத் தயாரிக்கும் போது உங்கள் முகம் தெளிவாகத் தெரியும்படி வைக்கவும்.';

  @override
  String selfieUploadingMessage(int percent) {
    return 'செல்ஃபி கலைப் பொருட்களை பதிவேற்றுகிறது. $percent%';
  }

  @override
  String selfieProcessingMessage(int attempt) {
    return 'AI சரிபார்ப்பு உங்கள் செல்ஃபி வீடியோவைச் சரிபார்க்கிறது. முயற்சி $attempt.';
  }

  @override
  String get selfieVerifiedTitle => 'செல்ஃபி சரிபார்க்கப்பட்டது';

  @override
  String get selfieVerifiedMessage =>
      'செல்ஃபி சரிபார்ப்பு தேவைப்படும் கிக் இல் இப்போது குவோட் செய்யலாம்.';

  @override
  String get selfieFailedMessage =>
      'செல்ஃபி செக் பண்ணவில்லை. again ஐ சிறந்த வெளிச்சத்தில் பதிவு செய்யவும்.';

  @override
  String get selfieRecordVideo => 'செல்ஃபி வீடியோவை பதிவு செய்யவும்';

  @override
  String get selfieKeepFaceCentered => 'உங்கள் முகத்தை மையமாக வைத்திருங்கள்';

  @override
  String get selfieCameraPermissionRequired =>
      'செல்ஃபி சரிபார்ப்புக்கு கேமரா அனுமதி தேவை.';

  @override
  String get selfieCouldNotStart => 'செல்ஃபி சரிபார்ப்பைத் தொடங்க முடியவில்லை.';

  @override
  String get selfieLocationPermissionRequired =>
      'செல்ஃபி சரிபார்ப்புக்கு இருப்பிட அனுமதி தேவை.';

  @override
  String get selfieNoCameraAvailable =>
      'இந்தச் சாதனத்தில் available கேமரா எதுவும் இல்லை.';

  @override
  String get selfieOneFaceRequired =>
      'தயவு செய்து ஒரு முகம் தெளிவாகத் தெரியும்படி வைத்து, again முயற்சிக்கவும்.';

  @override
  String get selfieVideoTooShort =>
      'செல்ஃபி வீடியோ மிகவும் சிறியதாக இருந்தது. again ஐ முயற்சிக்கவும்.';

  @override
  String get selfieRecordingInterrupted =>
      'பதிவு தடைபட்டது. again ஐ முயற்சிக்கவும்.';

  @override
  String get selfieVideoNotRecorded =>
      'செல்ஃபி வீடியோவை பதிவு செய்ய முடியவில்லை.';

  @override
  String get selfieVideoUploadTargetMissing =>
      'செல்ஃபி வீடியோ பதிவேற்ற இலக்கு இல்லை.';

  @override
  String get selfieImageUploadFailed => 'படப் பதிவேற்றம் failed.';

  @override
  String get selfieVideoUploadFailed => 'வீடியோ பதிவேற்றம் failed.';

  @override
  String get selfieCouldNotSubmit =>
      'செல்ஃபி சரிபார்ப்பைச் சமர்ப்பிக்க முடியவில்லை.';

  @override
  String get selfieChecklistFrontCamera => 'முன் கேமரா செல்ஃபி வீடியோ';

  @override
  String get selfieChecklistOneFace => 'நல்ல வெளிச்சத்தில் ஒரு தெளிவான முகம்';

  @override
  String get selfieChecklistLocation =>
      'முயற்சியின் மூலம் இடம் சேமிக்கப்பட்டது';

  @override
  String get selfieConsentText =>
      'ViHi அடையாளச் சரிபார்ப்பிற்கான செல்ஃபி படம், செல்ஃபி வீடியோ, லோக்கல் ஃபேஸ் டிடெக்ஷன் டெலிமெட்ரி மற்றும் கேப்சர் லோகேஷனைப் பதிவுசெய்து பதிவேற்ற ஒப்புக்கொள்கிறேன்.';

  @override
  String get selfieRecordingAutoStops =>
      'பதிவு தானாக நிறுத்தப்படும் வரை உங்கள் முகத்தை மையமாக வைத்திருங்கள்.';

  @override
  String get selfieDuringRecordingTitle => 'பதிவின் போது';

  @override
  String get selfieStartVerification => 'சரிபார்ப்பைத் தொடங்கவும்';

  @override
  String get selfiePreparingCamera => 'கேமரா தயார்';

  @override
  String get selfieInstructionPositionFace =>
      'உங்கள் முகத்தை நிலைநிறுத்துங்கள்';

  @override
  String get selfieInstructionMoveCloser => 'Move நெருக்கமாக உள்ளது';

  @override
  String get selfieInstructionMoveFarther => 'Move தூரம்';

  @override
  String get selfieInstructionCenterFace => 'உங்கள் முகத்தை மையப்படுத்தவும்';

  @override
  String get selfieInstructionLookStraight => 'பார் straight';

  @override
  String get selfieInstructionHoldStill => 'அமைதியாக இருங்கள்';

  @override
  String get selfieInstructionBlinkOnce => 'ஒரு முறை கண் சிமிட்டவும்';

  @override
  String get selfieInstructionRecording => 'பதிவு செய்தல்';

  @override
  String get selfiePassiveIntroHelper =>
      'ஒரு தெளிவான முகத்தை வட்டத்திற்குள் வைக்கவும். உங்கள் முகம் உறுதியான பிறகு ஒரு சிறிய வீடியோவைப் பதிவு செய்வோம்.';

  @override
  String get selfiePassivePositioningHelper =>
      'ஒரு முகத்தை வட்டத்திற்குள் நல்ல வெளிச்சத்தில் வைக்கவும்.';

  @override
  String get selfiePassiveRecordingHelper =>
      'நாங்கள் ஒரு சிறிய வீடியோவை பதிவு செய்யும் போது கேமராவைப் பார்த்துக் கொண்டே இருங்கள்.';

  @override
  String get selfieUploadingHelper =>
      'உங்கள் செல்ஃபி வீடியோ மற்றும் புகைப்படத்தை பாதுகாப்பாக பதிவேற்றுகிறது.';

  @override
  String get selfiePositioningTimedOut =>
      'சரியான நேரத்தில் தெளிவான முகத்தைப் பெற முடியவில்லை. again நல்ல வெளிச்சத்தில் முயற்சிக்கவும்.';

  @override
  String get selfieMultipleFacesRestart =>
      'ஒரு முகம் மட்டுமே சட்டத்தில் இருக்க முடியும். again தொடங்குகிறது.';

  @override
  String get selfieFramingLostRestart =>
      'உங்கள் முகம் mov சட்டத்திற்கு வெளியே உள்ளது. again தொடங்குகிறது.';

  @override
  String get selfiePassiveCheckFailed =>
      'உயிர்வாழ்வதை எங்களால் உறுதிப்படுத்த முடியவில்லை. again ஐ முயற்சிக்கவும்.';

  @override
  String get selfieImageNotCaptured => 'செல்ஃபி புகைப்படம் எடுக்க முடியவில்லை.';

  @override
  String get selfieImageUploadTargetMissing =>
      'செல்ஃபி புகைப்படப் பதிவேற்ற இலக்கு இல்லை.';

  @override
  String get selfiePreviewTitle => 'உள்ளூர் பிடிப்பு preview';

  @override
  String get selfiePreviewHelper =>
      'ரிவ்யூ சர்வர் பதிவேற்றம் இயக்கப்படும் முன் பதிவுசெய்யப்பட்ட கிளிப் மற்றும் டெலிமெட்ரி.';

  @override
  String get selfiePreviewLocalOnly =>
      'தற்காலிக சோதனை முறை: எதுவும் பதிவேற்றப்படவில்லை அல்லது சமர்ப்பிக்கப்படவில்லை.';

  @override
  String get selfiePreviewMetadataTitle => 'மெட்டாடேட்டாவைப் பிடிக்கவும்';

  @override
  String get selfiePreviewLocalPass => 'உள்ளூர் பாஸ்';

  @override
  String get selfiePreviewVideoFile => 'வீடியோ';

  @override
  String get selfiePreviewStillFile => 'புகைப்படம்';

  @override
  String get selfiePreviewRetake => 'பதிவு again';

  @override
  String get selfiePreviewYes => 'ஆம்';

  @override
  String get selfiePreviewNo => 'இல்லை';

  @override
  String get governmentIdHeroSubtitle =>
      'அரசு ID சரிபார்ப்புத் திறப்பு கிக் முடிந்த பிறகும் குவோட்டிங் தொடர்ந்தது.';

  @override
  String get aadhaarStartingTitle => 'சரிபார்ப்பைத் தொடங்குகிறது';

  @override
  String get aadhaarStartingMessage =>
      'பாதுகாப்பான DigiLocker அமர்வை உருவாக்குகிறது.';

  @override
  String get aadhaarConfirmingTitle => 'டிஜியோவுடன் உறுதிப்படுத்துகிறது';

  @override
  String get aadhaarWaitingResult => 'இறுதி சரிபார்ப்பு முடிவுக்கு Waiting.';

  @override
  String get aadhaarStillCheckingResult =>
      'இறுதி முடிவை இன்னும் சரிபார்க்கிறது.';

  @override
  String get aadhaarVerifiedTitle => 'Aadhaar சரிபார்க்கப்பட்டது';

  @override
  String get aadhaarVerifiedMessage =>
      'உங்கள் profile இப்போது அரசாங்கத்திற்கு ID சரிபார்க்கப்பட்ட பேட்ஜைக் காட்ட முடியும்.';

  @override
  String get aadhaarFailedMessage =>
      'சரிபார்ப்பை முடிக்க முடியவில்லை. DigiLocker உடன் again ஐத் தொடங்கவும்.';

  @override
  String get aadhaarDigiLockerOnlyTitle => 'DigiLocker மட்டும்';

  @override
  String get aadhaarDigiLockerOnlySubtitle =>
      'Aadhaar உங்கள் DigiLocker கணக்கு மூலம் பெறப்பட்டது.';

  @override
  String get aadhaarLimitedStorageTitle => 'வரையறுக்கப்பட்ட சேமிப்பு';

  @override
  String get aadhaarLimitedStorageSubtitle =>
      'ViHi முடிவைச் சேமித்து, ID மெட்டாடேட்டாவைக் குறைக்கிறது.';

  @override
  String get aadhaarLocationCapturedTitle => 'இடம் கைப்பற்றப்பட்டது';

  @override
  String get aadhaarLocationCapturedSubtitle =>
      'இந்த சரிபார்ப்பு முயற்சியில் இருப்பிடம் இணைக்கப்பட்டுள்ளது.';

  @override
  String get aadhaarConsentText =>
      'டிஜியோவைப் பயன்படுத்தி எனது Aadhaar ஐ DigiLocker மூலம் சரிபார்க்க நான் ஒப்புக்கொள்கிறேன், மேலும் மோசடியைத் தடுப்பதற்காக சரிபார்ப்பு முடிவைச் சேமிக்கவும், ஆவண மெட்டாடேட்டாவைக் குறைக்கவும் ViHi ஐ அனுமதிக்கிறேன்.';

  @override
  String get aadhaarLoadingDigiLockerTitle => 'ஏற்றுகிறது DigiLocker';

  @override
  String get aadhaarLoadingDigiLockerMessage =>
      'பாதுகாப்பான சரிபார்ப்புத் திரையைத் திறக்கிறது.';

  @override
  String get aadhaarCompletedVerification => 'சரிபார்ப்பை முடித்தேன்';

  @override
  String get aadhaarCouldNotStart =>
      'Aadhaar சரிபார்ப்பைத் தொடங்க முடியவில்லை.';

  @override
  String get aadhaarDigiLockerLoadFailed =>
      'DigiLocker ஐ ஏற்ற முடியவில்லை. உங்கள் இணைப்பைச் சரிபார்த்து, again முயற்சிக்கவும்.';

  @override
  String get aadhaarLocationPermissionRequired =>
      'Aadhaar சரிபார்ப்புக்கு இருப்பிட அனுமதி தேவை.';

  @override
  String get aadhaarAttemptUnavailable =>
      'Aadhaar சரிபார்ப்பு முயற்சி unavailable.';

  @override
  String get aadhaarNotApproved => 'Aadhaar சரிபார்ப்பு அங்கீகரிக்கப்படவில்லை.';

  @override
  String get aadhaarCouldNotBeStarted =>
      'Aadhaar சரிபார்ப்பைத் தொடங்க முடியவில்லை.';

  @override
  String get profileGovernmentIdVerifiedTitle => 'அரசு ID சரிபார்க்கப்பட்டது';

  @override
  String get profileGovernmentIdVerifiedMessage =>
      'இந்த நபரின் அடையாளம் அரசாங்கத்தால் சரிபார்க்கப்பட்டது ID.';

  @override
  String get quoteAadhaarVerificationRequiredTitle =>
      'Aadhaar சரிபார்ப்பு தேவை';

  @override
  String get quoteSelfieVerificationRequiredTitle => 'செல்ஃபி சரிபார்ப்பு தேவை';

  @override
  String get quoteAadhaarVerificationRequiredMessage =>
      'குவோட்டிங் again க்கு முன் DigiLocker இலிருந்து Aadhaar சரிபார்ப்பை முடிக்கவும்.';

  @override
  String get quoteSelfieVerificationRequiredMessage =>
      'இந்த குவோட் ஐ வைப்பதற்கு முன் செல்ஃபி சரிபார்ப்பை முடிக்கவும்.';

  @override
  String get quoteSelfieVerificationPanelMessage =>
      'குவோட் ஐ வைப்பதற்கு முன் செல்ஃபி சரிபார்ப்பை முடிக்கவும்.';

  @override
  String get identityCouldNotLoadVerificationStatus =>
      'சரிபார்ப்பு நிலையை ஏற்ற முடியவில்லை.';

  @override
  String get verificationStatusUnavailable =>
      'சரிபார்ப்பு நிலை இன்னும் available ஆகவில்லை.';

  @override
  String get verificationFileUnavailable => 'சரிபார்ப்பு கோப்பு unavailable.';

  @override
  String get verificationFileTooLarge =>
      'சரிபார்ப்பு கோப்பு மிகவும் பெரியதாக உள்ளது. again ஐ முயற்சிக்கவும்.';

  @override
  String verificationUploadFailed(String statusCode) {
    return 'சரிபார்ப்பு பதிவேற்றம் failed ($statusCode).';
  }

  @override
  String get verificationUploadTimedOut =>
      'சரிபார்ப்பு பதிவேற்ற நேரம் முடிந்தது. again ஐ முயற்சிக்கவும்.';

  @override
  String get verificationResultUnavailable =>
      'சரிபார்ப்பு முடிவு இன்னும் available ஆகவில்லை.';

  @override
  String get selfieBackendOnlyRecordingHelper =>
      'நாங்கள் பதிவு செய்யும் போது கேமராவைப் பார்த்துக் கொண்டே இருங்கள். சர்வர் முழு வீடியோவையும் சரிபார்க்கும்.';

  @override
  String get selfiePreviewCaptureMode => 'பயன்முறை';

  @override
  String get selfiePreviewQuality => 'தரம்';

  @override
  String get selfiePreviewLocalCheck => 'உள்ளூர் சோதனை';

  @override
  String get selfieCaptureModeParallel => 'நேரடி சோதனை + சர்வர் ரிவ்யூ';

  @override
  String get selfieCaptureModeBackendOnly => 'சர்வர் ரிவ்யூ';

  @override
  String get selfieCaptureModeUnsupported => 'ஆதரிக்கப்படவில்லை';

  @override
  String get selfieLocalCheckPassed => 'தேர்ச்சி பெற்றார்';

  @override
  String get selfieLocalCheckNeedsServer => 'சேவையகம் தீர்மானிக்கிறது';

  @override
  String get deleteAccountMenuTitle => 'கணக்கை நீக்கு';

  @override
  String get showActivityStatusTitle => 'செயல்பாட்டு நிலையைக் காட்டு';

  @override
  String get showActivityStatusSubtitle =>
      'நீங்கள் ஆன்லைனில் இருக்கும்போது பரஸ்பர பின்தொடர்பவர்கள் மட்டுமே பார்க்க முடியும்.';

  @override
  String get termsPrivacyMenuTitle => 'விதிமுறைகள் & தனியுரிமைக் கொள்கை';

  @override
  String get noUserFound => 'பயனர் இல்லை';

  @override
  String get userNotFound => 'பயனர் கிடைக்கவில்லை';

  @override
  String get messageAction => 'Message';

  @override
  String get followBack => 'பின்தொடரவும்';

  @override
  String get requested => 'கோரப்பட்டது';

  @override
  String get profileReviewsTitle => 'ரிவ்யூ';

  @override
  String get profileReviewsLoadError => 'இப்போது ரிவ்யூ ஐ ஏற்ற முடியவில்லை.';

  @override
  String get profileNoReviewsTitle => 'இதுவரை ரிவ்யூ இல்லை';

  @override
  String get profileNoReviewsSubtitle =>
      'முடிக்கப்பட்ட கிக் ரிவ்யூ இங்கே தோன்றும்.';

  @override
  String get reviewFallbackMedia => 'பகிரப்பட்ட புகைப்படம்/வீடியோ feedback.';

  @override
  String get reviewFallbackRatingOnly => 'ஒரு ரேட்டிங் விட்டு.';

  @override
  String get reviewDeleteTitle => 'ரிவ்யூ ஐ நீக்கவா?';

  @override
  String get reviewDeletedMessage => 'ரிவ்யூ நீக்கப்பட்டது';

  @override
  String get reviewsLoadError => 'ரிவ்யூ ஐ ஏற்ற முடியவில்லை.';

  @override
  String get reviewsSortNewest => 'புதியது';

  @override
  String get reviewsSortOldest => 'பழமையானது';

  @override
  String get reviewAttachmentLimitReached => 'இணைப்பு வரம்பை அடைந்துவிட்டது';

  @override
  String get reviewUnsupportedAttachmentSingle =>
      'ஒரு இணைப்பைப் பயன்படுத்த முடியவில்லை. தயவுசெய்து JPG, PNG, WEBP, HEIC, MP4, MOV, அல்லது WEBM கோப்பைத் தேர்ந்தெடுக்கவும்.';

  @override
  String reviewUnsupportedAttachmentMultiple(int count) {
    return '$count இணைப்புகளைப் பயன்படுத்த முடியவில்லை. தயவுசெய்து JPG, PNG, WEBP, HEIC, MP4, MOV, அல்லது WEBM கோப்புகளைத் தேர்ந்தெடுக்கவும்.';
  }

  @override
  String get reviewSubmitFailed => 'Fai சமர்பிக்க வழிவகுத்தது ரிவ்யூ';

  @override
  String get reviewRateExperienceTitle => 'உங்கள் அனுபவத்தை மதிப்பிடுங்கள்';

  @override
  String get reviewEditTitle => 'உங்கள் ரிவ்யூ ஐ திருத்தவும்';

  @override
  String get reviewProfessionalFallback => 'தொழில்முறை';

  @override
  String get reviewExperiencePrompt => 'HOW WAS THE EXPERIENCE?';

  @override
  String get reviewSelectRatingSemantic => 'ரிவ்யூ ரேட்டிங் தேர்ந்தெடு';

  @override
  String get reviewWriteHint => 'ரிவ்யூ (விரும்பினால்) எழுதவும்...';

  @override
  String get reviewAddPhotosVideos => 'புகைப்படங்கள் / வீடியோக்களை சேர்க்கவும்';

  @override
  String get reviewSubmitAction => 'ரிவ்யூ சமர்ப்பி';

  @override
  String get reviewUpdateAction => 'புதுப்பிக்கவும் ரிவ்யூ';

  @override
  String get reviewEditAction => 'திருத்து ரிவ்யூ';

  @override
  String get reviewDeleteAction => 'ரிவ்யூ ஐ நீக்கு';

  @override
  String get reviewReportAction => 'அறிக்கை ரிவ்யூ';

  @override
  String get reviewEditedLabel => 'திருத்தப்பட்டது';

  @override
  String get readMore => 'மேலும் படிக்கவும்';

  @override
  String get showLess => 'குறைவாகக் காட்டு';

  @override
  String get helpful => 'உதவிகரமானது';

  @override
  String get notHelpful => 'உதவியாக இல்லை';

  @override
  String get searchCountryHint => 'நாடு தேடு...';

  @override
  String get searchCurrencyHint => 'நாணயத்தைத் தேடுங்கள்';

  @override
  String get noCurrenciesMatchSearch =>
      'உங்கள் தேடலுக்கு எந்த நாணயமும் பொருந்தவில்லை.';

  @override
  String get locationAccessTitle => 'இருப்பிட அணுகலை இயக்கவும்';

  @override
  String get locationAccessMessage =>
      'உங்கள் தற்போதைய இருப்பிடத்திற்குச் செல்ல, அமைப்புகளைத் திறந்து, ViHiக்கான இருப்பிடத்தை அனுமதிக்கவும். பின்னர் இங்கு திரும்பி, தற்போதைய இருப்பிட பொத்தானைத் தட்டவும் again.';

  @override
  String get locationResolveCurrentAreaError =>
      'உங்கள் தற்போதைய பகுதியை எங்களால் இன்னும் தீர்க்க முடியவில்லை. again ஐ முயற்சிக்கவும்.';

  @override
  String locationUnavailableWithError(String error) {
    return 'இடம் unavailable: $error';
  }

  @override
  String get locationOpenPlaceError =>
      'அந்த இடத்தை திறக்க முடியவில்லை. மற்றொரு முடிவை முயற்சிக்கவும்.';

  @override
  String get searchAddressHint => 'தேடவும் அல்லது முகவரியை உள்ளிடவும்';

  @override
  String get limitedPhotoAccessTitle => 'தேர்ந்தெடுக்கப்பட்ட ஊடகம் மட்டுமே';

  @override
  String get limitedPhotoAccessBody =>
      'நீங்கள் தேர்ந்தெடுத்த நூலகத்தில் மேலும் புகைப்படங்களையும் வீடியோக்களையும் சேர்க்கவும்.';

  @override
  String get addMore => 'மேலும் சேர்க்கவும்';

  @override
  String get locationTitle => 'இடம்';

  @override
  String get notificationPermissionStillOff =>
      'அனுமதி இயக்கப்படும் வரை அறிவிப்புகள் முடக்கப்பட்டிருக்கும்.';

  @override
  String get currentUsernameLabel => 'தற்போதைய பயனர்பெயர்';

  @override
  String get newUsernameLabel => 'புதிய பயனர்பெயர்';

  @override
  String get removeAttachmentTooltip => 'Remove இணைப்பு';

  @override
  String get cancelDeletion => 'நீக்குதலை ரத்துசெய்';

  @override
  String get cropAvatarTitle => 'பயிர் அவதாரம்';

  @override
  String get cropAvatarAction => 'பயிர்';

  @override
  String get imageNotFound => 'படம் கிடைக்கவில்லை';

  @override
  String cropFailedWithError(String error) {
    return 'failed: $error';
  }

  @override
  String get deleteAccountDialogTitle => 'கணக்கை நீக்கவா?';

  @override
  String get deleteAccountAction => 'கணக்கை நீக்கு';

  @override
  String get postDeletedMessage => 'போஸ்ட் நீக்கப்பட்டது';

  @override
  String deleteFailedWithError(String error) {
    return 'failed: $error நீக்கு';
  }

  @override
  String get couldNotLoadVideoForEditing =>
      'எடிட்டிங் செய்ய வீடியோவை ஏற்ற முடியவில்லை';

  @override
  String get viewQuotesAction => 'பார்க்க குவோட்';

  @override
  String get viewQuoteAction => 'பார்க்க குவோட்';

  @override
  String get quoteActionsTooltip => 'குவோட் செயல்கள்';

  @override
  String get chooseCoverTitle => 'கவர் தேர்வு செய்யவும்';

  @override
  String get useDetectedArea => 'கண்டறியப்பட்ட பகுதியைப் பயன்படுத்தவும்';

  @override
  String get adjustOnMap => 'வரைபடத்தில் சரிசெய்யவும்';

  @override
  String get voiceRecordingComingSoon => 'குரல் பதிவு அம்சம் விரைவில்!';

  @override
  String get gigCurrencyUnavailable =>
      'கிக் நாணயம் இன்னும் available ஆகவில்லை.';

  @override
  String get pleaseAddDescription => 'விளக்கத்தைச் சேர்க்கவும்';

  @override
  String updateFailedWithError(String error) {
    return 'புதுப்பி failed: $error';
  }

  @override
  String get postUpdatedMessage => 'போஸ்ட் வெற்றிகரமாக புதுப்பிக்கப்பட்டது';

  @override
  String get exportingVideoPleaseWait =>
      'வீடியோவை ஏற்றுமதி செய்கிறது... தயவுசெய்து wait';

  @override
  String get aiAnalysisRequiredBeforePosting =>
      'இந்த வீடியோவை postக்கு முன் AI பகுப்பாய்வு தேவை.';

  @override
  String get preparingCoverTryAgain =>
      'கவர் தயாராகிறது... waiஒரு கணம் மற்றும் again முயற்சிக்கவும்';

  @override
  String get selectLocationBeforePosting =>
      'postingக்கு முன் ஒரு இடத்தைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get preparedVideoNotFound =>
      'தயாரிக்கப்பட்ட வீடியோ கிடைக்கவில்லை. again ஐ முயற்சிக்கவும்.';

  @override
  String get editVideoLabel => 'வீடியோவைத் திருத்தவும்';

  @override
  String get exportingYourVideo => 'உங்கள் வீடியோவை ஏற்றுமதி செய்கிறது...';

  @override
  String get waitingForExport => 'ஏற்றுமதிக்காக காத்திருக்கிறது...';

  @override
  String get couldNotPrepareVideoRetry =>
      'இந்த வீடியோவை தயார் செய்ய முடியவில்லை. தயவுசெய்து திரும்பிச் சென்று மீண்டும் முயற்சிக்கவும்.';

  @override
  String get locationDetectAreaAdjustOnMap =>
      'உங்கள் பகுதியை எங்களால் கண்டறிய முடியவில்லை. வரைபடத்தில் அதை சரிசெய்யவும்.';

  @override
  String get doNotCloseAppTitle => 'பயன்பாட்டை மூட வேண்டாம்';

  @override
  String get doNotCloseAppSubtitle =>
      'பயன்பாட்டை மூடுவது இந்தப் படிநிலையை நிறுத்தலாம்.';

  @override
  String get aiErrorTitle => 'நாங்கள் ஒரு பம்ப் அடித்தோம்';

  @override
  String get aiErrorSubtitle =>
      'உங்கள் வீடியோ பாதுகாப்பாக உள்ளது. நீங்கள் தயாரானதும் மீண்டும் முயற்சிக்கவும்.';

  @override
  String get aiErrorOverlayReady => 'நீங்கள் இருக்கும் போது தயார்';

  @override
  String get aiErrorOverlaySubtitle => 'இங்கிருந்து தொடரலாம்.';

  @override
  String get aiErrorTipTitle => 'இதுவரை எதுவும் பதிவிடப்படவில்லை.';

  @override
  String get aiErrorTipBody =>
      'உங்கள் வீடியோவைத் திருத்த நீங்கள் மீண்டும் முயற்சிக்கலாம் அல்லது திரும்பிச் செல்லலாம்.';

  @override
  String get aiRetryingTitle => 'தெளிவான தருணத்தைக் கண்டறிதல்';

  @override
  String get aiRetryingSubtitle => 'நாங்கள் தானாகவே செல்வோம்.';

  @override
  String get aiRetryOverlayFinding => 'தெளிவான தருணத்தைக் கண்டறிகிறேன்...';

  @override
  String get aiRetryOverlayKeepingReady =>
      'உங்கள் வீடியோவை தயார் நிலையில் வைத்திருத்தல்...';

  @override
  String get aiRetryOverlayAlmostBack => 'ஏறக்குறைய மீண்டும் பாதையில்...';

  @override
  String get aiRetryOverlaySubtitle =>
      'இது பொதுவாக சில நொடிகளில் சரியாகிவிடும்.';

  @override
  String get aiRetryTipTitle => 'மறுதொடக்கம் தேவையில்லை.';

  @override
  String get aiRetryTipBody =>
      'பயன்பாட்டைத் திறந்து வைத்திருங்கள், நாங்கள் உங்களுக்காகத் தொடர்வோம்.';

  @override
  String get aiGigTitle => 'உங்கள் பணியைப் புரிந்துகொள்வது';

  @override
  String get aiGigSubtitleExporting =>
      'வேலையைத் தெளிவாகப் புரிந்துகொள்ள உங்கள் வீடியோவை நாங்கள் தயார் செய்கிறோம்.';

  @override
  String get aiGigSubtitleAnalysing =>
      'நாங்கள் விவரங்களைப் பார்க்கிறோம், எனவே உங்கள் கிக் விவரிக்க எளிதாக இருக்கும்.';

  @override
  String get aiGigOverlayUnderstanding => 'உங்கள் பணியைப் புரிந்துகொள்வது...';

  @override
  String get aiGigOverlaySpottingDetails => 'ஸ்பாட்டிங் சேவை விவரங்கள்...';

  @override
  String get aiGigOverlayPreparingDraft =>
      'தெளிவான கிக் வரைவைத் தயாரிக்கிறது...';

  @override
  String get aiGigOverlayCheckingContext =>
      'பயனுள்ள சேவை சூழலைச் சரிபார்க்கிறது...';

  @override
  String get aiAnalysisMayTakeMoments => 'இதற்கு சில நிமிடங்கள் ஆகலாம்.';

  @override
  String get aiGigTipTitle => 'உதவிக்குறிப்பு: தெளிவான விவரங்கள் உதவி.';

  @override
  String get aiGigTipBody =>
      'தலைப்பு, விளக்கம் மற்றும் பயனுள்ள சேவைத் தகவலைப் பரிந்துரைப்போம்.';

  @override
  String get aiPostTitle => 'உங்கள் போஸ்ட் தயாராகிறது';

  @override
  String get aiPostSubtitleExporting =>
      'ஸ்மார்ட் பரிந்துரைகளுக்காக உங்கள் வீடியோவை நாங்கள் தயார் செய்கிறோம்.';

  @override
  String get aiPostSubtitleAnalysing =>
      'தலைப்பு, தலைப்புகள் மற்றும் ஆடியோ விவரங்களைப் பரிந்துரைக்க உங்கள் வீடியோவைப் படித்து வருகிறோம்.';

  @override
  String get aiPostOverlayReadingScene => 'அந்தக் காட்சியைப் படிப்பது...';

  @override
  String get aiPostOverlayCaptionIdeas => 'தலைப்பு யோசனைகளைத் தேடுகிறது...';

  @override
  String get aiPostOverlayListeningSpeech => 'பேச்சைக் கேட்கிறேன்...';

  @override
  String get aiPostOverlayPickingTags =>
      'பயனுள்ள குறிச்சொற்களைத் தேர்ந்தெடுக்கிறது...';

  @override
  String get aiPostTipTitle => 'உதவிக்குறிப்பு: சிறந்த சூழல், சிறந்த போஸ்ட்.';

  @override
  String get aiPostTipBody =>
      'தலைப்பு யோசனைகள், தலைப்புகள் மற்றும் மொழி குறிப்புகளுக்கு நாங்கள் உதவுவோம்.';

  @override
  String get backToEditorTitle => 'எடிட்டருக்குத் திரும்பவா?';

  @override
  String get backToEditorPreparingMessage =>
      'உங்கள் வீடியோ இன்னும் தயாராகிக் கொண்டிருக்கிறது. நீங்கள் இப்போது திரும்பிச் சென்றால், இந்தப் படிநிலையை நிறுத்திவிடுவோம், மேலும் இடுகையிடுவதற்கு முன் வீடியோவை மீண்டும் தயார் செய்ய வேண்டும்.';

  @override
  String get backToEditorExportErrorMessage =>
      'வீடியோ தயாரிப்பை முடிக்கவில்லை. நீங்கள் இங்கேயே தங்கி மீண்டும் முயற்சிக்கலாம் அல்லது உங்கள் வீடியோவைத் திருத்த மீண்டும் செல்லலாம்.';

  @override
  String get backToEditorReadyMessage =>
      'உங்கள் வீடியோ இடுகையிட தயாராக உள்ளது. திரும்பிச் செல்வது இந்த தயாரிக்கப்பட்ட பதிப்பை நிராகரிக்கும், எனவே நீங்கள் திருத்திய பின் மீண்டும் தயார் செய்ய வேண்டும்.';

  @override
  String get backToEditorNotReadyMessage =>
      'உங்கள் வீடியோ இன்னும் தயாராகவில்லை. திரும்பிச் செல்வது உங்களை எடிட்டரிடம் திருப்பி அனுப்பும், மேலும் இடுகையிடுவதற்கு முன் அதை மீண்டும் தயார் செய்ய வேண்டும்.';

  @override
  String get stayHere => 'இங்கேயே இரு';

  @override
  String get stopAndGoBack => 'நிறுத்திவிட்டு திரும்பிச் செல்லுங்கள்';

  @override
  String get keepEditingPost => 'போஸ்ட் ஐத் தொடர்ந்து திருத்தவும்';

  @override
  String get couldNotStartKeepAppOpen =>
      'தொடங்க முடியவில்லை. பயன்பாட்டைத் திறந்து வைத்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get couldNotFinishPreparingVideoTryAgain =>
      'உங்கள் வீடியோவைத் தயாரிப்பதை எங்களால் முடிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get aiSuggestionsApplied =>
      'AI பரிந்துரைகள் பயன்படுத்தப்பட்டன. இடுகையிடும் முன் அனைத்தையும் திருத்தலாம்.';

  @override
  String get aiPreparingGigPostSuggestions =>
      'AI இந்த கோரிக்கைக்கான பரிந்துரைகளைத் தயாரிக்கிறது.';

  @override
  String get aiPreparingPostSuggestions =>
      'AI இந்த postக்கான பரிந்துரைகளைத் தயாரிக்கிறது.';

  @override
  String get aiAnalysed => 'AI பகுப்பாய்வு செய்யப்பட்டது';

  @override
  String get estimatedAmountLabel => 'மதிப்பிடப்பட்ட தொகை';

  @override
  String aiSuggestsAmount(String amount) {
    return 'AI பரிந்துரைக்கிறது $amount';
  }

  @override
  String get chooseUrgency => 'அவசரத்தைத் தேர்வுசெய்க';

  @override
  String get postAction => 'போஸ்ட்';

  @override
  String publicPostsCount(int count) {
    return '$count பொது போஸ்ட்';
  }

  @override
  String couldNotResolveMentions(String mentions) {
    return 'தீர்க்க முடியவில்லை: $mentions';
  }

  @override
  String mentionMaxCountError(int count) {
    return 'நீங்கள் $count நபர்களைக் குறிப்பிடலாம்.';
  }

  @override
  String get couldNotVerifyVideoLength =>
      'வீடியோ நீளத்தை சரிபார்க்க முடியவில்லை. எடிட்டரை மீண்டும் திறந்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get changeCover => 'அட்டையை மாற்றவும்';

  @override
  String get gigTitleHint => 'எ.கா. சமையலறை மடு பிரதிநிதிair';

  @override
  String get gigDescriptionHint => 'சிக்கலை சுருக்கமாக விவரிக்கவும்';

  @override
  String get gigTimelineHint => 'எ.கா. 2 நாட்கள் அல்லது 4 மணி நேரம்';

  @override
  String get cannotRemoveLastClip =>
      'கடைசி கிளிப்பை மீண்டும்move செய்ய முடியாது.';

  @override
  String get splitPlayheadInsideSegment =>
      'பிரிப்பதற்கு தேர்ந்தெடுக்கப்பட்ட பிரிவில் Move பிளேஹெட்.';

  @override
  String get trimWithTimelineHandles =>
      'டிரிம் செய்ய டைம்லைனில் உள்ள வெள்ளை கைப்பிடிகளைப் பயன்படுத்தவும்.';

  @override
  String get splitComingSoon => 'விரைவில் பிளவு வரும்';

  @override
  String get reorderSingleClipUnavailable =>
      'ஒரே கிளிப் மூலம் மறுவரிசைப்படுத்துவது available அல்ல.';

  @override
  String get addVideoFirst => 'முதலில் ஒரு வீடியோவைச் சேர்க்கவும்';

  @override
  String get preparing => 'தயாராகிறது...';

  @override
  String get exitEditorTitle => 'எடிட்டரிலிருந்து வெளியேறவா?';

  @override
  String get exit => 'வெளியேறு';

  @override
  String get videoTooLongTitle => 'வீடியோ மிக நீளமாக உள்ளது';

  @override
  String get maximumOverlayLimitReached => 'அதிகபட்ச மேலடுக்கு வரம்பை அடைந்தது';

  @override
  String get comingSoon => 'விரைவில் வரும்';

  @override
  String get videoEditorTypeSomethingHint => 'ஏதாவது தட்டச்சு செய்யவும்...';

  @override
  String get videoEditorTrimTitle => 'டிரிம்';

  @override
  String get videoEditorYourDeviceTitle => 'உங்கள் சாதனம்';

  @override
  String get apply => 'விண்ணப்பிக்கவும்';

  @override
  String get gigOfferReceivedTitle => 'கிக் சலுகை பெறப்பட்டது';

  @override
  String get cancelGigReasonHint =>
      'உங்கள் காரணத்தை இங்கே சுருக்கமாக விவரிக்கவும்...';

  @override
  String get typeMessageHint => 'message என தட்டச்சு செய்க...';

  @override
  String get addCaptionHint => 'தலைப்பைச் சேர்...';

  @override
  String failedToLoadVideoWithError(String error) {
    return 'Faiவீடியோவை ஏற்றுவதற்கு வழிவகுத்தது: $error';
  }

  @override
  String get noMedia => 'ஊடகம் இல்லை';

  @override
  String get discardRecordingTitle => 'பதிவை நிராகரிக்கவா?';

  @override
  String get discard => 'நிராகரி';

  @override
  String failedToOpenFileWithError(String error) {
    return 'Faiகோப்பைத் திறக்க வழிவகுத்தது: $error';
  }

  @override
  String get couldNotPrepareMedia =>
      'மீடியாவை தயார் செய்ய முடியவில்லை. again ஐ முயற்சிக்கவும்.';

  @override
  String failedToOpenGalleryWithError(String error) {
    return 'Fai கேலரியைத் திறக்க வழிவகுத்தது: $error';
  }

  @override
  String uploadFailedWithError(String error) {
    return 'பதிவேற்றம் failed: $error';
  }

  @override
  String get unsupportedMediaType => 'ஆதரிக்கப்படாத மீடியா வகை';

  @override
  String unsupportedFileTypeWithName(String fileName) {
    return 'ஆதரிக்கப்படாத கோப்பு வகை: $fileName';
  }

  @override
  String get noGigContextForRating => 'ratingக்கான கிக் சூழல் இல்லை';

  @override
  String get confirmed => 'உறுதி!';

  @override
  String failedToUpdateLikeWithError(String error) {
    return 'Faiஇப்படி புதுப்பிக்கப்பட்டது: $error';
  }

  @override
  String failedToUpdateBookmarkWithError(String error) {
    return 'Faiபுக்மார்க்கைப் புதுப்பிக்க வழிவகுத்தது: $error';
  }

  @override
  String failedToPostCommentWithError(String error) {
    return 'போஸ்ட் கருத்துக்கு Fai வழிவகுத்தது: $error';
  }

  @override
  String failedToUpdateCommentWithError(String error) {
    return 'Faiகருத்தை புதுப்பிக்க வழிவகுத்தது: $error';
  }

  @override
  String failedToDeleteCommentWithError(String error) {
    return 'Faiகருத்தை நீக்கியது: $error';
  }

  @override
  String get videoReportedThanks => 'வீடியோ பதிவாகியுள்ளது. நன்றி.';

  @override
  String get commentReportedThanks => 'கருத்து தெரிவிக்கப்பட்டது. நன்றி.';

  @override
  String failedToFollowWithError(String error) {
    return 'Fai பின்தொடரப்பட்டது: $error';
  }

  @override
  String failedToUnfollowWithError(String error) {
    return 'Fai பின்தொடர்வதை நிறுத்தியது: $error';
  }

  @override
  String get errorNoImagePath => 'பிழை: பட பாதை இல்லை';

  @override
  String get addHashtagsLabel => 'ஹேஷ்டேக்குகளைச் சேர்க்கவும்';

  @override
  String get allReviews => 'அனைத்து ரிவ்யூ';

  @override
  String get deleteAccountCleanupBody =>
      'உங்கள் profile, போஸ்ட், ரிவ்யூ, messages மற்றும் சேமிக்கப்பட்ட செயல்பாடு ஆகியவை சலுகைக் காலத்திற்குப் பிறகு அகற்றப்படும்.';

  @override
  String get deleteAccountCleanupTitle => 'என்ன நீக்கப்படும்';

  @override
  String get deleteAccountConfirmationMessage =>
      'இது 30 நாள் சலுகைக் காலத்திற்குப் பிறகு கணக்கு நீக்குதலைத் திட்டமிடுகிறது. அதற்கு முன் நீங்கள் ரத்து செய்யலாம்.';

  @override
  String get deleteAccountGracePeriodBody =>
      'அடுத்த 30 நாட்களுக்கு, நீங்கள் மீண்டும் உள்நுழைந்து நீக்குதலை ரத்துசெய்தால், உங்கள் கணக்கை மீட்டெடுக்க முடியும்.';

  @override
  String get deleteAccountGracePeriodTitle => '30 நாள் சலுகை காலம்';

  @override
  String get deleteAccountNewAccountBody =>
      'நீக்குதல் முடிந்ததும், அதே தொலைபேசி எண்ணைக் கொண்டு புதிய ViHi கணக்கை உருவாக்கலாம்.';

  @override
  String get deleteAccountNewAccountTitle => 'மீண்டும் தொடங்குகிறது';

  @override
  String get deleteAccountScheduling => 'திட்டமிடல் நீக்குதல்...';

  @override
  String get deleteAccountSignInAgain =>
      'உங்கள் கணக்கை நீக்க மீண்டும் உள்நுழையவும்.';

  @override
  String get deleteAccountStartError =>
      'கணக்கு நீக்குதலைத் தொடங்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get deleteAccountWarningBody =>
      'இந்தச் செயல் சலுகைக் காலத்திற்குப் பிறகு உங்கள் கணக்கை அகற்றும். அது முடிவதற்குள் நீக்குதலை ரத்துசெய்யலாம்.';

  @override
  String get deleteAccountWarningTitle => 'நீக்குவதற்கு முன்';

  @override
  String get descriptionLabel => 'விளக்கம்';

  @override
  String descriptionMaxLengthError(int maxLength) {
    return 'விளக்கம் $maxLength எழுத்துகள் அல்லது குறைவாக இருக்க வேண்டும்.';
  }

  @override
  String get editGigPost => 'கிக்கைத் திருத்து';

  @override
  String get estimatedDurationLabel => 'மதிப்பிடப்பட்ட காலம்';

  @override
  String get generatedWithAi => 'AI மூலம் உருவாக்கப்பட்டது';

  @override
  String get gigCurrencyCodeInvalid =>
      'இந்த gigக்கான நாணயத்தைத் தேர்வு செய்யவும்.';

  @override
  String get gigEstimatedAmountInvalid =>
      'இந்த gigக்கான சரியான மதிப்பிடப்பட்ட தொகையை உள்ளிடவும்.';

  @override
  String gigEstimatedDurationMaxLengthError(int maxLength) {
    return 'மதிப்பிடப்பட்ட கால அளவு $maxLength எழுத்துகள் அல்லது குறைவாக இருக்க வேண்டும்.';
  }

  @override
  String get gigTitleLabel => 'கிக் தலைப்பு';

  @override
  String gigTitleMaxLengthError(int maxLength) {
    return 'கிக் தலைப்பு $maxLength அல்லது அதற்கும் குறைவாக இருக்க வேண்டும்.';
  }

  @override
  String get gigTypeLabel => 'கிக் வகை';

  @override
  String get gigTypeRequired => 'கிக் வகையைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get eventCategoryLabel => 'வகை';

  @override
  String get eventCategoryMakeup => 'மேக்கப்';

  @override
  String get eventCategoryDecor => 'டெகர்';

  @override
  String get eventCategoryRequired =>
      'உங்கள் நிகழ்விற்கு ஒரு வகையைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get eventTypeLabel => 'நிகழ்வு வகை';

  @override
  String get eventTypeHint => 'எ.கா. திருமணம், பிறந்தநாள், வரவேற்பு';

  @override
  String get eventDateLabel => 'நிகழ்வுத் தேதி';

  @override
  String get eventDateHint => 'ஒரு தேதியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get eventDateRequired =>
      'உங்கள் நிகழ்வின் தேதியைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get budgetRangeLabel => 'பட்ஜெட் வரம்பு';

  @override
  String get budgetMinHint => 'குறைந்தபட்சம்';

  @override
  String get budgetMaxHint => 'அதிகபட்சம்';

  @override
  String get budgetMinInvalid =>
      '0-ஐ விட அதிகமான சரியான குறைந்தபட்ச பட்ஜெட்டை உள்ளிடவும்.';

  @override
  String get budgetMaxInvalid =>
      'அதிகபட்ச பட்ஜெட் குறைந்தபட்சத்திற்கு சமமாகவோ அதிகமாகவோ இருக்க வேண்டும்.';

  @override
  String hashtagMaxCountError(int maxCount) {
    return '$maxCount ஹேஷ்டேக்குகள் வரை சேர்க்கவும்.';
  }

  @override
  String hashtagMaxLengthError(int maxLength) {
    return 'ஒவ்வொரு ஹேஷ்டேக்கும் $maxLength எழுத்துகள் அல்லது குறைவாக இருக்க வேண்டும்.';
  }

  @override
  String get highPriority => 'அதிக முன்னுரிமை';

  @override
  String get hybrid => 'கலப்பின';

  @override
  String get newGigPost => 'புதிய கிக்';

  @override
  String get onsite => 'தளத்தில்';

  @override
  String phoneEnterDigitRange(int minLength, int maxLength) {
    return '$minLength-$maxLength இலக்கங்களை உள்ளிடவும்';
  }

  @override
  String phoneEnterDigits(int count) {
    return '$count இலக்கங்களை உள்ளிடவும்';
  }

  @override
  String get phoneEnterMobileNumber => 'உங்கள் மொபைல் எண்ணை உள்ளிடவும்';

  @override
  String get pleaseAddGigTitle => 'கிக் தலைப்பைச் சேர்க்கவும்.';

  @override
  String postDurationOverLimit(String duration) {
    return 'இந்த போஸ்ட் கால வரம்பிற்கு மேல் $duration ஆகும்.';
  }

  @override
  String get profileNoGigsDoneSubtitle => 'முடிக்கப்பட்ட வேலை இங்கே தோன்றும்.';

  @override
  String get profileNoGigsDoneTitle => 'இன்னும் முடிக்கப்பட்ட கிக் இல்லை';

  @override
  String get profileNoGigsPostedSubtitle =>
      'நீங்கள் போஸ்ட் செய்யும் கிக் இங்கே தோன்றும்.';

  @override
  String get profileNoGigsPostedTitle => 'இன்னும் கிக் எதுவும் போஸ்ட் இல்லை';

  @override
  String get profileNoSavedVideosSubtitle =>
      'நீங்கள் சேமிக்கும் வீடியோக்கள் இங்கே தோன்றும்.';

  @override
  String get profileNoSavedVideosTitle =>
      'இதுவரை சேமிக்கப்பட்ட வீடியோக்கள் எதுவும் இல்லை';

  @override
  String get profileNoVideosSubtitle =>
      'இந்த profile இன் போஸ்ட் இங்கே தோன்றும்.';

  @override
  String get profileNoVideosTitle => 'இன்னும் வீடியோக்கள் இல்லை';

  @override
  String get ratingSummaryLoadError => 'ரேட்டிங் சுருக்கத்தை ஏற்ற முடியவில்லை.';

  @override
  String get recordOwnNarration => 'உங்கள் சொந்த விளக்கத்தை பதிவு செய்யுங்கள்';

  @override
  String get regular => 'வழக்கமான';

  @override
  String get reviewDeleteFailed =>
      'ரிவ்யூ ஐ நீக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get reviewDeleteMessage => 'இந்த ரிவ்யூ நிரந்தரமாக நீக்கப்படும்.';

  @override
  String get signOut => 'வெளியேறு';

  @override
  String get signingOut => 'வெளியேறுகிறது...';

  @override
  String get thisPost => 'இந்த போஸ்ட்';

  @override
  String get thisPostUpdate => 'இந்த போஸ்ட் மேம்படுத்தல்';

  @override
  String usingLocation(String label) {
    return '$label ஐப் பயன்படுத்துகிறது';
  }

  @override
  String locationDetectAreaForContext(String contextLabel) {
    return '$contextLabelக்கான பகுதியை நாம் கண்டறிய வேண்டும்.';
  }

  @override
  String get locatingYourArea => 'உங்கள் பகுதியைக் கண்டறிகிறது...';

  @override
  String get addLocation => 'இருப்பிடத்தைச் சேர்க்கவும்';

  @override
  String get detectedAreaOldHelper =>
      'கண்டறியப்பட்ட பகுதி கொஞ்சம் பழமையானது. நீங்கள் அதை வரைபடத்தில் வைத்திருக்கலாம் அல்லது செம்மைப்படுத்தலாம்.';

  @override
  String get locationBroadHelper =>
      'இடம் பரந்ததாக இருக்கலாம். இந்தப் பகுதியை நீங்கள் வைத்திருக்கலாம் அல்லது வரைபடத்தில் செம்மைப்படுத்தலாம்.';

  @override
  String get detectedAreaLabel => 'கண்டறியப்பட்ட பகுதி';

  @override
  String get detectedAreaOldTitle => 'கண்டறியப்பட்ட பகுதி கொஞ்சம் பழமையானது';

  @override
  String get locationMayBeBroadTitle => 'இடம் பரந்ததாக இருக்கலாம்';

  @override
  String detectedAreaOldMessage(String label) {
    return 'நாங்கள் $label ஐக் கண்டுபிடித்தோம், ஆனால் இருப்பிடத் திருத்தம் கொஞ்சம் பழையது. நீங்கள் அதை வரைபடத்தில் வைத்திருக்கலாம் அல்லது செம்மைப்படுத்தலாம்.';
  }

  @override
  String approximateRadius(String radius) {
    return 'தோராயமாக $radius ஆரம்';
  }

  @override
  String locationMayBeBroadMessage(String label) {
    return 'நாங்கள் $label ஐக் கண்டறிந்தோம், ஆனால் இருப்பிடம் இன்னும் கொஞ்சம் அகலமாக உள்ளது. இந்தப் பகுதியை நீங்கள் வைத்திருக்கலாம் அல்லது வரைபடத்தில் செம்மைப்படுத்தலாம்.';
  }

  @override
  String get approximateLocationWarning =>
      'உங்கள் ஃபோன் தற்போது தோராயமான இருப்பிடத்தைப் பகிர்கிறது, எனவே இந்தப் பகுதி வழக்கத்தை விட அகலமாக இருக்கலாம்.';

  @override
  String bestQuoteAmount(String amount) {
    return 'சிறந்த குவோட்: $amount';
  }

  @override
  String completedGigsCount(int count) {
    return '$count கிக் முடிந்தது';
  }

  @override
  String get uploadFailed => 'பதிவேற்றம் தோல்வியடைந்தது';

  @override
  String get confirmContinueMessage => 'தொடர வேண்டுமா?';

  @override
  String get notNow => 'இப்போது இல்லை';

  @override
  String get cancelGigQuestion => 'இந்த கிக் ஐ ஏன் ரத்து செய்கிறீர்கள்?';

  @override
  String get keepGig => 'கிக் வைத்திருங்கள்';

  @override
  String get cancelGigOtherReason => 'வேறு காரணம்';

  @override
  String get cancelGigReasonResolved =>
      'சிக்கல் தீர்க்கப்பட்டது / கிக் இனி தேவையில்லை';

  @override
  String get cancelGigReasonProviderElsewhere =>
      'வேறொரு இடத்தில் சேவை வழங்குநரைக் கண்டறிந்தார்';

  @override
  String get cancelGigReasonProviderNotResponding =>
      'வழங்குநர் பதிலளிக்கவில்லை';

  @override
  String get cancelGigReasonProviderLate =>
      'வழங்குநர் தாமதமாக / தாமதமாகிவிட்டார்';

  @override
  String get cancelGigReasonPlansChanged => 'திட்டங்களில் மாற்றம்';

  @override
  String get cancelGigReasonBudgetIssue => 'விலை அல்லது பட்ஜெட் பிரச்சினை';

  @override
  String get discardRecordingMessage =>
      'உங்கள் தற்போதைய பதிவு நீக்கப்படும் மற்றும் அனுப்பப்படாது.';

  @override
  String gigOfferReceivedMessage(String gigTitle, String budget) {
    return '\"$gigTitle\"க்கான கிக் சலுகையைப் பெற்றுள்ளீர்கள்.\nபட்ஜெட்: $budget\n\nஇந்தச் சலுகையை ஏற்க விரும்புகிறீர்களா?';
  }

  @override
  String get exitEditorProcessingMessage =>
      'செயலாக்கம் நடைபெறுகிறது. நீங்கள் இப்போது வெளியேறினால், ஏற்றுமதி நிறுத்தப்படும் மற்றும் மாற்றங்கள் நிராகரிக்கப்படும்.';

  @override
  String get exitEditorDiscardMessage =>
      'நீங்கள் இப்போது வெளியேறினால், உங்கள் எடிட்டர் மாற்றங்கள் நிராகரிக்கப்படும்.';

  @override
  String videoTooLongMessage(int seconds) {
    return 'உங்கள் வீடியோ $seconds வினாடிகளை விட நீளமானது. தொடர, அதை ஒழுங்கமைக்கவும்.';
  }

  @override
  String get videoEditorDragHandlesSubtitle =>
      'காலவரிசையில் கைப்பிடிகளை இழுக்கவும்';

  @override
  String get textStylePresetNone => 'இல்லை';

  @override
  String get textStylePresetHardShadow => 'கடினமான நிழல்';

  @override
  String get textStylePresetNeon => 'நியான்';

  @override
  String get textStylePresetShimmer => 'மின்னும்';

  @override
  String get textStylePresetHalo => 'ஹேலோ';

  @override
  String get textStylePresetBlockOffset => 'பிளாக் ஆஃப்செட்';

  @override
  String get filterPresetNone => 'இல்லை';

  @override
  String get filterPresetVintage => 'விண்டேஜ்';

  @override
  String get filterPresetBlackAndWhite => 'B&W';

  @override
  String get filterPresetVivid => 'தெளிவு';

  @override
  String get filterPresetWarm => 'வார்ம்';

  @override
  String get filterPresetCool => 'கூல்';

  @override
  String get splashHeroTitle => 'பணி கிடைத்ததா?\nவீடியோவை படமெடுக்கவும்';

  @override
  String get splashStartupSlowTitle =>
      'ViHi தொடங்குவதற்கு அதிக நேரம் எடுக்கும்';

  @override
  String get splashStartupSlowMessage =>
      'உங்கள் இணைய இணைப்பைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும். அது இன்னும் சிக்கியிருந்தால், பயன்பாட்டை மூடிவிட்டு மீண்டும் திறக்கவும்.';

  @override
  String get closeApp => 'பயன்பாட்டை மூடு';

  @override
  String get loading => 'ஏற்றுகிறது';

  @override
  String get chatUploadStartFailed =>
      'பதிவேற்றத்தைத் தொடங்க முடியவில்லை. பயன்பாட்டைத் திறந்து வைத்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get chooseDocument => 'ஆவணத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get chooseFromFiles => 'கோப்புகளிலிருந்து தேர்வு செய்யவும்';

  @override
  String get choosePhotoOrVideo =>
      'புகைப்படம் அல்லது வீடியோவைத் தேர்ந்தெடுக்கவும்';

  @override
  String get messageSendFailed => 'Message அனுப்ப முடியவில்லை';

  @override
  String get gigContextUnavailable => 'கிக் சூழல் கிடைக்கவில்லை';

  @override
  String get startConversation => 'உரையாடலைத் தொடங்குங்கள்';

  @override
  String get unreadMessages => 'படிக்காத messages';

  @override
  String sendingMediaProgress(int current, int total) {
    return '$total இன் $current ஐ அனுப்புகிறது';
  }

  @override
  String get quickChatTitle => 'விரைவு சாட்';

  @override
  String get quickChatReachedLocation => 'இடத்தை அடைந்துவிட்டேன்';

  @override
  String get quickChatWhenShouldArrive => 'நான் எப்போது வர வேண்டும்?';

  @override
  String get quickChatShareExactAddress => 'சரியான முகவரியைப் பகிரவும்';

  @override
  String get quickChatCanYouFixSink => 'என் மடுவை சரிசெய்ய முடியுமா?';

  @override
  String get quickChatCanYouComeTomorrow => 'நாளை வர முடியுமா?';

  @override
  String get quickChatSimilarWorkBefore =>
      'நீங்கள் இதற்கு முன்பு இதேபோன்ற வேலையைச் செய்திருக்கிறீர்களா?';

  @override
  String get sendCurrentLocation => 'தற்போதைய இருப்பிடத்தை அனுப்பவும்';

  @override
  String get scheduleTiming => 'கால அட்டவணை';

  @override
  String get gigInProgress => 'கிக் செயல்பாட்டில் உள்ளது';

  @override
  String get gigStartPending => 'கிக் தொடக்கம் நிலுவையில் உள்ளது';

  @override
  String get chatBannerDetailsUnavailable => 'விவரங்கள் கிடைக்கவில்லை';

  @override
  String get view => 'காண்க';

  @override
  String get connectionRequestMessage =>
      'பிளாட்ஃபார்மில் எந்த செயலில் உள்ள கிக் மூலமாகவும் நீங்களும் இந்தப் பயனரும் இணைக்கப்படவில்லை.';

  @override
  String get allow => 'அனுமதி';

  @override
  String get scheduledArrival => 'திட்டமிடப்பட்ட வருகை';

  @override
  String get yesConfirm => 'ஆம், உறுதிப்படுத்தவும்';

  @override
  String get changeTime => 'நேரத்தை மாற்றவும்';

  @override
  String get selectDateTime => 'தேதி மற்றும் நேரத்தைத் தேர்ந்தெடுக்கவும்';

  @override
  String get scheduleDialogSubtitle =>
      'gigக்கு பொருத்தமான நேரத்தையும் தேதியையும் தேர்வு செய்யவும்';

  @override
  String get date => 'தேதி';

  @override
  String get time => 'நேரம்';

  @override
  String get setScheduleAction => 'அமைக்கவும்';

  @override
  String get openCamera => 'கேமராவைத் திறக்கவும்';

  @override
  String get location => 'இடம்';

  @override
  String get file => 'கோப்பு';

  @override
  String get couldNotLoadConversations => 'உரையாடல்களை ஏற்ற முடியவில்லை';

  @override
  String get gigCreatedSuccessfully => 'கோரிக்கை வெற்றிகரமாக பதிவிடப்பட்டது.';

  @override
  String get gigCreationRetryFailed =>
      'கிக் உருவாக்கத்தை மீண்டும் முயற்சிக்க முடியவில்லை.';

  @override
  String get unableToLoadSharedVideos =>
      'மேலும் பகிரப்பட்ட வீடியோக்களை ஏற்ற முடியவில்லை';

  @override
  String get sharedListSyncFailed =>
      'பகிரப்பட்ட பட்டியல் ஒத்திசைவு தோல்வியடைந்தது';

  @override
  String get trendingHashtags => 'பிரபலமான ஹேஷ்டேக்குகள்';

  @override
  String get trendingSearches => 'பிரபலமான தேடல்கள்';

  @override
  String get tryDifferentSearchTerm => 'வேறு தேடல் சொல்லை முயற்சிக்கவும்.';

  @override
  String get useDeviceLocation =>
      'உங்கள் சாதனத்தின் இருப்பிடத்தைப் பயன்படுத்தவும்';

  @override
  String get noNearbyPlacesFound => 'அருகிலுள்ள இடங்கள் எதுவும் இல்லை';

  @override
  String get tryMovingMapOrSearchArea =>
      'வரைபடத்தை நகர்த்தவும் அல்லது வேறு பகுதியைத் தேடவும்.';

  @override
  String get selected => 'தேர்ந்தெடுக்கப்பட்டது';

  @override
  String get googleMapsNotConfigured => 'Google Maps உள்ளமைக்கப்படவில்லை.';

  @override
  String get googleMapsConfigInstructions =>
      'Add a Google Maps API key and rebuild the app.\n\nAndroid: set GOOGLE_MAPS_ANDROID_API_KEY in .env or android/local.properties.\niOS: set GOOGLE_MAPS_IOS_API_KEY in .env or ios/Flutter/Secrets.xcconfig.';

  @override
  String get musicLibraryTitle => 'இசை நூலகம்';

  @override
  String get useAction => 'பயன்படுத்தவும்';

  @override
  String get mediaPickerNoAlbumsMessage =>
      'உங்கள் சாதனத்தில் உள்ள ஆல்பங்கள் இங்கே காண்பிக்கப்படும்.';

  @override
  String get textTool => 'உரை';

  @override
  String get editTool => 'திருத்தவும்';

  @override
  String get audioTool => 'ஆடியோ';

  @override
  String get filterTool => 'வடிகட்டி';

  @override
  String get addClipsTool => 'கிளிப்களைச் சேர்க்கவும்';

  @override
  String get close => 'மூடு';

  @override
  String get quoteSentTitle => 'உங்கள் குவோட் அனுப்பப்பட்டது!';

  @override
  String quoteSentMessage(String amount, String recipientName) {
    return 'இந்த கிக் க்காக உங்கள் குவோட் $amount $recipientName க்கு அனுப்பப்பட்டது.';
  }

  @override
  String get seePost => 'போஸ்ட் ஐப் பார்க்கவும்';

  @override
  String get confirmYourQuote => 'உங்கள் குவோட் ஐ உறுதிப்படுத்தவும்';

  @override
  String get quoteConfirmPrefix =>
      'நீங்கள் நிச்சயமாக ஒரு குவோட் ஐச் சமர்ப்பிக்க விரும்புகிறீர்களா';

  @override
  String get quoteConfirmSuffix => 'இதற்கு கிக்?';

  @override
  String get whatHappensNext => 'அடுத்து என்ன நடக்கும்?';

  @override
  String get reportReviewStep => 'எங்கள் குழு ரிவ்யூ உங்கள் அறிக்கை';

  @override
  String get reportActionStep => 'தேவைப்பட்டால் நடவடிக்கை எடுக்கப்படும்';

  @override
  String get linkNotFound => 'இணைப்பு கிடைக்கவில்லை';

  @override
  String get reviewSubmittedTitle => 'ரிவ்யூ சமர்ப்பிக்கப்பட்டது!';

  @override
  String get reviewSubmittedMessage =>
      'உங்கள் கருத்துக்கு நன்றி. இது மற்றவர்களுக்கு சிறந்ததைத் தேர்ந்தெடுக்க உதவுகிறது.';

  @override
  String get submittedStatus => 'சமர்ப்பிக்கப்பட்டது';

  @override
  String get noPeopleFound => 'மக்களைக் காணவில்லை';

  @override
  String get tryDifferentNameOrUsername =>
      'வேறு பெயர் அல்லது பயனர் பெயரை முயற்சிக்கவும்.';

  @override
  String get accountDeletionPendingTitle => 'கணக்கு நீக்கம் நிலுவையில் உள்ளது';

  @override
  String accountDeletionPendingMessage(String date) {
    return '$date இல் உங்கள் கணக்கு நிரந்தரமாக நீக்க திட்டமிடப்பட்டுள்ளது. இந்த சலுகைக் காலத்தில் இயல்பான ஆப்ஸ் அணுகல் இடைநிறுத்தப்பட்டுள்ளது.';
  }

  @override
  String get noBlockedAccounts => 'தடுக்கப்பட்ட கணக்குகள் இல்லை';

  @override
  String get noBlockedAccountsMessage =>
      'நீங்கள் தடுக்கும் கணக்குகள் இங்கே காட்டப்படும்.';

  @override
  String get viewDetails => 'விவரங்களைக் காண்க';

  @override
  String get quotesPlacedEmptyMessage =>
      'நீங்கள் இதுவரை எந்த குவோட் ஐயும் வைக்கவில்லை. கிக் ஐ ஆராய்ந்து மேற்கோள் காட்டத் தொடங்குங்கள்!';

  @override
  String chatWithUser(String userName) {
    return '$userName உடன் சாட்';
  }

  @override
  String ratingsReviewsSummary(int totalRatings, int totalReviews) {
    return '$totalRatings ரேட்டிங் மற்றும் $totalReviews ரிவ்யூ அடிப்படையில்';
  }

  @override
  String get changeUsername => 'பயனர்பெயரை மாற்றவும்';

  @override
  String get usernameChangeLimitMessage =>
      '30 நாட்களுக்கு ஒருமுறை மட்டுமே உங்கள் பயனர்பெயரை மாற்ற முடியும்.';

  @override
  String nextUsernameChangeAllowed(String date) {
    return 'அடுத்த மாற்றம் அனுமதிக்கப்படுகிறது: $date';
  }

  @override
  String get profileNotFound => 'Profile கிடைக்கவில்லை';

  @override
  String get quotesReceived => 'குவோட் பெறப்பட்டது';

  @override
  String get quotesPlaced => 'குவோட் வைக்கப்பட்டது';

  @override
  String get noReceivedQuotesYet => 'இதுவரை குவோட் எதுவும் பெறப்படவில்லை';

  @override
  String get quotesFromProfessionalsMessage =>
      'நிபுணர்களின் குவோட் அவர்கள் வரும்போது இங்கே காண்பிக்கப்படும்.';

  @override
  String get unableToLoadGig => 'கிக் ஐ ஏற்ற முடியவில்லை';

  @override
  String get sortByNewest => 'வரிசைப்படுத்து: புதியது';

  @override
  String get noActiveQuotesYet => 'இதுவரை செயலில் குவோட் இல்லை';

  @override
  String get couldNotOpenEditor =>
      'எடிட்டரை திறக்க முடியவில்லை. வீடியோவை மீண்டும் தேர்வு செய்யவும்.';

  @override
  String get couldNotOpenPostDetails =>
      'போஸ்ட் விவரங்களைத் திறக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String reportReviewSubtitle(String reviewerName) {
    return '$reviewerName இன் ரிவ்யூ இல் என்ன தவறு என்று எங்களிடம் கூறுங்கள்.';
  }

  @override
  String get addCommentHint => 'கருத்தைச் சேர்...';

  @override
  String get startConversationFirstComment =>
      'முதல் கருத்தை விட்டு உரையாடலைத் தொடங்குங்கள்.';

  @override
  String get videoPlayerNoVideosTitle => 'இன்னும் வீடியோக்கள் இல்லை';

  @override
  String get videoPlayerNoVideosMessage =>
      'பிறகு பார்க்கவும் அல்லது நபர்களின் postsஐப் பார்க்க அவர்களைப் பின்தொடரவும்.';

  @override
  String get videoPlayerFeedLoadErrorTitle => 'feed ஏற்ற முடியவில்லை';

  @override
  String get findingMoreVideos => 'மேலும் வீடியோக்களைத் தேடுகிறது...';

  @override
  String postingToUser(String username) {
    return '@$username இல் இடுகையிடுகிறது';
  }

  @override
  String get replaceVideo => 'video ஐ மாற்றவும்';

  @override
  String get trimBeforeAddingClip =>
      'மற்றொரு கிளிப்பைச் சேர்ப்பதற்கு முன் 60s க்கு ஒழுங்கமைக்கவும்.';

  @override
  String get videoLimitReachedAddClip =>
      '60s வரம்பை அடைந்துவிட்டீர்கள். மற்றொரு கிளிப்பைச் சேர்க்க டிரிம் செய்யவும் அல்லது நீக்கவும்.';

  @override
  String get editClips => 'கிளிப்களைத் திருத்தவும்';

  @override
  String get exploreAudio => 'ஆடியோவை ஆராயுங்கள்';

  @override
  String get tapToBrowse => 'உலாவ தட்டவும்';

  @override
  String get swipeUpToEdit => 'திருத்த, மேலே ஸ்வைப் செய்யவும்';

  @override
  String get timelineTrimHint =>
      'ஒழுங்கமைக்க ஒரு பாதையில் தட்டவும். பெரிதாக்க பிஞ்ச் செய்யவும்.';

  @override
  String get editorTooltipPlay => 'இயக்கு';

  @override
  String get editorTooltipPause => 'இடைநிறுத்து';

  @override
  String get editorTooltipUndo => 'செயல்தவிர்';

  @override
  String get editorTooltipRedo => 'மீண்டும் செய்';

  @override
  String get editorTooltipClose => 'எடிட்டரை மூடு';

  @override
  String get editorTooltipCollapse => 'முன்னோட்டத்தை சுருக்கு';

  @override
  String get editorTooltipExport => 'வீடியோவை ஏற்றுமதி செய்';

  @override
  String get editorTooltipDelete => 'நீக்கு';

  @override
  String get voiceoverTool => 'குரல்வழி';

  @override
  String get dragToReorder => 'மறுவரிசைப்படுத்த இழுக்கவும்';

  @override
  String get addVoiceover => 'voiceover ஐச் சேர்க்கவும்';

  @override
  String get addText => 'உரையைச் சேர்க்கவும்';

  @override
  String get noVideo => 'video இல்லை';

  @override
  String get filtersTool => 'வடிப்பான்கள்';

  @override
  String get browseRoyaltyFreeTracks => 'ராயல்டி இல்லாத டிராக்குகளை உலாவவும்';

  @override
  String get recordVoiceover => 'பதிவு voiceover';

  @override
  String get pickFromDeviceGallery =>
      'சாதன கேலரியில் இருந்து தேர்ந்தெடுக்கவும்';

  @override
  String get redo => 'மீண்டும் செய்';

  @override
  String get useRecording => 'பதிவைப் பயன்படுத்தவும்';

  @override
  String get adjust => 'சரிசெய்யவும்';

  @override
  String get brightness => 'பிரகாசம்';

  @override
  String get contrast => 'மாறுபாடு';

  @override
  String get addTool => 'சேர்';

  @override
  String get stickersTool => 'ஸ்டிக்கர்கள்';

  @override
  String get reorderTool => 'மறுவரிசைப்படுத்து';

  @override
  String get captionsTool => 'தலைப்புகள்';

  @override
  String get drawTool => 'வரையவும்';

  @override
  String get adjustTool => 'சரிசெய்யவும்';

  @override
  String get linksTool => 'இணைப்புகள்';

  @override
  String get delete => 'நீக்கு';

  @override
  String get cropTool => 'பயிர்';

  @override
  String get splitTool => 'பிளவு';

  @override
  String get replaceTool => 'மாற்றவும்';

  @override
  String get currentLocationSection => 'தற்போதைய இடம்';

  @override
  String get defaultAddress => 'இயல்புநிலை முகவரி';

  @override
  String get workRadiusSection => 'வேலை ஆரம்';

  @override
  String get savedAddressesSection => 'சேமிக்கப்பட்ட முகவரிகள்';

  @override
  String get addNew => 'புதியதைச் சேர்க்கவும்';

  @override
  String get work => 'வேலை';

  @override
  String get accountSetupTitle => 'உங்கள் கணக்கை அமைக்கவும்';

  @override
  String get accountSetupSubtitle =>
      'மக்கள் யாருடன் பேசுகிறார்கள் என்பதை அறிய சில விவரங்கள் மட்டும் போதும்.';

  @override
  String get accountSetupDisplayNameLabel => 'காண்பிக்கப்படும் பெயர்';

  @override
  String get accountSetupDisplayNameHint => 'உங்கள் பெயர்';

  @override
  String get accountSetupDisplayNameHelper =>
      'இது உங்கள் profile இல் தோன்றும். பின்னர் மாற்றலாம்.';

  @override
  String get accountSetupBirthdayLabel => 'பிறந்த நாள்';

  @override
  String get accountSetupBirthdayHelper =>
      'நீங்கள் ஆப்பைப் பயன்படுத்த போதுமான வயதானவரா என்பதை உறுதிப்படுத்த ViHi இதைப் பயன்படுத்துகிறது.';

  @override
  String get accountSetupDisplayNameError =>
      'தயவுசெய்து உங்கள் காண்பிக்கப்படும் பெயரை உள்ளிடவும்.';

  @override
  String get accountSetupUsernameError =>
      'பயனர் பெயரை உருவாக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get firstUseChoiceTitle => 'ViHi தினசரி உதவியை எளிதாக்குகிறது';

  @override
  String get firstUseChoiceSubtitle =>
      'செய்ய வேண்டிய வேலையின் சிறிய வீடியோவை போஸ்ட் செய்யுங்கள், அல்லது அருகிலுள்ள செய்யக்கூடிய வேலையைப் பாருங்கள்.';

  @override
  String get firstUseGetHelpTitle => 'கிக்கை போஸ்ட் செய்யுங்கள்';

  @override
  String get firstUseGetHelpBody =>
      'செய்ய வேண்டிய வேலையை சிறிய வீடியோவில் காட்டுங்கள். அருகிலுள்ள புரோ சலுகைகளை அனுப்பலாம்.';

  @override
  String get firstUseFindWorkTitle => 'அருகிலுள்ள வேலை தேடுங்கள்';

  @override
  String get firstUseFindWorkBody =>
      'அருகிலுள்ள வீடியோ tasks பார்க்கவும், குவோட் அனுப்பவும், வேலை பெறவும்.';

  @override
  String get firstUseServiceAcRepair => 'AC பழுது பார்க்குதல்';

  @override
  String get firstUseServiceHomeCleaning => 'வீட்டு சுத்தம்';

  @override
  String get firstUseServiceWaterPurifier => 'நீர் சுத்திகரிப்பான்';

  @override
  String get firstUseClientIntroTitle =>
      'செய்ய வேண்டிய வேலையை காட்டுங்கள். சலுகைகள் விரைவாக கிடைக்கும்.';

  @override
  String get firstUseClientIntroBody =>
      'அருகிலுள்ள புரோ task-ஐ புரிந்து தெளிவாக பதிலளிக்க சிறிய வீடியோவை பதிவு செய்யவும் அல்லது பதிவேற்றவும்.';

  @override
  String get firstUseClientInfoTitle => 'அடுத்து என்ன நடக்கும்';

  @override
  String get firstUseClientInfoBody =>
      'போஸ்ட் செய்வதற்கு முன் இடம், அவசரம் மற்றும் பட்ஜெட் போன்ற விவரங்களைச் சேர்க்க நாங்கள் உதவுவோம்.';

  @override
  String get firstUseClientCta => 'ஆப்பை எனக்குக் காட்டுங்கள்';

  @override
  String get firstUseProIntroTitle => 'அருகில் செய்யக்கூடிய வேலையைத் தேடுங்கள்';

  @override
  String get firstUseProIntroBody =>
      'உள்ளூர் வீடியோ கோரிக்கைகளைப் பாருங்கள், தெளிவான குவோட் அனுப்புங்கள், உதவி தேவைப்படுபவர்களுடன் சாட் செய்யுங்கள்.';

  @override
  String get firstUseProTrustTitle =>
      'விரைவாக வேலை பெற நம்பிக்கை உருவாக்குங்கள்';

  @override
  String get firstUseProTrustBody =>
      'உங்கள் profile ஐ முடித்து, பின்னர் வேலை வீடியோக்களைச் சேர்க்கவும், மக்கள் உங்களைத் தேர்வு செய்ய இது உதவும்.';

  @override
  String get firstUseProCta => 'கோரிக்கைகளைப் பாருங்கள்';

  @override
  String get acceptedChatSafetyTitle => 'வேலை தொடங்குவதற்கு முன்';

  @override
  String get acceptedChatSafetyClientStep1Title =>
      'நீங்கள் வேலைக்கு எடுத்தவரைச் சரிபார்க்கவும்';

  @override
  String get acceptedChatSafetyClientStep1Body =>
      'வேலை தொடங்குவதற்கு முன் புரோ profile, குவோட் மற்றும் சாட் விவரங்களை ரிவ்யூ செய்யுங்கள்.';

  @override
  String get acceptedChatSafetyClientStep2Title =>
      'வேலை முடிந்த பிறகு பணம் செலுத்துங்கள்';

  @override
  String get acceptedChatSafetyClientStep2Body =>
      'வேலை முடிந்து நீங்கள் திருப்தியடைந்த பிறகே பணம் அனுப்புங்கள்.';

  @override
  String get acceptedChatSafetyClientStep3Title =>
      'திருப்தியானால் மட்டுமே பணம் செலுத்துங்கள்';

  @override
  String get acceptedChatSafetyClientStep3Body =>
      'ஒருபோதும் முன்பணம் கொடுக்காதீர்கள். வேலை முடிந்து பணம் செலுத்திய பின்னரே உங்கள் கம்ப்ளீஷன் கோடைப் பகிருங்கள்.';

  @override
  String get acceptedChatSafetyProStep1Title =>
      'வேலை விவரங்களை உறுதிப்படுத்துங்கள்';

  @override
  String get acceptedChatSafetyProStep1Body =>
      'தொடங்குவதற்கு முன் சாட் இல் நேரம், இடம், பணியின் அளவு மற்றும் விலையை உறுதிப்படுத்துங்கள்.';

  @override
  String get acceptedChatSafetyProStep2Title => 'முதலில் வேலையை முடிக்கவும்';

  @override
  String get acceptedChatSafetyProStep2Body =>
      'வேலை முடிந்த பிறகே நிறைவு உறுதிப்பாட்டைக் கேளுங்கள்.';

  @override
  String get acceptedChatSafetyProStep3Title =>
      'எல்லாவற்றையும் ViHi-யிலேயே வைத்திருங்கள்';

  @override
  String get acceptedChatSafetyProStep3Body =>
      'இரு தரப்பும் வேலையை தெளிவாக கண்காணிக்க ViHi சாட் ஐப் பயன்படுத்துங்கள்.';

  @override
  String get acceptedChatSafetyGotIt => 'புரிந்தது';

  @override
  String get createPostHelpMeChoose => 'தேர்வு செய்ய எனக்கு உதவுங்கள்';

  @override
  String get createPostHelpTitle => 'நான் எதைத் தேர்வு செய்ய வேண்டும்?';

  @override
  String get createPostHelpShareVideoTitle => 'வீடியோவைப் பகிரவும்';

  @override
  String get createPostHelpShareVideoBody =>
      'புதுப்பிப்புகள், வேலை மாதிரிகள், குறிப்புகள் அல்லது சாதாரண வீடியோக்களுக்கு இதைப் பயன்படுத்துங்கள். மக்கள் பார்க்க, லைக் செய்ய, கருத்திட, பகிர முடியும்.';

  @override
  String get createPostHelpShareVideoExamples =>
      'ஒரு சிறிய repair tip, வேலை sample, முன்-பின் வீடியோ, அல்லது வழக்கமான update.';

  @override
  String get createPostHelpRequestHelpTitle => 'task-ஐ போஸ்ட் செய்யுங்கள்';

  @override
  String get createPostHelpRequestHelpBody =>
      'உங்களுக்கு வேலை செய்து முடிக்க வேண்டிய போது இதைப் பயன்படுத்துங்கள். அருகிலுள்ள புரோ சலுகைகளை அனுப்பலாம், உங்களுடன் சாட் செய்யலாம், யாரை வேலைக்கு எடுக்க வேண்டும் என்பதை நீங்கள் தேர்வு செய்யலாம்.';

  @override
  String get createPostHelpRequestHelpExamples =>
      'AC குளிரவில்லை, குழாய் leak ஆகிறது, அறை cleaning, furniture assembly, அல்லது நீங்கள் செய்யவைக்க விரும்பும் எந்த வேலையும்.';

  @override
  String get createPostHelpExamplesLabel => 'உதாரணங்கள்';

  @override
  String get firstUseFeedClientNudgeTitle => 'task போஸ்ட் செய்ய தயாரா?';

  @override
  String get firstUseFeedClientNudgeBody =>
      'சிறிய வீடியோ task-ஐ போஸ்ட் செய்ய பிளஸைத் தட்டுங்கள். அருகிலுள்ள புரோ சலுகைகளை அனுப்பலாம்.';

  @override
  String get firstUseFeedClientNudgeCta => 'task-ஐ போஸ்ட் செய்யுங்கள்';

  @override
  String get firstUseFeedProNudgeTitle => 'feed இலிருந்து வேலை தேடுங்கள்';

  @override
  String get firstUseFeedProNudgeBody =>
      'கோரிக்கைகளைப் பாருங்கள், வேலை பொருந்தினால் குவோட் ஐத் தட்டுங்கள், அனுப்பிய குவோட் ஐ My குவோட் இலிருந்து கண்காணியுங்கள்.';

  @override
  String firstUseCoachStepOf(int current, int total) {
    return '$total இல் படி $current';
  }

  @override
  String get firstUseCoachGotIt => 'புரிந்தது';

  @override
  String get firstUseCoachClientPostTitle => 'task-ஐ போஸ்ட் செய்யுங்கள்';

  @override
  String get firstUseCoachClientPostBody =>
      'வேலை செய்ய வேண்டும் என்றால் பிளஸைத் தட்டுங்கள். task-ஐ போஸ்ட் செய்யுங்கள் என்பதைத் தேர்ந்தெடுத்து அருகிலுள்ள புரோ க்காக ஒரு குறுகிய வீடியோவைப் பகிரவும்.';

  @override
  String get firstUseCoachClientInboxTitle => 'பதில்களை கவனியுங்கள்';

  @override
  String get firstUseCoachClientInboxBody =>
      'messages மற்றும் ஏற்றுக்கொள்ளப்பட்ட வேலை சாட் இங்கே தோன்றும்.';

  @override
  String get firstUseCoachClientQuotesTitle => 'ஆஃபர்களை ஒப்பிடுங்கள்';

  @override
  String get firstUseCoachClientQuotesBody =>
      'உங்கள் கோரிக்கைகளுக்கு மக்கள் அனுப்பும் ஆஃபர்களை ரிவ்யூ செய்ய குவோட் திறக்கவும்.';

  @override
  String get firstUseCoachProQuoteTitle => 'குவோட் அனுப்புங்கள்';

  @override
  String get firstUseCoachProQuoteBody =>
      'கோரிக்கை உங்கள் திறன்களுக்கு பொருந்தினால், உங்கள் விலையும் message-ஐயும் அனுப்ப குவோட் தட்டுங்கள்.';

  @override
  String get firstUseCoachProLanguageTitle => 'மொழி உதவியைப் பயன்படுத்துங்கள்';

  @override
  String get firstUseCoachProLanguageBody =>
      'கோரிக்கையை தெளிவாகப் புரிந்துகொள்ள captions அல்லது அசல் பார்க்கவும் பயன்படுத்துங்கள்.';

  @override
  String get firstUseCoachProInboxTitle => 'போஸ்டருடன் சாட் செய்யுங்கள்';

  @override
  String get firstUseCoachProInboxBody =>
      'யாராவது பதிலளித்தாலோ உங்கள் குவோட்-ஐ ஏற்றுக்கொண்டாலோ, உரையாடல் இங்கே தோன்றும்.';

  @override
  String get firstUseCoachProQuotesTitle => 'உங்கள் குவோட்-ஐ கண்காணிக்கவும்';

  @override
  String get firstUseCoachProQuotesBody =>
      'அனுப்பிய குவோட், ஏற்றுக்கொள்ளப்பட்ட வேலை, follow-up ஆகியவற்றைப் பார்க்க My குவோட் திறக்கவும்.';

  @override
  String get firstUseMediaPickerNudgeTitle =>
      'தெளிவான வீடியோவுடன் தொடங்குங்கள்';

  @override
  String get firstUseMediaPickerNudgeBody =>
      'சிக்கலை பதிவு செய்யுங்கள் அல்லது செய்ய வேண்டியது என்ன என்பதை காட்டும் சிறிய வீடியோவைத் தேர்வு செய்யுங்கள்.';

  @override
  String get firstUsePostDetailsNudgeTitle =>
      'போஸ்ட் செய்வதற்கு முன் ரிவ்யூ செய்யுங்கள்';

  @override
  String get firstUsePostDetailsNudgeBody =>
      'தலைப்பு, விளக்கம், இடம், அவசரம் மற்றும் பட்ஜெட்டைச் சரிபார்க்கவும். லைவ் ஆகும் முன் எதையும் திருத்தலாம்.';

  @override
  String get firstUseInboxNudgeTitle => 'வேலை அரட்டைகளை இங்கே வைத்திருங்கள்';

  @override
  String get firstUseInboxNudgeBody =>
      'கேள்விகள், சலுகைகள் மற்றும் ஏற்றுக்கொள்ளப்பட்ட வேலைகள் இன்பாக்ஸில் இருக்கும், இரு தரப்பும் உரையாடலை கண்காணிக்கலாம்.';

  @override
  String get firstUseQuotesNudgeTitle =>
      'சலுகைகள் மற்றும் குவோட் ஐ கண்காணியுங்கள்';

  @override
  String get firstUseQuotesNudgeBody =>
      'உங்கள் கோரிக்கைகளில் வந்த சலுகைகளை ஒப்பிட பெறப்பட்ட பகுதியைப் பயன்படுத்துங்கள். நீங்கள் அனுப்பிய குவோட் ஐ நிர்வகிக்க அனுப்பிய பகுதியைப் பயன்படுத்துங்கள்.';

  @override
  String get firstUseProfileTrustNudgeTitle =>
      'விரைவாக நம்பிக்கை உருவாக்குங்கள்';

  @override
  String get firstUseProfileTrustNudgeBody =>
      'புகைப்படம், profile விவரங்கள் மற்றும் வேலை வீடியோக்களைச் சேர்க்கவும், மக்கள் உங்களைத் தேர்வு செய்ய நம்பிக்கை பெறுவார்கள்.';

  @override
  String get firstUseProfileTrustNudgeCta => 'profile ஐத் திருத்தவும்';

  @override
  String get workflowActionRequestStart => 'வேலையைத் தொடங்கு';

  @override
  String get workflowActionApproveStart => 'தொடக்கத்தை அனுமதி';

  @override
  String get workflowActionImFinished => 'வேலை முடிந்தது';

  @override
  String get workflowActionPay => 'பணம் செலுத்து';

  @override
  String workflowActionPayAmount(String amount) {
    return '$amount செலுத்து';
  }

  @override
  String get workflowActionLeaveReview => 'ரிவ்யூ எழுது';

  @override
  String get workflowActionViewGig => 'கிக் பார்';

  @override
  String get workflowActionDeclineQuote => 'குவோட் நிராகரி';

  @override
  String get workflowActionContinue => 'தொடரவும்';

  @override
  String get workflowHeadlineQuoteAccepted => 'குவோட் ஏற்கப்பட்டது';

  @override
  String get workflowHeadlineHireConfirmed => 'ஹையர் உறுதியானது';

  @override
  String get workflowHeadlineStartRequested => 'தொடக்கக் கோரிக்கை';

  @override
  String get workflowHeadlineInProgress => 'வேலை நடக்கிறது';

  @override
  String get workflowHeadlineWorkFinished => 'வேலை முடிந்தது';

  @override
  String get workflowHeadlineCompleted => 'கிக் முடிந்தது';

  @override
  String get workflowHeadlineCancelled => 'கிக் ரத்தானது';

  @override
  String get workflowHeadlineCancellationRequested => 'ரத்து கோரிக்கை';

  @override
  String get workflowHeadlineSuperseded => 'வேறு புரோ ஹையர் ஆனார்';

  @override
  String get workflowHeadlineUpdate => 'கிக் புதுப்பிப்பு';

  @override
  String workflowBodyAwaitingHireClient(String name) {
    return 'நீங்கள் $name இன் குவோட்டை ஷார்ட்லிஸ்ட் செய்தீர்கள். சாட்டில் விவரங்களை உறுதிசெய்து, பிறகு ஹையர் செய்யுங்கள் அல்லது நிராகரியுங்கள்.';
  }

  @override
  String workflowBodyAwaitingHirePro(String name) {
    return '$name உங்கள் குவோட்டை ஏற்றார். அவர் ஹையர் செய்யக் காத்திருக்கிறோம்.';
  }

  @override
  String workflowBodyAwaitingStartPro(String name) {
    return '$name உங்களை ஹையர் செய்தார். தயாரானதும் வேலையைத் தொடங்குங்கள்.';
  }

  @override
  String workflowBodyAwaitingStartClient(String name) {
    return '$name ஹையர் ஆனார். அவர் வேலையைத் தொடங்கக் காத்திருக்கிறோம்.';
  }

  @override
  String workflowBodyStartApprovalClient(String name) {
    return '$name தொடங்கத் தயார். தயாரானதும் தொடக்கத்தை அனுமதியுங்கள்.';
  }

  @override
  String workflowBodyStartApprovalPro(String name) {
    return 'தொடக்கக் கோரிக்கை அனுப்பப்பட்டது. $name இன் அனுமதிக்காக காத்திருக்கிறோம்.';
  }

  @override
  String workflowBodyInProgressPro(String name) {
    return '$name தொடக்கத்தை அனுமதித்தார். வேலை சரிபார்க்கத் தயாரானதும் \'வேலை முடிந்தது\' அழுத்துங்கள்.';
  }

  @override
  String workflowBodyInProgressClient(String name) {
    return '$name வேலையைத் தொடங்கினார். முடிந்ததும் உங்களுக்குத் தெரிவிப்பார்.';
  }

  @override
  String workflowBodyFinishedClient(String name) {
    return 'வேலை முடிந்ததாக $name கூறுகிறார். சரிபாருங்கள், பிறகு பணம் செலுத்தி கிக்கை முடியுங்கள்.';
  }

  @override
  String workflowBodyFinishedClientWithPrice(String name, String price) {
    return 'வேலை முடிந்ததாக $name கூறுகிறார். சரிபாருங்கள், பிறகு $price செலுத்தி கிக்கை முடியுங்கள்.';
  }

  @override
  String workflowBodyFinishedPro(String name) {
    return '$name வேலையைச் சரிபார்த்து கிக்கை முடிக்கக் காத்திருக்கிறோம்.';
  }

  @override
  String get workflowBodyCompletedReview =>
      'கிக் முடிந்தது. தயாரானதும் ரிவ்யூ எழுதுங்கள்.';

  @override
  String get workflowBodyCompleted => 'கிக் முடிந்தது.';

  @override
  String get workflowBodyCancelled => 'இந்த கிக் ரத்து செய்யப்பட்டது.';

  @override
  String get workflowBodyCancellationRequestedSelf =>
      'ரத்து கோரிக்கை அனுப்பப்பட்டது. சப்போர்ட் மதிப்பாய்வுக்காக காத்திருக்கிறோம்.';

  @override
  String workflowBodyCancellationRequestedPeer(String name) {
    return '$name இந்த கிக்கை ரத்து செய்யக் கோரினார். சப்போர்ட் மதிப்பாய்வுக்காக காத்திருக்கிறோம்.';
  }

  @override
  String workflowBodySuperseded(String name) {
    return '$name இந்த கிக்கிற்கு வேறு புரோவை ஹையர் செய்தார்.';
  }

  @override
  String get workflowBodyFallback =>
      'சமீபத்திய புதுப்பிப்புக்காக கிக்கைத் திறக்கவும்.';

  @override
  String workflowPriceQuote(String price) {
    return 'குவோட் விலை: $price';
  }

  @override
  String workflowPriceFinal(String price) {
    return 'இறுதி விலை: $price';
  }

  @override
  String workflowPriceYourQuote(String price) {
    return 'உங்கள் குவோட்: $price';
  }

  @override
  String workflowPriceThisQuote(String price) {
    return 'இந்த குவோட்: $price';
  }

  @override
  String workflowPriceGeneric(String price) {
    return 'விலை: $price';
  }

  @override
  String get workflowPeerFallbackName => 'அவர்';

  @override
  String workflowSnackbarHired(String name) {
    return '$name ஹையர் செய்யப்பட்டார்';
  }

  @override
  String get workflowSnackbarQuoteDeclined => 'குவோட் நிராகரிக்கப்பட்டது';

  @override
  String get workflowSnackbarStartRequested =>
      'தொடக்கக் கோரிக்கை அனுப்பப்பட்டது';

  @override
  String get workflowSnackbarStarted => 'கிக் தொடங்கியது';

  @override
  String workflowSnackbarFinishRequested(String name) {
    return 'வேலை முடிந்ததாகக் குறிக்கப்பட்டது. $nameக்காக காத்திருக்கிறோம்.';
  }

  @override
  String get workflowSnackbarUpdated => 'கிக் புதுப்பிக்கப்பட்டது';

  @override
  String workflowPayConfirmTitle(String amount) {
    return '$amount செலுத்தவா?';
  }

  @override
  String workflowPayConfirmBody(String amount, String name) {
    return 'இது $amount-ஐ எஸ்க்ரோவிலிருந்து $nameக்கு வழங்கி, புக்கிங்கை முடிக்கிறது.';
  }

  @override
  String get escrowBookingTitle => 'இந்த புக்கிங்கைப் பாதுகாக்கவும்';

  @override
  String escrowBookingSubtitle(String name) {
    return '$name-ஐ உறுதிசெய்ய இப்போதே முன்பணம் செலுத்துங்கள். இது எஸ்க்ரோவில் பாதுகாப்பாக வைக்கப்படும்.';
  }

  @override
  String get escrowBookingServiceRow => 'சேவை விலை';

  @override
  String get escrowBookingFeeRow => 'பிளாட்ஃபார்ம் கட்டணம்';

  @override
  String get escrowBookingTotalRow => 'இப்போது செலுத்த வேண்டிய மொத்தம்';

  @override
  String escrowBookingProtection(String name) {
    return 'உங்கள் பணம் ViHi-யால் பாதுகாப்பாக வைத்திருக்கப்பட்டு, வேலை முடிந்த பின்னரே $nameக்கு வழங்கப்படும்.';
  }

  @override
  String escrowBookingPayCta(String amount) {
    return '$amount பாதுகாப்பாக செலுத்துங்கள்';
  }

  @override
  String get mockCheckoutTitle => 'பாதுகாப்பான செக்அவுட்';

  @override
  String get mockCheckoutTestModeBanner =>
      'டெஸ்ட் மோடு — உண்மையான பணம் எதுவும் நகராது';

  @override
  String get mockCheckoutAmountCaption => 'செலுத்த வேண்டிய தொகை';

  @override
  String mockCheckoutPayCta(String amount) {
    return '$amount செலுத்துங்கள்';
  }

  @override
  String get mockCheckoutCancel => 'பணம் செலுத்துவதை ரத்துசெய்';

  @override
  String get escrowCheckoutCancelled =>
      'பணம் செலுத்துதல் ரத்துசெய்யப்பட்டது — உங்கள் புக்கிங் இன்னும் உறுதிசெய்யப்படவில்லை.';

  @override
  String escrowAdvancePaid(String name) {
    return 'முன்பணம் செலுத்தப்பட்டது — $name இப்போது வேலையைத் தொடங்கலாம்.';
  }

  @override
  String get workflowActionPayAdvance => 'முன்பணம் செலுத்து';

  @override
  String workflowActionPayAdvanceAmount(String amount) {
    return 'முன்பணம் $amount செலுத்து';
  }

  @override
  String get workflowActionRaiseDispute => 'ஒரு பிரச்சினையைப் புகாரளி';

  @override
  String get workflowSnackbarDisputeRaised =>
      'புகாரளிக்கப்பட்டது — எங்கள் குழு அதை மதிப்பாய்வு செய்யும்.';

  @override
  String get workflowDisputeTitle => 'ஒரு பிரச்சினையைப் புகாரளி';

  @override
  String workflowDisputeHint(String name) {
    return '$name-உடன் என்ன தவறு நடந்தது எனச் சொல்லுங்கள். நாங்கள் ஆராயும் வரை உங்கள் பணம் எஸ்க்ரோவில் பாதுகாப்பாக இருக்கும்.';
  }

  @override
  String get workflowDisputeFieldHint => 'பிரச்சினையை விவரியுங்கள்';

  @override
  String get workflowDisputeSubmit => 'புகாரைச் சமர்ப்பி';

  @override
  String get workflowHeadlineAwaitingAdvance => 'உறுதிசெய்ய பணம் செலுத்துங்கள்';

  @override
  String get workflowHeadlineDisputeRaised => 'மதிப்பாய்வில் உள்ளது';

  @override
  String workflowBodyAwaitingAdvanceClient(String name) {
    return '$name-ஐ உறுதிசெய்து புக்கிங்கைப் பூட்ட முன்பணம் செலுத்துங்கள்.';
  }

  @override
  String workflowBodyAwaitingAdvanceClientWithPrice(String name, String price) {
    return '$name-ஐ உறுதிசெய்து புக்கிங்கைப் பூட்ட $price செலுத்துங்கள்.';
  }

  @override
  String workflowBodyAwaitingAdvancePro(String name) {
    return '$name முன்பணம் செலுத்தி புக்கிங்கை உறுதிசெய்வதற்காக காத்திருக்கிறோம்.';
  }

  @override
  String workflowBodyDisputeRaised(String name) {
    return 'எங்கள் குழு $name-உடன் இந்த புக்கிங்கை மதிப்பாய்வு செய்கிறது. தீர்வு கிடைக்கும் வரை உங்கள் பணம் எஸ்க்ரோவில் இருக்கும்.';
  }

  @override
  String get escrowChipPending => 'முன்பணம் நிலுவையில்';

  @override
  String get escrowChipHeld => 'எஸ்க்ரோவில்';

  @override
  String get escrowChipReleasing => 'வழங்கப்படுகிறது';

  @override
  String get escrowChipPaidOut => 'செலுத்தப்பட்டது';

  @override
  String get escrowChipRefunded => 'திருப்பித் தரப்பட்டது';

  @override
  String get escrowChipFailed => 'பணம் செலுத்துதல் தோல்வி';

  @override
  String get categoryMakeup => 'மேக்கப்';

  @override
  String get categoryDecor => 'டெகர்';

  @override
  String get becomeProviderTitle => 'வழங்குநராகுங்கள்';

  @override
  String get becomeProviderSubtitle =>
      'நிகழ்வு புக்கிங்குகளைப் பெறத் தொடங்க உங்கள் வழங்குநர் profile-ஐ அமைக்கவும். பிறகு எல்லாவற்றையும் திருத்தலாம்.';

  @override
  String get becomeProviderCategoriesLabel => 'நீங்கள் என்ன வழங்குகிறீர்கள்?';

  @override
  String get becomeProviderHeadlineLabel => 'உங்கள் தலைப்பு';

  @override
  String get becomeProviderHeadlineHint =>
      'எ.கா. பிரைடல் மேக்கப் ஆர்ட்டிஸ்ட் · 8 ஆண்டுகள்';

  @override
  String becomeProviderServiceAreaNote(String city) {
    return '$city-இல் நீங்கள் புக்கிங்குகளைப் பெறுவீர்கள்.';
  }

  @override
  String get becomeProviderKycNote =>
      'உங்கள் ViHi சரிபார்ப்பு தொடர்ந்து செல்லும் — கூடுதல் ஆவணம் தேவையில்லை.';

  @override
  String get becomeProviderCta => 'லைவ் ஆகுங்கள்';

  @override
  String get becomeProviderError =>
      'உங்கள் வழங்குநர் profile-ஐ அமைக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get becomeProviderSuccess =>
      'நீங்கள் இப்போது லைவ்! கிளையண்டுகள் இப்போது உங்களைக் கண்டுபிடித்து புக் செய்யலாம்.';

  @override
  String get modeSwitchSectionTitle => 'இவராக வேலை செய்கிறீர்கள்';

  @override
  String get modeSwitchSubtitle =>
      'சேவைகளைப் புக் செய்வதற்கும் அவற்றை வழங்குவதற்கும் இடையே மாறவும்.';

  @override
  String get modeClient => 'கிளையண்ட்';

  @override
  String get modeProvider => 'வழங்குநர்';

  @override
  String get modeSwitchToClient => 'கிளையண்ட் காட்சி';

  @override
  String get providerStatusLive => 'லைவ்';

  @override
  String get providerStatusOnboarding => 'அமைக்கிறது';

  @override
  String get providerDashboardTitle => 'டாஷ்போர்டு';

  @override
  String providerDashboardGreeting(String name) {
    return 'வணக்கம் $name 👋';
  }

  @override
  String get providerDashboardGreetingPlain => 'மீண்டும் வரவேற்கிறோம் 👋';

  @override
  String get providerDashboardCompletedBookings => 'முடிந்த புக்கிங்குகள்';

  @override
  String get providerDashboardCategories => 'சேவை வகைகள்';

  @override
  String get providerDashboardYourWork => 'உங்கள் வேலை';

  @override
  String get providerDashboardBrowseRequests => 'திறந்த கோரிக்கைகள்';

  @override
  String get providerDashboardBrowseRequestsHint =>
      'குவோட் அனுப்ப புதிய நிகழ்வுகளைக் கண்டறியுங்கள்';

  @override
  String get providerDashboardMyQuotes => 'எனது குவோட்கள்';

  @override
  String get providerDashboardMyQuotesHint => 'நீங்கள் அனுப்பிய குவோட்கள்';

  @override
  String get providerDashboardMyJobs => 'எனது வேலைகள்';

  @override
  String get providerDashboardMyJobsHint =>
      'செயலில் உள்ள மற்றும் முடிந்த புக்கிங்குகள்';

  @override
  String get providerDashboardEditProfile => 'எனது profile-ஐ திருத்து';

  @override
  String get providerDashboardEditProfileHint =>
      'தலைப்பு, புகைப்படம் மற்றும் விவரங்கள்';

  @override
  String get providerDashboardMyStorefront => 'எனது ஸ்டோர்ஃபிரண்ட்';

  @override
  String get providerDashboardMyStorefrontHint =>
      'உங்கள் பொது பக்கத்தை முன்னோட்டமிட்டு பகிரவும்';

  @override
  String get storefrontLoadError =>
      'இந்த ஸ்டோர்ஃபிரண்ட்டை ஏற்ற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get storefrontNotProvider =>
      'இந்தப் பயனர் இன்னும் சேவைகளை வழங்கவில்லை.';

  @override
  String storefrontReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ரிவ்யூ',
      one: '1 ரிவ்யூ',
    );
    return '$_temp0';
  }

  @override
  String get storefrontPortfolio => 'போர்ட்ஃபோலியோ';

  @override
  String get storefrontBookCta => 'இந்த வழங்குநரை புக் செய்யுங்கள்';

  @override
  String get categoryBrowseTitle => 'வழங்குநர்களை உலாவுங்கள்';

  @override
  String get categoryBrowseSubtitle =>
      'உங்கள் கொண்டாட்டத்திற்கு நம்பகமான வழங்குநர்களைக் கண்டறியுங்கள்.';

  @override
  String get clientAccountTitle => 'கணக்கு';

  @override
  String get clientAccountSubtitle =>
      'உங்கள் புக்கிங்குகள் மற்றும் சேமித்த வழங்குநர்கள்';

  @override
  String get clientAccountBookings => 'எனது புக்கிங்குகள்';

  @override
  String get clientAccountSavedProviders => 'சேமித்த வழங்குநர்கள்';

  @override
  String get clientAccountMyReviews => 'நான் எழுதிய ரிவ்யூகள்';

  @override
  String get clientAccountEditProfile => 'Profile-ஐ திருத்து';

  @override
  String get clientAccountMyStorefront => 'எனது ஸ்டோர்ஃபிரண்ட்';

  @override
  String get savedProvidersError =>
      'சேமித்த வழங்குநர்களை ஏற்ற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get savedProvidersEmpty =>
      'நீங்கள் இன்னும் எந்த வழங்குநரையும் சேமிக்கவில்லை. ஒரு ஸ்டோர்ஃபிரண்ட்டில் உள்ள இதயத்தைத் தட்டி இங்கே சேமிக்கவும்.';

  @override
  String get untitledGig => 'தலைப்பில்லா கிக்';

  @override
  String get noDescriptionProvided => 'விளக்கம் எதுவும் இல்லை.';

  @override
  String get unableToLoadQuote => 'குவோட்டை ஏற்ற முடியவில்லை';

  @override
  String quotesReceivedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count குவோட் வந்தன',
      one: '1 குவோட் வந்தது',
    );
    return '$_temp0';
  }

  @override
  String get quoteActionShortlist => 'ஷார்ட்லிஸ்ட் செய்து சாட் செய்யுங்கள்';

  @override
  String get declineQuoteConfirmTitle => 'இந்த குவோட்டை நிராகரிக்கவா?';

  @override
  String get declineQuoteConfirmBody => 'இதனால் இந்த குவோட் மூடப்படும்.';

  @override
  String get hireConfirmSafetyNote =>
      'வேலை முடிந்த பின் ரொக்கமாக மட்டுமே பணம் செலுத்துங்கள். ஒருபோதும் முன்பணம் கொடுக்காதீர்கள்.';

  @override
  String quoteRatingLabel(String rating) {
    return '$rating ★';
  }

  @override
  String workflowCompletionCodeLabel(String code) {
    return 'கம்ப்ளீஷன் கோடு: $code';
  }

  @override
  String workflowCompletionCodeHint(String name) {
    return 'வேலை முடிந்து பணம் செலுத்திய பின்னரே இந்த கோடை $nameக்கு சொல்லுங்கள்.';
  }

  @override
  String get workflowActionEnterCode => 'கம்ப்ளீஷன் கோடை உள்ளிடுங்கள்';

  @override
  String workflowEnterCodeHint(String name) {
    return 'வேலையைச் சரிபார்த்து பணம் செலுத்திய பின் $nameஇடம் 4 இலக்க கோடைக் கேளுங்கள்.';
  }

  @override
  String workflowEnterCodeError(String name) {
    return 'இந்த கோடு சரியல்ல. $nameஇடம் சரிபார்த்து மீண்டும் முயலுங்கள்.';
  }

  @override
  String get workflowEnterCodeLocked =>
      'பல தவறான முயற்சிகள். இந்த கிக்கை முடிக்க சப்போர்ட்டைத் தொடர்புகொள்ளுங்கள்.';

  @override
  String get workflowActionReportNotPaid => 'பணம் கிடைக்கவில்லை எனப் புகாரளி';

  @override
  String get workflowNotPaidConfirmTitle =>
      'பணம் கிடைக்கவில்லை எனப் புகாரளிக்கவா?';

  @override
  String workflowNotPaidConfirmBody(String name) {
    return 'வேலை முடிந்தும் $name பணம் செலுத்தவில்லை என்றால் மட்டுமே இதைப் பயன்படுத்துங்கள். சப்போர்ட் மதிப்பாய்வு செய்யும்.';
  }

  @override
  String workflowBodyNotPaidPro(String name) {
    return 'பணம் கிடைக்கவில்லை என நீங்கள் புகாரளித்தீர்கள். சப்போர்ட் மதிப்பாய்வு செய்யும். $name இன்னும் பணம் செலுத்தி கோடைச் சொல்லி முடிக்கலாம்.';
  }

  @override
  String workflowBodyNotPaidClient(String name) {
    return 'பணம் கிடைக்கவில்லை என $name புகாரளித்தார். ரொக்கமாக செலுத்தி உங்கள் கம்ப்ளீஷன் கோடைப் பகிருங்கள், அல்லது சப்போர்ட்டைத் தொடர்புகொள்ளுங்கள்.';
  }

  @override
  String get workflowSnackbarNotPaidReported =>
      'புகார் அனுப்பப்பட்டது. சப்போர்ட் மதிப்பாய்வு செய்யும்.';

  @override
  String get gigPostBlockedUnpaid =>
      'நீங்கள் போஸ்ட் செய்த ஒரு கிக்கில் பணம் கிடைக்கவில்லை எனப் புகார் உள்ளது. புதிய கிக் போஸ்ட் செய்யுமுன் அதைத் தீர்க்கவும்.';

  @override
  String get workflowActionProposePrice => 'புதிய விலையை முன்மொழியுங்கள்';

  @override
  String get workflowActionAcceptPrice => 'புதிய விலையை ஏற்றுக்கொள்ளுங்கள்';

  @override
  String get workflowActionDeclinePrice => 'தற்போதைய விலையை வைத்திருங்கள்';

  @override
  String get workflowProposePriceTitle => 'புதிய விலையை முன்மொழியுங்கள்';

  @override
  String workflowProposePriceHint(String name) {
    return 'விலை மாறும் முன் நீங்களும் $nameஉம் ஒப்புக்கொள்ள வேண்டும்.';
  }

  @override
  String workflowProposedPriceLabel(String price) {
    return 'முன்மொழியப்பட்ட விலை: $price';
  }

  @override
  String workflowProposedPricePendingYou(String name) {
    return 'உங்கள் முன்மொழிந்த விலைக்கு $name இன் பதிலுக்காக காத்திருக்கிறோம்.';
  }

  @override
  String workflowProposedPricePendingPeer(String name) {
    return '$name இந்த விலையை முன்மொழிந்தார். ஏற்றுக்கொள்ளுங்கள் அல்லது தற்போதைய விலையை வைத்திருங்கள்.';
  }

  @override
  String workflowAcceptPriceConfirmBody(String price) {
    return 'ஒப்புக்கொண்ட விலை $price ஆகும். வேலை முடிந்த பின் ரொக்கமாக மட்டுமே செலுத்துங்கள்.';
  }

  @override
  String get workflowSnackbarPriceProposed =>
      'புதிய விலை ஒப்புதலுக்காக அனுப்பப்பட்டது';

  @override
  String get workflowSnackbarPriceAccepted => 'விலை புதுப்பிக்கப்பட்டது';

  @override
  String get workflowSnackbarPriceDeclined => 'தற்போதைய விலை வைக்கப்பட்டது';

  @override
  String get workflowActionCancelPrice => 'விலை மாற்றத்தை ரத்துசெய்';

  @override
  String get workflowSnackbarPriceCancelled =>
      'விலை மாற்றம் ரத்துசெய்யப்பட்டது';

  @override
  String get workflowPriceEventProposedTitle => 'புதிய விலை முன்மொழியப்பட்டது';

  @override
  String get workflowPriceEventAcceptedTitle => 'விலை புதுப்பிக்கப்பட்டது';

  @override
  String get workflowPriceEventDeclinedTitle =>
      'விலை மாற்றம் நிராகரிக்கப்பட்டது';

  @override
  String get workflowPriceEventCancelledTitle =>
      'விலை மாற்றம் ரத்துசெய்யப்பட்டது';

  @override
  String workflowPriceEventProposedBody(String name, String price) {
    return '$name இந்த கிக்கிற்கு $price முன்மொழிந்தார்.';
  }

  @override
  String workflowPriceEventProposedBodyPlain(String name) {
    return '$name இந்த கிக்கிற்கு புதிய விலையை முன்மொழிந்தார்.';
  }

  @override
  String workflowPriceEventAcceptedBody(String price) {
    return 'ஒப்புக்கொண்ட விலை இப்போது $price.';
  }

  @override
  String get workflowPriceEventAcceptedBodyPlain =>
      'புதிய விலை ஏற்றுக்கொள்ளப்பட்டது.';

  @override
  String get workflowPriceEventDeclinedBody =>
      'தற்போதைய விலை அப்படியே இருக்கும்.';

  @override
  String get workflowPriceEventCancelledBody =>
      'விலை மாற்றம் ரத்துசெய்யப்பட்டது — தற்போதைய விலை அப்படியே இருக்கும்.';

  @override
  String workflowFinishCodeHint(String name) {
    return '$name-இன் சாட்டில் காட்டப்படும் நிறைவுக் குறியீட்டைக் கேட்டு, பிறகு அதை உள்ளிட்டு முடியுங்கள்.';
  }

  @override
  String get workflowFinishCodeCooldown =>
      'தவறான குறியீடுகள் அதிகம். சிறிது நேரம் காத்திருந்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String workflowFinishCodeError(String name) {
    return 'அந்தக் குறியீடு பொருந்தவில்லை. $name-உடன் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';
  }

  @override
  String get workflowPaySheetTitle => 'பணம் செலுத்தியதைப் பதிவு செய்';

  @override
  String workflowPaySheetTitleAmount(String amount) {
    return '$amount செலுத்து';
  }

  @override
  String workflowPaySheetSubtitle(String name) {
    return '$nameக்கு எப்படிப் பணம் செலுத்தினீர்கள்? இது கிக்கை முடிக்கிறது.';
  }

  @override
  String get workflowPayOnline => 'UPI / ஆன்லைன் மூலம் செலுத்து';

  @override
  String get workflowPayOnlineHint =>
      'UPI, கார்டு அல்லது வாலெட் மூலம் செலுத்தப்பட்டது';

  @override
  String get workflowPayCash => 'ரொக்கமாக செலுத்து';

  @override
  String get workflowPayCashHint => 'நேரில் ரொக்கமாக செலுத்தப்பட்டது';

  @override
  String get workflowProofLabel => 'வேலைப் புகைப்படங்கள்';

  @override
  String get chatOffPlatformWarning =>
      'உங்கள் பாதுகாப்பிற்காக சாட்டும் பணமும் ViHiயிலேயே இருக்கட்டும். வேலை முடிந்த பின் ரொக்கமாக மட்டுமே செலுத்துங்கள் — ஒருபோதும் முன்பணம் கொடுக்காதீர்கள்.';

  @override
  String get reportReviewReasonExtortion =>
      'ரிவ்யூ மிரட்டலுக்கோ பணம் பறிக்கவோ பயன்படுத்தப்பட்டது';

  @override
  String workflowProofHint(String name) {
    return 'முடிந்த வேலையின் 3 வரை புகைப்படங்களைச் சேருங்கள் (விருப்பத்திற்குரியது). $name சிக்கல் தெரிவித்தால் இவை சப்போர்ட்டுக்கு உதவும்.';
  }

  @override
  String get workflowProofAddPhotos => 'புகைப்படங்களைச் சேர்';

  @override
  String get workflowProofUploadFailed =>
      'புகைப்படங்களை பதிவேற்ற முடியவில்லை. மீண்டும் முயலுங்கள், அல்லது அவற்றை நீக்கி புகைப்படங்கள் இன்றி முடியுங்கள்.';

  @override
  String get cancelBookingConfirmTitle => 'முன்பதிவை ரத்து செய்யவா?';

  @override
  String get keepBookingAction => 'வேண்டாம்';

  @override
  String get cancelBookingAction => 'முன்பதிவை ரத்து செய்';

  @override
  String get bookingScreenTitle => 'முன்பதிவு';

  @override
  String get reviewNoteHint => 'எப்படி இருந்தது என்று பகிருங்கள் (விருப்பம்)';

  @override
  String get jobScreenTitle => 'வேலை';

  @override
  String get completionCodeHint => '0000';

  @override
  String get fromPriceLabel => 'முதல்';

  @override
  String get cancelBookingPolicyBody =>
      'ரத்துக் கொள்கையின்படி உங்கள் எஸ்க்ரோ கட்டணம் திருப்பித் தரப்படும்.';
}
