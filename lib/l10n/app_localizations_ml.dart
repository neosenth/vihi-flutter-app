// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appName => 'ViHi';

  @override
  String get continueButton => 'തുടരുക';

  @override
  String get cancel => 'റദ്ദാക്കുക';

  @override
  String get skip => 'ഒഴിവാക്കുക';

  @override
  String get save => 'സേവ് ചെയ്യുക';

  @override
  String get done => 'പൂർത്തിയായി';

  @override
  String get next => 'അടുത്തത്';

  @override
  String get back => 'പിന്നിലേക്ക്';

  @override
  String get search => 'തിരയുക';

  @override
  String get home => 'ഹോം';

  @override
  String get discover => 'കണ്ടെത്തുക';

  @override
  String get retry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get chooseLanguageTitle => 'നിങ്ങളുടെ ഭാഷ\nതിരഞ്ഞെടുക്കുക';

  @override
  String get chooseLanguageSubtitle =>
      'തുടരുന്നതിന് നിങ്ങളുടെ ഇഷ്ടപ്പെട്ട ഭാഷ തിരഞ്ഞെടുക്കുക. ഇത് ആപ്പിലെ ഉള്ളടക്കം അപ്ഡേറ്റ് ചെയ്യും.';

  @override
  String get searchLanguage => 'ഭാഷ തിരയുക';

  @override
  String get phoneScreenTitle => 'നിങ്ങളുടെ ഫോൺ നമ്പർ\nനൽകുക';

  @override
  String get phoneScreenSubtitle =>
      'ഞങ്ങൾ നിങ്ങൾക്ക് ഒരു വെരിഫിക്കേഷൻ കോഡ് അയയ്ക്കും';

  @override
  String get otpTitle => 'OTP നൽകുക';

  @override
  String get otpSubtitle =>
      'നിങ്ങളുടെ ഫോണിലേക്ക് ഒരു 6 അക്ക കോഡ് ലഭിച്ചിട്ടുണ്ടാകും';

  @override
  String get resendCode => 'കോഡ് വീണ്ടും അയയ്ക്കുക';

  @override
  String resendCodeIn(int seconds) {
    return '$seconds സെക്കൻഡിനുള്ളിൽ കോഡ് വീണ്ടും അയയ്ക്കുക';
  }

  @override
  String get didNotReceiveCode => 'കോഡ് ലഭിച്ചില്ലേ?';

  @override
  String get splashTitle => 'ViHi-യിലേക്ക് സ്വാഗതം';

  @override
  String get splashSubtitle => 'ബന്ധപ്പെടുക, പങ്കിടുക, പ്രചോദിപ്പിക്കുക';

  @override
  String get getStarted => 'ആരംഭിക്കുക';

  @override
  String get onboardingNameTitle => 'നിങ്ങളുടെ പേരെന്താണ്?';

  @override
  String get onboardingNameSubtitle =>
      'മറ്റുള്ളവർക്ക് നിങ്ങളെ കണ്ടെത്താനായി നിങ്ങളുടെ പേര് ചേർക്കുക';

  @override
  String get firstName => 'ആദ്യ പേര്';

  @override
  String get lastName => 'അവസാന പേര്';

  @override
  String get onboardingDobTitle => 'നിങ്ങളുടെ ജന്മദിനം എന്നാണെന്നത്?';

  @override
  String get onboardingDobSubtitle =>
      'ViHi uses your birthday to confirm you meet the 18+ requirement and personalize your experience.';

  @override
  String get minimumAgeRequirement => 'You must be at least 18 to use ViHi.';

  @override
  String get selectDate => 'തിയതി തിരഞ്ഞെടുക്കുക';

  @override
  String get onboardingProfileTitle => 'നിങ്ങളുടെ പ്രൊഫൈൽ സെറ്റ് ചെയ്യുക';

  @override
  String get onboardingProfileSubtitle =>
      'നിങ്ങളുടെ പ്രൊഫൈൽ പൂർത്തിയാക്കാൻ ഒരു ഫോട്ടോയും യൂസർനെയിമും ചേർക്കുക';

  @override
  String get username => 'യൂസർനെയിം';

  @override
  String get usernameAvailable => 'യൂസർനെയിം ലഭ്യമാണ്';

  @override
  String get usernameTaken => 'യൂസർനെയിം നിലവിൽ മറ്റൊരാൾ ഉപയോഗിക്കുന്നു';

  @override
  String get addPhoto => 'ഫോട്ടോ ചേർക്കുക';

  @override
  String get changePhoto => 'ഫോട്ടോ മാറ്റുക';

  @override
  String get onboardingPermissionsTitle => 'അനുമതികൾ നൽകുക';

  @override
  String get onboardingPermissionsSubtitle =>
      'മെച്ചപ്പെട്ട സേവനം നൽകാൻ ഈ അനുമതികൾ ഞങ്ങളെ സഹായിക്കുന്നു';

  @override
  String get cameraPermission => 'ക്യാമറ';

  @override
  String get cameraPermissionDesc => 'ഫോട്ടോകളും വീഡിയോകളും എടുക്കുക';

  @override
  String get microphonePermission => 'മൈക്രോഫോൺ';

  @override
  String get microphonePermissionDesc =>
      'വീഡിയോകൾക്കായി ഓഡിയോ റെക്കോർഡ് ചെയ്യുക';

  @override
  String get notificationPermission => 'അറിയിപ്പുകൾ';

  @override
  String get notificationPermissionDesc => 'പുതിയ അപ്ഡേറ്റുകൾ അറിയുക';

  @override
  String get allowAll => 'എല്ലാം അനുവദിക്കുക';

  @override
  String get onboardingFollowTitle => 'നിങ്ങൾക്ക് അറിയാവുന്നവർ';

  @override
  String get onboardingFollowSubtitle =>
      'ആരംഭിക്കാൻ ചില അക്കൗണ്ടുകൾ ഫോളോ ചെയ്യുക';

  @override
  String get follow => 'ഫോളോ ചെയ്യുക';

  @override
  String get following => 'ഫോളോ ചെയ്യുന്നു';

  @override
  String get profileTitle => 'പ്രൊഫൈൽ';

  @override
  String get settings => 'ക്രമീകരണങ്ങൾ';

  @override
  String get gigRadius => 'ഗിഗ് പരിധി';

  @override
  String get showOnlyNearbyGigs => 'സമീപത്തെ ഗിഗുകൾ മാത്രം കാണിക്കുക';

  @override
  String get gigRadiusPreferenceSubtitle =>
      'വേഗത്തിൽ യാത്ര ചെയ്യാൻ നിങ്ങളുടെ ജോലി കണ്ടെത്തൽ സമീപ പ്രദേശത്തേക്ക് മാത്രം പരിമിതപ്പെടുത്തുന്നു.';

  @override
  String gigRadiusValue(int value) {
    return '$value കിലോമീറ്റർ';
  }

  @override
  String get turnOnCaptions => 'ക്യാപ്ഷനുകൾ ഓൺ ചെയ്യുക';

  @override
  String get showCaptionsWhileWatchingVideos =>
      'വീഡിയോകൾ കാണുമ്പോൾ ക്യാപ്ഷനുകൾ കാണിക്കുക';

  @override
  String get captionSize => 'ക്യാപ്ഷൻ വലുപ്പം';

  @override
  String get captionSizeSmall => 'ചെറുത്';

  @override
  String get captionSizeDefault => 'ഡിഫോൾട്ട്';

  @override
  String get captionSizeMedium => 'ഇടത്തരം';

  @override
  String get captionSizeLarge => 'വലുത്';

  @override
  String get captionSizeExtraLarge => 'വളരെ വലുത്';

  @override
  String get captionPreview => 'ക്യാപ്ഷൻ പ്രിവ്യൂ';

  @override
  String get captionsPreparingTitle => 'ക്യാപ്ഷനുകൾ തയ്യാറാക്കുന്നു';

  @override
  String get captionsPreparingMessage =>
      'ക്യാപ്ഷനുകൾ തയ്യാറായാൽ ഓപ്ഷനുകൾ ഇവിടെ കാണിക്കും.';

  @override
  String get helpSupport => 'സഹായവും പിന്തുണയും';

  @override
  String get about => 'വിവരം';

  @override
  String get welcomeToVihi => 'ViHi-യിലേക്ക് സ്വാഗതം!';

  @override
  String get logout => 'ലോഗ് ഔട്ട്';

  @override
  String get logoutConfirmTitle => 'ലോഗ് ഔട്ട്';

  @override
  String get logoutConfirmMessage =>
      'നിങ്ങൾക്ക് ലോഗ് ഔട്ട് ചെയ്യണമെന്ന് ഉറപ്പാണോ?';

  @override
  String get feedForYou => 'നിങ്ങൾക്കായി';

  @override
  String get feedFollowing => 'ഫോളോ ചെയ്യുന്നു';

  @override
  String get feedGigs => 'ജോലികൾ';

  @override
  String get quote => 'ബിഡ്';

  @override
  String get errorGeneric => 'എന്തോ തകരാർ സംഭവിച്ചു. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get errorNetwork =>
      'കണക്ഷൻ പിശക്. നിങ്ങളുടെ ഇൻ്റർനെറ്റ് പരിശോധിക്കുക.';

  @override
  String get offlineBannerMessage =>
      'നിങ്ങൾ ഓഫ്‌ലൈനിലാണ്. ചില ഫീച്ചറുകൾ പരിമിതമായിരിക്കാം.';

  @override
  String get errorInvalidOtp => 'അസാധുവായ OTP. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get pageNotFound => 'പേജ് കണ്ടെത്തിയില്ല';

  @override
  String get phoneNumber => 'ഫോൺ നമ്പർ';

  @override
  String get or => 'അല്ലെങ്കിൽ';

  @override
  String get signWithGoogle => 'Google ഉപയോഗിച്ച് സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get wrongCodeTryAgain => 'തെറ്റായ കോഡ്, വീണ്ടും ശ്രമിക്കുക';

  @override
  String get failedToGetIdToken => 'ID ടോക്കൺ ലഭിക്കുന്നതിൽ പരാജയപ്പെട്ടു';

  @override
  String get phoneNumberNotSet => 'ഫോൺ നമ്പർ സെറ്റ് ചെയ്തിട്ടില്ല';

  @override
  String get blockedAccounts => 'ബ്ലോക്ക് ചെയ്ത അക്കൗണ്ടുകൾ';

  @override
  String get unblock => 'അൺബ്ലോക്ക് ചെയ്യുക';

  @override
  String get editProfile => 'പ്രൊഫൈൽ എഡിറ്റ് ചെയ്യുക';

  @override
  String get fullName => 'പൂർണ്ണനാമം';

  @override
  String get gender => 'ലിംഗം';

  @override
  String get bioAbout => 'ബയോ / വിവരം';

  @override
  String get phoneNo => 'ഫോൺ നമ്പർ.';

  @override
  String get gigHistory => 'ജോലി ചരിത്രം';

  @override
  String get quoteHistory => 'ബിഡ് ചരിത്രം';

  @override
  String get profilePosts => 'പോസ്റ്റുകൾ';

  @override
  String get profileFollowers => 'ഫോളോവേഴ്സ്';

  @override
  String get profileRatings => 'റേറ്റിംഗുകൾ';

  @override
  String get profileGigs => 'ജോലികൾ';

  @override
  String get postUploadedSuccess => 'പോസ്റ്റ് വിജയകരമായി അപ്‌ലോഡ് ചെയ്തു!';

  @override
  String get videoFeedComingSoon => 'വീഡിയോ ഫീഡ് ഉടൻ വരുന്നു';

  @override
  String get connectBackendToLoadVideos =>
      'വീഡിയോകൾ ലോഡ് ചെയ്യാൻ ബാക്കെൻഡുമായി കണക്ട് ചെയ്യുക';

  @override
  String get addAudio => 'ഓഡിയോ ചേർക്കുക';

  @override
  String get royaltyFreeMusic => 'റോയൽറ്റി ഫ്രീ മ്യൂസിക്';

  @override
  String get browseBuiltInLibrary => 'ഞങ്ങളുടെ ലൈബ്രറി പരിശോധിക്കുക';

  @override
  String get yourMusic => 'നിങ്ങളുടെ മ്യൂസിക്';

  @override
  String get pickFromDevice => 'നിങ്ങളുടെ ഉപകരണത്തിൽ നിന്ന് തിരഞ്ഞെടുക്കുക';

  @override
  String get recordVoice => 'ശബ്ദം റെക്കോർഡ് ചെയ്യുക';

  @override
  String get recordYourOwnNarration =>
      'നിങ്ങളുടെ സ്വന്തം വിവരണം റെക്കോർഡ് ചെയ്യുക';

  @override
  String get add => 'ചേർക്കുക';

  @override
  String get segmentRemoved => 'സെഗ്‌മെന്റ് നീക്കം ചെയ്തു';

  @override
  String get segmentAdded => 'സെഗ്‌മെന്റ് ചേർത്തു!';

  @override
  String get audioRemoved => 'ഓഡിയോ നീക്കം ചെയ്തു';

  @override
  String get exportError => 'എക്സ്പോർട്ട് പിശക്';

  @override
  String get failedToRenderVideo => 'വീഡിയോ റെൻഡർ ചെയ്യുന്നതിൽ പരാജയപ്പെട്ടു';

  @override
  String get processingVideo => 'വീഡിയോ പ്രോസസ്സ് ചെയ്യുന്നു...';

  @override
  String get exporting => 'എക്സ്പോർട്ട് ചെയ്യുന്നു...';

  @override
  String get failedToDownloadMusic =>
      'മ്യൂസിക് ഡൗൺലോഡ് ചെയ്യുന്നതിൽ പരാജയപ്പെട്ടു. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get libraryMusicApplied => 'ലൈബ്രറി മ്യൂസിക് പ്രയോഗിച്ചു';

  @override
  String get camera => 'ക്യാമറ';

  @override
  String get gallery => 'ഗാലറി';

  @override
  String get cameraAccess => 'ക്യാമറ ആക്സസ്';

  @override
  String get photoLibraryAccess => 'ഫോട്ടോ ലൈബ്രറി ആക്സസ്';

  @override
  String get cameraAccessMessage =>
      'ViHi uses your camera so you can take a profile photo when you choose. This helps others recognize you.';

  @override
  String get photoLibraryAccessMessage =>
      'ViHi uses your photo library so you can choose a profile photo when you choose. This helps others recognize you.';

  @override
  String get openSettings => 'ക്രമീകരണങ്ങൾ തുറക്കുക';

  @override
  String get cameraDisabled => 'ക്യാമറ പ്രവർത്തനരഹിതമാക്കി';

  @override
  String get photosDisabled => 'ഫോട്ടോകൾ പ്രവർത്തനരഹിതമാക്കി';

  @override
  String get cameraDisabledMessage =>
      'ക്യാമറ ആക്സസ് പ്രവർത്തനരഹിതമാണ്. ഫോട്ടോ എടുക്കുന്നതിന് ദയവായി ക്രമീകരണങ്ങളിൽ ഇത് സജീവമാക്കുക.';

  @override
  String get photosDisabledMessage =>
      'ഫോട്ടോ ലൈബ്രറി ആക്സസ് പ്രവർത്തനരഹିതമാണ്. ഫോട്ടോ തിരഞ്ഞെടുക്കുന്നതിന് ദയവായി ക്രമീകരണങ്ങളിൽ ഇത് സജീവമാക്കുക.';

  @override
  String get deny => 'നിരസിക്കുക';

  @override
  String get ok => 'ശരി';

  @override
  String get inbox => 'ഇൻബോക്സ്';

  @override
  String get searchInbox => 'ഇൻബോക്സിൽ തിരയുക...';

  @override
  String get inboxFilterAll => 'എല്ലാം';

  @override
  String get inboxFilterUnread => 'വായിക്കാത്തത്';

  @override
  String get inboxFilterGigs => 'ഗിഗുകൾ';

  @override
  String get inboxWorkflowQuoteAccepted => 'ക്വോട്ട് സ്വീകരിച്ചു';

  @override
  String get inboxWorkflowHired => 'ഹയർ ചെയ്തു';

  @override
  String get inboxWorkflowStartRequested => 'ആരംഭിക്കാൻ അഭ്യർത്ഥിച്ചു';

  @override
  String get inboxWorkflowInProgress => 'നടന്നുകൊണ്ടിരിക്കുന്നു';

  @override
  String get inboxWorkflowCompletionRequested => 'പൂർത്തിയാക്കാൻ അഭ്യർത്ഥിച്ചു';

  @override
  String get inboxWorkflowReviewPending => 'റിവ്യൂ ബാക്കി';

  @override
  String get inboxWorkflowCancellationPending => 'റദ്ദാക്കൽ ബാക്കി';

  @override
  String get inboxWorkflowGigUpdate => 'ഗിഗ് അപ്ഡേറ്റ്';

  @override
  String inboxWorkflowActiveGigs(int count) {
    return '$count സജീവ ഗിഗുകൾ';
  }

  @override
  String get typeAMessage => 'സന്ദേശം ടൈപ്പ് ചെയ്യുക...';

  @override
  String get messages => 'സന്ദേശങ്ങൾ';

  @override
  String get noChatsYet => 'ചാറ്റുകൾ ഒന്നുമില്ല';

  @override
  String get noChatsDescription =>
      'നിങ്ങൾ ഒരാളുമായി ബന്ധപ്പെടുമ്പോൾ, നിങ്ങളുടെ സംഭാഷണങ്ങൾ ഇവിടെ കാണാം.';

  @override
  String get accept => 'സ്വീകരിക്കുക';

  @override
  String get reject => 'നിരസിക്കുക';

  @override
  String get decline => 'നിരസിക്കുക';

  @override
  String get connectionRequest => 'കണക്ഷൻ അഭ്യർത്ഥന';

  @override
  String get viewProfile => 'പ്രೊഫൈൽ കാണുക';

  @override
  String get hired => 'ജോലിക്ക് എടുത്തു';

  @override
  String get confirmHiring => 'ജോലിക്ക് എടുക്കുന്നത് സ്ഥിരീകരിക്കുക';

  @override
  String get confirmHiringTitle => 'നിങ്ങൾ ഒരാളെ ജോലിക്ക് എടുക്കാൻ പോകുന്നു';

  @override
  String get addPost => 'പോസ്റ്റ് ചേർക്കുക';

  @override
  String get newPost => 'പുതിയ പോസ്റ്റ്';

  @override
  String get createGigPost => 'ജോലി പോസ്റ്റ് സൃഷ്ടിക്കുക';

  @override
  String get selectMedia => 'മീഡിയ തിരഞ്ഞെടുക്കുക';

  @override
  String get nextStep => 'അടുത്തത്';

  @override
  String get alerts => 'അലേർട്ടുകൾ';

  @override
  String get noNotifications => 'അറിയിപ്പുകൾ ഒന്നുമില്ല';

  @override
  String get noNotificationsDescription =>
      'നിങ്ങൾക്ക് അറിയിപ്പുകൾ ലഭിക്കുമ്പോൾ അവ ഇവിടെ കാണാം.';

  @override
  String get ratingsAndReviews => 'റേറ്റിംഗുകളും റിവ്യൂകളും';

  @override
  String get notificationSettings => 'അറിയിപ്പ് ക്രമീകരണങ്ങൾ';

  @override
  String get language => 'ഭാಷ';

  @override
  String get locationSettings => 'ലൊക്കേഷൻ ക്രമീകരണങ്ങൾ';

  @override
  String get clearCache => 'കാഷെ മായ്‌ക്കുക';

  @override
  String get cacheCleared => 'കാഷെ മായ്‌ച്ചു';

  @override
  String get reportProblem => 'പ്രശ്നം റിപ്പോർട്ട് ചെയ്യുക';

  @override
  String get account => 'അക്കൗണ്ട്';

  @override
  String get preferences => 'മുൻഗണനകൾ';

  @override
  String get support => 'പിന്തുണ';

  @override
  String get continueToChat => 'ചാറ്റ് തുടരുക';

  @override
  String get youAreHired => 'നിങ്ങളെ ജോലിക്ക് എടുത്തിരിക്കുന്നു!';

  @override
  String get hiredExclamation => 'ജോലിക്ക് എടുത്തു!';

  @override
  String youHaveBeenHiredBy(String name) {
    return '$name നിങ്ങളെ ജോലിക്ക് എടുത്തിരിക്കുന്നു!\nജോലി തുടങ്ങാൻ സമയമായി.';
  }

  @override
  String hiringOfConfirmed(String name) {
    return '$name-നെ ജോലിക്ക് എടുക്കുന്നത് സ്ഥിരീകരിച്ചു!\nസഹായം ഉടൻ എത്തും.';
  }

  @override
  String get yesHire => 'അതെ, ജോലിക്ക് എടുക്കുക';

  @override
  String get confirmHiringQuestion =>
      'ജോലിക്ക് എടുക്കുന്നത് സ്ഥിരീകരിക്കുകയാണോ?';

  @override
  String areYouSureWantToHire(String name) {
    return '$name-നെ ജോലിക്ക് എടുക്കണമെന്ന്\nനിങ്ങൾക്ക് ഉറപ്പാണോ?';
  }

  @override
  String get notificationsDisabled => 'അറിയിപ്പുകൾ പ്രവർത്തനരഹിതമാണ്';

  @override
  String get notificationsDisabledMessage =>
      'അറിയിപ്പുകൾ പ്രവർത്തനരഹിതമാണ്. അപ്ഡേറ്റുകൾ ലഭിക്കാൻ ക്രമീകരണങ്ങളിൽ ഇത് സജീവമാക്കുക.';

  @override
  String get locationDisabled => 'ലൊക്കേഷൻ പ്രവർത്തനരഹിതമാണ്';

  @override
  String get locationDisabledMessage =>
      'ലൊക്കേഷൻ ആക്സസ് പ്രവർത്തനരഹിതമാണ്. ഈ സേവനം ഉപയോഗിക്കാൻ ക്രമീകരണങ്ങളിൽ ഇത് സജീവമാക്കുക.';

  @override
  String get reportUser => 'ഉപയോക്താവിനെ റിപ്പോർട്ട് ചെയ്യുക';

  @override
  String get reportUserMessage =>
      'ഈ ഉപയോക്താവിനെ റിപ്പോർട്ട് ചെയ്യാനുള്ള കാരണം തിരഞ്ഞെടുക്കുക.';

  @override
  String get report => 'റിപ്പോർട്ട്';

  @override
  String get reportWhyTitle =>
      'നിങ്ങൾ എന്തുകൊണ്ട് ഈ അക്കൗണ്ട് റിപ്പോർട്ട് ചെയ്യുന്നു?';

  @override
  String get reportWhySubtitle =>
      'നിങ്ങളുടെ റിപ്പോർട്ട് അജ്ഞാതമാണ്; അപകടസാധ്യതയുണ്ടെങ്കിൽ പ്രാദേശിക എമർജൻസി സേവനങ്ങളെ ബന്ധപ്പെടുക.';

  @override
  String get reportWhyPostTitle =>
      'നിങ്ങൾ എന്തിനാണ് ഈ പോസ്റ്റ് റിപ്പോർട്ട് ചെയ്യുന്നത്?';

  @override
  String get reportWhyPostSubtitle =>
      'നിങ്ങളുടെ റിപ്പോർട്ട് അജ്ഞാതമാണ്, മാത്രമല്ല ViHi സുരക്ഷിതമായി സൂക്ഷിക്കാൻ സഹായിക്കുകയും ചെയ്യുന്നു.';

  @override
  String get reportReasonFake => 'വ്യാജ അല്ലെങ്കിൽ മറ്റൊരാളെ അനുകരിക്കുന്നു';

  @override
  String get reportReasonScam => 'തട്ടിപ്പ് അല്ലെങ്കിൽ വഞ്ചനാപരമായ പ്രവർത്തനം';

  @override
  String get reportReasonMisleading =>
      'ദിഷ്ടിതെറ്റിക്കുന്ന സേവന നൽകുന്നയാളുടെ വിവരങ്ങൾ';

  @override
  String get reportReasonHarassment =>
      'ശല്യപ്പെടുത്തൽ അല്ലെങ്കിൽ അക്രമാസക്തമായ പെരുമാറ്റം';

  @override
  String get reportReasonSpam => 'സ്പാം അക്കൗണ്ട്';

  @override
  String get reportReasonIllegal =>
      'നിയമവിരുദ്ധമോ അപകടകരമോ ആയ സേവനങ്ങൾ വാഗ്ദാനം ചെയ്യുന്നു';

  @override
  String get reportReasonSuspicious => 'സംശയാസ്പദ പ്രവർത്തനം';

  @override
  String get reportReasonOther => 'മറ്റുള്ളവ';

  @override
  String get reportOtherPlaceholder =>
      'നിങ്ങളുടെ റിപ്പോർട്ട് കാരണം ഇവിടെ എഴുതുക.';

  @override
  String get reportThanksTitle => 'നിങ്ങളുടെ ഫീഡ്‌ബാക്കിന് നന്ദി';

  @override
  String get reportThanksMessage =>
      'ViHi സുരക്ഷിതമായി സൂക്ഷിക്കാൻ സഹായിച്ചതിന് നന്ദി. ഞങ്ങളുടെ ടീം ഈ റിപ്പോർട്ട് സമീകരിച്ച് ആവശ്യമെങ്കിൽ ഉചിതമായ നടപടി എടുക്കും.';

  @override
  String get reportThanksButton => 'ഹോം';

  @override
  String get reportAndBlock => 'റിപ്പോർട്ട് ചെയ്യുക, ബ്ലോക്ക് ചെയ്യുക';

  @override
  String blockUsername(String username) {
    return 'ബ്ലോക്ക് ചെയ്യുക $username';
  }

  @override
  String get blockUser => 'ഉപയോക്താവിനെ ബ്ലോക്ക് ചെയ്യുക';

  @override
  String get blockUserMessage =>
      'ഈ ഉപയോಕ್താവിനെ ബ്ലോക്ക് ചെയ്യണമെന്ന് ഉറപ്പാണೋ? നിങ്ങൾക്ക് ഇനി അവർ അയക്കുന്ന സന്ദേശങ്ങൾ ലഭിക്കില്ല.';

  @override
  String get chatSafetyActionError => 'ഈ നടപടി ഇപ്പോൾ പൂർത്തിയാക്കാനായില്ല.';

  @override
  String get chatSafetyStatusError =>
      'ഈ സംഭാഷണത്തിനുള്ള ബ്ലോക്ക് നില പരിശോധിക്കാനായില്ല.';

  @override
  String get chatDeleteChat => 'ചാറ്റ് ഇല്ലാതാക്കുക';

  @override
  String get chatDeleteChatTitle => 'ഈ ചാറ്റ് ഇല്ലാതാക്കണോ?';

  @override
  String get chatDeleteChatMessage =>
      'ഈ സംഭാഷണം നിങ്ങളുടെ ഇൻബോക്സിൽ നിന്ന് നീക്കംചെയ്യും.';

  @override
  String get chatDeleteChatSuccess => 'ചാറ്റ് ഇല്ലാതാക്കി';

  @override
  String chatUnblockTitle(String username) {
    return '$username നെ അൺബ്ലോക്ക് ചെയ്യണോ?';
  }

  @override
  String get chatUnblockMessage =>
      'അവർക്ക് വീണ്ടും നിങ്ങളെ സന്ദേശമയയ്ക്കാൻ കഴിയും.';

  @override
  String get chatBlockedByPeerTitle =>
      'ഈ അക്കൗണ്ടിലേക്ക് നിങ്ങൾക്ക് സന്ദേശമയയ്ക്കാൻ കഴിയില്ല';

  @override
  String get chatBlockedByPeerMessage =>
      'ഈ അക്കൗണ്ട് ഈ സംഭാഷണം നിയന്ത്രിച്ചിട്ടുണ്ട്.';

  @override
  String get chatBlockedByYouMessage =>
      'നിങ്ങൾ ഈ അക്കൗണ്ട് ബ്ലോക്ക് ചെയ്തിട്ടുണ്ട്. വീണ്ടും സന്ദേശമയയ്ക്കാൻ അൺബ്ലോക്ക് ചെയ്യുക.';

  @override
  String get chatBlockedSendMessageError =>
      'ഈ സംഭാഷണത്തിൽ ഇനി സന്ദേശങ്ങൾ അയയ്ക്കാൻ കഴിയില്ല.';

  @override
  String chatBlockSuccess(String username) {
    return '$username ബ്ലോക്ക് ചെയ്തു';
  }

  @override
  String chatUnblockSuccess(String username) {
    return '$username അൺബ്ലോക്ക് ചെയ്തു';
  }

  @override
  String get block => 'ബ്ലോക്ക്';

  @override
  String get shareProfile => 'പ്രൊഫൈൽ പങ്കിടുക';

  @override
  String get profileTabVideos => 'വീഡിയോകൾ';

  @override
  String get profileTabGigsPosted => 'പ്രസിദ്ധീകരിച്ച ജോലികൾ';

  @override
  String get profileTabGigsDone => 'പൂർത്തിയാക്കിയ ജോലികൾ';

  @override
  String get profileTabSaved => 'സംരക്ഷിച്ചതുകൾ';

  @override
  String get genderMale => 'ആൺ';

  @override
  String get genderFemale => 'പെൺ';

  @override
  String get genderOther => 'മറ്റുള്ളത്';

  @override
  String get genderPreferNotToSay => 'പറയാൻ ആഗ്രഹിക്കുന്നില്ല';

  @override
  String get dateOfBirth => 'ജനനത്തീയതി';

  @override
  String get country => 'രാജ്യം';

  @override
  String get change => 'മാറ്റുക';

  @override
  String nextUsernameChange(String date) {
    return 'അടുത്ത മാറ്റം: $date';
  }

  @override
  String get tapAgainToExit => 'പുറത്തുകടക്കാൻ വീണ്ടും ടാപ്പ് ചെയ്യുക';

  @override
  String get stopExportTitle => 'എക്സ്പോർട്ട് നിർത്തണോ?';

  @override
  String get backToEditorExportMessage =>
      'നിങ്ങൾ എഡിറ്ററിലേക്ക് മടങ്ങിയാൽ, നിലവിലെ എക്സ്പോർട്ട് നിർത്തുകയും പിന്നീട് വീണ്ടും ചെയ്യേണ്ടി വരികയും ചെയ്യും. മടങ്ങണോ?';

  @override
  String get backExportGoBackMessage =>
      'നിങ്ങൾ മടങ്ങുകയാണെങ്കിൽ എക്സ്പോർട്ട് നിൽക്കും. തുടരണോ?';

  @override
  String get goBack => 'മടങ്ങുക';

  @override
  String get stay => 'തുടരുക';

  @override
  String get select => 'തിരഞ്ഞെടുക്കുക';

  @override
  String get mediaPickerRecents => 'സമീപകാലത്തുള്ളവ';

  @override
  String get mediaPickerPhotos => 'ഫോട്ടോകൾ';

  @override
  String get mediaPickerVideos => 'വീഡിയോകൾ';

  @override
  String get mediaPickerAllAlbums => 'എല്ലാ ആൽബങ്ങളും';

  @override
  String get mediaPickerSelectAlbum => 'ആൽബം തിരഞ്ഞെടുക്കുക';

  @override
  String get updateReadyTitle => 'അപ്ഡേറ്റ് തയ്യാറാണ്';

  @override
  String get updateReadyMessage =>
      'ഏറ്റവും പുതിയ മാറ്റങ്ങൾ പ്രയോഗിക്കാൻ ഇപ്പോൾ വീണ്ടും ആരംഭിക്കുക.';

  @override
  String get restartNow => 'ഇപ്പോൾ വീണ്ടും ആരംഭിക്കുക';

  @override
  String get remindMeIn5Min => '5 മിനിറ്റിനുശേഷം ഓർമ്മപ്പെടുത്തുക';

  @override
  String get updateAvailableTitle => 'അപ്ഡേറ്റ് ലഭ്യമാണ്';

  @override
  String get updateAvailableMessage =>
      'പ്ലേ സ്റ്റോറിൽ പുതിയ പതിപ്പ് ലഭ്യമാണ്. ഏറ്റവും പുതിയ ഫീച്ചറുകൾ നേടാൻ ഇപ്പോൾ അപ്ഡേറ്റ് ചെയ്യുക.';

  @override
  String get update => 'അപ്ഡേറ്റ് ചെയ്യുക';

  @override
  String get appUpdate => 'ആപ്പ് അപ്ഡേറ്റ്';

  @override
  String get appStore => 'ആപ്പ് സ്റ്റോർ';

  @override
  String get playStore => 'പ്ലേ സ്റ്റോർ';

  @override
  String get shorebird => 'ഷോർബേർഡ്';

  @override
  String get appUpdateInstalledVersion => 'നിലവിലെ പതിപ്പ്';

  @override
  String get appUpdateCheckAgain => 'വീണ്ടും പരിശോധിക്കുക';

  @override
  String appUpdateCheckAgainCountdown(int seconds) {
    return '$seconds സെക്കൻഡിന് ശേഷം വീണ്ടും പരിശോധിക്കുക';
  }

  @override
  String get appUpdateStatusNotChecked => 'ഇനിയും പരിശോധിച്ചിട്ടില്ല';

  @override
  String get appUpdateStatusUnsupported => 'ലഭ്യമല്ല';

  @override
  String get appUpdateStatusChecking => 'അപ്ഡേറ്റുകൾ പരിശോധിക്കുന്നു...';

  @override
  String get appUpdateStatusUpToDate => 'ഏറ്റവും പുതിയ പതിപ്പിലാണ്';

  @override
  String get appUpdateStatusAvailable => 'അപ്ഡേറ്റ് ലഭ്യമാണ്';

  @override
  String get appUpdateStatusInProgress => 'അപ്ഡേറ്റ് പുരോഗമിക്കുന്നു';

  @override
  String get appUpdateStatusDownloaded => 'പൂർത്തിയാക്കാൻ തയ്യാറാണ്';

  @override
  String get appUpdateStatusOpenStore => 'പ്ലേ സ്റ്റോറിൽ തുറക്കുക';

  @override
  String get appUpdateStatusError => 'ഇപ്പോൾ പരിശോധിക്കാനായില്ല';

  @override
  String get appUpdateDownloadUpdate => 'ഇപ്പോൾ അപ്ഡേറ്റ് ചെയ്യുക';

  @override
  String get appUpdateRestartToInstall => 'പൂർത്തിയാക്കാൻ വീണ്ടും ആരംഭിക്കുക';

  @override
  String get appUpdateOpenPlayStore => 'പ്ലേ സ്റ്റോർ തുറക്കുക';

  @override
  String get appUpdateDownloadPatch => 'ഇപ്പോൾ അപ്ഡേറ്റ് ചെയ്യുക';

  @override
  String get appUpdateInstallNow => 'ഇപ്പോൾ ഇൻസ്റ്റാൾ ചെയ്യുക';

  @override
  String get appUpdateRequiredFromPlayStore => 'Play Storeൽ നിന്ന് ആവശ്യമാണ്';

  @override
  String get appUpdatePatchForCurrentVersion => 'നിലവിലെ പതിപ്പിനുള്ള പാച്ച്';

  @override
  String get appUpdateShorebirdOutdated => 'പാച്ച് ലഭ്യമാണ്';

  @override
  String get appUpdateShorebirdRestartRequired => 'വീണ്ടും ആരംഭിക്കണം';

  @override
  String get appUpdateShorebirdUnavailable => 'ഈ ബിൽഡിൽ ലഭ്യമല്ല';

  @override
  String get appUpdateShorebirdBlockedByPlayStore =>
      'പ്ലേ സ്റ്റോർ അപ്ഡേറ്റിനാണ് മുൻഗണന';

  @override
  String get appUpdateIosTitle => 'അപ്ഡേറ്റുകൾ ആപ്പ് സ്റ്റോർ വഴിയാണ് ലഭിക്കുക';

  @override
  String get appUpdateIosPlaceholder =>
      'iPhone-ൽ പുതിയ പതിപ്പുകൾ ഇൻസ്റ്റാൾ ചെയ്യാൻ ആപ്പ് സ്റ്റോർ ഉപയോഗിക്കുക. ഇതിനകം ഡൗൺലോഡ് ചെയ്ത അപ്ഡേറ്റ് പൂർത്തിയാക്കാൻ വീണ്ടും ആരംഭിക്കേണ്ടതുണ്ടെങ്കിൽ, അത് ഇവിടെ നിന്ന് ചെയ്യാം.';

  @override
  String get appUpdateCheckingMessage =>
      'നിങ്ങളുടെ ആപ്പിനായി പുതിയ പതിപ്പ് ലഭ്യമാണോ എന്ന് ഞങ്ങൾ പരിശോധിക്കുകയാണ്.';

  @override
  String get appUpdateUpToDateMessage =>
      'നിങ്ങൾക്ക് ഇതിനകം തന്നെ ആപ്പിന്റെ ഏറ്റവും പുതിയ ലഭ്യമായ പതിപ്പ് ഉണ്ട്.';

  @override
  String get appUpdateAvailableMessageSimple =>
      'ആപ്പിന്റെ പുതിയ പതിപ്പ് തയ്യാറാണ്. എല്ലാം പുതുക്കിയ നിലയിൽ നിലനിർത്താൻ ഇപ്പോൾ അപ്ഡേറ്റ് ചെയ്യുക.';

  @override
  String get appUpdateStoreRequiredCardMessage =>
      'Play Storeൽ പുതിയ നിർബന്ധിത പതിപ്പ് ലഭ്യമാണ്. പാച്ചുകളേക്കാൾ സ്റ്റോർ റിലീസുകൾ മുന്നിൽ നിൽക്കാൻ ഇപ്പോൾ ഇൻസ്റ്റാൾ ചെയ്യുക.';

  @override
  String get appUpdateStoreInProgressCardMessage =>
      'ആവശ്യമായ Play Store അപ്ഡേറ്റ് ഇതിനകം നടക്കുന്നു. അത് പൂർത്തിയാകുന്നതുവരെ ആപ്പ് തുറന്നുവെക്കുക.';

  @override
  String get appUpdateStoreInstallReadyCardMessage =>
      'ആവശ്യമായ Play Store അപ്ഡേറ്റ് ഇൻസ്റ്റാൾ പൂർത്തിയാക്കാൻ തയ്യാറാണ്.';

  @override
  String get appUpdateInProgressMessage =>
      'നിങ്ങളുടെ അപ്ഡേറ്റ് തയ്യാറാക്കുകയാണ്. അത് പൂർത്തിയാകുന്നതുവരെ ആപ്പ് തുറന്നുവെക്കുക.';

  @override
  String get appUpdateReadyMessage =>
      'അപ്ഡേറ്റ് ഡൗൺലോഡ് ചെയ്തു. ഇൻസ്റ്റാളേഷൻ പൂർത്തിയാക്കാൻ ആപ്പ് വീണ്ടും ആരംഭിക്കുക.';

  @override
  String get appUpdatePatchAvailableMessage =>
      'ഈ ഉപകരണത്തിൽ ഇതിനകം ഇൻസ്റ്റാൾ ചെയ്തിരിക്കുന്ന പതിപ്പിനായി ഒരു പാച്ച് ലഭ്യമാണ്.';

  @override
  String get appUpdatePatchReadyAutoRestartMessage =>
      'പാച്ച് തയ്യാറാണ്. ഇപ്പോൾ റീസ്റ്റാർട്ട് ചെയ്താൽ ആപ്പ് സ്വയം വീണ്ടും ആരംഭിക്കും.';

  @override
  String get appUpdateCloseAppToApply => 'പ്രയോഗിക്കാൻ ആപ്പ് അടയ്ക്കുക';

  @override
  String get appUpdateReopenManuallyMessage =>
      'അപ്ഡേറ്റ് ഡൗൺലോഡ് ചെയ്തു. ഇത് പ്രയോഗിക്കാൻ ആപ്പ് അടച്ച് വീണ്ടും തുറക്കുക.';

  @override
  String get appUpdateOpenStoreMessage =>
      'പ്ലേ സ്റ്റോറിൽ നിന്ന് ആപ്പിന്റെ ഏറ്റവും പുതിയ പതിപ്പ് നേടുക.';

  @override
  String get appUpdateStoreRequiredTitle => 'Play Storeൽ നിന്ന് ആവശ്യമാണ്';

  @override
  String get appUpdateStoreRequiredMessage =>
      'ഈ ആപ്പിന് ശരിയായ അപ്ഡേറ്റുകൾ തുടർന്നും ലഭിക്കാൻ പുതിയ സ്റ്റോർ പതിപ്പ് ആവശ്യമാണ്. തുടരാൻ Google Playയിൽ നിന്ന് അപ്ഡേറ്റ് ചെയ്യുക.';

  @override
  String get appUpdateStoreInstallRequiredTitle =>
      'ആവശ്യമായ Play Store അപ്ഡേറ്റ് പൂർത്തിയാക്കുക';

  @override
  String get appUpdateStoreInstallRequiredMessage =>
      'ആവശ്യമായ Play Store അപ്ഡേറ്റ് ഇൻസ്റ്റാൾ ചെയ്യാൻ തയ്യാറാണ്. ഈ ഉപകരണം ഏറ്റവും പുതിയ പിന്തുണയുള്ള പതിപ്പിൽ നിലനിർത്താൻ ഇപ്പോൾ ഇൻസ്റ്റാൾ പൂർത്തിയാക്കുക.';

  @override
  String get appUpdateUnsupportedBuildTitle => 'ഈ ബിൽഡിൽ അപ്ഡേറ്റുകൾ ലഭ്യമല്ല';

  @override
  String get appUpdateUnsupportedBuildMessage =>
      'ഇവിടെ അപ്ഡേറ്റുകൾ ലഭിക്കാൻ ഈ ഉപകരണത്തിൽ ആപ്പിന്റെ പ്ലേ സ്റ്റോർ പതിപ്പ് ഇൻസ്റ്റാൾ ചെയ്യുക.';

  @override
  String get appUpdateErrorMessage =>
      'ഇപ്പോൾ അപ്ഡേറ്റ് പരിശോധന പൂർത്തിയാക്കാനായില്ല. ദയവായി കുറച്ച് കഴിഞ്ഞ് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String appUpdateCurrentPatch(int number) {
    return 'നിലവിലെ പാച്ച്: $number';
  }

  @override
  String appUpdateNextPatch(int number) {
    return 'ഡൗൺലോഡ് ചെയ്ത പാച്ച്: $number';
  }

  @override
  String appUpdateAvailableVersionCode(int code) {
    return 'ലഭ്യമായ പതിപ്പ് കോഡ്: $code';
  }

  @override
  String appUpdateStalenessDays(int days) {
    return '$days ദിവസമായി ലഭ്യമാണ്';
  }

  @override
  String get shareWith => 'ഇതുമായി പങ്കിടുക';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get whatsappStatus => 'WhatsApp സ്റ്റാറ്റസ്';

  @override
  String get snapchat => 'Snapchat';

  @override
  String get copyLink => 'ലിങ്ക് പകർത്തുക';

  @override
  String get share => 'പങ്കിടുക';

  @override
  String get send => 'അയയ്ക്കുക';

  @override
  String get linkCopied => 'ലിങ്ക് ക്ലിപ്പ്ബോർഡിലേക്ക് പകർത്തി';

  @override
  String get gigRibbonView => 'കാണുക';

  @override
  String get gigDetailsUrgent => 'അടിയന്തിരം';

  @override
  String get gigDetailsGigCompleted => 'ജോലി പൂർത്തിയായി';

  @override
  String get gigDetailsGigInProgress => 'ജോലി നടക്കുന്നു';

  @override
  String get gigDetailsEngineerArriving => 'എഞ്ചിനീയർ വരുന്നു';

  @override
  String get gigDetailsGigStartPending => 'ജോലി ആരംഭിക്കാൻ താമസിക്കുന്നു';

  @override
  String get gigDetailsCancelGig => 'ജോലി റദ്ദാക്കുക';

  @override
  String get gigDetailsReject => 'നിരസിക്കുക';

  @override
  String get gigDetailsStart => 'ആരംഭിക്കുക';

  @override
  String get gigDetailsHire => 'നിയമിക്കുക';

  @override
  String get gigDetailsMarkAsDone => 'പൂർത്തിയായി അടയാളപ്പെടുത്തുക';

  @override
  String get gigHistoryAll => 'എല്ലാം';

  @override
  String get gigHistoryThisMonth => 'ഈ മാസം';

  @override
  String get gigHistoryCompleted => 'പൂർത്തിയായി';

  @override
  String get gigHistoryEmpty => 'ഇനിയും ജോലികളൊന്നുമില്ല.';

  @override
  String get quoteHistoryAll => 'എല്ലാം';

  @override
  String get quoteHistoryHired => 'ജോലിയില്‍ എടുത്തു';

  @override
  String get quoteHistoryPending => 'പെന്‍ഡിംഗ്';

  @override
  String get quoteHistoryRejected => 'നിരസിച്ചു';

  @override
  String get notificationsTitle => 'അറിയിപ്പുകൾ';

  @override
  String get notificationsPauseAllTitle => 'എല്ലാം നിർത്തുക';

  @override
  String get notificationsPauseAllSubtitle =>
      'എല്ലാ അറിയിപ്പുകളും താൽക്കാലികമായി നിർത്തുക';

  @override
  String get notificationsPushOnlyInfo =>
      'ഈ ക്രമീകരണങ്ങൾ പുഷ് നോട്ടിഫിക്കേഷനുകളെ മാത്രമേ ബാധിക്കൂ. ഇൻ-ആപ്പ് അലർട്ടുകളും ചാറ്റ് ബാനറുകളും ഇപ്പോഴും കാണിക്കും.';

  @override
  String get notificationsSystemAlerts => 'സിസ്റ്റം അലർട്ടുകൾ';

  @override
  String get notificationsSocialSection => 'സോഷ്യൽ';

  @override
  String get notificationsNewGigPostings => 'പുതിയ ജോബ് പോസ്റ്റിംഗ്‌കൾ';

  @override
  String get notificationsQuoteStatusUpdates => 'ബിഡ് നില പുതുക്കലുകൾ';

  @override
  String get notificationsLikes => 'ലൈക്കുകൾ';

  @override
  String get notificationsFollows => 'ഫോളോകൾ';

  @override
  String get notificationsMessagesSection => 'സന്ദേശങ്ങൾ';

  @override
  String get notificationsDirectMessages => 'നേരിട്ടുള്ള സന്ദേശങ്ങൾ';

  @override
  String get notificationsComments => 'അഭിപ്രായങ്ങൾ';

  @override
  String get notificationsMentions => 'പരാമർശങ്ങൾ';

  @override
  String get notificationsReplies => 'മറുപടികൾ';

  @override
  String get notificationsVideoSection => 'വീഡിയോ';

  @override
  String get notificationsVideoUpdates => 'വീഡിയോ അപ്‌ഡേറ്റുകൾ';

  @override
  String get notificationsPromotionSection => 'പ്രമോഷൻ';

  @override
  String get notificationsPersonalizedOffers => 'വ്യക്തിഗത ഓഫറുകൾ';

  @override
  String get notificationsNewsletter => 'ന്യൂസ്‌ലെറ്റർ';

  @override
  String get contactSupportIntro =>
      'താഴെ ഞങ്ങളെ ബന്ധപ്പെടുകയോ പ്രശ്നം റിപ്പോർട്ട് ചെയ്യുകയോ ചെയ്യൂ. ഞങ്ങളുടെ ടീം കഴിയുന്നത്ര വേഗം നിങ്ങളെ ബന്ധപ്പെടും.';

  @override
  String get contactSupportSectionCustomerSupport => 'കസ്റ്റമർ സപ്പോർട്ട്';

  @override
  String get contactSupportEmailLabel => 'ഇമെയിൽ വിലാസം';

  @override
  String get contactSupportEmailValue => 'hello@neosenth.com';

  @override
  String get contactSupportReportProblemSubtitle =>
      'ഇവിടെ ഒരു പ്രശ്നമോ സാങ്കേതിക പരാതിയോ സമർപ്പിക്കുക';

  @override
  String get helpSupportSectionContactUs => 'ഞങ്ങളുമായി ബന്ധപ്പെടുക';

  @override
  String get helpSupportSectionFaq => 'പതിവായി ചോദിക്കുന്ന ചോദ്യങ്ങൾ';

  @override
  String get helpSupportContactSupportButton => 'സപ്പോർട്ടുമായി ബന്ധപ്പെടുക';

  @override
  String get helpSupportFaqQ1 => 'ഒരു ജോലി എങ്ങനെ പോസ്റ്റ് ചെയ്യാം?';

  @override
  String get helpSupportFaqA1 =>
      'ഫീഡ് ടാബിൽ + ബട്ടൺ ടാപ്പ് ചെയ്യുക, അല്ലെങ്കിൽ തൊഴിലുകളുടെ സെക്ഷൻ തുറന്ന് \"ജോബ് പോസ്റ്റ് ചെയ്യുക\" ടാപ്പ് ചെയ്യുക. വിശദാംശങ്ങൾ പൂരിപ്പിച്ച് പ്രസിദ്ധീകരിക്കുക.';

  @override
  String get helpSupportFaqQ2 => 'ഏത് പേയ്‌മെന്റ് മാർഗങ്ങൾ പിന്തുണയ്ക്കുന്നു?';

  @override
  String get helpSupportFaqA2 =>
      'ഞങ്ങൾ കാർഡ്, UPI, ഡിജിറ്റൽ വാലറ്റ് മാർഗങ്ങളിലൂടെ പേയ്‌മെന്റ് സ്വീകരിക്കുന്നു. സെറ്റിംഗ്സിൽ നിന്ന് പേയ്‌മെന്റ് മാർഗങ്ങൾ ചേർക്കാനോ മാറ്റാനോ കഴിയും.';

  @override
  String get helpSupportFaqQ3 => 'എന്റെ അക്കൗണ്ട് എങ്ങനെ വെരിഫൈ ചെയ്യാം?';

  @override
  String get helpSupportFaqA3 =>
      'പ്രൊഫൈൽ പൂർത്തിയാക്കി മൊബൈൽ നമ്പർ ചേർക്കുക. ഐഡന്റിറ്റി സ്ഥിരീകരിക്കാൻ ഞങ്ങൾ OTP അല്ലെങ്കിൽ ലിങ്ക് അയയ്ക്കാം.';

  @override
  String get helpSupportFaqQ4 => 'ഞാൻ ഹയർ ചെയ്ത സേവനം റദ്ദാക്കാനാകുമോ?';

  @override
  String get helpSupportFaqA4 =>
      'അതെ. ജോലി തുടങ്ങുന്നതിന് മുമ്പ് ബന്ധപ്പെട്ട ജോബ് അല്ലെങ്കിൽ ബിഡ് വിശദാംശങ്ങൾ തുറന്ന് \"Cancel\" ഉപയോഗിക്കുക. റിഫണ്ട് ഞങ്ങളുടെ റദ്ദാക്കൽ നയത്തിന് അനുസരിച്ചിരിക്കും.';

  @override
  String get reportProblemIssueTitleLabel => 'ഇഷ്യു ടൈറ്റിൽ';

  @override
  String get reportProblemIssueTitleHint =>
      'ഉദാ: ജോബ് വീഡിയോ അപ്‌ലോഡ് ചെയ്യാൻ കഴിയുന്നില്ല';

  @override
  String get reportProblemDescriptionLabel => 'വിവരണം';

  @override
  String get reportProblemDescriptionHint => 'നിങ്ങളുടെ പ്രശ്നം ഇവിടെ എഴുതുക';

  @override
  String get reportProblemSupportingText => 'സഹായക ടെക്സ്റ്റ്';

  @override
  String get reportProblemUploadProofLabel => 'പ്രൂഫ് അപ്‌ലോഡ് ചെയ്യുക';

  @override
  String get reportProblemUploadButtonTitle => 'ഇമേജുകളോ വീഡിയോകളോ ചേർക്കുക';

  @override
  String get reportProblemUploadButtonSubtitle =>
      'പരമാവധി 3 ഫയലുകൾ (ഓരോന്നും 100MB വരെ)';

  @override
  String get reportProblemSubmitButton => 'സബ്മിറ്റ്';

  @override
  String get customerReviews => 'ഉപഭോക്തൃ അവലോകനങ്ങൾ';

  @override
  String get gigDetailsAccept => 'സ്വീകരിക്കുക';

  @override
  String get gigQuoteUnavailable => 'ബിഡ് (ലഭ്യമല്ല)';

  @override
  String get gigViewQuote => 'ബിഡ് കാണുക';

  @override
  String get gigQuoteAction => 'ബിഡ്';

  @override
  String get selectedDate => 'തിരഞ്ഞെടുത്ത തീയതി';

  @override
  String get myQuotesTitle => 'എന്റെ ബിഡുകൾ';

  @override
  String get quotesFilterAll => 'എല്ലാം';

  @override
  String get quotesFilterHired => 'ജോലിക്ക് എടുത്തു';

  @override
  String get quotesFilterPending => 'ബാക്കി ഉണ്ട്';

  @override
  String get quotesFilterRejected => 'നിരസിച്ചു';

  @override
  String get quotesNoQuotes => 'ഇതുവരെ ബിഡുകൾ ഇല്ല.';

  @override
  String get quotesCancelConfirmTitle => 'ഈ ബിഡ് റദ്ദാക്കണോ?';

  @override
  String get quotesCancelConfirmMessage =>
      'നിങ്ങൾക്ക് ഈ ബിഡ് റദ്ദാക്കണമെന്ന് ഉറപ്പാണോ? ഈ പ്രവർത്തനം മാറ്റാൻ കഴിയില്ല.';

  @override
  String get quotesKeepQuote => 'ബിഡ് നിലനിർത്തുക';

  @override
  String get quotesConfirmCancel => 'റദ്ദാക്കുന്നത് സ്ഥിരീകരിക്കുക';

  @override
  String get quotesCancelSuccess => 'ബിഡ് വിജയകരമായി റദ്ദാക്കി';

  @override
  String get quotesCancelError => 'ബിഡ് റദ്ദാക്കുന്നതിൽ പരാജയപ്പെട്ടു';

  @override
  String get quotesViewDetails => 'വിശദാംശങ്ങൾ കാണുക';

  @override
  String get quotesCancelling => 'റദ്ദാക്കുന്നു...';

  @override
  String get quotesCancelQuote => 'ബിഡ് റദ്ദാക്കുക';

  @override
  String get quotesStatusPending => 'ബാക്കി ഉണ്ട്';

  @override
  String get quotesStatusAccepted => 'സ്വീകരിച്ചു';

  @override
  String get quotesStatusRejected => 'നിരസിച്ചു';

  @override
  String get quotesStatusWithdrawn => 'പിൻവലിച്ചു';

  @override
  String get quotesStatusHired => 'നിയമിക്കപ്പെട്ടു';

  @override
  String get quotesStatusUnknown => 'അജ്ഞാതം';

  @override
  String get quoteDetailsYourAmount => 'നിങ്ങളുടെ ബിഡ് തുക';

  @override
  String get quoteDetailsGigDescription => 'ജോലി വിവരണം';

  @override
  String quoteDetailsSubmittedAt(String time) {
    return '$time മുമ്പ് സമർപ്പിച്ചു';
  }

  @override
  String get quoteDetailsEmployer => 'തൊഴിലുടമ';

  @override
  String get quoteDetailsRejectedMessage =>
      'ഈ ബിഡ് തിരഞ്ഞെടുക്കപ്പെട്ടില്ല. മറ്റ് ജോലികൾ അന്വേഷിക്കുകയും അപേക്ഷിക്കുന്നത് തുടരുകയും ചെയ്യുക.';

  @override
  String get quoteDetailsChatWithClient => 'ക്ലയന്റുമായി ചാറ്റ് ചെയ്യുക';

  @override
  String get gigDetailTitle => 'ജോലി';

  @override
  String get quotesSectionTitle => 'ബിഡുകൾ';

  @override
  String get couldNotLoadQuotes => 'ബിഡുകൾ ലോഡ് ചെയ്യാൻ കഴിഞ്ഞില്ല';

  @override
  String get quoteAcceptedMessage => 'ബിഡ് സ്വീകരിച്ചു';

  @override
  String get quoteRejectedMessage => 'ബിഡ് നിരസിച്ചു';

  @override
  String get failedToAcceptQuote => 'ബിഡ് സ്വീകരിക്കുന്നതിൽ പരാജയപ്പെട്ടു';

  @override
  String get failedToRejectQuote => 'ബിഡ് നിരസിക്കുന്നതിൽ പരാജയപ്പെട്ടു';

  @override
  String get hiredSuccessMessage =>
      'നിയമിക്കപ്പെട്ടു! നിങ്ങൾക്ക് സംഭാഷണത്തിൽ ചാറ്റ് ചെയ്യാം.';

  @override
  String get failedToHire => 'നിയമിക്കുന്നതിൽ പരാജയപ്പെട്ടു';

  @override
  String get quoterLabel => 'ബിഡർ';

  @override
  String get chatAction => 'ചാറ്റ്';

  @override
  String get gigNotFound => 'ജോലി കണ്ടെത്താനായില്ല';

  @override
  String gigQuoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ബിഡുകൾ',
      one: '1 ബിഡ്',
    );
    return '$_temp0';
  }

  @override
  String get gigPostedByYou =>
      'നിങ്ങൾ ഈ ജോലി പോസ്റ്റ് ചെയ്തിട്ടുണ്ട്. ജോലി വിശദാംശങ്ങളിൽ നിന്ന് ബിഡുകൾ കാണുക.';

  @override
  String get gigQuotedingClosed => 'ഈ ജോലിക്കുള്ള ബിഡ്ഡിംഗ് അവസാനിച്ചു.';

  @override
  String quotesLeftToday(int count) {
    return 'ഇന്ന് ബാക്കിയുള്ള ബിഡുകൾ: $count';
  }

  @override
  String get noQuotesLeftToday =>
      'നിങ്ങൾക്ക് ഇന്ന് ബിഡുകളൊന്നും ബാക്കിയില്ല. നാളെ വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get quoteAmountLabel => 'തുക (INR)';

  @override
  String get quotePitchLabel => 'പിച്ച് (ഓപ്ഷണൽ)';

  @override
  String get submitQuoteAction => 'ബിഡ് സമർപ്പിക്കുക';

  @override
  String get enterValidAmount => 'സാധുവായ ഒരു തുക നൽകുക';

  @override
  String get pitchTooLong => 'പിച്ച് വളരെ വലുതാണ്';

  @override
  String get quoteQueuedOffline => 'ഓൺലൈൻ ആകുമ്പോൾ ബിഡ് സമർപ്പിക്കപ്പെടും';

  @override
  String get quotePlacedSuccess => 'ബിഡ് വിജയകരമായി സമർപ്പിച്ചു';

  @override
  String get quoteSourceUnavailable =>
      'ഉറവിട വീഡിയോ ലഭ്യമല്ല. ഈ ജോലിക്ക് ഇനി ബിഡുകൾ സ്വീകരിക്കാൻ കഴിയില്ല.';

  @override
  String get quotePlaceError => 'ബിഡ് സമർപ്പിക്കുന്നതിൽ പരാജയപ്പെട്ടു';

  @override
  String get quotesQuotaUnavailable => 'ക്വോട്ട ലഭ്യമല്ല';

  @override
  String get quotesTimeJustNow => 'ഇപ്പോൾ';

  @override
  String quotesTimeMinsAgo(int minutes) {
    return '$minutes മിനിറ്റ് മുമ്പ്';
  }

  @override
  String quotesTimeHrsAgo(int hours) {
    return '$hours മണിക്കൂർ മുമ്പ്';
  }

  @override
  String quotesTimeDaysAgo(int days) {
    return '$days ദിവസം മുമ്പ്';
  }

  @override
  String quotesLeft(int left, int total) {
    return '$left/$total ബാക്കിയുണ്ട്';
  }

  @override
  String get gigLabel => 'ജോലി';

  @override
  String quoteCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ബിഡുകൾ',
      one: '1 ബിഡ്',
    );
    return '$_temp0';
  }

  @override
  String get remoteLabel => 'റിമോട്ട്';

  @override
  String distanceAwayLabel(int km) {
    return '$km കിലോമീറ്റർ അകലെ';
  }

  @override
  String get moreLabel => 'കൂടുതൽ';

  @override
  String get lessLabel => 'കുറച്ച്';

  @override
  String get editPostLabel => 'പോസ്റ്റ് എഡിറ്റ് ചെയ്യുക';

  @override
  String get deletePostLabel => 'നീക്കം ചെയ്യുക';

  @override
  String get deleteVideoTitle => 'വീഡിയോ നീക്കം ചെയ്യുക';

  @override
  String get deleteVideoConfirmation =>
      'നിങ്ങൾക്ക് ഈ വീഡിയോ നീക്കം ചെയ്യണമെന്ന് ഉറപ്പാണോ? ഈ പ്രവർത്തനം മാറ്റാൻ കഴിയില്ല.';

  @override
  String get notInterestedInPost => 'ഈ പോസ്റ്റിൽ താൽപ്പര്യമില്ല';

  @override
  String get reportLabel => 'റിപ്പോർട്ട്';

  @override
  String get interestedInPost => 'ഈ പോസ്റ്റിൽ താൽപ്പര്യമുണ്ട്';

  @override
  String get notInterestedInVideo => 'എനിക്ക് ഈ വീഡിയോയിൽ താൽപ്പര്യമില്ല';

  @override
  String notInterestedInCreator(String username) {
    return 'എനിക്ക് @$username-ൽ താൽപ്പര്യമില്ല';
  }

  @override
  String get alreadySeenVideo => 'ഞാൻ ഈ വീഡിയോ മുമ്പ് കണ്ടിട്ടുണ്ട്';

  @override
  String get otherLabel => 'മറ്റുള്ളവ';

  @override
  String get notInterestedTitle => 'താൽപ്പര്യമില്ല';

  @override
  String get reportReasonHateSpeech => 'വിദ്വേഷ പ്രസംഗം';

  @override
  String get reportReasonViolence => 'അക്രമം';

  @override
  String get reportReasonNudity => 'നഗ്നത';

  @override
  String get reportReasonMisinformation => 'തെറ്റായ വിവരങ്ങൾ';

  @override
  String get reportReasonCopyright => 'പകർപ്പവകാശം';

  @override
  String get reportReasonSelfHarm => 'സ്വയം ഉപദ്രവിക്കൽ';

  @override
  String get reportVideoReasonFake =>
      'വ്യാജമായത് അല്ലെങ്കിൽ തെറ്റിദ്ധരിപ്പിക്കുന്നത്';

  @override
  String get reportVideoReasonScam => 'വഞ്ചന അല്ലെങ്കിൽ സ്കാം';

  @override
  String get reportVideoReasonInappropriate =>
      'അനുയോജ്യമല്ലാത്തതോ ആക്ഷേപകരമായതോ ആയ ഉള്ളടക്കം';

  @override
  String get reportVideoReasonDangerous =>
      'അപകടകരമായ അല്ലെങ്കിൽ നിയമവിരുദ്ധമായ പ്രവർത്തനം';

  @override
  String get reportVideoReasonHarassment =>
      'ഉപദ്രവം അല്ലെങ്കിൽ അധിക്ഷേപകരമായ ഭാഷ';

  @override
  String get reportVideoReasonNudity => 'നഗ്നത അല്ലെങ്കിൽ ലൈംഗിക പ്രവർത്തനം';

  @override
  String get reportVideoReasonPrivacy => 'സ്വകാര്യതയുടെ ലംഘനം';

  @override
  String get originalSoundLabel => 'ഒറിജിനൽ സൗണ്ട്';

  @override
  String get creatorLabel => 'സ്രഷ്ടാവ്';

  @override
  String get userLabel => 'ഉപയോക്താവ്';

  @override
  String get searchHint => 'തിരയുക';

  @override
  String get copyLinkLabel => 'ലിങ്ക് കോപ്പി ചെയ്യുക';

  @override
  String get whatsappLabel => 'WhatsApp';

  @override
  String get smsLabel => 'SMS';

  @override
  String get facebookLabel => 'Facebook';

  @override
  String get threadsLabel => 'Threads';

  @override
  String get moreShareLabel => 'കൂടുതൽ';

  @override
  String get linkCopiedMessage => 'ലിങ്ക് ക്ലിപ്പ്ബോർഡിലേക്ക് കോപ്പി ചെയ്തു';

  @override
  String get commentsTitle => 'കമന്റുകൾ';

  @override
  String get noCommentsMessage => 'ഇതുവരെ കമന്റുകൾ ഒന്നുമില്ല.';

  @override
  String get writeCommentHint => 'നിങ്ങൾ ഇതിനെക്കുറിച്ച് എന്ത് ചിന്തിക്കുന്നു?';

  @override
  String get replyAction => 'മറുപടി നൽകുക';

  @override
  String viewReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count മറുപടികൾ കാണുക',
      one: '1 മറുപടി കാണുക',
    );
    return '$_temp0';
  }

  @override
  String get hideReplies => 'മറുപടികൾ മറയ്ക്കുക';

  @override
  String get editCommentAction => 'കമന്റ് എഡിറ്റ് ചെയ്യുക';

  @override
  String get deleteCommentAction => 'കമന്റ് ഡിലീറ്റ് ചെയ്യുക';

  @override
  String get deleteCommentTitle => 'കമന്റ് ഡിലീറ്റ് ചെയ്യണോ?';

  @override
  String get deleteCommentConfirmation => 'ഈ കമന്റ് നീക്കം ചെയ്യപ്പെടും.';

  @override
  String get reportCommentTitle => 'കമന്റ് റിപ്പോർട്ട് ചെയ്യുക';

  @override
  String get commentReportedMessage =>
      'കമന്റ് റിപ്പോർട്ട് ചെയ്തു. കമ്മ്യൂണിറ്റിയെ സുരക്ഷിതമായി സൂക്ഷിക്കാൻ സഹായിച്ചതിന് നന്ദി.';

  @override
  String get alreadyReportedComment =>
      'നിങ്ങൾ നേരത്തെ തന്നെ ഈ കമന്റ് റിപ്പോർട്ട് ചെയ്തിട്ടുണ്ട്.';

  @override
  String commentTooLongError(int max) {
    return 'കമന്റ് $max അക്ഷരങ്ങളിൽ കൂടാൻ പാടില്ല';
  }

  @override
  String replyingToLabel(String username) {
    return '@$username-ന് മറുപടി നൽകുന്നു';
  }

  @override
  String get editingCommentLabel => 'കമന്റ് എഡിറ്റ് ചെയ്യുന്നു';

  @override
  String get alertsFilterAll => 'എല്ലാം';

  @override
  String get alertsFilterQuotes => 'ക്വോട്ട്';

  @override
  String get alertsFilterLikes => 'ലൈക്കുകൾ';

  @override
  String get alertsFilterComments => 'കമന്റുകൾ';

  @override
  String get alertsFilterFollowers => 'ഫോളോവേഴ്സ്';

  @override
  String get alertTitleNewLike => 'പുതിയ ലൈക്ക്';

  @override
  String get alertTitleNewComment => 'പുതിയ കമന്റ്';

  @override
  String get alertTitleMention => 'പരാമർശം';

  @override
  String get alertTitleReply => 'മറുപടി';

  @override
  String get alertTitleNewFollower => 'പുതിയ ഫോളോവർ';

  @override
  String get alertTitleNewMessage => 'പുതിയ സന്ദേശം';

  @override
  String get alertTitleVideoReady => 'വീഡിയോ തയ്യാറാണ്';

  @override
  String get alertTitleMilestone => 'നാഴികക്കല്ല്';

  @override
  String get alertTitleAlert => 'അലെർട്';

  @override
  String get alertTitleQuoteAlert => 'ക്വോട്ട് അലർട്ട്';

  @override
  String get alertSubtitleNewFollowerNoActor =>
      'നിങ്ങൾക്ക് പുതിയ ഫോളോവർ ഉണ്ട്.';

  @override
  String alertSubtitleNewFollowerActor(String actor) {
    return '$actor നിങ്ങളെ പിന്തുടരാൻ തുടങ്ങി.';
  }

  @override
  String get alertSubtitleDefaultNoActor =>
      'നിങ്ങൾക്ക് പുതിയ അപ്‌ഡേറ്റ് ഉണ്ട്.';

  @override
  String alertSubtitleDefaultActor(String actor) {
    return '$actor ഒരു അപ്‌ഡേറ്റ് അയച്ചു.';
  }

  @override
  String get alertQuoteBestMatch => 'ഏറ്റവും അനുയോജ്യമായത്';

  @override
  String get alertQuoteHighlyRated => 'ഉയർന്ന റേറ്റിംഗ്';

  @override
  String alertQuoteSubtitle(String actor) {
    return '$actor ഒരു ക്വോട്ട് അയച്ചു.';
  }

  @override
  String get alertQuoteSubtitleFallback => 'ആരോ ഒരു ക്വോട്ട് അയച്ചു.';

  @override
  String get alertQuoteOutcomeAccepted => 'നിങ്ങളുടെ ക്വോട്ട് സ്വീകരിച്ചു.';

  @override
  String get alertQuoteOutcomeRejected =>
      'നിങ്ങളുടെ ക്വോട്ട് തിരഞ്ഞെടുക്കപ്പെട്ടില്ല.';

  @override
  String get alertQuoteQuotaRefunded => 'നിങ്ങളുടെ ക്വോട്ടാ തിരികെ ലഭിച്ചു.';

  @override
  String get alertSectionToday => 'ഇന്ന്';

  @override
  String get alertSectionYesterday => 'ഇന്നലെ';

  @override
  String get alertSectionLast7Days => 'കഴിഞ്ഞ 7 ദിവസം';

  @override
  String get alertSectionOlder => 'പഴയത്';

  @override
  String get alertActorAnd => 'കൂടാതെ';

  @override
  String alertActorOthers(int count) {
    return '$count പേർ';
  }

  @override
  String get alertTailLikedYourVideo => 'നിങ്ങളുടെ വീഡിയോ ലൈക്ക് ചെയ്തു';

  @override
  String get alertTailStartedFollowingYou => 'നിങ്ങളെ പിന്തുടരാൻ തുടങ്ങി';

  @override
  String get alertTailCommented => 'കമന്റ് ചെയ്തു:';

  @override
  String get alertTailCommentedOnYourVideo =>
      'നിങ്ങളുടെ വീഡിയോയിൽ കമന്റ് ചെയ്തു';

  @override
  String get alertTailMentionedYou => 'നിങ്ങളെ പരാമർശിച്ചു:';

  @override
  String get alertTailMentionedYouInComments =>
      'കമന്റുകളിൽ നിങ്ങളെ പരാമർശിച്ചു';

  @override
  String get alertTailRepliedToYourComment => 'നിങ്ങളുടെ കമന്റിന് മറുപടി നൽകി.';

  @override
  String get alertTailRepliedToYourCommentGrouped =>
      'നിങ്ങളുടെ കമന്റിന് മറുപടി നൽകി';

  @override
  String get alertTailSentAQuote => 'ഒരു ക്വോട്ട് അയച്ചു.';

  @override
  String get alertTailSharedYourVideo => 'നിങ്ങളുടെ വീഡിയോ ഷെയർ ചെയ്തു';

  @override
  String get alertQuoteAccepted => 'സ്വീകരിച്ചു';

  @override
  String get alertQuoteDenied => 'നിരസിച്ചു';

  @override
  String get alertQuoteCompleted => 'പൂർത്തിയായി';

  @override
  String get alertActionAccept => 'സ്വീകരിക്കുക';

  @override
  String get alertActionDeny => 'നിരസിക്കുക';

  @override
  String get alertActionChat => 'ചാറ്റ്';

  @override
  String get alertActionOpen => 'തുറക്കുക';

  @override
  String get alertActionView => 'കാണുക';

  @override
  String get alertActionProfile => 'പ്രൊഫൈൽ';

  @override
  String get alertActionDefault => 'പ്രവർത്തനം';

  @override
  String get alertActionMessage => 'സന്ദേശം';

  @override
  String get alertActionFollowBack => 'തിരികെ പിന്തുടരുക';

  @override
  String get viewQuoteTitle => 'ക്വോട്ട് കാണുക';

  @override
  String get viewQuoteQuotedPrice => 'ക്വോട്ട് ചെയ്ത വില';

  @override
  String get viewQuoteWithdrawn => 'പിൻവലിച്ചു';

  @override
  String get chatUnknownUser => 'അജ്ഞാതം';

  @override
  String get chatPeerUnknown => 'ചാറ്റ്';

  @override
  String get chatPeerLoadFailed => 'പ്രൊഫൈൽ ലോഡ് ചെയ്യാൻ കഴിഞ്ഞില്ല';

  @override
  String get chatPeerOnline => 'ഓൺലൈൻ';

  @override
  String chatPeerLastSeen(String time) {
    return 'അവസാനം കണ്ടത് $time';
  }

  @override
  String get searchGigsPeopleOrServices =>
      'ജോലികൾ, ആളുകൾ അല്ലെങ്കിൽ സേവനങ്ങൾ തിരയുക...';

  @override
  String get searchHintShort => 'തിരയുക';

  @override
  String get recentSearchesTitle => 'സമീപകാലം';

  @override
  String get suggestionsTitle => 'നിർദേശങ്ങൾ';

  @override
  String get continueTypingPrompt => 'നിർദേശങ്ങൾ കാണാൻ ടൈപ്പ് ചെയ്യുക.';

  @override
  String get searchOverlayEmptyMessage =>
      'ജോലികൾ, ആളുകൾ, അല്ലെങ്കിൽ വിഷയങ്ങൾ തിരയുക.';

  @override
  String get seeAllLabel => 'എല്ലാം കാണുക';

  @override
  String get searchActionLabel => 'തിരയുക';

  @override
  String get retryLabel => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get noResultsFoundLabel => 'ഫലങ്ങളൊന്നും കണ്ടെത്തിയില്ല';

  @override
  String get videosTabLabel => 'വീഡിയോകൾ';

  @override
  String get peopleTabLabel => 'ആൾക്കാർ';

  @override
  String get topicsTabLabel => 'വിഷയങ്ങൾ';

  @override
  String get urgentJobsTitle => 'തൽക്ഷണ ജോലികൾ';

  @override
  String get nearbyJobsTitle => 'സമീപത്തെ ജോലികൾ';

  @override
  String get remoteHybridJobsTitle => 'റിമോട്ട് & ഹൈബ്രിഡ്';

  @override
  String get discoverEmptyStateMessage =>
      'ഇവിടെ കാണിക്കാൻ ഒന്നും ഇതുവരെ കണ്ടെത്തിയിട്ടില്ല.';

  @override
  String get discoverPeopleEmptyMessage => 'ഇനിയും ആളുകളുടെ നിർദേശങ്ങളില്ല.';

  @override
  String get discoverTopicsEmptyMessage => 'ഇനിയും വിഷയ നിർദേശങ്ങളില്ല.';

  @override
  String get locationPermissionNeededTitle =>
      'സമീപത്തെ ജോലികൾക്കായി ലൊക്കേഷൻ ഓണാക്കുക';

  @override
  String get locationPermissionNeededMessage =>
      'സമീപത്തെ ഓൺ-സൈറ്റ് ഗിഗുകളും മികച്ച പ്രാദേശിക നിർദേശങ്ങളും ലഭിക്കാൻ ലൊക്കേഷൻ ആക്സസ് ഓണാക്കുക.';

  @override
  String get locationServiceOffTitle => 'ലൊക്കേഷൻ സേവനങ്ങൾ ഓണാക്കുക';

  @override
  String get locationServiceOffMessage =>
      'ലൊക്കേഷൻ സേവനങ്ങൾ ഇപ്പോൾ ഓഫ് ആയതിനാൽ സമീപത്തെ ജോലി വിഭാഗങ്ങൾ പരിമിതമായിരിക്കാം.';

  @override
  String kmAwayLabel(int count) {
    return '$count കിലോമീറ്റർ അകലെ';
  }

  @override
  String postsCountLabel(String count) {
    return '$count പോസ്റ്റുകൾ';
  }

  @override
  String viewsCountLabel(String count) {
    return '$count കാഴ്ചകൾ';
  }

  @override
  String likesCountLabel(String count) {
    return '$count ലൈക്കുകൾ';
  }

  @override
  String get tryAgain => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get useCamera => 'ക്യാമറ ഉപയോഗിക്കുക';

  @override
  String get useGallery => 'ഗാലറി ഉപയോഗിക്കുക';

  @override
  String get photosTab => 'ഫോട്ടോകൾ';

  @override
  String get albumsTab => 'ആൽബങ്ങൾ';

  @override
  String get permissionNotificationPrimerMessage =>
      'ViHi uses notifications to keep you updated about messages, quotes, and activity that matters to you.';

  @override
  String get permissionNotificationPrimerFooter =>
      'സ്വകാര്യത ആദ്യം: ഇത് നിങ്ങൾക്ക് ഏത് സമയത്തും സെറ്റിംഗ്സിൽ മാറ്റാം.';

  @override
  String get permissionMicrophonePrimerMessage =>
      'ViHi uses your microphone when you record voiceovers or videos with sound.';

  @override
  String get permissionMicrophonePrimerFooter =>
      'സ്വകാര്യത ആദ്യം: നിങ്ങൾ റെക്കോർഡ് ചെയ്യാൻ തിരഞ്ഞെടുക്കുമ്പോൾ മാത്രമേ ശബ്ദം പകർത്തൂ.';

  @override
  String get permissionPhotosPrimerMessage =>
      'ViHi uses your photo library so you can browse photos and videos when you choose to share or update content.';

  @override
  String get permissionCameraPrimerMessage =>
      'ViHi uses your camera so you can capture photos and videos when you choose to create content.';

  @override
  String get permissionLocationTitle => 'ലൊക്കേഷൻ ആക്സസ്';

  @override
  String get permissionLocationPrimerMessage =>
      'ViHi uses your location to tag posts, improve nearby matches, and support location-based features when you use them.';

  @override
  String get permissionMicrophoneBlockedTitle => 'മൈക്രോഫോൺ പ്രവർത്തനരഹിതമാണ്';

  @override
  String get permissionMicrophoneBlockedMessage =>
      'മൈക്രോഫോൺ ആക്സസ് പ്രവർത്തനരഹിതമാണ്. ശബ്ദം റെക്കോർഡ് ചെയ്യാൻ അത് സെറ്റിംഗ്സിൽ പ്രവർത്തനക്ഷമമാക്കുക.';

  @override
  String get permissionMicrophoneRequired =>
      'ശബ്ദം റെക്കോർഡ് ചെയ്യാൻ മൈക്രോഫോൺ ആക്സസ് ആവശ്യമാണ്.';

  @override
  String get mediaPickerPermissionMessage =>
      'ViHi uses your photo library so you can browse photos and videos.';

  @override
  String get mediaPickerPermissionBlockedMessage =>
      'ഫോട്ടോ ആക്സസ് ഓഫ് ആണ്. നിങ്ങളുടെ ലൈബ്രറി തുടർന്നു ബ്രൗസ് ചെയ്യാൻ സെറ്റിംഗ്സ് തുറക്കുക.';

  @override
  String get mediaPickerNoAlbumsFound => 'ആൽബങ്ങൾ ഒന്നും കണ്ടെത്തിയില്ല.';

  @override
  String get cameraScreenPermissionMessage =>
      'ViHi uses your camera so you can capture photos and videos in ViHi.';

  @override
  String mediaPickerSelectedCount(int count) {
    return '$count എണ്ണം തിരഞ്ഞെടുത്തു';
  }

  @override
  String get mediaPickerHdLabel => 'HD';

  @override
  String get cameraModeVideo => 'വീഡിയോ';

  @override
  String get cameraModePhoto => 'ഫോട്ടോ';

  @override
  String get createPostLocationPermissionRequiredMessage =>
      'പോസ്റ്റുകൾ സൃഷ്ടിക്കാനും AI വിശകലനം പ്രവർത്തിപ്പിക്കാനും ലൊക്കേഷൻ ആക്സസ് ആവശ്യമാണ്.';

  @override
  String get createPostInProgressMessage =>
      'നിലവിലെ പോസ്റ്റ് പൂർത്തിയാകുന്നത് വരെ ദയവായി കാത്തിരിക്കുക.';

  @override
  String get createPostDialogTitle =>
      'നിങ്ങൾ എന്താണ്\nപോസ്റ്റ് ചെയ്യാൻ ആഗ്രഹിക്കുന്നത്?';

  @override
  String get createPostNormalOptionTitle => 'സാധാരണ പോസ്റ്റ്';

  @override
  String get createPostNormalOptionSubtitle => 'ഒരു സാധാരണ വീഡിയോ പങ്കിടുക';

  @override
  String get createPostGigOptionTitle => 'ഗിഗ് പോസ്റ്റ്';

  @override
  String get createPostGigOptionSubtitle => 'ഗിഗ് വീഡിയോ പങ്കിടുക';

  @override
  String get alertGenericLikedYourVideo =>
      'നിങ്ങളുടെ വീഡിയോ ലൈക്ക് ചെയ്യപ്പെട്ടു';

  @override
  String get alertGenericStartedFollowingYou => 'നിങ്ങൾക്ക് പുതിയ ഫോളോവർ ഉണ്ട്';

  @override
  String get alertGenericCommented => 'പുതിയ കമന്റ്:';

  @override
  String get alertGenericCommentedOnYourVideo =>
      'നിങ്ങളുടെ വീഡിയോയിൽ പുതിയ കമന്റ് വന്നു';

  @override
  String get alertGenericMentionedYou => 'നിങ്ങളെ പരാമർശിച്ചു:';

  @override
  String get alertGenericMentionedYouInComments =>
      'കമന്റുകളിൽ നിങ്ങളെ പരാമർശിച്ചു';

  @override
  String get alertGenericRepliedToYourComment =>
      'നിങ്ങളുടെ കമന്റിന് പുതിയ മറുപടി ലഭിച്ചു.';

  @override
  String get alertGenericRepliedToYourCommentGrouped =>
      'നിങ്ങളുടെ കമന്റിന് പുതിയ മറുപടി ലഭിച്ചു';

  @override
  String get alertGenericSentAQuote => 'ആരോ ഒരു ക്വോട്ട് അയച്ചു.';

  @override
  String get alertGenericSharedYourVideo =>
      'നിങ്ങളുടെ വീഡിയോ ഷെയർ ചെയ്യപ്പെട്ടു';

  @override
  String chatBlockTitle(String username) {
    return '$username നെ ബ്ലോക്ക് ചെയ്യണോ?';
  }

  @override
  String get chatBlockDescription =>
      'അവർക്ക് ഇനി നിങ്ങളെ മെസേജ് ചെയ്യാനും, വിളിക്കാനും, ചാറ്റിൽ നിങ്ങളുടെ പ്രൊഫൈൽ കണ്ടെത്താനും കഴിയില്ല.';

  @override
  String get chatAlsoReportLabel => 'റിപ്പോർട്ടും ചെയ്യുക';

  @override
  String get chatAlsoReportMessage =>
      'ഞങ്ങളുടെ ടീം ഈ അക്കൗണ്ട് പരിശോധിക്കാൻ ഒരു റിപ്പോർട്ട് അയയ്ക്കുക.';

  @override
  String chatAlsoBlockLabel(String username) {
    return '$username നെ കൂടി ബ്ലോക്ക് ചെയ്യുക';
  }

  @override
  String get chatAlsoBlockMessage =>
      'അവർക്ക് ഇനി ViHiയിൽ നിങ്ങളെ ബന്ധപ്പെടാൻ കഴിയില്ല.';

  @override
  String get chatReportAndBlock => 'റിപ്പോർട്ട് ചെയ്ത് ബ്ലോക്ക് ചെയ്യുക';

  @override
  String get chatBlockRestrictedByWorkflow =>
      'നിങ്ങൾക്കിടയിൽ സജീവമായ ഹയർ ചെയ്ത ഗിഗ് ഉള്ളപ്പോൾ ഈ ഉപയോക്താവിനെ ബ്ലോക്ക് ചെയ്യാൻ കഴിയില്ല.';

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

