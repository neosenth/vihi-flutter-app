// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appName => 'ViHi';

  @override
  String get continueButton => 'पुढे जा';

  @override
  String get cancel => 'रद्द करा';

  @override
  String get skip => 'वगळा';

  @override
  String get save => 'जतन करा';

  @override
  String get done => 'पूर्ण';

  @override
  String get next => 'पुढे';

  @override
  String get back => 'मागे';

  @override
  String get search => 'शोधा';

  @override
  String get home => 'होम';

  @override
  String get discover => 'Discover';

  @override
  String get retry => 'पुन्हा प्रयत्न करा';

  @override
  String get chooseLanguageTitle => 'तुमची भाषा\nनिवडा';

  @override
  String get chooseLanguageSubtitle =>
      'पुढील कार्यवाहीसाठी तुमची आवडती भाषा निवडा. यामुळे ॲपमधील माहिती अपडेट होईल.';

  @override
  String get searchLanguage => 'भाषा शोधा';

  @override
  String get phoneScreenTitle => 'तुमचा फोन नंबर\nटाका';

  @override
  String get phoneScreenSubtitle => 'आम्ही तुम्हाला एक सत्यापन पाठवू code';

  @override
  String get otpTitle => 'OTP प्रविष्ट करा';

  @override
  String get otpSubtitle => 'तुम्हाला तुमच्या फोनवर 6 अंकी code मिळाला असेल';

  @override
  String get resendCode => 'Code पुन्हा पाठवा';

  @override
  String resendCodeIn(int seconds) {
    return '${seconds}s मध्ये code पुन्हा पाठवा';
  }

  @override
  String get didNotReceiveCode => 'code प्राप्त झाले नाही?';

  @override
  String get splashTitle => 'ViHi मध्ये आपले स्वागत आहे';

  @override
  String get splashSubtitle => 'कनेक्ट व्हा, शेअर करा, प्रेरित करा';

  @override
  String get getStarted => 'सुरू करा';

  @override
  String get onboardingNameTitle => 'तुमचे नाव काय आहे?';

  @override
  String get onboardingNameSubtitle =>
      'तुमचे नाव जोडा जेणेकरून इतर तुम्हाला शोधू शकतील';

  @override
  String get firstName => 'पहिले नाव';

  @override
  String get lastName => 'आडनाव';

  @override
  String get onboardingDobTitle => 'तुमचा वाढदिवस कधी आहे?';

  @override
  String get onboardingDobSubtitle =>
      'ViHi तुमचा birthday वापरते तुम्ही 18+ आवश्यकता पूर्ण करत आहात याची पुष्टी करण्यासाठी आणि तुमचा अनुभव वैयक्तिकृत करण्यासाठी.';

  @override
  String get minimumAgeRequirement =>
      'ViHi वापरण्यासाठी तुमचे वय किमान १८ असणे आवश्यक आहे.';

  @override
  String get selectDate => 'तारीख निवडा';

  @override
  String get onboardingProfileTitle => 'तुमचे profile सेट करा';

  @override
  String get onboardingProfileSubtitle =>
      'तुमचे profile पूर्ण करण्यासाठी फोटो आणि वापरकर्तानाव जोडा';

  @override
  String get username => 'युजरनेम';

  @override
  String get usernameAvailable => 'वापरकर्तानाव available आहे';

  @override
  String get usernameTaken => 'युजरनेम आधीच घेतले आहे';

  @override
  String get addPhoto => 'फोटो जोडा';

  @override
  String get changePhoto => 'फोटो बदला';

  @override
  String get onboardingPermissionsTitle => 'परवानग्या सक्षम करा';

  @override
  String get onboardingPermissionsSubtitle =>
      'या परवानग्या आम्हाला अधिक चांगला अनुभव देण्यास मदत करतात';

  @override
  String get cameraPermission => 'कॅमेरा';

  @override
  String get cameraPermissionDesc => 'फोटो आणि व्हिडिओ घ्या';

  @override
  String get microphonePermission => 'मायक्रोफोन';

  @override
  String get microphonePermissionDesc => 'व्हिडिओसाठी ऑडिओ रेकॉर्ड करा';

  @override
  String get notificationPermission => 'सूचना';

  @override
  String get notificationPermissionDesc => 'ताज्या घडामोडींसह अपडेट राहा';

  @override
  String get allowAll => 'सर्व परवानगी द्या';

  @override
  String get onboardingFollowTitle => 'तुमच्या ओळखीचे लोक';

  @override
  String get onboardingFollowSubtitle =>
      'सुरू करण्यासाठी काही खात्यांना फॉलो करा';

  @override
  String get follow => 'फॉलो करा';

  @override
  String get following => 'फॉलो करत आहात';

  @override
  String get profileTitle => 'Profile';

  @override
  String get settings => 'सेटिंग्ज';

  @override
  String get gigRadius => 'गिग त्रिज्या';

  @override
  String get showOnlyNearbyGigs => 'फक्त जवळपास दर्शवा गिग';

  @override
  String get gigRadiusPreferenceSubtitle =>
      'जलद प्रवासासाठी तुमचा गिग शोध जवळच्या स्थानिक क्षेत्रापुरता मर्यादित करते.';

  @override
  String gigRadiusValue(int value) {
    return '$value किमी';
  }

  @override
  String get turnOnCaptions => 'कॅप्शन चालू करा';

  @override
  String get showCaptionsWhileWatchingVideos => 'व्हिडिओ पाहताना कॅप्शन दाखवा';

  @override
  String get captionSize => 'कॅप्शन आकार';

  @override
  String get captionSizeSmall => 'लहान';

  @override
  String get captionSizeDefault => 'डीफॉल्ट';

  @override
  String get captionSizeMedium => 'मध्यम';

  @override
  String get captionSizeLarge => 'मोठा';

  @override
  String get captionSizeExtraLarge => 'खूप मोठा';

  @override
  String get captionPreview => 'मथळा preview';

  @override
  String get captionsPreparingTitle => 'कॅप्शन तयार होत आहेत';

  @override
  String get captionsPreparingMessage =>
      'कॅप्शन तयार होताच पर्याय येथे दिसतील.';

  @override
  String get helpSupport => 'मदत आणि समर्थन';

  @override
  String get about => 'बद्दल';

  @override
  String get welcomeToVihi => 'ViHi मध्ये आपले स्वागत आहे!';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get logoutConfirmTitle => 'लॉग आउट';

  @override
  String get logoutConfirmMessage => 'तुम्ही खात्रीने लॉग आउट करू इच्छिता?';

  @override
  String get feedForYou => 'तुमच्यासाठी';

  @override
  String get feedFollowing => 'फॉलो करत आहात';

  @override
  String get feedGigs => 'गिग';

  @override
  String get quote => 'क्वोट';

  @override
  String get errorGeneric => 'काहीतरी चूक झाली. कृपया again करून पहा.';

  @override
  String get errorNetwork => 'कनेक्शन त्रुटी. कृपया तुमचे इंटरनेट तपासा.';

  @override
  String get offlineBannerMessage =>
      'तुम्ही ऑफलाइन आहात. काही वैशिष्ट्ये मर्यादित असू शकतात.';

  @override
  String get errorInvalidOtp => 'अवैध OTP. कृपया again करून पहा.';

  @override
  String get pageNotFound => 'पृष्ठ सापडले नाही';

  @override
  String get phoneNumber => 'फोन नंबर';

  @override
  String get or => 'किंवा';

  @override
  String get signWithGoogle => 'गुगलने साइन इन करा';

  @override
  String get wrongCodeTryAgain => 'चुकीचे Code, कृपया प्रयत्न करा again';

  @override
  String get failedToGetIdToken => 'Fai ने ID टोकन प्राप्त केले';

  @override
  String get phoneNumberNotSet => 'फोन नंबर सेट केलेला नाही';

  @override
  String get blockedAccounts => 'ब्लॉक केलेली खाती';

  @override
  String get unblock => 'अनब्लॉक करा';

  @override
  String get editProfile => 'संपादित करा Profile';

  @override
  String get fullName => 'पूर्ण नाव';

  @override
  String get gender => 'लिंग';

  @override
  String get bioAbout => 'बायो / बद्दल';

  @override
  String get phoneNo => 'फोन नं.';

  @override
  String get gigHistory => 'गिग इतिहास';

  @override
  String get quoteHistory => 'क्वोट इतिहास';

  @override
  String get profilePosts => 'पोस्ट';

  @override
  String get profileFollowers => 'फॉलोअर्स';

  @override
  String get profileRatings => 'रेटिंग';

  @override
  String get profileGigs => 'गिग';

  @override
  String get postUploadedSuccess => 'पोस्ट यशस्वीरित्या अपलोड केले!';

  @override
  String get videoFeedComingSoon => 'व्हिडिओ Feed लवकरच येत आहे';

  @override
  String get connectBackendToLoadVideos =>
      'व्हिडिओ लोड करण्यासाठी बॅकएंडशी कनेक्ट करा';

  @override
  String get addAudio => 'ऑडिओ जोडा';

  @override
  String get royaltyFreeMusic => 'रॉयल्टी फ्री संगीत';

  @override
  String get browseBuiltInLibrary => 'आमची लायब्ररी ब्राउझ करा';

  @override
  String get yourMusic => 'तुमचे संगीत';

  @override
  String get pickFromDevice => 'तुमच्या डिव्हाइसवरून निवडा';

  @override
  String get recordVoice => 'आवाज रेकॉर्ड करा';

  @override
  String get recordYourOwnNarration => 'तुमचे स्वतःचे कथन रेकॉर्ड करा';

  @override
  String get add => 'जोडा';

  @override
  String get segmentRemoved => 'खंड काढला गेला';

  @override
  String get segmentAdded => 'खंड जोडला गेला!';

  @override
  String get audioRemoved => 'ऑडिओ काढला गेला';

  @override
  String get exportError => 'एक्सपोर्ट त्रुटी';

  @override
  String get failedToRenderVideo => 'Fai व्हिडिओ रेंडर करण्यासाठी नेले';

  @override
  String get processingVideo => 'व्हिडिओ प्रक्रिया सुरू आहे...';

  @override
  String get exporting => 'एक्सपोर्ट सुरू आहे...';

  @override
  String get failedToDownloadMusic =>
      'Faiने संगीत डाउनलोड केले. again वापरून पहा.';

  @override
  String get libraryMusicApplied => 'लायब्ररी संगीत लागू केले';

  @override
  String get camera => 'कॅमेरा';

  @override
  String get gallery => 'गॅलरी';

  @override
  String get cameraAccess => 'कॅमेरा प्रवेश';

  @override
  String get photoLibraryAccess => 'फोटो लायब्ररी प्रवेश';

  @override
  String get cameraAccessMessage =>
      'ViHi तुमचा कॅमेरा वापरते जेणेकरून तुम्ही निवडता तेव्हा profile फोटो घेऊ शकता. हे इतरांना तुम्हाला ओळखण्यास मदत करते.';

  @override
  String get photoLibraryAccessMessage =>
      'ViHi तुमची फोटो लायब्ररी वापरते जेणेकरून तुम्ही निवडता तेव्हा तुम्ही profile फोटो निवडू शकता. हे इतरांना तुम्हाला ओळखण्यास मदत करते.';

  @override
  String get openSettings => 'सेटिंग्ज उघडा';

  @override
  String get cameraDisabled => 'कॅमेरा अक्षम';

  @override
  String get photosDisabled => 'फोटो अक्षम';

  @override
  String get cameraDisabledMessage =>
      'कॅमेरा प्रवेश अक्षम केला आहे. सेटिंग्ज उघडा, ViHi साठी कॅमेरा ला अनुमती द्या, नंतर फोटो घेण्यासाठी येथे परत या.';

  @override
  String get photosDisabledMessage =>
      'फोटो लायब्ररी प्रवेश अक्षम केला आहे. सेटिंग्ज उघडा, ViHi साठी फोटोंना अनुमती द्या, नंतर फोटो निवडण्यासाठी येथे परत या.';

  @override
  String get deny => 'नकार द्या';

  @override
  String get ok => 'ठोक';

  @override
  String get inbox => 'इनबॉक्स';

  @override
  String get searchInbox => 'इनबॉक्स शोधा...';

  @override
  String get inboxFilterAll => 'सर्व';

  @override
  String get inboxFilterUnread => 'न वाचलेले';

  @override
  String get inboxFilterGigs => 'गिग';

  @override
  String get inboxWorkflowQuoteAccepted => 'क्वोट स्वीकारले';

  @override
  String get inboxWorkflowHired => 'हायर केले';

  @override
  String get inboxWorkflowStartRequested => 'सुरू करण्याची विनंती केली';

  @override
  String get inboxWorkflowInProgress => 'प्रगतीत';

  @override
  String get inboxWorkflowCompletionRequested => 'पूर्ण करण्याची विनंती केली';

  @override
  String get inboxWorkflowReviewPending => 'रिव्ह्यू प्रलंबित';

  @override
  String get inboxWorkflowCancellationPending => 'रद्द करणे बाकी';

  @override
  String get inboxWorkflowGigUpdate => 'गिग अद्यतन';

  @override
  String inboxWorkflowActiveGigs(int count) {
    return '$count सक्रिय गिग';
  }

  @override
  String get typeAMessage => 'एक message टाइप करा...';

  @override
  String get messages => 'Messages';

  @override
  String get noChatsYet => 'अद्याप चॅट नाही';

  @override
  String get noChatsDescription =>
      'जेव्हा तुम्ही कोणाशी कनेक्ट व्हाल, तेव्हा तुमचे संभाषण येथे दिसेल.';

  @override
  String get accept => 'स्वीकारा';

  @override
  String get reject => 'नकारा';

  @override
  String get decline => 'नाकारा';

  @override
  String get connectionRequest => 'कनेक्शन विनंती';

  @override
  String get viewProfile => 'पहा Profile';

  @override
  String get hired => 'कामावर घेतले';

  @override
  String get confirmHiring => 'कामावर घेण्याची खात्री करा';

  @override
  String get confirmHiringTitle => 'तुम्ही कामावर घेणार आहात';

  @override
  String get addPost => 'पोस्ट जोडा';

  @override
  String get newPost => 'नवीन पोस्ट';

  @override
  String get createGigPost => 'गिग पोस्ट तयार करा';

  @override
  String get selectMedia => 'मीडिया निवडा';

  @override
  String get nextStep => 'पुढील';

  @override
  String get alerts => 'अलर्ट';

  @override
  String get noNotifications => 'अद्याप कोणतीही सूचना नाही';

  @override
  String get noNotificationsDescription =>
      'जेव्हा तुम्हाला सूचना मिळतील, तेव्हा त्या येथे दिसतील.';

  @override
  String get ratingsAndReviews => 'रेटिंग आणि रिव्ह्यू';

  @override
  String get notificationSettings => 'सूचना सेटिंग्ज';

  @override
  String get notification => 'सूचना';

  @override
  String get privacy => 'गोपनीयता';

  @override
  String get language => 'भाषा';

  @override
  String get locationSettings => 'स्थान सेटिंग्ज';

  @override
  String get clearCache => 'कॅशे साफ करा';

  @override
  String get cacheCleared => 'कॅशे साफ केला';

  @override
  String get reportProblem => 'समस्या कळवा';

  @override
  String get account => 'खाते';

  @override
  String get preferences => 'प्राधान्ये';

  @override
  String get support => 'समर्थन';

  @override
  String get developerSettingsSectionTitle => 'डेव्हलपर';

  @override
  String get restartOnboardingFlow => 'ऑनबोर्डिंग फ्लो पुन्हा सुरू करा';

  @override
  String get continueToChat => 'चॅट वर सुरू ठेवा';

  @override
  String get youAreHired => 'तुम्हाला कामावर घेतले आहे!';

  @override
  String get hiredExclamation => 'कामावर घेतले!';

  @override
  String youHaveBeenHiredBy(String name) {
    return 'तुम्हाला $name यांनी कामावर घेतले आहे!\nकामावर लागण्याची वेळ झाली आहे.';
  }

  @override
  String hiringOfConfirmed(String name) {
    return '$name यांना कामावर घेण्याची खात्री झाली आहे!\nमदत लवकरच पोहोचेल.';
  }

  @override
  String get yesHire => 'हो, कामावर घ्या';

  @override
  String get confirmHiringQuestion => 'कामावर घेण्याची खात्री आहे?';

  @override
  String areYouSureWantToHire(String name) {
    return 'तुम्ही खात्रीने $name यांना\nकामावर घेऊ इच्छिता?';
  }

  @override
  String get notificationsDisabled => 'सूचना अक्षम';

  @override
  String get notificationsDisabledMessage =>
      'सूचना अक्षम केल्या आहेत. सेटिंग्ज उघडा, ViHi साठी सूचनांना अनुमती द्या, नंतर अद्यतने प्राप्त करण्यासाठी येथे परत या.';

  @override
  String get notificationsDisabledInlineMessage =>
      'Turn them on for messages, क्वोट, and activity updates.';

  @override
  String get locationDisabled => 'स्थान अक्षम';

  @override
  String get locationDisabledMessage =>
      'स्थान प्रवेश अक्षम केला आहे. सेटिंग्ज उघडा, ViHi साठी स्थानास अनुमती द्या, नंतर हे वैशिष्ट्य वापरण्यासाठी येथे परत या.';

  @override
  String get reportUser => 'वापरकर्त्याची तक्रार करा';

  @override
  String get reportUserMessage =>
      'कृपया या वापरकर्त्याची तक्रार करण्याचे कारण निवडा.';

  @override
  String get report => 'तक्रार करा';

  @override
  String get reportWhyTitle => 'तुम्ही हे खाते का नोंदवत आहात?';

  @override
  String get reportWhySubtitle =>
      'तुमचा अहवाल निनावी आहे आणि ViHi सुरक्षित ठेवण्यास मदत करतो.';

  @override
  String get reportWhyPostTitle => 'तुम्ही याची तक्रार का करत आहात पोस्ट?';

  @override
  String get reportWhyPostSubtitle =>
      'तुमचा अहवाल निनावी आहे आणि ViHi सुरक्षित ठेवण्यास मदत करतो.';

  @override
  String get reportReasonFake => 'बनावट किंवा कोणाचीतरी नक्कल करणे';

  @override
  String get reportReasonScam => 'फसवणूक किंवा वंचनात्मक क्रियाकलाप';

  @override
  String get reportReasonMisleading => 'दिशाभूल करणारी सेवा देणाऱ्याची माहिती';

  @override
  String get reportReasonHarassment => 'छेडछाड किंवा अत्याचारी वर्तन';

  @override
  String get reportReasonSpam => 'स्पॅम खाते';

  @override
  String get reportReasonIllegal => 'बेकायदेशीर किंवा असुरक्षित सेवा देणे';

  @override
  String get reportReasonSuspicious => 'संशयास्पद क्रियाकलाप';

  @override
  String get reportReasonOther => 'इतर';

  @override
  String get reportOtherPlaceholder => 'तुमच्या नोंदीचे कारण येथे लिहा.';

  @override
  String get reportThanksTitle => 'तुमच्या अभिप्रायाबद्दल धन्यवाद';

  @override
  String get reportThanksMessage =>
      'आम्हाला कळवल्याबद्दल धन्यवाद. आमचा कार्यसंघ हे लवकरच रिव्ह्यू करेल. तुमचा अहवाल गोपनीय आहे.';

  @override
  String get reportThanksButton => 'होम';

  @override
  String get reportAndBlock => 'रिपोर्ट आणि ब्लॉक करा';

  @override
  String blockUsername(String username) {
    return 'ब्लॉक करा $username';
  }

  @override
  String get blockUser => 'वापरकर्त्याला ब्लॉक करा';

  @override
  String get blockUserMessage =>
      'तुमची खात्री आहे की तुम्ही या वापरकर्त्याला ब्लॉक करू इच्छिता? तुम्हाला यापुढे त्यांच्याकडून messages प्राप्त होणार नाही.';

  @override
  String get chatSafetyActionError => 'ही क्रिया सध्या पूर्ण करता येत नाही.';

  @override
  String get chatSafetyStatusError =>
      'या संभाषणाची ब्लॉक स्थिती पडताळता आली नाही.';

  @override
  String get chatDeleteChat => 'चॅट हटवा';

  @override
  String get chatDeleteChatTitle => 'हे चॅट हटवायचे?';

  @override
  String get chatDeleteChatMessage =>
      'हे संभाषण तुमच्या इनबॉक्समधून काढून टाकले जाईल.';

  @override
  String get chatDeleteChatSuccess => 'चॅट हटवले';

  @override
  String chatUnblockTitle(String username) {
    return '$username ला अनब्लॉक करायचे?';
  }

  @override
  String get chatUnblockMessage =>
      'ते तुम्हाला message again करण्यास सक्षम असतील.';

  @override
  String get chatBlockedByPeerTitle => 'तुम्ही हे खाते message करू शकत नाही';

  @override
  String get chatBlockedByPeerMessage =>
      'या खात्याने हे संभाषण मर्यादित केले आहे.';

  @override
  String get chatBlockedByYouMessage =>
      'तुम्ही हे खाते ब्लॉक केले आहे. messages again पाठवण्यासाठी त्यांना अनब्लॉक करा.';

  @override
  String get chatBlockedSendMessageError =>
      'आपण यापुढे या संभाषणात messages पाठवू शकत नाही.';

  @override
  String chatBlockSuccess(String username) {
    return '$username ब्लॉक केले';
  }

  @override
  String chatUnblockSuccess(String username) {
    return '$username अनब्लॉक केले';
  }

  @override
  String get block => 'ब्लॉक करा';

  @override
  String get shareProfile => 'शेअर करा profile';

  @override
  String get profileTabVideos => 'व्हिडिओ';

  @override
  String get profileTabGigsPosted => 'गिग Posted';

  @override
  String get profileTabGigsDone => 'गिग पूर्ण झाले';

  @override
  String get profileTabSaved => 'जतन केलेले';

  @override
  String get genderMale => 'पुरुष';

  @override
  String get genderFemale => 'स्त्री';

  @override
  String get genderOther => 'इतर';

  @override
  String get genderPreferNotToSay => 'सांगू इच्छित नाही';

  @override
  String get dateOfBirth => 'जन्मतारीख';

  @override
  String get country => 'देश';

  @override
  String get change => 'बदला';

  @override
  String nextUsernameChange(String date) {
    return 'पुढील बदल: $date';
  }

  @override
  String get tapAgainToExit => 'बाहेर पडण्यासाठी again वर टॅप करा';

  @override
  String get stopExportTitle => 'एक्सपोर्ट थांबवायचा?';

  @override
  String get backToEditorExportMessage =>
      'तुम्ही संपादकाकडे परत गेल्यास, वर्तमान निर्यात थांबवली जाईल आणि तुम्हाला again निर्यात करणे आवश्यक आहे. परत जायचे?';

  @override
  String get backExportGoBackMessage =>
      'तुम्ही परत गेल्यास, निर्यात थांबवली जाईल आणि तुम्हाला again निर्यात करणे आवश्यक आहे. सुरू ठेवायचे?';

  @override
  String get goBack => 'परत जा';

  @override
  String get stay => 'मुक्काम';

  @override
  String get select => 'निवडा';

  @override
  String get mediaPickerRecents => 'अलीकडील';

  @override
  String get mediaPickerPhotos => 'फोटो';

  @override
  String get mediaPickerVideos => 'व्हिडिओ';

  @override
  String get mediaPickerAllAlbums => 'सर्व अल्बम';

  @override
  String get mediaPickerSelectAlbum => 'अल्बम निवडा';

  @override
  String get updateReadyTitle => 'अपडेट तयार';

  @override
  String get updateReadyMessage =>
      'नवीनतम बदल लागू करण्यासाठी आता पुन्हा सुरू करा.';

  @override
  String get restartNow => 'आता पुन्हा सुरू करा';

  @override
  String get remindMeIn5Min => '५ मिनिटांनंतर आठवण करून द्या';

  @override
  String get updateAvailableTitle => 'available अद्यतनित करा';

  @override
  String get updateAvailableMessage =>
      'Play Store वर नवीन आवृत्ती available आहे. नवीनतम वैशिष्ट्ये मिळविण्यासाठी आता अद्यतनित करा.';

  @override
  String get update => 'अपडेट करा';

  @override
  String get appUpdate => 'अॅप अपडेट';

  @override
  String get appStore => 'App Store';

  @override
  String get playStore => 'Play Store';

  @override
  String get shorebird => 'शोरबर्ड';

  @override
  String get appUpdateInstalledVersion => 'सध्याची आवृत्ती';

  @override
  String get appUpdateCheckAgain => 'again तपासा';

  @override
  String appUpdateCheckAgainCountdown(int seconds) {
    return '${seconds}s मध्ये again तपासा';
  }

  @override
  String get appUpdateStatusNotChecked => 'अजून तपासलेले नाही';

  @override
  String get appUpdateStatusUnsupported => 'Unavailable';

  @override
  String get appUpdateStatusChecking => 'अपडेट तपासले जात आहे...';

  @override
  String get appUpdateStatusUpToDate => 'नवीनतम आवृत्ती';

  @override
  String get appUpdateStatusAvailable => 'available अद्यतनित करा';

  @override
  String get appUpdateStatusInProgress => 'अपडेट सुरू आहे';

  @override
  String get appUpdateStatusDownloaded => 'पूर्ण करण्यासाठी तयार';

  @override
  String get appUpdateStatusOpenStore => 'Play Store मध्ये उघडा';

  @override
  String get appUpdateStatusError => 'आत्ता तपासता आले नाही';

  @override
  String get appUpdateDownloadUpdate => 'आता अपडेट करा';

  @override
  String get appUpdateRestartToInstall => 'पूर्ण करण्यासाठी पुन्हा सुरू करा';

  @override
  String get appUpdateOpenPlayStore => 'उघडा Play Store';

  @override
  String get appUpdateDownloadPatch => 'आता अपडेट करा';

  @override
  String get appUpdateInstallNow => 'आता इंस्टॉल करा';

  @override
  String get appUpdateRequiredFromPlayStore => 'Play Store कडून आवश्यक';

  @override
  String get appUpdatePatchForCurrentVersion => 'सध्याच्या आवृत्तीसाठी पॅच';

  @override
  String get appUpdateShorebirdOutdated => 'पॅच available';

  @override
  String get appUpdateShorebirdRestartRequired => 'पुन्हा सुरू करणे आवश्यक आहे';

  @override
  String get appUpdateShorebirdUnavailable => 'या बिल्डमध्ये Unavailable';

  @override
  String get appUpdateShorebirdBlockedByPlayStore =>
      'Play Store अपडेटला प्राधान्य दिले जाते';

  @override
  String get appUpdateIosTitle => 'अद्यतने App Store द्वारे येतात';

  @override
  String get appUpdateIosPlaceholder =>
      'iPhone वर App Store वरून नवीन आवृत्त्या स्थापित करा. आधीपासून डाउनलोड केलेल्या अपडेटला रीस्टार्ट करण्याची आवश्यकता असल्यास, तुम्ही ते येथे पूर्ण करू शकता.';

  @override
  String get appUpdateCheckingMessage =>
      'तुमच्या ॲपसाठी नवीन आवृत्ती available आहे का ते आम्ही तपासत आहोत.';

  @override
  String get appUpdateUpToDateMessage =>
      'तुमच्याकडे आधीपासूनच ॲपची नवीनतम available आवृत्ती आहे.';

  @override
  String get appUpdateAvailableMessageSimple =>
      'अॅपची नवीन आवृत्ती तयार आहे. सर्वकाही अद्ययावत ठेवण्यासाठी आता अपडेट करा.';

  @override
  String get appUpdateStoreRequiredCardMessage =>
      'नवीन आवश्यक आवृत्ती Play Store मध्ये available आहे. ते आता स्थापित करा जेणेकरून स्टोअर रिलीझ नेहमी पॅचच्या पुढे राहतील.';

  @override
  String get appUpdateStoreInProgressCardMessage =>
      'आवश्यक Play Store अद्यतन आधीच प्रगतीपथावर आहे. ॲप पूर्ण होईपर्यंत ते उघडे ठेवा.';

  @override
  String get appUpdateStoreInstallReadyCardMessage =>
      'आवश्यक Play Store अद्यतन स्थापित करणे पूर्ण करण्यासाठी तयार आहे.';

  @override
  String get appUpdateInProgressMessage =>
      'तुमचे अपडेट तयार केले जात आहे. ते पूर्ण होईपर्यंत अॅप उघडे ठेवा.';

  @override
  String get appUpdateReadyMessage =>
      'अपडेट डाउनलोड झाले आहे. इन्स्टॉलेशन पूर्ण करण्यासाठी अॅप पुन्हा सुरू करा.';

  @override
  String get appUpdatePatchAvailableMessage =>
      'या डिव्हाइसवर आधीपासून स्थापित केलेल्या आवृत्तीसाठी पॅच available आहे.';

  @override
  String get appUpdatePatchReadyAutoRestartMessage =>
      'पॅच तयार आहे. आता रीस्टार्ट करा आणि अॅप आपोआप पुन्हा सुरू होईल.';

  @override
  String get appUpdateCloseAppToApply => 'लागू करण्यासाठी अॅप बंद करा';

  @override
  String get appUpdateReopenManuallyMessage =>
      'अपडेट डाउनलोड झाले आहे. ते लागू करण्यासाठी अॅप बंद करून पुन्हा उघडा.';

  @override
  String get appUpdateOpenStoreMessage =>
      'Play Store वरून नवीनतम आवृत्ती मिळवा.';

  @override
  String get appUpdateStoreRequiredTitle => 'Play Store कडून आवश्यक';

  @override
  String get appUpdateStoreRequiredMessage =>
      'या अॅपला योग्य अपडेट्स मिळत राहण्यासाठी नवीन स्टोअर आवृत्ती आवश्यक आहे. सुरू ठेवण्यासाठी Google Play मधून अपडेट करा.';

  @override
  String get appUpdateStoreInstallRequiredTitle =>
      'आवश्यक Play Store अपडेट पूर्ण करा';

  @override
  String get appUpdateStoreInstallRequiredMessage =>
      'आवश्यक Play Store अद्यतन स्थापित करण्यासाठी तयार आहे. ते आता स्थापित करणे पूर्ण करा जेणेकरून हे डिव्हाइस नवीनतम समर्थित आवृत्तीवर राहील.';

  @override
  String get appUpdateUnsupportedBuildTitle =>
      'या बिल्डमध्ये अपडेट्स available नाहीत';

  @override
  String get appUpdateUnsupportedBuildMessage =>
      'येथे अद्यतने प्राप्त करण्यासाठी या डिव्हाइसवर ॲपची Play Store आवृत्ती स्थापित करा.';

  @override
  String get appUpdateErrorMessage =>
      'आम्ही आत्ता अपडेट तपासणी पूर्ण करू शकलो नाही. कृपया एका क्षणात again करून पहा.';

  @override
  String appUpdateCurrentPatch(int number) {
    return 'सध्याचा पॅच: $number';
  }

  @override
  String appUpdateNextPatch(int number) {
    return 'डाउनलोड केलेला पॅच: $number';
  }

  @override
  String appUpdateAvailableVersionCode(int code) {
    return 'Avaiयोग्य आवृत्ती code: $code';
  }

  @override
  String appUpdateStalenessDays(int days) {
    return 'Avaiयोग्य $days दिवसांसाठी';
  }

  @override
  String get shareWith => 'सह शेअर करा';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get whatsappStatus => 'WhatsApp स्टेटस';

  @override
  String get snapchat => 'स्नॅपchat';

  @override
  String get copyLink => 'लिंक कॉपी करा';

  @override
  String get share => 'शेअर करा';

  @override
  String get send => 'पाठवा';

  @override
  String get writeAMessageHint => 'message लिहा…';

  @override
  String get linkCopied => 'लिंक क्लिपबोर्डवर कॉपी झाला';

  @override
  String get gigRibbonView => 'पहा';

  @override
  String get gigDetailsUrgent => 'तातडीचे';

  @override
  String get gigDetailsGigCompleted => 'गिग पूर्ण झाले';

  @override
  String get gigDetailsCancelGig => 'गिग रद्द करा';

  @override
  String get gigDetailsReject => 'नकार';

  @override
  String get gigDetailsHire => 'नियुक्त करा';

  @override
  String get gigHistoryAll => 'सर्व';

  @override
  String get gigHistoryThisMonth => 'या महिन्यात';

  @override
  String get gigHistoryCompleted => 'पूर्ण झाले';

  @override
  String get gigHistoryEmpty => 'अद्याप गिग नाही.';

  @override
  String get quoteHistoryAll => 'सर्व';

  @override
  String get quoteHistoryHired => 'नियुक्त';

  @override
  String get quoteHistoryPending => 'प्रलंबित';

  @override
  String get quoteHistoryRejected => 'नाकारले';

  @override
  String get notificationsTitle => 'सूचना';

  @override
  String get notificationsPauseAllTitle => 'सर्व थांबवा';

  @override
  String get notificationsPauseAllSubtitle => 'सर्व सूचना तात्पुरत्या थांबवा';

  @override
  String get notificationsPushOnlyInfo =>
      'या सेटिंग्ज केवळ पुश सूचनांना प्रभावित करतात. ॲप-मधील सूचना आणि चॅट बॅनर अजूनही दिसतील.';

  @override
  String get notificationsSystemAlerts => 'सिस्टम अलर्ट्स';

  @override
  String get notificationsSocialSection => 'सोशल';

  @override
  String get notificationsNewGigPostings => 'नवीन गिग';

  @override
  String get notificationsQuoteStatusUpdates => 'क्वोट स्थिती अद्यतने';

  @override
  String get notificationsLikes => 'लाईक्स';

  @override
  String get notificationsFollows => 'फॉलोज';

  @override
  String get notificationsMessagesSection => 'Messages';

  @override
  String get notificationsDirectMessages => 'थेट Messages';

  @override
  String get notificationsComments => 'टिप्पण्या';

  @override
  String get notificationsMentions => 'उल्लेख';

  @override
  String get notificationsReplies => 'उत्तरे';

  @override
  String get notificationsVideoSection => 'व्हिडिओ';

  @override
  String get notificationsVideoUpdates => 'व्हिडिओ अपडेट्स';

  @override
  String get notificationsPromotionSection => 'प्रमोशन';

  @override
  String get notificationsPersonalizedOffers => 'व्यक्तिगत ऑफर्स';

  @override
  String get notificationsNewsletter => 'न्यूजलेटर';

  @override
  String get contactSupportIntro =>
      'खाली आम्हाला संपर्क करा किंवा समस्या नोंदवा. आमची टीम शक्य तितक्या लवकर तुमच्याशी संपर्क करेल.';

  @override
  String get contactSupportSectionCustomerSupport => 'कस्टमर सपोर्ट';

  @override
  String get contactSupportEmailLabel => 'Email पत्ता';

  @override
  String get contactSupportEmailValue => 'hello@neosenth.com';

  @override
  String get contactSupportReportProblemSubtitle =>
      'येथे एक समस्या किंवा तांत्रिक complaint सबमिट करा';

  @override
  String get helpSupportSectionContactUs => 'आमच्याशी संपर्क करा';

  @override
  String get helpSupportSectionFaq => 'वारंवार विचारले जाणारे प्रश्न';

  @override
  String get helpSupportContactSupportButton => 'सपोर्टशी संपर्क करा';

  @override
  String get helpSupportFaqQ1 => 'पोस्ट a गिग कसे करावे?';

  @override
  String get helpSupportFaqA1 =>
      'Feed टॅबवर जा आणि + बटण टॅप करा किंवा गिग विभाग उघडा आणि \"पोस्ट a गिग\" वर टॅप करा. details भरा आणि प्रकाशित करा.';

  @override
  String get helpSupportFaqQ2 => 'कोणते पेमेंट पद्धती समर्थित आहेत?';

  @override
  String get helpSupportFaqA2 =>
      'आम्ही कार्ड, UPI आणि डिजिटल वॉलेटद्वारे पेमेंट स्वीकारतो. सेटिंग्जमधून पेमेंट पद्धती जोडू किंवा बदलू शकता.';

  @override
  String get helpSupportFaqQ3 => 'मी माझे खाते कसे व्हेरिफाय करावे?';

  @override
  String get helpSupportFaqA3 =>
      'तुमचे profile पूर्ण करा आणि फोन नंबर जोडा. आम्ही एक पडताळणी code किंवा तुमची ओळख सत्यापित करण्यासाठी लिंक पाठवू शकतो.';

  @override
  String get helpSupportFaqQ4 => 'मी हायर केलेली सेवा रद्द करू शकतो/शकते का?';

  @override
  String get helpSupportFaqA4 =>
      'होय. गिग किंवा क्वोट details उघडा आणि काम सुरू होण्यापूर्वी \"रद्द करा\" वापरा. परतावा आमच्या रद्द करण्याच्या धोरणाचे पालन करतात.';

  @override
  String get reportProblemIssueTitleLabel => 'इश्यू टायटल';

  @override
  String get reportProblemIssueTitleHint =>
      'उदा. गिग व्हिडिओ अपलोड करण्यात अक्षम';

  @override
  String get reportProblemDescriptionLabel => 'वर्णन';

  @override
  String get reportProblemDescriptionHint => 'तुमची समस्या येथे लिहा';

  @override
  String get reportProblemSupportingText => 'सपोर्टिंग टेक्स्ट';

  @override
  String get reportProblemUploadProofLabel => 'प्रूफ अपलोड करा';

  @override
  String get reportProblemUploadButtonTitle => 'इमेजेस किंवा व्हिडिओ जोडा';

  @override
  String get reportProblemUploadMoreButtonTitle =>
      'आणखी इमेज किंवा व्हिडिओ जोडा';

  @override
  String reportProblemAttachmentsSelected(int current, int max) {
    return '$current/$max निवडले';
  }

  @override
  String get reportProblemVideoAttachment => 'व्हिडिओ अटॅचमेंट';

  @override
  String get reportProblemImageAttachment => 'इमेज अटॅचमेंट';

  @override
  String get reportProblemUploadButtonSubtitle =>
      'जास्तीत जास्त 3 फायली (प्रत्येकी 100MB पर्यंत)';

  @override
  String get reportProblemSubmitButton => 'सबमिट';

  @override
  String get customerReviews => 'ग्राहक रिव्ह्यू';

  @override
  String get gigDetailsAccept => 'स्वीकारा';

  @override
  String get gigQuoteUnavailable => 'क्वोट (Unavailable)';

  @override
  String get gigViewQuote => 'VIEW क्वोट';

  @override
  String get gigQuoteAction => 'क्वोट';

  @override
  String get selectedDate => 'निवडलेली तारीख';

  @override
  String get myQuotesTitle => 'माझे क्वोट';

  @override
  String get quotesFilterAll => 'सर्व';

  @override
  String get quotesFilterHired => 'नियुक्त';

  @override
  String get quotesFilterPending => 'प्रलंबित';

  @override
  String get quotesFilterRejected => 'नाकारले';

  @override
  String get quotesNoQuotes => 'अद्याप क्वोट नाही.';

  @override
  String get quotesCancelConfirmTitle => 'हे क्वोट रद्द करायचे?';

  @override
  String get quotesCancelConfirmMessage =>
      'तुमची खात्री आहे की तुम्ही हे क्वोट रद्द करू इच्छिता? ही क्रिया पूर्ववत केली जाऊ शकत नाही.';

  @override
  String get quotesKeepQuote => 'ठेवा क्वोट';

  @override
  String get quotesConfirmCancel => 'रद्द करण्याची पुष्टी करा';

  @override
  String get quotesCancelSuccess => 'क्वोट यशस्वीरित्या रद्द केले';

  @override
  String get quotesCancelError => 'Fai ने क्वोट रद्द केले';

  @override
  String get quotesViewDetails => 'Details पहा';

  @override
  String get quotesCancelling => 'रद्द करत आहे...';

  @override
  String get quotesCancelQuote => 'क्वोट रद्द करा';

  @override
  String get quotesStatusPending => 'प्रलंबित';

  @override
  String get quotesStatusAccepted => 'स्वीकारले';

  @override
  String get quotesStatusRejected => 'नाकारले';

  @override
  String get quotesStatusWithdrawn => 'परत घेतली';

  @override
  String get quotesStatusHired => 'नियुक्त';

  @override
  String get quotesStatusUnknown => 'अज्ञात';

  @override
  String get quoteDetailsYourAmount => 'तुमची क्वोट रक्कम';

  @override
  String get quoteDetailsGigDescription => 'गिग वर्णन';

  @override
  String quoteDetailsSubmittedAt(String time) {
    return '$time पूर्वी सादर केले';
  }

  @override
  String get quoteDetailsRejectedMessage =>
      'हे क्वोट नाकारले गेले. इतर गिग एक्सप्लोर करा आणि अर्ज करत रहा.';

  @override
  String get quoteDetailsChatWithClient => 'क्लायंटसह चॅट';

  @override
  String get gigDetailTitle => 'गिग';

  @override
  String get quotesSectionTitle => 'क्वोट';

  @override
  String get couldNotLoadQuotes => 'लोड करू शकलो नाही क्वोट';

  @override
  String get quoteAcceptedMessage =>
      'क्वोट शॉर्टलिस्ट झाले. चॅटमध्ये तपशील निश्चित करा.';

  @override
  String get quoteRejectedMessage => 'क्वोट नाकारले गेले';

  @override
  String get failedToAcceptQuote => 'Fai ने स्वीकारले क्वोट';

  @override
  String get failedToRejectQuote => 'क्वोट अपडेट करता आले नाही';

  @override
  String get hiredSuccessMessage =>
      'भाड्याने घेतले! आपण संभाषणात चॅट करू शकता.';

  @override
  String get failedToHire => 'Fai ने भाड्याने घेतले';

  @override
  String get quoterLabel => 'प्रो';

  @override
  String get chatAction => 'चॅट';

  @override
  String get gigNotFound => 'गिग आढळले नाही';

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
      'तुम्ही हे पोस्ट संपादित केले गिग. गिग detail वरून क्वोट पहा.';

  @override
  String get gigQuotedingClosed => 'या गिग साठी क्वोटिंग बंद आहे.';

  @override
  String get quoteAlreadyPlacedNotice => 'तुम्ही या गिगवर आधीच क्वोट दिला आहे.';

  @override
  String quotesLeftToday(int count) {
    return 'क्वोट आज सोडले: $count';
  }

  @override
  String get noQuotesLeftToday =>
      'आज तुमच्याकडे क्वोट शिल्लक नाही. उद्या again प्रयत्न करा.';

  @override
  String get quoteAmountLabel => 'रक्कम (INR)';

  @override
  String get quotePitchLabel => 'पिच (पर्यायी)';

  @override
  String get submitQuoteAction => 'सबमिट करा क्वोट';

  @override
  String get enterValidAmount => 'वैध रक्कम प्रविष्ट करा';

  @override
  String get pitchTooLong => 'पिच खूप लांब आहे';

  @override
  String get quoteQueuedOffline => 'ऑनलाइन असताना क्वोट ठेवला जाईल';

  @override
  String get quotePlacedSuccess => 'क्वोट यशस्वीरित्या ठेवले';

  @override
  String get quoteSourceUnavailable =>
      'स्रोत व्हिडिओ unavailable आहे. हे गिग यापुढे क्वोट स्वीकारू शकत नाही.';

  @override
  String get quotePlaceError => 'Fai ने क्वोट ला स्थान दिले';

  @override
  String get quotesQuotaUnavailable => 'कोटा unavailable';

  @override
  String get quotesTimeJustNow => 'आत्ताच';

  @override
  String quotesTimeMinsAgo(int minutes) {
    return '$minutes मिनिटांपूर्वी';
  }

  @override
  String quotesTimeHrsAgo(int hours) {
    return '$hours तासांपूर्वी';
  }

  @override
  String quotesTimeDaysAgo(int days) {
    return '$days दिवसांपूर्वी';
  }

  @override
  String quotesLeft(int left, int total) {
    return '$left/$total शिल्लक';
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
  String get moreLabel => 'अधिक';

  @override
  String get lessLabel => 'कमी';

  @override
  String get editPostLabel => 'संपादित करा पोस्ट';

  @override
  String get deletePostLabel => 'हटवा';

  @override
  String get deleteVideoTitle => 'व्हिडिओ हटवा';

  @override
  String get deleteVideoConfirmation =>
      'तुम्हाला खात्री आहे की तुम्ही हा व्हिडिओ हटवू इच्छिता? ही कृती पूर्ववत केली जाऊ शकत नाही.';

  @override
  String get notInterestedInPost => 'या पोस्ट मध्ये स्वारस्य नाही';

  @override
  String get reportLabel => 'तक्रार करा';

  @override
  String get interestedInPost => 'या पोस्ट मध्ये स्वारस्य आहे';

  @override
  String get notInterestedInVideo => 'मला या व्हिडिओमध्ये रस नाही';

  @override
  String notInterestedInCreator(String username) {
    return 'मला @$username मध्ये रस नाही';
  }

  @override
  String get alreadySeenVideo => 'मी आधीच हा व्हिडिओ पाहिला आहे';

  @override
  String get otherLabel => 'इतर';

  @override
  String get notInterestedTitle => 'रस नाही';

  @override
  String get reportReasonHateSpeech => 'द्वेषपूर्ण भाषण';

  @override
  String get reportReasonViolence => 'हिंसा';

  @override
  String get reportReasonNudity => 'नग्नता';

  @override
  String get reportReasonMisinformation => 'चुकीची माहिती';

  @override
  String get reportReasonCopyright => 'कॉपीराइट';

  @override
  String get reportReasonSelfHarm => 'स्वत:ची हानी';

  @override
  String get reportVideoReasonFake => 'खोटे किंवा दिशाभूल करणारे';

  @override
  String get reportVideoReasonScam => 'फसवणूक किंवा घोटाळा';

  @override
  String get reportVideoReasonInappropriate =>
      'अयोग्य किंवा आक्षेपार्ह सामग्री';

  @override
  String get reportVideoReasonDangerous => 'धोकादायक किंवा बेकायदेशीर कृत्य';

  @override
  String get reportVideoReasonHarassment => 'त्रास देणे किंवा अपमानास्पद भाषा';

  @override
  String get reportVideoReasonNudity => 'नग्नता किंवा लैंगिक क्रियाकलाप';

  @override
  String get reportVideoReasonPrivacy => 'गोपनीयतेचे उल्लंघन';

  @override
  String get originalSoundLabel => 'मूळ आवाज';

  @override
  String get creatorLabel => 'निर्माता';

  @override
  String get userLabel => 'वापरकर्ता';

  @override
  String get searchHint => 'शोधा';

  @override
  String get copyLinkLabel => 'लिंक कॉपी करा';

  @override
  String get whatsappLabel => 'WhatsApp';

  @override
  String get smsLabel => 'SMS';

  @override
  String get facebookLabel => 'फेसबुक';

  @override
  String get threadsLabel => 'धागे';

  @override
  String get moreShareLabel => 'अधिक';

  @override
  String get linkCopiedMessage => 'लिंक क्लिपबोर्डवर कॉपी केली';

  @override
  String get commentsTitle => 'कमेंट';

  @override
  String get noCommentsMessage => 'अद्याप कोणतीही कमेंट नाही.';

  @override
  String get writeCommentHint => 'तुम्हाला याबद्दल काय वाटते?';

  @override
  String get replyAction => 'उत्तर द्या';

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
  String get hideReplies => 'उत्तरे लपवा';

  @override
  String get editCommentAction => 'कमेंट संपादित करा';

  @override
  String get deleteCommentAction => 'कमेंट हटवा';

  @override
  String get deleteCommentTitle => 'कमेंट हटवायची?';

  @override
  String get deleteCommentConfirmation => 'ही कमेंट काढून टाकली जाईल.';

  @override
  String get reportCommentTitle => 'कमेंटची तक्रार करा';

  @override
  String get commentReportedMessage =>
      'कमेंटची तक्रार नोंदवली. समुदायाला सुरक्षित ठेवण्यास मदत केल्याबद्दल धन्यवाद.';

  @override
  String get alreadyReportedComment =>
      'तुम्ही आधीच या कमेंटची तक्रार केली आहे.';

  @override
  String commentTooLongError(int max) {
    return 'कमेंट $max अक्षरे किंवा त्यापेक्षा कमी असावी';
  }

  @override
  String replyingToLabel(String username) {
    return '@$username ला उत्तर देत आहे';
  }

  @override
  String get editingCommentLabel => 'कमेंट संपादित करत आहे';

  @override
  String get alertsFilterAll => 'सर्व';

  @override
  String get alertsFilterQuotes => 'क्वोट';

  @override
  String get alertsFilterLikes => 'आवडले';

  @override
  String get alertsFilterComments => 'टिप्पण्या';

  @override
  String get alertsFilterFollowers => 'फॉलोअर्स';

  @override
  String get alertTitleNewLike => 'नवीन लाईक';

  @override
  String get alertTitleNewComment => 'नवीन टिप्पणी';

  @override
  String get alertTitleMention => 'उल्लेख';

  @override
  String get alertTitleReply => 'उत्तर';

  @override
  String get alertTitleNewFollower => 'नवीन फॉलोअर';

  @override
  String get alertTitleNewMessage => 'नवीन Message';

  @override
  String get alertTitleVideoReady => 'व्हिडिओ तयार';

  @override
  String get alertTitleMilestone => 'टप्पा';

  @override
  String get alertTitleAlert => 'अलर्ट';

  @override
  String get alertTitleQuoteAlert => 'क्वोट इशारा';

  @override
  String get alertSubtitleNewFollowerNoActor => 'तुमचा नवीन फॉलोअर आहे.';

  @override
  String alertSubtitleNewFollowerActor(String actor) {
    return '$actor ने तुम्हाला फॉलो करणे सुरू केले.';
  }

  @override
  String get alertSubtitleDefaultNoActor => 'तुमच्यासाठी नवीन अपडेट आहे.';

  @override
  String alertSubtitleDefaultActor(String actor) {
    return '$actor ने अपडेट पाठवले आहे.';
  }

  @override
  String get alertQuoteBestMatch => 'सर्वोत्तम जुळणी';

  @override
  String get alertQuoteHighlyRated => 'उच्च रेटिंग';

  @override
  String alertQuoteSubtitle(String actor) {
    return '$actor ने क्वोट पाठवले.';
  }

  @override
  String get alertQuoteSubtitleFallback => 'कोणीतरी क्वोट पाठवले.';

  @override
  String get alertQuoteOutcomeAccepted => 'तुमचे क्वोट स्वीकारले गेले.';

  @override
  String get alertQuoteOutcomeRejected => 'तुमचे क्वोट नाकारले गेले.';

  @override
  String get alertQuoteQuotaRefunded => 'तुमचा क्वोट कोटा परत केला गेला आहे.';

  @override
  String get alertSectionToday => 'आज';

  @override
  String get alertSectionYesterday => 'काल';

  @override
  String get alertSectionLast7Days => 'मागील 7 दिवस';

  @override
  String get alertSectionOlder => 'जुने';

  @override
  String get alertActorAnd => 'आणि';

  @override
  String alertActorOthers(int count) {
    return '$count इतर';
  }

  @override
  String get alertTailLikedYourVideo => 'ने तुमचा व्हिडिओ लाईक केला';

  @override
  String get alertTailStartedFollowingYou =>
      'ने तुम्हाला फॉलो करायला सुरुवात केली';

  @override
  String get alertTailCommented => 'ने टिप्पणी केली:';

  @override
  String get alertTailCommentedOnYourVideo =>
      'ने तुमच्या व्हिडिओवर टिप्पणी केली';

  @override
  String get alertTailMentionedYou => 'ने तुमचा उल्लेख केला:';

  @override
  String get alertTailMentionedYouInComments =>
      'ने टिप्पण्यांमध्ये तुमचा उल्लेख केला';

  @override
  String get alertTailRepliedToYourComment =>
      'ने तुमच्या टिप्पणीला उत्तर दिले.';

  @override
  String get alertTailRepliedToYourCommentGrouped =>
      'ने तुमच्या टिप्पणीला उत्तर दिले';

  @override
  String get alertTailSentAQuote => 'क्वोट पाठवले.';

  @override
  String get alertTailSharedYourVideo => 'ने तुमचा व्हिडिओ शेअर केला';

  @override
  String get alertQuoteAccepted => 'स्वीकारले';

  @override
  String get alertQuoteCompleted => 'पूर्ण झाले';

  @override
  String get alertActionAccept => 'स्वीकारा';

  @override
  String get alertActionDeny => 'नाकारा';

  @override
  String get alertActionChat => 'चॅट';

  @override
  String get alertActionOpen => 'उघडा';

  @override
  String get alertActionView => 'पहा';

  @override
  String get alertActionProfile => 'Profile';

  @override
  String get alertActionDefault => 'कृती';

  @override
  String get alertActionMessage => 'Message';

  @override
  String get alertActionFollowBack => 'फॉलो बॅक';

  @override
  String get viewQuoteTitle => 'पहा क्वोट';

  @override
  String get viewQuoteQuotedPrice => 'क्वोट केलेली किंमत';

  @override
  String get viewQuoteWithdrawn => 'मागे घेतले';

  @override
  String get chatUnknownUser => 'अज्ञात';

  @override
  String get chatPeerUnknown => 'चॅट';

  @override
  String get chatPeerLoadFailed => 'लोड करू शकलो नाही profile';

  @override
  String get chatPeerOnline => 'ऑनलाइन';

  @override
  String chatPeerLastSeen(String time) {
    return 'शेवटचे पाहिले $time';
  }

  @override
  String get searchGigsPeopleOrServices => 'गिग, लोक किंवा सेवा शोधा...';

  @override
  String get searchHintShort => 'शोधा';

  @override
  String get recentSearchesTitle => 'अलीकडील';

  @override
  String get suggestionsTitle => 'सूचना';

  @override
  String get continueTypingPrompt => 'सूचना पाहण्यासाठी टाइप करत रहा.';

  @override
  String get searchOverlayEmptyMessage => 'नोकऱ्या, लोक किंवा विषय शोधा.';

  @override
  String get seeAllLabel => 'सर्व पहा';

  @override
  String get searchActionLabel => 'शोधा';

  @override
  String get retryLabel => 'पुन्हा प्रयत्न करा';

  @override
  String get noResultsFoundLabel => 'काहीही परिणाम सापडला नाही';

  @override
  String get videosTabLabel => 'व्हिडिओ';

  @override
  String get peopleTabLabel => 'लोक';

  @override
  String get topicsTabLabel => 'विषय';

  @override
  String get urgentJobsTitle => 'तातडीच्या नोकऱ्या';

  @override
  String get nearbyJobsTitle => 'जवळच्या नोकऱ्या';

  @override
  String get remoteHybridJobsTitle => 'रिमोट आणि हायब्रिड';

  @override
  String get discoverEmptyStateMessage =>
      'इथे दाखवण्यासाठी अजून काही सापडले नाही.';

  @override
  String get discoverPeopleEmptyMessage => 'अजून लोकांच्या सूचना नाहीत.';

  @override
  String get discoverTopicsEmptyMessage => 'अजून विषयांच्या सूचना नाहीत.';

  @override
  String get locationPermissionNeededTitle =>
      'जवळच्या नोकऱ्यांसाठी स्थान सुरू करा';

  @override
  String get locationPermissionNeededMessage =>
      'जवळील ऑन-साइट अनलॉक करण्यासाठी स्थान प्रवेश चालू करा गिग आणि चांगल्या स्थानिक सूचना.';

  @override
  String get locationServiceOffTitle => 'स्थान सेवा सुरू करा';

  @override
  String get locationServiceOffMessage =>
      'स्थान सेवा सध्या बंद आहेत, त्यामुळे जवळच्या नोकरीच्या विभागांवर मर्यादा असू शकतात.';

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
    return '$count व्ह्यू';
  }

  @override
  String likesCountLabel(String count) {
    return '$count लाइक';
  }

  @override
  String get tryAgain => 'Again वापरून पहा';

  @override
  String get useCamera => 'कॅमेरा वापरा';

  @override
  String get useGallery => 'गॅलरी वापरा';

  @override
  String get photosTab => 'फोटो';

  @override
  String get albumsTab => 'अल्बम';

  @override
  String get permissionNotificationPrimerMessage =>
      'ViHi तुम्हाला messages, क्वोट आणि तुमच्यासाठी महत्त्वाच्या असलेल्या क्रियाकलापांबद्दल अपडेट ठेवण्यासाठी सूचना वापरते.';

  @override
  String get permissionNotificationPrimerFooter =>
      'गोपनीयता प्रथम: हे तुम्ही सेटिंग्जमध्ये कधीही बदलू शकता.';

  @override
  String get permissionMicrophonePrimerMessage =>
      'जेव्हा तुम्ही ध्वनीसह व्हॉइसओवर किंवा व्हिडिओ रेकॉर्ड करता तेव्हा ViHi तुमचा मायक्रोफोन वापरते.';

  @override
  String get permissionMicrophonePrimerFooter =>
      'गोपनीयता प्रथम: तुम्ही रेकॉर्ड करण्याची निवड करता तेव्हाच ऑडिओ कॅप्चर केला जातो.';

  @override
  String get permissionPhotosPrimerMessage =>
      'ViHi तुमची फोटो लायब्ररी वापरते जेणेकरून तुम्ही सामग्री शेअर करणे किंवा अपडेट करणे निवडता तेव्हा तुम्ही फोटो आणि व्हिडिओ ब्राउझ करू शकता.';

  @override
  String get permissionCameraPrimerMessage =>
      'ViHi तुमचा कॅमेरा वापरते जेणेकरून तुम्ही सामग्री तयार करणे निवडता तेव्हा तुम्ही फोटो आणि व्हिडिओ कॅप्चर करू शकता.';

  @override
  String get permissionLocationTitle => 'स्थान प्रवेश';

  @override
  String get permissionLocationPrimerMessage =>
      'ViHi तुमचे स्थान पोस्ट ला टॅग करण्यासाठी, जवळपासचे सामने सुधारण्यासाठी आणि स्थान-आधारित वैशिष्ट्ये वापरता तेव्हा त्यांना समर्थन देण्यासाठी वापरते.';

  @override
  String get permissionMicrophoneBlockedTitle => 'मायक्रोफोन निष्क्रिय';

  @override
  String get permissionMicrophoneBlockedMessage =>
      'मायक्रोफोन प्रवेश अक्षम केला आहे. सेटिंग्ज उघडा, ViHi साठी मायक्रोफोनला अनुमती द्या, नंतर ऑडिओ रेकॉर्ड करण्यासाठी येथे परत या.';

  @override
  String get permissionMicrophoneRequired =>
      'ऑडिओ रेकॉर्ड करण्यासाठी मायक्रोफोन प्रवेश आवश्यक आहे.';

  @override
  String get mediaPickerPermissionMessage =>
      'ViHi तुमची फोटो लायब्ररी वापरते जेणेकरून तुम्ही फोटो आणि व्हिडिओ ब्राउझ करू शकता.';

  @override
  String get mediaPickerPermissionBlockedMessage =>
      'फोटो प्रवेश बंद आहे. सेटिंग्ज उघडा, ViHi साठी फोटोंना अनुमती द्या, नंतर तुमची लायब्ररी ब्राउझ करण्यासाठी येथे परत या.';

  @override
  String get mediaPickerNoAlbumsFound => 'कोणतेही अल्बम सापडले नाहीत.';

  @override
  String get cameraScreenPermissionMessage =>
      'ViHi तुमचा कॅमेरा वापरते ज्यामुळे तुम्ही ViHi मध्ये फोटो आणि व्हिडिओ कॅप्चर करू शकता.';

  @override
  String mediaPickerSelectedCount(int count) {
    return '$count निवडले';
  }

  @override
  String get mediaPickerHdLabel => 'HD';

  @override
  String get cameraModeVideo => 'व्हिडिओ';

  @override
  String get cameraModePhoto => 'फोटो';

  @override
  String get createPostLocationPermissionRequiredMessage =>
      'पोस्ट तयार करण्यासाठी आणि AI विश्लेषण चालविण्यासाठी स्थान प्रवेश आवश्यक आहे.';

  @override
  String get createPostInProgressMessage =>
      'कृपया वर्तमान पोस्ट पूर्ण करण्यासाठी wait करा.';

  @override
  String get createPostDialogTitle => 'तुम्हाला काय आवडेल\nपोस्ट?';

  @override
  String get createPostNormalOptionTitle => 'व्हिडिओ शेअर करा';

  @override
  String get createPostNormalOptionSubtitle =>
      'अपडेट, कामाचा नमुना, टिप किंवा नियमित व्हिडिओ पोस्ट करा.';

  @override
  String get createPostGigOptionTitle => 'गिग पोस्ट करा';

  @override
  String get createPostGigOptionSubtitle =>
      'तुम्हाला जे काम करून घ्यायचे आहे ते दाखवा, म्हणजे जवळचे प्रो क्वोट पाठवू शकतील.';

  @override
  String get alertGenericLikedYourVideo => 'तुमचा व्हिडिओ लाईक केला गेला';

  @override
  String get alertGenericStartedFollowingYou => 'तुमचा नवीन फॉलोअर आहे';

  @override
  String get alertGenericCommented => 'नवीन टिप्पणी:';

  @override
  String get alertGenericCommentedOnYourVideo =>
      'तुमच्या व्हिडिओवर नवीन टिप्पणी आली आहे';

  @override
  String get alertGenericMentionedYou => 'तुमचा उल्लेख झाला:';

  @override
  String get alertGenericMentionedYouInComments =>
      'टिप्पण्यांमध्ये तुमचा उल्लेख झाला';

  @override
  String get alertGenericRepliedToYourComment =>
      'तुमच्या टिप्पणीवर नवीन उत्तर आले आहे.';

  @override
  String get alertGenericRepliedToYourCommentGrouped =>
      'तुमच्या टिप्पणीवर नवीन उत्तर आले आहे';

  @override
  String get alertGenericSentAQuote => 'कोणीतरी क्वोट पाठवले.';

  @override
  String get alertGenericSharedYourVideo => 'तुमचा व्हिडिओ शेअर केला गेला';

  @override
  String chatBlockTitle(String username) {
    return '$username ला ब्लॉक करायचे?';
  }

  @override
  String get chatBlockDescription =>
      'ते तुम्हाला message करू शकणार नाहीत, कॉल करू शकणार नाहीत किंवा चॅट मध्ये तुमचे profile शोधू शकणार नाहीत.';

  @override
  String get chatAlsoReportLabel => 'सोबत रिपोर्ट करा';

  @override
  String get chatAlsoReportMessage =>
      'एक अहवाल पाठवा जेणेकरून आमचा कार्यसंघ हे खाते रिव्ह्यू करू शकेल.';

  @override
  String chatAlsoBlockLabel(String username) {
    return '$username ला देखील ब्लॉक करा';
  }

  @override
  String get chatAlsoBlockMessage =>
      'ते तुमच्याशी ViHi वर again संपर्क करू शकणार नाहीत.';

  @override
  String get chatReportAndBlock => 'रिपोर्ट करा आणि ब्लॉक करा';

  @override
  String get chatBlockRestrictedByWorkflow =>
      'तुमच्या दरम्यान सक्रिय भाड्याने घेतलेले गिग असताना तुम्ही या वापरकर्त्याला ब्लॉक करू शकत नाही.';

  @override
  String get seeOriginal => 'मूळ पहा';

  @override
  String get seeTranslated => 'अनुवादित पहा';

  @override
  String get identityVerificationTitle => 'ओळख पडताळणी';

  @override
  String get verificationStatusVerified => 'सत्यापित';

  @override
  String get verificationStatusFailed => 'Faiनेतृत्व';

  @override
  String get verificationStatusInProgress => 'प्रगतीपथावर आहे';

  @override
  String get verificationStatusReviewing => 'Reviewing';

  @override
  String get verificationStatusExpired => 'कालबाह्य';

  @override
  String get verificationStatusRevoked => 'मागे घेतले';

  @override
  String get verificationStatusNotStarted => 'सुरुवात केली नाही';

  @override
  String get verificationStatusPreparing => 'तयारी करत आहे';

  @override
  String get verificationStatusReady => 'तयार';

  @override
  String get verificationStatusCheckingResult => 'परिणाम तपासत आहे';

  @override
  String get verificationStatusChecking => 'तपासत आहे';

  @override
  String get verificationStatusDigiLocker => 'DigiLocker';

  @override
  String get verifyNow => 'आता सत्यापित करा';

  @override
  String get agreeAndStart => 'सहमत आणि प्रारंभ करा';

  @override
  String get verificationCancelled => 'पडताळणी रद्द झाली.';

  @override
  String get verificationTimedOut =>
      'पडताळणी वेळेत पूर्ण झाली नाही. कृपया तुमचे कनेक्शन तपासा आणि again प्रयत्न करा.';

  @override
  String get verificationFailedTitle => 'सत्यापन failed';

  @override
  String get identitySelfieVerificationTitle => 'सेल्फी पडताळणी';

  @override
  String get identitySelfieVerificationSubtitle =>
      'आपण क्वोट ठेवण्यापूर्वी एक द्रुत व्हिडिओ तपासा.';

  @override
  String get identityRetryAfterCooldown => 'कूलडाउन नंतर again वापरून पहा.';

  @override
  String get identityVerifySelfie => 'सेल्फीची पडताळणी करा';

  @override
  String get identityAadhaarVerificationTitle => 'Aadhaar सत्यापन';

  @override
  String get identityCompleteSelfieFirst => 'प्रथम सेल्फी पडताळणी पूर्ण करा.';

  @override
  String get identityAadhaarRequiredNowSubtitle =>
      'क्वोटिंग सुरक्षितपणे ठेवण्यासाठी आता आवश्यक आहे.';

  @override
  String get identityAadhaarLaterSubtitle =>
      'तुमचे पूर्ण झाल्यानंतर DigiLocker तपासा सुरक्षित करा-गिग मैलाचा दगड.';

  @override
  String get identityVerifyAadhaar => 'Aadhaar सत्यापित करा';

  @override
  String get identityRequiredBadge => 'आवश्यक आहे';

  @override
  String get identityOverviewVerifiedTitle => 'सत्यापित आणि तयार';

  @override
  String get identityOverviewSelfieTitle => 'क्वोट साठी तयार';

  @override
  String get identityOverviewRequiredTitle =>
      'क्वोटिंग सुरू करण्यासाठी सत्यापित करा';

  @override
  String get identityOverviewVerifiedMessage =>
      'तुमच्या ओळखीच्या तपासण्या पूर्ण झाल्या आहेत. तुमचा profile सत्यापित बॅज दाखवू शकतो.';

  @override
  String get identityOverviewSelfieMessage =>
      'तुम्ही आता क्वोट ठेवू शकता. तुमचे पूर्ण झाल्यानंतर Aadhaar सत्यापन आवश्यक आहे-गिग मैलाचा दगड.';

  @override
  String get identityOverviewRequiredMessage =>
      'तुमचा पहिला क्वोट ठेवण्यापूर्वी त्वरित सेल्फी तपासणी पूर्ण करा.';

  @override
  String get identityOverviewAadhaarProcessingTitle =>
      'Aadhaar सत्यापन प्रगतीपथावर आहे';

  @override
  String get identityOverviewAadhaarProcessingMessage =>
      'आम्ही तुमचा Aadhaar पडताळणी परिणाम तपासत आहोत.';

  @override
  String get identityOverviewAadhaarFailedTitle =>
      'Aadhaar पडताळणी fai नेतृत्व';

  @override
  String get identityOverviewAadhaarFailedMessage =>
      'क्वोटिंग सुरू ठेवण्यासाठी Aadhaar सत्यापन again वापरून पहा.';

  @override
  String get identityOverviewAadhaarRequiredTitle =>
      'Aadhaar सत्यापन आवश्यक आहे';

  @override
  String get identityOverviewAadhaarRequiredMessage =>
      'क्वोटिंग ठेवण्यासाठी Aadhaar सत्यापन पूर्ण करा.';

  @override
  String get identityOverviewSelfieProcessingTitle =>
      'सेल्फी पडताळणी प्रगतीपथावर आहे';

  @override
  String get identityOverviewSelfieProcessingMessage =>
      'आम्ही तुमचा सेल्फी पडताळणीचा निकाल तपासत आहोत.';

  @override
  String get identityOverviewSelfieCooldownTitle =>
      'सेल्फी कूलडाउनचा पुन्हा प्रयत्न करा';

  @override
  String get identityOverviewSelfieCooldownMessage =>
      'कृपया सेल्फी पडताळणी again वापरण्यापूर्वी wait करा.';

  @override
  String get identityOverviewSelfieFailedTitle => 'सेल्फी पडताळणी failed';

  @override
  String get identityOverviewSelfieFailedMessage =>
      'सुरू ठेवण्यासाठी सेल्फी चेक again वापरून पहा.';

  @override
  String get identitySelfieVerifiedSubtitle => 'सेल्फी पडताळणी पूर्ण.';

  @override
  String get identitySelfieCheckingSubtitle =>
      'तुमची सेल्फी पडताळणी तपासत आहे.';

  @override
  String get identitySelfieCooldownSubtitle =>
      'कूलडाउननंतर तुम्ही सेल्फी पडताळणीचा पुन्हा प्रयत्न करू शकता.';

  @override
  String get identitySelfieFailedSubtitle =>
      'सेल्फी पडताळणीसाठी आणखी एक प्रयत्न आवश्यक आहे.';

  @override
  String get identityAadhaarVerifiedSubtitle => 'Aadhaar सत्यापन पूर्ण.';

  @override
  String get identityAadhaarCheckingSubtitle =>
      'तुमचे Aadhaar सत्यापन तपासत आहे.';

  @override
  String get identityAadhaarFailedSubtitle =>
      'Aadhaar सत्यापनासाठी आणखी एक प्रयत्न आवश्यक आहे.';

  @override
  String get identityAadhaarLockedSubtitle =>
      'Aadhaar पूर्वी सेल्फी पडताळणी पूर्ण करा.';

  @override
  String get identityAadhaarMilestoneTitle => 'Aadhaar मैलाचा दगड';

  @override
  String get identityAadhaarMilestoneVerified => 'Aadhaar सत्यापित';

  @override
  String get identityAadhaarMilestoneRequiredNow => 'Aadhaar आता आवश्यक आहे';

  @override
  String get identityAadhaarMilestoneNoGigs =>
      'अद्याप कोणतेही गिग पूर्ण झाले नाही';

  @override
  String identityAadhaarMilestoneProgress(int completed, int total) {
    return '$total पैकी $completed गिग पूर्ण झाले';
  }

  @override
  String get identityAadhaarMilestoneVerifiedDescription =>
      'तुमची Aadhaar तपासणी पूर्ण झाली आहे.';

  @override
  String get identityAadhaarMilestoneRequiredDescription =>
      'क्वोटिंग सुरू ठेवण्यासाठी Aadhaar सत्यापित करा.';

  @override
  String get identityAadhaarMilestoneOneRemaining =>
      'Aadhaar पूर्वी आणखी 1 पूर्ण गिग आवश्यक आहे.';

  @override
  String identityAadhaarMilestoneDescription(int count) {
    return '$count पूर्ण झाल्यानंतर गिग, क्वोटिंग ठेवण्यासाठी Aadhaar सत्यापन आवश्यक आहे.';
  }

  @override
  String get selfieHeroSubtitle =>
      'एक लहान सेल्फी व्हिडिओ क्वोटिंग ही व्यक्ती खरी असल्याची पुष्टी करतो.';

  @override
  String get selfieStageCheckingVideo => 'व्हिडिओ तपासत आहे';

  @override
  String get selfieProcessingAsyncMessage =>
      'आम्ही तुमच्या सेल्फी पडताळणीवर प्रक्रिया करत असताना तुम्ही ही स्क्रीन सोडू शकता.';

  @override
  String get selfieStageUploadingSecurely => 'सुरक्षितपणे अपलोड करत आहे';

  @override
  String get selfieStageRecordingChallenge => 'सेल्फी रेकॉर्ड करत आहे';

  @override
  String get selfieStageCheckingFace => 'चेहरा तपासत आहे';

  @override
  String get selfieStageRequiredBeforeQuoting => 'क्वोटिंग पूर्वी आवश्यक';

  @override
  String get selfiePreparingTitle => 'पडताळणीची तयारी करत आहे';

  @override
  String get selfiePreparingMessage =>
      'परवानग्या, स्थान आणि सुरक्षित अपलोड लक्ष्य तपासत आहे.';

  @override
  String get selfieCheckingFaceMessage =>
      'आम्ही रेकॉर्डिंग तयार करत असताना तुमचा चेहरा स्पष्टपणे दृश्यमान ठेवा.';

  @override
  String selfieUploadingMessage(int percent) {
    return 'सेल्फी कलाकृती अपलोड करत आहे. $percent%';
  }

  @override
  String selfieProcessingMessage(int attempt) {
    return 'AI सत्यापन तुमचा सेल्फी व्हिडिओ तपासत आहे. प्रयत्न $attempt.';
  }

  @override
  String get selfieVerifiedTitle => 'सेल्फीची पडताळणी केली';

  @override
  String get selfieVerifiedMessage =>
      'तुम्ही आता गिग वर क्वोट करू शकता ज्यासाठी सेल्फी पडताळणी आवश्यक आहे.';

  @override
  String get selfieFailedMessage =>
      'सेल्फी तपासणी पास झाली नाही. कृपया चांगल्या प्रकाशात again रेकॉर्ड करा.';

  @override
  String get selfieRecordVideo => 'सेल्फी व्हिडिओ रेकॉर्ड करा';

  @override
  String get selfieKeepFaceCentered => 'तुमचा चेहरा मध्यभागी ठेवा';

  @override
  String get selfieCameraPermissionRequired =>
      'सेल्फी पडताळणीसाठी कॅमेरा परवानगी आवश्यक आहे.';

  @override
  String get selfieCouldNotStart => 'सेल्फी पडताळणी सुरू करू शकलो नाही.';

  @override
  String get selfieLocationPermissionRequired =>
      'सेल्फी पडताळणीसाठी लोकेशन परवानगी आवश्यक आहे.';

  @override
  String get selfieNoCameraAvailable =>
      'या डिव्हाइसवर कोणताही कॅमेरा available नाही.';

  @override
  String get selfieOneFaceRequired =>
      'कृपया एक चेहरा स्पष्टपणे दृश्यमान ठेवा, नंतर again वापरून पहा.';

  @override
  String get selfieVideoTooShort =>
      'सेल्फी व्हिडिओ खूपच छोटा होता. कृपया again करून पहा.';

  @override
  String get selfieRecordingInterrupted =>
      'रेकॉर्डिंगमध्ये व्यत्यय आला. कृपया again करून पहा.';

  @override
  String get selfieVideoNotRecorded => 'सेल्फी व्हिडिओ रेकॉर्ड करता आला नाही.';

  @override
  String get selfieVideoUploadTargetMissing =>
      'सेल्फी व्हिडिओ अपलोड लक्ष्य गहाळ आहे.';

  @override
  String get selfieImageUploadFailed => 'प्रतिमा अपलोड failed.';

  @override
  String get selfieVideoUploadFailed => 'व्हिडिओ अपलोड failed.';

  @override
  String get selfieCouldNotSubmit => 'सेल्फी पडताळणी सबमिट करता आली नाही.';

  @override
  String get selfieChecklistFrontCamera => 'फ्रंट कॅमेरा सेल्फी व्हिडिओ';

  @override
  String get selfieChecklistOneFace => 'चांगल्या प्रकाशात एक स्पष्ट चेहरा';

  @override
  String get selfieChecklistLocation => 'प्रयत्नाने स्थान जतन केले';

  @override
  String get selfieConsentText =>
      'मी ViHi ओळख पडताळणीसाठी सेल्फी इमेज, सेल्फी व्हिडिओ, स्थानिक फेस डिटेक्शन टेलीमेट्री आणि कॅप्चर स्थान रेकॉर्ड करण्यास आणि अपलोड करण्यास संमती देतो.';

  @override
  String get selfieRecordingAutoStops =>
      'रेकॉर्डिंग आपोआप थांबेपर्यंत तुमचा चेहरा मध्यभागी ठेवा.';

  @override
  String get selfieDuringRecordingTitle => 'रेकॉर्डिंग दरम्यान';

  @override
  String get selfieStartVerification => 'पडताळणी सुरू करा';

  @override
  String get selfiePreparingCamera => 'कॅमेरा तयार करत आहे';

  @override
  String get selfieInstructionPositionFace => 'तुमचा चेहरा ठेवा';

  @override
  String get selfieInstructionMoveCloser => 'Move जवळ';

  @override
  String get selfieInstructionMoveFarther => 'Move पुढे';

  @override
  String get selfieInstructionCenterFace => 'तुमचा चेहरा मध्यभागी ठेवा';

  @override
  String get selfieInstructionLookStraight => 'straight पहा';

  @override
  String get selfieInstructionHoldStill => 'स्थिर रहा';

  @override
  String get selfieInstructionBlinkOnce => 'एकदा डोळे मिचकावा';

  @override
  String get selfieInstructionRecording => 'रेकॉर्डिंग';

  @override
  String get selfiePassiveIntroHelper =>
      'वर्तुळात एक स्पष्ट चेहरा ठेवा. तुमचा चेहरा स्थिर झाल्यानंतर आम्ही एक लहान व्हिडिओ रेकॉर्ड करू.';

  @override
  String get selfiePassivePositioningHelper =>
      'वर्तुळात एक चेहरा चांगल्या प्रकाशात ठेवा.';

  @override
  String get selfiePassiveRecordingHelper =>
      'आम्ही एक लहान व्हिडिओ रेकॉर्ड करत असताना कॅमेराकडे पहात रहा.';

  @override
  String get selfieUploadingHelper =>
      'तुमचा सेल्फी व्हिडिओ आणि फोटो सुरक्षितपणे अपलोड करत आहे.';

  @override
  String get selfiePositioningTimedOut =>
      'आम्हाला वेळेत स्पष्ट चेहरा मिळू शकला नाही. कृपया चांगल्या प्रकाशात again करून पहा.';

  @override
  String get selfieMultipleFacesRestart =>
      'फ्रेममध्ये फक्त एक चेहरा असू शकतो. again सुरू होत आहे.';

  @override
  String get selfieFramingLostRestart =>
      'तुमचा चेहरा mov फ्रेमच्या बाहेर पडला आहे. again सुरू होत आहे.';

  @override
  String get selfiePassiveCheckFailed =>
      'आम्ही जिवंतपणाची पुष्टी करू शकलो नाही. कृपया again करून पहा.';

  @override
  String get selfieImageNotCaptured => 'सेल्फी फोटो काढता आला नाही.';

  @override
  String get selfieImageUploadTargetMissing =>
      'सेल्फी फोटो अपलोड लक्ष्य गहाळ आहे.';

  @override
  String get selfiePreviewTitle => 'स्थानिक कॅप्चर preview';

  @override
  String get selfiePreviewHelper =>
      'सर्व्हर अपलोड सक्षम करण्यापूर्वी रेकॉर्ड केलेली क्लिप आणि टेलीमेट्री रिव्ह्यू.';

  @override
  String get selfiePreviewLocalOnly =>
      'तात्पुरती चाचणी मोड: काहीही अपलोड किंवा सबमिट केलेले नाही.';

  @override
  String get selfiePreviewMetadataTitle => 'मेटाडेटा कॅप्चर करा';

  @override
  String get selfiePreviewLocalPass => 'लोकल पास';

  @override
  String get selfiePreviewVideoFile => 'व्हिडिओ';

  @override
  String get selfiePreviewStillFile => 'फोटो';

  @override
  String get selfiePreviewRetake => 'again रेकॉर्ड करा';

  @override
  String get selfiePreviewYes => 'होय';

  @override
  String get selfiePreviewNo => 'नाही';

  @override
  String get governmentIdHeroSubtitle =>
      'सरकारी ID पडताळणी अनलॉक चालू ठेवली क्वोटिंग पूर्ण झाल्यानंतर गिग.';

  @override
  String get aadhaarStartingTitle => 'पडताळणी सुरू करत आहे';

  @override
  String get aadhaarStartingMessage => 'सुरक्षित DigiLocker सत्र तयार करणे.';

  @override
  String get aadhaarConfirmingTitle => 'Digio सह पुष्टी करत आहे';

  @override
  String get aadhaarWaitingResult => 'अंतिम पडताळणी परिणामासाठी Waiting.';

  @override
  String get aadhaarStillCheckingResult => 'अद्याप अंतिम निकाल तपासत आहे.';

  @override
  String get aadhaarVerifiedTitle => 'Aadhaar सत्यापित';

  @override
  String get aadhaarVerifiedMessage =>
      'तुमचा profile आता सरकारला ID सत्यापित बॅज दाखवू शकतो.';

  @override
  String get aadhaarFailedMessage =>
      'पडताळणी पूर्ण होऊ शकली नाही. कृपया DigiLocker ने again प्रारंभ करा.';

  @override
  String get aadhaarDigiLockerOnlyTitle => 'DigiLocker फक्त';

  @override
  String get aadhaarDigiLockerOnlySubtitle =>
      'Aadhaar आपल्या DigiLocker खात्याद्वारे प्राप्त केले आहे.';

  @override
  String get aadhaarLimitedStorageTitle => 'मर्यादित स्टोरेज';

  @override
  String get aadhaarLimitedStorageSubtitle =>
      'ViHi परिणाम संचयित करते आणि ID मेटाडेटा कमी करते.';

  @override
  String get aadhaarLocationCapturedTitle => 'स्थान मिळविले';

  @override
  String get aadhaarLocationCapturedSubtitle =>
      'या पडताळणीच्या प्रयत्नाला स्थान संलग्न केले आहे.';

  @override
  String get aadhaarConsentText =>
      'मी Digio वापरून माझे Aadhaar DigiLocker द्वारे सत्यापित करण्यास संमती देतो आणि ViHi ला सत्यापन परिणाम आणि फसवणूक प्रतिबंधासाठी दस्तऐवज मेटाडेटा कमीत कमी संचयित करण्यास अनुमती देतो.';

  @override
  String get aadhaarLoadingDigiLockerTitle => 'DigiLocker लोड करत आहे';

  @override
  String get aadhaarLoadingDigiLockerMessage =>
      'सुरक्षित पडताळणी स्क्रीन उघडत आहे.';

  @override
  String get aadhaarCompletedVerification => 'मी पडताळणी पूर्ण केली';

  @override
  String get aadhaarCouldNotStart => 'Aadhaar सत्यापन सुरू करू शकलो नाही.';

  @override
  String get aadhaarDigiLockerLoadFailed =>
      'DigiLocker लोड करणे शक्य झाले नाही. कृपया तुमचे कनेक्शन तपासा आणि again वापरून पहा.';

  @override
  String get aadhaarLocationPermissionRequired =>
      'Aadhaar पडताळणीसाठी स्थान परवानगी आवश्यक आहे.';

  @override
  String get aadhaarAttemptUnavailable =>
      'Aadhaar पडताळणीचा प्रयत्न unavailable आहे.';

  @override
  String get aadhaarNotApproved => 'Aadhaar सत्यापन मंजूर झाले नाही.';

  @override
  String get aadhaarCouldNotBeStarted => 'Aadhaar पडताळणी सुरू करता आली नाही.';

  @override
  String get profileGovernmentIdVerifiedTitle => 'सरकार ID सत्यापित';

  @override
  String get profileGovernmentIdVerifiedMessage =>
      'या व्यक्तीची ओळख सरकारने ID द्वारे सत्यापित केली आहे.';

  @override
  String get quoteAadhaarVerificationRequiredTitle =>
      'Aadhaar सत्यापन आवश्यक आहे';

  @override
  String get quoteSelfieVerificationRequiredTitle => 'सेल्फी पडताळणी आवश्यक';

  @override
  String get quoteAadhaarVerificationRequiredMessage =>
      'क्वोटिंग again पूर्वी DigiLocker कडून Aadhaar सत्यापन पूर्ण करा.';

  @override
  String get quoteSelfieVerificationRequiredMessage =>
      'हे क्वोट ठेवण्यापूर्वी सेल्फी पडताळणी पूर्ण करा.';

  @override
  String get quoteSelfieVerificationPanelMessage =>
      'क्वोट ठेवण्यापूर्वी सेल्फी पडताळणी पूर्ण करा.';

  @override
  String get identityCouldNotLoadVerificationStatus =>
      'पडताळणी स्थिती लोड करू शकलो नाही.';

  @override
  String get verificationStatusUnavailable =>
      'सत्यापन स्थिती अद्याप available नाही.';

  @override
  String get verificationFileUnavailable => 'सत्यापन फाइल unavailable आहे.';

  @override
  String get verificationFileTooLarge =>
      'पडताळणी फाइल खूप मोठी आहे. कृपया again करून पहा.';

  @override
  String verificationUploadFailed(String statusCode) {
    return 'सत्यापन अपलोड failed ($statusCode).';
  }

  @override
  String get verificationUploadTimedOut =>
      'सत्यापन अपलोड कालबाह्य झाले. कृपया again करून पहा.';

  @override
  String get verificationResultUnavailable =>
      'सत्यापन परिणाम अद्याप available नाही.';

  @override
  String get selfieBackendOnlyRecordingHelper =>
      'आम्ही रेकॉर्ड करत असताना कॅमेरा बघत राहा. सर्व्हर संपूर्ण व्हिडिओ तपासेल.';

  @override
  String get selfiePreviewCaptureMode => 'मोड';

  @override
  String get selfiePreviewQuality => 'गुणवत्ता';

  @override
  String get selfiePreviewLocalCheck => 'स्थानिक तपासणी';

  @override
  String get selfieCaptureModeParallel => 'थेट तपासणी + सर्व्हर रिव्ह्यू';

  @override
  String get selfieCaptureModeBackendOnly => 'सर्व्हर रिव्ह्यू';

  @override
  String get selfieCaptureModeUnsupported => 'असमर्थित';

  @override
  String get selfieLocalCheckPassed => 'उत्तीर्ण';

  @override
  String get selfieLocalCheckNeedsServer => 'सर्व्हर ठरवतो';

  @override
  String get deleteAccountMenuTitle => 'खाते हटवा';

  @override
  String get showActivityStatusTitle => 'क्रियाकलाप स्थिती दर्शवा';

  @override
  String get showActivityStatusSubtitle =>
      'तुम्ही ऑनलाइन असताना केवळ म्युच्युअल फॉलोअर्स पाहू शकतात.';

  @override
  String get termsPrivacyMenuTitle => 'अटी आणि गोपनीयता धोरण';

  @override
  String get noUserFound => 'वापरकर्ता नाही';

  @override
  String get userNotFound => 'वापरकर्ता सापडला नाही';

  @override
  String get messageAction => 'Message';

  @override
  String get followBack => 'पाठपुरावा करा';

  @override
  String get requested => 'विनंती केली';

  @override
  String get profileReviewsTitle => 'रिव्ह्यू';

  @override
  String get profileReviewsLoadError => 'आत्ता रिव्ह्यू लोड करण्यात अक्षम.';

  @override
  String get profileNoReviewsTitle => 'अद्याप रिव्ह्यू नाही';

  @override
  String get profileNoReviewsSubtitle =>
      'पूर्ण झालेले गिग रिव्ह्यू येथे दिसेल.';

  @override
  String get reviewFallbackMedia => 'शेअर केलेला फोटो/व्हिडिओ feedback.';

  @override
  String get reviewFallbackRatingOnly => 'एक रेटिंग सोडले.';

  @override
  String get reviewDeleteTitle => 'रिव्ह्यू हटवायचे?';

  @override
  String get reviewDeletedMessage => 'रिव्ह्यू हटवले';

  @override
  String get reviewsLoadError => 'रिव्ह्यू लोड करण्यात अक्षम.';

  @override
  String get reviewsSortNewest => 'सर्वात नवीन';

  @override
  String get reviewsSortOldest => 'सर्वात जुने';

  @override
  String get reviewAttachmentLimitReached => 'संलग्नक मर्यादा गाठली';

  @override
  String get reviewUnsupportedAttachmentSingle =>
      'एक संलग्नक वापरता आले नाही. कृपया JPG, PNG, WEBP, HEIC, MP4, MOV, किंवा WEBM फाइल निवडा.';

  @override
  String reviewUnsupportedAttachmentMultiple(int count) {
    return '$count संलग्नक वापरता आले नाहीत. कृपया JPG, PNG, WEBP, HEIC, MP4, MOV, किंवा WEBM फायली निवडा.';
  }

  @override
  String get reviewSubmitFailed => 'Faiने रिव्ह्यू सबमिट केले';

  @override
  String get reviewRateExperienceTitle => 'तुमचा अनुभव रेट करा';

  @override
  String get reviewEditTitle => 'तुमचे रिव्ह्यू संपादित करा';

  @override
  String get reviewProfessionalFallback => 'व्यावसायिक';

  @override
  String get reviewExperiencePrompt => 'HOW WAS THE EXPERIENCE?';

  @override
  String get reviewSelectRatingSemantic => 'रिव्ह्यू रेटिंग निवडा';

  @override
  String get reviewWriteHint => 'रिव्ह्यू (पर्यायी) लिहा...';

  @override
  String get reviewAddPhotosVideos => 'फोटो / व्हिडिओ जोडा';

  @override
  String get reviewSubmitAction => 'सबमिट करा रिव्ह्यू';

  @override
  String get reviewUpdateAction => 'अपडेट करा रिव्ह्यू';

  @override
  String get reviewEditAction => 'संपादित करा रिव्ह्यू';

  @override
  String get reviewDeleteAction => 'रिव्ह्यू हटवा';

  @override
  String get reviewReportAction => 'अहवाल रिव्ह्यू';

  @override
  String get reviewEditedLabel => 'संपादित';

  @override
  String get readMore => 'अधिक वाचा';

  @override
  String get showLess => 'कमी दाखवा';

  @override
  String get helpful => 'उपयुक्त';

  @override
  String get notHelpful => 'उपयुक्त नाही';

  @override
  String get searchCountryHint => 'देश शोधा...';

  @override
  String get searchCurrencyHint => 'चलन शोधा';

  @override
  String get noCurrenciesMatchSearch =>
      'तुमच्या शोधाशी कोणतीही चलने जुळत नाहीत.';

  @override
  String get locationAccessTitle => 'स्थान प्रवेश चालू करा';

  @override
  String get locationAccessMessage =>
      'आपल्या वर्तमान स्थानावर जाण्यासाठी, सेटिंग्ज उघडा आणि ViHi साठी स्थानास अनुमती द्या. नंतर येथे परत या आणि वर्तमान-स्थान बटण again वर टॅप करा.';

  @override
  String get locationResolveCurrentAreaError =>
      'आम्ही अद्याप तुमचे वर्तमान क्षेत्र सोडवू शकलो नाही. again वापरून पहा.';

  @override
  String locationUnavailableWithError(String error) {
    return 'स्थान unavailable: $error';
  }

  @override
  String get locationOpenPlaceError =>
      'ती जागा उघडता आली नाही. दुसरा परिणाम वापरून पहा.';

  @override
  String get searchAddressHint => 'पत्ता शोधा किंवा प्रविष्ट करा';

  @override
  String get limitedPhotoAccessTitle => 'फक्त निवडलेले माध्यम';

  @override
  String get limitedPhotoAccessBody =>
      'तुमच्या निवडलेल्या लायब्ररीमध्ये आणखी फोटो आणि व्हिडिओ जोडा.';

  @override
  String get addMore => 'आणखी जोडा';

  @override
  String get locationTitle => 'स्थान';

  @override
  String get notificationPermissionStillOff =>
      'परवानगी सक्षम होईपर्यंत सूचना बंद राहतात.';

  @override
  String get currentUsernameLabel => 'वर्तमान वापरकर्तानाव';

  @override
  String get newUsernameLabel => 'नवीन वापरकर्तानाव';

  @override
  String get removeAttachmentTooltip => 'Remove संलग्नक';

  @override
  String get cancelDeletion => 'हटवणे रद्द करा';

  @override
  String get cropAvatarTitle => 'क्रॉप अवतार';

  @override
  String get cropAvatarAction => 'पीक';

  @override
  String get imageNotFound => 'प्रतिमा आढळली नाही';

  @override
  String cropFailedWithError(String error) {
    return 'क्रॉप failed: $error';
  }

  @override
  String get deleteAccountDialogTitle => 'खाते हटवायचे?';

  @override
  String get deleteAccountAction => 'खाते हटवा';

  @override
  String get postDeletedMessage => 'पोस्ट हटवले';

  @override
  String deleteFailedWithError(String error) {
    return 'failed हटवा: $error';
  }

  @override
  String get couldNotLoadVideoForEditing =>
      'संपादनासाठी व्हिडिओ लोड करू शकलो नाही';

  @override
  String get viewQuotesAction => 'पहा क्वोट';

  @override
  String get viewQuoteAction => 'पहा क्वोट';

  @override
  String get quoteActionsTooltip => 'क्वोट क्रिया';

  @override
  String get chooseCoverTitle => 'कव्हर निवडा';

  @override
  String get useDetectedArea => 'आढळलेले क्षेत्र वापरा';

  @override
  String get adjustOnMap => 'नकाशावर समायोजित करा';

  @override
  String get voiceRecordingComingSoon =>
      'व्हॉइस रेकॉर्डिंग वैशिष्ट्य लवकरच येत आहे!';

  @override
  String get gigCurrencyUnavailable => 'गिग चलन अद्याप available नाही.';

  @override
  String get pleaseAddDescription => 'कृपया वर्णन जोडा';

  @override
  String updateFailedWithError(String error) {
    return 'अपडेट failed: $error';
  }

  @override
  String get postUpdatedMessage => 'पोस्ट यशस्वीरित्या अद्यतनित केले';

  @override
  String get exportingVideoPleaseWait =>
      'व्हिडिओ निर्यात करत आहे... कृपया wait';

  @override
  String get aiAnalysisRequiredBeforePosting =>
      'हा व्हिडिओ पोस्ट करण्यापूर्वी AI विश्लेषण आवश्यक आहे.';

  @override
  String get preparingCoverTryAgain =>
      'कव्हर तयार करत आहे... एक क्षण wai आणि प्रयत्न करा again';

  @override
  String get selectLocationBeforePosting =>
      'कृपया posting करण्यापूर्वी एक स्थान निवडा.';

  @override
  String get preparedVideoNotFound =>
      'तयार केलेला व्हिडिओ सापडला नाही. कृपया again करून पहा.';

  @override
  String get editVideoLabel => 'व्हिडिओ संपादित करा';

  @override
  String get exportingYourVideo => 'तुमचा व्हिडिओ एक्सपोर्ट करत आहे...';

  @override
  String get waitingForExport => 'निर्यातीची प्रतीक्षा करत आहे...';

  @override
  String get couldNotPrepareVideoRetry =>
      'हा व्हिडिओ तयार करू शकलो नाही. कृपया परत जा आणि पुन्हा प्रयत्न करा.';

  @override
  String get locationDetectAreaAdjustOnMap =>
      'आम्ही तुमचे क्षेत्र शोधू शकलो नाही. कृपया ते नकाशावर समायोजित करा.';

  @override
  String get doNotCloseAppTitle => 'कृपया ॲप बंद करू नका';

  @override
  String get doNotCloseAppSubtitle => 'ॲप बंद केल्याने ही पायरी थांबू शकते.';

  @override
  String get aiErrorTitle => 'आम्ही एक दणका मारला';

  @override
  String get aiErrorSubtitle =>
      'तुमचा व्हिडिओ सुरक्षित आहे. तुम्ही तयार असाल तेव्हा पुन्हा प्रयत्न करा.';

  @override
  String get aiErrorOverlayReady => 'तुम्ही असाल तेव्हा तयार';

  @override
  String get aiErrorOverlaySubtitle => 'आपण येथून पुढे जाऊ शकतो.';

  @override
  String get aiErrorTipTitle => 'अद्याप काहीही पोस्ट केलेले नाही.';

  @override
  String get aiErrorTipBody =>
      'तुम्ही पुन्हा प्रयत्न करू शकता किंवा तुमचा व्हिडिओ संपादित करण्यासाठी परत जाऊ शकता.';

  @override
  String get aiRetryingTitle => 'एक स्पष्ट क्षण शोधत आहे';

  @override
  String get aiRetryingSubtitle => 'आम्ही आपोआप जात राहू.';

  @override
  String get aiRetryOverlayFinding => 'स्पष्ट क्षण शोधत आहे...';

  @override
  String get aiRetryOverlayKeepingReady => 'तुमचा व्हिडिओ तयार ठेवत आहे...';

  @override
  String get aiRetryOverlayAlmostBack => 'जवळपास परतीच्या मार्गावर...';

  @override
  String get aiRetryOverlaySubtitle => 'हे सहसा काही सेकंदात साफ होते.';

  @override
  String get aiRetryTipTitle => 'रीस्टार्ट करण्याची गरज नाही.';

  @override
  String get aiRetryTipBody => 'ॲप उघडे ठेवा आणि आम्ही तुमच्यासाठी सुरू ठेवू.';

  @override
  String get aiGigTitle => 'आपले कार्य समजून घेणे';

  @override
  String get aiGigSubtitleExporting =>
      'आम्ही तुमचा व्हिडिओ तयार करत आहोत जेणेकरून आम्हाला काम स्पष्टपणे समजू शकेल.';

  @override
  String get aiGigSubtitleAnalysing =>
      'आम्ही तपशील पाहत आहोत जेणेकरून तुमचे गिग वर्णन करणे सोपे होईल.';

  @override
  String get aiGigOverlayUnderstanding => 'तुमचे कार्य समजून घेणे...';

  @override
  String get aiGigOverlaySpottingDetails => 'सेवा तपशील शोधत आहे...';

  @override
  String get aiGigOverlayPreparingDraft => 'स्पष्ट गिग मसुदा तयार करत आहे...';

  @override
  String get aiGigOverlayCheckingContext => 'उपयुक्त सेवा संदर्भ तपासत आहे...';

  @override
  String get aiAnalysisMayTakeMoments => 'यास काही क्षण लागू शकतात.';

  @override
  String get aiGigTipTitle => 'टीप: तपशील मदत साफ करा.';

  @override
  String get aiGigTipBody =>
      'आम्ही शीर्षक, वर्णन आणि उपयुक्त सेवा माहिती सुचवू.';

  @override
  String get aiPostTitle => 'तुमचे पोस्ट तयार करत आहे';

  @override
  String get aiPostSubtitleExporting =>
      'आम्ही स्मार्ट सूचनांसाठी तुमचा व्हिडिओ तयार करत आहोत.';

  @override
  String get aiPostSubtitleAnalysing =>
      'मथळा, विषय आणि ऑडिओ तपशील सुचवण्यासाठी आम्ही तुमचा व्हिडिओ वाचत आहोत.';

  @override
  String get aiPostOverlayReadingScene => 'दृश्य वाचून...';

  @override
  String get aiPostOverlayCaptionIdeas => 'मथळा कल्पना शोधत आहे...';

  @override
  String get aiPostOverlayListeningSpeech => 'भाषण ऐकत आहे...';

  @override
  String get aiPostOverlayPickingTags => 'उपयुक्त टॅग निवडत आहे...';

  @override
  String get aiPostTipTitle => 'टीप: उत्तम संदर्भ, चांगले पोस्ट.';

  @override
  String get aiPostTipBody => 'आम्ही मथळा कल्पना, विषय आणि भाषा इशारे मदत करू.';

  @override
  String get backToEditorTitle => 'संपादकाकडे परत जायचे?';

  @override
  String get backToEditorPreparingMessage =>
      'तुमचा व्हिडिओ अजूनही तयार केला जात आहे. तुम्ही आता परत गेल्यास, आम्ही ही पायरी थांबवू आणि तुम्हाला पोस्ट करण्यापूर्वी व्हिडिओ पुन्हा तयार करावा लागेल.';

  @override
  String get backToEditorExportErrorMessage =>
      'व्हिडिओची तयारी पूर्ण झाली नाही. तुम्ही येथे राहू शकता आणि पुन्हा प्रयत्न करू शकता किंवा तुमचा व्हिडिओ संपादित करण्यासाठी परत जाऊ शकता.';

  @override
  String get backToEditorReadyMessage =>
      'तुमचा व्हिडिओ पोस्ट करण्यासाठी तयार आहे. परत जाण्याने ही तयार केलेली आवृत्ती टाकून दिली जाईल, त्यामुळे तुम्हाला ती संपादित केल्यानंतर पुन्हा तयार करावी लागेल.';

  @override
  String get backToEditorNotReadyMessage =>
      'तुमचा व्हिडिओ अजून तयार नाही. परत गेल्याने तुम्ही संपादकाकडे परत जाल आणि पोस्ट करण्यापूर्वी तुम्हाला ते पुन्हा तयार करावे लागेल.';

  @override
  String get stayHere => 'इथेच राहा';

  @override
  String get stopAndGoBack => 'थांबा आणि परत जा';

  @override
  String get keepEditingPost => 'पोस्ट संपादित करत रहा';

  @override
  String get couldNotStartKeepAppOpen =>
      'सुरू करू शकलो नाही. कृपया ॲप उघडे ठेवा आणि पुन्हा प्रयत्न करा.';

  @override
  String get couldNotFinishPreparingVideoTryAgain =>
      'आम्ही तुमचा व्हिडिओ तयार करणे पूर्ण करू शकलो नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get aiSuggestionsApplied =>
      'AI सूचना लागू केल्या. पोस्ट करण्यापूर्वी तुम्ही सर्वकाही संपादित करू शकता.';

  @override
  String get aiPreparingGigPostSuggestions =>
      'AI या विनंतीसाठी सूचना तयार करत आहे.';

  @override
  String get aiPreparingPostSuggestions =>
      'AI या पोस्ट साठी सूचना तयार करत आहे.';

  @override
  String get aiAnalysed => 'AI चे विश्लेषण केले';

  @override
  String get estimatedAmountLabel => 'अंदाजे रक्कम';

  @override
  String aiSuggestsAmount(String amount) {
    return 'AI $amount सुचवते';
  }

  @override
  String get chooseUrgency => 'तात्काळ निवडा';

  @override
  String get postAction => 'पोस्ट';

  @override
  String publicPostsCount(int count) {
    return '$count सार्वजनिक पोस्ट';
  }

  @override
  String couldNotResolveMentions(String mentions) {
    return 'निराकरण करू शकलो नाही: $mentions';
  }

  @override
  String mentionMaxCountError(int count) {
    return 'तुम्ही $count पर्यंत लोकांचा उल्लेख करू शकता.';
  }

  @override
  String get couldNotVerifyVideoLength =>
      'व्हिडिओची लांबी सत्यापित करू शकलो नाही. कृपया संपादक पुन्हा उघडा आणि पुन्हा प्रयत्न करा.';

  @override
  String get changeCover => 'कव्हर बदला';

  @override
  String get gigTitleHint => 'उदा. किचन सिंक repair';

  @override
  String get gigDescriptionHint => 'समस्येचे थोडक्यात वर्णन करा';

  @override
  String get gigTimelineHint => 'उदा. 2 दिवस किंवा 4 तास';

  @override
  String get cannotRemoveLastClip => 'शेवटची क्लिप पुन्हाmove करू शकत नाही.';

  @override
  String get splitPlayheadInsideSegment =>
      'विभाजित करण्यासाठी निवडलेल्या विभागामध्ये Move प्लेहेड.';

  @override
  String get trimWithTimelineHandles =>
      'ट्रिम करण्यासाठी टाइमलाइनवरील पांढरे हँडल्स वापरा.';

  @override
  String get splitComingSoon => 'स्प्लिट लवकरच येत आहे';

  @override
  String get reorderSingleClipUnavailable =>
      'एका क्लिपसह पुनर्क्रमित करणे available नाही.';

  @override
  String get addVideoFirst => 'प्रथम एक व्हिडिओ जोडा';

  @override
  String get preparing => 'तयारी करत आहे...';

  @override
  String get exitEditorTitle => 'संपादकातून बाहेर पडायचे?';

  @override
  String get exit => 'बाहेर पडा';

  @override
  String get videoTooLongTitle => 'व्हिडिओ खूप मोठा आहे';

  @override
  String get maximumOverlayLimitReached => 'कमाल आच्छादन मर्यादा गाठली';

  @override
  String get comingSoon => 'लवकरच येत आहे';

  @override
  String get videoEditorTypeSomethingHint => 'काहीतरी टाइप करा...';

  @override
  String get videoEditorTrimTitle => 'ट्रिम करा';

  @override
  String get videoEditorYourDeviceTitle => 'तुमचे डिव्हाइस';

  @override
  String get apply => 'अर्ज करा';

  @override
  String get gigOfferReceivedTitle => 'गिग ऑफर प्राप्त झाली';

  @override
  String get cancelGigReasonHint => 'कृपया तुमचे कारण येथे थोडक्यात सांगा...';

  @override
  String get typeMessageHint => 'एक message टाइप करा...';

  @override
  String get addCaptionHint => 'एक मथळा जोडा...';

  @override
  String failedToLoadVideoWithError(String error) {
    return 'Fai व्हिडिओ लोड करण्यासाठी नेले: $error';
  }

  @override
  String get noMedia => 'माध्यम नाही';

  @override
  String get discardRecordingTitle => 'रेकॉर्डिंग टाकून द्यायचे?';

  @override
  String get discard => 'टाकून द्या';

  @override
  String failedToOpenFileWithError(String error) {
    return 'Fai फाईल उघडण्यासाठी नेले: $error';
  }

  @override
  String get couldNotPrepareMedia =>
      'मीडिया तयार करू शकलो नाही. कृपया again करून पहा.';

  @override
  String failedToOpenGalleryWithError(String error) {
    return 'Fai ने गॅलरी उघडण्यासाठी नेले: $error';
  }

  @override
  String uploadFailedWithError(String error) {
    return 'अपलोड करा failed: $error';
  }

  @override
  String get unsupportedMediaType => 'असमर्थित मीडिया प्रकार';

  @override
  String unsupportedFileTypeWithName(String fileName) {
    return 'असमर्थित फाइल प्रकार: $fileName';
  }

  @override
  String get noGigContextForRating =>
      'रेटिंग साठी कोणताही गिग संदर्भ सापडला नाही';

  @override
  String get confirmed => 'पुष्टी केली!';

  @override
  String failedToUpdateLikeWithError(String error) {
    return 'Fai ने असे अपडेट केले: $error';
  }

  @override
  String failedToUpdateBookmarkWithError(String error) {
    return 'Fai ने बुकमार्क अद्यतनित केले: $error';
  }

  @override
  String failedToPostCommentWithError(String error) {
    return 'Fai ने पोस्ट टिप्पणी केली: $error';
  }

  @override
  String failedToUpdateCommentWithError(String error) {
    return 'Fai ने टिप्पणी अद्यतनित केली: $error';
  }

  @override
  String failedToDeleteCommentWithError(String error) {
    return 'Fai ने टिप्पणी हटवली: $error';
  }

  @override
  String get videoReportedThanks => 'व्हिडिओ रिपोर्ट. धन्यवाद.';

  @override
  String get commentReportedThanks => 'टिप्पणी नोंदवली. धन्यवाद.';

  @override
  String failedToFollowWithError(String error) {
    return 'Faiने अनुसरण केले: $error';
  }

  @override
  String failedToUnfollowWithError(String error) {
    return 'Faiने अनुसरण करणे रद्द केले: $error';
  }

  @override
  String get errorNoImagePath => 'एरर: इमेज पाथ नाही';

  @override
  String get addHashtagsLabel => 'हॅशटॅग जोडा';

  @override
  String get allReviews => 'सर्व रिव्ह्यू';

  @override
  String get deleteAccountCleanupBody =>
      'तुमची profile, पोस्ट, रिव्ह्यू, messages आणि सेव्ह केलेली ॲक्टिव्हिटी वाढीव कालावधीनंतर काढून टाकली जाईल.';

  @override
  String get deleteAccountCleanupTitle => 'काय हटवले जाते';

  @override
  String get deleteAccountConfirmationMessage =>
      'हे 30-दिवसांच्या वाढीव कालावधीनंतर खाते हटविण्याचे शेड्यूल करते. त्यापूर्वी तुम्ही रद्द करू शकता.';

  @override
  String get deleteAccountGracePeriodBody =>
      'पुढील 30 दिवसांसाठी, तुम्ही पुन्हा साइन इन केल्यास आणि हटवणे रद्द केल्यास तुमचे खाते पुनर्संचयित केले जाऊ शकते.';

  @override
  String get deleteAccountGracePeriodTitle => '30-दिवसांचा अतिरिक्त कालावधी';

  @override
  String get deleteAccountNewAccountBody =>
      'हटवणे पूर्ण झाल्यानंतर, तुम्ही त्याच फोन नंबरसह नवीन ViHi खाते तयार करू शकता.';

  @override
  String get deleteAccountNewAccountTitle => 'पुन्हा सुरू';

  @override
  String get deleteAccountScheduling => 'शेड्यूल हटवणे...';

  @override
  String get deleteAccountSignInAgain =>
      'तुमचे खाते हटवण्यासाठी कृपया पुन्हा साइन इन करा.';

  @override
  String get deleteAccountStartError =>
      'खाते हटवणे सुरू करण्यात अक्षम. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get deleteAccountWarningBody =>
      'ही क्रिया अतिरिक्त कालावधीनंतर तुमचे खाते काढून टाकेल. ते पूर्ण होण्यापूर्वी तुम्ही हटवणे रद्द करू शकता.';

  @override
  String get deleteAccountWarningTitle => 'आपण हटविण्यापूर्वी';

  @override
  String get descriptionLabel => 'वर्णन';

  @override
  String descriptionMaxLengthError(int maxLength) {
    return 'वर्णन $maxLength वर्ण किंवा कमी असणे आवश्यक आहे.';
  }

  @override
  String get editGigPost => 'गिग संपादित करा';

  @override
  String get estimatedDurationLabel => 'अंदाजे कालावधी';

  @override
  String get generatedWithAi => 'AI सह व्युत्पन्न';

  @override
  String get gigCurrencyCodeInvalid => 'या गिग साठी चलन निवडा.';

  @override
  String get gigEstimatedAmountInvalid =>
      'या गिग साठी वैध अंदाजे रक्कम प्रविष्ट करा.';

  @override
  String gigEstimatedDurationMaxLengthError(int maxLength) {
    return 'अंदाजे कालावधी $maxLength वर्ण किंवा कमी असणे आवश्यक आहे.';
  }

  @override
  String get gigTitleLabel => 'गिग शीर्षक';

  @override
  String gigTitleMaxLengthError(int maxLength) {
    return 'गिग शीर्षक $maxLength वर्ण किंवा त्यापेक्षा कमी असणे आवश्यक आहे.';
  }

  @override
  String get gigTypeLabel => 'गिग प्रकार';

  @override
  String get gigTypeRequired => 'गिग प्रकार निवडा.';

  @override
  String get eventCategoryLabel => 'श्रेणी';

  @override
  String get eventCategoryMakeup => 'मेकअप';

  @override
  String get eventCategoryDecor => 'सजावट';

  @override
  String get eventCategoryRequired => 'तुमच्या इव्हेंटसाठी एक श्रेणी निवडा.';

  @override
  String get eventTypeLabel => 'इव्हेंट प्रकार';

  @override
  String get eventTypeHint => 'उदा. लग्न, वाढदिवस, स्वागत समारंभ';

  @override
  String get eventDateLabel => 'इव्हेंटची तारीख';

  @override
  String get eventDateHint => 'एक तारीख निवडा';

  @override
  String get eventDateRequired => 'तुमच्या इव्हेंटची तारीख निवडा.';

  @override
  String get budgetRangeLabel => 'बजेट श्रेणी';

  @override
  String get budgetMinHint => 'किमान';

  @override
  String get budgetMaxHint => 'कमाल';

  @override
  String get budgetMinInvalid => '0 पेक्षा जास्त वैध किमान बजेट प्रविष्ट करा.';

  @override
  String get budgetMaxInvalid =>
      'कमाल बजेट किमानपेक्षा जास्त किंवा समान असणे आवश्यक आहे.';

  @override
  String hashtagMaxCountError(int maxCount) {
    return '$maxCount हॅशटॅग पर्यंत जोडा.';
  }

  @override
  String hashtagMaxLengthError(int maxLength) {
    return 'प्रत्येक हॅशटॅग $maxLength किंवा त्यापेक्षा कमी वर्णांचा असणे आवश्यक आहे.';
  }

  @override
  String get highPriority => 'उच्च प्राधान्य';

  @override
  String get hybrid => 'संकरित';

  @override
  String get newGigPost => 'नवीन गिग';

  @override
  String get onsite => 'साइटवर';

  @override
  String phoneEnterDigitRange(int minLength, int maxLength) {
    return '$minLength-$maxLength अंक प्रविष्ट करा';
  }

  @override
  String phoneEnterDigits(int count) {
    return '$count अंक प्रविष्ट करा';
  }

  @override
  String get phoneEnterMobileNumber => 'तुमचा मोबाईल नंबर टाका';

  @override
  String get pleaseAddGigTitle => 'कृपया एक गिग शीर्षक जोडा.';

  @override
  String postDurationOverLimit(String duration) {
    return 'हे पोस्ट कालावधी मर्यादेपेक्षा $duration आहे.';
  }

  @override
  String get profileNoGigsDoneSubtitle => 'पूर्ण झालेले काम येथे दिसेल.';

  @override
  String get profileNoGigsDoneTitle => 'अद्याप गिग पूर्ण झाले नाही';

  @override
  String get profileNoGigsPostedSubtitle =>
      'तुम्ही पोस्ट केलेले गिग येथे दिसतील.';

  @override
  String get profileNoGigsPostedTitle => 'अद्याप कोणतेही गिग पोस्ट नाही';

  @override
  String get profileNoSavedVideosSubtitle =>
      'तुम्ही सेव्ह केलेले व्हिडिओ येथे दिसतील.';

  @override
  String get profileNoSavedVideosTitle =>
      'अद्याप कोणतेही जतन केलेले व्हिडिओ नाहीत';

  @override
  String get profileNoVideosSubtitle => 'या profile वरील पोस्ट येथे दिसतील.';

  @override
  String get profileNoVideosTitle => 'अद्याप कोणतेही व्हिडिओ नाहीत';

  @override
  String get ratingSummaryLoadError => 'रेटिंग सारांश लोड करण्यात अक्षम.';

  @override
  String get recordOwnNarration => 'तुमचे स्वतःचे कथन रेकॉर्ड करा';

  @override
  String get regular => 'नियमित';

  @override
  String get reviewDeleteFailed =>
      'रिव्ह्यू हटवू शकलो नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get reviewDeleteMessage => 'हे रिव्ह्यू कायमचे हटवले जाईल.';

  @override
  String get signOut => 'साइन आउट करा';

  @override
  String get signingOut => 'साइन आउट करत आहे...';

  @override
  String get thisPost => 'हे पोस्ट';

  @override
  String get thisPostUpdate => 'हे पोस्ट अद्यतन';

  @override
  String usingLocation(String label) {
    return '$label वापरणे';
  }

  @override
  String locationDetectAreaForContext(String contextLabel) {
    return 'आम्हाला $contextLabel साठी क्षेत्र शोधण्याची आवश्यकता आहे.';
  }

  @override
  String get locatingYourArea => 'तुमचे क्षेत्र शोधत आहे...';

  @override
  String get addLocation => 'स्थान जोडा';

  @override
  String get detectedAreaOldHelper =>
      'शोधलेले क्षेत्र थोडे जुने आहे. तुम्ही ते ठेवू शकता किंवा नकाशावर परिष्कृत करू शकता.';

  @override
  String get locationBroadHelper =>
      'स्थान विस्तृत असू शकते. तुम्ही हे क्षेत्र ठेवू शकता किंवा नकाशावर परिष्कृत करू शकता.';

  @override
  String get detectedAreaLabel => 'शोधलेले क्षेत्र';

  @override
  String get detectedAreaOldTitle => 'शोधलेले क्षेत्र थोडे जुने आहे';

  @override
  String get locationMayBeBroadTitle => 'स्थान विस्तृत असू शकते';

  @override
  String detectedAreaOldMessage(String label) {
    return 'आम्हाला $label सापडले, परंतु स्थान निराकरण थोडे जुने आहे. तुम्ही ते ठेवू शकता किंवा नकाशावर परिष्कृत करू शकता.';
  }

  @override
  String approximateRadius(String radius) {
    return 'अंदाजे $radius त्रिज्या';
  }

  @override
  String locationMayBeBroadMessage(String label) {
    return 'आम्हाला $label आढळले, परंतु स्थान अद्याप थोडे विस्तृत आहे. तुम्ही हे क्षेत्र ठेवू शकता किंवा नकाशावर परिष्कृत करू शकता.';
  }

  @override
  String get approximateLocationWarning =>
      'तुमचा फोन सध्या अंदाजे स्थान शेअर करत आहे, त्यामुळे हे क्षेत्र नेहमीपेक्षा जास्त विस्तीर्ण असू शकते.';

  @override
  String bestQuoteAmount(String amount) {
    return 'सर्वोत्तम क्वोट: $amount';
  }

  @override
  String completedGigsCount(int count) {
    return '$count गिग पूर्ण झाले';
  }

  @override
  String get uploadFailed => 'अपलोड अयशस्वी';

  @override
  String get confirmContinueMessage => 'तुम्हाला सुरू ठेवायचे आहे का?';

  @override
  String get notNow => 'आता नाही';

  @override
  String get cancelGigQuestion => 'तुम्ही हे गिग का रद्द करत आहात?';

  @override
  String get keepGig => 'गिग ठेवा';

  @override
  String get cancelGigOtherReason => 'इतर कारण';

  @override
  String get cancelGigReasonResolved =>
      'समस्येचे निराकरण झाले / गिग यापुढे आवश्यक नाही';

  @override
  String get cancelGigReasonProviderElsewhere =>
      'इतरत्र एक सेवा प्रदाता सापडला';

  @override
  String get cancelGigReasonProviderNotResponding =>
      'प्रदाता प्रतिसाद देत नाही';

  @override
  String get cancelGigReasonProviderLate => 'प्रदाता उशीरा / विलंबित आहे';

  @override
  String get cancelGigReasonPlansChanged => 'योजनांमध्ये बदल';

  @override
  String get cancelGigReasonBudgetIssue => 'किंमत किंवा बजेट समस्या';

  @override
  String get discardRecordingMessage =>
      'तुमचे वर्तमान रेकॉर्डिंग हटवले जाईल आणि पाठवले जाणार नाही.';

  @override
  String gigOfferReceivedMessage(String gigTitle, String budget) {
    return 'तुम्हाला \"$gigTitle\" साठी गिग ऑफर मिळाली आहे.\nबजेट: $budget\n\nतुम्हाला ही ऑफर स्वीकारायची आहे का?';
  }

  @override
  String get exitEditorProcessingMessage =>
      'प्रक्रिया सुरू आहे. तुम्ही आता सोडल्यास, निर्यात थांबेल आणि बदल टाकून दिले जातील.';

  @override
  String get exitEditorDiscardMessage =>
      'तुम्ही आता सोडल्यास, तुमचे संपादक बदल टाकून दिले जातील.';

  @override
  String videoTooLongMessage(int seconds) {
    return 'तुमचा व्हिडिओ $seconds सेकंदांपेक्षा मोठा आहे. कृपया सुरू ठेवण्यासाठी ते ट्रिम करा.';
  }

  @override
  String get videoEditorDragHandlesSubtitle => 'टाइमलाइनवर हँडल ड्रॅग करा';

  @override
  String get textStylePresetNone => 'काहीही नाही';

  @override
  String get textStylePresetHardShadow => 'कडक सावली';

  @override
  String get textStylePresetNeon => 'निऑन';

  @override
  String get textStylePresetShimmer => 'शिमर';

  @override
  String get textStylePresetHalo => 'हॅलो';

  @override
  String get textStylePresetBlockOffset => 'ब्लॉक ऑफसेट';

  @override
  String get filterPresetNone => 'काहीही नाही';

  @override
  String get filterPresetVintage => 'विंटेज';

  @override
  String get filterPresetBlackAndWhite => 'B&W';

  @override
  String get filterPresetVivid => 'चमकदार';

  @override
  String get filterPresetWarm => 'वॉर्म';

  @override
  String get filterPresetCool => 'कूल';

  @override
  String get splashHeroTitle => 'एखादे कार्य मिळाले?\nव्हिडिओ शूट करा';

  @override
  String get splashStartupSlowTitle => 'ViHi सुरू होण्यासाठी खूप वेळ घेत आहे';

  @override
  String get splashStartupSlowMessage =>
      'कृपया तुमचे इंटरनेट कनेक्शन तपासा आणि पुन्हा प्रयत्न करा. ते अजूनही अडकले असल्यास, ॲप बंद करा आणि पुन्हा उघडा.';

  @override
  String get closeApp => 'ॲप बंद करा';

  @override
  String get loading => 'लोड करत आहे';

  @override
  String get chatUploadStartFailed =>
      'अपलोड सुरू करू शकलो नाही. कृपया ॲप उघडे ठेवा आणि पुन्हा प्रयत्न करा.';

  @override
  String get chooseDocument => 'दस्तऐवज निवडा';

  @override
  String get chooseFromFiles => 'फायलींमधून निवडा';

  @override
  String get choosePhotoOrVideo => 'फोटो किंवा व्हिडिओ निवडा';

  @override
  String get messageSendFailed => 'Message पाठवण्यात अयशस्वी';

  @override
  String get gigContextUnavailable => 'गिग संदर्भ अनुपलब्ध आहे';

  @override
  String get startConversation => 'संभाषण सुरू करा';

  @override
  String get unreadMessages => 'न वाचलेले messages';

  @override
  String sendingMediaProgress(int current, int total) {
    return '$total चा $current पाठवत आहे';
  }

  @override
  String get quickChatTitle => 'द्रुत चॅट';

  @override
  String get quickChatReachedLocation => 'मी त्या ठिकाणी पोहोचलो आहे';

  @override
  String get quickChatWhenShouldArrive => 'मी कधी पोहोचू?';

  @override
  String get quickChatShareExactAddress => 'कृपया अचूक पत्ता शेअर करा';

  @override
  String get quickChatCanYouFixSink => 'तुम्ही माझे सिंक दुरुस्त करू शकता का?';

  @override
  String get quickChatCanYouComeTomorrow => 'उद्या येऊ का?';

  @override
  String get quickChatSimilarWorkBefore =>
      'तुम्ही यापूर्वी असेच काम केले आहे का?';

  @override
  String get sendCurrentLocation => 'वर्तमान स्थान पाठवा';

  @override
  String get scheduleTiming => 'वेळापत्रक करा';

  @override
  String get gigInProgress => 'गिग प्रगतीपथावर आहे';

  @override
  String get gigStartPending => 'गिग प्रारंभ प्रलंबित';

  @override
  String get chatBannerDetailsUnavailable => 'तपशील अनुपलब्ध';

  @override
  String get view => 'पहा';

  @override
  String get connectionRequestMessage =>
      'तुम्ही आणि हा वापरकर्ता प्लॅटफॉर्मवरील कोणत्याही सक्रिय गिग द्वारे कनेक्ट केलेले नाही.';

  @override
  String get allow => 'परवानगी द्या';

  @override
  String get scheduledArrival => 'नियोजित आगमन';

  @override
  String get yesConfirm => 'होय, पुष्टी करा';

  @override
  String get changeTime => 'वेळ बदला';

  @override
  String get selectDateTime => 'तारीख आणि वेळ निवडा';

  @override
  String get scheduleDialogSubtitle => 'गिग साठी योग्य वेळ आणि तारीख निवडा';

  @override
  String get date => 'तारीख';

  @override
  String get time => 'वेळ';

  @override
  String get setScheduleAction => 'सेट करा';

  @override
  String get openCamera => 'कॅमेरा उघडा';

  @override
  String get location => 'स्थान';

  @override
  String get file => 'फाईल';

  @override
  String get couldNotLoadConversations => 'संभाषणे लोड करू शकलो नाही';

  @override
  String get gigCreatedSuccessfully => 'विनंती यशस्वीरित्या पोस्ट केली.';

  @override
  String get gigCreationRetryFailed =>
      'गिग निर्मितीचा पुन्हा प्रयत्न करण्यात अयशस्वी.';

  @override
  String get unableToLoadSharedVideos =>
      'अधिक शेअर केलेले व्हिडिओ लोड करण्यात अक्षम';

  @override
  String get sharedListSyncFailed => 'सामायिक केलेली सूची समक्रमण अयशस्वी';

  @override
  String get trendingHashtags => 'ट्रेंडिंग हॅशटॅग';

  @override
  String get trendingSearches => 'ट्रेंडिंग शोध';

  @override
  String get tryDifferentSearchTerm => 'भिन्न शोध संज्ञा वापरून पहा.';

  @override
  String get useDeviceLocation => 'तुमचे डिव्हाइस स्थान वापरा';

  @override
  String get noNearbyPlacesFound => 'जवळपास कोणतीही ठिकाणे आढळली नाहीत';

  @override
  String get tryMovingMapOrSearchArea =>
      'नकाशा हलवून पहा किंवा भिन्न क्षेत्र शोधण्याचा प्रयत्न करा.';

  @override
  String get selected => 'निवडले';

  @override
  String get googleMapsNotConfigured => 'Google Maps कॉन्फिगर केलेले नाही.';

  @override
  String get googleMapsConfigInstructions =>
      'Add a Google Maps API key and rebuild the app.\n\nAndroid: set GOOGLE_MAPS_ANDROID_API_KEY in .env or android/local.properties.\niOS: set GOOGLE_MAPS_IOS_API_KEY in .env or ios/Flutter/Secrets.xcconfig.';

  @override
  String get musicLibraryTitle => 'संगीत लायब्ररी';

  @override
  String get useAction => 'वापरा';

  @override
  String get mediaPickerNoAlbumsMessage =>
      'तुमच्या डिव्हाइसवरील अल्बम येथे दर्शविले जातील.';

  @override
  String get textTool => 'मजकूर';

  @override
  String get editTool => 'संपादित करा';

  @override
  String get audioTool => 'ऑडिओ';

  @override
  String get filterTool => 'फिल्टर करा';

  @override
  String get addClipsTool => 'क्लिप जोडा';

  @override
  String get close => 'बंद करा';

  @override
  String get quoteSentTitle => 'तुमचे क्वोट पाठवले आहे!';

  @override
  String quoteSentMessage(String amount, String recipientName) {
    return 'तुमचा $amount चा क्वोट या गिग साठी $recipientName वर पाठवला गेला आहे.';
  }

  @override
  String get seePost => 'पोस्ट पहा';

  @override
  String get confirmYourQuote => 'तुमच्या क्वोट ची पुष्टी करा';

  @override
  String get quoteConfirmPrefix =>
      'तुमची खात्री आहे की तुम्ही पैकी एक क्वोट सबमिट करू इच्छिता';

  @override
  String get quoteConfirmSuffix => 'या गिग साठी?';

  @override
  String get whatHappensNext => 'पुढे काय होणार?';

  @override
  String get reportReviewStep => 'आमची टीम तुमचा अहवाल रिव्ह्यू';

  @override
  String get reportActionStep => 'गरज पडल्यास कारवाई केली जाते';

  @override
  String get linkNotFound => 'लिंक सापडली नाही';

  @override
  String get reviewSubmittedTitle => 'रिव्ह्यू सादर केले!';

  @override
  String get reviewSubmittedMessage =>
      'तुमच्या अभिप्रायाबद्दल धन्यवाद. हे इतरांना चांगले निवडण्यात मदत करते.';

  @override
  String get submittedStatus => 'सादर केले';

  @override
  String get noPeopleFound => 'लोक सापडले नाहीत';

  @override
  String get tryDifferentNameOrUsername =>
      'वेगळे नाव किंवा वापरकर्तानाव वापरून पहा.';

  @override
  String get accountDeletionPendingTitle => 'खाते हटवणे प्रलंबित आहे';

  @override
  String accountDeletionPendingMessage(String date) {
    return 'तुमचे खाते $date वर कायमस्वरूपी हटवण्यासाठी शेड्यूल केले आहे. या वाढीव कालावधीत सामान्य ॲप प्रवेशास विराम दिला आहे.';
  }

  @override
  String get noBlockedAccounts => 'कोणतीही ब्लॉक केलेली खाती नाहीत';

  @override
  String get noBlockedAccountsMessage =>
      'तुम्ही ब्लॉक केलेली खाती येथे दिसतील.';

  @override
  String get viewDetails => 'तपशील पहा';

  @override
  String get quotesPlacedEmptyMessage =>
      'तुम्ही अद्याप कोणतेही क्वोट ठेवलेले नाही. गिग एक्सप्लोर करा आणि कोट करणे सुरू करा!';

  @override
  String chatWithUser(String userName) {
    return 'चॅट $userName सह';
  }

  @override
  String ratingsReviewsSummary(int totalRatings, int totalReviews) {
    return '$totalRatings रेटिंग आणि $totalReviews रिव्ह्यू वर आधारित';
  }

  @override
  String get changeUsername => 'वापरकर्तानाव बदला';

  @override
  String get usernameChangeLimitMessage =>
      'तुम्ही तुमचे वापरकर्तानाव दर ३० दिवसांनी एकदाच बदलू शकता.';

  @override
  String nextUsernameChangeAllowed(String date) {
    return 'पुढील बदलाला अनुमती आहे: $date';
  }

  @override
  String get profileNotFound => 'Profile आढळले नाही';

  @override
  String get quotesReceived => 'क्वोट प्राप्त झाले';

  @override
  String get quotesPlaced => 'क्वोट ठेवले';

  @override
  String get noReceivedQuotesYet => 'अद्याप क्वोट प्राप्त झाले नाही';

  @override
  String get quotesFromProfessionalsMessage =>
      'जेव्हा ते येतात तेव्हा व्यावसायिकांकडून क्वोट येथे दिसून येईल.';

  @override
  String get unableToLoadGig => 'गिग लोड करण्यात अक्षम';

  @override
  String get sortByNewest => 'यानुसार क्रमवारी लावा: नवीनतम';

  @override
  String get noActiveQuotesYet => 'अद्याप कोणतेही सक्रिय क्वोट नाही';

  @override
  String get couldNotOpenEditor =>
      'संपादक उघडू शकलो नाही. कृपया पुन्हा एक व्हिडिओ निवडा.';

  @override
  String get couldNotOpenPostDetails =>
      'पोस्ट तपशील उघडू शकलो नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String reportReviewSubtitle(String reviewerName) {
    return '$reviewerName च्या रिव्ह्यू बद्दल काय चुकीचे वाटते ते आम्हाला सांगा.';
  }

  @override
  String get addCommentHint => 'एक टिप्पणी जोडा...';

  @override
  String get startConversationFirstComment =>
      'प्रथम टिप्पणी देऊन संभाषण सुरू करा.';

  @override
  String get videoPlayerNoVideosTitle => 'अद्याप कोणतेही व्हिडिओ नाहीत';

  @override
  String get videoPlayerNoVideosMessage =>
      'नंतर पुन्हा तपासा किंवा त्यांचे पोस्ट पाहण्यासाठी लोकांचे अनुसरण करा.';

  @override
  String get videoPlayerFeedLoadErrorTitle => 'feed लोड करता आला नाही';

  @override
  String get findingMoreVideos => 'आणखी व्हिडिओ शोधत आहे...';

  @override
  String postingToUser(String username) {
    return '@$username वर पोस्ट करत आहे';
  }

  @override
  String get replaceVideo => 'video बदला';

  @override
  String get trimBeforeAddingClip =>
      'दुसरी क्लिप जोडण्यापूर्वी 60s वर ट्रिम करा.';

  @override
  String get videoLimitReachedAddClip =>
      'तुम्ही 60s मर्यादा गाठली आहे. दुसरी क्लिप जोडण्यासाठी ट्रिम करा किंवा हटवा.';

  @override
  String get editClips => 'क्लिप संपादित करा';

  @override
  String get exploreAudio => 'ऑडिओ एक्सप्लोर करा';

  @override
  String get tapToBrowse => 'ब्राउझ करण्यासाठी टॅप करा';

  @override
  String get swipeUpToEdit => 'संपादित करण्यासाठी वर स्वाइप करा';

  @override
  String get timelineTrimHint =>
      'ट्रिम करण्यासाठी ट्रॅकवर टॅप करा. झूम करण्यासाठी पिंच करा.';

  @override
  String get editorTooltipPlay => 'प्ले करा';

  @override
  String get editorTooltipPause => 'विराम द्या';

  @override
  String get editorTooltipUndo => 'पूर्ववत करा';

  @override
  String get editorTooltipRedo => 'पुन्हा करा';

  @override
  String get editorTooltipClose => 'एडिटर बंद करा';

  @override
  String get editorTooltipCollapse => 'प्रिव्ह्यू छोटा करा';

  @override
  String get editorTooltipExport => 'व्हिडिओ एक्सपोर्ट करा';

  @override
  String get editorTooltipDelete => 'हटवा';

  @override
  String get voiceoverTool => 'व्हॉइसओव्हर';

  @override
  String get dragToReorder => 'पुनर्क्रमित करण्यासाठी ड्रॅग करा';

  @override
  String get addVoiceover => 'voiceover जोडा';

  @override
  String get addText => 'मजकूर जोडा';

  @override
  String get noVideo => 'video नाही';

  @override
  String get filtersTool => 'फिल्टर';

  @override
  String get browseRoyaltyFreeTracks => 'रॉयल्टी-मुक्त ट्रॅक ब्राउझ करा';

  @override
  String get recordVoiceover => 'voiceover रेकॉर्ड करा';

  @override
  String get pickFromDeviceGallery => 'डिव्हाइस गॅलरीमधून निवडा';

  @override
  String get redo => 'पुन्हा करा';

  @override
  String get useRecording => 'रेकॉर्डिंग वापरा';

  @override
  String get adjust => 'समायोजित करा';

  @override
  String get brightness => 'चमक';

  @override
  String get contrast => 'कॉन्ट्रास्ट';

  @override
  String get addTool => 'ॲड';

  @override
  String get stickersTool => 'स्टिकर्स';

  @override
  String get reorderTool => 'पुनर्क्रमित करा';

  @override
  String get captionsTool => 'मथळे';

  @override
  String get drawTool => 'काढा';

  @override
  String get adjustTool => 'समायोजित करा';

  @override
  String get linksTool => 'दुवे';

  @override
  String get delete => 'हटवा';

  @override
  String get cropTool => 'पीक';

  @override
  String get splitTool => 'स्प्लिट';

  @override
  String get replaceTool => 'बदला';

  @override
  String get currentLocationSection => 'वर्तमान स्थान';

  @override
  String get defaultAddress => 'डीफॉल्ट पत्ता';

  @override
  String get workRadiusSection => 'कार्य त्रिज्या';

  @override
  String get savedAddressesSection => 'सेव्ह केलेले पत्ते';

  @override
  String get addNew => 'नवीन जोडा';

  @override
  String get work => 'काम';

  @override
  String get accountSetupTitle => 'तुमचे खाते सेट अप करा';

  @override
  String get accountSetupSubtitle =>
      'फक्त काही तपशील, म्हणजे लोकांना कळेल की ते कोणाशी बोलत आहेत.';

  @override
  String get accountSetupDisplayNameLabel => 'दिसणारे नाव';

  @override
  String get accountSetupDisplayNameHint => 'तुमचे नाव';

  @override
  String get accountSetupDisplayNameHelper =>
      'हे तुमच्या profile वर दिसेल. तुम्ही नंतर ते बदलू शकता.';

  @override
  String get accountSetupBirthdayLabel => 'जन्मतारीख';

  @override
  String get accountSetupBirthdayHelper =>
      'तुम्ही ॲप वापरण्यासाठी पुरेसे वयाचे आहात याची खात्री करण्यासाठी ViHi हे वापरते.';

  @override
  String get accountSetupDisplayNameError =>
      'कृपया तुमचे दिसणारे नाव प्रविष्ट करा.';

  @override
  String get accountSetupUsernameError =>
      'वापरकर्ता नाव तयार करता आले नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get firstUseChoiceTitle => 'ViHi रोजची मदत सोपी करते';

  @override
  String get firstUseChoiceSubtitle =>
      'तुम्हाला जे काम करून घ्यायचे आहे त्याचा छोटा व्हिडिओ पोस्ट करा, किंवा जवळपास तुम्ही करू शकता असे काम पहा.';

  @override
  String get firstUseGetHelpTitle => 'गिग पोस्ट करा';

  @override
  String get firstUseGetHelpBody =>
      'तुम्हाला जे काम करून घ्यायचे आहे ते छोट्या व्हिडिओत दाखवा. जवळचे प्रो ऑफर पाठवू शकतात.';

  @override
  String get firstUseFindWorkTitle => 'जवळपास काम शोधा';

  @override
  String get firstUseFindWorkBody =>
      'जवळचे व्हिडिओ tasks पहा, क्वोट पाठवा आणि काम मिळवा.';

  @override
  String get firstUseServiceAcRepair => 'AC दुरुस्ती';

  @override
  String get firstUseServiceHomeCleaning => 'घराची साफसफाई';

  @override
  String get firstUseServiceWaterPurifier => 'वॉटर प्यूरीफायर';

  @override
  String get firstUseClientIntroTitle =>
      'तुम्हाला जे काम करून घ्यायचे आहे ते दाखवा. ऑफर जलद मिळवा.';

  @override
  String get firstUseClientIntroBody =>
      'छोटा व्हिडिओ रेकॉर्ड किंवा अपलोड करा, जेणेकरून जवळचे प्रो task समजून स्पष्ट उत्तर देऊ शकतील.';

  @override
  String get firstUseClientInfoTitle => 'पुढे काय होईल';

  @override
  String get firstUseClientInfoBody =>
      'पोस्ट करण्यापूर्वी स्थान, तातडी आणि बजेटसारखे तपशील जोडण्यात आम्ही मदत करू.';

  @override
  String get firstUseClientCta => 'मला अॅप दाखवा';

  @override
  String get firstUseProIntroTitle => 'जवळपासचे तुम्ही करू शकणारे काम शोधा';

  @override
  String get firstUseProIntroBody =>
      'स्थानिक व्हिडिओ विनंत्या पहा, स्पष्ट क्वोट पाठवा आणि मदत हवी असलेल्या लोकांशी चॅट करा.';

  @override
  String get firstUseProTrustTitle => 'लवकर काम मिळण्यासाठी विश्वास तयार करा';

  @override
  String get firstUseProTrustBody =>
      'तुमचे profile पूर्ण करा आणि नंतर कामाचे व्हिडिओ जोडा, जेणेकरून लोक तुम्हाला निवडतील.';

  @override
  String get firstUseProCta => 'विनंत्या पहा';

  @override
  String get acceptedChatSafetyTitle => 'काम सुरू होण्यापूर्वी';

  @override
  String get acceptedChatSafetyClientStep1Title =>
      'तुम्ही ज्यांना ठेवले आहे त्यांची तपासणी करा';

  @override
  String get acceptedChatSafetyClientStep1Body =>
      'काम सुरू होण्यापूर्वी प्रो profile, क्वोट आणि चॅट तपशील रिव्ह्यू करा.';

  @override
  String get acceptedChatSafetyClientStep2Title =>
      'काम पूर्ण झाल्यानंतर पैसे द्या';

  @override
  String get acceptedChatSafetyClientStep2Body =>
      'काम पूर्ण होऊन तुम्ही समाधानी झाल्यानंतरच पैसे पाठवा.';

  @override
  String get acceptedChatSafetyClientStep3Title => 'समाधान झाल्यावरच पैसे द्या';

  @override
  String get acceptedChatSafetyClientStep3Body =>
      'कधीही ॲडव्हान्स देऊ नका. काम पूर्ण होऊन पैसे दिल्यानंतरच तुमचा कम्प्लीशन कोड सांगा.';

  @override
  String get acceptedChatSafetyProStep1Title => 'कामाचे तपशील निश्चित करा';

  @override
  String get acceptedChatSafetyProStep1Body =>
      'सुरू करण्यापूर्वी चॅट मध्ये वेळ, स्थान, कामाची व्याप्ती आणि किंमत निश्चित करा.';

  @override
  String get acceptedChatSafetyProStep2Title => 'आधी काम पूर्ण करा';

  @override
  String get acceptedChatSafetyProStep2Body =>
      'काम पूर्ण झाल्यानंतरच पूर्णतेची पुष्टी मागा.';

  @override
  String get acceptedChatSafetyProStep3Title => 'सगळे ViHi मध्येच ठेवा';

  @override
  String get acceptedChatSafetyProStep3Body =>
      'दोन्ही बाजूंना काम स्पष्टपणे ट्रॅक करता यावे म्हणून ViHi चॅट वापरा.';

  @override
  String get acceptedChatSafetyGotIt => 'समजले';

  @override
  String get createPostHelpMeChoose => 'निवडण्यात मला मदत करा';

  @override
  String get createPostHelpTitle => 'मी कोणते निवडावे?';

  @override
  String get createPostHelpShareVideoTitle => 'व्हिडिओ शेअर करा';

  @override
  String get createPostHelpShareVideoBody =>
      'अपडेट, कामाचे नमुने, टिप्स किंवा नियमित व्हिडिओंसाठी हे वापरा. लोक पाहू, लाइक, कमेंट आणि शेअर करू शकतात.';

  @override
  String get createPostHelpShareVideoExamples =>
      'छोटी repair tip, कामाचा sample, आधी-नंतरचा व्हिडिओ, किंवा नियमित update.';

  @override
  String get createPostHelpRequestHelpTitle => 'task पोस्ट करा';

  @override
  String get createPostHelpRequestHelpBody =>
      'तुम्हाला काम करून घ्यायचे असेल तेव्हा हे वापरा. जवळचे प्रो ऑफर पाठवू शकतात, तुमच्याशी चॅट करू शकतात आणि कोणाला ठेवायचे ते तुम्ही निवडू शकता.';

  @override
  String get createPostHelpRequestHelpExamples =>
      'AC थंड करत नाही, नळ leak होत आहे, खोली cleaning, furniture assembly, किंवा तुम्हाला करून घ्यायचे कोणतेही काम.';

  @override
  String get createPostHelpExamplesLabel => 'उदाहरणे';

  @override
  String get firstUseFeedClientNudgeTitle => 'task पोस्ट करण्यासाठी तयार?';

  @override
  String get firstUseFeedClientNudgeBody =>
      'छोटा व्हिडिओ task पोस्ट करण्यासाठी प्लसवर टॅप करा. जवळचे प्रो ऑफर पाठवू शकतात.';

  @override
  String get firstUseFeedClientNudgeCta => 'task पोस्ट करा';

  @override
  String get firstUseFeedProNudgeTitle => 'feed मधून काम शोधा';

  @override
  String get firstUseFeedProNudgeBody =>
      'विनंत्या पहा, काम योग्य वाटल्यास क्वोट वर टॅप करा आणि पाठवलेले क्वोट My क्वोट मधून ट्रॅक करा.';

  @override
  String firstUseCoachStepOf(int current, int total) {
    return '$total पैकी पायरी $current';
  }

  @override
  String get firstUseCoachGotIt => 'समजले';

  @override
  String get firstUseCoachClientPostTitle => 'task पोस्ट करा';

  @override
  String get firstUseCoachClientPostBody =>
      'काम करून घ्यायचे असेल तेव्हा प्लस टॅप करा. task पोस्ट करा निवडा आणि जवळच्या प्रो साठी छोटा व्हिडिओ शेअर करा.';

  @override
  String get firstUseCoachClientInboxTitle => 'उत्तरांवर लक्ष ठेवा';

  @override
  String get firstUseCoachClientInboxBody =>
      'messages आणि स्वीकारलेल्या कामाच्या चॅट येथे दिसतील.';

  @override
  String get firstUseCoachClientQuotesTitle => 'ऑफरची तुलना करा';

  @override
  String get firstUseCoachClientQuotesBody =>
      'तुमच्या विनंत्यांवर लोकांनी पाठवलेल्या ऑफर रिव्ह्यू करण्यासाठी क्वोट उघडा.';

  @override
  String get firstUseCoachProQuoteTitle => 'क्वोट पाठवा';

  @override
  String get firstUseCoachProQuoteBody =>
      'विनंती तुमच्या कौशल्यांना जुळत असेल, तर तुमची किंमत आणि message पाठवण्यासाठी क्वोट टॅप करा.';

  @override
  String get firstUseCoachProLanguageTitle => 'भाषेची मदत वापरा';

  @override
  String get firstUseCoachProLanguageBody =>
      'विनंती स्पष्ट समजण्यासाठी captions किंवा मूळ पहा वापरा.';

  @override
  String get firstUseCoachProInboxTitle => 'पोस्टरशी चॅट करा';

  @override
  String get firstUseCoachProInboxBody =>
      'कोणी उत्तर दिले किंवा तुमचा क्वोट स्वीकारला, तर संभाषण येथे दिसते.';

  @override
  String get firstUseCoachProQuotesTitle => 'तुमचे क्वोट ट्रॅक करा';

  @override
  String get firstUseCoachProQuotesBody =>
      'पाठवलेले क्वोट, स्वीकारलेले काम आणि follow-up पाहण्यासाठी My क्वोट उघडा.';

  @override
  String get firstUseMediaPickerNudgeTitle => 'स्पष्ट व्हिडिओने सुरुवात करा';

  @override
  String get firstUseMediaPickerNudgeBody =>
      'समस्या रेकॉर्ड करा किंवा काय करायचे आहे ते दाखवणारा छोटा व्हिडिओ निवडा.';

  @override
  String get firstUsePostDetailsNudgeTitle => 'पोस्ट करण्यापूर्वी रिव्ह्यू करा';

  @override
  String get firstUsePostDetailsNudgeBody =>
      'शीर्षक, वर्णन, स्थान, तातडी आणि बजेट तपासा. लाइव्ह होण्यापूर्वी तुम्ही काहीही संपादित करू शकता.';

  @override
  String get firstUseInboxNudgeTitle => 'कामाच्या चॅट्स येथे ठेवा';

  @override
  String get firstUseInboxNudgeBody =>
      'प्रश्न, ऑफर आणि स्वीकारलेली कामे इनबॉक्समध्ये राहतात, जेणेकरून दोन्ही बाजू संभाषण ट्रॅक करू शकतील.';

  @override
  String get firstUseQuotesNudgeTitle => 'ऑफर आणि क्वोट ट्रॅक करा';

  @override
  String get firstUseQuotesNudgeBody =>
      'तुमच्या विनंत्यांवरील ऑफरची तुलना करण्यासाठी प्राप्त विभाग वापरा. तुम्ही पाठवलेले क्वोट व्यवस्थापित करण्यासाठी पाठवलेले विभाग वापरा.';

  @override
  String get firstUseProfileTrustNudgeTitle => 'लवकर विश्वास तयार करा';

  @override
  String get firstUseProfileTrustNudgeBody =>
      'फोटो, profile तपशील आणि कामाचे व्हिडिओ जोडा, जेणेकरून लोक तुम्हाला निवडताना आत्मविश्वास वाटेल.';

  @override
  String get firstUseProfileTrustNudgeCta => 'profile संपादित करा';

  @override
  String get workflowActionRequestStart => 'काम सुरू करा';

  @override
  String get workflowActionApproveStart => 'सुरुवात मंजूर करा';

  @override
  String get workflowActionImFinished => 'काम पूर्ण झाले';

  @override
  String get workflowActionPay => 'पैसे द्या';

  @override
  String workflowActionPayAmount(String amount) {
    return '$amount द्या';
  }

  @override
  String get workflowActionLeaveReview => 'रिव्ह्यू लिहा';

  @override
  String get workflowActionViewGig => 'गिग पहा';

  @override
  String get workflowActionDeclineQuote => 'क्वोट नाकारा';

  @override
  String get workflowActionContinue => 'सुरू ठेवा';

  @override
  String get workflowHeadlineQuoteAccepted => 'क्वोट स्वीकारले';

  @override
  String get workflowHeadlineHireConfirmed => 'हायर निश्चित';

  @override
  String get workflowHeadlineStartRequested => 'सुरुवातीची विनंती';

  @override
  String get workflowHeadlineInProgress => 'काम सुरू आहे';

  @override
  String get workflowHeadlineWorkFinished => 'काम पूर्ण';

  @override
  String get workflowHeadlineCompleted => 'गिग पूर्ण झाले';

  @override
  String get workflowHeadlineCancelled => 'गिग रद्द झाले';

  @override
  String get workflowHeadlineCancellationRequested => 'रद्द करण्याची विनंती';

  @override
  String get workflowHeadlineSuperseded => 'दुसऱ्या प्रोला हायर केले';

  @override
  String get workflowHeadlineUpdate => 'गिग अपडेट';

  @override
  String workflowBodyAwaitingHireClient(String name) {
    return 'तुम्ही $name यांचे क्वोट शॉर्टलिस्ट केले. चॅटमध्ये तपशील निश्चित करा, मग हायर करा किंवा नाकारा.';
  }

  @override
  String workflowBodyAwaitingHirePro(String name) {
    return '$name यांनी तुमचे क्वोट स्वीकारले. ते हायर करण्याची वाट पाहत आहोत.';
  }

  @override
  String workflowBodyAwaitingStartPro(String name) {
    return '$name यांनी तुम्हाला हायर केले. तयार असाल तेव्हा काम सुरू करा.';
  }

  @override
  String workflowBodyAwaitingStartClient(String name) {
    return '$name हायर झाले आहेत. ते काम सुरू करण्याची वाट पाहत आहोत.';
  }

  @override
  String workflowBodyStartApprovalClient(String name) {
    return '$name सुरू करण्यास तयार आहेत. तयार असाल तेव्हा सुरुवात मंजूर करा.';
  }

  @override
  String workflowBodyStartApprovalPro(String name) {
    return 'सुरुवातीची विनंती पाठवली. $name यांच्या मंजुरीची वाट पाहत आहोत.';
  }

  @override
  String workflowBodyInProgressPro(String name) {
    return '$name यांनी सुरुवात मंजूर केली. काम तपासणीसाठी तयार झाल्यावर \'काम पूर्ण झाले\' दाबा.';
  }

  @override
  String workflowBodyInProgressClient(String name) {
    return '$name यांनी काम सुरू केले. पूर्ण झाल्यावर ते तुम्हाला कळवतील.';
  }

  @override
  String workflowBodyFinishedClient(String name) {
    return '$name म्हणतात की काम पूर्ण झाले. तपासा, मग पैसे देऊन गिग पूर्ण करा.';
  }

  @override
  String workflowBodyFinishedClientWithPrice(String name, String price) {
    return '$name म्हणतात की काम पूर्ण झाले. तपासा, मग $price देऊन गिग पूर्ण करा.';
  }

  @override
  String workflowBodyFinishedPro(String name) {
    return '$name काम तपासून गिग पूर्ण करण्याची वाट पाहत आहोत.';
  }

  @override
  String get workflowBodyCompletedReview =>
      'गिग पूर्ण झाले. तयार असाल तेव्हा रिव्ह्यू लिहा.';

  @override
  String get workflowBodyCompleted => 'गिग पूर्ण झाले.';

  @override
  String get workflowBodyCancelled => 'हे गिग रद्द करण्यात आले.';

  @override
  String get workflowBodyCancellationRequestedSelf =>
      'रद्द करण्याची विनंती पाठवली. सपोर्टच्या पुनरावलोकनाची वाट पाहत आहोत.';

  @override
  String workflowBodyCancellationRequestedPeer(String name) {
    return '$name यांनी हे गिग रद्द करण्याची विनंती केली. सपोर्टच्या पुनरावलोकनाची वाट पाहत आहोत.';
  }

  @override
  String workflowBodySuperseded(String name) {
    return '$name यांनी या गिगसाठी दुसऱ्या प्रोला हायर केले.';
  }

  @override
  String get workflowBodyFallback => 'नवीनतम अपडेटसाठी गिग उघडा.';

  @override
  String workflowPriceQuote(String price) {
    return 'क्वोट किंमत: $price';
  }

  @override
  String workflowPriceFinal(String price) {
    return 'अंतिम किंमत: $price';
  }

  @override
  String workflowPriceYourQuote(String price) {
    return 'तुमचे क्वोट: $price';
  }

  @override
  String workflowPriceThisQuote(String price) {
    return 'हे क्वोट: $price';
  }

  @override
  String workflowPriceGeneric(String price) {
    return 'किंमत: $price';
  }

  @override
  String get workflowPeerFallbackName => 'ते';

  @override
  String workflowSnackbarHired(String name) {
    return '$name यांना हायर केले';
  }

  @override
  String get workflowSnackbarQuoteDeclined => 'क्वोट नाकारले';

  @override
  String get workflowSnackbarStartRequested => 'सुरुवातीची विनंती पाठवली';

  @override
  String get workflowSnackbarStarted => 'गिग सुरू झाले';

  @override
  String workflowSnackbarFinishRequested(String name) {
    return 'काम पूर्ण म्हणून चिन्हांकित. $name यांची वाट पाहत आहोत.';
  }

  @override
  String get workflowSnackbarUpdated => 'गिग अपडेट झाले';

  @override
  String workflowPayConfirmTitle(String amount) {
    return '$amount द्यायचे?';
  }

  @override
  String workflowPayConfirmBody(String amount, String name) {
    return 'यामुळे $amount सुरक्षित-राखणीतून $name यांना दिले जाते आणि बुकिंग पूर्ण होते.';
  }

  @override
  String get escrowBookingTitle => 'ही बुकिंग सुरक्षित करा';

  @override
  String escrowBookingSubtitle(String name) {
    return '$name यांची पुष्टी करण्यासाठी आता ॲडव्हान्स भरा. ते सुरक्षित-राखणीत (एस्क्रो) जपून ठेवले जाते.';
  }

  @override
  String get escrowBookingServiceRow => 'सेवेची किंमत';

  @override
  String get escrowBookingFeeRow => 'प्लॅटफॉर्म शुल्क';

  @override
  String get escrowBookingTotalRow => 'आता भरायची एकूण रक्कम';

  @override
  String escrowBookingProtection(String name) {
    return 'तुमचे पैसे ViHi कडे सुरक्षितपणे राखून ठेवले जातात आणि काम पूर्ण झाल्यावरच $name यांना दिले जातात.';
  }

  @override
  String escrowBookingPayCta(String amount) {
    return '$amount सुरक्षितपणे भरा';
  }

  @override
  String get mockCheckoutTitle => 'सुरक्षित चेकआउट';

  @override
  String get mockCheckoutTestModeBanner => 'चाचणी मोड — खरे पैसे जात नाहीत';

  @override
  String get mockCheckoutAmountCaption => 'भरायची रक्कम';

  @override
  String mockCheckoutPayCta(String amount) {
    return '$amount भरा';
  }

  @override
  String get mockCheckoutCancel => 'पेमेंट रद्द करा';

  @override
  String get escrowCheckoutCancelled =>
      'पेमेंट रद्द केले — तुमची बुकिंग अद्याप पुष्टी झालेली नाही.';

  @override
  String escrowAdvancePaid(String name) {
    return 'ॲडव्हान्स भरला — $name आता काम सुरू करू शकतात.';
  }

  @override
  String get workflowActionPayAdvance => 'ॲडव्हान्स भरा';

  @override
  String workflowActionPayAdvanceAmount(String amount) {
    return '$amount ॲडव्हान्स भरा';
  }

  @override
  String get workflowActionRaiseDispute => 'समस्येची तक्रार करा';

  @override
  String get workflowSnackbarDisputeRaised =>
      'तक्रार नोंदवली — आमची टीम तिचे पुनरावलोकन करेल.';

  @override
  String get workflowDisputeTitle => 'समस्येची तक्रार करा';

  @override
  String workflowDisputeHint(String name) {
    return '$name यांच्याबाबत काय चुकले ते आम्हाला सांगा. आम्ही याकडे लक्ष देत असताना तुमचे पेमेंट सुरक्षित-राखणीत (एस्क्रो) सुरक्षित राहते.';
  }

  @override
  String get workflowDisputeFieldHint => 'समस्येचे वर्णन करा';

  @override
  String get workflowDisputeSubmit => 'तक्रार सबमिट करा';

  @override
  String get workflowHeadlineAwaitingAdvance => 'पुष्टी करण्यासाठी भरा';

  @override
  String get workflowHeadlineDisputeRaised => 'पुनरावलोकनाधीन';

  @override
  String workflowBodyAwaitingAdvanceClient(String name) {
    return '$name यांची पुष्टी करण्यासाठी आणि बुकिंग निश्चित करण्यासाठी ॲडव्हान्स भरा.';
  }

  @override
  String workflowBodyAwaitingAdvanceClientWithPrice(String name, String price) {
    return '$name यांची पुष्टी करण्यासाठी आणि बुकिंग निश्चित करण्यासाठी $price भरा.';
  }

  @override
  String workflowBodyAwaitingAdvancePro(String name) {
    return '$name यांनी ॲडव्हान्स भरून बुकिंगची पुष्टी करण्याची वाट पाहत आहोत.';
  }

  @override
  String workflowBodyDisputeRaised(String name) {
    return 'आमची टीम $name यांच्यासह या बुकिंगचे पुनरावलोकन करत आहे. प्रकरण निकाली होईपर्यंत तुमचे पेमेंट सुरक्षित-राखणीत (एस्क्रो) राहते.';
  }

  @override
  String get escrowChipPending => 'ॲडव्हान्स प्रलंबित';

  @override
  String get escrowChipHeld => 'सुरक्षित-राखणीत';

  @override
  String get escrowChipReleasing => 'देत आहे';

  @override
  String get escrowChipPaidOut => 'देय दिले';

  @override
  String get escrowChipRefunded => 'परतावा दिला';

  @override
  String get escrowChipFailed => 'पेमेंट अयशस्वी';

  @override
  String get categoryMakeup => 'मेकअप';

  @override
  String get categoryDecor => 'सजावट';

  @override
  String get becomeProviderTitle => 'प्रोव्हायडर बना';

  @override
  String get becomeProviderSubtitle =>
      'इव्हेंट बुकिंग मिळवण्यासाठी तुमची प्रोव्हायडर profile सेट करा. तुम्ही नंतर सर्वकाही संपादित करू शकता.';

  @override
  String get becomeProviderCategoriesLabel => 'तुम्ही काय ऑफर करता?';

  @override
  String get becomeProviderHeadlineLabel => 'तुमचे हेडलाइन';

  @override
  String get becomeProviderHeadlineHint =>
      'उदा. ब्रायडल मेकअप आर्टिस्ट · 8 वर्षे';

  @override
  String becomeProviderServiceAreaNote(String city) {
    return 'तुम्हाला $city मध्ये बुकिंग मिळतील.';
  }

  @override
  String get becomeProviderKycNote =>
      'तुमचे ViHi पडताळणी पुढे चालू राहते — कोणतेही अतिरिक्त कागदपत्र नाही.';

  @override
  String get becomeProviderCta => 'लाइव्ह व्हा';

  @override
  String get becomeProviderError =>
      'तुमची प्रोव्हायडर profile सेट करता आली नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get becomeProviderSuccess =>
      'तुम्ही लाइव्ह आहात! क्लायंट आता तुम्हाला शोधू आणि बुक करू शकतात.';

  @override
  String get modeSwitchSectionTitle => 'यांच्या रूपात काम करत आहात';

  @override
  String get modeSwitchSubtitle =>
      'सेवा बुक करणे आणि सेवा देणे यांच्यात स्विच करा.';

  @override
  String get modeClient => 'क्लायंट';

  @override
  String get modeProvider => 'प्रोव्हायडर';

  @override
  String get modeSwitchToClient => 'क्लायंट दृश्य';

  @override
  String get providerStatusLive => 'लाइव्ह';

  @override
  String get providerStatusOnboarding => 'सेट करत आहे';

  @override
  String get providerDashboardTitle => 'डॅशबोर्ड';

  @override
  String providerDashboardGreeting(String name) {
    return 'नमस्कार $name 👋';
  }

  @override
  String get providerDashboardGreetingPlain => 'पुन्हा स्वागत आहे 👋';

  @override
  String get providerDashboardCompletedBookings => 'पूर्ण झालेल्या बुकिंग';

  @override
  String get providerDashboardCategories => 'सेवा श्रेणी';

  @override
  String get providerDashboardYourWork => 'तुमचे काम';

  @override
  String get providerDashboardBrowseRequests => 'खुल्या विनंत्या';

  @override
  String get providerDashboardBrowseRequestsHint =>
      'क्वोट देण्यासाठी नवीन इव्हेंट शोधा';

  @override
  String get providerDashboardMyQuotes => 'माझे क्वोट';

  @override
  String get providerDashboardMyQuotesHint => 'तुम्ही पाठवलेले क्वोट';

  @override
  String get providerDashboardMyJobs => 'माझी कामे';

  @override
  String get providerDashboardMyJobsHint => 'सक्रिय आणि पूर्ण झालेल्या बुकिंग';

  @override
  String get providerDashboardEditProfile => 'माझी profile संपादित करा';

  @override
  String get providerDashboardEditProfileHint => 'हेडलाइन, फोटो आणि तपशील';

  @override
  String get providerDashboardMyStorefront => 'माझे स्टोअरफ्रंट';

  @override
  String get providerDashboardMyStorefrontHint =>
      'तुमचे सार्वजनिक पेज पाहा आणि शेअर करा';

  @override
  String get storefrontLoadError =>
      'हे स्टोअरफ्रंट लोड करता आले नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get storefrontNotProvider => 'हा वापरकर्ता अद्याप सेवा देत नाही.';

  @override
  String storefrontReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिव्ह्यू',
      one: '1 रिव्ह्यू',
    );
    return '$_temp0';
  }

  @override
  String get storefrontPortfolio => 'पोर्टफोलिओ';

  @override
  String get storefrontBookCta => 'या प्रोव्हायडरला बुक करा';

  @override
  String get categoryBrowseTitle => 'प्रोव्हायडर ब्राउझ करा';

  @override
  String get categoryBrowseSubtitle =>
      'तुमच्या समारंभासाठी विश्वासू प्रोव्हायडर शोधा.';

  @override
  String get clientAccountTitle => 'खाते';

  @override
  String get clientAccountSubtitle =>
      'तुमच्या बुकिंग आणि जतन केलेले प्रोव्हायडर';

  @override
  String get clientAccountBookings => 'माझ्या बुकिंग';

  @override
  String get clientAccountSavedProviders => 'जतन केलेले प्रोव्हायडर';

  @override
  String get clientAccountMyReviews => 'मी दिलेले रिव्ह्यू';

  @override
  String get clientAccountEditProfile => 'profile संपादित करा';

  @override
  String get clientAccountMyStorefront => 'माझे स्टोअरफ्रंट';

  @override
  String get savedProvidersError =>
      'जतन केलेले प्रोव्हायडर लोड करता आले नाहीत. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get savedProvidersEmpty =>
      'तुम्ही अद्याप कोणताही प्रोव्हायडर जतन केलेला नाही. येथे जतन करण्यासाठी स्टोअरफ्रंटवरील हृदयावर टॅप करा.';

  @override
  String get untitledGig => 'शीर्षक नसलेले गिग';

  @override
  String get noDescriptionProvided => 'वर्णन दिलेले नाही.';

  @override
  String get unableToLoadQuote => 'क्वोट लोड करता आले नाही';

  @override
  String quotesReceivedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count क्वोट मिळाली',
      one: '1 क्वोट मिळाले',
    );
    return '$_temp0';
  }

  @override
  String get quoteActionShortlist => 'शॉर्टलिस्ट करा आणि चॅट करा';

  @override
  String get declineQuoteConfirmTitle => 'हे क्वोट नाकारायचे?';

  @override
  String get declineQuoteConfirmBody => 'यामुळे हे क्वोट बंद होईल.';

  @override
  String get hireConfirmSafetyNote =>
      'काम पूर्ण झाल्यावर फक्त रोखीनेच पैसे द्या. कधीही ॲडव्हान्स देऊ नका.';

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
    return 'काम पूर्ण होऊन पैसे दिल्यानंतरच हा कोड $name यांना सांगा.';
  }

  @override
  String get workflowActionEnterCode => 'कम्प्लीशन कोड टाका';

  @override
  String workflowEnterCodeHint(String name) {
    return 'काम तपासून पैसे दिल्यानंतर $name यांच्याकडून 4 अंकी कोड मागा.';
  }

  @override
  String workflowEnterCodeError(String name) {
    return 'हा कोड बरोबर नाही. $name यांच्याशी तपासून पुन्हा प्रयत्न करा.';
  }

  @override
  String get workflowEnterCodeLocked =>
      'खूप वेळा चुकीचे प्रयत्न झाले. हे गिग पूर्ण करण्यासाठी सपोर्टशी संपर्क करा.';

  @override
  String get workflowActionReportNotPaid => 'पैसे मिळाले नाहीत असे कळवा';

  @override
  String get workflowNotPaidConfirmTitle => 'पैसे मिळाले नाहीत असे कळवायचे?';

  @override
  String workflowNotPaidConfirmBody(String name) {
    return 'काम पूर्ण होऊनही $name यांनी पैसे दिले नसतील तरच हे वापरा. सपोर्ट पुनरावलोकन करेल.';
  }

  @override
  String workflowBodyNotPaidPro(String name) {
    return 'तुम्ही पैसे मिळाले नाहीत असे कळवले. सपोर्ट पुनरावलोकन करेल. $name अजूनही पैसे देऊन कोड सांगून पूर्ण करू शकतात.';
  }

  @override
  String workflowBodyNotPaidClient(String name) {
    return '$name यांनी पैसे मिळाले नाहीत असे कळवले. रोखीने पैसे देऊन तुमचा कम्प्लीशन कोड सांगा, किंवा सपोर्टशी संपर्क करा.';
  }

  @override
  String get workflowSnackbarNotPaidReported =>
      'रिपोर्ट पाठवला. सपोर्ट पुनरावलोकन करेल.';

  @override
  String get gigPostBlockedUnpaid =>
      'तुमच्या एका गिगमध्ये पैसे मिळाले नाहीत असा रिपोर्ट आहे. नवीन गिग पोस्ट करण्यापूर्वी ते सोडवा.';

  @override
  String get workflowActionProposePrice => 'नवीन किंमत सुचवा';

  @override
  String get workflowActionAcceptPrice => 'नवीन किंमत स्वीकारा';

  @override
  String get workflowActionDeclinePrice => 'सध्याची किंमत ठेवा';

  @override
  String get workflowProposePriceTitle => 'नवीन किंमत सुचवा';

  @override
  String workflowProposePriceHint(String name) {
    return 'किंमत बदलण्यापूर्वी तुम्ही आणि $name दोघांची सहमती हवी.';
  }

  @override
  String workflowProposedPriceLabel(String price) {
    return 'सुचवलेली किंमत: $price';
  }

  @override
  String workflowProposedPricePendingYou(String name) {
    return 'तुमच्या सुचवलेल्या किमतीवर $name यांच्या उत्तराची वाट पाहत आहोत.';
  }

  @override
  String workflowProposedPricePendingPeer(String name) {
    return '$name यांनी ही किंमत सुचवली. स्वीकारा किंवा सध्याची किंमत ठेवा.';
  }

  @override
  String workflowAcceptPriceConfirmBody(String price) {
    return 'सहमत किंमत $price होईल. काम पूर्ण झाल्यावर फक्त रोखीनेच पैसे द्या.';
  }

  @override
  String get workflowSnackbarPriceProposed => 'नवीन किंमत मंजुरीसाठी पाठवली';

  @override
  String get workflowSnackbarPriceAccepted => 'किंमत अपडेट झाली';

  @override
  String get workflowSnackbarPriceDeclined => 'सध्याची किंमत ठेवली';

  @override
  String get workflowActionCancelPrice => 'किंमत बदल रद्द करा';

  @override
  String get workflowSnackbarPriceCancelled => 'किंमत बदल रद्द केला';

  @override
  String get workflowPriceEventProposedTitle => 'नवीन किंमत प्रस्तावित';

  @override
  String get workflowPriceEventAcceptedTitle => 'किंमत अद्यतनित';

  @override
  String get workflowPriceEventDeclinedTitle => 'किंमत बदल नाकारला';

  @override
  String get workflowPriceEventCancelledTitle => 'किंमत बदल रद्द केला';

  @override
  String workflowPriceEventProposedBody(String name, String price) {
    return '$name ने या गिगसाठी $price प्रस्तावित केले.';
  }

  @override
  String workflowPriceEventProposedBodyPlain(String name) {
    return '$name ने या गिगसाठी नवीन किंमत प्रस्तावित केली.';
  }

  @override
  String workflowPriceEventAcceptedBody(String price) {
    return 'मान्य केलेली किंमत आता $price आहे.';
  }

  @override
  String get workflowPriceEventAcceptedBodyPlain =>
      'नवीन किंमत स्वीकारली गेली.';

  @override
  String get workflowPriceEventDeclinedBody => 'सध्याची किंमत कायम राहते.';

  @override
  String get workflowPriceEventCancelledBody =>
      'किंमत बदल रद्द करण्यात आला — सध्याची किंमत कायम राहते.';

  @override
  String workflowFinishCodeHint(String name) {
    return '$name च्या चॅटमध्ये दाखवलेला पूर्णता कोड त्यांना विचारा, नंतर पूर्ण करण्यासाठी तो प्रविष्ट करा.';
  }

  @override
  String get workflowFinishCodeCooldown =>
      'खूप वेळा चुकीचे कोड. थोडा वेळ थांबा, नंतर पुन्हा प्रयत्न करा.';

  @override
  String workflowFinishCodeError(String name) {
    return 'तो कोड जुळत नाही. $name सोबत तपासा आणि पुन्हा प्रयत्न करा.';
  }

  @override
  String get workflowPaySheetTitle => 'पेमेंट नोंदवा';

  @override
  String workflowPaySheetTitleAmount(String amount) {
    return '$amount द्या';
  }

  @override
  String workflowPaySheetSubtitle(String name) {
    return 'तुम्ही $name ला कसे पैसे दिले? यामुळे गिग पूर्ण होते.';
  }

  @override
  String get workflowPayOnline => 'UPI / ऑनलाइनद्वारे पैसे द्या';

  @override
  String get workflowPayOnlineHint => 'UPI, कार्ड किंवा वॉलेटद्वारे दिले';

  @override
  String get workflowPayCash => 'रोख पैसे द्या';

  @override
  String get workflowPayCashHint => 'प्रत्यक्ष भेटून रोखीने दिले';

  @override
  String get workflowProofLabel => 'कामाचे फोटो';

  @override
  String get chatOffPlatformWarning =>
      'तुमच्या सुरक्षेसाठी चॅट आणि पेमेंट ViHi मध्येच ठेवा. काम पूर्ण झाल्यावर फक्त रोखीनेच पैसे द्या — कधीही ॲडव्हान्स देऊ नका.';

  @override
  String get reportReviewReasonExtortion =>
      'रिव्ह्यू धमकी किंवा वसुलीसाठी वापरला गेला';

  @override
  String workflowProofHint(String name) {
    return 'पूर्ण झालेल्या कामाचे 3 पर्यंत फोटो जोडा (ऐच्छिक). $name यांनी समस्या कळवली तर हे सपोर्टला उपयोगी पडतात.';
  }

  @override
  String get workflowProofAddPhotos => 'फोटो जोडा';

  @override
  String get workflowProofUploadFailed =>
      'फोटो अपलोड होऊ शकले नाहीत. पुन्हा प्रयत्न करा, किंवा ते काढून फोटोशिवाय पूर्ण करा.';

  @override
  String get cancelBookingConfirmTitle => 'बुकिंग रद्द करायची?';

  @override
  String get keepBookingAction => 'राहू द्या';

  @override
  String get cancelBookingAction => 'बुकिंग रद्द करा';

  @override
  String get bookingScreenTitle => 'बुकिंग';

  @override
  String get reviewNoteHint => 'कसे झाले ते सांगा (पर्यायी)';

  @override
  String get jobScreenTitle => 'काम';

  @override
  String get completionCodeHint => '0000';

  @override
  String get fromPriceLabel => 'पासून';

  @override
  String get cancelBookingPolicyBody =>
      'रद्दीकरण धोरणानुसार तुमचे एस्क्रो पेमेंट परत केले जाईल.';
}
