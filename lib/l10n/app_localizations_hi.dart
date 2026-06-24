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
  String get discover => 'Discover';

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
  String get phoneScreenSubtitle => 'हम आपको एक सत्यापन भेजेंगे code';

  @override
  String get otpTitle => 'OTP दर्ज करें';

  @override
  String get otpSubtitle =>
      'आपको अपने फ़ोन पर 6 अंकों का code प्राप्त हुआ होगा';

  @override
  String get resendCode => 'पुनः भेजें Code';

  @override
  String resendCodeIn(int seconds) {
    return 'code को ${seconds}s में पुनः भेजें';
  }

  @override
  String get didNotReceiveCode => 'code प्राप्त नहीं हुआ?';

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
      'ViHi आपके birthday का उपयोग यह पुष्टि करने के लिए करता है कि आप 18+ की आवश्यकता को पूरा करते हैं और आपके अनुभव को निजीकृत करते हैं।';

  @override
  String get minimumAgeRequirement =>
      'ViHi का उपयोग करने के लिए आपकी आयु कम से कम 18 वर्ष होनी चाहिए।';

  @override
  String get selectDate => 'तारीख चुनें';

  @override
  String get onboardingProfileTitle => 'अपना profile सेट करें';

  @override
  String get onboardingProfileSubtitle =>
      'अपना profile पूरा करने के लिए एक फ़ोटो और उपयोगकर्ता नाम जोड़ें';

  @override
  String get username => 'यूज़रनेम';

  @override
  String get usernameAvailable => 'उपयोक्तानाम available है';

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
  String get profileTitle => 'Profile';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get gigRadius => 'गिग त्रिज्या';

  @override
  String get showOnlyNearbyGigs => 'केवल आस-पास दिखाएं गिग';

  @override
  String get gigRadiusPreferenceSubtitle =>
      'तेज़ यात्रा के लिए आपकी गिग खोज को नज़दीकी स्थानीय क्षेत्र तक सीमित करता है।';

  @override
  String gigRadiusValue(int value) {
    return '$value किमी';
  }

  @override
  String get turnOnCaptions => 'कैप्शन चालू करें';

  @override
  String get showCaptionsWhileWatchingVideos =>
      'वीडियो देखते समय कैप्शन दिखाएं';

  @override
  String get captionSize => 'कैप्शन आकार';

  @override
  String get captionSizeSmall => 'छोटा';

  @override
  String get captionSizeDefault => 'डिफ़ॉल्ट';

  @override
  String get captionSizeMedium => 'मध्यम';

  @override
  String get captionSizeLarge => 'बड़ा';

  @override
  String get captionSizeExtraLarge => 'बहुत बड़ा';

  @override
  String get captionPreview => 'कैप्शन preview';

  @override
  String get captionsPreparingTitle => 'कैप्शन तैयार हो रहे हैं';

  @override
  String get captionsPreparingMessage =>
      'कैप्शन तैयार होते ही विकल्प यहां दिखाई देंगे।';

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
  String get feedGigs => 'गिग';

  @override
  String get quote => 'क्वोट';

  @override
  String get errorGeneric => 'कुछ ग़लत हो गया. कृपया again आज़माएँ।';

  @override
  String get errorNetwork => 'कनेक्शन त्रुटि। कृपया अपना इंटरनेट जांचें।';

  @override
  String get offlineBannerMessage =>
      'आप ऑफलाइन हैं। कुछ सुविधाएं सीमित हो सकती हैं।';

  @override
  String get errorInvalidOtp => 'अमान्य OTP. कृपया again आज़माएँ।';

  @override
  String get pageNotFound => 'पृष्ठ नहीं मिला';

  @override
  String get phoneNumber => 'फ़ोन नंबर';

  @override
  String get or => 'या';

  @override
  String get signWithGoogle => 'Google से साइन इन करें';

  @override
  String get wrongCodeTryAgain => 'ग़लत Code, कृपया again आज़माएँ';

  @override
  String get failedToGetIdToken => 'Faiको ID टोकन प्राप्त हुआ';

  @override
  String get phoneNumberNotSet => 'फ़ोन नंबर सेट नहीं है';

  @override
  String get blockedAccounts => 'ब्लॉक किए गए खाते';

  @override
  String get unblock => 'अनब्लॉक करें';

  @override
  String get editProfile => 'संपादित करें Profile';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get gender => 'लिंग';

  @override
  String get bioAbout => 'बायो / के बारे में';

  @override
  String get phoneNo => 'फ़ोन नं.';

  @override
  String get gigHistory => 'गिग इतिहास';

  @override
  String get quoteHistory => 'क्वोट इतिहास';

  @override
  String get profilePosts => 'पोस्ट';

  @override
  String get profileFollowers => 'फॉलोअर';

  @override
  String get profileRatings => 'रेटिंग';

  @override
  String get profileGigs => 'गिग';

  @override
  String get postUploadedSuccess => 'पोस्ट सफलतापूर्वक अपलोड हो गया!';

  @override
  String get videoFeedComingSoon => 'वीडियो Feed जल्द ही आ रहा है';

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
  String get failedToRenderVideo =>
      'Faiने वीडियो प्रस्तुत करने का नेतृत्व किया';

  @override
  String get processingVideo => 'वीडियो प्रोसेस हो रहा है...';

  @override
  String get exporting => 'एक्सपोर्ट हो रहा है...';

  @override
  String get failedToDownloadMusic =>
      'Faiने संगीत डाउनलोड करने का नेतृत्व किया। Again आज़माएँ।';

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
      'ViHi आपके कैमरे का उपयोग करता है ताकि आप जब चाहें तब profile फ़ोटो ले सकें। इससे दूसरों को आपको पहचानने में मदद मिलती है.';

  @override
  String get photoLibraryAccessMessage =>
      'ViHi आपकी फोटो लाइब्रेरी का उपयोग करता है ताकि आप चुनते समय profile फोटो चुन सकें। इससे दूसरों को आपको पहचानने में मदद मिलती है.';

  @override
  String get openSettings => 'सेटिंग्स खोलें';

  @override
  String get cameraDisabled => 'कैमरा अक्षम';

  @override
  String get photosDisabled => 'फोटो अक्षम';

  @override
  String get cameraDisabledMessage =>
      'कैमरा पहुंच अक्षम है. सेटिंग्स खोलें, ViHi के लिए कैमरा की अनुमति दें, फिर फ़ोटो लेने के लिए यहां वापस आएं।';

  @override
  String get photosDisabledMessage =>
      'फ़ोटो लाइब्रेरी पहुंच अक्षम है. सेटिंग्स खोलें, ViHi के लिए फ़ोटो की अनुमति दें, फिर फ़ोटो चुनने के लिए यहां वापस आएं।';

  @override
  String get deny => 'अस्वीकार करें';

  @override
  String get ok => 'ठीक है';

  @override
  String get inbox => 'इनबॉक्स';

  @override
  String get searchInbox => 'इनबॉक्स खोजें...';

  @override
  String get inboxFilterAll => 'सभी';

  @override
  String get inboxFilterUnread => 'अपठित';

  @override
  String get inboxFilterGigs => 'गिग';

  @override
  String get inboxWorkflowQuoteAccepted => 'क्वोट स्वीकृत';

  @override
  String get inboxWorkflowHired => 'हायर किया गया';

  @override
  String get inboxWorkflowStartRequested => 'शुरू करने का अनुरोध किया गया';

  @override
  String get inboxWorkflowInProgress => 'प्रगति में';

  @override
  String get inboxWorkflowCompletionRequested => 'पूरा करने का अनुरोध किया गया';

  @override
  String get inboxWorkflowReviewPending => 'रिव्यू लंबित';

  @override
  String get inboxWorkflowCancellationPending => 'रद्दीकरण बाकी है';

  @override
  String get inboxWorkflowGigUpdate => 'गिग अद्यतन';

  @override
  String inboxWorkflowActiveGigs(int count) {
    return '$count सक्रिय गिग';
  }

  @override
  String get typeAMessage => 'message टाइप करें...';

  @override
  String get messages => 'Messages';

  @override
  String get noChatsYet => 'अभी तक कोई chats नहीं';

  @override
  String get noChatsDescription =>
      'जब आप किसी से जुड़ेंगे, तो बातचीत यहां दिखेगी।';

  @override
  String get accept => 'स्वीकार करो';

  @override
  String get reject => 'अस्वीकार करें';

  @override
  String get decline => 'अस्वीकार करें';

  @override
  String get connectionRequest => 'कनेक्शन अनुरोध';

  @override
  String get viewProfile => 'देखेंProfile';

  @override
  String get hired => 'नियुक्त';

  @override
  String get confirmHiring => 'नियुक्ति की पुष्टि करें';

  @override
  String get confirmHiringTitle => 'आप नियुक्त करने जा रहे हैं';

  @override
  String get addPost => 'पोस्ट जोड़ें';

  @override
  String get newPost => 'नया पोस्ट';

  @override
  String get createGigPost => 'गिग पोस्ट बनाएं';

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
  String get ratingsAndReviews => 'रेटिंग और रिव्यू';

  @override
  String get notificationSettings => 'सूचना सेटिंग्स';

  @override
  String get notification => 'सूचना';

  @override
  String get privacy => 'गोपनीयता';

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
  String get account => 'खाता';

  @override
  String get preferences => 'प्राथमिकताएं';

  @override
  String get support => 'सहायता';

  @override
  String get developerSettingsSectionTitle => 'डेवलपर';

  @override
  String get restartOnboardingFlow => 'ऑनबोर्डिंग फ्लो फिर शुरू करें';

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
      'सूचनाएं अक्षम हैं. सेटिंग्स खोलें, ViHi के लिए नोटिफिकेशन की अनुमति दें, फिर अपडेट प्राप्त करने के लिए यहां वापस आएं।';

  @override
  String get notificationsDisabledInlineMessage =>
      'Turn them on for messages, क्वोट, and activity updates.';

  @override
  String get locationDisabled => 'लोकेशन अक्षम';

  @override
  String get locationDisabledMessage =>
      'स्थान पहुंच अक्षम है. सेटिंग्स खोलें, ViHi के लिए स्थान की अनुमति दें, फिर इस सुविधा का उपयोग करने के लिए यहां वापस आएं।';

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
      'आपकी रिपोर्ट गुमनाम है और ViHi को सुरक्षित रखने में मदद करती है।';

  @override
  String get reportWhyPostTitle => 'आप यह पोस्ट क्यों रिपोर्ट कर रहे हैं?';

  @override
  String get reportWhyPostSubtitle =>
      'आपकी रिपोर्ट गुमनाम है और ViHi को सुरक्षित रखने में मदद करती है।';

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
      'हमें बताने के लिए धन्यवाद. हमारी टीम शीघ्र ही इसे रिव्यू कर देगी। आपकी रिपोर्ट गोपनीय है.';

  @override
  String get reportThanksButton => 'होम';

  @override
  String get reportAndBlock => 'रिपोर्ट और ब्लॉक करें';

  @override
  String blockUsername(String username) {
    return 'ब्लॉक करें $username';
  }

  @override
  String get blockUser => 'उपयोगकर्ता ब्लॉक करें';

  @override
  String get blockUserMessage =>
      'क्या आप वाकई इस उपयोगकर्ता को ब्लॉक करना चाहते हैं? अब आपको उनसे messages प्राप्त नहीं होगा।';

  @override
  String get chatSafetyActionError => 'यह कार्रवाई अभी पूरी नहीं की जा सकती।';

  @override
  String get chatSafetyStatusError =>
      'हम इस बातचीत की ब्लॉक स्थिति सत्यापित नहीं कर सके।';

  @override
  String get chatDeleteChat => 'चैट हटाएं';

  @override
  String get chatDeleteChatTitle => 'यह चैट हटाएं?';

  @override
  String get chatDeleteChatMessage => 'यह बातचीत आपके इनबॉक्स से हटा दी जाएगी।';

  @override
  String get chatDeleteChatSuccess => 'चैट हटा दिया गया';

  @override
  String chatUnblockTitle(String username) {
    return '$username को अनब्लॉक करें?';
  }

  @override
  String get chatUnblockMessage =>
      'वे आपको message again करने में सक्षम होंगे।';

  @override
  String get chatBlockedByPeerTitle => 'आप इस खाते को message नहीं कर सकते';

  @override
  String get chatBlockedByPeerMessage =>
      'इस खाते ने इस बातचीत को प्रतिबंधित किया है।';

  @override
  String get chatBlockedByYouMessage =>
      'आपने यह खाता ब्लॉक कर दिया है. messages again भेजने के लिए उन्हें अनब्लॉक करें।';

  @override
  String get chatBlockedSendMessageError =>
      'अब आप इस वार्तालाप में messages नहीं भेज सकते.';

  @override
  String chatBlockSuccess(String username) {
    return '$username ब्लॉक किया गया';
  }

  @override
  String chatUnblockSuccess(String username) {
    return '$username अनब्लॉक किया गया';
  }

  @override
  String get block => 'ब्लॉक';

  @override
  String get shareProfile => 'साझा करें profile';

  @override
  String get profileTabVideos => 'वीडियो';

  @override
  String get profileTabGigsPosted => 'गिग Posted';

  @override
  String get profileTabGigsDone => 'गिग हो गया';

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
  String get tapAgainToExit => 'बाहर निकलने के लिए again टैप करें';

  @override
  String get stopExportTitle => 'एक्सपोर्ट रोकें?';

  @override
  String get backToEditorExportMessage =>
      'यदि आप संपादक के पास वापस जाते हैं, तो वर्तमान निर्यात रोक दिया जाएगा और आपको again निर्यात करने की आवश्यकता होगी। वापस जाओ?';

  @override
  String get backExportGoBackMessage =>
      'यदि आप वापस जाते हैं, तो निर्यात रोक दिया जाएगा और आपको again निर्यात करना होगा। जारी रखना?';

  @override
  String get goBack => 'वापस जाओ';

  @override
  String get stay => 'रहो';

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
  String get updateAvailableTitle => 'avaiलेबल को अपडेट करें';

  @override
  String get updateAvailableMessage =>
      'Play Store पर एक नया संस्करण उपलब्ध है। नवीनतम सुविधाएँ प्राप्त करने के लिए अभी अपडेट करें।';

  @override
  String get update => 'अपडेट करें';

  @override
  String get appUpdate => 'ऐप अपडेट';

  @override
  String get appStore => 'App Store';

  @override
  String get playStore => 'Play Store';

  @override
  String get shorebird => 'शोरबर्ड';

  @override
  String get appUpdateInstalledVersion => 'वर्तमान संस्करण';

  @override
  String get appUpdateCheckAgain => 'Again की जाँच करें';

  @override
  String appUpdateCheckAgainCountdown(int seconds) {
    return '${seconds}s में again की जाँच करें';
  }

  @override
  String get appUpdateStatusNotChecked => 'अभी तक जांचा नहीं गया';

  @override
  String get appUpdateStatusUnsupported => 'Unavaiयोग्य';

  @override
  String get appUpdateStatusChecking => 'अपडेट की जांच की जा रही है...';

  @override
  String get appUpdateStatusUpToDate => 'नवीनतम संस्करण';

  @override
  String get appUpdateStatusAvailable => 'avaiलेबल को अपडेट करें';

  @override
  String get appUpdateStatusInProgress => 'अपडेट जारी है';

  @override
  String get appUpdateStatusDownloaded => 'पूरा करने के लिए तैयार';

  @override
  String get appUpdateStatusOpenStore => 'Play Store में खोलें';

  @override
  String get appUpdateStatusError => 'अभी जांच नहीं हो सकी';

  @override
  String get appUpdateDownloadUpdate => 'अभी अपडेट करें';

  @override
  String get appUpdateRestartToInstall => 'पूरा करने के लिए पुनः प्रारंभ करें';

  @override
  String get appUpdateOpenPlayStore => 'Play Store खोलें';

  @override
  String get appUpdateDownloadPatch => 'अभी अपडेट करें';

  @override
  String get appUpdateInstallNow => 'अभी इंस्टॉल करें';

  @override
  String get appUpdateRequiredFromPlayStore => 'Play Store से आवश्यक';

  @override
  String get appUpdatePatchForCurrentVersion => 'मौजूदा संस्करण के लिए पैच';

  @override
  String get appUpdateShorebirdOutdated => 'पैच avaiलेबल';

  @override
  String get appUpdateShorebirdRestartRequired => 'पुनः प्रारंभ आवश्यक';

  @override
  String get appUpdateShorebirdUnavailable => 'इस निर्माण में Unavailable';

  @override
  String get appUpdateShorebirdBlockedByPlayStore =>
      'Play Store अद्यतन प्राथमिकता लेता है';

  @override
  String get appUpdateIosTitle => 'अपडेट App Store के माध्यम से आते हैं';

  @override
  String get appUpdateIosPlaceholder =>
      'iPhone पर App Store से नए संस्करण स्थापित करें। यदि पहले से डाउनलोड किए गए अपडेट को पुनरारंभ करने की आवश्यकता है, तो आप इसे यहां समाप्त कर सकते हैं।';

  @override
  String get appUpdateCheckingMessage =>
      'हम जाँच कर रहे हैं कि नया संस्करण आपके ऐप के लिए available है या नहीं।';

  @override
  String get appUpdateUpToDateMessage =>
      'आपके पास पहले से ही ऐप का नवीनतम available संस्करण है।';

  @override
  String get appUpdateAvailableMessageSimple =>
      'ऐप का नया संस्करण तैयार है। सब कुछ नवीनतम रखने के लिए अभी अपडेट करें।';

  @override
  String get appUpdateStoreRequiredCardMessage =>
      'Play Store में एक नया आवश्यक संस्करण available है। इसे अभी इंस्टॉल करें ताकि स्टोर रिलीज़ हमेशा पैच से आगे रहें।';

  @override
  String get appUpdateStoreInProgressCardMessage =>
      'आवश्यक Play Store अद्यतन पहले से ही प्रगति पर है। ऐप को ख़त्म होने तक खुला रखें।';

  @override
  String get appUpdateStoreInstallReadyCardMessage =>
      'आवश्यक Play Store अद्यतन इंस्टालेशन समाप्त करने के लिए तैयार है।';

  @override
  String get appUpdateInProgressMessage =>
      'आपका अपडेट तैयार किया जा रहा है। पूरा होने तक ऐप खुला रखें।';

  @override
  String get appUpdateReadyMessage =>
      'अपडेट डाउनलोड हो चुका है। इंस्टॉलेशन पूरा करने के लिए ऐप को पुनः प्रारंभ करें।';

  @override
  String get appUpdatePatchAvailableMessage =>
      'इस डिवाइस पर पहले से इंस्टॉल किए गए संस्करण के लिए एक पैच available है।';

  @override
  String get appUpdatePatchReadyAutoRestartMessage =>
      'पैच तैयार है। अभी रीस्टार्ट करें और ऐप अपने आप फिर से खुल जाएगा।';

  @override
  String get appUpdateCloseAppToApply => 'लागू करने के लिए ऐप बंद करें';

  @override
  String get appUpdateReopenManuallyMessage =>
      'अपडेट डाउनलोड हो गया है। इसे लागू करने के लिए ऐप बंद करके फिर से खोलें।';

  @override
  String get appUpdateOpenStoreMessage =>
      'Play Store से नवीनतम संस्करण प्राप्त करें।';

  @override
  String get appUpdateStoreRequiredTitle => 'Play Store से आवश्यक';

  @override
  String get appUpdateStoreRequiredMessage =>
      'इस ऐप को सही अपडेट मिलते रहने से पहले नया स्टोर संस्करण आवश्यक है। जारी रखने के लिए Google Play से अपडेट करें।';

  @override
  String get appUpdateStoreInstallRequiredTitle =>
      'आवश्यक Play Store अद्यतन समाप्त करें';

  @override
  String get appUpdateStoreInstallRequiredMessage =>
      'आवश्यक Play Store अद्यतन इंस्टॉल करने के लिए तैयार है। इसे अभी इंस्टॉल करना समाप्त करें ताकि यह डिवाइस नवीनतम समर्थित संस्करण पर बना रहे।';

  @override
  String get appUpdateUnsupportedBuildTitle =>
      'इस बिल्ड में अपडेट available नहीं हैं';

  @override
  String get appUpdateUnsupportedBuildMessage =>
      'यहां अपडेट प्राप्त करने के लिए इस डिवाइस पर ऐप का Play Store संस्करण इंस्टॉल करें।';

  @override
  String get appUpdateErrorMessage =>
      'हम अभी अद्यतन जांच पूरी नहीं कर सके. कृपया एक क्षण में again आज़माएँ।';

  @override
  String appUpdateCurrentPatch(int number) {
    return 'वर्तमान पैच: $number';
  }

  @override
  String appUpdateNextPatch(int number) {
    return 'डाउनलोड किया गया पैच: $number';
  }

  @override
  String appUpdateAvailableVersionCode(int code) {
    return 'Avaiयोग्य संस्करण code: $code';
  }

  @override
  String appUpdateStalenessDays(int days) {
    return '$days दिन के लिए Avaiयोग्य';
  }

  @override
  String get shareWith => 'साझा करें';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get whatsappStatus => 'WhatsApp स्टेटस';

  @override
  String get snapchat => 'स्नैपchat';

  @override
  String get copyLink => 'लिंक कॉपी करें';

  @override
  String get share => 'शेयर';

  @override
  String get send => 'भेजें';

  @override
  String get writeAMessageHint => 'message लिखें…';

  @override
  String get linkCopied => 'लिंक क्लिपबोर्ड पर कॉपी हो गया';

  @override
  String get gigRibbonView => 'देखें';

  @override
  String get gigDetailsUrgent => 'जरूरी';

  @override
  String get gigDetailsGigCompleted => 'गिग पूर्ण हुआ';

  @override
  String get gigDetailsCancelGig => 'रद्द करें गिग';

  @override
  String get gigDetailsReject => 'अस्वीकार';

  @override
  String get gigDetailsHire => 'काम पर रखें';

  @override
  String get gigHistoryAll => 'सभी';

  @override
  String get gigHistoryThisMonth => 'इस महीने';

  @override
  String get gigHistoryCompleted => 'पूर्ण';

  @override
  String get gigHistoryEmpty => 'अभी तक कोई गिग नहीं.';

  @override
  String get quoteHistoryAll => 'सभी';

  @override
  String get quoteHistoryHired => 'नियुक्त';

  @override
  String get quoteHistoryPending => 'लंबित';

  @override
  String get quoteHistoryRejected => 'अस्वीकृत';

  @override
  String get notificationsTitle => 'सूचनाएं';

  @override
  String get notificationsPauseAllTitle => 'सभी रोकें';

  @override
  String get notificationsPauseAllSubtitle =>
      'सभी सूचनाओं को अस्थायी रूप से रोकें';

  @override
  String get notificationsPushOnlyInfo =>
      'ये सेटिंग्स केवल पुश सूचनाओं को प्रभावित करती हैं। इन-ऐप अलर्ट और चैट बैनर अभी भी दिखाई देंगे।';

  @override
  String get notificationsSystemAlerts => 'सिस्टम अलर्ट';

  @override
  String get notificationsSocialSection => 'सोशल';

  @override
  String get notificationsNewGigPostings => 'नए गिग';

  @override
  String get notificationsQuoteStatusUpdates => 'क्वोट स्थिति अद्यतन';

  @override
  String get notificationsLikes => 'लाइक्स';

  @override
  String get notificationsFollows => 'फ़ॉलोज़';

  @override
  String get notificationsMessagesSection => 'Messages';

  @override
  String get notificationsDirectMessages => 'प्रत्यक्ष Messages';

  @override
  String get notificationsComments => 'टिप्पणियाँ';

  @override
  String get notificationsMentions => 'मेंशन';

  @override
  String get notificationsReplies => 'जवाब';

  @override
  String get notificationsVideoSection => 'वीडियो';

  @override
  String get notificationsVideoUpdates => 'वीडियो अपडेट्स';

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
  String get contactSupportEmailLabel => 'Email पता';

  @override
  String get contactSupportEmailValue => 'hello@neosenth.com';

  @override
  String get contactSupportReportProblemSubtitle =>
      'कोई समस्या या तकनीकी शिकायत GL_0__nt यहां सबमिट करें';

  @override
  String get helpSupportSectionContactUs => 'संपर्क करें';

  @override
  String get helpSupportSectionFaq => 'अक्सर पूछे जाने वाले सवाल';

  @override
  String get helpSupportContactSupportButton => 'सपोर्ट से संपर्क करें';

  @override
  String get helpSupportFaqQ1 => 'पोस्ट को गिग कैसे करें?';

  @override
  String get helpSupportFaqA1 =>
      'Feed टैब पर जाएं और + बटन पर टैप करें, या गिग अनुभाग खोलें और \"पोस्ट a गिग\" पर टैप करें। Details भरें और प्रकाशित करें।';

  @override
  String get helpSupportFaqQ2 => 'कौन से भुगतान तरीके समर्थित हैं?';

  @override
  String get helpSupportFaqA2 =>
      'हम कार्ड, UPI और वॉलेट के ज़रिए भुगतान स्वीकार करते हैं। सेटिंग्स में जाकर भुगतान के तरीके जोड़े या बदल सकते हैं।';

  @override
  String get helpSupportFaqQ3 => 'मैं अपना अकाउंट कैसे वेरिफाई करूं?';

  @override
  String get helpSupportFaqA3 =>
      'अपना profile पूरा करें और एक फ़ोन नंबर जोड़ें। हम आपकी पहचान सत्यापित करने के लिए सत्यापन code या लिंक भेज सकते हैं।';

  @override
  String get helpSupportFaqQ4 =>
      'क्या मैं नियुक्त की गई सेवा रद्द कर सकता/सकती हूँ?';

  @override
  String get helpSupportFaqA4 =>
      'हाँ. गिग या क्वोट details खोलें और काम शुरू होने से पहले \"रद्द करें\" का उपयोग करें। रिफंड हमारी रद्दीकरण नीति का पालन करते हैं।';

  @override
  String get reportProblemIssueTitleLabel => 'इश्यू टाइटल';

  @override
  String get reportProblemIssueTitleHint =>
      'जैसे. गिग वीडियो अपलोड करने में असमर्थ';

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
  String get reportProblemUploadMoreButtonTitle => 'और इमेज या वीडियो जोड़ें';

  @override
  String reportProblemAttachmentsSelected(int current, int max) {
    return '$current/$max चुने गए';
  }

  @override
  String get reportProblemVideoAttachment => 'वीडियो अटैचमेंट';

  @override
  String get reportProblemImageAttachment => 'इमेज अटैचमेंट';

  @override
  String get reportProblemUploadButtonSubtitle =>
      'अधिकतम 3 फ़ाइलें (प्रत्येक 100MB तक)';

  @override
  String get reportProblemSubmitButton => 'सबमिट';

  @override
  String get customerReviews => 'ग्राहक रिव्यू';

  @override
  String get gigDetailsAccept => 'स्वीकार करें';

  @override
  String get gigQuoteUnavailable => 'क्वोट (Unavaiलेबल)';

  @override
  String get gigViewQuote => 'VIEW क्वोट';

  @override
  String get gigQuoteAction => 'क्वोट';

  @override
  String get selectedDate => 'चुनी गई तारीख';

  @override
  String get myQuotesTitle => 'मेरा क्वोट';

  @override
  String get quotesFilterAll => 'सभी';

  @override
  String get quotesFilterHired => 'नियुक्त';

  @override
  String get quotesFilterPending => 'लंबित';

  @override
  String get quotesFilterRejected => 'अस्वीकृत';

  @override
  String get quotesNoQuotes => 'अभी तक कोई क्वोट नहीं.';

  @override
  String get quotesCancelConfirmTitle => 'यह क्वोट रद्द करें?';

  @override
  String get quotesCancelConfirmMessage =>
      'क्या आप वाकई इस क्वोट को रद्द करना चाहते हैं? इस एक्शन को वापस नहीं किया जा सकता।';

  @override
  String get quotesKeepQuote => 'क्वोट रखें';

  @override
  String get quotesConfirmCancel => 'निरस्त करने की पुष्टि करें';

  @override
  String get quotesCancelSuccess => 'क्वोट सफलतापूर्वक रद्द किया गया';

  @override
  String get quotesCancelError => 'Faiने क्वोट को रद्द कर दिया';

  @override
  String get quotesViewDetails => 'Details देखें';

  @override
  String get quotesCancelling => 'रद्द किया जा रहा है...';

  @override
  String get quotesCancelQuote => 'रद्द करें क्वोट';

  @override
  String get quotesStatusPending => 'लंबित';

  @override
  String get quotesStatusAccepted => 'स्वीकृत';

  @override
  String get quotesStatusRejected => 'अस्वीकृत';

  @override
  String get quotesStatusWithdrawn => 'वापस ले ली गई';

  @override
  String get quotesStatusHired => 'नियुक्त';

  @override
  String get quotesStatusUnknown => 'अज्ञात';

  @override
  String get quoteDetailsYourAmount => 'आपकी क्वोट राशि';

  @override
  String get quoteDetailsGigDescription => 'गिग विवरण';

  @override
  String quoteDetailsSubmittedAt(String time) {
    return 'जमा किया गया $time';
  }

  @override
  String get quoteDetailsRejectedMessage =>
      'यह क्वोट अस्वीकृत था. अन्य गिग का अन्वेषण करें और आवेदन करते रहें।';

  @override
  String get quoteDetailsChatWithClient => 'क्लाइंट के साथ चैट';

  @override
  String get gigDetailTitle => 'गिग';

  @override
  String get quotesSectionTitle => 'क्वोट';

  @override
  String get couldNotLoadQuotes => 'क्वोट लोड नहीं हो सका';

  @override
  String get quoteAcceptedMessage =>
      'क्वोट शॉर्टलिस्ट हुआ। चैट में विवरण पक्का करें।';

  @override
  String get quoteRejectedMessage => 'क्वोट अस्वीकृत हुआ';

  @override
  String get failedToAcceptQuote =>
      'Faiने क्वोट को स्वीकार करने का नेतृत्व किया';

  @override
  String get failedToRejectQuote => 'क्वोट अपडेट नहीं हो पाया';

  @override
  String get hiredSuccessMessage =>
      'किराये पर लिया! आप बातचीत में चैट कर सकते हैं।';

  @override
  String get failedToHire => 'Faiने नौकरी पर रखा';

  @override
  String get quoterLabel => 'प्रो';

  @override
  String get chatAction => 'चैट';

  @override
  String get gigNotFound => 'गिग नहीं मिला';

  @override
  String gigQuoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count क्वोट',
      one: '1 क्वोट',
    );
    return '$_temp0';
  }

  @override
  String get gigPostedByYou =>
      'आपने इसे post__gig कर दिया है। क्वोट को गिग detail से देखें।';

  @override
  String get gigQuotedingClosed => 'क्वोटिंग इस गिग के लिए बंद है।';

  @override
  String get quoteAlreadyPlacedNotice =>
      'आपने इस गिग पर पहले ही क्वोट डाल दिया है।';

  @override
  String quotesLeftToday(int count) {
    return 'क्वोट आज बचा: $count';
  }

  @override
  String get noQuotesLeftToday =>
      'आज आपके पास कोई क्वोट नहीं बचा है। कल again आज़माएँ।';

  @override
  String get quoteAmountLabel => 'राशि (INR)';

  @override
  String get quotePitchLabel => 'पिच (वैकल्पिक)';

  @override
  String get submitQuoteAction => 'सबमिट करें क्वोट';

  @override
  String get enterValidAmount => 'एक मान्य राशि दर्ज करें';

  @override
  String get pitchTooLong => 'पिच बहुत लंबी है';

  @override
  String get quoteQueuedOffline => 'ऑनलाइन होने पर क्वोट डाला जाएगा';

  @override
  String get quotePlacedSuccess => 'क्वोट सफलतापूर्वक रखा गया';

  @override
  String get quoteSourceUnavailable =>
      'स्रोत वीडियो अप्राप्यजीएल_0__योग्य है। यह गिग अब क्वोट को स्वीकार नहीं कर सकता.';

  @override
  String get quotePlaceError => 'Faiने क्वोट को स्थान दिया';

  @override
  String get quotesQuotaUnavailable => 'कोटा unavaiयोग्य';

  @override
  String get quotesTimeJustNow => 'अभी-अभी';

  @override
  String quotesTimeMinsAgo(int minutes) {
    return '$minutes मिनट पहले';
  }

  @override
  String quotesTimeHrsAgo(int hours) {
    return '$hours घंटे पहले';
  }

  @override
  String quotesTimeDaysAgo(int days) {
    return '$days दिन पहले';
  }

  @override
  String quotesLeft(int left, int total) {
    return '$left/$total शेष';
  }

  @override
  String get gigLabel => 'गिग';

  @override
  String quoteCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count क्वोट',
      one: '1 क्वोट',
    );
    return '$_temp0';
  }

  @override
  String get remoteLabel => 'रिमोट';

  @override
  String distanceAwayLabel(int km) {
    return '$km किमी दूर';
  }

  @override
  String get moreLabel => 'ज़्यादा';

  @override
  String get lessLabel => 'कम';

  @override
  String get editPostLabel => 'संपादित करें पोस्ट';

  @override
  String get deletePostLabel => 'हटाएं';

  @override
  String get deleteVideoTitle => 'वीडियो हटाएं';

  @override
  String get deleteVideoConfirmation =>
      'क्या आप वाकई इस वीडियो को हटाना चाहते हैं? यह क्रिया वापस नहीं ली जा सकती।';

  @override
  String get notInterestedInPost => 'इसमें कोई रुचि नहीं है पोस्ट';

  @override
  String get reportLabel => 'रिपोर्ट करें';

  @override
  String get interestedInPost => 'इसमें रुचि है पोस्ट';

  @override
  String get notInterestedInVideo => 'मेरी इस वीडियो में दिलचस्पी नहीं है';

  @override
  String notInterestedInCreator(String username) {
    return 'मेरी @$username में दिलचस्पी नहीं है';
  }

  @override
  String get alreadySeenVideo => 'मैंने यह वीडियो पहले ही देख लिया है';

  @override
  String get otherLabel => 'अन्य';

  @override
  String get notInterestedTitle => 'रुचि نہیں ہے';

  @override
  String get reportReasonHateSpeech => 'अभद्र भाषा';

  @override
  String get reportReasonViolence => 'हिंसा';

  @override
  String get reportReasonNudity => 'नग्नता';

  @override
  String get reportReasonMisinformation => 'गलत सूचना';

  @override
  String get reportReasonCopyright => 'कॉपीराइट';

  @override
  String get reportReasonSelfHarm => 'आत्म-क्षति';

  @override
  String get reportVideoReasonFake => 'फर्जी या भ्रामक';

  @override
  String get reportVideoReasonScam => 'घोटाला या धोखाधड़ी';

  @override
  String get reportVideoReasonInappropriate => 'अनुचित या आपत्तिजनक सामग्री';

  @override
  String get reportVideoReasonDangerous => 'खतरनाक या अवैध गतिविधि';

  @override
  String get reportVideoReasonHarassment => 'उत्पीड़न या अपमानजनक भाषा';

  @override
  String get reportVideoReasonNudity => 'नग्नता या यौन गतिविधि';

  @override
  String get reportVideoReasonPrivacy => 'गोपनीयता का उल्लंघन';

  @override
  String get originalSoundLabel => 'ओरिजिनल साउंड';

  @override
  String get creatorLabel => 'निर्माता';

  @override
  String get userLabel => 'उपयोगकर्ता';

  @override
  String get searchHint => 'खोजें';

  @override
  String get copyLinkLabel => 'लिंक कॉपी करें';

  @override
  String get whatsappLabel => 'व्हाट्सएप';

  @override
  String get smsLabel => 'SMS';

  @override
  String get facebookLabel => 'फेसबुक';

  @override
  String get threadsLabel => 'धागे';

  @override
  String get moreShareLabel => 'अधिक';

  @override
  String get linkCopiedMessage => 'लिंक क्लिपबोर्ड पर कॉपी किया गया';

  @override
  String get commentsTitle => 'कमेंट';

  @override
  String get noCommentsMessage => 'अभी तक कोई कमेंट नहीं है।';

  @override
  String get writeCommentHint => 'आप इसके बारे में क्या सोचते हैं?';

  @override
  String get replyAction => 'जवाब दें';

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
  String get hideReplies => 'जवाब छुपाएं';

  @override
  String get editCommentAction => 'कमेंट संपादित करें';

  @override
  String get deleteCommentAction => 'कमेंट हटाएं';

  @override
  String get deleteCommentTitle => 'कमेंट हटाएं?';

  @override
  String get deleteCommentConfirmation => 'यह कमेंट हटा दिया जाएगा।';

  @override
  String get reportCommentTitle => 'कमेंट रिपोर्ट करें';

  @override
  String get commentReportedMessage =>
      'कमेंट रिपोर्ट किया गया। समुदाय को सुरक्षित रखने में मदद के लिए धन्यवाद।';

  @override
  String get alreadyReportedComment =>
      'आपने पहले ही इस कमेंट की रिपोर्ट कर दी है।';

  @override
  String commentTooLongError(int max) {
    return 'कमेंट $max वर्णों या उससे कम का होना चाहिए';
  }

  @override
  String replyingToLabel(String username) {
    return '@$username को जवाब दे रहे हैं';
  }

  @override
  String get editingCommentLabel => 'कमेंट संपादित कर रहे हैं';

  @override
  String get alertsFilterAll => 'सभी';

  @override
  String get alertsFilterQuotes => 'क्वोट';

  @override
  String get alertsFilterLikes => 'पसंद';

  @override
  String get alertsFilterComments => 'टिप्पणियाँ';

  @override
  String get alertsFilterFollowers => 'फ़ॉलोअर्स';

  @override
  String get alertTitleNewLike => 'नई पसंद';

  @override
  String get alertTitleNewComment => 'नई टिप्पणी';

  @override
  String get alertTitleMention => 'उल्लेख';

  @override
  String get alertTitleReply => 'जवाब';

  @override
  String get alertTitleNewFollower => 'नया फ़ॉलोअर';

  @override
  String get alertTitleNewMessage => 'नया Message';

  @override
  String get alertTitleVideoReady => 'वीडियो तैयार है';

  @override
  String get alertTitleMilestone => 'उपलब्धि';

  @override
  String get alertTitleAlert => 'अलर्ट';

  @override
  String get alertTitleQuoteAlert => 'क्वोट चेतावनी';

  @override
  String get alertSubtitleNewFollowerNoActor => 'आपका एक नया फ़ॉलोअर है।';

  @override
  String alertSubtitleNewFollowerActor(String actor) {
    return '$actor ने आपको फ़ॉलो करना शुरू किया।';
  }

  @override
  String get alertSubtitleDefaultNoActor => 'आपके लिए एक नया अपडेट है।';

  @override
  String alertSubtitleDefaultActor(String actor) {
    return '$actor ने एक अपडेट भेजा है।';
  }

  @override
  String get alertQuoteBestMatch => 'सर्वश्रेष्ठ मिलान';

  @override
  String get alertQuoteHighlyRated => 'उच्च रेटिंग';

  @override
  String alertQuoteSubtitle(String actor) {
    return '$actor ने क्वोट भेजा.';
  }

  @override
  String get alertQuoteSubtitleFallback => 'किसी ने क्वोट भेजा।';

  @override
  String get alertQuoteOutcomeAccepted => 'आपका क्वोट स्वीकार कर लिया गया.';

  @override
  String get alertQuoteOutcomeRejected => 'आपका क्वोट अस्वीकृत किया गया.';

  @override
  String get alertQuoteQuotaRefunded => 'आपका क्वोट कोटा वापस कर दिया गया है।';

  @override
  String get alertSectionToday => 'आज';

  @override
  String get alertSectionYesterday => 'कल';

  @override
  String get alertSectionLast7Days => 'पिछले 7 दिन';

  @override
  String get alertSectionOlder => 'पुराने';

  @override
  String get alertActorAnd => 'और';

  @override
  String alertActorOthers(int count) {
    return '$count अन्य';
  }

  @override
  String get alertTailLikedYourVideo => 'ने आपका वीडियो पसंद किया';

  @override
  String get alertTailStartedFollowingYou => 'ने आपको फ़ॉलो करना शुरू किया';

  @override
  String get alertTailCommented => 'ने टिप्पणी की:';

  @override
  String get alertTailCommentedOnYourVideo => 'ने आपके वीडियो पर टिप्पणी की';

  @override
  String get alertTailMentionedYou => 'ने आपका ज़िक्र किया:';

  @override
  String get alertTailMentionedYouInComments =>
      'ने टिप्पणियों में आपका ज़िक्र किया';

  @override
  String get alertTailRepliedToYourComment => 'ने आपकी टिप्पणी का जवाब दिया।';

  @override
  String get alertTailRepliedToYourCommentGrouped =>
      'ने आपकी टिप्पणी का जवाब दिया';

  @override
  String get alertTailSentAQuote => 'एक क्वोट भेजा।';

  @override
  String get alertTailSharedYourVideo => 'ने आपका वीडियो शेयर किया';

  @override
  String get alertQuoteAccepted => 'स्वीकृत';

  @override
  String get alertQuoteCompleted => 'पूर्ण';

  @override
  String get alertActionAccept => 'स्वीकार करें';

  @override
  String get alertActionDeny => 'अस्वीकार करें';

  @override
  String get alertActionChat => 'चैट';

  @override
  String get alertActionOpen => 'खोलें';

  @override
  String get alertActionView => 'देखें';

  @override
  String get alertActionProfile => 'Profile';

  @override
  String get alertActionDefault => 'कार्रवाई';

  @override
  String get alertActionMessage => 'Message';

  @override
  String get alertActionFollowBack => 'फ़ॉलो बैक';

  @override
  String get viewQuoteTitle => 'देखेंक्वोट';

  @override
  String get viewQuoteQuotedPrice => 'क्वोट की गई कीमत';

  @override
  String get viewQuoteWithdrawn => 'वापस लिया गया';

  @override
  String get chatUnknownUser => 'अज्ञात';

  @override
  String get chatPeerUnknown => 'चैट';

  @override
  String get chatPeerLoadFailed => 'profile लोड नहीं हो सका';

  @override
  String get chatPeerOnline => 'ऑनलाइन';

  @override
  String chatPeerLastSeen(String time) {
    return 'अंतिम बार देखा $time';
  }

  @override
  String get searchGigsPeopleOrServices => 'गिग, लोग, या सेवाएँ खोजें...';

  @override
  String get searchHintShort => 'खोजें';

  @override
  String get recentSearchesTitle => 'हाल के';

  @override
  String get suggestionsTitle => 'सुझाव';

  @override
  String get continueTypingPrompt => 'सुझाव देखने के लिए टाइप करते रहें।';

  @override
  String get searchOverlayEmptyMessage => 'नौकरियां, लोग या विषय खोजें।';

  @override
  String get seeAllLabel => 'सभी देखें';

  @override
  String get searchActionLabel => 'खोजें';

  @override
  String get retryLabel => 'पुनः प्रयास करें';

  @override
  String get noResultsFoundLabel => 'कोई परिणाम नहीं मिला';

  @override
  String get videosTabLabel => 'वीडियो';

  @override
  String get peopleTabLabel => 'लोग';

  @override
  String get topicsTabLabel => 'विषय';

  @override
  String get urgentJobsTitle => 'तत्काल नौकरियां';

  @override
  String get nearbyJobsTitle => 'आसपास की नौकरियां';

  @override
  String get remoteHybridJobsTitle => 'रिमोट और हाइब्रिड';

  @override
  String get discoverEmptyStateMessage =>
      'यहां दिखाने के लिए अभी कुछ नहीं मिला।';

  @override
  String get discoverPeopleEmptyMessage =>
      'अभी लोगों के सुझाव उपलब्ध नहीं हैं।';

  @override
  String get discoverTopicsEmptyMessage =>
      'अभी विषयों के सुझाव उपलब्ध नहीं हैं।';

  @override
  String get locationPermissionNeededTitle =>
      'आसपास की नौकरियों के लिए लोकेशन चालू करें';

  @override
  String get locationPermissionNeededMessage =>
      'आस-पास की ऑन-साइट गिग और बेहतर स्थानीय सुझावों को अनलॉक करने के लिए स्थान पहुंच चालू करें।';

  @override
  String get locationServiceOffTitle => 'लोकेशन सेवाएं चालू करें';

  @override
  String get locationServiceOffMessage =>
      'लोकेशन सेवाएं अभी बंद हैं, इसलिए आसपास की नौकरी वाली सूचियां सीमित हो सकती हैं।';

  @override
  String kmAwayLabel(int count) {
    return '$count किमी दूर';
  }

  @override
  String postsCountLabel(String count) {
    return '$count पोस्ट';
  }

  @override
  String viewsCountLabel(String count) {
    return '$count व्यू';
  }

  @override
  String likesCountLabel(String count) {
    return '$count लाइक';
  }

  @override
  String get tryAgain => 'Again आज़माएँ';

  @override
  String get useCamera => 'कैमरा इस्तेमाल करें';

  @override
  String get useGallery => 'गैलरी इस्तेमाल करें';

  @override
  String get photosTab => 'फोटो';

  @override
  String get albumsTab => 'एल्बम';

  @override
  String get permissionNotificationPrimerMessage =>
      'ViHi आपको messages, क्वोट और आपके लिए महत्वपूर्ण गतिविधि के बारे में अपडेट रखने के लिए सूचनाओं का उपयोग करता है।';

  @override
  String get permissionNotificationPrimerFooter =>
      'प्राइवेसी पहले: आप इसे कभी भी सेटिंग्स में बदल सकते हैं।';

  @override
  String get permissionMicrophonePrimerMessage =>
      'जब आप ध्वनि के साथ वॉयसओवर या वीडियो रिकॉर्ड करते हैं तो ViHi आपके माइक्रोफ़ोन का उपयोग करता है।';

  @override
  String get permissionMicrophonePrimerFooter =>
      'प्राइवेसी पहले: ऑडियो केवल तभी रिकॉर्ड होता है जब आप रिकॉर्ड करना चुनते हैं।';

  @override
  String get permissionPhotosPrimerMessage =>
      'ViHi आपकी फोटो लाइब्रेरी का उपयोग करता है ताकि जब आप सामग्री साझा करना या अपडेट करना चाहें तो आप फ़ोटो और वीडियो ब्राउज़ कर सकें।';

  @override
  String get permissionCameraPrimerMessage =>
      'ViHi आपके कैमरे का उपयोग करता है ताकि जब आप सामग्री बनाना चाहें तो आप फ़ोटो और वीडियो कैप्चर कर सकें।';

  @override
  String get permissionLocationTitle => 'लोकेशन एक्सेस';

  @override
  String get permissionLocationPrimerMessage =>
      'ViHi आपके स्थान का उपयोग पोस्ट को टैग करने, आस-पास के मिलानों को बेहतर बनाने और जब आप उनका उपयोग करते हैं तो स्थान-आधारित सुविधाओं का समर्थन करने के लिए करता है।';

  @override
  String get permissionMicrophoneBlockedTitle => 'माइक्रोफोन अक्षम';

  @override
  String get permissionMicrophoneBlockedMessage =>
      'माइक्रोफ़ोन पहुंच अक्षम है. सेटिंग्स खोलें, ViHi के लिए माइक्रोफ़ोन की अनुमति दें, फिर ऑडियो रिकॉर्ड करने के लिए यहां वापस आएं।';

  @override
  String get permissionMicrophoneRequired =>
      'ऑडियो रिकॉर्ड करने के लिए माइक्रोफोन एक्सेस आवश्यक है।';

  @override
  String get mediaPickerPermissionMessage =>
      'ViHi आपकी फोटो लाइब्रेरी का उपयोग करता है ताकि आप फ़ोटो और वीडियो ब्राउज़ कर सकें।';

  @override
  String get mediaPickerPermissionBlockedMessage =>
      'फ़ोटो पहुंच बंद है. सेटिंग्स खोलें, ViHi के लिए फ़ोटो की अनुमति दें, फिर अपनी लाइब्रेरी ब्राउज़ करने के लिए यहां वापस आएं।';

  @override
  String get mediaPickerNoAlbumsFound => 'कोई एल्बम नहीं मिला।';

  @override
  String get cameraScreenPermissionMessage =>
      'ViHi आपके कैमरे का उपयोग करता है ताकि आप ViHi में फ़ोटो और वीडियो कैप्चर कर सकें।';

  @override
  String mediaPickerSelectedCount(int count) {
    return '$count चयनित';
  }

  @override
  String get mediaPickerHdLabel => 'HD';

  @override
  String get cameraModeVideo => 'वीडियो';

  @override
  String get cameraModePhoto => 'फोटो';

  @override
  String get createPostLocationPermissionRequiredMessage =>
      'पोस्ट बनाने और AI विश्लेषण चलाने के लिए स्थान पहुंच आवश्यक है।';

  @override
  String get createPostInProgressMessage =>
      'कृपया वर्तमान पोस्ट को समाप्त करने के लिए wait करें।';

  @override
  String get createPostDialogTitle => 'आप क्या चाहेंगे\nपोस्ट?';

  @override
  String get createPostNormalOptionTitle => 'वीडियो साझा करें';

  @override
  String get createPostNormalOptionSubtitle =>
      'अपडेट, काम का नमूना, टिप या सामान्य वीडियो पोस्ट करें।';

  @override
  String get createPostGigOptionTitle => 'अपना इवेंट अनुरोध पोस्ट करें';

  @override
  String get createPostGigOptionSubtitle =>
      'अपने इवेंट के बारे में बताएँ, ताकि आस-पास के प्रो क्वोट भेज सकें।';

  @override
  String get alertGenericLikedYourVideo => 'आपका वीडियो पसंद किया गया';

  @override
  String get alertGenericStartedFollowingYou => 'आपका एक नया फ़ॉलोअर है';

  @override
  String get alertGenericCommented => 'नई टिप्पणी:';

  @override
  String get alertGenericCommentedOnYourVideo =>
      'आपके वीडियो पर नई टिप्पणी आई है';

  @override
  String get alertGenericMentionedYou => 'आपका ज़िक्र किया गया:';

  @override
  String get alertGenericMentionedYouInComments =>
      'टिप्पणियों में आपका ज़िक्र किया गया';

  @override
  String get alertGenericRepliedToYourComment =>
      'आपकी टिप्पणी पर नया जवाब आया है।';

  @override
  String get alertGenericRepliedToYourCommentGrouped =>
      'आपकी टिप्पणी पर नया जवाब आया है';

  @override
  String get alertGenericSentAQuote => 'किसी ने क्वोट भेजा।';

  @override
  String get alertGenericSharedYourVideo => 'आपका वीडियो शेयर किया गया';

  @override
  String chatBlockTitle(String username) {
    return '$username को ब्लॉक करें?';
  }

  @override
  String get chatBlockDescription =>
      'वे आपको message नहीं कर पाएंगे, आपको कॉल नहीं कर पाएंगे, या चैट में आपका profile नहीं ढूंढ पाएंगे।';

  @override
  String get chatAlsoReportLabel => 'साथ में रिपोर्ट करें';

  @override
  String get chatAlsoReportMessage =>
      'एक रिपोर्ट भेजें ताकि हमारी टीम इस खाते को रिव्यू कर सके।';

  @override
  String chatAlsoBlockLabel(String username) {
    return '$username को भी ब्लॉक करें';
  }

  @override
  String get chatAlsoBlockMessage =>
      'वे आपसे again ViHi पर संपर्क नहीं कर पाएंगे।';

  @override
  String get chatReportAndBlock => 'रिपोर्ट करें और ब्लॉक करें';

  @override
  String get chatBlockRestrictedByWorkflow =>
      'आप इस उपयोगकर्ता को तब तक ब्लॉक नहीं कर सकते जब तक आपके बीच सक्रिय रूप से नियुक्त गिग मौजूद हो।';

  @override
  String get seeOriginal => 'मूल देखें';

  @override
  String get seeTranslated => 'अनुवादित देखें';

  @override
  String get identityVerificationTitle => 'पहचान सत्यापन';

  @override
  String get verificationStatusVerified => 'सत्यापित';

  @override
  String get verificationStatusFailed => 'Failed';

  @override
  String get verificationStatusInProgress => 'प्रगति पर है';

  @override
  String get verificationStatusReviewing => 'Reviewing';

  @override
  String get verificationStatusExpired => 'समाप्त हो गया';

  @override
  String get verificationStatusRevoked => 'निरस्त किया गया';

  @override
  String get verificationStatusNotStarted => 'शुरू नहीं हुआ';

  @override
  String get verificationStatusPreparing => 'तैयारी';

  @override
  String get verificationStatusReady => 'तैयार';

  @override
  String get verificationStatusCheckingResult => 'परिणाम की जाँच हो रही है';

  @override
  String get verificationStatusChecking => 'जाँच हो रही है';

  @override
  String get verificationStatusDigiLocker => 'DigiLocker';

  @override
  String get verifyNow => 'अभी सत्यापित करें';

  @override
  String get agreeAndStart => 'सहमत हों और शुरू करें';

  @override
  String get verificationCancelled => 'सत्यापन रद्द कर दिया गया.';

  @override
  String get verificationTimedOut =>
      'सत्यापन समय पर पूरा नहीं हुआ. कृपया अपना कनेक्शन जांचें और again आज़माएं।';

  @override
  String get verificationFailedTitle => 'सत्यापन failed';

  @override
  String get identitySelfieVerificationTitle => 'सेल्फी सत्यापन';

  @override
  String get identitySelfieVerificationSubtitle =>
      'क्वोट लगाने से पहले एक त्वरित वीडियो जांच।';

  @override
  String get identityRetryAfterCooldown => 'कूलडाउन के बाद again आज़माएँ।';

  @override
  String get identityVerifySelfie => 'सेल्फी सत्यापित करें';

  @override
  String get identityAadhaarVerificationTitle => 'Aadhaar सत्यापन';

  @override
  String get identityCompleteSelfieFirst => 'पहले सेल्फी सत्यापन पूरा करें।';

  @override
  String get identityAadhaarRequiredNowSubtitle =>
      'क्वोटिंग को सुरक्षित रूप से रखने के लिए अब आवश्यक है।';

  @override
  String get identityAadhaarLaterSubtitle =>
      'आपके पूरा होने के बाद सुरक्षित DigiLocker जांच-गिग मील का पत्थर।';

  @override
  String get identityVerifyAadhaar => 'सत्यापित करें Aadhaar';

  @override
  String get identityRequiredBadge => 'आवश्यक';

  @override
  String get identityOverviewVerifiedTitle => 'सत्यापित और तैयार';

  @override
  String get identityOverviewSelfieTitle => 'क्वोट के लिए तैयार';

  @override
  String get identityOverviewRequiredTitle =>
      'क्वोटिंग प्रारंभ करने के लिए सत्यापित करें';

  @override
  String get identityOverviewVerifiedMessage =>
      'आपकी पहचान की जांच पूरी हो गई है. आपका profile सत्यापित बैज दिखा सकता है।';

  @override
  String get identityOverviewSelfieMessage =>
      'अब आप क्वोट लगा सकते हैं। आपके पूरा होने के बाद Aadhaar सत्यापन की आवश्यकता है-गिग मील का पत्थर।';

  @override
  String get identityOverviewRequiredMessage =>
      'अपना पहला क्वोट रखने से पहले एक त्वरित सेल्फी जांच पूरी करें।';

  @override
  String get identityOverviewAadhaarProcessingTitle =>
      'Aadhaar सत्यापन प्रगति पर है';

  @override
  String get identityOverviewAadhaarProcessingMessage =>
      'हम आपके Aadhaar सत्यापन परिणाम की जाँच कर रहे हैं।';

  @override
  String get identityOverviewAadhaarFailedTitle => 'Aadhaar सत्यापन failed';

  @override
  String get identityOverviewAadhaarFailedMessage =>
      'क्वोटिंग को जारी रखने के लिए Aadhaar सत्यापन again आज़माएं।';

  @override
  String get identityOverviewAadhaarRequiredTitle =>
      'Aadhaar सत्यापन आवश्यक है';

  @override
  String get identityOverviewAadhaarRequiredMessage =>
      'क्वोटिंग बनाए रखने के लिए Aadhaar सत्यापन पूरा करें।';

  @override
  String get identityOverviewSelfieProcessingTitle =>
      'सेल्फी सत्यापन प्रगति पर है';

  @override
  String get identityOverviewSelfieProcessingMessage =>
      'हम आपके सेल्फी सत्यापन परिणाम की जांच कर रहे हैं।';

  @override
  String get identityOverviewSelfieCooldownTitle =>
      'सेल्फी पुनः प्रयास ठंडा हो गया';

  @override
  String get identityOverviewSelfieCooldownMessage =>
      'कृपया सेल्फी सत्यापन again आज़माने से पहले wait करें।';

  @override
  String get identityOverviewSelfieFailedTitle => 'सेल्फी सत्यापन failed';

  @override
  String get identityOverviewSelfieFailedMessage =>
      'जारी रखने के लिए सेल्फी चेक again आज़माएं।';

  @override
  String get identitySelfieVerifiedSubtitle => 'सेल्फी सत्यापन पूरा हुआ.';

  @override
  String get identitySelfieCheckingSubtitle =>
      'आपकी सेल्फी सत्यापन की जाँच की जा रही है।';

  @override
  String get identitySelfieCooldownSubtitle =>
      'आप कूलडाउन के बाद सेल्फी सत्यापन का पुनः प्रयास कर सकते हैं।';

  @override
  String get identitySelfieFailedSubtitle =>
      'सेल्फी सत्यापन के लिए एक और प्रयास की आवश्यकता है।';

  @override
  String get identityAadhaarVerifiedSubtitle => 'Aadhaar सत्यापन पूर्ण.';

  @override
  String get identityAadhaarCheckingSubtitle =>
      'आपके Aadhaar सत्यापन की जाँच की जा रही है।';

  @override
  String get identityAadhaarFailedSubtitle =>
      'Aadhaar सत्यापन के लिए एक और प्रयास की आवश्यकता है।';

  @override
  String get identityAadhaarLockedSubtitle =>
      'Aadhaar से पहले सेल्फी सत्यापन पूरा करें।';

  @override
  String get identityAadhaarMilestoneTitle => 'Aadhaar मील का पत्थर';

  @override
  String get identityAadhaarMilestoneVerified => 'Aadhaar सत्यापित';

  @override
  String get identityAadhaarMilestoneRequiredNow => 'Aadhaar की अब आवश्यकता है';

  @override
  String get identityAadhaarMilestoneNoGigs => 'अभी तक कोई गिग पूरा नहीं हुआ';

  @override
  String identityAadhaarMilestoneProgress(int completed, int total) {
    return '$total गिग में से $completed पूरा हुआ';
  }

  @override
  String get identityAadhaarMilestoneVerifiedDescription =>
      'आपका Aadhaar चेक पूरा हो गया है.';

  @override
  String get identityAadhaarMilestoneRequiredDescription =>
      'क्वोटिंग को जारी रखने के लिए Aadhaar को सत्यापित करें।';

  @override
  String get identityAadhaarMilestoneOneRemaining =>
      'Aadhaar की आवश्यकता से पहले 1 और पूर्ण गिग।';

  @override
  String identityAadhaarMilestoneDescription(int count) {
    return '$count द्वारा गिग पूर्ण करने के बाद, क्वोटिंग को बनाए रखने के लिए Aadhaar सत्यापन आवश्यक है।';
  }

  @override
  String get selfieHeroSubtitle =>
      'एक छोटा सेल्फी वीडियो पुष्टि करता है कि व्यक्ति क्वोटिंग असली है।';

  @override
  String get selfieStageCheckingVideo => 'वीडियो की जांच हो रही है';

  @override
  String get selfieProcessingAsyncMessage =>
      'जब तक हम आपकी सेल्फी सत्यापन की प्रक्रिया कर रहे हैं, तब तक आप इस स्क्रीन को छोड़ सकते हैं।';

  @override
  String get selfieStageUploadingSecurely => 'सुरक्षित रूप से अपलोड हो रहा है';

  @override
  String get selfieStageRecordingChallenge => 'सेल्फी रिकार्ड कर रहा हूँ';

  @override
  String get selfieStageCheckingFace => 'चेहरा जांच रहा है';

  @override
  String get selfieStageRequiredBeforeQuoting => 'क्वोटिंग से पहले आवश्यक';

  @override
  String get selfiePreparingTitle => 'सत्यापन की तैयारी है';

  @override
  String get selfiePreparingMessage =>
      'अनुमतियाँ, स्थान और सुरक्षित अपलोड लक्ष्य की जाँच करना।';

  @override
  String get selfieCheckingFaceMessage =>
      'जब हम रिकॉर्डिंग तैयार करें तो अपना चेहरा स्पष्ट रूप से दृश्यमान रखें।';

  @override
  String selfieUploadingMessage(int percent) {
    return 'सेल्फी कलाकृतियाँ अपलोड हो रही हैं। $percent%';
  }

  @override
  String selfieProcessingMessage(int attempt) {
    return 'AI सत्यापन आपके सेल्फी वीडियो की जाँच कर रहा है। प्रयास $attempt.';
  }

  @override
  String get selfieVerifiedTitle => 'सेल्फी सत्यापित';

  @override
  String get selfieVerifiedMessage =>
      'अब आप गिग पर क्वोट कर सकते हैं जिसके लिए सेल्फी सत्यापन की आवश्यकता होती है।';

  @override
  String get selfieFailedMessage =>
      'सेल्फी जांच पास नहीं हुई. कृपया बेहतर रोशनी में again रिकॉर्ड करें।';

  @override
  String get selfieRecordVideo => 'सेल्फी वीडियो रिकॉर्ड करें';

  @override
  String get selfieKeepFaceCentered => 'अपना चेहरा केन्द्र में रखें';

  @override
  String get selfieCameraPermissionRequired =>
      'सेल्फी सत्यापन के लिए कैमरे की अनुमति आवश्यक है।';

  @override
  String get selfieCouldNotStart => 'सेल्फी सत्यापन प्रारंभ नहीं किया जा सका.';

  @override
  String get selfieLocationPermissionRequired =>
      'सेल्फी सत्यापन के लिए स्थान की अनुमति आवश्यक है।';

  @override
  String get selfieNoCameraAvailable =>
      'इस डिवाइस पर कोई कैमरा उपलब्ध नहीं है।';

  @override
  String get selfieOneFaceRequired =>
      'कृपया बिल्कुल एक चेहरा स्पष्ट रूप से दृश्यमान रखें, फिर again आज़माएँ।';

  @override
  String get selfieVideoTooShort =>
      'सेल्फी वीडियो बहुत छोटा था. कृपया again आज़माएँ।';

  @override
  String get selfieRecordingInterrupted =>
      'रिकॉर्डिंग बाधित हो गई. कृपया again आज़माएँ।';

  @override
  String get selfieVideoNotRecorded =>
      'सेल्फी वीडियो रिकॉर्ड नहीं किया जा सका.';

  @override
  String get selfieVideoUploadTargetMissing =>
      'सेल्फी वीडियो अपलोड लक्ष्य गुम है.';

  @override
  String get selfieImageUploadFailed => 'छवि अपलोड failed।';

  @override
  String get selfieVideoUploadFailed => 'वीडियो अपलोड failed.';

  @override
  String get selfieCouldNotSubmit =>
      'सेल्फी सत्यापन प्रस्तुत नहीं किया जा सका.';

  @override
  String get selfieChecklistFrontCamera => 'फ्रंट कैमरा सेल्फी वीडियो';

  @override
  String get selfieChecklistOneFace => 'अच्छी रोशनी में एक साफ़ चेहरा';

  @override
  String get selfieChecklistLocation => 'प्रयास से स्थान सहेजा गया';

  @override
  String get selfieConsentText =>
      'मैं सेल्फी छवि, सेल्फी वीडियो, स्थानीय चेहरा पहचान टेलीमेट्री रिकॉर्ड करने और अपलोड करने और ViHi पहचान सत्यापन के लिए स्थान कैप्चर करने की सहमति देता हूं।';

  @override
  String get selfieRecordingAutoStops =>
      'जब तक रिकॉर्डिंग स्वचालित रूप से बंद न हो जाए तब तक अपना चेहरा बीच में रखें।';

  @override
  String get selfieDuringRecordingTitle => 'रिकॉर्डिंग के दौरान';

  @override
  String get selfieStartVerification => 'सत्यापन प्रारंभ करें';

  @override
  String get selfiePreparingCamera => 'कैमरा तैयार किया जा रहा है';

  @override
  String get selfieInstructionPositionFace => 'अपना चेहरा सही स्थिति में रखें';

  @override
  String get selfieInstructionMoveCloser => 'Move करीब';

  @override
  String get selfieInstructionMoveFarther => 'Move आगे';

  @override
  String get selfieInstructionCenterFace => 'अपना चेहरा केन्द्रित करें';

  @override
  String get selfieInstructionLookStraight => 'देखो straight';

  @override
  String get selfieInstructionHoldStill => 'स्थिर रहो';

  @override
  String get selfieInstructionBlinkOnce => 'एक बार पलकें झपकाएं';

  @override
  String get selfieInstructionRecording => 'रिकॉर्डिंग';

  @override
  String get selfiePassiveIntroHelper =>
      'एक स्पष्ट चेहरा गोले के अंदर रखें। आपका चेहरा स्थिर होने के बाद हम एक छोटा वीडियो रिकॉर्ड करेंगे।';

  @override
  String get selfiePassivePositioningHelper =>
      'एक चेहरे को गोले के अंदर अच्छी रोशनी में रखें।';

  @override
  String get selfiePassiveRecordingHelper =>
      'जब हम एक छोटा वीडियो रिकॉर्ड करें तो कैमरे की ओर देखते रहें।';

  @override
  String get selfieUploadingHelper =>
      'अपना सेल्फी वीडियो और फोटो सुरक्षित रूप से अपलोड करना।';

  @override
  String get selfiePositioningTimedOut =>
      'हमें समय रहते स्पष्ट चेहरा नहीं मिल सका. कृपया again को अच्छी रोशनी में आज़माएँ।';

  @override
  String get selfieMultipleFacesRestart =>
      'फ़्रेम में केवल एक चेहरा हो सकता है. Again प्रारंभ हो रहा है।';

  @override
  String get selfieFramingLostRestart =>
      'आपका चेहरा movफ़्रेम से बाहर हो गया। again प्रारंभ हो रहा है।';

  @override
  String get selfiePassiveCheckFailed =>
      'हम जीवंतता की पुष्टि नहीं कर सके. कृपया again आज़माएँ।';

  @override
  String get selfieImageNotCaptured => 'सेल्फी फोटो नहीं खींची जा सकी.';

  @override
  String get selfieImageUploadTargetMissing =>
      'सेल्फी फोटो अपलोड लक्ष्य गुम है.';

  @override
  String get selfiePreviewTitle => 'स्थानीय कैप्चर preview';

  @override
  String get selfiePreviewHelper =>
      'सर्वर अपलोड सक्षम होने से पहले रिकॉर्ड की गई क्लिप और टेलीमेट्री रिव्यू।';

  @override
  String get selfiePreviewLocalOnly =>
      'अस्थायी परीक्षण मोड: कुछ भी अपलोड या सबमिट नहीं किया गया है।';

  @override
  String get selfiePreviewMetadataTitle => 'मेटाडेटा कैप्चर करें';

  @override
  String get selfiePreviewLocalPass => 'स्थानीय पास';

  @override
  String get selfiePreviewVideoFile => 'वीडियो';

  @override
  String get selfiePreviewStillFile => 'फ़ोटो';

  @override
  String get selfiePreviewRetake => 'रिकॉर्ड again';

  @override
  String get selfiePreviewYes => 'हाँ';

  @override
  String get selfiePreviewNo => 'नहीं';

  @override
  String get governmentIdHeroSubtitle =>
      'सरकार ID सत्यापन अनलॉक गिग पूरा होने के बाद क्वोटिंग जारी रहा।';

  @override
  String get aadhaarStartingTitle => 'सत्यापन शुरू हो रहा है';

  @override
  String get aadhaarStartingMessage => 'एक सुरक्षित DigiLocker सत्र बनाना।';

  @override
  String get aadhaarConfirmingTitle => 'डिजीओ से पुष्टि की जा रही है';

  @override
  String get aadhaarWaitingResult => 'अंतिम सत्यापन परिणाम के लिए Waiting।';

  @override
  String get aadhaarStillCheckingResult =>
      'अभी भी अंतिम परिणाम की जाँच हो रही है।';

  @override
  String get aadhaarVerifiedTitle => 'Aadhaar सत्यापित';

  @override
  String get aadhaarVerifiedMessage =>
      'आपका profile अब सरकार ID सत्यापित बैज दिखा सकता है।';

  @override
  String get aadhaarFailedMessage =>
      'सत्यापन पूरा नहीं हो सका. कृपया again को DigiLocker से प्रारंभ करें।';

  @override
  String get aadhaarDigiLockerOnlyTitle => 'केवल DigiLocker';

  @override
  String get aadhaarDigiLockerOnlySubtitle =>
      'Aadhaar आपके DigiLocker खाते के माध्यम से प्राप्त किया जाता है।';

  @override
  String get aadhaarLimitedStorageTitle => 'सीमित भंडारण';

  @override
  String get aadhaarLimitedStorageSubtitle =>
      'ViHi परिणाम संग्रहीत करता है और ID मेटाडेटा को न्यूनतम करता है।';

  @override
  String get aadhaarLocationCapturedTitle => 'स्थान कैप्चर किया गया';

  @override
  String get aadhaarLocationCapturedSubtitle =>
      'इस सत्यापन प्रयास के साथ स्थान संलग्न है.';

  @override
  String get aadhaarConsentText =>
      'मैं Digio का उपयोग करके अपने Aadhaar को DigiLocker के माध्यम से सत्यापित करने के लिए सहमति देता हूं और ViHi को धोखाधड़ी की रोकथाम के लिए सत्यापन परिणाम और न्यूनतम दस्तावेज़ मेटाडेटा संग्रहीत करने की अनुमति देता हूं।';

  @override
  String get aadhaarLoadingDigiLockerTitle => 'लोड हो रहा है DigiLocker';

  @override
  String get aadhaarLoadingDigiLockerMessage =>
      'सुरक्षित सत्यापन स्क्रीन खुल रही है.';

  @override
  String get aadhaarCompletedVerification => 'मैंने सत्यापन पूरा कर लिया';

  @override
  String get aadhaarCouldNotStart => 'Aadhaar सत्यापन प्रारंभ नहीं हो सका.';

  @override
  String get aadhaarDigiLockerLoadFailed =>
      'DigiLocker लोड नहीं किया जा सका. कृपया अपना कनेक्शन जांचें और again आज़माएं।';

  @override
  String get aadhaarLocationPermissionRequired =>
      'Aadhaar सत्यापन के लिए स्थान अनुमति आवश्यक है।';

  @override
  String get aadhaarAttemptUnavailable =>
      'Aadhaar सत्यापन प्रयास अप्राप्यaiयोग्य है।';

  @override
  String get aadhaarNotApproved => 'Aadhaar सत्यापन स्वीकृत नहीं किया गया था.';

  @override
  String get aadhaarCouldNotBeStarted =>
      'Aadhaar सत्यापन प्रारंभ नहीं किया जा सका.';

  @override
  String get profileGovernmentIdVerifiedTitle => 'सरकार ID सत्यापित';

  @override
  String get profileGovernmentIdVerifiedMessage =>
      'इस व्यक्ति की पहचान सरकार ID द्वारा सत्यापित है।';

  @override
  String get quoteAadhaarVerificationRequiredTitle =>
      'Aadhaar सत्यापन आवश्यक है';

  @override
  String get quoteSelfieVerificationRequiredTitle => 'सेल्फी सत्यापन आवश्यक है';

  @override
  String get quoteAadhaarVerificationRequiredMessage =>
      'क्वोटिंग again से पहले DigiLocker से Aadhaar सत्यापन पूरा करें।';

  @override
  String get quoteSelfieVerificationRequiredMessage =>
      'इसे क्वोट रखने से पहले सेल्फी सत्यापन पूरा करें।';

  @override
  String get quoteSelfieVerificationPanelMessage =>
      'क्वोट लगाने से पहले सेल्फी सत्यापन पूरा करें।';

  @override
  String get identityCouldNotLoadVerificationStatus =>
      'सत्यापन स्थिति लोड नहीं हो सकी.';

  @override
  String get verificationStatusUnavailable =>
      'सत्यापन स्थिति अभी तक available नहीं है।';

  @override
  String get verificationFileUnavailable => 'सत्यापन फ़ाइल unavailable है।';

  @override
  String get verificationFileTooLarge =>
      'सत्यापन फ़ाइल बहुत बड़ी है. कृपया again आज़माएँ।';

  @override
  String verificationUploadFailed(String statusCode) {
    return 'सत्यापन अपलोड failed ($statusCode)।';
  }

  @override
  String get verificationUploadTimedOut =>
      'सत्यापन अपलोड का समय समाप्त हो गया. कृपया again आज़माएँ।';

  @override
  String get verificationResultUnavailable =>
      'सत्यापन परिणाम अभी तक available नहीं है।';

  @override
  String get selfieBackendOnlyRecordingHelper =>
      'जब हम रिकॉर्ड करें तो कैमरे की ओर देखते रहें। सर्वर पूरा वीडियो जांचेगा.';

  @override
  String get selfiePreviewCaptureMode => 'मोड';

  @override
  String get selfiePreviewQuality => 'गुणवत्ता';

  @override
  String get selfiePreviewLocalCheck => 'स्थानीय जांच';

  @override
  String get selfieCaptureModeParallel => 'लाइव चेक + सर्वर रिव्यू';

  @override
  String get selfieCaptureModeBackendOnly => 'सर्वर रिव्यू';

  @override
  String get selfieCaptureModeUnsupported => 'असमर्थित';

  @override
  String get selfieLocalCheckPassed => 'उत्तीर्ण';

  @override
  String get selfieLocalCheckNeedsServer => 'सर्वर निर्णय लेता है';

  @override
  String get deleteAccountMenuTitle => 'खाता हटाएँ';

  @override
  String get showActivityStatusTitle => 'गतिविधि स्थिति दिखाएँ';

  @override
  String get showActivityStatusSubtitle =>
      'जब आप ऑनलाइन हों तो केवल पारस्परिक अनुयायी ही देख सकते हैं।';

  @override
  String get termsPrivacyMenuTitle => 'शर्तें एवं गोपनीयता नीति';

  @override
  String get noUserFound => 'कोई उपयोगकर्ता नहीं';

  @override
  String get userNotFound => 'उपयोगकर्ता नहीं मिला';

  @override
  String get messageAction => 'Message';

  @override
  String get followBack => 'फ़ॉलो बैक करें';

  @override
  String get requested => 'अनुरोध किया';

  @override
  String get profileReviewsTitle => 'रिव्यू';

  @override
  String get profileReviewsLoadError => 'अभी रिव्यू लोड करने में असमर्थ.';

  @override
  String get profileNoReviewsTitle => 'अभी तक कोई रिव्यू नहीं';

  @override
  String get profileNoReviewsSubtitle => 'पूर्ण गिग रिव्यू यहां दिखाई देगा।';

  @override
  String get reviewFallbackMedia => 'साझा फ़ोटो/वीडियो feedवापस.';

  @override
  String get reviewFallbackRatingOnly => 'एक रेटिंग छोड़ा।';

  @override
  String get reviewDeleteTitle => 'रिव्यू हटाएं?';

  @override
  String get reviewDeletedMessage => 'रिव्यू हटा दिया गया';

  @override
  String get reviewsLoadError => 'रिव्यू लोड करने में असमर्थ.';

  @override
  String get reviewsSortNewest => 'नवीनतम';

  @override
  String get reviewsSortOldest => 'सबसे पुराना';

  @override
  String get reviewAttachmentLimitReached => 'अनुलग्नक की सीमा पूरी हो गई';

  @override
  String get reviewUnsupportedAttachmentSingle =>
      'एक अनुलग्नक का उपयोग नहीं किया जा सका. कृपया JPG, PNG, WEBP, HEIC, MP4, MOV, या WEBM फ़ाइल चुनें।';

  @override
  String reviewUnsupportedAttachmentMultiple(int count) {
    return '$count अनुलग्नकों का उपयोग नहीं किया जा सका. कृपया JPG, PNG, WEBP, HEIC, MP4, MOV, या WEBM फ़ाइलें चुनें।';
  }

  @override
  String get reviewSubmitFailed => 'Faiने रिव्यू सबमिट करने का नेतृत्व किया';

  @override
  String get reviewRateExperienceTitle => 'अपने अनुभव को रेट करें';

  @override
  String get reviewEditTitle => 'अपना रिव्यू संपादित करें';

  @override
  String get reviewProfessionalFallback => 'पेशेवर';

  @override
  String get reviewExperiencePrompt => 'HOW WAS THE EXPERIENCE?';

  @override
  String get reviewSelectRatingSemantic => 'रिव्यू रेटिंग चुनें';

  @override
  String get reviewWriteHint => 'रिव्यू लिखें (वैकल्पिक)...';

  @override
  String get reviewAddPhotosVideos => 'फ़ोटो/वीडियो जोड़ें';

  @override
  String get reviewSubmitAction => 'सबमिट करें रिव्यू';

  @override
  String get reviewUpdateAction => 'अपडेट करेंरिव्यू';

  @override
  String get reviewEditAction => 'संपादित करें रिव्यू';

  @override
  String get reviewDeleteAction => 'रिव्यू हटाएं';

  @override
  String get reviewReportAction => 'रिपोर्ट रिव्यू';

  @override
  String get reviewEditedLabel => 'संपादित';

  @override
  String get readMore => 'और पढ़ें';

  @override
  String get showLess => 'कम दिखाओ';

  @override
  String get helpful => 'मददगार';

  @override
  String get notHelpful => 'मददगार नहीं';

  @override
  String get searchCountryHint => 'देश खोजें...';

  @override
  String get searchCurrencyHint => 'मुद्रा खोजें';

  @override
  String get noCurrenciesMatchSearch =>
      'कोई भी मुद्रा आपकी खोज से मेल नहीं खाती.';

  @override
  String get locationAccessTitle => 'स्थान पहुंच चालू करें';

  @override
  String get locationAccessMessage =>
      'अपने वर्तमान स्थान पर जाने के लिए, सेटिंग्स खोलें और ViHi के लिए स्थान की अनुमति दें। फिर यहां वापस आएं और वर्तमान-स्थान बटन again पर टैप करें।';

  @override
  String get locationResolveCurrentAreaError =>
      'हम अभी तक आपके वर्तमान क्षेत्र का समाधान नहीं कर सके। Again आज़माएँ।';

  @override
  String locationUnavailableWithError(String error) {
    return 'स्थान अप्राप्यaiयोग्य: $error';
  }

  @override
  String get locationOpenPlaceError =>
      'वह स्थान खुल नहीं सका. कोई अन्य परिणाम आज़माएँ.';

  @override
  String get searchAddressHint => 'कोई पता खोजें या दर्ज करें';

  @override
  String get limitedPhotoAccessTitle => 'केवल चयनित मीडिया';

  @override
  String get limitedPhotoAccessBody =>
      'अपनी चयनित लाइब्रेरी में अधिक फ़ोटो और वीडियो जोड़ें।';

  @override
  String get addMore => 'और जोड़ें';

  @override
  String get locationTitle => 'स्थान';

  @override
  String get notificationPermissionStillOff =>
      'अनुमति सक्षम होने तक सूचनाएं बंद रहती हैं।';

  @override
  String get currentUsernameLabel => 'वर्तमान उपयोक्तानाम';

  @override
  String get newUsernameLabel => 'नया उपयोक्तानाम';

  @override
  String get removeAttachmentTooltip => 'Remove अनुलग्नक';

  @override
  String get cancelDeletion => 'विलोपन रद्द करें';

  @override
  String get cropAvatarTitle => 'फसल अवतार';

  @override
  String get cropAvatarAction => 'फसल';

  @override
  String get imageNotFound => 'छवि नहीं मिली';

  @override
  String cropFailedWithError(String error) {
    return 'फसल failed: $error';
  }

  @override
  String get deleteAccountDialogTitle => 'खाता हटाएं?';

  @override
  String get deleteAccountAction => 'खाता हटाएँ';

  @override
  String get postDeletedMessage => 'पोस्ट हटा दिया गया';

  @override
  String deleteFailedWithError(String error) {
    return 'failed हटाएं: $error';
  }

  @override
  String get couldNotLoadVideoForEditing =>
      'संपादन के लिए वीडियो लोड नहीं किया जा सका';

  @override
  String get viewQuotesAction => 'देखेंक्वोट';

  @override
  String get viewQuoteAction => 'देखेंक्वोट';

  @override
  String get quoteActionsTooltip => 'क्वोट क्रियाएं';

  @override
  String get chooseCoverTitle => 'कवर चुनें';

  @override
  String get useDetectedArea => 'पता लगाए गए क्षेत्र का उपयोग करें';

  @override
  String get adjustOnMap => 'मानचित्र पर समायोजित करें';

  @override
  String get voiceRecordingComingSoon =>
      'वॉयस रिकॉर्डिंग सुविधा जल्द ही आ रही है!';

  @override
  String get gigCurrencyUnavailable => 'गिग मुद्रा अभी तक avaiयोग्य नहीं है।';

  @override
  String get pleaseAddDescription => 'कृपया विवरण जोड़ें';

  @override
  String updateFailedWithError(String error) {
    return 'अद्यतन failed: $error';
  }

  @override
  String get postUpdatedMessage => 'पोस्ट सफलतापूर्वक अपडेट किया गया';

  @override
  String get exportingVideoPleaseWait =>
      'वीडियो निर्यात किया जा रहा है... कृपया wait';

  @override
  String get aiAnalysisRequiredBeforePosting =>
      'इस वीडियो को पोस्ट करने से पहले AI विश्लेषण आवश्यक है।';

  @override
  String get preparingCoverTryAgain =>
      'कवर तैयार किया जा रहा है... एक पल रुकें और again आज़माएं';

  @override
  String get selectLocationBeforePosting =>
      'कृपया posting से पहले एक स्थान चुनें।';

  @override
  String get preparedVideoNotFound =>
      'तैयार वीडियो नहीं मिला. कृपया again आज़माएँ।';

  @override
  String get editVideoLabel => 'वीडियो संपादित करें';

  @override
  String get exportingYourVideo => 'आपका वीडियो निर्यात किया जा रहा है...';

  @override
  String get waitingForExport => 'निर्यात की प्रतीक्षा में...';

  @override
  String get couldNotPrepareVideoRetry =>
      'यह वीडियो तैयार नहीं किया जा सका. कृपया वापस जाएँ और पुनः प्रयास करें।';

  @override
  String get locationDetectAreaAdjustOnMap =>
      'हम आपके क्षेत्र का पता नहीं लगा सके. कृपया इसे मानचित्र पर समायोजित करें.';

  @override
  String get doNotCloseAppTitle => 'कृपया ऐप बंद न करें';

  @override
  String get doNotCloseAppSubtitle => 'ऐप बंद करने से यह चरण रुक सकता है.';

  @override
  String get aiErrorTitle => 'हमने एक टक्कर मारी';

  @override
  String get aiErrorSubtitle =>
      'आपका वीडियो सुरक्षित है. जब आप तैयार हों तो पुनः प्रयास करें.';

  @override
  String get aiErrorOverlayReady => 'तैयार जब आप हैं';

  @override
  String get aiErrorOverlaySubtitle => 'हम यहां से आगे बढ़ सकते हैं.';

  @override
  String get aiErrorTipTitle => 'अभी तक कुछ भी पोस्ट नहीं किया गया है.';

  @override
  String get aiErrorTipBody =>
      'आप अपने वीडियो को संपादित करने के लिए पुनः प्रयास कर सकते हैं या वापस जा सकते हैं।';

  @override
  String get aiRetryingTitle => 'एक स्पष्ट क्षण ढूँढना';

  @override
  String get aiRetryingSubtitle => 'हम स्वचालित रूप से चलते रहेंगे.';

  @override
  String get aiRetryOverlayFinding => 'एक स्पष्ट क्षण ढूँढना...';

  @override
  String get aiRetryOverlayKeepingReady => 'अपना वीडियो तैयार रखें...';

  @override
  String get aiRetryOverlayAlmostBack => 'लगभग पटरी पर वापस...';

  @override
  String get aiRetryOverlaySubtitle =>
      'यह आमतौर पर कुछ ही सेकंड में साफ़ हो जाता है।';

  @override
  String get aiRetryTipTitle => 'पुनः आरंभ करने की कोई आवश्यकता नहीं है.';

  @override
  String get aiRetryTipBody => 'ऐप खुला रखें और हम आपके लिए जारी रखेंगे।';

  @override
  String get aiGigTitle => 'अपने कार्य को समझना';

  @override
  String get aiGigSubtitleExporting =>
      'हम आपका वीडियो तैयार कर रहे हैं ताकि हम काम को स्पष्ट रूप से समझ सकें।';

  @override
  String get aiGigSubtitleAnalysing =>
      'हम विवरण देख रहे हैं ताकि आपके गिग का वर्णन करना आसान हो।';

  @override
  String get aiGigOverlayUnderstanding => 'अपने कार्य को समझना...';

  @override
  String get aiGigOverlaySpottingDetails => 'स्पॉटिंग सेवा विवरण...';

  @override
  String get aiGigOverlayPreparingDraft =>
      'एक स्पष्ट गिग ड्राफ्ट तैयार किया जा रहा है...';

  @override
  String get aiGigOverlayCheckingContext =>
      'उपयोगी सेवा संदर्भ की जाँच की जा रही है...';

  @override
  String get aiAnalysisMayTakeMoments => 'इसमें कुछ क्षण लग सकते हैं।';

  @override
  String get aiGigTipTitle => 'युक्ति: स्पष्ट विवरण मदद करते हैं।';

  @override
  String get aiGigTipBody =>
      'हम एक शीर्षक, विवरण और उपयोगी सेवा जानकारी सुझाएंगे।';

  @override
  String get aiPostTitle => 'आपका पोस्ट तैयार हो रहा है';

  @override
  String get aiPostSubtitleExporting =>
      'हम स्मार्ट सुझावों के लिए आपका वीडियो तैयार कर रहे हैं।';

  @override
  String get aiPostSubtitleAnalysing =>
      'हम कैप्शन, विषय और ऑडियो विवरण सुझाने के लिए आपका वीडियो पढ़ रहे हैं।';

  @override
  String get aiPostOverlayReadingScene => 'दृश्य पढ़ रहा हूँ...';

  @override
  String get aiPostOverlayCaptionIdeas => 'कैप्शन विचार ढूंढे जा रहे हैं...';

  @override
  String get aiPostOverlayListeningSpeech => 'भाषण सुन रहा हूँ...';

  @override
  String get aiPostOverlayPickingTags => 'उपयोगी टैग चुनना...';

  @override
  String get aiPostTipTitle => 'युक्ति: बेहतर संदर्भ, बेहतर पोस्ट।';

  @override
  String get aiPostTipBody =>
      'हम कैप्शन विचारों, विषयों और भाषा संकेतों में मदद करेंगे।';

  @override
  String get backToEditorTitle => 'संपादक के पास वापस जाएँ?';

  @override
  String get backToEditorPreparingMessage =>
      'आपका वीडियो अभी भी तैयार किया जा रहा है. यदि आप अभी वापस जाते हैं, तो हम इस चरण को रोक देंगे और आपको पोस्ट करने से पहले वीडियो फिर से तैयार करना होगा।';

  @override
  String get backToEditorExportErrorMessage =>
      'वीडियो की तैयारी पूरी नहीं हुई. आप यहां रुक सकते हैं और पुनः प्रयास कर सकते हैं, या अपना वीडियो संपादित करने के लिए वापस जा सकते हैं।';

  @override
  String get backToEditorReadyMessage =>
      'आपका वीडियो पोस्ट करने के लिए तैयार है. वापस जाने पर यह तैयार संस्करण खारिज हो जाएगा, इसलिए आपको संपादन के बाद इसे फिर से तैयार करना होगा।';

  @override
  String get backToEditorNotReadyMessage =>
      'आपका वीडियो अभी तैयार नहीं है. वापस जाने पर आप संपादक के पास वापस आ जायेंगे और पोस्ट करने से पहले आपको इसे दोबारा तैयार करना होगा।';

  @override
  String get stayHere => 'यहाँ रहें';

  @override
  String get stopAndGoBack => 'रुको और वापस जाओ';

  @override
  String get keepEditingPost => 'पोस्ट का संपादन जारी रखें';

  @override
  String get couldNotStartKeepAppOpen =>
      'प्रारंभ नहीं हो सका. कृपया ऐप खुला रखें और पुनः प्रयास करें।';

  @override
  String get couldNotFinishPreparingVideoTryAgain =>
      'हम आपका वीडियो तैयार नहीं कर सके. कृपया पुन: प्रयास करें।';

  @override
  String get aiSuggestionsApplied =>
      'AI सुझाव लागू किये गये। आप पोस्ट करने से पहले सब कुछ संपादित कर सकते हैं.';

  @override
  String get aiPreparingGigPostSuggestions =>
      'AI इस अनुरोध के लिए सुझाव तैयार कर रहा है।';

  @override
  String get aiPreparingPostSuggestions =>
      'AI इस पोस्ट के लिए सुझाव तैयार कर रहा है।';

  @override
  String get aiAnalysed => 'AI का विश्लेषण किया गया';

  @override
  String get estimatedAmountLabel => 'अनुमानित राशि';

  @override
  String aiSuggestsAmount(String amount) {
    return 'AI $amount का सुझाव देता है';
  }

  @override
  String get chooseUrgency => 'तात्कालिकता चुनें';

  @override
  String get postAction => 'पोस्ट';

  @override
  String publicPostsCount(int count) {
    return '$count सार्वजनिक पोस्ट';
  }

  @override
  String couldNotResolveMentions(String mentions) {
    return 'हल नहीं किया जा सका: $mentions';
  }

  @override
  String mentionMaxCountError(int count) {
    return 'आप अधिकतम $count लोगों का उल्लेख कर सकते हैं.';
  }

  @override
  String get couldNotVerifyVideoLength =>
      'वीडियो की लंबाई सत्यापित नहीं की जा सकी. कृपया संपादक को पुनः खोलें और पुनः प्रयास करें।';

  @override
  String get changeCover => 'कवर बदलें';

  @override
  String get gigTitleHint => 'जैसे. रसोई सिंक प्रतिनिधिair';

  @override
  String get gigDescriptionHint => 'समस्या का संक्षेप में वर्णन करें';

  @override
  String get gigTimelineHint => 'जैसे. 2 दिन या 4 घंटे';

  @override
  String get cannotRemoveLastClip => 'अंतिम क्लिप पुनःmove नहीं किया जा सकता।';

  @override
  String get splitPlayheadInsideSegment =>
      'विभाजित करने के लिए चयनित खंड के अंदर Move प्लेहेड।';

  @override
  String get trimWithTimelineHandles =>
      'ट्रिम करने के लिए टाइमलाइन पर सफेद हैंडल का उपयोग करें।';

  @override
  String get splitComingSoon => 'विभाजन जल्द ही आ रहा है';

  @override
  String get reorderSingleClipUnavailable =>
      'एकल क्लिप के साथ पुनः क्रमित करना available नहीं है।';

  @override
  String get addVideoFirst => 'पहले एक वीडियो जोड़ें';

  @override
  String get preparing => 'तैयारी...';

  @override
  String get exitEditorTitle => 'संपादक से बाहर निकलें?';

  @override
  String get exit => 'बाहर निकलें';

  @override
  String get videoTooLongTitle => 'वीडियो बहुत लंबा है';

  @override
  String get maximumOverlayLimitReached => 'अधिकतम ओवरले सीमा पूरी हो गई';

  @override
  String get comingSoon => 'जल्द आ रहा है';

  @override
  String get videoEditorTypeSomethingHint => 'कुछ टाइप करें...';

  @override
  String get videoEditorTrimTitle => 'ट्रिम';

  @override
  String get videoEditorYourDeviceTitle => 'आपका उपकरण';

  @override
  String get apply => 'आवेदन करें';

  @override
  String get gigOfferReceivedTitle => 'गिग ऑफर प्राप्त हुआ';

  @override
  String get cancelGigReasonHint => 'कृपया यहां संक्षेप में अपना कारण बताएं...';

  @override
  String get typeMessageHint => 'message टाइप करें...';

  @override
  String get addCaptionHint => 'एक कैप्शन जोड़ें...';

  @override
  String failedToLoadVideoWithError(String error) {
    return 'Faiने वीडियो लोड करने का नेतृत्व किया: $error';
  }

  @override
  String get noMedia => 'कोई मीडिया नहीं';

  @override
  String get discardRecordingTitle => 'रिकॉर्डिंग छोड़ें?';

  @override
  String get discard => 'त्यागें';

  @override
  String failedToOpenFileWithError(String error) {
    return 'Faiने फ़ाइल खोलने का नेतृत्व किया: $error';
  }

  @override
  String get couldNotPrepareMedia =>
      'मीडिया तैयार नहीं कर सके. कृपया again आज़माएँ।';

  @override
  String failedToOpenGalleryWithError(String error) {
    return 'Faiने गैलरी खोलने का नेतृत्व किया: $error';
  }

  @override
  String uploadFailedWithError(String error) {
    return 'अपलोड करें failed: $error';
  }

  @override
  String get unsupportedMediaType => 'असमर्थित मीडिया प्रकार';

  @override
  String unsupportedFileTypeWithName(String fileName) {
    return 'असमर्थित फ़ाइल प्रकार: $fileName';
  }

  @override
  String get noGigContextForRating => 'रेटिंग के लिए कोई गिग संदर्भ नहीं मिला';

  @override
  String get confirmed => 'पुष्टि!';

  @override
  String failedToUpdateLikeWithError(String error) {
    return 'Faiने इस प्रकार अद्यतन किया: $error';
  }

  @override
  String failedToUpdateBookmarkWithError(String error) {
    return 'Faiने बुकमार्क अपडेट करने का नेतृत्व किया: $error';
  }

  @override
  String failedToPostCommentWithError(String error) {
    return 'Faiके कारण पोस्ट टिप्पणी आई: $error';
  }

  @override
  String failedToUpdateCommentWithError(String error) {
    return 'Faiने टिप्पणी अद्यतन करने का नेतृत्व किया: $error';
  }

  @override
  String failedToDeleteCommentWithError(String error) {
    return 'Faiने टिप्पणी हटाने का नेतृत्व किया: $error';
  }

  @override
  String get videoReportedThanks => 'वीडियो रिपोर्ट किया गया. धन्यवाद।';

  @override
  String get commentReportedThanks => 'टिप्पणी रिपोर्ट की गई. धन्यवाद।';

  @override
  String failedToFollowWithError(String error) {
    return 'Faiने अनुसरण किया: $error';
  }

  @override
  String failedToUnfollowWithError(String error) {
    return 'Faiने अनफ़ॉलो किया: $error';
  }

  @override
  String get errorNoImagePath => 'त्रुटि: कोई छवि पथ नहीं';

  @override
  String get addHashtagsLabel => 'हैशटैग जोड़ें';

  @override
  String get allReviews => 'सभी रिव्यू';

  @override
  String get deleteAccountCleanupBody =>
      'आपकी profile, पोस्ट, रिव्यू, messages और सहेजी गई गतिविधि छूट अवधि के बाद हटा दी जाएगी।';

  @override
  String get deleteAccountCleanupTitle => 'क्या डिलीट हो जाता है';

  @override
  String get deleteAccountConfirmationMessage =>
      'यह 30 दिन की छूट अवधि के बाद खाता हटाने का शेड्यूल करता है। आप उससे पहले रद्द कर सकते हैं.';

  @override
  String get deleteAccountGracePeriodBody =>
      'यदि आप वापस साइन इन करते हैं और विलोपन रद्द करते हैं तो अगले 30 दिनों के लिए आपका खाता बहाल किया जा सकता है।';

  @override
  String get deleteAccountGracePeriodTitle => '30 दिन की छूट अवधि';

  @override
  String get deleteAccountNewAccountBody =>
      'विलोपन समाप्त होने के बाद, आप उसी फ़ोन नंबर से एक नया ViHi खाता बना सकते हैं।';

  @override
  String get deleteAccountNewAccountTitle => 'फिर से शुरू';

  @override
  String get deleteAccountScheduling => 'हटाने का शेड्यूल किया जा रहा है...';

  @override
  String get deleteAccountSignInAgain =>
      'कृपया अपना खाता हटाने के लिए पुनः साइन इन करें।';

  @override
  String get deleteAccountStartError =>
      'खाता हटाना प्रारंभ करने में असमर्थ. कृपया पुन: प्रयास करें।';

  @override
  String get deleteAccountWarningBody =>
      'यह कार्रवाई छूट अवधि के बाद आपके खाते को हटा देगी. आप विलोपन पूरा होने से पहले उसे रद्द कर सकते हैं.';

  @override
  String get deleteAccountWarningTitle => 'हटाने से पहले';

  @override
  String get descriptionLabel => 'विवरण';

  @override
  String descriptionMaxLengthError(int maxLength) {
    return 'विवरण $maxLength वर्ण या उससे कम होना चाहिए.';
  }

  @override
  String get editGigPost => 'गिग संपादित करें';

  @override
  String get estimatedDurationLabel => 'अनुमानित अवधि';

  @override
  String get generatedWithAi => 'AI के साथ उत्पन्न हुआ';

  @override
  String get gigCurrencyCodeInvalid => 'इस गिग के लिए एक मुद्रा चुनें।';

  @override
  String get gigEstimatedAmountInvalid =>
      'इस गिग के लिए एक वैध अनुमानित राशि दर्ज करें।';

  @override
  String gigEstimatedDurationMaxLengthError(int maxLength) {
    return 'अनुमानित अवधि $maxLength वर्ण या उससे कम होनी चाहिए.';
  }

  @override
  String get gigTitleLabel => 'गिग शीर्षक';

  @override
  String gigTitleMaxLengthError(int maxLength) {
    return 'गिग शीर्षक $maxLength वर्ण या उससे कम होना चाहिए।';
  }

  @override
  String get gigTypeLabel => 'गिग प्रकार';

  @override
  String get gigTypeRequired => 'गिग प्रकार चुनें.';

  @override
  String get eventCategoryLabel => 'श्रेणी';

  @override
  String get eventCategoryMakeup => 'मेकअप';

  @override
  String get eventCategoryDecor => 'सजावट';

  @override
  String get eventCategoryRequired => 'अपने इवेंट के लिए एक श्रेणी चुनें।';

  @override
  String get eventTypeLabel => 'इवेंट का प्रकार';

  @override
  String get eventTypeHint => 'जैसे शादी, जन्मदिन, रिसेप्शन';

  @override
  String get eventDateLabel => 'इवेंट की तारीख';

  @override
  String get eventDateHint => 'तारीख चुनें';

  @override
  String get eventDateRequired => 'अपने इवेंट की तारीख चुनें।';

  @override
  String get budgetRangeLabel => 'बजट सीमा';

  @override
  String get budgetMinHint => 'न्यूनतम';

  @override
  String get budgetMaxHint => 'अधिकतम';

  @override
  String get budgetMinInvalid => '0 से अधिक एक वैध न्यूनतम बजट दर्ज करें।';

  @override
  String get budgetMaxInvalid =>
      'अधिकतम बजट न्यूनतम के बराबर या उससे अधिक होना चाहिए।';

  @override
  String hashtagMaxCountError(int maxCount) {
    return '$maxCount हैशटैग तक जोड़ें।';
  }

  @override
  String hashtagMaxLengthError(int maxLength) {
    return 'प्रत्येक हैशटैग में $maxLength अक्षर या उससे कम होना चाहिए।';
  }

  @override
  String get highPriority => 'उच्च प्राथमिकता';

  @override
  String get hybrid => 'हाइब्रिड';

  @override
  String get newGigPost => 'नया गिग';

  @override
  String get onsite => 'साइट पर';

  @override
  String phoneEnterDigitRange(int minLength, int maxLength) {
    return '$minLength-$maxLength अंक दर्ज करें';
  }

  @override
  String phoneEnterDigits(int count) {
    return '$count अंक दर्ज करें';
  }

  @override
  String get phoneEnterMobileNumber => 'अपना मोबाइल संख्या दर्ज करे';

  @override
  String get pleaseAddGigTitle => 'कृपया एक गिग शीर्षक जोड़ें।';

  @override
  String postDurationOverLimit(String duration) {
    return 'यह पोस्ट अवधि सीमा से अधिक $duration है।';
  }

  @override
  String get profileNoGigsDoneSubtitle => 'पूरा हुआ काम यहां दिखाई देगा।';

  @override
  String get profileNoGigsDoneTitle => 'अभी तक कोई गिग पूरा नहीं हुआ';

  @override
  String get profileNoGigsPostedSubtitle => 'आपके पोस्ट किए गिग यहाँ दिखेंगे।';

  @override
  String get profileNoGigsPostedTitle => 'अभी तक कोई गिग पोस्ट नहीं';

  @override
  String get profileNoSavedVideosSubtitle =>
      'आपके द्वारा सहेजे गए वीडियो यहां दिखाई देंगे.';

  @override
  String get profileNoSavedVideosTitle => 'अभी तक कोई सहेजा गया वीडियो नहीं';

  @override
  String get profileNoVideosSubtitle => 'इस profile के पोस्ट यहां दिखाई देंगे।';

  @override
  String get profileNoVideosTitle => 'अभी तक कोई वीडियो नहीं';

  @override
  String get ratingSummaryLoadError => 'रेटिंग सारांश लोड करने में असमर्थ.';

  @override
  String get recordOwnNarration => 'अपना स्वयं का कथन रिकॉर्ड करें';

  @override
  String get regular => 'नियमित';

  @override
  String get reviewDeleteFailed =>
      'रिव्यू को हटाया नहीं जा सका. कृपया पुन: प्रयास करें।';

  @override
  String get reviewDeleteMessage => 'यह रिव्यू स्थायी रूप से हटा दिया जाएगा.';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get signingOut => 'साइन आउट हो रहा है...';

  @override
  String get thisPost => 'यह पोस्ट';

  @override
  String get thisPostUpdate => 'यह पोस्ट अद्यतन';

  @override
  String usingLocation(String label) {
    return '$label का उपयोग करना';
  }

  @override
  String locationDetectAreaForContext(String contextLabel) {
    return 'हमें $contextLabel के लिए एक क्षेत्र का पता लगाने की आवश्यकता है।';
  }

  @override
  String get locatingYourArea => 'आपके क्षेत्र का पता लगाया जा रहा है...';

  @override
  String get addLocation => 'स्थान जोड़ना';

  @override
  String get detectedAreaOldHelper =>
      'पता चला क्षेत्र थोड़ा पुराना है। आप इसे मानचित्र पर रख सकते हैं या परिष्कृत कर सकते हैं.';

  @override
  String get locationBroadHelper =>
      'स्थान व्यापक हो सकता है. आप इस क्षेत्र को मानचित्र पर रख सकते हैं या परिष्कृत कर सकते हैं।';

  @override
  String get detectedAreaLabel => 'पता लगाया गया क्षेत्र';

  @override
  String get detectedAreaOldTitle => 'पता चला क्षेत्र थोड़ा पुराना है';

  @override
  String get locationMayBeBroadTitle => 'स्थान व्यापक हो सकता है';

  @override
  String detectedAreaOldMessage(String label) {
    return 'हमें $label मिला, लेकिन स्थान निर्धारण थोड़ा पुराना है। आप इसे मानचित्र पर रख सकते हैं या परिष्कृत कर सकते हैं.';
  }

  @override
  String approximateRadius(String radius) {
    return 'लगभग। $radius त्रिज्या';
  }

  @override
  String locationMayBeBroadMessage(String label) {
    return 'हमने $label का पता लगाया, लेकिन स्थान अभी भी थोड़ा विस्तृत है। आप इस क्षेत्र को मानचित्र पर रख सकते हैं या परिष्कृत कर सकते हैं।';
  }

  @override
  String get approximateLocationWarning =>
      'आपका फ़ोन वर्तमान में अनुमानित स्थान साझा कर रहा है, इसलिए यह क्षेत्र सामान्य से अधिक व्यापक हो सकता है।';

  @override
  String bestQuoteAmount(String amount) {
    return 'सर्वश्रेष्ठ क्वोट: $amount';
  }

  @override
  String completedGigsCount(int count) {
    return '$count गिग पूरा हुआ';
  }

  @override
  String get uploadFailed => 'अपलोड विफल रहा';

  @override
  String get confirmContinueMessage => 'क्या आप जारी रखना चाहते हैं?';

  @override
  String get notNow => 'अभी नहीं';

  @override
  String get cancelGigQuestion => 'आप यह गिग क्यों रद्द कर रहे हैं?';

  @override
  String get keepGig => 'गिग रखें';

  @override
  String get cancelGigOtherReason => 'अन्य कारण';

  @override
  String get cancelGigReasonResolved =>
      'समस्या हल हो गई / गिग की अब आवश्यकता नहीं है';

  @override
  String get cancelGigReasonProviderElsewhere => 'कहीं और एक सेवा प्रदाता मिला';

  @override
  String get cancelGigReasonProviderNotResponding =>
      'प्रदाता जवाब नहीं दे रहा है';

  @override
  String get cancelGigReasonProviderLate => 'प्रदाता देर से/विलंबित है';

  @override
  String get cancelGigReasonPlansChanged => 'योजनाओं में बदलाव';

  @override
  String get cancelGigReasonBudgetIssue => 'कीमत या बजट का मुद्दा';

  @override
  String get discardRecordingMessage =>
      'आपकी वर्तमान रिकॉर्डिंग हटा दी जाएगी और भेजी नहीं जाएगी.';

  @override
  String gigOfferReceivedMessage(String gigTitle, String budget) {
    return 'आपको \"$gigTitle\" के लिए गिग ऑफर प्राप्त हुआ है।\nबजट: $budget\n\nक्या आप यह प्रस्ताव स्वीकार करना चाहते हैं?';
  }

  @override
  String get exitEditorProcessingMessage =>
      'प्रसंस्करण प्रगति पर है. यदि आप अभी छोड़ते हैं, तो निर्यात रुक जाएगा और परिवर्तन खारिज कर दिए जाएंगे।';

  @override
  String get exitEditorDiscardMessage =>
      'यदि आप अभी छोड़ते हैं, तो आपके संपादक परिवर्तन खारिज कर दिए जाएंगे।';

  @override
  String videoTooLongMessage(int seconds) {
    return 'आपका वीडियो $seconds सेकंड से अधिक लंबा है। जारी रखने के लिए कृपया इसे ट्रिम करें।';
  }

  @override
  String get videoEditorDragHandlesSubtitle => 'टाइमलाइन पर हैंडल खींचें';

  @override
  String get textStylePresetNone => 'कोई नहीं';

  @override
  String get textStylePresetHardShadow => 'कठोर छाया';

  @override
  String get textStylePresetNeon => 'नियोन';

  @override
  String get textStylePresetShimmer => 'टिमटिमाना';

  @override
  String get textStylePresetHalo => 'हेलो';

  @override
  String get textStylePresetBlockOffset => 'ब्लॉक ऑफसेट';

  @override
  String get filterPresetNone => 'कोई नहीं';

  @override
  String get filterPresetVintage => 'विंटेज';

  @override
  String get filterPresetBlackAndWhite => 'B&W';

  @override
  String get filterPresetVivid => 'चमकदार';

  @override
  String get filterPresetWarm => 'वार्म';

  @override
  String get filterPresetCool => 'कूल';

  @override
  String get splashHeroTitle => 'कोई कार्य मिला?\nएक वीडियो शूट करें';

  @override
  String get splashStartupSlowTitle =>
      'ViHi को प्रारंभ होने में बहुत अधिक समय लग रहा है';

  @override
  String get splashStartupSlowMessage =>
      'अपने इंटरनेट कनेक्शन की जाँच करें और पुन: प्रयास करें। यदि यह अभी भी अटका हुआ है, तो ऐप को बंद करें और दोबारा खोलें।';

  @override
  String get closeApp => 'ऐप बंद करें';

  @override
  String get loading => 'लोड हो रहा है';

  @override
  String get chatUploadStartFailed =>
      'अपलोड प्रारंभ नहीं हो सका. कृपया ऐप खुला रखें और पुनः प्रयास करें।';

  @override
  String get chooseDocument => 'दस्तावेज़ चुनें';

  @override
  String get chooseFromFiles => 'फ़ाइलों में से चुनें';

  @override
  String get choosePhotoOrVideo => 'फ़ोटो या वीडियो चुनें';

  @override
  String get messageSendFailed => 'Message भेजने में विफल रहा';

  @override
  String get gigContextUnavailable => 'गिग संदर्भ अनुपलब्ध है';

  @override
  String get startConversation => 'एक बातचीत शुरू';

  @override
  String get unreadMessages => 'अपठित messages';

  @override
  String sendingMediaProgress(int current, int total) {
    return '$total का $current भेजा जा रहा है';
  }

  @override
  String get quickChatTitle => 'त्वरित चैट';

  @override
  String get quickChatReachedLocation => 'मैं स्थान पर पहुंच गया हूं';

  @override
  String get quickChatWhenShouldArrive => 'मुझे कब पहुंचना चाहिए?';

  @override
  String get quickChatShareExactAddress => 'कृपया सटीक पता साझा करें';

  @override
  String get quickChatCanYouFixSink => 'क्या आप मेरा सिंक ठीक कर सकते हैं?';

  @override
  String get quickChatCanYouComeTomorrow => 'क्या आप कल आ सकते हैं?';

  @override
  String get quickChatSimilarWorkBefore =>
      'क्या आपने पहले भी ऐसा ही काम किया है?';

  @override
  String get sendCurrentLocation => 'वर्तमान स्थान भेजें';

  @override
  String get scheduleTiming => 'समय निर्धारित करें';

  @override
  String get gigInProgress => 'गिग प्रगति पर है';

  @override
  String get gigStartPending => 'गिग प्रारंभ लंबित है';

  @override
  String get chatBannerDetailsUnavailable => 'विवरण उपलब्ध नहीं है';

  @override
  String get view => 'देखना';

  @override
  String get connectionRequestMessage =>
      'आप और यह उपयोगकर्ता प्लेटफ़ॉर्म पर किसी सक्रिय गिग के माध्यम से जुड़े नहीं हैं।';

  @override
  String get allow => 'अनुमति दें';

  @override
  String get scheduledArrival => 'अनुसूचित आगमन';

  @override
  String get yesConfirm => 'हाँ, पुष्टि करें';

  @override
  String get changeTime => 'समय परिवर्तन करें';

  @override
  String get selectDateTime => 'दिनांक और समय चुनें';

  @override
  String get scheduleDialogSubtitle => 'गिग के लिए उपयुक्त समय और तारीख चुनें';

  @override
  String get date => 'तारीख';

  @override
  String get time => 'समय';

  @override
  String get setScheduleAction => 'तय करना';

  @override
  String get openCamera => 'कैमरा खोलें';

  @override
  String get location => 'जगह';

  @override
  String get file => 'फ़ाइल';

  @override
  String get couldNotLoadConversations => 'बातचीत लोड नहीं की जा सकी';

  @override
  String get gigCreatedSuccessfully => 'अनुरोध सफलतापूर्वक पोस्ट किया गया।';

  @override
  String get gigCreationRetryFailed =>
      'गिग निर्माण का पुनः प्रयास करने में विफल।';

  @override
  String get unableToLoadSharedVideos =>
      'अधिक साझा किए गए वीडियो लोड करने में असमर्थ';

  @override
  String get sharedListSyncFailed => 'साझा सूची समन्वयन विफल';

  @override
  String get trendingHashtags => 'ट्रेंडिंग हैशटैग';

  @override
  String get trendingSearches => 'रुझान वाली खोजें';

  @override
  String get tryDifferentSearchTerm => 'कोई भिन्न खोज शब्द आज़माएँ.';

  @override
  String get useDeviceLocation => 'अपने डिवाइस स्थान का उपयोग करें';

  @override
  String get noNearbyPlacesFound => 'आस-पास कोई स्थान नहीं मिला';

  @override
  String get tryMovingMapOrSearchArea =>
      'मानचित्र को स्थानांतरित करने या किसी भिन्न क्षेत्र को खोजने का प्रयास करें।';

  @override
  String get selected => 'चयनित';

  @override
  String get googleMapsNotConfigured => 'Google Maps कॉन्फ़िगर नहीं है.';

  @override
  String get googleMapsConfigInstructions =>
      'Add a Google Maps API key and rebuild the app.\n\nAndroid: set GOOGLE_MAPS_ANDROID_API_KEY in .env or android/local.properties.\niOS: set GOOGLE_MAPS_IOS_API_KEY in .env or ios/Flutter/Secrets.xcconfig.';

  @override
  String get musicLibraryTitle => 'संगीत पुस्तकालय';

  @override
  String get useAction => 'उपयोग';

  @override
  String get mediaPickerNoAlbumsMessage =>
      'आपके डिवाइस के एल्बम यहां दिखाई देंगे.';

  @override
  String get textTool => 'मूलपाठ';

  @override
  String get editTool => 'संपादन करना';

  @override
  String get audioTool => 'ऑडियो';

  @override
  String get filterTool => 'फ़िल्टर';

  @override
  String get addClipsTool => 'क्लिप जोड़ें';

  @override
  String get close => 'बंद करना';

  @override
  String get quoteSentTitle => 'आपका क्वोट भेज दिया गया है!';

  @override
  String quoteSentMessage(String amount, String recipientName) {
    return 'इस गिग के लिए आपका $amount का क्वोट $recipientName को भेज दिया गया है।';
  }

  @override
  String get seePost => 'पोस्ट देखें';

  @override
  String get confirmYourQuote => 'अपने क्वोट की पुष्टि करें';

  @override
  String get quoteConfirmPrefix => 'क्या आप वाकई क्वोट सबमिट करना चाहते हैं?';

  @override
  String get quoteConfirmSuffix => 'इस गिग के लिए?';

  @override
  String get whatHappensNext => 'आगे क्या होता है?';

  @override
  String get reportReviewStep => 'हमारी टीम रिव्यू आपकी रिपोर्ट';

  @override
  String get reportActionStep => 'जरूरत पड़ने पर कार्रवाई की जाती है';

  @override
  String get linkNotFound => 'लिंक नहीं मिला';

  @override
  String get reviewSubmittedTitle => 'रिव्यू प्रस्तुत किया गया!';

  @override
  String get reviewSubmittedMessage =>
      'आपकी प्रतिक्रिया के लिए धन्यवाद. यह दूसरों को बेहतर चुनने में मदद करता है।';

  @override
  String get submittedStatus => 'प्रस्तुत किया गया';

  @override
  String get noPeopleFound => 'कोई लोग नहीं मिले';

  @override
  String get tryDifferentNameOrUsername =>
      'कोई भिन्न नाम या उपयोक्तानाम आज़माएँ.';

  @override
  String get accountDeletionPendingTitle => 'खाता हटाना लंबित है';

  @override
  String accountDeletionPendingMessage(String date) {
    return 'आपका खाता $date पर स्थायी विलोपन के लिए निर्धारित है। इस छूट अवधि के दौरान सामान्य ऐप एक्सेस रोक दिया जाता है।';
  }

  @override
  String get noBlockedAccounts => 'कोई अवरुद्ध खाता नहीं';

  @override
  String get noBlockedAccountsMessage =>
      'आपके द्वारा ब्लॉक किए गए खाते यहां दिखाई देंगे.';

  @override
  String get viewDetails => 'विवरण देखें';

  @override
  String get quotesPlacedEmptyMessage =>
      'आपने अभी तक कोई क्वोट नहीं डाला है. गिग का अन्वेषण करें और उद्धरण देना शुरू करें!';

  @override
  String chatWithUser(String userName) {
    return '$userName के साथ चैट';
  }

  @override
  String ratingsReviewsSummary(int totalRatings, int totalReviews) {
    return '$totalRatings रेटिंग और $totalReviews रिव्यू पर आधारित';
  }

  @override
  String get changeUsername => 'उपयोक्तानाम बदलें';

  @override
  String get usernameChangeLimitMessage =>
      'आप अपना उपयोगकर्ता नाम हर 30 दिनों में केवल एक बार बदल सकते हैं।';

  @override
  String nextUsernameChangeAllowed(String date) {
    return 'अगले परिवर्तन की अनुमति: $date';
  }

  @override
  String get profileNotFound => 'Profile नहीं मिला';

  @override
  String get quotesReceived => 'क्वोट प्राप्त हुआ';

  @override
  String get quotesPlaced => 'क्वोट रखा गया';

  @override
  String get noReceivedQuotesYet => 'अभी तक कोई क्वोट प्राप्त नहीं हुआ';

  @override
  String get quotesFromProfessionalsMessage =>
      'जब पेशेवर लोग आएंगे तो क्वोट उन्हें यहां दिखाई देगा।';

  @override
  String get unableToLoadGig => 'गिग लोड करने में असमर्थ';

  @override
  String get sortByNewest => 'क्रमबद्ध करें: नवीनतम';

  @override
  String get noActiveQuotesYet => 'अभी तक कोई सक्रिय क्वोट नहीं है';

  @override
  String get couldNotOpenEditor =>
      'संपादक नहीं खुल सका. कृपया फिर से एक वीडियो चुनें.';

  @override
  String get couldNotOpenPostDetails =>
      'पोस्ट विवरण नहीं खुल सका. कृपया पुन: प्रयास करें।';

  @override
  String reportReviewSubtitle(String reviewerName) {
    return 'हमें बताएं कि $reviewerName के रिव्यू के बारे में क्या गलत लगता है।';
  }

  @override
  String get addCommentHint => 'एक टिप्पणी जोड़ने...';

  @override
  String get startConversationFirstComment =>
      'पहली टिप्पणी छोड़कर बातचीत शुरू करें।';

  @override
  String get videoPlayerNoVideosTitle => 'अभी तक कोई वीडियो नहीं';

  @override
  String get videoPlayerNoVideosMessage =>
      'बाद में वापस जाँचें या लोगों का पोस्ट देखने के लिए उन्हें फ़ॉलो करें।';

  @override
  String get videoPlayerFeedLoadErrorTitle => 'feed लोड नहीं हो सका';

  @override
  String get findingMoreVideos => 'और अधिक वीडियो ढूंढ रहे हैं...';

  @override
  String postingToUser(String username) {
    return '@$username पर पोस्ट किया जा रहा है';
  }

  @override
  String get replaceVideo => 'video बदलें';

  @override
  String get trimBeforeAddingClip =>
      'दूसरी क्लिप जोड़ने से पहले 60s को ट्रिम करें।';

  @override
  String get videoLimitReachedAddClip =>
      'आप 60s सीमा तक पहुंच गए हैं। अन्य क्लिप जोड़ने के लिए ट्रिम करें या हटाएँ।';

  @override
  String get editClips => 'क्लिप संपादित करें';

  @override
  String get exploreAudio => 'ऑडियो का अन्वेषण करें';

  @override
  String get tapToBrowse => 'ब्राउज़ करने के लिए टैप करें';

  @override
  String get swipeUpToEdit => 'संपादित करने के लिए ऊपर की ओर स्वाइप करें';

  @override
  String get timelineTrimHint =>
      'ट्रिम करने के लिए ट्रैक पर टैप करें। ज़ूम करने के लिए पिंच करें.';

  @override
  String get editorTooltipPlay => 'चलाएं';

  @override
  String get editorTooltipPause => 'विराम दें';

  @override
  String get editorTooltipUndo => 'पूर्ववत करें';

  @override
  String get editorTooltipRedo => 'फिर से करें';

  @override
  String get editorTooltipClose => 'एडिटर बंद करें';

  @override
  String get editorTooltipCollapse => 'प्रीव्यू छोटा करें';

  @override
  String get editorTooltipExport => 'वीडियो एक्सपोर्ट करें';

  @override
  String get editorTooltipDelete => 'हटाएं';

  @override
  String get voiceoverTool => 'पार्श्व स्वर';

  @override
  String get dragToReorder => 'पुन: व्यवस्थित करने के लिए खींचें';

  @override
  String get addVoiceover => 'voiceover जोड़ें';

  @override
  String get addText => 'लेख जोड़ें';

  @override
  String get noVideo => 'कोई video नहीं';

  @override
  String get filtersTool => 'फिल्टर';

  @override
  String get browseRoyaltyFreeTracks => 'रॉयल्टी-मुक्त ट्रैक ब्राउज़ करें';

  @override
  String get recordVoiceover => 'रिकॉर्ड voiceover';

  @override
  String get pickFromDeviceGallery => 'डिवाइस गैलरी से चुनें';

  @override
  String get redo => 'फिर से करना';

  @override
  String get useRecording => 'रिकॉर्डिंग का प्रयोग करें';

  @override
  String get adjust => 'समायोजित करना';

  @override
  String get brightness => 'चमक';

  @override
  String get contrast => 'अंतर';

  @override
  String get addTool => 'जोड़ना';

  @override
  String get stickersTool => 'स्टिकर';

  @override
  String get reorderTool => 'पुन: व्यवस्थित करें';

  @override
  String get captionsTool => 'कैप्शन';

  @override
  String get drawTool => 'खींचना';

  @override
  String get adjustTool => 'समायोजित करना';

  @override
  String get linksTool => 'लिंक';

  @override
  String get delete => 'मिटाना';

  @override
  String get cropTool => 'काटना';

  @override
  String get splitTool => 'विभाजित करना';

  @override
  String get replaceTool => 'प्रतिस्थापित करें';

  @override
  String get currentLocationSection => 'वर्तमान स्थान';

  @override
  String get defaultAddress => 'डिफ़ॉल्ट पता';

  @override
  String get workRadiusSection => 'कार्य त्रिज्या';

  @override
  String get savedAddressesSection => 'सहेजे गए पते';

  @override
  String get addNew => 'नया जोड़ो';

  @override
  String get work => 'काम';

  @override
  String get accountSetupTitle => 'अपना अकाउंट सेट अप करें';

  @override
  String get accountSetupSubtitle =>
      'बस कुछ जानकारी, ताकि लोगों को पता रहे वे किससे बात कर रहे हैं।';

  @override
  String get accountSetupDisplayNameLabel => 'दिखने वाला नाम';

  @override
  String get accountSetupDisplayNameHint => 'आपका नाम';

  @override
  String get accountSetupDisplayNameHelper =>
      'यह आपके profile पर दिखेगा। आप इसे बाद में बदल सकते हैं।';

  @override
  String get accountSetupBirthdayLabel => 'जन्मदिन';

  @override
  String get accountSetupBirthdayHelper =>
      'आप ऐप इस्तेमाल करने के लिए पर्याप्त उम्र के हैं या नहीं, यह पुष्टि करने के लिए ViHi इसका उपयोग करता है।';

  @override
  String get accountSetupDisplayNameError =>
      'कृपया अपना दिखने वाला नाम दर्ज करें।';

  @override
  String get accountSetupUsernameError =>
      'यूज़रनेम नहीं बनाया जा सका। कृपया फिर कोशिश करें।';

  @override
  String get firstUseChoiceTitle => 'ViHi रोज़मर्रा की मदद आसान बनाता है';

  @override
  String get firstUseChoiceSubtitle =>
      'जो काम करवाना है उसका छोटा वीडियो पोस्ट करें, या आस-पास ऐसा काम खोजें जो आप कर सकते हैं।';

  @override
  String get firstUseGetHelpTitle => 'गिग पोस्ट करें';

  @override
  String get firstUseGetHelpBody =>
      'जो काम करवाना है उसे छोटे वीडियो में दिखाएँ। आस-पास के प्रो ऑफर भेज सकते हैं।';

  @override
  String get firstUseFindWorkTitle => 'आस-पास काम खोजें';

  @override
  String get firstUseFindWorkBody =>
      'आस-पास के वीडियो task देखें, क्वोट भेजें और काम पाएँ।';

  @override
  String get firstUseServiceAcRepair => 'AC रिपेयर';

  @override
  String get firstUseServiceHomeCleaning => 'घर की सफ़ाई';

  @override
  String get firstUseServiceWaterPurifier => 'वॉटर प्यूरीफायर';

  @override
  String get firstUseClientIntroTitle =>
      'जो काम करवाना है उसे दिखाएँ। ऑफर जल्दी पाएँ।';

  @override
  String get firstUseClientIntroBody =>
      'एक छोटा वीडियो रिकॉर्ड या अपलोड करें, ताकि आस-पास के प्रो task समझकर साफ़ जवाब दे सकें।';

  @override
  String get firstUseClientInfoTitle => 'आगे क्या होगा';

  @override
  String get firstUseClientInfoBody =>
      'पोस्ट करने से पहले जगह, जल्दी की ज़रूरत और बजट जैसी जानकारी जोड़ने में हम आपकी मदद करेंगे।';

  @override
  String get firstUseClientCta => 'मुझे ऐप दिखाएँ';

  @override
  String get firstUseProIntroTitle => 'आस-पास ऐसा काम खोजें जो आप कर सकते हैं';

  @override
  String get firstUseProIntroBody =>
      'स्थानीय वीडियो अनुरोध देखें, साफ़ क्वोट भेजें और मदद चाहने वाले लोगों से चैट करें।';

  @override
  String get firstUseProTrustTitle => 'जल्दी काम पाने के लिए भरोसा बनाएँ';

  @override
  String get firstUseProTrustBody =>
      'अपना profile पूरा करें और बाद में काम के वीडियो जोड़ें, ताकि लोग आपको चुन सकें।';

  @override
  String get firstUseProCta => 'अनुरोध देखें';

  @override
  String get acceptedChatSafetyTitle => 'काम शुरू होने से पहले';

  @override
  String get acceptedChatSafetyClientStep1Title =>
      'जिसे आपने रखा है उसे जाँचें';

  @override
  String get acceptedChatSafetyClientStep1Body =>
      'काम शुरू होने से पहले प्रो profile, क्वोट और चैट विवरण रिव्यू करें।';

  @override
  String get acceptedChatSafetyClientStep2Title =>
      'काम पूरा होने के बाद भुगतान करें';

  @override
  String get acceptedChatSafetyClientStep2Body =>
      'काम पूरा हो जाने और संतुष्ट होने के बाद ही पैसे भेजें।';

  @override
  String get acceptedChatSafetyClientStep3Title =>
      'संतुष्ट होने पर ही भुगतान करें';

  @override
  String get acceptedChatSafetyClientStep3Body =>
      'कभी भी एडवांस न दें। काम पूरा होने और भुगतान के बाद ही अपना कम्प्लीशन कोड बताएँ।';

  @override
  String get acceptedChatSafetyProStep1Title => 'काम का विवरण पक्का करें';

  @override
  String get acceptedChatSafetyProStep1Body =>
      'शुरू करने से पहले चैट में समय, जगह, काम का दायरा और कीमत पक्की करें।';

  @override
  String get acceptedChatSafetyProStep2Title => 'पहले काम पूरा करें';

  @override
  String get acceptedChatSafetyProStep2Body =>
      'काम हो जाने के बाद ही पूरा होने की पुष्टि माँगें।';

  @override
  String get acceptedChatSafetyProStep3Title => 'सब कुछ ViHi में ही रखें';

  @override
  String get acceptedChatSafetyProStep3Body =>
      'ViHi चैट का उपयोग करें, ताकि दोनों पक्ष काम को साफ़ तौर पर ट्रैक कर सकें।';

  @override
  String get acceptedChatSafetyGotIt => 'समझ गया';

  @override
  String get createPostHelpMeChoose => 'चुनने में मेरी मदद करें';

  @override
  String get createPostHelpTitle => 'मुझे कौन सा चुनना चाहिए?';

  @override
  String get createPostHelpShareVideoTitle => 'वीडियो साझा करें';

  @override
  String get createPostHelpShareVideoBody =>
      'अपडेट, काम के नमूने, टिप्स या सामान्य वीडियो के लिए इसका उपयोग करें। लोग देख सकते हैं, लाइक, कमेंट और शेयर कर सकते हैं।';

  @override
  String get createPostHelpShareVideoExamples =>
      'एक छोटी repair tip, काम का sample, पहले-बाद का वीडियो, या नियमित update।';

  @override
  String get createPostHelpRequestHelpTitle => 'अपना इवेंट अनुरोध पोस्ट करें';

  @override
  String get createPostHelpRequestHelpBody =>
      'जब आप कोई इवेंट प्लान कर रहे हों तब इसका उपयोग करें। आस-पास के प्रो क्वोट भेज सकते हैं, आपसे चैट कर सकते हैं, और आप चुन सकते हैं कि किसे बुक करना है।';

  @override
  String get createPostHelpRequestHelpExamples =>
      'शादी के लिए ब्राइडल मेकअप, जन्मदिन के लिए स्टेज सजावट, मेहंदी सेटअप, या कोई भी आयोजन जो आप प्लान कर रहे हैं।';

  @override
  String get createPostHelpExamplesLabel => 'उदाहरण';

  @override
  String get firstUseFeedClientNudgeTitle =>
      'task पोस्ट करने के लिए तैयार हैं?';

  @override
  String get firstUseFeedClientNudgeBody =>
      'छोटा वीडियो task पोस्ट करने के लिए प्लस पर टैप करें। आस-पास के प्रो ऑफर भेज सकते हैं।';

  @override
  String get firstUseFeedClientNudgeCta => 'task पोस्ट करें';

  @override
  String get firstUseFeedProNudgeTitle => 'feed से काम खोजें';

  @override
  String get firstUseFeedProNudgeBody =>
      'अनुरोध देखें, काम ठीक लगे तो क्वोट पर टैप करें, और भेजे गए क्वोट को My क्वोट से ट्रैक करें।';

  @override
  String firstUseCoachStepOf(int current, int total) {
    return '$total में से चरण $current';
  }

  @override
  String get firstUseCoachGotIt => 'समझ गया';

  @override
  String get firstUseCoachClientPostTitle => 'task पोस्ट करें';

  @override
  String get firstUseCoachClientPostBody =>
      'काम करवाना हो तो प्लस टैप करें। task पोस्ट करें चुनें और आस-पास के प्रो के लिए छोटा वीडियो शेयर करें।';

  @override
  String get firstUseCoachClientInboxTitle => 'जवाब देखें';

  @override
  String get firstUseCoachClientInboxBody =>
      'messages और स्वीकार किए गए काम की चैट यहां दिखाई देंगी।';

  @override
  String get firstUseCoachClientQuotesTitle => 'ऑफर की तुलना करें';

  @override
  String get firstUseCoachClientQuotesBody =>
      'अपने अनुरोधों पर आए ऑफर रिव्यू करने के लिए क्वोट खोलें।';

  @override
  String get firstUseCoachProQuoteTitle => 'क्वोट भेजें';

  @override
  String get firstUseCoachProQuoteBody =>
      'अगर अनुरोध आपके कौशल से मेल खाता है, तो अपना मूल्य और message भेजने के लिए क्वोट टैप करें।';

  @override
  String get firstUseCoachProLanguageTitle => 'भाषा सहायता इस्तेमाल करें';

  @override
  String get firstUseCoachProLanguageBody =>
      'अनुरोध को साफ समझने के लिए captions या मूल देखें इस्तेमाल करें।';

  @override
  String get firstUseCoachProInboxTitle => 'पोस्टर से चैट करें';

  @override
  String get firstUseCoachProInboxBody =>
      'जब कोई जवाब देता है या आपका क्वोट स्वीकार करता है, तो बातचीत यहां दिखाई देती है।';

  @override
  String get firstUseCoachProQuotesTitle => 'अपने क्वोट ट्रैक करें';

  @override
  String get firstUseCoachProQuotesBody =>
      'भेजे गए क्वोट, स्वीकार किए गए काम और follow-up देखने के लिए My क्वोट खोलें।';

  @override
  String get firstUseMediaPickerNudgeTitle => 'साफ़ वीडियो से शुरू करें';

  @override
  String get firstUseMediaPickerNudgeBody =>
      'समस्या रिकॉर्ड करें या ऐसा छोटा वीडियो चुनें जो दिखाता हो कि क्या करना है।';

  @override
  String get firstUsePostDetailsNudgeTitle => 'पोस्ट करने से पहले रिव्यू करें';

  @override
  String get firstUsePostDetailsNudgeBody =>
      'शीर्षक, विवरण, जगह, जल्दी की ज़रूरत और बजट जाँचें। लाइव होने से पहले आप कुछ भी संपादित कर सकते हैं।';

  @override
  String get firstUseInboxNudgeTitle => 'काम की चैट यहाँ रखें';

  @override
  String get firstUseInboxNudgeBody =>
      'सवाल, प्रस्ताव और स्वीकार किए गए काम इनबॉक्स में रहते हैं, ताकि दोनों पक्ष बातचीत को ट्रैक कर सकें।';

  @override
  String get firstUseQuotesNudgeTitle => 'प्रस्ताव और क्वोट ट्रैक करें';

  @override
  String get firstUseQuotesNudgeBody =>
      'अपने अनुरोधों पर आए प्रस्तावों की तुलना करने के लिए प्राप्त अनुभाग का उपयोग करें। भेजे गए क्वोट संभालने के लिए भेजे गए अनुभाग का उपयोग करें।';

  @override
  String get firstUseProfileTrustNudgeTitle => 'जल्दी भरोसा बनाएँ';

  @override
  String get firstUseProfileTrustNudgeBody =>
      'फ़ोटो, profile विवरण और काम के वीडियो जोड़ें, ताकि लोग आपको चुनने में भरोसा महसूस करें।';

  @override
  String get firstUseProfileTrustNudgeCta => 'profile संपादित करें';

  @override
  String get workflowActionRequestStart => 'काम शुरू करें';

  @override
  String get workflowActionApproveStart => 'शुरुआत को मंज़ूरी दें';

  @override
  String get workflowActionImFinished => 'काम पूरा हुआ';

  @override
  String get workflowActionPay => 'भुगतान करें';

  @override
  String workflowActionPayAmount(String amount) {
    return '$amount का भुगतान करें';
  }

  @override
  String get workflowActionLeaveReview => 'रिव्यू लिखें';

  @override
  String get workflowActionViewGig => 'गिग देखें';

  @override
  String get workflowActionDeclineQuote => 'क्वोट अस्वीकारें';

  @override
  String get workflowActionContinue => 'जारी रखें';

  @override
  String get workflowHeadlineQuoteAccepted => 'क्वोट स्वीकृत';

  @override
  String get workflowHeadlineHireConfirmed => 'हायर की पुष्टि हुई';

  @override
  String get workflowHeadlineStartRequested => 'शुरुआत का अनुरोध';

  @override
  String get workflowHeadlineInProgress => 'काम जारी है';

  @override
  String get workflowHeadlineWorkFinished => 'काम पूरा हुआ';

  @override
  String get workflowHeadlineCompleted => 'गिग पूर्ण हुआ';

  @override
  String get workflowHeadlineCancelled => 'गिग रद्द हुआ';

  @override
  String get workflowHeadlineCancellationRequested => 'रद्द करने का अनुरोध';

  @override
  String get workflowHeadlineSuperseded => 'दूसरे प्रो को हायर किया गया';

  @override
  String get workflowHeadlineUpdate => 'गिग अपडेट';

  @override
  String workflowBodyAwaitingHireClient(String name) {
    return 'आपने $name का क्वोट शॉर्टलिस्ट किया। चैट में विवरण पक्का करें, फिर हायर करें या अस्वीकारें।';
  }

  @override
  String workflowBodyAwaitingHirePro(String name) {
    return '$name ने आपका क्वोट स्वीकार किया। उनके हायर करने का इंतज़ार है।';
  }

  @override
  String workflowBodyAwaitingStartPro(String name) {
    return '$name ने आपको हायर किया। तैयार होने पर काम शुरू करें।';
  }

  @override
  String workflowBodyAwaitingStartClient(String name) {
    return '$name हायर हो गए हैं। उनके काम शुरू करने का इंतज़ार है।';
  }

  @override
  String workflowBodyStartApprovalClient(String name) {
    return '$name शुरू करने के लिए तैयार हैं। तैयार होने पर शुरुआत को मंज़ूरी दें।';
  }

  @override
  String workflowBodyStartApprovalPro(String name) {
    return 'शुरुआत का अनुरोध भेजा गया। $name की मंज़ूरी का इंतज़ार है।';
  }

  @override
  String workflowBodyInProgressPro(String name) {
    return '$name ने शुरुआत को मंज़ूरी दी। काम जाँच के लिए तैयार होने पर \'काम पूरा हुआ\' दबाएँ।';
  }

  @override
  String workflowBodyInProgressClient(String name) {
    return '$name ने काम शुरू कर दिया। पूरा होने पर वे आपको बताएँगे।';
  }

  @override
  String workflowBodyFinishedClient(String name) {
    return '$name का कहना है कि काम पूरा हो गया है। जाँच करें, फिर भुगतान करके गिग पूर्ण करें।';
  }

  @override
  String workflowBodyFinishedClientWithPrice(String name, String price) {
    return '$name का कहना है कि काम पूरा हो गया है। जाँच करें, फिर $price का भुगतान करके गिग पूर्ण करें।';
  }

  @override
  String workflowBodyFinishedPro(String name) {
    return '$name के काम जाँचकर गिग पूर्ण करने का इंतज़ार है।';
  }

  @override
  String get workflowBodyCompletedReview =>
      'गिग पूर्ण हो गया। तैयार होने पर रिव्यू लिखें।';

  @override
  String get workflowBodyCompleted => 'गिग पूर्ण हो गया।';

  @override
  String get workflowBodyCancelled => 'यह गिग रद्द कर दिया गया।';

  @override
  String get workflowBodyCancellationRequestedSelf =>
      'रद्द करने का अनुरोध भेजा गया। सपोर्ट की समीक्षा का इंतज़ार है।';

  @override
  String workflowBodyCancellationRequestedPeer(String name) {
    return '$name ने यह गिग रद्द करने का अनुरोध किया। सपोर्ट की समीक्षा का इंतज़ार है।';
  }

  @override
  String workflowBodySuperseded(String name) {
    return '$name ने इस गिग के लिए दूसरे प्रो को हायर किया।';
  }

  @override
  String get workflowBodyFallback => 'नवीनतम अपडेट के लिए गिग खोलें।';

  @override
  String workflowPriceQuote(String price) {
    return 'क्वोट कीमत: $price';
  }

  @override
  String workflowPriceFinal(String price) {
    return 'अंतिम कीमत: $price';
  }

  @override
  String workflowPriceYourQuote(String price) {
    return 'आपका क्वोट: $price';
  }

  @override
  String workflowPriceThisQuote(String price) {
    return 'यह क्वोट: $price';
  }

  @override
  String workflowPriceGeneric(String price) {
    return 'कीमत: $price';
  }

  @override
  String get workflowPeerFallbackName => 'वे';

  @override
  String workflowSnackbarHired(String name) {
    return '$name को हायर किया';
  }

  @override
  String get workflowSnackbarQuoteDeclined => 'क्वोट अस्वीकृत';

  @override
  String get workflowSnackbarStartRequested => 'शुरुआत का अनुरोध भेजा गया';

  @override
  String get workflowSnackbarStarted => 'गिग शुरू हुआ';

  @override
  String workflowSnackbarFinishRequested(String name) {
    return 'काम पूरा चिह्नित किया गया। $name का इंतज़ार है।';
  }

  @override
  String get workflowSnackbarUpdated => 'गिग अपडेट हुआ';

  @override
  String workflowPayConfirmTitle(String amount) {
    return '$amount का भुगतान करें?';
  }

  @override
  String workflowPayConfirmBody(String amount, String name) {
    return 'इससे $amount एस्क्रो से $name को जारी हो जाएंगे और बुकिंग पूरी हो जाएगी।';
  }

  @override
  String get escrowBookingTitle => 'इस बुकिंग को सुरक्षित करें';

  @override
  String escrowBookingSubtitle(String name) {
    return '$name की पुष्टि करने के लिए अभी एडवांस का भुगतान करें। यह एस्क्रो में सुरक्षित रखा जाता है।';
  }

  @override
  String get escrowBookingServiceRow => 'सेवा मूल्य';

  @override
  String get escrowBookingFeeRow => 'प्लेटफ़ॉर्म शुल्क';

  @override
  String get escrowBookingTotalRow => 'अभी देय कुल राशि';

  @override
  String escrowBookingProtection(String name) {
    return 'आपका पैसा ViHi के पास सुरक्षित रखा जाता है और काम पूरा होने के बाद ही $name को जारी किया जाता है।';
  }

  @override
  String escrowBookingPayCta(String amount) {
    return '$amount सुरक्षित रूप से भुगतान करें';
  }

  @override
  String get mockCheckoutTitle => 'सुरक्षित चेकआउट';

  @override
  String get mockCheckoutTestModeBanner => 'टेस्ट मोड — असली पैसा नहीं जाता';

  @override
  String get mockCheckoutAmountCaption => 'भुगतान करने की राशि';

  @override
  String mockCheckoutPayCta(String amount) {
    return '$amount भुगतान करें';
  }

  @override
  String get mockCheckoutCancel => 'भुगतान रद्द करें';

  @override
  String get escrowCheckoutCancelled =>
      'भुगतान रद्द हुआ — आपकी बुकिंग अभी पुष्टि नहीं हुई है।';

  @override
  String escrowAdvancePaid(String name) {
    return 'एडवांस का भुगतान हुआ — $name अब काम शुरू कर सकते हैं।';
  }

  @override
  String get workflowActionPayAdvance => 'एडवांस भुगतान करें';

  @override
  String workflowActionPayAdvanceAmount(String amount) {
    return 'एडवांस $amount भुगतान करें';
  }

  @override
  String get workflowActionRaiseDispute => 'समस्या रिपोर्ट करें';

  @override
  String get workflowSnackbarDisputeRaised =>
      'रिपोर्ट हो गई — हमारी टीम इसकी समीक्षा करेगी।';

  @override
  String get workflowDisputeTitle => 'समस्या रिपोर्ट करें';

  @override
  String workflowDisputeHint(String name) {
    return 'हमें बताएं कि $name के साथ क्या गलत हुआ। जब तक हम इसकी जांच करते हैं, आपका भुगतान एस्क्रो में सुरक्षित रहता है।';
  }

  @override
  String get workflowDisputeFieldHint => 'समस्या का वर्णन करें';

  @override
  String get workflowDisputeSubmit => 'रिपोर्ट सबमिट करें';

  @override
  String get workflowHeadlineAwaitingAdvance => 'पुष्टि के लिए भुगतान करें';

  @override
  String get workflowHeadlineDisputeRaised => 'समीक्षा के तहत';

  @override
  String workflowBodyAwaitingAdvanceClient(String name) {
    return '$name की पुष्टि करने और बुकिंग पक्की करने के लिए एडवांस का भुगतान करें।';
  }

  @override
  String workflowBodyAwaitingAdvanceClientWithPrice(String name, String price) {
    return '$name की पुष्टि करने और बुकिंग पक्की करने के लिए $price का भुगतान करें।';
  }

  @override
  String workflowBodyAwaitingAdvancePro(String name) {
    return '$name द्वारा एडवांस का भुगतान करके बुकिंग की पुष्टि करने का इंतज़ार है।';
  }

  @override
  String workflowBodyDisputeRaised(String name) {
    return 'हमारी टीम $name के साथ इस बुकिंग की समीक्षा कर रही है। समाधान होने तक आपका भुगतान एस्क्रो में रहता है।';
  }

  @override
  String get escrowChipPending => 'एडवांस लंबित';

  @override
  String get escrowChipHeld => 'एस्क्रो में';

  @override
  String get escrowChipReleasing => 'जारी हो रहा है';

  @override
  String get escrowChipPaidOut => 'भुगतान हो गया';

  @override
  String get escrowChipRefunded => 'रिफंड हो गया';

  @override
  String get escrowChipFailed => 'भुगतान विफल';

  @override
  String get categoryMakeup => 'मेकअप';

  @override
  String get categoryDecor => 'डेकोर';

  @override
  String get becomeProviderTitle => 'प्रोवाइडर बनें';

  @override
  String get becomeProviderSubtitle =>
      'इवेंट बुकिंग पाना शुरू करने के लिए अपनी प्रोवाइडर profile सेट करें। आप बाद में सब कुछ बदल सकते हैं।';

  @override
  String get becomeProviderCategoriesLabel => 'आप क्या सेवा देते हैं?';

  @override
  String get becomeProviderHeadlineLabel => 'आपकी हेडलाइन';

  @override
  String get becomeProviderHeadlineHint =>
      'जैसे ब्राइडल मेकअप आर्टिस्ट · 8 साल';

  @override
  String becomeProviderServiceAreaNote(String city) {
    return 'आपको $city में बुकिंग मिलेंगी।';
  }

  @override
  String get becomeProviderKycNote =>
      'आपका ViHi सत्यापन यहाँ भी मान्य है — कोई अतिरिक्त कागज़ी कार्रवाई नहीं।';

  @override
  String get becomeProviderCta => 'लाइव हो जाएँ';

  @override
  String get becomeProviderError =>
      'आपकी प्रोवाइडर profile सेट नहीं हो सकी। कृपया फिर कोशिश करें।';

  @override
  String get becomeProviderSuccess =>
      'आप लाइव हैं! अब क्लाइंट आपको ढूँढ और बुक कर सकते हैं।';

  @override
  String get modeSwitchSectionTitle => 'काम कर रहे हैं';

  @override
  String get modeSwitchSubtitle =>
      'सेवाएँ बुक करने और उन्हें देने के बीच स्विच करें।';

  @override
  String get modeClient => 'क्लाइंट';

  @override
  String get modeProvider => 'प्रोवाइडर';

  @override
  String get modeSwitchToClient => 'क्लाइंट व्यू';

  @override
  String get providerStatusLive => 'लाइव';

  @override
  String get providerStatusOnboarding => 'सेट हो रहा है';

  @override
  String get providerDashboardTitle => 'डैशबोर्ड';

  @override
  String providerDashboardGreeting(String name) {
    return 'नमस्ते $name 👋';
  }

  @override
  String get providerDashboardGreetingPlain => 'वापसी पर स्वागत है 👋';

  @override
  String get providerDashboardCompletedBookings => 'पूर्ण बुकिंग';

  @override
  String get providerDashboardCategories => 'सेवा श्रेणियाँ';

  @override
  String get providerDashboardYourWork => 'आपका काम';

  @override
  String get providerDashboardBrowseRequests => 'खुले अनुरोध';

  @override
  String get providerDashboardBrowseRequestsHint =>
      'क्वोट देने के लिए नए इवेंट ढूँढें';

  @override
  String get providerDashboardMyQuotes => 'मेरे क्वोट';

  @override
  String get providerDashboardMyQuotesHint => 'आपके भेजे गए क्वोट';

  @override
  String get providerDashboardMyJobs => 'मेरे काम';

  @override
  String get providerDashboardMyJobsHint => 'सक्रिय और पूर्ण बुकिंग';

  @override
  String get providerDashboardEditProfile => 'मेरी profile संपादित करें';

  @override
  String get providerDashboardEditProfileHint => 'हेडलाइन, फ़ोटो और विवरण';

  @override
  String get providerDashboardMyStorefront => 'मेरा स्टोरफ्रंट';

  @override
  String get providerDashboardMyStorefrontHint =>
      'अपना सार्वजनिक पेज देखें और शेयर करें';

  @override
  String get storefrontLoadError =>
      'यह स्टोरफ्रंट लोड नहीं हो सका। कृपया फिर कोशिश करें।';

  @override
  String get storefrontNotProvider =>
      'यह उपयोगकर्ता अभी सेवाएँ नहीं दे रहा है।';

  @override
  String storefrontReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिव्यू',
      one: '1 रिव्यू',
    );
    return '$_temp0';
  }

  @override
  String get storefrontPortfolio => 'पोर्टफोलियो';

  @override
  String get storefrontBookCta => 'इस प्रोवाइडर को बुक करें';

  @override
  String get categoryBrowseTitle => 'प्रोवाइडर ब्राउज़ करें';

  @override
  String get categoryBrowseSubtitle =>
      'अपने जश्न के लिए भरोसेमंद प्रोवाइडर ढूँढें।';

  @override
  String get clientAccountTitle => 'अकाउंट';

  @override
  String get clientAccountSubtitle => 'आपकी बुकिंग और सहेजे गए प्रोवाइडर';

  @override
  String get clientAccountBookings => 'मेरी बुकिंग';

  @override
  String get clientAccountSavedProviders => 'सहेजे गए प्रोवाइडर';

  @override
  String get clientAccountMyReviews => 'मेरे दिए गए रिव्यू';

  @override
  String get clientAccountEditProfile => 'profile संपादित करें';

  @override
  String get clientAccountMyStorefront => 'मेरा स्टोरफ्रंट';

  @override
  String get savedProvidersError =>
      'सहेजे गए प्रोवाइडर लोड नहीं हो सके। कृपया फिर कोशिश करें।';

  @override
  String get savedProvidersEmpty =>
      'आपने अभी तक कोई प्रोवाइडर नहीं सहेजा है। किसी स्टोरफ्रंट पर दिल पर टैप करके उसे यहाँ सहेजें।';

  @override
  String get untitledGig => 'बिना शीर्षक गिग';

  @override
  String get noDescriptionProvided => 'कोई विवरण नहीं दिया गया।';

  @override
  String get unableToLoadQuote => 'क्वोट लोड नहीं हो सका';

  @override
  String quotesReceivedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count क्वोट मिले',
      one: '1 क्वोट मिला',
    );
    return '$_temp0';
  }

  @override
  String get quoteActionShortlist => 'शॉर्टलिस्ट करें और चैट करें';

  @override
  String get declineQuoteConfirmTitle => 'यह क्वोट अस्वीकारें?';

  @override
  String get declineQuoteConfirmBody => 'इससे यह क्वोट बंद हो जाएगा।';

  @override
  String get hireConfirmSafetyNote =>
      'भुगतान केवल नकद में, काम पूरा होने के बाद करें। कभी भी एडवांस न दें।';

  @override
  String quoteRatingLabel(String rating) {
    return '$rating ★';
  }

  @override
  String workflowCompletionCodeLabel(String code) {
    return 'कम्प्लीशन कोड: $code';
  }

  @override
  String workflowCompletionCodeHint(String name) {
    return 'काम पूरा होने और भुगतान के बाद ही यह कोड $name को बताएँ।';
  }

  @override
  String get workflowActionEnterCode => 'कम्प्लीशन कोड डालें';

  @override
  String workflowEnterCodeHint(String name) {
    return 'काम जाँचने और भुगतान करने के बाद $name से 4 अंकों का कोड माँगें।';
  }

  @override
  String workflowEnterCodeError(String name) {
    return 'यह कोड सही नहीं है। $name से पूछकर फिर कोशिश करें।';
  }

  @override
  String get workflowEnterCodeLocked =>
      'बहुत बार गलत कोशिश हुई। यह गिग पूर्ण करने के लिए सपोर्ट से संपर्क करें।';

  @override
  String get workflowActionReportNotPaid => 'भुगतान न मिलने की रिपोर्ट करें';

  @override
  String get workflowNotPaidConfirmTitle => 'भुगतान न मिलने की रिपोर्ट करें?';

  @override
  String workflowNotPaidConfirmBody(String name) {
    return 'इसका उपयोग तभी करें जब काम पूरा हो गया हो लेकिन $name ने भुगतान न किया हो। सपोर्ट समीक्षा करेगा।';
  }

  @override
  String workflowBodyNotPaidPro(String name) {
    return 'आपने भुगतान न मिलने की रिपोर्ट की। सपोर्ट समीक्षा करेगा। $name अभी भी भुगतान करके कोड बताकर गिग पूर्ण कर सकते हैं।';
  }

  @override
  String workflowBodyNotPaidClient(String name) {
    return '$name ने बताया कि भुगतान नहीं मिला। नकद भुगतान करके अपना कम्प्लीशन कोड बताएँ, या सपोर्ट से संपर्क करें।';
  }

  @override
  String get workflowSnackbarNotPaidReported =>
      'रिपोर्ट भेजी गई। सपोर्ट समीक्षा करेगा।';

  @override
  String get gigPostBlockedUnpaid =>
      'आपके किसी गिग में भुगतान न मिलने की रिपोर्ट है। नया गिग पोस्ट करने से पहले उसे सुलझाएँ।';

  @override
  String get workflowActionProposePrice => 'नई कीमत प्रस्तावित करें';

  @override
  String get workflowActionAcceptPrice => 'नई कीमत स्वीकारें';

  @override
  String get workflowActionDeclinePrice => 'मौजूदा कीमत रखें';

  @override
  String get workflowProposePriceTitle => 'नई कीमत प्रस्तावित करें';

  @override
  String workflowProposePriceHint(String name) {
    return 'कीमत बदलने से पहले आप और $name दोनों की सहमति ज़रूरी है।';
  }

  @override
  String workflowProposedPriceLabel(String price) {
    return 'प्रस्तावित कीमत: $price';
  }

  @override
  String workflowProposedPricePendingYou(String name) {
    return 'आपकी प्रस्तावित कीमत पर $name के जवाब का इंतज़ार है।';
  }

  @override
  String workflowProposedPricePendingPeer(String name) {
    return '$name ने यह कीमत प्रस्तावित की। इसे स्वीकारें या मौजूदा कीमत रखें।';
  }

  @override
  String workflowAcceptPriceConfirmBody(String price) {
    return 'सहमत कीमत $price हो जाएगी। भुगतान केवल नकद में, काम पूरा होने के बाद करें।';
  }

  @override
  String get workflowSnackbarPriceProposed => 'नई कीमत मंज़ूरी के लिए भेजी गई';

  @override
  String get workflowSnackbarPriceAccepted => 'कीमत अपडेट हुई';

  @override
  String get workflowSnackbarPriceDeclined => 'मौजूदा कीमत रखी गई';

  @override
  String get workflowActionCancelPrice => 'कीमत बदलाव रद्द करें';

  @override
  String get workflowSnackbarPriceCancelled => 'कीमत बदलाव रद्द किया गया';

  @override
  String get workflowPriceEventProposedTitle => 'नई कीमत प्रस्तावित';

  @override
  String get workflowPriceEventAcceptedTitle => 'कीमत अपडेट हुई';

  @override
  String get workflowPriceEventDeclinedTitle => 'कीमत बदलाव अस्वीकार किया गया';

  @override
  String get workflowPriceEventCancelledTitle => 'कीमत बदलाव रद्द किया गया';

  @override
  String workflowPriceEventProposedBody(String name, String price) {
    return '$name ने इस गिग के लिए $price प्रस्तावित किया।';
  }

  @override
  String workflowPriceEventProposedBodyPlain(String name) {
    return '$name ने इस गिग के लिए नई कीमत प्रस्तावित की।';
  }

  @override
  String workflowPriceEventAcceptedBody(String price) {
    return 'तय कीमत अब $price है।';
  }

  @override
  String get workflowPriceEventAcceptedBodyPlain => 'नई कीमत स्वीकार कर ली गई।';

  @override
  String get workflowPriceEventDeclinedBody => 'मौजूदा कीमत बनी रहती है।';

  @override
  String get workflowPriceEventCancelledBody =>
      'कीमत बदलाव रद्द कर दिया गया — मौजूदा कीमत बनी रहती है।';

  @override
  String workflowFinishCodeHint(String name) {
    return '$name से उनके चैट में दिखाया गया पूर्णता कोड माँगें, फिर पूरा करने के लिए उसे दर्ज करें।';
  }

  @override
  String get workflowFinishCodeCooldown =>
      'बहुत बार ग़लत कोड। थोड़ा रुकें, फिर कोशिश करें।';

  @override
  String workflowFinishCodeError(String name) {
    return 'यह कोड मेल नहीं खाता। $name से जाँचें और फिर कोशिश करें।';
  }

  @override
  String get workflowPaySheetTitle => 'भुगतान दर्ज करें';

  @override
  String workflowPaySheetTitleAmount(String amount) {
    return '$amount भुगतान करें';
  }

  @override
  String workflowPaySheetSubtitle(String name) {
    return 'आपने $name को कैसे भुगतान किया? इससे गिग पूरा हो जाता है।';
  }

  @override
  String get workflowPayOnline => 'UPI / ऑनलाइन से भुगतान करें';

  @override
  String get workflowPayOnlineHint => 'UPI, कार्ड या वॉलेट से भुगतान किया';

  @override
  String get workflowPayCash => 'नकद भुगतान';

  @override
  String get workflowPayCashHint => 'व्यक्तिगत रूप से नकद भुगतान किया';

  @override
  String get workflowProofLabel => 'काम की तस्वीरें';

  @override
  String get chatOffPlatformWarning =>
      'अपनी सुरक्षा के लिए चैट और भुगतान ViHi में ही रखें। भुगतान केवल नकद में, काम पूरा होने के बाद करें — कभी एडवांस न दें।';

  @override
  String get reportReviewReasonExtortion =>
      'रिव्यू को धमकी या वसूली के लिए इस्तेमाल किया गया';

  @override
  String workflowProofHint(String name) {
    return 'पूरे हुए काम की 3 तक तस्वीरें जोड़ें (वैकल्पिक)। $name कोई समस्या बताएँ तो ये सपोर्ट के काम आती हैं।';
  }

  @override
  String get workflowProofAddPhotos => 'तस्वीरें जोड़ें';

  @override
  String get workflowProofUploadFailed =>
      'तस्वीरें अपलोड नहीं हो सकीं। फिर कोशिश करें, या उन्हें हटाकर बिना तस्वीरों के पूर्ण करें।';

  @override
  String get cancelBookingConfirmTitle => 'बुकिंग रद्द करें?';

  @override
  String get keepBookingAction => 'रहने दें';

  @override
  String get cancelBookingAction => 'बुकिंग रद्द करें';

  @override
  String get bookingScreenTitle => 'बुकिंग';

  @override
  String get reviewNoteHint => 'यह कैसा रहा बताएं (वैकल्पिक)';

  @override
  String get jobScreenTitle => 'काम';

  @override
  String get completionCodeHint => '0000';

  @override
  String get fromPriceLabel => 'से';

  @override
  String get cancelBookingPolicyBody =>
      'रद्दीकरण नीति के अनुसार आपका एस्क्रो भुगतान वापस कर दिया जाएगा।';
}