/// The translations for Malayalam, as used in India (`ml_IN`).
class AppLocalizationsMlIn extends AppLocalizationsMl {
  AppLocalizationsMlIn() : super('ml_IN');

  @override
  String get appName => 'ViHi';

  @override
  String get continueButton => 'തുടരുക';

  @override
  String get cancel => 'റദ്ദാക്കുക';

  @override
  String get skip => 'ഒഴിവാക്കുക';

  @override
  String get save => 'സേവ് ചെയ്യുക';

  @override
  String get done => 'പൂർത്തിയായി';

  @override
  String get next => 'അടുത്തത്';

  @override
  String get back => 'പിന്നിലേക്ക്';

  @override
  String get search => 'തിരയുക';

  @override
  String get home => 'ഹോം';

  @override
  String get discover => 'കണ്ടെത്തുക';

  @override
  String get retry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get chooseLanguageTitle => 'നിങ്ങളുടെ ഭാഷ\nതിരഞ്ഞെടുക്കുക';

  @override
  String get chooseLanguageSubtitle =>
      'തുടരുന്നതിന് നിങ്ങളുടെ ഇഷ്ടപ്പെട്ട ഭാഷ തിരഞ്ഞെടുക്കുക. ഇത് ആപ്പിലെ ഉള്ളടക്കം അപ്ഡേറ്റ് ചെയ്യും.';

