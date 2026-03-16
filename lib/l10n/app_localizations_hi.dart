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
  String get home => 'होम';

  @override
  String get discover => 'अन्वेषण';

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
  String get feedForYou => 'आपके लिए';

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
  String get offlineBannerMessage =>
      'You\'re offline. Some features may be limited.';

  @override
  String get errorInvalidOtp => 'अमान्य OTP। कृपया पुनः प्रयास करें।';

  @override
  String get pageNotFound => 'पृष्ठ नहीं मिला';

  @override
  String get phoneNumber => 'फ़ोन नंबर';

  @override
  String get or => 'या';

  @override
  String get signWithGoogle => 'Google से साइन इन करें';

  @override
  String get wrongCodeTryAgain => 'गलत कोड, कृपया पुनः प्रयास करें';

  @override
  String get failedToGetIdToken => 'ID टोकन प्राप्त करने में विफल';

  @override
  String get phoneNumberNotSet => 'फ़ोन नंबर सेट नहीं है';

  @override
  String get blockedAccounts => 'ब्लॉक किए गए खाते';

  @override
  String get unblock => 'अनब्लॉक करें';

  @override
  String get editProfile => 'प्रोफाइल संपादित करें';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get gender => 'लिंग';

  @override
  String get bioAbout => 'बायो / के बारे में';

  @override
  String get phoneNo => 'फ़ोन नं.';

  @override
  String get jobHistory => 'नौकरी का इतिहास';

  @override
  String get bidHistory => 'बोली का इतिहास';

  @override
  String get profilePosts => 'पोस्ट';

  @override
  String get profileFollowers => 'फॉलोअर';

  @override
  String get profileRatings => 'रेटिंग';

  @override
  String get profileJobsDone => 'नौकरियां पूरी';

  @override
  String get postUploadedSuccess => 'पोस्ट सफलतापूर्वक अपलोड हो गई!';

  @override
  String get videoFeedComingSoon => 'वीडियो फ़ीड जल्द आ रहा है';

  @override
  String get connectBackendToLoadVideos =>
      'वीडियो लोड करने के लिए बैकएंड से कनेक्ट करें';

  @override
  String get addAudio => 'ऑडियो जोड़ें';

  @override
  String get royaltyFreeMusic => 'रॉयल्टी फ्री म्यूज़िक';

  @override
  String get browseBuiltInLibrary => 'हमारी लाइब्रेरी ब्राउज़ करें';

  @override
  String get yourMusic => 'आपका संगीत';

  @override
  String get pickFromDevice => 'डिवाइस से चुनें';

  @override
  String get recordVoice => 'वॉयस रिकॉर्ड करें';

  @override
  String get recordYourOwnNarration => 'अपनी कहानी रिकॉर्ड करें';

  @override
  String get add => 'जोड़ें';

  @override
  String get segmentRemoved => 'सेगमेंट हटाया गया';

  @override
  String get segmentAdded => 'सेगमेंट जोड़ा गया!';

  @override
  String get audioRemoved => 'ऑडियो हटाया गया';

  @override
  String get exportError => 'एक्सपोर्ट त्रुटि';

  @override
  String get failedToRenderVideo => 'वीडियो रेंडर करने में विफल';

  @override
  String get processingVideo => 'वीडियो प्रोसेस हो रहा है...';

  @override
  String get exporting => 'एक्सपोर्ट हो रहा है...';

  @override
  String get failedToDownloadMusic =>
      'संगीत डाउनलोड करने में विफल। पुनः प्रयास करें।';

  @override
  String get libraryMusicApplied => 'लाइब्रेरी संगीत लागू किया गया';

  @override
  String get camera => 'कैमरा';

  @override
  String get gallery => 'गैलरी';

  @override
  String get cameraAccess => 'कैमरा एक्सेस';

  @override
  String get photoLibraryAccess => 'फोटो लाइब्रेरी एक्सेस';

  @override
  String get cameraAccessMessage =>
      'प्रोफाइल फोटो लेने के लिए ViHi को कैमरे की पहुंच चाहिए। इससे दूसरे आपको पहचान सकते हैं।';

  @override
  String get photoLibraryAccessMessage =>
      'प्रोफाइल फोटो चुनने के लिए ViHi को आपके फोटो की पहुंच चाहिए। इससे दूसरे आपको पहचान सकते हैं।';

  @override
  String get allowAccess => 'एक्सेस की अनुमति दें';

  @override
  String get notNow => 'अभी नहीं';

  @override
  String get openSettings => 'सेटिंग्स खोलें';

  @override
  String get cameraDisabled => 'कैमरा अक्षम';

  @override
  String get photosDisabled => 'फोटो अक्षम';

  @override
  String get cameraDisabledMessage =>
      'कैमरा एक्सेस अक्षम है। फोटो लेने के लिए सेटिंग्स में सक्षम करें।';

  @override
  String get photosDisabledMessage =>
      'फोटो लाइब्रेरी एक्सेस अक्षम है। फोटो चुनने के लिए सेटिंग्स में सक्षम करें।';

  @override
  String get allowVihiCameraGallery =>
      'ViHi को इस डिवाइस के कैमरे और गैलरी तक पहुंच की अनुमति दें?';

  @override
  String get allowAllTheTime => 'हर समय अनुमति दें';

  @override
  String get allowOnlyWhileUsing => 'ऐप इस्तेमाल करते समय ही अनुमति दें';

  @override
  String get deny => 'अस्वीकार करें';

  @override
  String get ok => 'ठीक है';

  @override
  String get inbox => 'इनबॉक्स';

  @override
  String get searchInbox => 'इनबॉक्स खोजें...';

  @override
  String get typeAMessage => 'संदेश लिखें...';

  @override
  String get messages => 'संदेश';

  @override
  String get noChatsYet => 'अभी तक कोई चैट नहीं';

  @override
  String get noChatsDescription =>
      'जब आप किसी से जुड़ेंगे, तो बातचीत यहां दिखेगी।';

  @override
  String get accept => 'स्वीकार करें';

  @override
  String get decline => 'अस्वीकार करें';

  @override
  String get connectionRequest => 'कनेक्शन अनुरोध';

  @override
  String get viewProfile => 'प्रोफाइल देखें';

  @override
  String get hired => 'नियुक्त';

  @override
  String get confirmHiring => 'नियुक्ति की पुष्टि करें';

  @override
  String get confirmHiringTitle => 'आप नियुक्त करने जा रहे हैं';

  @override
  String get addPost => 'पोस्ट जोड़ें';

  @override
  String get newPost => 'नई पोस्ट';

  @override
  String get createJobPost => 'नौकरी पोस्ट बनाएं';

  @override
  String get selectMedia => 'मीडिया चुनें';

  @override
  String get nextStep => 'अगला';

  @override
  String get alerts => 'अलर्ट';

  @override
  String get noNotifications => 'अभी तक कोई सूचना नहीं';

  @override
  String get noNotificationsDescription =>
      'जब आपको सूचनाएं मिलेंगी, वे यहां दिखेंगी।';

  @override
  String get ratingsAndReviews => 'रेटिंग और समीक्षाएं';

  @override
  String get notificationSettings => 'सूचना सेटिंग्स';

  @override
  String get language => 'भाषा';

  @override
  String get locationSettings => 'लोकेशन सेटिंग्स';

  @override
  String get clearCache => 'कैश साफ़ करें';

  @override
  String get cacheCleared => 'कैश साफ़ हो गया';

  @override
  String get reportProblem => 'समस्या रिपोर्ट करें';

  @override
  String get termsAndPrivacyPolicy => 'नियम और गोपनीयता नीति';

  @override
  String get account => 'खाता';

  @override
  String get preferences => 'प्राथमिकताएं';

  @override
  String get support => 'सहायता';

  @override
  String get continueToChat => 'चैट पर जारी रखें';

  @override
  String get youAreHired => 'आप नियुक्त हैं!';

  @override
  String get hiredExclamation => 'नियुक्त!';

  @override
  String youHaveBeenHiredBy(String name) {
    return 'आपको $name ने नियुक्त किया!\nकाम शुरू करने का समय।';
  }

  @override
  String hiringOfConfirmed(String name) {
    return '$name की नियुक्ति की पुष्टि!\nमदद रास्ते में है।';
  }

  @override
  String get yesHire => 'हां, नियुक्त करें';

  @override
  String get confirmHiringQuestion => 'नियुक्ति की पुष्टि करें?';

  @override
  String areYouSureWantToHire(String name) {
    return 'क्या आप वाकई नियुक्त करना चाहते हैं\n$name?';
  }

  @override
  String get notificationsDisabled => 'सूचनाएं अक्षम';

  @override
  String get notificationsDisabledMessage =>
      'सूचनाएं अक्षम हैं। अपडेट प्राप्त करने के लिए सेटिंग्स में सक्षम करें।';

  @override
  String get locationDisabled => 'लोकेशन अक्षम';

  @override
  String get locationDisabledMessage =>
      'लोकेशन एक्सेस अक्षम है। इस सुविधा का उपयोग करने के लिए सेटिंग्स में सक्षम करें।';

  @override
  String get reportUser => 'उपयोगकर्ता रिपोर्ट करें';

  @override
  String get reportUserMessage =>
      'कृपया इस उपयोगकर्ता को रिपोर्ट करने का कारण चुनें।';

  @override
  String get report => 'रिपोर्ट';

  @override
  String get reportWhyTitle => 'आप यह खाता क्यों रिपोर्ट कर रहे हैं?';

  @override
  String get reportWhySubtitle =>
      'आपकी रिपोर्ट गुमनाम है; खतरे की स्थिति में स्थानीय आपातकालीन सेवाओं से संपर्क करें।';

  @override
  String get reportReasonFake => 'नकली या किसी की नकल करना';

  @override
  String get reportReasonScam => 'धोखाधड़ी या फ्रॉड गतिविधि';

  @override
  String get reportReasonMisleading => 'गुमराह करने वाली सेवा प्रदाता जानकारी';

  @override
  String get reportReasonHarassment => 'उत्पीड़न या अपमानजनक व्यवहार';

  @override
  String get reportReasonSpam => 'स्पैम खाता';

  @override
  String get reportReasonIllegal => 'अवैध या असुरक्षित सेवाएं प्रदान करना';

  @override
  String get reportReasonSuspicious => 'संदिग्ध गतिविधि';

  @override
  String get reportReasonOther => 'अन्य';

  @override
  String get reportOtherPlaceholder => 'अपनी रिपोर्ट का कारण यहाँ लिखें।';

  @override
  String get reportThanksTitle => 'आपकी प्रतिक्रिया के लिए धन्यवाद';

  @override
  String get reportThanksMessage =>
      'Vihi को सुरक्षित रखने में मदद करने के लिए धन्यवाद। हमारी टीम इस रिपोर्ट की समीक्षा करेगी और आवश्यकता पड़ने पर उचित कार्रवाई करेगी।';

  @override
  String blockUsername(String username) {
    return 'ब्लॉक करें $username';
  }

  @override
  String get blockUser => 'उपयोगकर्ता ब्लॉक करें';

  @override
  String get blockUserMessage =>
      'क्या आप वाकई इस उपयोगकर्ता को ब्लॉक करना चाहते हैं? आपको उनसे संदेश नहीं मिलेंगे।';

  @override
  String get block => 'ब्लॉक';

  @override
  String get shareProfile => 'प्रोफाइल साझा करें';

  @override
  String get profileTabVideos => 'वीडियो';

  @override
  String get profileTabJobsPosted => 'पोस्ट की गई नौकरियां';

  @override
  String get profileTabJobsDone => 'पूरी की गई नौकरियां';

  @override
  String get profileTabSaved => 'सहेजे गए';

  @override
  String get genderMale => 'पुरुष';

  @override
  String get genderFemale => 'महिला';

  @override
  String get genderOther => 'अन्य';

  @override
  String get genderPreferNotToSay => 'कहना नहीं चाहते';

  @override
  String get dateOfBirth => 'जन्म तिथि';

  @override
  String get country => 'देश';

  @override
  String get change => 'बदलें';

  @override
  String nextUsernameChange(String date) {
    return 'अगला परिवर्तन: $date';
  }

  @override
  String get tapAgainToExit => 'बाहर निकलने के लिए फिर से टैप करें';

  @override
  String get stopExportTitle => 'एक्सपोर्ट रोकें?';

  @override
  String get backToEditorExportMessage =>
      'यदि आप एडिटर पर वापस जाते हैं, तो वर्तमान एक्सपोर्ट रुक जाएगा और आपको फिर से एक्सपोर्ट करना होगा। वापस जाएं?';

  @override
  String get backExportGoBackMessage =>
      'यदि आप वापस जाते हैं, तो एक्सपोर्ट रुक जाएगा और आपको फिर से एक्सपोर्ट करना होगा। जारी रखें?';

  @override
  String get goBack => 'वापस जाएं';

  @override
  String get stay => 'रुकें';

  @override
  String get select => 'चुनें';

  @override
  String get mediaPickerRecents => 'हाल के';

  @override
  String get mediaPickerPhotos => 'फ़ोटो';

  @override
  String get mediaPickerVideos => 'वीडियो';

  @override
  String get mediaPickerAllAlbums => 'सभी एल्बम';

  @override
  String get mediaPickerSelectAlbum => 'एल्बम चुनें';

  @override
  String get updateReadyTitle => 'अपडेट तैयार';

  @override
  String get updateReadyMessage =>
      'नवीनतम बदलाव लागू करने के लिए अभी पुनः प्रारंभ करें।';

  @override
  String get restartNow => 'अभी पुनः प्रारंभ करें';

  @override
  String get remindMeIn5Min => '5 मिनट बाद याद दिलाएं';

  @override
  String get updateAvailableTitle => 'अपडेट उपलब्ध';

  @override
  String get updateAvailableMessage =>
      'प्ले स्टोर पर नया संस्करण उपलब्ध है। नवीनतम सुविधाएं पाने के लिए अभी अपडेट करें।';

  @override
  String get update => 'अपडेट करें';

  @override
  String get shareWith => 'साझा करें';

  @override
  String get whatsapp => 'Whatsapp';

  @override
  String get whatsappStatus => 'Whatsapp Status';

  @override
  String get snapchat => 'Snapchat';

  @override
  String get copyLink => 'लिंक कॉपी करें';

  @override
  String get share => 'शेयर';

  @override
  String get send => 'भेजें';

  @override
  String get linkCopied => 'लिंक क्लिपबोर्ड पर कॉपी हो गया';

  @override
  String get jobRibbonView => 'देखें';

  @override
  String get jobDetailsUrgent => 'जरूरी';

  @override
  String get jobDetailsJobCompleted => 'काम पूरा';

  @override
  String get jobDetailsJobInProgress => 'काम चल रहा है';

  @override
  String get jobDetailsEngineerArriving => 'इंजीनियर आ रहा है';

  @override
  String get jobDetailsJobStartPending => 'काम शुरू होने की प्रतीक्षा';

  @override
  String get jobDetailsCancelJob => 'काम रद्द करें';

  @override
  String get jobDetailsReject => 'अस्वीकार';

  @override
  String get jobDetailsStart => 'शुरू करें';

  @override
  String get jobDetailsHire => 'काम पर रखें';

  @override
  String get jobDetailsMarkAsDone => 'पूर्ण के रूप में चिह्नित करें';

  @override
  String get jobHistoryAll => 'सभी';

  @override
  String get jobHistoryThisMonth => 'इस महीने';

  @override
  String get jobHistoryCompleted => 'पूर्ण';

  @override
  String get jobHistoryEmpty => 'अभी तक कोई नौकरी नहीं।';

  @override
  String get bidHistoryAll => 'सभी';

  @override
  String get bidHistoryHired => 'नियुक्त';

  @override
  String get bidHistoryPending => 'लंबित';

  @override
  String get bidHistoryRejected => 'अस्वीकृत';

  @override
  String get notificationsTitle => 'सूचनाएं';

  @override
  String get notificationsPauseAllTitle => 'सभी रोकें';

  @override
  String get notificationsPauseAllSubtitle =>
      'सभी सूचनाओं को अस्थायी रूप से रोकें';

  @override
  String get notificationsSystemAlerts => 'सिस्टम अलर्ट';

  @override
  String get notificationsNewJobPostings => 'नई नौकरी पोस्टिंग्स';

  @override
  String get notificationsBidStatusUpdates => 'बोली स्थिति अपडेट';

  @override
  String get notificationsMessagesSection => 'संदेश';

  @override
  String get notificationsDirectMessages => 'प्रत्यक्ष संदेश';

  @override
  String get notificationsComments => 'टिप्पणियाँ';

  @override
  String get notificationsMentions => 'मेंशन';

  @override
  String get notificationsPromotionSection => 'प्रमोशन';

  @override
  String get notificationsPersonalizedOffers => 'व्यक्तिगत ऑफ़र';

  @override
  String get notificationsNewsletter => 'न्यूज़लेटर';

  @override
  String get contactSupportIntro =>
      'नीचे हमसे संपर्क करें या समस्या की रिपोर्ट करें। हमारी टीम आपसे जल्द से जल्द संपर्क करेगी।';

  @override
  String get contactSupportSectionCustomerSupport => 'कस्टमर सपोर्ट';

  @override
  String get contactSupportEmailLabel => 'ईमेल पता';

  @override
  String get contactSupportEmailValue => 'hello@neosenth.com';

  @override
  String get contactSupportReportProblemSubtitle =>
      'यहां कोई समस्या या तकनीकी शिकायत दर्ज करें';

  @override
  String get helpSupportSectionContactUs => 'संपर्क करें';

  @override
  String get helpSupportSectionFaq => 'अक्सर पूछे जाने वाले सवाल';

  @override
  String get helpSupportContactSupportButton => 'सपोर्ट से संपर्क करें';

  @override
  String get helpSupportFaqQ1 => 'नौकरी कैसे पोस्ट करें?';

  @override
  String get helpSupportFaqA1 =>
      'फ़ीड टैब पर जाएं और + बटन टैप करें, या जॉब्स सेक्शन खोलकर \"पोस्ट अ जॉब\" टैप करें। विवरण भरें और प्रकाशित करें।';

  @override
  String get helpSupportFaqQ2 => 'कौन से भुगतान तरीके समर्थित हैं?';

  @override
  String get helpSupportFaqA2 =>
      'हम कार्ड पेमेंट, UPI और वॉलेट सपोर्ट करते हैं। आप सेटिंग्स में भुगतान तरीके जोड़ या बदल सकते हैं।';

  @override
  String get helpSupportFaqQ3 => 'मैं अपना अकाउंट कैसे वेरिफाई करूं?';

  @override
  String get helpSupportFaqA3 =>
      'अपनी प्रोफ़ाइल पूरी करें और फ़ोन नंबर जोड़ें। हम आपकी पहचान सत्यापित करने के लिए आपको वेरिफिकेशन कोड या लिंक भेज सकते हैं।';

  @override
  String get helpSupportFaqQ4 =>
      'क्या मैं हायर की गई सेवा रद्द कर सकता/सकती हूँ?';

  @override
  String get helpSupportFaqA4 =>
      'हाँ। जॉब या बिड विवरण खोलें और काम शुरू होने से पहले \"कैंसल\" का उपयोग करें। रिफंड हमारी रद्दीकरण नीति के अनुसार होंगे।';

  @override
  String get reportProblemIssueTitleLabel => 'इश्यू टाइटल';

  @override
  String get reportProblemIssueTitleHint =>
      'उदाहरण: जॉब वीडियो अपलोड नहीं हो रहा है';

  @override
  String get reportProblemDescriptionLabel => 'विवरण';

  @override
  String get reportProblemDescriptionHint => 'अपनी समस्या यहाँ लिखें';

  @override
  String get reportProblemSupportingText => 'सपोर्टिंग टेक्स्ट';

  @override
  String get reportProblemUploadProofLabel => 'प्रूफ अपलोड करें';

  @override
  String get reportProblemUploadButtonTitle => 'इमेज या वीडियो जोड़ें';

  @override
  String get reportProblemUploadButtonSubtitle =>
      'अधिकतम 3 फ़ाइलें (प्रत्येक 100MB तक)';

  @override
  String get reportProblemSubmitButton => 'सबमिट';

  @override
  String get customerReviews => 'कस्टमर रिव्यू';

  @override
  String get termsOfServiceFullText =>
      '1. Acceptance of Terms\nWelcome to ViHi, a video-based gig hiring platform operated by Neosenth India Private Limited (“Company,” “we,” “us,” or “our”).\nBy accessing or using the ViHi platform, website, or mobile application (collectively, the “Service”), you agree to be bound by these Terms of Service (“Terms”).\nIf you do not agree to these Terms, you should not access or use the Service.\nWe may update these Terms from time to time. When we make material changes, we will update the “Last Updated” date and may notify users through the platform or email. Your continued use of the Service after such changes constitutes acceptance of the updated Terms.\nYour use of ViHi is also subject to our Privacy Policy.\n\n2. Description of Service\nViHi is a platform that enables freelancers (“Talent”) and clients (“Hirers”) to connect through video-based profiles and discovery tools.\nThe platform may provide features such as:\n• Video profile creation and hosting\n• Talent discovery and job posting\n• AI-powered recommendations and matching\n• In-platform messaging and communication\n• Payment facilitation through third-party providers\n\nPlatform Role\nViHi acts solely as a technology platform that facilitates connections between Talent and Hirers.\nNeosenth is not a party to any agreement between users, and we do not guarantee the quality, legality, or completion of services offered through the platform.\n\nIndependent Contractors\nTalent using the platform operate as independent contractors. Nothing in these Terms creates an employment, partnership, or agency relationship between Neosenth and any user.\n\n3. User Accounts\n3.1 Registration\nTo access certain features of ViHi, you must create an account.\nYou agree to:\n• Provide accurate and complete information\n• Maintain and update your information as necessary\n• Keep your login credentials secure\n• Notify us immediately of any unauthorized use of your account\n• Be responsible for activities that occur under your account\n\n3.2 Account Types\nViHi supports different account roles:\n• Talent Account – for freelancers seeking opportunities\n• Hirer Account – for individuals or organizations hiring talent\nUsers may operate as both Talent and Hirer within the same account.\n\n3.3 Age Requirement\nYou must be at least 18 years old to create an account or use the Service.\n\n4. User Content and Video Profiles\n4.1 Ownership of Content\nYou retain ownership of the content you upload to ViHi, including videos, images, and profile information.\nBy uploading content, you grant the Company a non-exclusive, worldwide, royalty-free license to host, display, reproduce, distribute, and promote such content for the purposes of operating and improving the platform.\n\n4.2 Content Guidelines\nYou agree that content you upload will not:\n• Contain false or misleading information\n• Include sexually explicit or pornographic material\n• Promote violence, harassment, discrimination, or hate\n• Infringe intellectual property rights of others\n• Violate privacy rights of individuals\n• Contain malware, viruses, or harmful code\n• Include spam or deceptive promotional content\n• Impersonate another person or organization\n\n4.3 Content Removal\nWe reserve the right to remove or restrict any content that violates these Terms or may harm users or the platform.\nRepeated violations may result in suspension or termination of your account.\n\n5. Platform Intellectual Property\nAll intellectual property related to the ViHi platform, including but not limited to:\n• software\n• product design\n• user interface\n• branding and trademarks\n• algorithms and technology\nis owned by Neosenth India Private Limited.\nUsers are granted a limited, non-exclusive, non-transferable license to access and use the platform in accordance with these Terms.\nYou may not copy, distribute, reverse engineer, or exploit any part of the platform without written permission.\n\n6. Payments and Fees\n6.1 Subscription Model\nViHi may operate on a subscription-based pricing model. Pricing and billing terms will be communicated within the platform.\nUnless otherwise stated, subscription fees are non-refundable, except where required by law.\n\n6.2 Payment Processing\nPayments are processed through secure third-party payment providers.\nFor certain services, the platform may facilitate escrow or payment holding until work is completed and approved.\nViHi does not guarantee payment performance or the successful completion of services between users.\n\n6.3 Payment Disputes\nIf a dispute arises regarding payment for services between users, we encourage users to attempt to resolve the issue directly.\nWhere necessary, ViHi may assist with mediation or temporarily hold funds while a dispute is reviewed.\n\n7. User Conduct\nWhen using ViHi, you agree not to:\n• Violate any applicable laws or regulations\n• Impersonate another person or entity\n• Harass, threaten, or abuse other users\n• Send spam or unsolicited communications\n• Upload malicious software or harmful content\n• Attempt to gain unauthorized access to our systems\n• Interfere with platform functionality\n• Scrape, harvest, or collect data from the platform without permission\n• Use bots, automation, or scripts to manipulate the platform\n• Circumvent platform algorithms or security features\n• Create multiple accounts to abuse promotions or services\n\n8. AI Features and Recommendations\nViHi may use automated systems and algorithms to recommend Talent or opportunities based on profile data and platform activity.\nThese recommendations are provided for convenience and do not guarantee outcomes, accuracy, or hiring decisions.\n\n9. Dispute Resolution\n9.1 Disputes Between Users\nViHi is not responsible for disputes between Talent and Hirers.\nUsers are encouraged to resolve disputes directly. In certain cases, our support team may assist in mediation.\n\n9.2 Disputes With the Company\nAny dispute arising out of these Terms shall first be attempted to be resolved through good faith negotiations.\nIf unresolved, the dispute shall be settled through arbitration in accordance with the Arbitration and Conciliation Act, 1996 (India).\nThe seat of arbitration shall be Bangalore, India and proceedings shall be conducted in English.\n\n10. Disclaimers\nThe Service is provided “as is” and “as available.”\nTo the maximum extent permitted by law, the Company disclaims all warranties, express or implied.\nWe do not guarantee:\n• the quality or accuracy of user content\n• the performance or reliability of Talent or Hirers\n• uninterrupted or error-free platform operation\n• results from AI-powered matching or recommendations\n\n11. Limitation of Liability\nTo the maximum extent permitted by law, Neosenth shall not be liable for any indirect, incidental, special, consequential, or punitive damages.\n\n12. Indemnification\nYou agree to indemnify and hold harmless Neosenth India Private Limited, its directors, employees, and affiliates from any claims, damages, liabilities, or expenses arising from:\n• your use of the platform\n• your violation of these Terms\n• infringement of any third-party rights\n• disputes between you and other users\n\n13. Account Suspension and Termination\nWe may suspend or terminate your account if:\n• you violate these Terms\n• your activity poses risk to other users or the platform\n• required by law or regulatory authorities\nUpon termination:\n• your access to the platform will cease\n• your content may be removed\n• outstanding disputes or payments may be held until resolved\nUsers may also delete their account through account settings.\n\n14. Force Majeure\nWe are not responsible for delays or failures in service caused by events beyond our reasonable control, including natural disasters, internet outages, or government actions.\n\n15. Governing Law\nThese Terms shall be governed by and interpreted in accordance with the laws of India.\n\n16. Survival\nThe following provisions shall survive termination of this Agreement:\n• Intellectual Property\n• Limitation of Liability\n• Indemnification\n• Dispute Resolution\n• Governing Law\n\n17. Contact Us\nIf you have questions about these Terms, please contact us at:\nGeneral Support\nhello@neosenth.com';
}
