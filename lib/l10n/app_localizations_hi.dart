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
  String get gigRadius => 'Gig Radius';

  @override
  String get showOnlyNearbyGigs => 'Show only nearby gigs';

  @override
  String get gigRadiusPreferenceSubtitle =>
      'Limits your job discovery to the immediate local area for faster travel.';

  @override
  String gigRadiusValue(int value) {
    return '$value km';
  }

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
  String get feedGigs => 'नौकरियां';

  @override
  String get quote => 'बोली लगाएं';

  @override
  String get errorGeneric => 'कुछ गलत हो गया। कृपया पुनः प्रयास करें।';

  @override
  String get errorNetwork => 'कनेक्शन त्रुटि। कृपया अपना इंटरनेट जांचें।';

  @override
  String get offlineBannerMessage =>
      'आप ऑफलाइन हैं। कुछ सुविधाएं सीमित हो सकती हैं।';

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
  String get gigHistory => 'नौकरी का इतिहास';

  @override
  String get quoteHistory => 'बोली का इतिहास';

  @override
  String get profilePosts => 'पोस्ट';

  @override
  String get profileFollowers => 'फॉलोअर';

  @override
  String get profileRatings => 'रेटिंग';

  @override
  String get profileGigsDone => 'नौकरियां पूरी';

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
  String get reject => 'अस्वीकार करें';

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
  String get createGigPost => 'नौकरी पोस्ट बनाएं';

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
  String get reportWhyPostTitle => 'आप इस पोस्ट की रिपोर्ट क्यों कर रहे हैं?';

  @override
  String get reportWhyPostSubtitle =>
      'आपकी रिपोर्ट अनाम है और Vihi को सुरक्षित रखने में मदद करती है।';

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
      'क्या आप वाकई इस उपयोगकर्ता को ब्लॉक करना चाहते हैं? आपको उनसे संदेश नहीं मिलेंगे।';

  @override
  String get chatSafetyActionError =>
      'Unable to complete this action right now.';

  @override
  String get chatSafetyStatusError =>
      'We couldn\'t verify the block status for this conversation.';

  @override
  String get chatDeleteChat => 'Delete chat';

  @override
  String get chatDeleteChatTitle => 'Delete this chat?';

  @override
  String get chatDeleteChatMessage =>
      'This conversation will be removed from your inbox.';

  @override
  String get chatDeleteChatSuccess => 'Chat deleted';

  @override
  String chatUnblockTitle(String username) {
    return 'Unblock $username?';
  }

  @override
  String get chatUnblockMessage => 'They will be able to message you again.';

  @override
  String get chatBlockedByPeerTitle => 'You can\'t message this account';

  @override
  String get chatBlockedByPeerMessage =>
      'This account has restricted this conversation.';

  @override
  String get chatBlockedByYouMessage =>
      'You blocked this account. Unblock them to send messages again.';

  @override
  String get chatBlockedSendMessageError =>
      'You can no longer send messages in this conversation.';

  @override
  String chatBlockSuccess(String username) {
    return '$username blocked';
  }

  @override
  String chatUnblockSuccess(String username) {
    return '$username unblocked';
  }

  @override
  String get block => 'ब्लॉक';

  @override
  String get shareProfile => 'प्रोफाइल साझा करें';

  @override
  String get profileTabVideos => 'वीडियो';

  @override
  String get profileTabGigsPosted => 'पोस्ट की गई नौकरियां';

  @override
  String get profileTabGigsDone => 'पूरी की गई नौकरियां';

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
  String get appUpdate => 'ऐप अपडेट';

  @override
  String get appStore => 'ऐप स्टोर';

  @override
  String get playStore => 'प्ले स्टोर';

  @override
  String get shorebird => 'शोरबर्ड';

  @override
  String get appUpdateInstalledVersion => 'वर्तमान संस्करण';

  @override
  String get appUpdateCheckAgain => 'फिर से जांचें';

  @override
  String appUpdateCheckAgainCountdown(int seconds) {
    return '$seconds सेकंड में फिर से जांचें';
  }

  @override
  String get appUpdateStatusNotChecked => 'अभी तक जांचा नहीं गया';

  @override
  String get appUpdateStatusUnsupported => 'उपलब्ध नहीं';

  @override
  String get appUpdateStatusChecking => 'अपडेट की जांच की जा रही है...';

  @override
  String get appUpdateStatusUpToDate => 'नवीनतम संस्करण';

  @override
  String get appUpdateStatusAvailable => 'अपडेट उपलब्ध';

  @override
  String get appUpdateStatusInProgress => 'अपडेट जारी है';

  @override
  String get appUpdateStatusDownloaded => 'पूरा करने के लिए तैयार';

  @override
  String get appUpdateStatusOpenStore => 'प्ले स्टोर में खोलें';

  @override
  String get appUpdateStatusError => 'अभी जांच नहीं हो सकी';

  @override
  String get appUpdateDownloadUpdate => 'अभी अपडेट करें';

  @override
  String get appUpdateRestartToInstall => 'पूरा करने के लिए पुनः प्रारंभ करें';

  @override
  String get appUpdateOpenPlayStore => 'प्ले स्टोर खोलें';

  @override
  String get appUpdateDownloadPatch => 'अभी अपडेट करें';

  @override
  String get appUpdateShorebirdOutdated => 'पैच उपलब्ध';

  @override
  String get appUpdateShorebirdRestartRequired => 'पुनः प्रारंभ आवश्यक';

  @override
  String get appUpdateShorebirdUnavailable => 'इस बिल्ड में उपलब्ध नहीं';

  @override
  String get appUpdateShorebirdBlockedByPlayStore =>
      'प्ले स्टोर अपडेट को प्राथमिकता मिलेगी';

  @override
  String get appUpdateIosTitle => 'अपडेट ऐप स्टोर के माध्यम से मिलते हैं';

  @override
  String get appUpdateIosPlaceholder =>
      'iPhone पर नए संस्करण इंस्टॉल करने के लिए ऐप स्टोर का उपयोग करें। यदि पहले से डाउनलोड किए गए अपडेट को पूरा करने के लिए पुनः प्रारंभ करना हो, तो आप उसे यहां से कर सकते हैं।';

  @override
  String get appUpdateCheckingMessage =>
      'हम जांच रहे हैं कि आपके ऐप के लिए नया संस्करण उपलब्ध है या नहीं।';

  @override
  String get appUpdateUpToDateMessage =>
      'आपके पास पहले से ही ऐप का नवीनतम उपलब्ध संस्करण है।';

  @override
  String get appUpdateAvailableMessageSimple =>
      'ऐप का नया संस्करण तैयार है। सब कुछ नवीनतम रखने के लिए अभी अपडेट करें।';

  @override
  String get appUpdateInProgressMessage =>
      'आपका अपडेट तैयार किया जा रहा है। पूरा होने तक ऐप खुला रखें।';

  @override
  String get appUpdateReadyMessage =>
      'अपडेट डाउनलोड हो चुका है। इंस्टॉलेशन पूरा करने के लिए ऐप को पुनः प्रारंभ करें।';

  @override
  String get appUpdateOpenStoreMessage =>
      'प्ले स्टोर से ऐप का नवीनतम संस्करण प्राप्त करें।';

  @override
  String get appUpdateUnsupportedBuildTitle =>
      'इस बिल्ड में अपडेट उपलब्ध नहीं हैं';

  @override
  String get appUpdateUnsupportedBuildMessage =>
      'इस डिवाइस पर ऐप का प्ले स्टोर संस्करण इंस्टॉल करें ताकि यहां अपडेट मिल सकें।';

  @override
  String get appUpdateErrorMessage =>
      'अभी अपडेट जांच पूरी नहीं हो सकी। कृपया कुछ देर बाद फिर से प्रयास करें।';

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
    return 'उपलब्ध संस्करण कोड: $code';
  }

  @override
  String appUpdateStalenessDays(int days) {
    return '$days दिन से उपलब्ध';
  }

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
  String get gigRibbonView => 'देखें';

  @override
  String get gigDetailsUrgent => 'जरूरी';

  @override
  String get gigDetailsGigCompleted => 'काम पूरा';

  @override
  String get gigDetailsGigInProgress => 'काम चल रहा है';

  @override
  String get gigDetailsEngineerArriving => 'इंजीनियर आ रहा है';

  @override
  String get gigDetailsGigStartPending => 'काम शुरू होने की प्रतीक्षा';

  @override
  String get gigDetailsCancelGig => 'काम रद्द करें';

  @override
  String get gigDetailsReject => 'अस्वीकार';

  @override
  String get gigDetailsStart => 'शुरू करें';

  @override
  String get gigDetailsHire => 'काम पर रखें';

  @override
  String get gigDetailsMarkAsDone => 'पूर्ण के रूप में चिह्नित करें';

  @override
  String get gigHistoryAll => 'सभी';

  @override
  String get gigHistoryThisMonth => 'इस महीने';

  @override
  String get gigHistoryCompleted => 'पूर्ण';

  @override
  String get gigHistoryEmpty => 'अभी तक कोई नौकरी नहीं।';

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
      'ये सेटिंग्स सिर्फ़ पुश नोटिफिकेशंस को प्रभावित करती हैं। इन-ऐप अलर्ट और चैट बैनर फिर भी दिखाई देंगे।';

  @override
  String get notificationsSystemAlerts => 'सिस्टम अलर्ट';

  @override
  String get notificationsSocialSection => 'सोशल';

  @override
  String get notificationsNewGigPostings => 'नई नौकरी पोस्टिंग्स';

  @override
  String get notificationsQuoteStatusUpdates => 'बोली स्थिति अपडेट';

  @override
  String get notificationsLikes => 'लाइक्स';

  @override
  String get notificationsFollows => 'फ़ॉलोज़';

  @override
  String get notificationsMessagesSection => 'संदेश';

  @override
  String get notificationsDirectMessages => 'प्रत्यक्ष संदेश';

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
      'हम कार्ड, UPI और वॉलेट के ज़रिए भुगतान स्वीकार करते हैं। सेटिंग्स में जाकर भुगतान के तरीके जोड़े या बदल सकते हैं।';

  @override
  String get helpSupportFaqQ3 => 'मैं अपना अकाउंट कैसे वेरिफाई करूं?';

  @override
  String get helpSupportFaqA3 =>
      'अपनी प्रोफ़ाइल पूरी करें और मोबाइल नंबर जोड़ें। पहचਾਨ सत्यापित करने के लिए हम आपको ओटीपी या लिंक भेज सकते हैं।';

  @override
  String get helpSupportFaqQ4 =>
      'क्या मैं नियुक्त की गई सेवा रद्द कर सकता/सकती हूँ?';

  @override
  String get helpSupportFaqA4 =>
      'हाँ। काम शुरू होने से पहले संबंधित जॉब या बिड विवरण खोलें और \"कैंसल\" पर टैप करें। रिफंड हमारी रद्दीकरण नीति के अनुसार दिए जाएँगे।';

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
  String get gigDetailsAccept => 'स्वीकार करें';

  @override
  String get gigQuoteUnavailable => 'बिड (अनुपलब्ध)';

  @override
  String get gigViewQuote => 'बिड देखें';

  @override
  String get gigQuoteAction => 'बिड';

  @override
  String get selectedDate => 'चुनी गई तारीख';

  @override
  String get myQuotesTitle => 'मेरी बोलियां';

  @override
  String get quotesFilterAll => 'सभी';

  @override
  String get quotesFilterHired => 'नियुक्त';

  @override
  String get quotesFilterPending => 'लंबित';

  @override
  String get quotesFilterRejected => 'अस्वीकृत';

  @override
  String get quotesNoQuotes => 'अभी तक कोई बोली नहीं।';

  @override
  String get quotesCancelConfirmTitle => 'क्या आप यह बोली रद्द करना चाहते हैं?';

  @override
  String get quotesCancelConfirmMessage =>
      'क्या आप वाकई इस बोली को रद्द करना चाहते हैं? इस क्रिया को बदला नहीं जा सकता।';

  @override
  String get quotesKeepQuote => 'बोली रखें';

  @override
  String get quotesConfirmCancel => 'निरस्त करने की पुष्टि करें';

  @override
  String get quotesCancelSuccess => 'बोली सफलतापूर्वक रद्द कर दी गई';

  @override
  String get quotesCancelError => 'बोली रद्द करने में विफल';

  @override
  String get quotesViewDetails => 'विवरण देखें';

  @override
  String get quotesCancelling => 'रद्द किया जा रहा है...';

  @override
  String get quotesCancelQuote => 'बोली रद्द करें';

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
  String get quoteDetailsYourAmount => 'आपकी बोली राशि';

  @override
  String get quoteDetailsGigDescription => 'कार्य का विवरण';

  @override
  String quoteDetailsSubmittedAt(String time) {
    return 'जमा किया गया $time';
  }

  @override
  String get quoteDetailsEmployer => 'नियोक्ता';

  @override
  String get quoteDetailsRejectedMessage =>
      'यह बोली नहीं चुनी गई। अन्य कार्यों का पता लगाएं और आवेदन करना जारी रखें।';

  @override
  String get quoteDetailsChatWithClient => 'ग्राहक के साथ चैट करें';

  @override
  String get gigDetailTitle => 'सूचना';

  @override
  String get quotesSectionTitle => 'बोलियां';

  @override
  String get couldNotLoadQuotes => 'बोलियां लोड नहीं हो सकीं';

  @override
  String get quoteAcceptedMessage => 'बोली स्वीकार कर ली गई';

  @override
  String get quoteRejectedMessage => 'बोली अस्वीकार कर दी गई';

  @override
  String get failedToAcceptQuote => 'बोली स्वीकार करने में विफल';

  @override
  String get failedToRejectQuote => 'बोली अस्वीकार करने में विफल';

  @override
  String get hiredSuccessMessage =>
      'नियुक्त! अब आप बातचीत में चैट कर सकते हैं।';

  @override
  String get failedToHire => 'नियुक्त करने में विफल';

  @override
  String get quoterLabel => 'बोली लगाने वाला';

  @override
  String get chatAction => 'चैट करें';

  @override
  String get gigNotFound => 'काम नहीं मिला';

  @override
  String gigQuoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बिड',
      one: '1 बिड',
    );
    return '$_temp0';
  }

  @override
  String get gigPostedByYou =>
      'आपने यह काम पोस्ट किया है। काम के विवरण से बिड देखें।';

  @override
  String get gigQuotedingClosed => 'इस काम के लिए बोली लगाना बंद है।';

  @override
  String quotesLeftToday(int count) {
    return 'आज शेष बिड: $count';
  }

  @override
  String get noQuotesLeftToday =>
      'आपके पास आज कोई बिड नहीं बची है। कल फिर प्रयास करें।';

  @override
  String get quoteAmountLabel => 'राशि (INR)';

  @override
  String get quotePitchLabel => 'पिच (वैकल्पिक)';

  @override
  String get submitQuoteAction => 'बिड जमा करें';

  @override
  String get enterValidAmount => 'एक मान्य राशि दर्ज करें';

  @override
  String get pitchTooLong => 'पिच बहुत लंबी है';

  @override
  String get quoteQueuedOffline => 'ऑनलाइन होने पर बिड लगाई जाएगी';

  @override
  String get quotePlacedSuccess => 'बिड सफलतापूर्वक लगाई गई';

  @override
  String get quoteSourceUnavailable =>
      'स्रोत वीडियो अनुपलब्ध है। यह काम अब बिड स्वीकार नहीं कर सकता।';

  @override
  String get quotePlaceError => 'बिड लगाने में विफल';

  @override
  String get quotesQuotaUnavailable => 'कोटा उपलब्ध नहीं है';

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
  String get gigLabel => 'नौकरी';

  @override
  String quoteCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बोलियां',
      one: '1 बोली',
    );
    return '$_temp0';
  }

  @override
  String get remoteLabel => 'Remote';

  @override
  String distanceAwayLabel(int km) {
    return '$km km away';
  }

  @override
  String get moreLabel => 'ज़्यादा';

  @override
  String get lessLabel => 'कम';

  @override
  String get editPostLabel => 'पोस्ट संपादित करें';

  @override
  String get deletePostLabel => 'हटाएं';

  @override
  String get deleteVideoTitle => 'वीडियो हटाएं';

  @override
  String get deleteVideoConfirmation =>
      'क्या आप वाकई इस वीडियो को हटाना चाहते हैं? यह क्रिया वापस नहीं ली जा सकती।';

  @override
  String get notInterestedInPost => 'इस पोस्ट में दिलचस्पी नहीं है';

  @override
  String get reportLabel => 'रिपोर्ट करें';

  @override
  String get interestedInPost => 'इस पोस्ट में दिलचस्पी है';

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
  String get smsLabel => 'एसएमएस';

  @override
  String get facebookLabel => 'फेसबुक';

  @override
  String get threadsLabel => 'थ्रेड्स';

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
      other: '$count जवाब देखें',
      one: '1 जवाब देखें',
    );
    return '$_temp0';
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
  String get alertsFilterQuotes => 'कोट';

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
  String get alertTitleNewMessage => 'नया मैसेज';

  @override
  String get alertTitleVideoReady => 'वीडियो तैयार है';

  @override
  String get alertTitleMilestone => 'उपलब्धि';

  @override
  String get alertTitleAlert => 'अलर्ट';

  @override
  String get alertTitleQuoteAlert => 'कोट अलर्ट';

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
    return '$actor ने एक कोट भेजा।';
  }

  @override
  String get alertQuoteSubtitleFallback => 'किसी ने एक कोट भेजा।';

  @override
  String get alertQuoteOutcomeAccepted => 'आपका कोट स्वीकार कर लिया गया।';

  @override
  String get alertQuoteOutcomeRejected => 'आपका कोट चयनित नहीं हुआ।';

  @override
  String get alertQuoteQuotaRefunded => 'आपका कोटा वापस कर दिया गया है।';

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
  String get alertTailSentAQuote => 'ने एक कोट भेजा।';

  @override
  String get alertTailSharedYourVideo => 'ने आपका वीडियो शेयर किया';

  @override
  String get alertQuoteAccepted => 'स्वीकृत';

  @override
  String get alertQuoteDenied => 'अस्वीकृत';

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
  String get alertActionProfile => 'प्रोफ़ाइल';

  @override
  String get alertActionDefault => 'कार्रवाई';

  @override
  String get alertActionMessage => 'संदेश';

  @override
  String get alertActionFollowBack => 'फ़ॉलो बैक';

  @override
  String get viewQuoteTitle => 'कोट देखें';

  @override
  String get viewQuoteSeeOriginal => 'मूल देखें';

  @override
  String get viewQuoteQuotedPrice => 'कोट की गई कीमत';

  @override
  String get viewQuoteWithdrawn => 'वापस लिया गया';

  @override
  String get chatUnknownUser => 'अज्ञात';

  @override
  String get chatPeerUnknown => 'चैट';

  @override
  String get chatPeerLoadFailed => 'प्रोफ़ाइल लोड नहीं हो सकी';

  @override
  String get chatPeerOnline => 'ऑनलाइन';

  @override
  String chatPeerLastSeen(String time) {
    return 'अंतिम बार देखा $time';
  }

  @override
  String get searchGigsPeopleOrServices => 'नौकरियां, लोग, या सेवाएं खोजें...';

  @override
  String get searchHintShort => 'Search';

  @override
  String get recentSearchesTitle => 'Recent';

  @override
  String get suggestionsTitle => 'Suggestions';

  @override
  String get continueTypingPrompt => 'Keep typing to see suggestions.';

  @override
  String get searchOverlayEmptyMessage => 'Search for jobs, people, or topics.';

  @override
  String get seeAllLabel => 'See all';

  @override
  String get searchActionLabel => 'Search';

  @override
  String get retryLabel => 'Retry';

  @override
  String get noResultsFoundLabel => 'No results found';

  @override
  String get videosTabLabel => 'Videos';

  @override
  String get peopleTabLabel => 'People';

  @override
  String get topicsTabLabel => 'Topics';

  @override
  String get urgentJobsTitle => 'Urgent Jobs';

  @override
  String get nearbyJobsTitle => 'Nearby Jobs';

  @override
  String get remoteHybridJobsTitle => 'Remote & Hybrid';

  @override
  String get discoverEmptyStateMessage =>
      'We couldn\'t find anything to show here yet.';

  @override
  String get discoverPeopleEmptyMessage => 'No people suggestions yet.';

  @override
  String get discoverTopicsEmptyMessage => 'No topic suggestions yet.';

  @override
  String get locationPermissionNeededTitle => 'Enable location for nearby jobs';

  @override
  String get locationPermissionNeededMessage =>
      'Turn on location access to unlock nearby on-site gigs and better local suggestions.';

  @override
  String get locationServiceOffTitle => 'Turn on location services';

  @override
  String get locationServiceOffMessage =>
      'Location services are off right now, so nearby job sections may be limited.';

  @override
  String kmAwayLabel(int count) {
    return '$count km away';
  }

  @override
  String postsCountLabel(String count) {
    return '$count posts';
  }

  @override
  String viewsCountLabel(String count) {
    return '$count views';
  }

  @override
  String likesCountLabel(String count) {
    return '$count likes';
  }

  @override
  String get tryAgain => 'Try Again';

  @override
  String get useCamera => 'Use Camera';

  @override
  String get useGallery => 'Use Gallery';

  @override
  String get photosTab => 'Photos';

  @override
  String get albumsTab => 'Albums';

  @override
  String get permissionNotificationPrimerMessage =>
      'Turn on notifications to stay on top of messages, quotes, and activity that matters to you.';

  @override
  String get permissionNotificationPrimerFooter =>
      'PRIVACY FIRST: YOU CAN CHANGE THIS ANYTIME IN SETTINGS.';

  @override
  String get permissionMicrophonePrimerMessage =>
      'Allow microphone access when you want to record voiceovers or capture video with sound.';

  @override
  String get permissionMicrophonePrimerFooter =>
      'PRIVACY FIRST: AUDIO IS ONLY CAPTURED WHEN YOU CHOOSE TO RECORD.';

  @override
  String get permissionPhotosPrimerMessage =>
      'Allow photo access to browse images and videos from your library when you want to share or update content.';

  @override
  String get permissionCameraPrimerMessage =>
      'Allow camera access to capture photos and videos in Vihi whenever you choose to create new content.';

  @override
  String get permissionLocationTitle => 'Location Access';

  @override
  String get permissionLocationPrimerMessage =>
      'Allow location access to tag posts, improve nearby matches, and power location-based features when you use them.';

  @override
  String get permissionMicrophoneBlockedTitle => 'Microphone Disabled';

  @override
  String get permissionMicrophoneBlockedMessage =>
      'Microphone access is disabled. Please enable it in Settings to record audio.';

  @override
  String get permissionMicrophoneRequired =>
      'Microphone access is required to record audio.';

  @override
  String get mediaPickerPermissionMessage =>
      'Allow photo access to browse images and videos from your library.';

  @override
  String get mediaPickerPermissionBlockedMessage =>
      'Photo access is turned off. Open Settings to continue browsing your library.';

  @override
  String get mediaPickerNoAlbumsFound => 'No albums found.';

  @override
  String get cameraScreenPermissionMessage =>
      'Allow camera access to capture photos and videos in Vihi.';

  @override
  String mediaPickerSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get mediaPickerHdLabel => 'HD';

  @override
  String get cameraModeVideo => 'VIDEO';

  @override
  String get cameraModePhoto => 'PHOTO';

  @override
  String get createPostLocationPermissionRequiredMessage =>
      'Location access is required to create posts and run AI analysis.';

  @override
  String get createPostInProgressMessage =>
      'Please wait for the current post to finish.';

  @override
  String get createPostDialogTitle => 'What would you like to\npost?';

  @override
  String get createPostNormalOptionTitle => 'Normal Post';

  @override
  String get createPostNormalOptionSubtitle => 'Share a regular video';

  @override
  String get createPostGigOptionTitle => 'Gig Post';

  @override
  String get createPostGigOptionSubtitle => 'Share the gig video';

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
  String get alertGenericSentAQuote => 'किसी ने एक कोट भेजा।';

  @override
  String get alertGenericSharedYourVideo => 'आपका वीडियो शेयर किया गया';

  @override
  String chatBlockTitle(String username) {
    return '$username को ब्लॉक करें?';
  }

  @override
  String get chatBlockDescription =>
      'वे अब आपको मैसेज, कॉल या चैट में आपकी प्रोफ़ाइल नहीं ढूंढ पाएंगे।';

  @override
  String get chatAlsoReportLabel => 'साथ में रिपोर्ट करें';

  @override
  String get chatAlsoReportMessage =>
      'रिपोर्ट भेजें ताकि हमारी टीम इस अकाउंट की समीक्षा कर सके।';

  @override
  String chatAlsoBlockLabel(String username) {
    return '$username को भी ब्लॉक करें';
  }

  @override
  String get chatAlsoBlockMessage =>
      'वे अब ViHi पर आपसे संपर्क नहीं कर पाएंगे।';

  @override
  String get chatReportAndBlock => 'रिपोर्ट करें और ब्लॉक करें';

  @override
  String get chatBlockRestrictedByWorkflow =>
      'जब तक आपके बीच सक्रिय हायर किया गया गिग है, आप इस यूज़र को ब्लॉक नहीं कर सकते।';
}