  @override
  String get searchLanguage => 'ഭാഷ തിരയുക';

  @override
  String get phoneScreenTitle => 'നിങ്ങളുടെ ഫോൺ നമ്പർ\nനൽകുക';

  @override
  String get phoneScreenSubtitle =>
      'ഞങ്ങൾ നിങ്ങൾക്ക് ഒരു വെരിഫിക്കേഷൻ കോഡ് അയയ്ക്കും';

  @override
  String get otpTitle => 'OTP നൽകുക';

  @override
  String get otpSubtitle =>
      'നിങ്ങളുടെ ഫോണിലേക്ക് ഒരു 6 അക്ക കോഡ് ലഭിച്ചിട്ടുണ്ടാകും';

  @override
  String get resendCode => 'കോഡ് വീണ്ടും അയയ്ക്കുക';

  @override
  String resendCodeIn(int seconds) {
    return '$seconds സെക്കൻഡിനുള്ളിൽ കോഡ് വീണ്ടും അയയ്ക്കുക';
  }

  @override
  String get didNotReceiveCode => 'കോഡ് ലഭിച്ചില്ലേ?';

  @override
  String get splashTitle => 'ViHi-യിലേക്ക് സ്വാഗതം';

  @override
  String get splashSubtitle => 'ബന്ധപ്പെടുക, പങ്കിടുക, പ്രചോദിപ്പിക്കുക';

  @override
  String get getStarted => 'ആരംഭിക്കുക';

  @override
  String get onboardingNameTitle => 'നിങ്ങളുടെ പേരെന്താണ്?';

  @override
  String get onboardingNameSubtitle =>
      'മറ്റുള്ളവർക്ക് നിങ്ങളെ കണ്ടെത്താനായി നിങ്ങളുടെ പേര് ചേർക്കുക';

  @override
  String get firstName => 'ആദ്യ പേര്';

  @override
  String get lastName => 'അവസാന പേര്';

  @override
  String get onboardingDobTitle => 'നിങ്ങളുടെ ജന്മദിനം എന്നാണെന്നത്?';

  @override
  String get onboardingDobSubtitle =>
      'ViHi uses your birthday to confirm you meet the 18+ requirement and personalize your experience.';

  @override
  String get minimumAgeRequirement => 'You must be at least 18 to use ViHi.';

  @override
  String get selectDate => 'തിയതി തിരഞ്ഞെടുക്കുക';

  @override
  String get onboardingProfileTitle => 'നിങ്ങളുടെ പ്രൊഫൈൽ സെറ്റ് ചെയ്യുക';

  @override
  String get onboardingProfileSubtitle =>
      'നിങ്ങളുടെ പ്രൊഫൈൽ പൂർത്തിയാക്കാൻ ഒരു ഫോട്ടോയും യൂസർനെയിമും ചേർക്കുക';

  @override
  String get username => 'യൂസർനെയിം';

  @override
  String get usernameAvailable => 'യൂസർനെയിം ലഭ്യമാണ്';

  @override
  String get usernameTaken => 'യൂസർനെയിം നിലവിൽ മറ്റൊരാൾ ഉപയോഗിക്കുന്നു';

  @override
  String get addPhoto => 'ഫോട്ടോ ചേർക്കുക';

  @override
  String get changePhoto => 'ഫോട്ടോ മാറ്റുക';

  @override
  String get onboardingPermissionsTitle => 'അനുമതികൾ നൽകുക';

  @override
  String get onboardingPermissionsSubtitle =>
      'മെച്ചപ്പെട്ട സേവനം നൽകാൻ ഈ അനുമതികൾ ഞങ്ങളെ സഹായിക്കുന്നു';

  @override
  String get cameraPermission => 'ക്യാമറ';

  @override
  String get cameraPermissionDesc => 'ഫോട്ടോകളും വീഡിയോകളും എടുക്കുക';

  @override
  String get microphonePermission => 'മൈക്രോഫോൺ';

  @override
  String get microphonePermissionDesc =>
      'വീഡിയോകൾക്കായി ഓഡിയോ റെക്കോർഡ് ചെയ്യുക';

  @override
  String get notificationPermission => 'അറിയിപ്പുകൾ';

  @override
  String get notificationPermissionDesc => 'പുതിയ അപ്ഡേറ്റുകൾ അറിയുക';

  @override
  String get allowAll => 'എല്ലാം അനുവദിക്കുക';

  @override
  String get onboardingFollowTitle => 'നിങ്ങൾക്ക് അറിയാവുന്നവർ';

  @override
  String get onboardingFollowSubtitle =>
      'ആരംഭിക്കാൻ ചില അക്കൗണ്ടുകൾ ഫോളോ ചെയ്യുക';

  @override
  String get follow => 'ഫോളോ ചെയ്യുക';

  @override
  String get following => 'ഫോളോ ചെയ്യുന്നു';

  @override
  String get profileTitle => 'പ്രൊഫൈൽ';

  @override
  String get settings => 'ക്രമീകരണങ്ങൾ';

  @override
  String get gigRadius => 'ഗിഗ് പരിധി';

  @override
  String get showOnlyNearbyGigs => 'സമീപത്തെ ഗിഗുകൾ മാത്രം കാണിക്കുക';

  @override
  String get gigRadiusPreferenceSubtitle =>
      'വേഗത്തിൽ യാത്ര ചെയ്യാൻ നിങ്ങളുടെ ജോലി കണ്ടെത്തൽ സമീപ പ്രദേശത്തേക്ക് മാത്രം പരിമിതപ്പെടുത്തുന്നു.';

  @override
  String gigRadiusValue(int value) {
    return '$value കിലോമീറ്റർ';
  }

  @override
  String get turnOnCaptions => 'ക്യാപ്ഷനുകൾ ഓൺ ചെയ്യുക';

  @override
  String get showCaptionsWhileWatchingVideos =>
      'വീഡിയോകൾ കാണുമ്പോൾ ക്യാപ്ഷനുകൾ കാണിക്കുക';

  @override
  String get captionSize => 'ക്യാപ്ഷൻ വലുപ്പം';

  @override
  String get captionSizeSmall => 'ചെറുത്';

  @override
  String get captionSizeDefault => 'ഡിഫോൾട്ട്';

  @override
  String get captionSizeMedium => 'ഇടത്തരം';

  @override
  String get captionSizeLarge => 'വലുത്';

  @override
  String get captionSizeExtraLarge => 'വളരെ വലുത്';

  @override
  String get captionPreview => 'ക്യാപ്ഷൻ പ്രിവ്യൂ';

  @override
  String get captionsPreparingTitle => 'ക്യാപ്ഷനുകൾ തയ്യാറാക്കുന്നു';

  @override
  String get captionsPreparingMessage =>
      'ക്യാപ്ഷനുകൾ തയ്യാറായാൽ ഓപ്ഷനുകൾ ഇവിടെ കാണിക്കും.';

  @override
  String get helpSupport => 'സഹായവും പിന്തുണയും';

  @override
  String get about => 'വിവരം';

  @override
  String get welcomeToVihi => 'ViHi-യിലേക്ക് സ്വാഗതം!';

  @override
  String get logout => 'ലോഗ് ഔട്ട്';

  @override
  String get logoutConfirmTitle => 'ലോഗ് ഔട്ട്';

  @override
  String get logoutConfirmMessage =>
      'നിങ്ങൾക്ക് ലോഗ് ഔട്ട് ചെയ്യണമെന്ന് ഉറപ്പാണോ?';

  @override
  String get feedForYou => 'നിങ്ങൾക്കായി';

  @override
  String get feedFollowing => 'ഫോളോ ചെയ്യുന്നു';

  @override
  String get feedGigs => 'ജോലികൾ';

  @override
  String get quote => 'ബിഡ്';

  @override
  String get errorGeneric => 'എന്തോ തകരാർ സംഭവിച്ചു. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get errorNetwork =>
      'കണക്ഷൻ പിശക്. നിങ്ങളുടെ ഇൻ്റർനെറ്റ് പരിശോധിക്കുക.';

  @override
  String get offlineBannerMessage =>
      'നിങ്ങൾ ഓഫ്‌ലൈനിലാണ്. ചില ഫീച്ചറുകൾ പരിമിതമായിരിക്കാം.';

  @override
  String get errorInvalidOtp => 'അസാധുവായ OTP. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get pageNotFound => 'പേജ് കണ്ടെത്തിയില്ല';

  @override
  String get phoneNumber => 'ഫോൺ നമ്പർ';

  @override
  String get or => 'അല്ലെങ്കിൽ';

  @override
  String get signWithGoogle => 'Google ഉപയോഗിച്ച് സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get wrongCodeTryAgain => 'തെറ്റായ കോഡ്, വീണ്ടും ശ്രമിക്കുക';

  @override
  String get failedToGetIdToken => 'ID ടോക്കൺ ലഭിക്കുന്നതിൽ പരാജയപ്പെട്ടു';

  @override
  String get phoneNumberNotSet => 'ഫോൺ നമ്പർ സെറ്റ് ചെയ്തിട്ടില്ല';

  @override
  String get blockedAccounts => 'ബ്ലോക്ക് ചെയ്ത അക്കൗണ്ടുകൾ';

  @override
  String get unblock => 'അൺബ്ലോക്ക് ചെയ്യുക';

  @override
  String get editProfile => 'പ്രൊഫൈൽ എഡിറ്റ് ചെയ്യുക';

  @override
  String get fullName => 'പൂർണ്ണനാമം';

  @override
  String get gender => 'ലിംഗം';

  @override
  String get bioAbout => 'ബയോ / വിവരം';

  @override
  String get phoneNo => 'ഫോൺ നമ്പർ.';

  @override
  String get gigHistory => 'ജോലി ചരിത്രം';

  @override
  String get quoteHistory => 'ബിഡ് ചരിത്രം';

  @override
  String get profilePosts => 'പോസ്റ്റുകൾ';

  @override
  String get profileFollowers => 'ഫോളോവേഴ്സ്';

  @override
  String get profileRatings => 'റേറ്റിംഗുകൾ';

  @override
  String get profileGigs => 'ജോലികൾ';

  @override
  String get postUploadedSuccess => 'പോസ്റ്റ് വിജയകരമായി അപ്‌ലോഡ് ചെയ്തു!';

  @override
  String get videoFeedComingSoon => 'വീഡിയോ ഫീഡ് ഉടൻ വരുന്നു';

  @override
  String get connectBackendToLoadVideos =>
      'വീഡിയോകൾ ലോഡ് ചെയ്യാൻ ബാക്കെൻഡുമായി കണക്ട് ചെയ്യുക';

  @override
  String get addAudio => 'ഓഡിയോ ചേർക്കുക';

  @override
  String get royaltyFreeMusic => 'റോയൽറ്റി ഫ്രീ മ്യൂസിക്';

  @override
  String get browseBuiltInLibrary => 'ഞങ്ങളുടെ ലൈബ്രറി പരിശോധിക്കുക';

  @override
  String get yourMusic => 'നിങ്ങളുടെ മ്യൂസിക്';

  @override
  String get pickFromDevice => 'നിങ്ങളുടെ ഉപകരണത്തിൽ നിന്ന് തിരഞ്ഞെടുക്കുക';

  @override
  String get recordVoice => 'ശബ്ദം റെക്കോർഡ് ചെയ്യുക';

  @override
  String get recordYourOwnNarration =>
      'നിങ്ങളുടെ സ്വന്തം വിവരണം റെക്കോർഡ് ചെയ്യുക';

  @override
  String get add => 'ചേർക്കുക';

  @override
  String get segmentRemoved => 'സെഗ്‌മെന്റ് നീക്കം ചെയ്തു';

  @override
  String get segmentAdded => 'സെഗ്‌മെന്റ് ചേർത്തു!';

  @override
  String get audioRemoved => 'ഓഡിയോ നീക്കം ചെയ്തു';

  @override
  String get exportError => 'എക്സ്പോർട്ട് പിശക്';

  @override
  String get failedToRenderVideo => 'വീഡിയോ റെൻഡർ ചെയ്യുന്നതിൽ പരാജയപ്പെട്ടു';

  @override
  String get processingVideo => 'വീഡിയോ പ്രോസസ്സ് ചെയ്യുന്നു...';

  @override
  String get exporting => 'എക്സ്പോർട്ട് ചെയ്യുന്നു...';

  @override
  String get failedToDownloadMusic =>
      'മ്യൂസിക് ഡൗൺലോഡ് ചെയ്യുന്നതിൽ പരാജയപ്പെട്ടു. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get libraryMusicApplied => 'ലൈബ്രറി മ്യൂസിക് പ്രയോഗിച്ചു';

  @override
  String get camera => 'ക്യാമറ';

  @override
  String get gallery => 'ഗാലറി';

  @override
  String get cameraAccess => 'ക്യാമറ ആക്സസ്';

  @override
  String get photoLibraryAccess => 'ഫോട്ടോ ലൈബ്രറി ആക്സസ്';

  @override
  String get cameraAccessMessage =>
      'ViHi uses your camera so you can take a profile photo when you choose. This helps others recognize you.';

  @override
  String get photoLibraryAccessMessage =>
      'ViHi uses your photo library so you can choose a profile photo when you choose. This helps others recognize you.';

  @override
  String get openSettings => 'ക്രമീകരണങ്ങൾ തുറക്കുക';

  @override
  String get cameraDisabled => 'ക്യാമറ പ്രവർത്തനരഹിതമാക്കി';

  @override
  String get photosDisabled => 'ഫോട്ടോകൾ പ്രവർത്തനരഹിതമാക്കി';

  @override
  String get cameraDisabledMessage =>
      'ക്യാമറ ആക്സസ് പ്രവർത്തനരഹിതമാണ്. ഫോട്ടോ എടുക്കുന്നതിന് ദയവായി ക്രമീകരണങ്ങളിൽ ഇത് സജീവമാക്കുക.';

  @override
  String get photosDisabledMessage =>
      'ഫോട്ടോ ലൈബ്രറി ആക്സസ് പ്രവർത്തനരഹିതമാണ്. ഫോട്ടോ തിരഞ്ഞെടുക്കുന്നതിന് ദയവായി ക്രമീകരണങ്ങളിൽ ഇത് സജീവമാക്കുക.';

  @override
  String get deny => 'നിരസിക്കുക';

  @override
  String get ok => 'ശരി';

  @override
  String get inbox => 'ഇൻബോക്സ്';

  @override
  String get searchInbox => 'ഇൻബോക്സിൽ തിരയുക...';

  @override
  String get inboxFilterAll => 'എല്ലാം';

  @override
  String get inboxFilterUnread => 'വായിക്കാത്തത്';

  @override
  String get inboxFilterGigs => 'ഗിഗുകൾ';

  @override
  String get inboxWorkflowQuoteAccepted => 'ക്വോട്ട് സ്വീകരിച്ചു';

  @override
  String get inboxWorkflowHired => 'ഹയർ ചെയ്തു';

  @override
  String get inboxWorkflowStartRequested => 'ആരംഭിക്കാൻ അഭ്യർത്ഥിച്ചു';

  @override
  String get inboxWorkflowInProgress => 'നടന്നുകൊണ്ടിരിക്കുന്നു';

  @override
  String get inboxWorkflowCompletionRequested => 'പൂർത്തിയാക്കാൻ അഭ്യർത്ഥിച്ചു';

  @override
  String get inboxWorkflowReviewPending => 'റിവ്യൂ ബാക്കി';

  @override
  String get inboxWorkflowCancellationPending => 'റദ്ദാക്കൽ ബാക്കി';

  @override
  String get inboxWorkflowGigUpdate => 'ഗിഗ് അപ്ഡേറ്റ്';

  @override
  String inboxWorkflowActiveGigs(int count) {
    return '$count സജീവ ഗിഗുകൾ';
  }

  @override
  String get typeAMessage => 'സന്ദേശം ടൈപ്പ് ചെയ്യുക...';

  @override
  String get messages => 'സന്ദേശങ്ങൾ';

  @override
  String get noChatsYet => 'ചാറ്റുകൾ ഒന്നുമില്ല';

  @override
  String get noChatsDescription =>
      'നിങ്ങൾ ഒരാളുമായി ബന്ധപ്പെടുമ്പോൾ, നിങ്ങളുടെ സംഭാഷണങ്ങൾ ഇവിടെ കാണാം.';

  @override
  String get accept => 'സ്വീകരിക്കുക';

  @override
  String get reject => 'നിരസിക്കുക';

  @override
  String get decline => 'നിരസിക്കുക';

  @override
  String get connectionRequest => 'കണക്ഷൻ അഭ്യർത്ഥന';

  @override
  String get viewProfile => 'പ്രೊഫൈൽ കാണുക';

  @override
  String get hired => 'ജോലിക്ക് എടുത്തു';

  @override
  String get confirmHiring => 'ജോലിക്ക് എടുക്കുന്നത് സ്ഥിരീകരിക്കുക';

  @override
  String get confirmHiringTitle => 'നിങ്ങൾ ഒരാളെ ജോലിക്ക് എടുക്കാൻ പോകുന്നു';

  @override
  String get addPost => 'പോസ്റ്റ് ചേർക്കുക';

  @override
  String get newPost => 'പുതിയ പോസ്റ്റ്';

  @override
  String get createGigPost => 'ജോലി പോസ്റ്റ് സൃഷ്ടിക്കുക';

  @override
  String get selectMedia => 'മീഡിയ തിരഞ്ഞെടുക്കുക';

  @override
  String get nextStep => 'അടുത്തത്';

  @override
  String get alerts => 'അലേർട്ടുകൾ';

  @override
  String get noNotifications => 'അറിയിപ്പുകൾ ഒന്നുമില്ല';

  @override
  String get noNotificationsDescription =>
      'നിങ്ങൾക്ക് അറിയിപ്പുകൾ ലഭിക്കുമ്പോൾ അവ ഇവിടെ കാണാം.';

  @override
  String get ratingsAndReviews => 'റേറ്റിംഗുകളും റിവ്യൂകളും';

  @override
  String get notificationSettings => 'അറിയിപ്പ് ക്രമീകരണങ്ങൾ';

  @override
  String get language => 'ഭാಷ';

  @override
  String get locationSettings => 'ലൊക്കേഷൻ ക്രമീകരണങ്ങൾ';

  @override
  String get clearCache => 'കാഷെ മായ്‌ക്കുക';

  @override
  String get cacheCleared => 'കാഷെ മായ്‌ച്ചു';

  @override
  String get reportProblem => 'പ്രശ്നം റിപ്പോർട്ട് ചെയ്യുക';

  @override
  String get account => 'അക്കൗണ്ട്';

  @override
  String get preferences => 'മുൻഗണനകൾ';

  @override
  String get support => 'പിന്തുണ';

  @override
  String get continueToChat => 'ചാറ്റ് തുടരുക';

  @override
  String get youAreHired => 'നിങ്ങളെ ജോലിക്ക് എടുത്തിരിക്കുന്നു!';

  @override
  String get hiredExclamation => 'ജോലിക്ക് എടുത്തു!';

  @override
  String youHaveBeenHiredBy(String name) {
    return '$name നിങ്ങളെ ജോലിക്ക് എടുത്തിരിക്കുന്നു!\nജോലി തുടങ്ങാൻ സമയമായി.';
  }

  @override
  String hiringOfConfirmed(String name) {
    return '$name-നെ ജോലിക്ക് എടുക്കുന്നത് സ്ഥിരീകരിച്ചു!\nസഹായം ഉടൻ എത്തും.';
  }

  @override
  String get yesHire => 'അതെ, ജോലിക്ക് എടുക്കുക';

  @override
  String get confirmHiringQuestion =>
      'ജോലിക്ക് എടുക്കുന്നത് സ്ഥിരീകരിക്കുകയാണോ?';

  @override
  String areYouSureWantToHire(String name) {
    return '$name-നെ ജോലിക്ക് എടുക്കണമെന്ന്\nനിങ്ങൾക്ക് ഉറപ്പാണോ?';
  }

  @override
  String get notificationsDisabled => 'അറിയിപ്പുകൾ പ്രവർത്തനരഹിതമാണ്';

  @override
  String get notificationsDisabledMessage =>
      'അറിയിപ്പുകൾ പ്രവർത്തനരഹിതമാണ്. അപ്ഡേറ്റുകൾ ലഭിക്കാൻ ക്രമീകരണങ്ങളിൽ ഇത് സജീവമാക്കുക.';

  @override
  String get locationDisabled => 'ലൊക്കേഷൻ പ്രവർത്തനരഹിതമാണ്';

  @override
  String get locationDisabledMessage =>
      'ലൊക്കേഷൻ ആക്സസ് പ്രവർത്തനരഹിതമാണ്. ഈ സേവനം ഉപയോഗിക്കാൻ ക്രമീകരണങ്ങളിൽ ഇത് സജീവമാക്കുക.';

  @override
  String get reportUser => 'ഉപയോക്താവിനെ റിപ്പോർട്ട് ചെയ്യുക';

  @override
  String get reportUserMessage =>
      'ഈ ഉപയോക്താവിനെ റിപ്പോർട്ട് ചെയ്യാനുള്ള കാരണം തിരഞ്ഞെടുക്കുക.';

  @override
  String get report => 'റിപ്പോർട്ട്';

  @override
  String get reportWhyTitle =>
      'നിങ്ങൾ എന്തുകൊണ്ട് ഈ അക്കൗണ്ട് റിപ്പോർട്ട് ചെയ്യുന്നു?';

  @override
  String get reportWhySubtitle =>
      'നിങ്ങളുടെ റിപ്പോർട്ട് അജ്ഞാതമാണ്; അപകടസാധ്യതയുണ്ടെങ്കിൽ പ്രാദേശിക എമർജൻസി സേവനങ്ങളെ ബന്ധപ്പെടുക.';

  @override
  String get reportWhyPostTitle =>
      'നിങ്ങൾ എന്തിനാണ് ഈ പോസ്റ്റ് റിപ്പോർട്ട് ചെയ്യുന്നത്?';

  @override
  String get reportWhyPostSubtitle =>
      'നിങ്ങളുടെ റിപ്പോർട്ട് അജ്ഞാതമാണ്, മാത്രമല്ല ViHi സുരക്ഷിതമായി സൂക്ഷിക്കാൻ സഹായിക്കുകയും ചെയ്യുന്നു.';

  @override
  String get reportReasonFake => 'വ്യാജ അല്ലെങ്കിൽ മറ്റൊരാളെ അനുകരിക്കുന്നു';

  @override
  String get reportReasonScam => 'തട്ടിപ്പ് അല്ലെങ്കിൽ വഞ്ചനാപരമായ പ്രവർത്തനം';

  @override
  String get reportReasonMisleading =>
      'ദിഷ്ടിതെറ്റിക്കുന്ന സേവന നൽകുന്നയാളുടെ വിവരങ്ങൾ';

  @override
  String get reportReasonHarassment =>
      'ശല്യപ്പെടുത്തൽ അല്ലെങ്കിൽ അക്രമാസക്തമായ പെരുമാറ്റം';

  @override
  String get reportReasonSpam => 'സ്പാം അക്കൗണ്ട്';

  @override
  String get reportReasonIllegal =>
      'നിയമവിരുദ്ധമോ അപകടകരമോ ആയ സേവനങ്ങൾ വാഗ്ദാനം ചെയ്യുന്നു';

  @override
  String get reportReasonSuspicious => 'സംശയാസ്പദ പ്രവർത്തനം';

  @override
  String get reportReasonOther => 'മറ്റുള്ളവ';

  @override
  String get reportOtherPlaceholder =>
      'നിങ്ങളുടെ റിപ്പോർട്ട് കാരണം ഇവിടെ എഴുതുക.';

  @override
  String get reportThanksTitle => 'നിങ്ങളുടെ ഫീഡ്‌ബാക്കിന് നന്ദി';

  @override
  String get reportThanksMessage =>
      'ViHi സുരക്ഷിതമായി സൂക്ഷിക്കാൻ സഹായിച്ചതിന് നന്ദി. ഞങ്ങളുടെ ടീം ഈ റിപ്പോർട്ട് സമീകരിച്ച് ആവശ്യമെങ്കിൽ ഉചിതമായ നടപടി എടുക്കും.';

  @override
  String get reportThanksButton => 'ഹോം';

  @override
  String get reportAndBlock => 'റിപ്പോർട്ട് ചെയ്യുക, ബ്ലോക്ക് ചെയ്യുക';

  @override
  String blockUsername(String username) {
    return 'ബ്ലോക്ക് ചെയ്യുക $username';
  }

  @override
  String get blockUser => 'ഉപയോക്താവിനെ ബ്ലോക്ക് ചെയ്യുക';

  @override
  String get blockUserMessage =>
      'ഈ ഉപയോಕ್താവിനെ ബ്ലോക്ക് ചെയ്യണമെന്ന് ഉറപ്പാണೋ? നിങ്ങൾക്ക് ഇനി അവർ അയക്കുന്ന സന്ദേശങ്ങൾ ലഭിക്കില്ല.';

  @override
  String get chatSafetyActionError => 'ഈ നടപടി ഇപ്പോൾ പൂർത്തിയാക്കാനായില്ല.';

  @override
  String get chatSafetyStatusError =>
      'ഈ സംഭാഷണത്തിനുള്ള ബ്ലോക്ക് നില പരിശോധിക്കാനായില്ല.';

  @override
  String get chatDeleteChat => 'ചാറ്റ് ഇല്ലാതാക്കുക';

  @override
  String get chatDeleteChatTitle => 'ഈ ചാറ്റ് ഇല്ലാതാക്കണോ?';

  @override
  String get chatDeleteChatMessage =>
      'ഈ സംഭാഷണം നിങ്ങളുടെ ഇൻബോക്സിൽ നിന്ന് നീക്കംചെയ്യും.';

  @override
  String get chatDeleteChatSuccess => 'ചാറ്റ് ഇല്ലാതാക്കി';

  @override
  String chatUnblockTitle(String username) {
    return '$username നെ അൺബ്ലോക്ക് ചെയ്യണോ?';
  }

  @override
  String get chatUnblockMessage =>
      'അവർക്ക് വീണ്ടും നിങ്ങളെ സന്ദേശമയയ്ക്കാൻ കഴിയും.';

  @override
  String get chatBlockedByPeerTitle =>
      'ഈ അക്കൗണ്ടിലേക്ക് നിങ്ങൾക്ക് സന്ദേശമയയ്ക്കാൻ കഴിയില്ല';

  @override
  String get chatBlockedByPeerMessage =>
      'ഈ അക്കൗണ്ട് ഈ സംഭാഷണം നിയന്ത്രിച്ചിട്ടുണ്ട്.';

  @override
  String get chatBlockedByYouMessage =>
      'നിങ്ങൾ ഈ അക്കൗണ്ട് ബ്ലോക്ക് ചെയ്തിട്ടുണ്ട്. വീണ്ടും സന്ദേശമയയ്ക്കാൻ അൺബ്ലോക്ക് ചെയ്യുക.';

  @override
  String get chatBlockedSendMessageError =>
      'ഈ സംഭാഷണത്തിൽ ഇനി സന്ദേശങ്ങൾ അയയ്ക്കാൻ കഴിയില്ല.';

  @override
  String chatBlockSuccess(String username) {
    return '$username ബ്ലോക്ക് ചെയ്തു';
  }

  @override
  String chatUnblockSuccess(String username) {
    return '$username അൺബ്ലോക്ക് ചെയ്തു';
  }

  @override
  String get block => 'ബ്ലോക്ക്';

  @override
  String get shareProfile => 'പ്രൊഫൈൽ പങ്കിടുക';

  @override
  String get profileTabVideos => 'വീഡിയോകൾ';

  @override
  String get profileTabGigsPosted => 'പ്രസിദ്ധീകരിച്ച ജോലികൾ';

  @override
  String get profileTabGigsDone => 'പൂർത്തിയാക്കിയ ജോലികൾ';

  @override
  String get profileTabSaved => 'സംരക്ഷിച്ചതുകൾ';

  @override
  String get genderMale => 'ആൺ';

  @override
  String get genderFemale => 'പെൺ';

  @override
  String get genderOther => 'മറ്റുള്ളത്';

  @override
  String get genderPreferNotToSay => 'പറയാൻ ആഗ്രഹിക്കുന്നില്ല';

  @override
  String get dateOfBirth => 'ജനനത്തീയതി';

  @override
  String get country => 'രാജ്യം';

  @override
  String get change => 'മാറ്റുക';

  @override
  String nextUsernameChange(String date) {
    return 'അടുത്ത മാറ്റം: $date';
  }

  @override
  String get tapAgainToExit => 'പുറത്തുകടക്കാൻ വീണ്ടും ടാപ്പ് ചെയ്യുക';

  @override
  String get stopExportTitle => 'എക്സ്പോർട്ട് നിർത്തണോ?';

  @override
  String get backToEditorExportMessage =>
      'നിങ്ങൾ എഡിറ്ററിലേക്ക് മടങ്ങിയാൽ, നിലവിലെ എക്സ്പോർട്ട് നിർത്തുകയും പിന്നീട് വീണ്ടും ചെയ്യേണ്ടി വരികയും ചെയ്യും. മടങ്ങണോ?';

  @override
  String get backExportGoBackMessage =>
      'നിങ്ങൾ മടങ്ങുകയാണെങ്കിൽ എക്സ്പോർട്ട് നിൽക്കും. തുടരണോ?';

  @override
  String get goBack => 'മടങ്ങുക';

  @override
  String get stay => 'തുടരുക';

  @override
  String get select => 'തിരഞ്ഞെടുക്കുക';

  @override
  String get mediaPickerRecents => 'സമീപകാലത്തുള്ളവ';

  @override
  String get mediaPickerPhotos => 'ഫോട്ടോകൾ';

  @override
  String get mediaPickerVideos => 'വീഡിയോകൾ';

  @override
  String get mediaPickerAllAlbums => 'എല്ലാ ആൽബങ്ങളും';

  @override
  String get mediaPickerSelectAlbum => 'ആൽബം തിരഞ്ഞെടുക്കുക';

  @override
  String get updateReadyTitle => 'അപ്ഡേറ്റ് തയ്യാറാണ്';

  @override
  String get updateReadyMessage =>
      'ഏറ്റവും പുതിയ മാറ്റങ്ങൾ പ്രയോഗിക്കാൻ ഇപ്പോൾ വീണ്ടും ആരംഭിക്കുക.';

  @override
  String get restartNow => 'ഇപ്പോൾ വീണ്ടും ആരംഭിക്കുക';

  @override
  String get remindMeIn5Min => '5 മിനിറ്റിനുശേഷം ഓർമ്മപ്പെടുത്തുക';

  @override
  String get updateAvailableTitle => 'അപ്ഡേറ്റ് ലഭ്യമാണ്';

  @override
  String get updateAvailableMessage =>
      'പ്ലേ സ്റ്റോറിൽ പുതിയ പതിപ്പ് ലഭ്യമാണ്. ഏറ്റവും പുതിയ ഫീച്ചറുകൾ നേടാൻ ഇപ്പോൾ അപ്ഡേറ്റ് ചെയ്യുക.';

  @override
  String get update => 'അപ്ഡേറ്റ് ചെയ്യുക';

  @override
  String get appUpdate => 'ആപ്പ് അപ്ഡേറ്റ്';

  @override
  String get appStore => 'ആപ്പ് സ്റ്റോർ';

  @override
  String get playStore => 'പ്ലേ സ്റ്റോർ';

  @override
  String get shorebird => 'ഷോർബേർഡ്';

  @override
  String get appUpdateInstalledVersion => 'നിലവിലെ പതിപ്പ്';

  @override
  String get appUpdateCheckAgain => 'വീണ്ടും പരിശോധിക്കുക';

  @override
  String appUpdateCheckAgainCountdown(int seconds) {
    return '$seconds സെക്കൻഡിന് ശേഷം വീണ്ടും പരിശോധിക്കുക';
  }

  @override
  String get appUpdateStatusNotChecked => 'ഇനിയും പരിശോധിച്ചിട്ടില്ല';

  @override
  String get appUpdateStatusUnsupported => 'ലഭ്യമല്ല';

  @override
  String get appUpdateStatusChecking => 'അപ്ഡേറ്റുകൾ പരിശോധിക്കുന്നു...';

  @override
  String get appUpdateStatusUpToDate => 'ഏറ്റവും പുതിയ പതിപ്പിലാണ്';

  @override
  String get appUpdateStatusAvailable => 'അപ്ഡേറ്റ് ലഭ്യമാണ്';

  @override
  String get appUpdateStatusInProgress => 'അപ്ഡേറ്റ് പുരോഗമിക്കുന്നു';

  @override
  String get appUpdateStatusDownloaded => 'പൂർത്തിയാക്കാൻ തയ്യാറാണ്';

  @override
  String get appUpdateStatusOpenStore => 'പ്ലേ സ്റ്റോറിൽ തുറക്കുക';

  @override
  String get appUpdateStatusError => 'ഇപ്പോൾ പരിശോധിക്കാനായില്ല';

  @override
  String get appUpdateDownloadUpdate => 'ഇപ്പോൾ അപ്ഡേറ്റ് ചെയ്യുക';

  @override
  String get appUpdateRestartToInstall => 'പൂർത്തിയാക്കാൻ വീണ്ടും ആരംഭിക്കുക';

  @override
  String get appUpdateOpenPlayStore => 'പ്ലേ സ്റ്റോർ തുറക്കുക';

  @override
  String get appUpdateDownloadPatch => 'ഇപ്പോൾ അപ്ഡേറ്റ് ചെയ്യുക';

  @override
  String get appUpdateInstallNow => 'ഇപ്പോൾ ഇൻസ്റ്റാൾ ചെയ്യുക';

  @override
  String get appUpdateRequiredFromPlayStore => 'Play Storeൽ നിന്ന് ആവശ്യമാണ്';

  @override
  String get appUpdatePatchForCurrentVersion => 'നിലവിലെ പതിപ്പിനുള്ള പാച്ച്';

  @override
  String get appUpdateShorebirdOutdated => 'പാച്ച് ലഭ്യമാണ്';

  @override
  String get appUpdateShorebirdRestartRequired => 'വീണ്ടും ആരംഭിക്കണം';

  @override
  String get appUpdateShorebirdUnavailable => 'ഈ ബിൽഡിൽ ലഭ്യമല്ല';

  @override
  String get appUpdateShorebirdBlockedByPlayStore =>
      'പ്ലേ സ്റ്റോർ അപ്ഡേറ്റിനാണ് മുൻഗണന';

  @override
  String get appUpdateIosTitle => 'അപ്ഡേറ്റുകൾ ആപ്പ് സ്റ്റോർ വഴിയാണ് ലഭിക്കുക';

  @override
  String get appUpdateIosPlaceholder =>
      'iPhone-ൽ പുതിയ പതിപ്പുകൾ ഇൻസ്റ്റാൾ ചെയ്യാൻ ആപ്പ് സ്റ്റോർ ഉപയോഗിക്കുക. ഇതിനകം ഡൗൺലോഡ് ചെയ്ത അപ്ഡേറ്റ് പൂർത്തിയാക്കാൻ വീണ്ടും ആരംഭിക്കേണ്ടതുണ്ടെങ്കിൽ, അത് ഇവിടെ നിന്ന് ചെയ്യാം.';

  @override
  String get appUpdateCheckingMessage =>
      'നിങ്ങളുടെ ആപ്പിനായി പുതിയ പതിപ്പ് ലഭ്യമാണോ എന്ന് ഞങ്ങൾ പരിശോധിക്കുകയാണ്.';

  @override
  String get appUpdateUpToDateMessage =>
      'നിങ്ങൾക്ക് ഇതിനകം തന്നെ ആപ്പിന്റെ ഏറ്റവും പുതിയ ലഭ്യമായ പതിപ്പ് ഉണ്ട്.';

  @override
  String get appUpdateAvailableMessageSimple =>
      'ആപ്പിന്റെ പുതിയ പതിപ്പ് തയ്യാറാണ്. എല്ലാം പുതുക്കിയ നിലയിൽ നിലനിർത്താൻ ഇപ്പോൾ അപ്ഡേറ്റ് ചെയ്യുക.';

  @override
  String get appUpdateStoreRequiredCardMessage =>
      'Play Storeൽ പുതിയ നിർബന്ധിത പതിപ്പ് ലഭ്യമാണ്. പാച്ചുകളേക്കാൾ സ്റ്റോർ റിലീസുകൾ മുന്നിൽ നിൽക്കാൻ ഇപ്പോൾ ഇൻസ്റ്റാൾ ചെയ്യുക.';

  @override
  String get appUpdateStoreInProgressCardMessage =>
      'ആവശ്യമായ Play Store അപ്ഡേറ്റ് ഇതിനകം നടക്കുന്നു. അത് പൂർത്തിയാകുന്നതുവരെ ആപ്പ് തുറന്നുവെക്കുക.';

  @override
  String get appUpdateStoreInstallReadyCardMessage =>
      'ആവശ്യമായ Play Store അപ്ഡേറ്റ് ഇൻസ്റ്റാൾ പൂർത്തിയാക്കാൻ തയ്യാറാണ്.';

  @override
  String get appUpdateInProgressMessage =>
      'നിങ്ങളുടെ അപ്ഡേറ്റ് തയ്യാറാക്കുകയാണ്. അത് പൂർത്തിയാകുന്നതുവരെ ആപ്പ് തുറന്നുവെക്കുക.';

  @override
  String get appUpdateReadyMessage =>
      'അപ്ഡേറ്റ് ഡൗൺലോഡ് ചെയ്തു. ഇൻസ്റ്റാളേഷൻ പൂർത്തിയാക്കാൻ ആപ്പ് വീണ്ടും ആരംഭിക്കുക.';

  @override
  String get appUpdatePatchAvailableMessage =>
      'ഈ ഉപകരണത്തിൽ ഇതിനകം ഇൻസ്റ്റാൾ ചെയ്തിരിക്കുന്ന പതിപ്പിനായി ഒരു പാച്ച് ലഭ്യമാണ്.';

  @override
  String get appUpdatePatchReadyAutoRestartMessage =>
      'പാച്ച് തയ്യാറാണ്. ഇപ്പോൾ റീസ്റ്റാർട്ട് ചെയ്താൽ ആപ്പ് സ്വയം വീണ്ടും ആരംഭിക്കും.';

  @override
  String get appUpdateCloseAppToApply => 'പ്രയോഗിക്കാൻ ആപ്പ് അടയ്ക്കുക';

  @override
  String get appUpdateReopenManuallyMessage =>
      'അപ്ഡേറ്റ് ഡൗൺലോഡ് ചെയ്തു. ഇത് പ്രയോഗിക്കാൻ ആപ്പ് അടച്ച് വീണ്ടും തുറക്കുക.';

  @override
  String get appUpdateOpenStoreMessage =>
      'പ്ലേ സ്റ്റോറിൽ നിന്ന് ആപ്പിന്റെ ഏറ്റവും പുതിയ പതിപ്പ് നേടുക.';

  @override
  String get appUpdateStoreRequiredTitle => 'Play Storeൽ നിന്ന് ആവശ്യമാണ്';

  @override
  String get appUpdateStoreRequiredMessage =>
      'ഈ ആപ്പിന് ശരിയായ അപ്ഡേറ്റുകൾ തുടർന്നും ലഭിക്കാൻ പുതിയ സ്റ്റോർ പതിപ്പ് ആവശ്യമാണ്. തുടരാൻ Google Playയിൽ നിന്ന് അപ്ഡേറ്റ് ചെയ്യുക.';

  @override
  String get appUpdateStoreInstallRequiredTitle =>
      'ആവശ്യമായ Play Store അപ്ഡേറ്റ് പൂർത്തിയാക്കുക';

  @override
  String get appUpdateStoreInstallRequiredMessage =>
      'ആവശ്യമായ Play Store അപ്ഡേറ്റ് ഇൻസ്റ്റാൾ ചെയ്യാൻ തയ്യാറാണ്. ഈ ഉപകരണം ഏറ്റവും പുതിയ പിന്തുണയുള്ള പതിപ്പിൽ നിലനിർത്താൻ ഇപ്പോൾ ഇൻസ്റ്റാൾ പൂർത്തിയാക്കുക.';

  @override
  String get appUpdateUnsupportedBuildTitle => 'ഈ ബിൽഡിൽ അപ്ഡേറ്റുകൾ ലഭ്യമല്ല';

  @override
  String get appUpdateUnsupportedBuildMessage =>
      'ഇവിടെ അപ്ഡേറ്റുകൾ ലഭിക്കാൻ ഈ ഉപകരണത്തിൽ ആപ്പിന്റെ പ്ലേ സ്റ്റോർ പതിപ്പ് ഇൻസ്റ്റാൾ ചെയ്യുക.';

  @override
  String get appUpdateErrorMessage =>
      'ഇപ്പോൾ അപ്ഡേറ്റ് പരിശോധന പൂർത്തിയാക്കാനായില്ല. ദയവായി കുറച്ച് കഴിഞ്ഞ് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String appUpdateCurrentPatch(int number) {
    return 'നിലവിലെ പാച്ച്: $number';
  }

  @override
  String appUpdateNextPatch(int number) {
    return 'ഡൗൺലോഡ് ചെയ്ത പാച്ച്: $number';
  }

  @override
  String appUpdateAvailableVersionCode(int code) {
    return 'ലഭ്യമായ പതിപ്പ് കോഡ്: $code';
  }

  @override
  String appUpdateStalenessDays(int days) {
    return '$days ദിവസമായി ലഭ്യമാണ്';
  }

  @override
  String get shareWith => 'ഇതുമായി പങ്കിടുക';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get whatsappStatus => 'WhatsApp സ്റ്റാറ്റസ്';

  @override
  String get snapchat => 'Snapchat';

  @override
  String get copyLink => 'ലിങ്ക് പകർത്തുക';

  @override
  String get share => 'പങ്കിടുക';

  @override
  String get send => 'അയയ്ക്കുക';

  @override
  String get linkCopied => 'ലിങ്ക് ക്ലിപ്പ്ബോർഡിലേക്ക് പകർത്തി';

  @override
  String get gigRibbonView => 'കാണുക';

  @override
  String get gigDetailsUrgent => 'അടിയന്തിരം';

  @override
  String get gigDetailsGigCompleted => 'ജോലി പൂർത്തിയായി';

  @override
  String get gigDetailsGigInProgress => 'ജോലി നടക്കുന്നു';

  @override
  String get gigDetailsEngineerArriving => 'എഞ്ചിനീയർ വരുന്നു';

  @override
  String get gigDetailsGigStartPending => 'ജോലി ആരംഭിക്കാൻ താമസിക്കുന്നു';

  @override
  String get gigDetailsCancelGig => 'ജോലി റദ്ദാക്കുക';

  @override
  String get gigDetailsReject => 'നിരസിക്കുക';

  @override
  String get gigDetailsStart => 'ആരംഭിക്കുക';

  @override
  String get gigDetailsHire => 'നിയമിക്കുക';

  @override
  String get gigDetailsMarkAsDone => 'പൂർത്തിയായി അടയാളപ്പെടുത്തുക';

  @override
  String get gigHistoryAll => 'എല്ലാം';

  @override
  String get gigHistoryThisMonth => 'ഈ മാസം';

  @override
  String get gigHistoryCompleted => 'പൂർത്തിയായി';

  @override
  String get gigHistoryEmpty => 'ഇനിയും ജോലികളൊന്നുമില്ല.';

  @override
  String get quoteHistoryAll => 'എല്ലാം';

  @override
  String get quoteHistoryHired => 'ജോലിയില്‍ എടുത്തു';

  @override
  String get quoteHistoryPending => 'പെന്‍ഡിംഗ്';

  @override
  String get quoteHistoryRejected => 'നിരസിച്ചു';

  @override
  String get notificationsTitle => 'അറിയിപ്പുകൾ';

  @override
  String get notificationsPauseAllTitle => 'എല്ലാം നിർത്തുക';

  @override
  String get notificationsPauseAllSubtitle =>
      'എല്ലാ അറിയിപ്പുകളും താൽക്കാലികമായി നിർത്തുക';

  @override
  String get notificationsPushOnlyInfo =>
      'ഈ ക്രമീകരണങ്ങൾ പുഷ് നോട്ടിഫിക്കേഷനുകളെ മാത്രമേ ബാധിക്കൂ. ഇൻ-ആപ്പ് അലർട്ടുകളും ചാറ്റ് ബാനറുകളും ഇപ്പോഴും കാണിക്കും.';

  @override
  String get notificationsSystemAlerts => 'സിസ്റ്റം അലർട്ടുകൾ';

  @override
  String get notificationsSocialSection => 'സോഷ്യൽ';

  @override
  String get notificationsNewGigPostings => 'പുതിയ ജോബ് പോസ്റ്റിംഗ്‌കൾ';

  @override
  String get notificationsQuoteStatusUpdates => 'ബിഡ് നില പുതുക്കലുകൾ';

  @override
  String get notificationsLikes => 'ലൈക്കുകൾ';

  @override
  String get notificationsFollows => 'ഫോളോകൾ';

  @override
  String get notificationsMessagesSection => 'സന്ദേശങ്ങൾ';

  @override
  String get notificationsDirectMessages => 'നേരിട്ടുള്ള സന്ദേശങ്ങൾ';

  @override
  String get notificationsComments => 'അഭിപ്രായങ്ങൾ';

  @override
  String get notificationsMentions => 'പരാമർശങ്ങൾ';

  @override
  String get notificationsReplies => 'മറുപടികൾ';

  @override
  String get notificationsVideoSection => 'വീഡിയോ';

  @override
  String get notificationsVideoUpdates => 'വീഡിയോ അപ്‌ഡേറ്റുകൾ';

  @override
  String get notificationsPromotionSection => 'പ്രമോഷൻ';

  @override
  String get notificationsPersonalizedOffers => 'വ്യക്തിഗത ഓഫറുകൾ';

  @override
  String get notificationsNewsletter => 'ന്യൂസ്‌ലെറ്റർ';

  @override
  String get contactSupportIntro =>
      'താഴെ ഞങ്ങളെ ബന്ധപ്പെടുകയോ പ്രശ്നം റിപ്പോർട്ട് ചെയ്യുകയോ ചെയ്യൂ. ഞങ്ങളുടെ ടീം കഴിയുന്നത്ര വേഗം നിങ്ങളെ ബന്ധപ്പെടും.';

  @override
  String get contactSupportSectionCustomerSupport => 'കസ്റ്റമർ സപ്പോർട്ട്';

  @override
  String get contactSupportEmailLabel => 'ഇമെയിൽ വിലാസം';

  @override
  String get contactSupportEmailValue => 'hello@neosenth.com';

  @override
  String get contactSupportReportProblemSubtitle =>
      'ഇവിടെ ഒരു പ്രശ്നമോ സാങ്കേതിക പരാതിയോ സമർപ്പിക്കുക';

  @override
  String get helpSupportSectionContactUs => 'ഞങ്ങളുമായി ബന്ധപ്പെടുക';

  @override
  String get helpSupportSectionFaq => 'പതിവായി ചോദിക്കുന്ന ചോദ്യങ്ങൾ';

  @override
  String get helpSupportContactSupportButton => 'സപ്പോർട്ടുമായി ബന്ധപ്പെടുക';

  @override
  String get helpSupportFaqQ1 => 'ഒരു ജോലി എങ്ങനെ പോസ്റ്റ് ചെയ്യാം?';

  @override
  String get helpSupportFaqA1 =>
      'ഫീഡ് ടാബിൽ + ബട്ടൺ ടാപ്പ് ചെയ്യുക, അല്ലെങ്കിൽ തൊഴിലുകളുടെ സെക്ഷൻ തുറന്ന് \"ജോബ് പോസ്റ്റ് ചെയ്യുക\" ടാപ്പ് ചെയ്യുക. വിശദാംശങ്ങൾ പൂരിപ്പിച്ച് പ്രസിദ്ധീകരിക്കുക.';

  @override
  String get helpSupportFaqQ2 => 'ഏത് പേയ്‌മെന്റ് മാർഗങ്ങൾ പിന്തുണയ്ക്കുന്നു?';

  @override
  String get helpSupportFaqA2 =>
      'ഞങ്ങൾ കാർഡ്, UPI, ഡിജിറ്റൽ വാലറ്റ് മാർഗങ്ങളിലൂടെ പേയ്‌മെന്റ് സ്വീകരിക്കുന്നു. സെറ്റിംഗ്സിൽ നിന്ന് പേയ്‌മെന്റ് മാർഗങ്ങൾ ചേർക്കാനോ മാറ്റാനോ കഴിയും.';

  @override
  String get helpSupportFaqQ3 => 'എന്റെ അക്കൗണ്ട് എങ്ങനെ വെരിഫൈ ചെയ്യാം?';

  @override
  String get helpSupportFaqA3 =>
      'പ്രൊഫൈൽ പൂർത്തിയാക്കി മൊബൈൽ നമ്പർ ചേർക്കുക. ഐഡന്റിറ്റി സ്ഥിരീകരിക്കാൻ ഞങ്ങൾ OTP അല്ലെങ്കിൽ ലിങ്ക് അയയ്ക്കാം.';

  @override
  String get helpSupportFaqQ4 => 'ഞാൻ ഹയർ ചെയ്ത സേവനം റദ്ദാക്കാനാകുമോ?';

  @override
  String get helpSupportFaqA4 =>
      'അതെ. ജോലി തുടങ്ങുന്നതിന് മുമ്പ് ബന്ധപ്പെട്ട ജോബ് അല്ലെങ്കിൽ ബിഡ് വിശദാംശങ്ങൾ തുറന്ന് \"Cancel\" ഉപയോഗിക്കുക. റിഫണ്ട് ഞങ്ങളുടെ റദ്ദാക്കൽ നയത്തിന് അനുസരിച്ചിരിക്കും.';

  @override
  String get reportProblemIssueTitleLabel => 'ഇഷ്യു ടൈറ്റിൽ';

  @override
  String get reportProblemIssueTitleHint =>
      'ഉദാ: ജോബ് വീഡിയോ അപ്‌ലോഡ് ചെയ്യാൻ കഴിയുന്നില്ല';

  @override
  String get reportProblemDescriptionLabel => 'വിവരണം';

  @override
  String get reportProblemDescriptionHint => 'നിങ്ങളുടെ പ്രശ്നം ഇവിടെ എഴുതുക';

  @override
  String get reportProblemSupportingText => 'സഹായക ടെക്സ്റ്റ്';

  @override
  String get reportProblemUploadProofLabel => 'പ്രൂഫ് അപ്‌ലോഡ് ചെയ്യുക';

  @override
  String get reportProblemUploadButtonTitle => 'ഇമേജുകളോ വീഡിയോകളോ ചേർക്കുക';

  @override
  String get reportProblemUploadButtonSubtitle =>
      'പരമാവധി 3 ഫയലുകൾ (ഓരോന്നും 100MB വരെ)';

  @override
  String get reportProblemSubmitButton => 'സബ്മിറ്റ്';

  @override
  String get customerReviews => 'ഉപഭോക്തൃ അവലോകനങ്ങൾ';

  @override
  String get gigDetailsAccept => 'സ്വീകരിക്കുക';

  @override
  String get gigQuoteUnavailable => 'ബിഡ് (ലഭ്യമല്ല)';

  @override
  String get gigViewQuote => 'ബിഡ് കാണുക';

  @override
  String get gigQuoteAction => 'ബിഡ്';

  @override
  String get selectedDate => 'തിരഞ്ഞെടുത്ത തീയതി';

  @override
  String get myQuotesTitle => 'എന്റെ ബിഡുകൾ';

  @override
  String get quotesFilterAll => 'എല്ലാം';

  @override
  String get quotesFilterHired => 'ജോലിക്ക് എടുത്തു';

  @override
  String get quotesFilterPending => 'ബാക്കി ഉണ്ട്';

  @override
  String get quotesFilterRejected => 'നിരസിച്ചു';

  @override
  String get quotesNoQuotes => 'ഇതുവരെ ബിഡുകൾ ഇല്ല.';

  @override
  String get quotesCancelConfirmTitle => 'ഈ ബിഡ് റദ്ദാക്കണോ?';

  @override
  String get quotesCancelConfirmMessage =>
      'നിങ്ങൾക്ക് ഈ ബിഡ് റദ്ദാക്കണമെന്ന് ഉറപ്പാണോ? ഈ പ്രവർത്തനം മാറ്റാൻ കഴിയില്ല.';

  @override
  String get quotesKeepQuote => 'ബിഡ് നിലനിർത്തുക';

  @override
  String get quotesConfirmCancel => 'റദ്ദാക്കുന്നത് സ്ഥിരീകരിക്കുക';

  @override
  String get quotesCancelSuccess => 'ബിഡ് വിജയകരമായി റദ്ദാക്കി';

  @override
  String get quotesCancelError => 'ബിഡ് റദ്ദാക്കുന്നതിൽ പരാജയപ്പെട്ടു';

  @override
  String get quotesViewDetails => 'വിശദാംശങ്ങൾ കാണുക';

  @override
  String get quotesCancelling => 'റദ്ദാക്കുന്നു...';

  @override
  String get quotesCancelQuote => 'ബിഡ് റദ്ദാക്കുക';

  @override
  String get quotesStatusPending => 'ബാക്കി ഉണ്ട്';

  @override
  String get quotesStatusAccepted => 'സ്വീകരിച്ചു';

  @override
  String get quotesStatusRejected => 'നിരസിച്ചു';

  @override
  String get quotesStatusWithdrawn => 'പിൻവലിച്ചു';

  @override
  String get quotesStatusHired => 'നിയമിക്കപ്പെട്ടു';

  @override
  String get quotesStatusUnknown => 'അജ്ഞാതം';

  @override
  String get quoteDetailsYourAmount => 'നിങ്ങളുടെ ബിഡ് തുക';

  @override
  String get quoteDetailsGigDescription => 'ജോലി വിവരണം';

  @override
  String quoteDetailsSubmittedAt(String time) {
    return '$time മുമ്പ് സമർപ്പിച്ചു';
  }

  @override
  String get quoteDetailsEmployer => 'തൊഴിലുടമ';

  @override
  String get quoteDetailsRejectedMessage =>
      'ഈ ബിഡ് തിരഞ്ഞെടുക്കപ്പെട്ടില്ല. മറ്റ് ജോലികൾ അന്വേഷിക്കുകയും അപേക്ഷിക്കുന്നത് തുടരുകയും ചെയ്യുക.';

  @override
  String get quoteDetailsChatWithClient => 'ക്ലയന്റുമായി ചാറ്റ് ചെയ്യുക';

  @override
  String get gigDetailTitle => 'ജോലി';

  @override
  String get quotesSectionTitle => 'ബിഡുകൾ';

  @override
  String get couldNotLoadQuotes => 'ബിഡുകൾ ലോഡ് ചെയ്യാൻ കഴിഞ്ഞില്ല';

  @override
  String get quoteAcceptedMessage => 'ബിഡ് സ്വീകരിച്ചു';

  @override
  String get quoteRejectedMessage => 'ബിഡ് നിരസിച്ചു';

  @override
  String get failedToAcceptQuote => 'ബിഡ് സ്വീകരിക്കുന്നതിൽ പരാജയപ്പെട്ടു';

  @override
  String get failedToRejectQuote => 'ബിഡ് നിരസിക്കുന്നതിൽ പരാജയപ്പെട്ടു';

  @override
  String get hiredSuccessMessage =>
      'നിയമിക്കപ്പെട്ടു! നിങ്ങൾക്ക് സംഭാഷണത്തിൽ ചാറ്റ് ചെയ്യാം.';

  @override
  String get failedToHire => 'നിയമിക്കുന്നതിൽ പരാജയപ്പെട്ടു';

  @override
  String get quoterLabel => 'ബിഡർ';

  @override
  String get chatAction => 'ചാറ്റ്';

  @override
  String get gigNotFound => 'ജോലി കണ്ടെത്താനായില്ല';

  @override
  String gigQuoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ബിഡുകൾ',
      one: '1 ബിഡ്',
    );
    return '$_temp0';
  }

  @override
  String get gigPostedByYou =>
      'നിങ്ങൾ ഈ ജോലി പോസ്റ്റ് ചെയ്തിട്ടുണ്ട്. ജോലി വിശദാംശങ്ങളിൽ നിന്ന് ബിഡുകൾ കാണുക.';

  @override
  String get gigQuotedingClosed => 'ഈ ജോലിക്കുള്ള ബിഡ്ഡിംഗ് അവസാനിച്ചു.';

  @override
  String quotesLeftToday(int count) {
    return 'ഇന്ന് ബാക്കിയുള്ള ബിഡുകൾ: $count';
  }

  @override
  String get noQuotesLeftToday =>
      'നിങ്ങൾക്ക് ഇന്ന് ബിഡുകളൊന്നും ബാക്കിയില്ല. നാളെ വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get quoteAmountLabel => 'തുക (INR)';

  @override
  String get quotePitchLabel => 'പിച്ച് (ഓപ്ഷണൽ)';

  @override
  String get submitQuoteAction => 'ബിഡ് സമർപ്പിക്കുക';

  @override
  String get enterValidAmount => 'സാധുവായ ഒരു തുക നൽകുക';

  @override
  String get pitchTooLong => 'പിച്ച് വളരെ വലുതാണ്';

  @override
  String get quoteQueuedOffline => 'ഓൺലൈൻ ആകുമ്പോൾ ബിഡ് സമർപ്പിക്കപ്പെടും';

  @override
  String get quotePlacedSuccess => 'ബിഡ് വിജയകരമായി സമർപ്പിച്ചു';

  @override
  String get quoteSourceUnavailable =>
      'ഉറവിട വീഡിയോ ലഭ്യമല്ല. ഈ ജോലിക്ക് ഇനി ബിഡുകൾ സ്വീകരിക്കാൻ കഴിയില്ല.';

  @override
  String get quotePlaceError => 'ബിഡ് സമർപ്പിക്കുന്നതിൽ പരാജയപ്പെട്ടു';

  @override
  String get quotesQuotaUnavailable => 'ക്വോട്ട ലഭ്യമല്ല';

  @override
  String get quotesTimeJustNow => 'ഇപ്പോൾ';

  @override
  String quotesTimeMinsAgo(int minutes) {
    return '$minutes മിനിറ്റ് മുമ്പ്';
  }

  @override
  String quotesTimeHrsAgo(int hours) {
    return '$hours മണിക്കൂർ മുമ്പ്';
  }

  @override
  String quotesTimeDaysAgo(int days) {
    return '$days ദിവസം മുമ്പ്';
  }

  @override
  String quotesLeft(int left, int total) {
    return '$left/$total ബാക്കിയുണ്ട്';
  }

  @override
  String get gigLabel => 'ജോലി';

  @override
  String quoteCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ബിഡുകൾ',
      one: '1 ബിഡ്',
    );
    return '$_temp0';
  }

  @override
  String get remoteLabel => 'റിമോട്ട്';

  @override
  String distanceAwayLabel(int km) {
    return '$km കിലോമീറ്റർ അകലെ';
  }

  @override
  String get moreLabel => 'കൂടുതൽ';

  @override
  String get lessLabel => 'കുറച്ച്';

  @override
  String get editPostLabel => 'പോസ്റ്റ് എഡിറ്റ് ചെയ്യുക';

  @override
  String get deletePostLabel => 'നീക്കം ചെയ്യുക';

  @override
  String get deleteVideoTitle => 'വീഡിയോ നീക്കം ചെയ്യുക';

  @override
  String get deleteVideoConfirmation =>
      'നിങ്ങൾക്ക് ഈ വീഡിയോ നീക്കം ചെയ്യണമെന്ന് ഉറപ്പാണോ? ഈ പ്രവർത്തനം മാറ്റാൻ കഴിയില്ല.';

  @override
  String get notInterestedInPost => 'ഈ പോസ്റ്റിൽ താൽപ്പര്യമില്ല';

  @override
  String get reportLabel => 'റിപ്പോർട്ട്';

  @override
  String get interestedInPost => 'ഈ പോസ്റ്റിൽ താൽപ്പര്യമുണ്ട്';

  @override
  String get notInterestedInVideo => 'എനിക്ക് ഈ വീഡിയോയിൽ താൽപ്പര്യമില്ല';

  @override
  String notInterestedInCreator(String username) {
    return 'എനിക്ക് @$username-ൽ താൽപ്പര്യമില്ല';
  }

  @override
  String get alreadySeenVideo => 'ഞാൻ ഈ വീഡിയോ മുമ്പ് കണ്ടിട്ടുണ്ട്';

  @override
  String get otherLabel => 'മറ്റുള്ളവ';

  @override
  String get notInterestedTitle => 'താൽപ്പര്യമില്ല';

  @override
  String get reportReasonHateSpeech => 'വിദ്വേഷ പ്രസംഗം';

  @override
  String get reportReasonViolence => 'അക്രമം';

  @override
  String get reportReasonNudity => 'നഗ്നത';

  @override
  String get reportReasonMisinformation => 'തെറ്റായ വിവരങ്ങൾ';

  @override
  String get reportReasonCopyright => 'പകർപ്പവകാശം';

  @override
  String get reportReasonSelfHarm => 'സ്വയം ഉപദ്രവിക്കൽ';

  @override
  String get reportVideoReasonFake =>
      'വ്യാജമായത് അല്ലെങ്കിൽ തെറ്റിദ്ധരിപ്പിക്കുന്നത്';

  @override
  String get reportVideoReasonScam => 'വഞ്ചന അല്ലെങ്കിൽ സ്കാം';

  @override
  String get reportVideoReasonInappropriate =>
      'അനുയോജ്യമല്ലാത്തതോ ആക്ഷേപകരമായതോ ആയ ഉള്ളടക്കം';

  @override
  String get reportVideoReasonDangerous =>
      'അപകടകരമായ അല്ലെങ്കിൽ നിയമവിരുദ്ധമായ പ്രവർത്തനം';

  @override
  String get reportVideoReasonHarassment =>
      'ഉപദ്രവം അല്ലെങ്കിൽ അധിക്ഷേപകരമായ ഭാഷ';

  @override
  String get reportVideoReasonNudity => 'നഗ്നത അല്ലെങ്കിൽ ലൈംഗിക പ്രവർത്തനം';

  @override
  String get reportVideoReasonPrivacy => 'സ്വകാര്യതയുടെ ലംഘനം';

  @override
  String get originalSoundLabel => 'ഒറിജിനൽ സൗണ്ട്';

  @override
  String get creatorLabel => 'സ്രഷ്ടാവ്';

  @override
  String get userLabel => 'ഉപയോക്താവ്';

  @override
  String get searchHint => 'തിരയുക';

  @override
  String get copyLinkLabel => 'ലിങ്ക് കോപ്പി ചെയ്യുക';

  @override
  String get whatsappLabel => 'WhatsApp';

  @override
  String get smsLabel => 'SMS';

  @override
  String get facebookLabel => 'Facebook';

  @override
  String get threadsLabel => 'Threads';

  @override
  String get moreShareLabel => 'കൂടുതൽ';

  @override
  String get linkCopiedMessage => 'ലിങ്ക് ക്ലിപ്പ്ബോർഡിലേക്ക് കോപ്പി ചെയ്തു';

  @override
  String get commentsTitle => 'കമന്റുകൾ';

  @override
  String get noCommentsMessage => 'ഇതുവരെ കമന്റുകൾ ഒന്നുമില്ല.';

  @override
  String get writeCommentHint => 'നിങ്ങൾ ഇതിനെക്കുറിച്ച് എന്ത് ചിന്തിക്കുന്നു?';

  @override
  String get replyAction => 'മറുപടി നൽകുക';

  @override
  String viewReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count മറുപടികൾ കാണുക',
      one: '1 മറുപടി കാണുക',
    );
    return '$_temp0';
  }

  @override
  String get hideReplies => 'മറുപടികൾ മറയ്ക്കുക';

  @override
  String get editCommentAction => 'കമന്റ് എഡിറ്റ് ചെയ്യുക';

  @override
  String get deleteCommentAction => 'കമന്റ് ഡിലീറ്റ് ചെയ്യുക';

  @override
  String get deleteCommentTitle => 'കമന്റ് ഡിലീറ്റ് ചെയ്യണോ?';

  @override
  String get deleteCommentConfirmation => 'ഈ കമന്റ് നീക്കം ചെയ്യപ്പെടും.';

  @override
  String get reportCommentTitle => 'കമന്റ് റിപ്പോർട്ട് ചെയ്യുക';

  @override
  String get commentReportedMessage =>
      'കമന്റ് റിപ്പോർട്ട് ചെയ്തു. കമ്മ്യൂണിറ്റിയെ സുരക്ഷിതമായി സൂക്ഷിക്കാൻ സഹായിച്ചതിന് നന്ദി.';

  @override
  String get alreadyReportedComment =>
      'നിങ്ങൾ നേരത്തെ തന്നെ ഈ കമന്റ് റിപ്പോർട്ട് ചെയ്തിട്ടുണ്ട്.';

  @override
  String commentTooLongError(int max) {
    return 'കമന്റ് $max അക്ഷരങ്ങളിൽ കൂടാൻ പാടില്ല';
  }

  @override
  String replyingToLabel(String username) {
    return '@$username-ന് മറുപടി നൽകുന്നു';
  }

  @override
  String get editingCommentLabel => 'കമന്റ് എഡിറ്റ് ചെയ്യുന്നു';

  @override
  String get alertsFilterAll => 'എല്ലാം';

  @override
  String get alertsFilterQuotes => 'ക്വോട്ട്';

  @override
  String get alertsFilterLikes => 'ലൈക്കുകൾ';

  @override
  String get alertsFilterComments => 'കമന്റുകൾ';

  @override
  String get alertsFilterFollowers => 'ഫോളോവേഴ്സ്';

  @override
  String get alertTitleNewLike => 'പുതിയ ലൈക്ക്';

  @override
  String get alertTitleNewComment => 'പുതിയ കമന്റ്';

  @override
  String get alertTitleMention => 'പരാമർശം';

  @override
  String get alertTitleReply => 'മറുപടി';

  @override
  String get alertTitleNewFollower => 'പുതിയ ഫോളോവർ';

  @override
  String get alertTitleNewMessage => 'പുതിയ സന്ദേശം';

  @override
  String get alertTitleVideoReady => 'വീഡിയോ തയ്യാറാണ്';

  @override
  String get alertTitleMilestone => 'നാഴികക്കല്ല്';

  @override
  String get alertTitleAlert => 'അലെർട്';

  @override
  String get alertTitleQuoteAlert => 'ക്വോട്ട് അലർട്ട്';

  @override
  String get alertSubtitleNewFollowerNoActor =>
      'നിങ്ങൾക്ക് പുതിയ ഫോളോവർ ഉണ്ട്.';

  @override
  String alertSubtitleNewFollowerActor(String actor) {
    return '$actor നിങ്ങളെ പിന്തുടരാൻ തുടങ്ങി.';
  }

  @override
  String get alertSubtitleDefaultNoActor =>
      'നിങ്ങൾക്ക് പുതിയ അപ്‌ഡേറ്റ് ഉണ്ട്.';

  @override
  String alertSubtitleDefaultActor(String actor) {
    return '$actor ഒരു അപ്‌ഡേറ്റ് അയച്ചു.';
  }

  @override
  String get alertQuoteBestMatch => 'ഏറ്റവും അനുയോജ്യമായത്';

  @override
  String get alertQuoteHighlyRated => 'ഉയർന്ന റേറ്റിംഗ്';

  @override
  String alertQuoteSubtitle(String actor) {
    return '$actor ഒരു ക്വോട്ട് അയച്ചു.';
  }

  @override
  String get alertQuoteSubtitleFallback => 'ആരോ ഒരു ക്വോട്ട് അയച്ചു.';

  @override
  String get alertQuoteOutcomeAccepted => 'നിങ്ങളുടെ ക്വോട്ട് സ്വീകരിച്ചു.';

  @override
  String get alertQuoteOutcomeRejected =>
      'നിങ്ങളുടെ ക്വോട്ട് തിരഞ്ഞെടുക്കപ്പെട്ടില്ല.';

  @override
  String get alertQuoteQuotaRefunded => 'നിങ്ങളുടെ ക്വോട്ടാ തിരികെ ലഭിച്ചു.';

  @override
  String get alertSectionToday => 'ഇന്ന്';

  @override
  String get alertSectionYesterday => 'ഇന്നലെ';

  @override
  String get alertSectionLast7Days => 'കഴിഞ്ഞ 7 ദിവസം';

  @override
  String get alertSectionOlder => 'പഴയത്';

  @override
  String get alertActorAnd => 'കൂടാതെ';

  @override
  String alertActorOthers(int count) {
    return '$count പേർ';
  }

  @override
  String get alertTailLikedYourVideo => 'നിങ്ങളുടെ വീഡിയോ ലൈക്ക് ചെയ്തു';

  @override
  String get alertTailStartedFollowingYou => 'നിങ്ങളെ പിന്തുടരാൻ തുടങ്ങി';

  @override
  String get alertTailCommented => 'കമന്റ് ചെയ്തു:';

  @override
  String get alertTailCommentedOnYourVideo =>
      'നിങ്ങളുടെ വീഡിയോയിൽ കമന്റ് ചെയ്തു';

  @override
  String get alertTailMentionedYou => 'നിങ്ങളെ പരാമർശിച്ചു:';

  @override
  String get alertTailMentionedYouInComments =>
      'കമന്റുകളിൽ നിങ്ങളെ പരാമർശിച്ചു';

  @override
  String get alertTailRepliedToYourComment => 'നിങ്ങളുടെ കമന്റിന് മറുപടി നൽകി.';

  @override
  String get alertTailRepliedToYourCommentGrouped =>
      'നിങ്ങളുടെ കമന്റിന് മറുപടി നൽകി';

  @override
  String get alertTailSentAQuote => 'ഒരു ക്വോട്ട് അയച്ചു.';

  @override
  String get alertTailSharedYourVideo => 'നിങ്ങളുടെ വീഡിയോ ഷെയർ ചെയ്തു';

  @override
  String get alertQuoteAccepted => 'സ്വീകരിച്ചു';

  @override
  String get alertQuoteDenied => 'നിരസിച്ചു';

  @override
  String get alertQuoteCompleted => 'പൂർത്തിയായി';

  @override
  String get alertActionAccept => 'സ്വീകരിക്കുക';

  @override
  String get alertActionDeny => 'നിരസിക്കുക';

  @override
  String get alertActionChat => 'ചാറ്റ്';

  @override
  String get alertActionOpen => 'തുറക്കുക';

  @override
  String get alertActionView => 'കാണുക';

  @override
  String get alertActionProfile => 'പ്രൊഫൈൽ';

  @override
  String get alertActionDefault => 'പ്രവർത്തനം';

  @override
  String get alertActionMessage => 'സന്ദേശം';

  @override
  String get alertActionFollowBack => 'തിരികെ പിന്തുടരുക';

  @override
  String get viewQuoteTitle => 'ക്വോട്ട് കാണുക';

  @override
  String get viewQuoteQuotedPrice => 'ക്വോട്ട് ചെയ്ത വില';

  @override
  String get viewQuoteWithdrawn => 'പിൻവലിച്ചു';

  @override
  String get chatUnknownUser => 'അജ്ഞാതം';

  @override
  String get chatPeerUnknown => 'ചാറ്റ്';

  @override
  String get chatPeerLoadFailed => 'പ്രൊഫൈൽ ലോഡ് ചെയ്യാൻ കഴിഞ്ഞില്ല';

  @override
  String get chatPeerOnline => 'ഓൺലൈൻ';

  @override
  String chatPeerLastSeen(String time) {
    return 'അവസാനം കണ്ടത് $time';
  }

  @override
  String get searchGigsPeopleOrServices =>
      'ജോലികൾ, ആളുകൾ അല്ലെങ്കിൽ സേവനങ്ങൾ തിരയുക...';

  @override
  String get searchHintShort => 'തിരയുക';

  @override
  String get recentSearchesTitle => 'സമീപകാലം';

  @override
  String get suggestionsTitle => 'നിർദേശങ്ങൾ';

  @override
  String get continueTypingPrompt => 'നിർദേശങ്ങൾ കാണാൻ ടൈപ്പ് ചെയ്യുക.';

  @override
  String get searchOverlayEmptyMessage =>
      'ജോലികൾ, ആളുകൾ, അല്ലെങ്കിൽ വിഷയങ്ങൾ തിരയുക.';

  @override
  String get seeAllLabel => 'എല്ലാം കാണുക';

  @override
  String get searchActionLabel => 'തിരയുക';

  @override
  String get retryLabel => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get noResultsFoundLabel => 'ഫലങ്ങളൊന്നും കണ്ടെത്തിയില്ല';

  @override
  String get videosTabLabel => 'വീഡിയോകൾ';

  @override
  String get peopleTabLabel => 'ആൾക്കാർ';

  @override
  String get topicsTabLabel => 'വിഷയങ്ങൾ';

  @override
  String get urgentJobsTitle => 'തൽക്ഷണ ജോലികൾ';

  @override
  String get nearbyJobsTitle => 'സമീപത്തെ ജോലികൾ';

  @override
  String get remoteHybridJobsTitle => 'റിമോട്ട് & ഹൈബ്രിഡ്';

  @override
  String get discoverEmptyStateMessage =>
      'ഇവിടെ കാണിക്കാൻ ഒന്നും ഇതുവരെ കണ്ടെത്തിയിട്ടില്ല.';

  @override
  String get discoverPeopleEmptyMessage => 'ഇനിയും ആളുകളുടെ നിർദേശങ്ങളില്ല.';

  @override
  String get discoverTopicsEmptyMessage => 'ഇനിയും വിഷയ നിർദേശങ്ങളില്ല.';

  @override
  String get locationPermissionNeededTitle =>
      'സമീപത്തെ ജോലികൾക്കായി ലൊക്കേഷൻ ഓണാക്കുക';

  @override
  String get locationPermissionNeededMessage =>
      'സമീപത്തെ ഓൺ-സൈറ്റ് ഗിഗുകളും മികച്ച പ്രാദേശിക നിർദേശങ്ങളും ലഭിക്കാൻ ലൊക്കേഷൻ ആക്സസ് ഓണാക്കുക.';

  @override
  String get locationServiceOffTitle => 'ലൊക്കേഷൻ സേവനങ്ങൾ ഓണാക്കുക';

  @override
  String get locationServiceOffMessage =>
      'ലൊക്കേഷൻ സേവനങ്ങൾ ഇപ്പോൾ ഓഫ് ആയതിനാൽ സമീപത്തെ ജോലി വിഭാഗങ്ങൾ പരിമിതമായിരിക്കാം.';

  @override
  String kmAwayLabel(int count) {
    return '$count കിലോമീറ്റർ അകലെ';
  }

  @override
  String postsCountLabel(String count) {
    return '$count പോസ്റ്റുകൾ';
  }

  @override
  String viewsCountLabel(String count) {
    return '$count കാഴ്ചകൾ';
  }

  @override
  String likesCountLabel(String count) {
    return '$count ലൈക്കുകൾ';
  }

  @override
  String get tryAgain => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get useCamera => 'ക്യാമറ ഉപയോഗിക്കുക';

  @override
  String get useGallery => 'ഗാലറി ഉപയോഗിക്കുക';

  @override
  String get photosTab => 'ഫോട്ടോകൾ';

  @override
  String get albumsTab => 'ആൽബങ്ങൾ';

  @override
  String get permissionNotificationPrimerMessage =>
      'ViHi uses notifications to keep you updated about messages, quotes, and activity that matters to you.';

  @override
  String get permissionNotificationPrimerFooter =>
      'സ്വകാര്യത ആദ്യം: ഇത് നിങ്ങൾക്ക് ഏത് സമയത്തും സെറ്റിംഗ്സിൽ മാറ്റാം.';

  @override
  String get permissionMicrophonePrimerMessage =>
      'ViHi uses your microphone when you record voiceovers or videos with sound.';

  @override
  String get permissionMicrophonePrimerFooter =>
      'സ്വകാര്യത ആദ്യം: നിങ്ങൾ റെക്കോർഡ് ചെയ്യാൻ തിരഞ്ഞെടുക്കുമ്പോൾ മാത്രമേ ശബ്ദം പകർത്തൂ.';

  @override
  String get permissionPhotosPrimerMessage =>
      'ViHi uses your photo library so you can browse photos and videos when you choose to share or update content.';

  @override
  String get permissionCameraPrimerMessage =>
      'ViHi uses your camera so you can capture photos and videos when you choose to create content.';

  @override
  String get permissionLocationTitle => 'ലൊക്കേഷൻ ആക്സസ്';

  @override
  String get permissionLocationPrimerMessage =>
      'ViHi uses your location to tag posts, improve nearby matches, and support location-based features when you use them.';

  @override
  String get permissionMicrophoneBlockedTitle => 'മൈക്രോഫോൺ പ്രവർത്തനരഹിതമാണ്';

  @override
  String get permissionMicrophoneBlockedMessage =>
      'മൈക്രോഫോൺ ആക്സസ് പ്രവർത്തനരഹിതമാണ്. ശബ്ദം റെക്കോർഡ് ചെയ്യാൻ അത് സെറ്റിംഗ്സിൽ പ്രവർത്തനക്ഷമമാക്കുക.';

  @override
  String get permissionMicrophoneRequired =>
      'ശബ്ദം റെക്കോർഡ് ചെയ്യാൻ മൈക്രോഫോൺ ആക്സസ് ആവശ്യമാണ്.';

  @override
  String get mediaPickerPermissionMessage =>
      'ViHi uses your photo library so you can browse photos and videos.';

  @override
  String get mediaPickerPermissionBlockedMessage =>
      'ഫോട്ടോ ആക്സസ് ഓഫ് ആണ്. നിങ്ങളുടെ ലൈബ്രറി തുടർന്നു ബ്രൗസ് ചെയ്യാൻ സെറ്റിംഗ്സ് തുറക്കുക.';

  @override
  String get mediaPickerNoAlbumsFound => 'ആൽബങ്ങൾ ഒന്നും കണ്ടെത്തിയില്ല.';

  @override
  String get cameraScreenPermissionMessage =>
      'ViHi uses your camera so you can capture photos and videos in ViHi.';

  @override
  String mediaPickerSelectedCount(int count) {
    return '$count എണ്ണം തിരഞ്ഞെടുത്തു';
  }

  @override
  String get mediaPickerHdLabel => 'HD';

  @override
  String get cameraModeVideo => 'വീഡിയോ';

  @override
  String get cameraModePhoto => 'ഫോട്ടോ';

  @override
  String get createPostLocationPermissionRequiredMessage =>
      'പോസ്റ്റുകൾ സൃഷ്ടിക്കാനും AI വിശകലനം പ്രവർത്തിപ്പിക്കാനും ലൊക്കേഷൻ ആക്സസ് ആവശ്യമാണ്.';

  @override
  String get createPostInProgressMessage =>
      'നിലവിലെ പോസ്റ്റ് പൂർത്തിയാകുന്നത് വരെ ദയവായി കാത്തിരിക്കുക.';

  @override
  String get createPostDialogTitle =>
      'നിങ്ങൾ എന്താണ്\nപോസ്റ്റ് ചെയ്യാൻ ആഗ്രഹിക്കുന്നത്?';

  @override
  String get createPostNormalOptionTitle => 'സാധാരണ പോസ്റ്റ്';

  @override
  String get createPostNormalOptionSubtitle => 'ഒരു സാധാരണ വീഡിയോ പങ്കിടുക';

  @override
  String get createPostGigOptionTitle => 'ഗിഗ് പോസ്റ്റ്';

  @override
  String get createPostGigOptionSubtitle => 'ഗിഗ് വീഡിയോ പങ്കിടുക';

  @override
  String get alertGenericLikedYourVideo =>
      'നിങ്ങളുടെ വീഡിയോ ലൈക്ക് ചെയ്യപ്പെട്ടു';

  @override
  String get alertGenericStartedFollowingYou => 'നിങ്ങൾക്ക് പുതിയ ഫോളോവർ ഉണ്ട്';

  @override
  String get alertGenericCommented => 'പുതിയ കമന്റ്:';

  @override
  String get alertGenericCommentedOnYourVideo =>
      'നിങ്ങളുടെ വീഡിയോയിൽ പുതിയ കമന്റ് വന്നു';

  @override
  String get alertGenericMentionedYou => 'നിങ്ങളെ പരാമർശിച്ചു:';

  @override
  String get alertGenericMentionedYouInComments =>
      'കമന്റുകളിൽ നിങ്ങളെ പരാമർശിച്ചു';

  @override
  String get alertGenericRepliedToYourComment =>
      'നിങ്ങളുടെ കമന്റിന് പുതിയ മറുപടി ലഭിച്ചു.';

  @override
  String get alertGenericRepliedToYourCommentGrouped =>
      'നിങ്ങളുടെ കമന്റിന് പുതിയ മറുപടി ലഭിച്ചു';

  @override
  String get alertGenericSentAQuote => 'ആരോ ഒരു ക്വോട്ട് അയച്ചു.';

  @override
  String get alertGenericSharedYourVideo =>
      'നിങ്ങളുടെ വീഡിയോ ഷെയർ ചെയ്യപ്പെട്ടു';

  @override
  String chatBlockTitle(String username) {
    return '$username നെ ബ്ലോക്ക് ചെയ്യണോ?';
  }

  @override
  String get chatBlockDescription =>
      'അവർക്ക് ഇനി നിങ്ങളെ മെസേജ് ചെയ്യാനും, വിളിക്കാനും, ചാറ്റിൽ നിങ്ങളുടെ പ്രൊഫൈൽ കണ്ടെത്താനും കഴിയില്ല.';

  @override
  String get chatAlsoReportLabel => 'റിപ്പോർട്ടും ചെയ്യുക';

  @override
  String get chatAlsoReportMessage =>
      'ഞങ്ങളുടെ ടീം ഈ അക്കൗണ്ട് പരിശോധിക്കാൻ ഒരു റിപ്പോർട്ട് അയയ്ക്കുക.';

  @override
  String chatAlsoBlockLabel(String username) {
    return '$username നെ കൂടി ബ്ലോക്ക് ചെയ്യുക';
  }

  @override
  String get chatAlsoBlockMessage =>
      'അവർക്ക് ഇനി ViHiയിൽ നിങ്ങളെ ബന്ധപ്പെടാൻ കഴിയില്ല.';

  @override
  String get chatReportAndBlock => 'റിപ്പോർട്ട് ചെയ്ത് ബ്ലോക്ക് ചെയ്യുക';

  @override
  String get chatBlockRestrictedByWorkflow =>
      'നിങ്ങൾക്കിടയിൽ സജീവമായ ഹയർ ചെയ്ത ഗിഗ് ഉള്ളപ്പോൾ ഈ ഉപയോക്താവിനെ ബ്ലോക്ക് ചെയ്യാൻ കഴിയില്ല.';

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
