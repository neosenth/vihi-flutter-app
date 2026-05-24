// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get appName => 'ViHi';

  @override
  String get continueButton => 'આગળ વધો';

  @override
  String get cancel => 'રદ કરો';

  @override
  String get skip => 'છોડી દો';

  @override
  String get save => 'સાચવો';

  @override
  String get done => 'સંપન્ન';

  @override
  String get next => 'આગળ';

  @override
  String get back => 'પાછળ';

  @override
  String get search => 'શોધો';

  @override
  String get home => 'હોમ';

  @override
  String get discover => 'શોધો';

  @override
  String get retry => 'ફરી પ્રયાસ કરો';

  @override
  String get chooseLanguageTitle => 'તમારી ભાષા\nપસંદ કરો';

  @override
  String get chooseLanguageSubtitle =>
      'આગળ વધવા માટે તમારી પસંદગીની ભાષા પસંદ કરો. આ એપની માહિતી અપડેટ કરશે.';

  @override
  String get searchLanguage => 'ભાષા શોધો';

  @override
  String get phoneScreenTitle => 'તમારો ફોન નંબર\nદાખલ કરો';

  @override
  String get phoneScreenSubtitle => 'અમે તમને એક વેરિફિકેશન કોડ મોકલીશું';

  @override
  String get otpTitle => 'OTP દાખલ કરો';

  @override
  String get otpSubtitle => 'તમારા ફોન પર 6 અંકનો કોડ આવ્યો હશે';

  @override
  String get resendCode => 'કોડ ફરીથી મોકલો';

  @override
  String resendCodeIn(int seconds) {
    return '$seconds સેકન્ડમાં કોડ ફરીથી મોકલો';
  }

  @override
  String get didNotReceiveCode => 'કોડ નથી મળ્યો?';

  @override
  String get splashTitle => 'ViHi માં સ્વાગત છે';

  @override
  String get splashSubtitle => 'જોડાઓ, શેર કરો, પ્રેરિત કરો';

  @override
  String get getStarted => 'શરૂ કરો';

  @override
  String get onboardingNameTitle => 'તમારું નામ શું છે?';

  @override
  String get onboardingNameSubtitle =>
      'તમારું નામ ઉમેરો જેથી અન્ય લોકો તમને શોધી શકે';

  @override
  String get firstName => 'પ્રથમ નામ';

  @override
  String get lastName => 'અટક';

  @override
  String get onboardingDobTitle => 'તમારો જન્મદિવસ ક્યારે છે?';

  @override
  String get onboardingDobSubtitle =>
      'ViHi uses your birthday to confirm you meet the 18+ requirement and personalize your experience.';

  @override
  String get minimumAgeRequirement => 'You must be at least 18 to use ViHi.';

  @override
  String get selectDate => 'તારીખ પસંદ કરો';

  @override
  String get onboardingProfileTitle => 'તમારી પ્રોફાઇલ સેટ કરો';

  @override
  String get onboardingProfileSubtitle =>
      'તમારી પ્રોફાઇલ પૂર્ણ કરવા માટે ફોટો અને યુઝરનેમ ઉમેરો';

  @override
  String get username => 'યુઝરનેમ';

  @override
  String get usernameAvailable => 'યુઝરનેમ ઉપલબ્ધ છે';

  @override
  String get usernameTaken => 'યુઝરનેમ પહેલેથી લેવાયેલું છે';

  @override
  String get addPhoto => 'ફોટો ઉમેરો';

  @override
  String get changePhoto => 'ફોટો બદલો';

  @override
  String get onboardingPermissionsTitle => 'પરવાનગીઓ સક્ષમ કરો';

  @override
  String get onboardingPermissionsSubtitle =>
      'આ પરવાનગીઓ અમને વધુ સારો અનુભવ આપવામાં મદદ કરે છે';

  @override
  String get cameraPermission => 'કેમેરા';

  @override
  String get cameraPermissionDesc => 'ફોટા અને વીડિયો લો';

  @override
  String get microphonePermission => 'માઇક્રોફોન';

  @override
  String get microphonePermissionDesc => 'વીડિયો માટે ઓડિયો રેકોર્ડ કરો';

  @override
  String get notificationPermission => 'સૂચનાઓ';

  @override
  String get notificationPermissionDesc => 'તાજી પ્રવૃત્તિઓથી અપડેટ રહો';

  @override
  String get allowAll => 'બધું મંજૂર કરો';

  @override
  String get onboardingFollowTitle => 'તમારા ઓળખીતા લોકો';

  @override
  String get onboardingFollowSubtitle =>
      'શરૂ કરવા માટે કેટલાક એકાઉન્ટ્સને ફોલો કરો';

  @override
  String get follow => 'ફોલો કરો';

  @override
  String get following => 'ફોલો કરી રહ્યા છો';

  @override
  String get profileTitle => 'પ્રોફાઇલ';

  @override
  String get settings => 'સેટિંગ્સ';

  @override
  String get gigRadius => 'ગિગ વિસ્તાર';

  @override
  String get showOnlyNearbyGigs => 'ફક્ત નજીકની ગિગ્સ બતાવો';

  @override
  String get gigRadiusPreferenceSubtitle =>
      'ઝડપી મુસાફરી માટે તમારી નોકરી શોધને નજીકના વિસ્તાર સુધી મર્યાદિત કરે છે.';

  @override
  String gigRadiusValue(int value) {
    return '$value કિમી';
  }

  @override
  String get turnOnCaptions => 'કૅપ્શન ચાલુ કરો';

  @override
  String get showCaptionsWhileWatchingVideos => 'વીડિયો જોતી વખતે કૅપ્શન બતાવો';

  @override
  String get captionSize => 'કૅપ્શન કદ';

  @override
  String get captionSizeSmall => 'નાનું';

  @override
  String get captionSizeDefault => 'ડિફૉલ્ટ';

  @override
  String get captionSizeMedium => 'મધ્યમ';

  @override
  String get captionSizeLarge => 'મોટું';

  @override
  String get captionSizeExtraLarge => 'ખૂબ મોટું';

  @override
  String get captionPreview => 'કૅપ્શન પૂર્વાવલોકન';

  @override
  String get captionsPreparingTitle => 'કૅપ્શન તૈયાર થઈ રહ્યાં છે';

  @override
  String get captionsPreparingMessage =>
      'કૅપ્શન તૈયાર થતા જ વિકલ્પો અહીં દેખાશે.';

  @override
  String get helpSupport => 'મદદ અને સહાય';

  @override
  String get about => 'વિશે';

  @override
  String get welcomeToVihi => 'ViHi માં સ્વાગત છે!';

  @override
  String get logout => 'લોગ આઉટ';

  @override
  String get logoutConfirmTitle => 'લોગ આઉટ';

  @override
  String get logoutConfirmMessage => 'શું તમે ખરેખર લોગ આઉટ કરવા માંગો છો?';

  @override
  String get feedForYou => 'તમારા માટે';

  @override
  String get feedFollowing => 'ફોલો કરી રહ્યા છો';

  @override
  String get feedGigs => 'નોકરીઓ';

  @override
  String get quote => 'બોલી';

  @override
  String get errorGeneric => 'કંઈક ખોટું થયું છે. કૃપા કરીને ફરી પ્રયાસ કરો.';

  @override
  String get errorNetwork => 'કનેક્શન ભૂલ. કૃપા કરીને તમારું ઇન્ટરનેટ તપાસો.';

  @override
  String get offlineBannerMessage =>
      'તમે ઓફલાઇન છો. કેટલીક સુવિધાઓ મર્યાદિત હોઈ શકે છે.';

  @override
  String get errorInvalidOtp => 'અમાન્ય OTP. કૃપા કરીને ફરી પ્રયાસ કરો.';

  @override
  String get pageNotFound => 'પેજ મળ્યું નથી';

  @override
  String get phoneNumber => 'ફોન નંબર';

  @override
  String get or => 'અથવા';

  @override
  String get signWithGoogle => 'Google થી સાઇન ઇન કરો';

  @override
  String get wrongCodeTryAgain => 'ખોટો કોડ, કૃપા કરીને ફરી પ્રયાસ કરો';

  @override
  String get failedToGetIdToken => 'ID ટોકન મેળવવામાં નિષ્ફળતા';

  @override
  String get phoneNumberNotSet => 'ફોન નંબર સેટ કરેલ નથી';

  @override
  String get blockedAccounts => 'બ્લોક કરેલા એકાઉન્ટ્સ';

  @override
  String get unblock => 'અનબ્લોક કરો';

  @override
  String get editProfile => 'પ્રોફાઇલ સંપાદિત કરો';

  @override
  String get fullName => 'આખું નામ';

  @override
  String get gender => 'જાતિ';

  @override
  String get bioAbout => 'બાયો / વિશે';

  @override
  String get phoneNo => 'ફોન નં.';

  @override
  String get gigHistory => 'નોકરીનો ઇતિહાસ';

  @override
  String get quoteHistory => 'બોલીનો ઇતિહાસ';

  @override
  String get profilePosts => 'પોસ્ટ્સ';

  @override
  String get profileFollowers => 'ફોલોઅર્સ';

  @override
  String get profileRatings => 'રેટિંગ્સ';

  @override
  String get profileGigs => 'નોકરીઓ';

  @override
  String get postUploadedSuccess => 'પોસ્ટ સફળતાપૂર્વક અપલોડ થઈ!';

  @override
  String get videoFeedComingSoon => 'વીડિયો ફીડ ટૂંક સમયમાં આવી રહ્યું છે';

  @override
  String get connectBackendToLoadVideos =>
      'વીડિયો લોડ કરવા માટે બેકએન્ડ સાથે કનેક્ટ કરો';

  @override
  String get addAudio => 'ઓડિયો ઉમેરો';

  @override
  String get royaltyFreeMusic => 'રોયલ્ટી ફ્રી સંગીત';

  @override
  String get browseBuiltInLibrary => 'અમારી લાઇબ્રેરી બ્રાઉઝ કરો';

  @override
  String get yourMusic => 'તમારું સંગીત';

  @override
  String get pickFromDevice => 'તમારા ઉપકરણમાંથી પસંદ કરો';

  @override
  String get recordVoice => 'અવાજ રેકોર્ડ કરો';

  @override
  String get recordYourOwnNarration => 'તમારું પોતાનું વર્ણન રેકર્ડ કરો';

  @override
  String get add => 'ઉમેરો';

  @override
  String get segmentRemoved => 'સેગમેન્ટ દૂર કરવામાં આવ્યું';

  @override
  String get segmentAdded => 'સેગમેન્ટ ઉમેરવામાં આવ્યું!';

  @override
  String get audioRemoved => 'ઓડિયો દૂર કરવામાં આવ્યો';

  @override
  String get exportError => 'એક્સપોર્ટ ભૂલ';

  @override
  String get failedToRenderVideo => 'વીડિયો રેન્ડર કરવામાં નિષ્ફળતા';

  @override
  String get processingVideo => 'વીડિયો પ્રક્રિયા હેઠળ છે...';

  @override
  String get exporting => 'એક્સપોર્ટ થઈ રહ્યું છે...';

  @override
  String get failedToDownloadMusic =>
      'સંગીત ડાઉનલોડ કરવામાં નિષ્ફળતા. ફરી પ્રયાસ કરો.';

  @override
  String get libraryMusicApplied => 'લાઇબ્રેરી સંગીત લાગુ કરવામાં આવ્યું';

  @override
  String get camera => 'કેમેરા';

  @override
  String get gallery => 'ગેલેરી';

  @override
  String get cameraAccess => 'કેમેરા એક્સેસ';

  @override
  String get photoLibraryAccess => 'ફોટો લાઇબ્રેરી એક્સેસ';

  @override
  String get cameraAccessMessage =>
      'ViHi uses your camera so you can take a profile photo when you choose. This helps others recognize you.';

  @override
  String get photoLibraryAccessMessage =>
      'ViHi uses your photo library so you can choose a profile photo when you choose. This helps others recognize you.';

  @override
  String get openSettings => 'સેટિંગ્સ ખોલો';

  @override
  String get cameraDisabled => 'કેમેરા અક્ષમ છે';

  @override
  String get photosDisabled => 'ફોટા અક્ષમ છે';

  @override
  String get cameraDisabledMessage =>
      'કેમેરા એક્સેસ અક્ષમ છે. ફોટા લેવા માટે કૃપા કરીને સેટિંગ્સમાં જઈ તેને સક્ષમ કરો.';

  @override
  String get photosDisabledMessage =>
      'ફોટો લાઇબ્રેરી એક્સેસ અક્ષમ છે. ફોટા પસંદ કરવા માટે કૃપા કરીને સેટિંગ્સમાં જઈ તેને સક્ષમ કરો.';

  @override
  String get deny => 'ના પાડો';

  @override
  String get ok => 'ઠીક છે';

  @override
  String get inbox => 'ઇનબોક્સ';

  @override
  String get searchInbox => 'ઇનબોક્સ શોધો...';

  @override
  String get inboxFilterAll => 'બધા';

  @override
  String get inboxFilterUnread => 'વાંચ્યા નથી';

  @override
  String get inboxFilterGigs => 'ગિગ્સ';

  @override
  String get inboxWorkflowQuoteAccepted => 'ક્વોટ સ્વીકારાયો';

  @override
  String get inboxWorkflowHired => 'હાયર કરવામાં આવ્યા';

  @override
  String get inboxWorkflowStartRequested => 'શરૂ કરવાની વિનંતી કરવામાં આવી';

  @override
  String get inboxWorkflowInProgress => 'પ્રગતિમાં';

  @override
  String get inboxWorkflowCompletionRequested =>
      'પૂર્ણ કરવાની વિનંતી કરવામાં આવી';

  @override
  String get inboxWorkflowReviewPending => 'રીવ્યુ બાકી છે';

  @override
  String get inboxWorkflowCancellationPending => 'રદ કરવાની પ્રક્રિયા બાકી છે';

  @override
  String get inboxWorkflowGigUpdate => 'ગિગ અપડેટ';

  @override
  String inboxWorkflowActiveGigs(int count) {
    return '$count સક્રિય ગિગ્સ';
  }

  @override
  String get typeAMessage => 'સંદેશ લખો...';

  @override
  String get messages => 'સંદેશાઓ';

  @override
  String get noChatsYet => 'હજી સુધી કોઈ ચેટ નથી';

  @override
  String get noChatsDescription =>
      'જ્યારે તમે કોઈની સાથે જોડાશો, ત્યારે તમારી વાતચીત અહીં દેખાશે.';

  @override
  String get accept => 'સ્વીકારો';

  @override
  String get reject => 'નકારો';

  @override
  String get decline => 'નકારશો';

  @override
  String get connectionRequest => 'કનેક્શન વિનંતી';

  @override
  String get viewProfile => 'પ્રોફાઇલ જુઓ';

  @override
  String get hired => 'કામ પર રાખ્યા';

  @override
  String get confirmHiring => 'કામ પર રાખવાની પુષ્ટિ કરો';

  @override
  String get confirmHiringTitle => 'તમે કામ પર રાખવા જઈ રહ્યા છો';

  @override
  String get addPost => 'પોસ્ટ ઉમેરો';

  @override
  String get newPost => 'નવી પોસ્ટ';

  @override
  String get createGigPost => 'નોકરીની પોસ્ટ બનાવો';

  @override
  String get selectMedia => 'મીડિયા પસંદ કરો';

  @override
  String get nextStep => 'આગળ';

  @override
  String get alerts => 'એલર્ટ્સ';

  @override
  String get noNotifications => 'હજી સુધી કોઈ સૂચના નથી';

  @override
  String get noNotificationsDescription =>
      'જ્યારે તમને સૂચનાઓ મળશે ત્યારે તે અહીં દેખાશે.';

  @override
  String get ratingsAndReviews => 'રેટિંગ્સ અને રિવ્યૂઝ';

  @override
  String get notificationSettings => 'સૂચના સેટિંગ્સ';

  @override
  String get language => 'ભાષા';

  @override
  String get locationSettings => 'લોકેશન સેટિંગ્સ';

  @override
  String get clearCache => 'કેશ સાફ કરો';

  @override
  String get cacheCleared => 'કેશ સાફ કરવામાં આવી';

  @override
  String get reportProblem => 'સમસ્યાની જાણ કરો';

  @override
  String get account => 'એકાઉન્ટ';

  @override
  String get preferences => 'પસંદગીઓ';

  @override
  String get support => 'સપોર્ટ';

  @override
  String get continueToChat => 'ચેટ શરૂ રાખો';

  @override
  String get youAreHired => 'તમને કામ પર રાખવામાં આવ્યા છે!';

  @override
  String get hiredExclamation => 'કામ પર રાખ્યા!';

  @override
  String youHaveBeenHiredBy(String name) {
    return 'તમને $name દ્વારા કામ પર રાખવામાં આવ્યા છે!\nકામ શરૂ કરવાનો સમય થઈ ગયો છે.';
  }

  @override
  String hiringOfConfirmed(String name) {
    return '$name ને કામ પર રાખવાની પુષ્ટિ થઈ ગઈ છે!\nમદદ જલ્દી પહોંચશે.';
  }

  @override
  String get yesHire => 'હા, કામ પર રાખો';

  @override
  String get confirmHiringQuestion => 'કામ પર રાખવાની પુષ્ટિ કરો છો?';

  @override
  String areYouSureWantToHire(String name) {
    return 'શું તમે ખરેખર $name ને\nકામ પર રાખવા માંગો છો?';
  }

  @override
  String get notificationsDisabled => 'સૂચનાઓ અક્ષમ છે';

  @override
  String get notificationsDisabledMessage =>
      'સૂચનાઓ અક્ષમ છે. અપડેટ્સ મેળવવા માટે કૃપા કરીને સેટિંગ્સમાં જઈ તેને સક્ષમ કરો.';

  @override
  String get locationDisabled => 'લોકેશન અક્ષમ છે';

  @override
  String get locationDisabledMessage =>
      'લોકેશન એક્સેસ અક્ષમ છે. આ આ સુવિધાનો ઉપયોગ કરવા માટે કૃપા કરીને સેટિંગ્સમાં જઈ તેને સક્ષમ કરો.';

  @override
  String get reportUser => 'વપરાશકર્તાની જાણ કરો';

  @override
  String get reportUserMessage =>
      'કૃપા કરીને આ વપરાશકર્તાની જાણ કરવા માટેનું કારણ પસંદ કરો.';

  @override
  String get report => 'રિપોર્ટ કરો';

  @override
  String get reportWhyTitle => 'તમે આ એકાઉન્ટની રિપોર્ટ શા માટે કરી રહ્યા છો?';

  @override
  String get reportWhySubtitle =>
      'તમારી રિપોર્ટ ગુપ્ત છે; ભયની સ્થિતિમાં સ્થાનિક ઇમર્જન્સી સેવાઓનો સંપર્ક કરો.';

  @override
  String get reportWhyPostTitle =>
      'તમે આ પોસ્ટનો રિપોર્ટ શા માટે કરી રહ્યા છો?';

  @override
  String get reportWhyPostSubtitle =>
      'તમારો ડેટા અનામી રહેશે અને તે ViHi ને સુરક્ષિત રાખવામાં મદદ કરે છે.';

  @override
  String get reportReasonFake => 'નકલી અથવા કોઈની નકલ કરવી';

  @override
  String get reportReasonScam => 'ઘોટાળો અથવા વંચનાત્મક પ્રવૃત્તિ';

  @override
  String get reportReasonMisleading => 'ગેરમાર્ગે દોરનાર સેવા પ્રદાતાની માહિતી';

  @override
  String get reportReasonHarassment => 'ઉત્પીড়ન અથવા અપમાનજનક વર્તન';

  @override
  String get reportReasonSpam => 'સ્પામ એકાઉન્ટ';

  @override
  String get reportReasonIllegal => 'ગેરકાયદેસર અથવા અસુરક્ષિત સેવાઓ ઓફર કરવી';

  @override
  String get reportReasonSuspicious => 'સંશયાસ્પદ પ્રવૃત્તિ';

  @override
  String get reportReasonOther => 'અન્ય';

  @override
  String get reportOtherPlaceholder => 'તમારા રિપોર્ટનું કારણ અહીં લખો.';

  @override
  String get reportThanksTitle => 'તમારા અભિપ્રાય માટે આભાર';

  @override
  String get reportThanksMessage =>
      'ViHi ને સુરક્ષિત રાખવામાં મદદ કરવા બદલ આભાર. અમારી ટીમ આ રિપોર્ટની સમીક્ષા કરશે અને જરૂરી હોય તો યોગ્ય કાર્યવાહી કરશે.';

  @override
  String get reportThanksButton => 'હોમ';

  @override
  String get reportAndBlock => 'રિપોર્ટ કરો અને બ્લૉક કરો';

  @override
  String blockUsername(String username) {
    return 'બ્લોક કરો $username';
  }

  @override
  String get blockUser => 'વપરાશકર્તાને બ્લોક કરો';

  @override
  String get blockUserMessage =>
      'શું તમે ખરેખર આ વપરાશકર્તાને બ્લોક કરવા માંગો છો? તમને હવે પછી તેમના તરફથી કોઈ સંદેશા મળશે નહીં.';

  @override
  String get chatSafetyActionError => 'આ ક્રિયા હાલમાં પૂર્ણ કરી શકાતી નથી.';

  @override
  String get chatSafetyStatusError =>
      'આ વાતચીત માટે બ્લોક સ્થિતિ ચકાસી શકાઈ નથી.';

  @override
  String get chatDeleteChat => 'ચેટ કાઢી નાખો';

  @override
  String get chatDeleteChatTitle => 'આ ચેટ કાઢી નાખવી?';

  @override
  String get chatDeleteChatMessage =>
      'આ વાતચીત તમારા ઇનબોક્સમાંથી દૂર કરી દેવામાં આવશે.';

  @override
  String get chatDeleteChatSuccess => 'ચેટ કાઢી નાખવામાં આવી';

  @override
  String chatUnblockTitle(String username) {
    return '$username ને અનબ્લોક કરશો?';
  }

  @override
  String get chatUnblockMessage => 'તેઓ ફરીથી તમને સંદેશ મોકલી શકશે.';

  @override
  String get chatBlockedByPeerTitle => 'તમે આ એકાઉન્ટને સંદેશ મોકલી શકતા નથી';

  @override
  String get chatBlockedByPeerMessage =>
      'આ એકાઉન્ટે આ વાતચીતને મર્યાદિત કરી છે.';

  @override
  String get chatBlockedByYouMessage =>
      'તમે આ એકાઉન્ટને બ્લોક કર્યું છે. ફરીથી સંદેશ મોકલવા માટે તેને અનબ્લોક કરો.';

  @override
  String get chatBlockedSendMessageError =>
      'આ વાતચીતમાં હવે તમે સંદેશ મોકલી શકતા નથી.';

  @override
  String chatBlockSuccess(String username) {
    return '$username બ્લોક કરવામાં આવ્યો';
  }

  @override
  String chatUnblockSuccess(String username) {
    return '$username અનબ્લોક કરવામાં આવ્યો';
  }

  @override
  String get block => 'બ્લોક';

  @override
  String get shareProfile => 'પ્રોફાઇલ શેર કરો';

  @override
  String get profileTabVideos => 'વિડિયો';

  @override
  String get profileTabGigsPosted => 'પોસ્ટ કરેલી નોકરીઓ';

  @override
  String get profileTabGigsDone => 'પૂર્ણ કરેલી નોકરીઓ';

  @override
  String get profileTabSaved => 'સાચવેલી';

  @override
  String get genderMale => 'પુરુષ';

  @override
  String get genderFemale => 'સ્ત્રી';

  @override
  String get genderOther => 'અન્ય';

  @override
  String get genderPreferNotToSay => 'કહેવું નથી ઇચ્છતા';

  @override
  String get dateOfBirth => 'જન્મ તારીખ';

  @override
  String get country => 'દેશ';

  @override
  String get change => 'ફેરફાર કરો';

  @override
  String nextUsernameChange(String date) {
    return 'આગલો ફેરફાર: $date';
  }

  @override
  String get tapAgainToExit => 'બહાર નીકળવા માટે ફરીથી ટેપ કરો';

  @override
  String get stopExportTitle => 'એક્સપોર્ટ રોકવો છે?';

  @override
  String get backToEditorExportMessage =>
      'જો તમે એડિટર પર પાછા જશો, તો વર્તમાન એક્સપોર્ટ રોકાઈ જશે અને તમારે ફરીથી એક્સપોર્ટ કરવું પડશે. પાછા જવું છે?';

  @override
  String get backExportGoBackMessage =>
      'જો તમે પાછા જશો, તો એક્સપોર્ટ રોકાઈ જશે અને તમારે ફરીથી એક્સપોર્ટ કરવું પડશે. આગળ વધવું છે?';

  @override
  String get goBack => 'પાછા જાઓ';

  @override
  String get stay => 'રહો';

  @override
  String get select => 'પસંદ કરો';

  @override
  String get mediaPickerRecents => 'તાજેતરના';

  @override
  String get mediaPickerPhotos => 'ફોટા';

  @override
  String get mediaPickerVideos => 'વીડિયો';

  @override
  String get mediaPickerAllAlbums => 'બધા આલ્બમ્સ';

  @override
  String get mediaPickerSelectAlbum => 'આલ્બમ પસંદ કરો';

  @override
  String get updateReadyTitle => 'અપડેટ તૈયાર';

  @override
  String get updateReadyMessage =>
      'નવીનતમ ફેરફારો લાગુ કરવા માટે હમણાં ફરી શરૂ કરો.';

  @override
  String get restartNow => 'હમણાં ફરી શરૂ કરો';

  @override
  String get remindMeIn5Min => '5 મિનિટ પછી યાદ કરાવો';

  @override
  String get updateAvailableTitle => 'અપડેટ ઉપલબ્ધ છે';

  @override
  String get updateAvailableMessage =>
      'પ્લે સ્ટોર પર નવી આવૃત્તિ ઉપલબ્ધ છે. નવીનતમ ફીચર્સ મેળવવા માટે હમણાં અપડેટ કરો.';

  @override
  String get update => 'અપડેટ કરો';

  @override
  String get appUpdate => 'એપ અપડેટ';

  @override
  String get appStore => 'એપ સ્ટોર';

  @override
  String get playStore => 'પ્લે સ્ટોર';

  @override
  String get shorebird => 'શોરબર્ડ';

  @override
  String get appUpdateInstalledVersion => 'હાલની આવૃત્તિ';

  @override
  String get appUpdateCheckAgain => 'ફરી તપાસો';

  @override
  String appUpdateCheckAgainCountdown(int seconds) {
    return '$seconds સેકંડમાં ફરી તપાસો';
  }

  @override
  String get appUpdateStatusNotChecked => 'હજુ તપાસ્યું નથી';

  @override
  String get appUpdateStatusUnsupported => 'ઉપલબ્ધ નથી';

  @override
  String get appUpdateStatusChecking => 'અપડેટ તપાસી રહ્યા છીએ...';

  @override
  String get appUpdateStatusUpToDate => 'નવીનતમ આવૃત્તિ';

  @override
  String get appUpdateStatusAvailable => 'અપડેટ ઉપલબ્ધ છે';

  @override
  String get appUpdateStatusInProgress => 'અપડેટ ચાલી રહ્યું છે';

  @override
  String get appUpdateStatusDownloaded => 'પૂર્ણ કરવા તૈયાર';

  @override
  String get appUpdateStatusOpenStore => 'પ્લે સ્ટોરમાં ખોલો';

  @override
  String get appUpdateStatusError => 'હમણાં તપાસી શક્યા નથી';

  @override
  String get appUpdateDownloadUpdate => 'હમણાં અપડેટ કરો';

  @override
  String get appUpdateRestartToInstall => 'પૂર્ણ કરવા ફરી શરૂ કરો';

  @override
  String get appUpdateOpenPlayStore => 'પ્લે સ્ટોર ખોલો';

  @override
  String get appUpdateDownloadPatch => 'હમણાં અપડેટ કરો';

  @override
  String get appUpdateInstallNow => 'હમણાં ઇન્સ્ટોલ કરો';

  @override
  String get appUpdateRequiredFromPlayStore => 'Play Storeમાંથી જરૂરી';

  @override
  String get appUpdatePatchForCurrentVersion => 'વર્તમાન વર્ઝન માટે પેચ';

  @override
  String get appUpdateShorebirdOutdated => 'પેચ ઉપલબ્ધ છે';

  @override
  String get appUpdateShorebirdRestartRequired => 'ફરી શરૂ કરવું જરૂરી છે';

  @override
  String get appUpdateShorebirdUnavailable => 'આ બિલ્ડમાં ઉપલબ્ધ નથી';

  @override
  String get appUpdateShorebirdBlockedByPlayStore =>
      'પ્લે સ્ટોર અપડેટને પ્રાથમિકતા મળશે';

  @override
  String get appUpdateIosTitle => 'અપડેટ્સ એપ સ્ટોર દ્વારા મળે છે';

  @override
  String get appUpdateIosPlaceholder =>
      'iPhone પર નવા વર્ઝન ઇન્સ્ટોલ કરવા માટે એપ સ્ટોરનો ઉપયોગ કરો. જો પહેલેથી ડાઉનલોડ થયેલા અપડેટને પૂર્ણ કરવા માટે ફરી શરૂ કરવું જરૂરી હોય, તો તમે તે અહીંથી કરી શકો છો.';

  @override
  String get appUpdateCheckingMessage =>
      'તમારા એપ માટે નવી આવૃત્તિ ઉપલબ્ધ છે કે નહીં તે અમે તપાસી રહ્યા છીએ.';

  @override
  String get appUpdateUpToDateMessage =>
      'તમારી પાસે પહેલેથી જ એપની નવીનતમ ઉપલબ્ધ આવૃત્તિ છે.';

  @override
  String get appUpdateAvailableMessageSimple =>
      'એપનું નવું વર્ઝન તૈયાર છે. બધું અપડેટ રાખવા માટે હમણાં અપડેટ કરો.';

  @override
  String get appUpdateStoreRequiredCardMessage =>
      'Play Storeમાં નવું જરૂરી વર્ઝન ઉપલબ્ધ છે. પેચિસ કરતાં સ્ટોર રિલીઝ હંમેશા આગળ રહે તે માટે હમણાં ઇન્સ્ટોલ કરો.';

  @override
  String get appUpdateStoreInProgressCardMessage =>
      'જરૂરી Play Store અપડેટ પહેલેથી ચાલુ છે. તે પૂર્ણ થાય ત્યાં સુધી એપ ખુલ્લી રાખો.';

  @override
  String get appUpdateStoreInstallReadyCardMessage =>
      'જરૂરી Play Store અપડેટ ઇન્સ્ટોલેશન પૂર્ણ કરવા તૈયાર છે.';

  @override
  String get appUpdateInProgressMessage =>
      'તમારું અપડેટ તૈયાર થઈ રહ્યું છે. પૂર્ણ થાય ત્યાં સુધી એપ ખુલ્લી રાખો.';

  @override
  String get appUpdateReadyMessage =>
      'અપડેટ ડાઉનલોડ થઈ ગયું છે. ઇન્સ્ટોલેશન પૂર્ણ કરવા એપને ફરી શરૂ કરો.';

  @override
  String get appUpdatePatchAvailableMessage =>
      'આ ડિવાઇસ પર પહેલેથી ઇન્સ્ટોલ કરેલા વર્ઝન માટે પેચ ઉપલબ્ધ છે.';

  @override
  String get appUpdatePatchReadyAutoRestartMessage =>
      'પેચ તૈયાર છે. હમણાં રીસ્ટાર્ટ કરો અને એપ આપમેળે ફરી શરૂ થશે.';

  @override
  String get appUpdateCloseAppToApply => 'લાગુ કરવા એપ બંધ કરો';

  @override
  String get appUpdateReopenManuallyMessage =>
      'અપડેટ ડાઉનલોડ થયું છે. તેને લાગુ કરવા એપ બંધ કરીને ફરી ખોલો.';

  @override
  String get appUpdateOpenStoreMessage =>
      'પ્લે સ્ટોરમાંથી એપનું નવીનતમ વર્ઝન મેળવો.';

  @override
  String get appUpdateStoreRequiredTitle => 'Play Storeમાંથી જરૂરી';

  @override
  String get appUpdateStoreRequiredMessage =>
      'આ એપને યોગ્ય અપડેટ્સ મળતા રહે તે પહેલાં નવું સ્ટોર વર્ઝન જરૂરી છે. ચાલુ રાખવા Google Playમાંથી અપડેટ કરો.';

  @override
  String get appUpdateStoreInstallRequiredTitle =>
      'જરૂરી Play Store અપડેટ પૂર્ણ કરો';

  @override
  String get appUpdateStoreInstallRequiredMessage =>
      'જરૂરી Play Store અપડેટ ઇન્સ્ટોલ કરવા તૈયાર છે. આ ડિવાઇસને તાજેતરના સમર્થિત વર્ઝન પર રાખવા હમણાં ઇન્સ્ટોલેશન પૂર્ણ કરો.';

  @override
  String get appUpdateUnsupportedBuildTitle => 'આ બિલ્ડમાં અપડેટ્સ ઉપલબ્ધ નથી';

  @override
  String get appUpdateUnsupportedBuildMessage =>
      'આ ડિવાઇસ પર એપનું પ્લે સ્ટોર વર્ઝન ઇન્સ્ટોલ કરો જેથી અહીં અપડેટ્સ મળી શકે.';

  @override
  String get appUpdateErrorMessage =>
      'હમણાં અપડેટ તપાસ પૂર્ણ થઈ શકી નથી. કૃપા કરીને થોડા સમયમાં ફરી પ્રયાસ કરો.';

  @override
  String appUpdateCurrentPatch(int number) {
    return 'હાલનો પેચ: $number';
  }

  @override
  String appUpdateNextPatch(int number) {
    return 'ડાઉનલોડ કરેલો પેચ: $number';
  }

  @override
  String appUpdateAvailableVersionCode(int code) {
    return 'ઉપલબ્ધ વર્ઝન કોડ: $code';
  }

  @override
  String appUpdateStalenessDays(int days) {
    return '$days દિવસથી ઉપલબ્ધ';
  }

  @override
  String get shareWith => 'સાથે શેર કરો';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get whatsappStatus => 'WhatsApp સ્ટેટસ';

  @override
  String get snapchat => 'Snapchat';

  @override
  String get copyLink => 'લિંક કૉપિ કરો';

  @override
  String get share => 'શેર કરો';

  @override
  String get send => 'મોકલો';

  @override
  String get linkCopied => 'લિંક ક્લિપબોર્ડ પર કૉપિ થયું';

  @override
  String get gigRibbonView => 'જુઓ';

  @override
  String get gigDetailsUrgent => 'જરૂરી';

  @override
  String get gigDetailsGigCompleted => 'કામ પૂર્ણ';

  @override
  String get gigDetailsGigInProgress => 'કામ ચાલુ છે';

  @override
  String get gigDetailsEngineerArriving => 'ઇજનેર આવી રહ્યા છે';

  @override
  String get gigDetailsGigStartPending => 'કામ શરૂ થવાની રાહ';

  @override
  String get gigDetailsCancelGig => 'કામ રદ કરો';

  @override
  String get gigDetailsReject => 'અસ્વીકાર';

  @override
  String get gigDetailsStart => 'શરૂ કરો';

  @override
  String get gigDetailsHire => 'નોકરી પર રાખો';

  @override
  String get gigDetailsMarkAsDone => 'પૂર્ણ તરીકે ચિહ્નિત કરો';

  @override
  String get gigHistoryAll => 'બધું';

  @override
  String get gigHistoryThisMonth => 'આ મહિને';

  @override
  String get gigHistoryCompleted => 'પૂર્ણ થયું';

  @override
  String get gigHistoryEmpty => 'હજુ સુધી કોઈ નોકરી નથી.';

  @override
  String get quoteHistoryAll => 'બધું';

  @override
  String get quoteHistoryHired => 'નિયુક્ત';

  @override
  String get quoteHistoryPending => 'બાકી';

  @override
  String get quoteHistoryRejected => 'નકારવામાં આવ્યું';

  @override
  String get notificationsTitle => 'નોટિફિકેશન્સ';

  @override
  String get notificationsPauseAllTitle => 'બધું રોકો';

  @override
  String get notificationsPauseAllSubtitle => 'બધા નોટિફિકેશનો તાત્કાલિક રોકો';

  @override
  String get notificationsPushOnlyInfo =>
      'આ સેટિંગ્સ માત્ર પુશ સૂચનાઓને અસર કરે છે. ઇન-ઍપ એલર્ટ્સ અને ચેટ બેનર્સ તો દેખાતા જ રહેશે.';

  @override
  String get notificationsSystemAlerts => 'સિસ્ટમ એલર્ટ્સ';

  @override
  String get notificationsSocialSection => 'સામાજિક';

  @override
  String get notificationsNewGigPostings => 'નવી નોકરીની જાહેરાતો';

  @override
  String get notificationsQuoteStatusUpdates => 'બિડ સ્થિતિ અપડેટ્સ';

  @override
  String get notificationsLikes => 'પસંદ';

  @override
  String get notificationsFollows => 'ફોલોઝ';

  @override
  String get notificationsMessagesSection => 'સંદેશાઓ';

  @override
  String get notificationsDirectMessages => 'ડાયરેક્ટ મેસેજીસ';

  @override
  String get notificationsComments => 'ટિપ્પણીઓ';

  @override
  String get notificationsMentions => 'ઉલ્લેખો';

  @override
  String get notificationsReplies => 'જવાબો';

  @override
  String get notificationsVideoSection => 'વિડિયો';

  @override
  String get notificationsVideoUpdates => 'વિડિયો અપડેટ્સ';

  @override
  String get notificationsPromotionSection => 'પ્રમોશન';

  @override
  String get notificationsPersonalizedOffers => 'વ્યક્તિગત ઓફર્સ';

  @override
  String get notificationsNewsletter => 'ન્યૂઝલેટર';

  @override
  String get contactSupportIntro =>
      'નીચે અમારો સંપર્ક કરો અથવા સમસ્યા રિપોર્ટ કરો. અમારી ટીમ શક્ય તેટલી વહેલી તકે તમારી સાથે સંપર્ક કરશે.';

  @override
  String get contactSupportSectionCustomerSupport => 'કસ્ટમર સપોર્ટ';

  @override
  String get contactSupportEmailLabel => 'ઇમેઇલ સરનામું';

  @override
  String get contactSupportEmailValue => 'hello@neosenth.com';

  @override
  String get contactSupportReportProblemSubtitle =>
      'અહીં કોઈ સમસ્યા અથવા ટેકનિકલ ફરિયાદ સબમિટ કરો';

  @override
  String get helpSupportSectionContactUs => 'અમારો સંપર્ક કરો';

  @override
  String get helpSupportSectionFaq => 'વારંવાર પૂછાતા પ્રશ્નો';

  @override
  String get helpSupportContactSupportButton => 'સપોર્ટનો સંપર્ક કરો';

  @override
  String get helpSupportFaqQ1 => 'નોકરી કેવી રીતે પોસ્ટ કરવી?';

  @override
  String get helpSupportFaqA1 =>
      'ફીડ ટૅબમાં જઈને + બટન ટૅપ કરો, અથવા નોકરીઓના વિભાગમાં જઈને \"નોકરી પોસ્ટ કરો\" પર ટૅપ કરો. વિગતો ભરીને પ્રકાશિત (પબ્લિશ) કરો.';

  @override
  String get helpSupportFaqQ2 => 'કઈ ચૂકવણીના માર્ગો સમર્થિત છે?';

  @override
  String get helpSupportFaqA2 =>
      'અમે કાર્ડ, UPI અને ડિજિટલ વૉલેટ દ્વારા ચૂકવણી લઈએ છીએ. સેટિંગ્સમાં જઈને ચૂકવણીની પદ્ધતિઓ ઉમેરી અથવા બદલી શકો છો.';

  @override
  String get helpSupportFaqQ3 => 'હું મારું એકાઉન્ટ કેવી રીતે સત્યાપિત કરું?';

  @override
  String get helpSupportFaqA3 =>
      'તમારી પ્રોફાઇલ પૂર્ણ કરો અને મોબાઇલ નંબર ઉમેરો. ઓળખ સત્યાપિત કરવા અમે OTP અથવા લિંક મોકલી શકીએ છીએ.';

  @override
  String get helpSupportFaqQ4 => 'શું હું નિમણૂક પામેલી સેવા રદ કરી શકું?';

  @override
  String get helpSupportFaqA4 =>
      'હા. કામ શરૂ થવા પહેલાં સંબંધિત નોકરી અથવા બિડની વિગતો ખોલીને \"રદ કરો\" પર ટૅપ કરો. રિફંડ અમારી રદ્દીકરણ નીતિ પ્રમાણે થશે.';

  @override
  String get reportProblemIssueTitleLabel => 'ઇશ્યૂ ટાઇટલ';

  @override
  String get reportProblemIssueTitleHint =>
      'ઉદાહરણ: જૉબ વિડિયો અપલોડ થઈ રહ્યો નથી';

  @override
  String get reportProblemDescriptionLabel => 'વર્ણન';

  @override
  String get reportProblemDescriptionHint => 'તમારી સમસ્યા અહીં લખો';

  @override
  String get reportProblemSupportingText => 'સપોર્ટિંગ ટેક્સ્ટ';

  @override
  String get reportProblemUploadProofLabel => 'પ્રૂફ અપલોડ કરો';

  @override
  String get reportProblemUploadButtonTitle => 'ઈમેજ અથવા વીડિયો ઉમેરો';

  @override
  String get reportProblemUploadButtonSubtitle =>
      'વધુમાં વધુ 3 ફાઇલ્સ (દરેક 100MB સુધી)';

  @override
  String get reportProblemSubmitButton => 'સબમિટ';

  @override
  String get customerReviews => 'ગ્રાહક સમીક્ષાઓ';

  @override
  String get gigDetailsAccept => 'સ્વીકારો';

  @override
  String get gigQuoteUnavailable => 'બોલી (અનુપલબ્ધ)';

  @override
  String get gigViewQuote => 'બોલી જુઓ';

  @override
  String get gigQuoteAction => 'બોલી';

  @override
  String get selectedDate => 'પસંદ કરેલી તારીખ';

  @override
  String get myQuotesTitle => 'મારી બોલીઓ';

  @override
  String get quotesFilterAll => 'બધા';

  @override
  String get quotesFilterHired => 'નિમણૂક થયેલ';

  @override
  String get quotesFilterPending => 'બાકી';

  @override
  String get quotesFilterRejected => 'અસ્વીકાર્ય';

  @override
  String get quotesNoQuotes => 'હજી સુધી કોઈ બોલી નથી.';

  @override
  String get quotesCancelConfirmTitle => 'આ બોલી રદ કરવી છે?';

  @override
  String get quotesCancelConfirmMessage =>
      'શું તમે ખરેખર આ બોલી રદ કરવા માંગો છો? આ ક્રિયા પાછી ખેંચી શકાશે નહીં.';

  @override
  String get quotesKeepQuote => 'બોલી રાખો';

  @override
  String get quotesConfirmCancel => 'રદ કરવાની પુષ્ટિ કરો';

  @override
  String get quotesCancelSuccess => 'બોલી સફળતાપૂર્વક રદ કરવામાં આવી';

  @override
  String get quotesCancelError => 'બોલી રદ કરવામાં નિષ્ફળ';

  @override
  String get quotesViewDetails => 'વિગતો જુઓ';

  @override
  String get quotesCancelling => 'રદ કરી રહ્યા છીએ...';

  @override
  String get quotesCancelQuote => 'બોલી રદ કરો';

  @override
  String get quotesStatusPending => 'બાકી';

  @override
  String get quotesStatusAccepted => 'સ્વીકૃત';

  @override
  String get quotesStatusRejected => 'અસ્વીકાર્ય';

  @override
  String get quotesStatusWithdrawn => 'પાછી ખેંચી લીધી';

  @override
  String get quotesStatusHired => 'નિમણૂક થયેલ';

  @override
  String get quotesStatusUnknown => 'અજ્ઞાત';

  @override
  String get quoteDetailsYourAmount => 'તમારી બોલીની રકમ';

  @override
  String get quoteDetailsGigDescription => 'કામનું વર્ણન';

  @override
  String quoteDetailsSubmittedAt(String time) {
    return '$time પહેલા સબમિટ કર્યું';
  }

  @override
  String get quoteDetailsEmployer => 'નિયોક્તા';

  @override
  String get quoteDetailsRejectedMessage =>
      'આ બોલી પસંદ કરવામાં આવી નથી. અન્ય નોકરીઓ શોધો અને અરજી કરવાનું ચાલુ રાખો.';

  @override
  String get quoteDetailsChatWithClient => 'ક્લાયંટ સાથે ચેટ કરો';

  @override
  String get gigDetailTitle => 'કામ';

  @override
  String get quotesSectionTitle => 'બોલીઓ';

  @override
  String get couldNotLoadQuotes => 'બોલીઓ લોડ થઈ શકી નથી';

  @override
  String get quoteAcceptedMessage => 'બોલી સ્વીકારવામાં આવી';

  @override
  String get quoteRejectedMessage => 'બોલી નકારવામાં આવી';

  @override
  String get failedToAcceptQuote => 'બોલી સ્વીકારવામાં નિષ્ફળ';

  @override
  String get failedToRejectQuote => 'બોલી નકારવામાં નિષ્ફળ';

  @override
  String get hiredSuccessMessage =>
      'નિમણૂક થયેલ! તમે વાતચીતમાં ચેટ કરી શકો છો.';

  @override
  String get failedToHire => 'નિમણૂક કરવામાં નિષ્ફળ';

  @override
  String get quoterLabel => 'બોલી લગાવનાર';

  @override
  String get chatAction => 'ચેટ';

  @override
  String get gigNotFound => 'જોબ મળી નથી';

  @override
  String gigQuoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count બિડ',
      one: '1 બિડ',
    );
    return '$_temp0';
  }

  @override
  String get gigPostedByYou =>
      'તમે આ જોબ પોસ્ટ કરી છે. જોબની વિગતોમાંથી બિડ જુઓ.';

  @override
  String get gigQuotedingClosed => 'આ જોબ માટે બિડિંગ બંધ છે.';

  @override
  String quotesLeftToday(int count) {
    return 'આજે બાકી બિડ: $count';
  }

  @override
  String get noQuotesLeftToday =>
      'તમારી પાસે આજે કોઈ બિડ બાકી નથી. આવતીકાલે ફરી પ્રયાસ કરો.';

  @override
  String get quoteAmountLabel => 'રકમ (INR)';

  @override
  String get quotePitchLabel => 'પિચ (વૈકલ્પિક)';

  @override
  String get submitQuoteAction => 'બિડ સબમિટ કરો';

  @override
  String get enterValidAmount => 'માન્ય રકમ દાખલ કરો';

  @override
  String get pitchTooLong => 'પિચ ખૂબ લાંબી છે';

  @override
  String get quoteQueuedOffline => 'ઓનલાઇન થયા પછી બિડ મૂકવામાં આવશે';

  @override
  String get quotePlacedSuccess => 'બિડ સફળતાપૂર્વક મૂકવામાં આવી છે';

  @override
  String get quoteSourceUnavailable =>
      'સ્ત્રોત વિડિઓ અનુપલબ્ધ છે. આ જોબ હવે બિડ સ્વીકારી શકશે નહીં.';

  @override
  String get quotePlaceError => 'બિડ મૂકવામાં નિષ્ફળતા';

  @override
  String get quotesQuotaUnavailable => 'ક્વોટા ઉપલબ્ધ નથી';

  @override
  String get quotesTimeJustNow => 'હમણાં જ';

  @override
  String quotesTimeMinsAgo(int minutes) {
    return '$minutes મિનિટ પહેલા';
  }

  @override
  String quotesTimeHrsAgo(int hours) {
    return '$hours કલાક પહેલા';
  }

  @override
  String quotesTimeDaysAgo(int days) {
    return '$days દિવસ પહેલા';
  }

  @override
  String quotesLeft(int left, int total) {
    return '$left/$total બાકી';
  }

  @override
  String get gigLabel => 'કામ';

  @override
  String quoteCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count બોલીઓ',
      one: '1 બોલી',
    );
    return '$_temp0';
  }

  @override
  String get remoteLabel => 'રિમોટ';

  @override
  String distanceAwayLabel(int km) {
    return '$km કિમી દૂર';
  }

  @override
  String get moreLabel => 'વધુ';

  @override
  String get lessLabel => 'ઓછું';

  @override
  String get editPostLabel => 'પોસ્ટમાં ફેરફાર કરો';

  @override
  String get deletePostLabel => 'કાઢી નાખો';

  @override
  String get deleteVideoTitle => 'વીડિયો કાઢી નાખો';

  @override
  String get deleteVideoConfirmation =>
      'શું તમે ખરેખર આ વીડિયો કાઢી નાખવા માંગો છો? આ પ્રક્રિયા પાછી ખેંચી શકાશે નહીં.';

  @override
  String get notInterestedInPost => 'આ પોસ્ટમાં રસ નથી';

  @override
  String get reportLabel => 'રિપોર્ટ કરો';

  @override
  String get interestedInPost => 'આ પોસ્ટમાં રસ છે';

  @override
  String get notInterestedInVideo => 'મને આ વીડિયોમાં રસ નથી';

  @override
  String notInterestedInCreator(String username) {
    return 'મને @$username માં રસ નથી';
  }

  @override
  String get alreadySeenVideo => 'મેં આ વીડિયો પહેલેથી જોઈ લીધો છે';

  @override
  String get otherLabel => 'અન્ય';

  @override
  String get notInterestedTitle => 'રસ નથી';

  @override
  String get reportReasonHateSpeech => 'ધૃણાસ્પદ ભાષણ';

  @override
  String get reportReasonViolence => 'હિંસા';

  @override
  String get reportReasonNudity => 'નગ્નતા';

  @override
  String get reportReasonMisinformation => 'ખોટી માહિતી';

  @override
  String get reportReasonCopyright => 'કોપીરાઈટ';

  @override
  String get reportReasonSelfHarm => 'સ્વ-નુકસાન';

  @override
  String get reportVideoReasonFake => 'બનાવટી અથવા ગેરમાર્ગે દોરનારું';

  @override
  String get reportVideoReasonScam => 'કૌભાંડ અથવા છેતરપિંડી';

  @override
  String get reportVideoReasonInappropriate => 'અયોગ્ય અથવા વાંધાજનક સામગ્રી';

  @override
  String get reportVideoReasonDangerous => 'ખતરનાક અથવા ગેરકાયદેસર પ્રવૃત્તિ';

  @override
  String get reportVideoReasonHarassment => 'ઉપદ્રવ અથવા અપમાનજનક ભાષા';

  @override
  String get reportVideoReasonNudity => 'નગ્નતા અથવા જાતીય પ્રવૃત્તિ';

  @override
  String get reportVideoReasonPrivacy => 'ગોપનીયતાનું ઉલ્લંઘન';

  @override
  String get originalSoundLabel => 'ઓરિજનલ સાઉન્ડ';

  @override
  String get creatorLabel => 'નિર્માતા';

  @override
  String get userLabel => 'વપરાશકર્તા';

  @override
  String get searchHint => 'શોધશો';

  @override
  String get copyLinkLabel => 'લિંક કોપી કરો';

  @override
  String get whatsappLabel => 'WhatsApp';

  @override
  String get smsLabel => 'SMS';

  @override
  String get facebookLabel => 'Facebook';

  @override
  String get threadsLabel => 'Threads';

  @override
  String get moreShareLabel => 'વધુ';

  @override
  String get linkCopiedMessage => 'લિંક ક્લિપબોર્ડ પર કોપી કરવામાં આવી છે';

  @override
  String get commentsTitle => 'ટિપ્પણીઓ';

  @override
  String get noCommentsMessage => 'હજુ સુધી કોઈ ટિપ્પણી નથી.';

  @override
  String get writeCommentHint => 'તમે આ વિશે શું વિચારો છો?';

  @override
  String get replyAction => 'જવાબ આપો';

  @override
  String viewReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count જવાબો જુઓ',
      one: '1 જવાબ જુઓ',
    );
    return '$_temp0';
  }

  @override
  String get hideReplies => 'જવાબો છુપાવો';

  @override
  String get editCommentAction => 'ટિપ્પણી સંપાદિત કરો';

  @override
  String get deleteCommentAction => 'ટિપ્પણી કાઢી નાખો';

  @override
  String get deleteCommentTitle => 'ટિપ્પણી કાઢી નાખવી છે?';

  @override
  String get deleteCommentConfirmation => 'આ ટિપ્પણી દૂર કરવામાં આવશે.';

  @override
  String get reportCommentTitle => 'ટિપ્પણીની જાણ કરો';

  @override
  String get commentReportedMessage =>
      'ટિપ્પણીની જાણ કરવામાં આવી છે. સમુદાયને સુરક્ષિત રાખવામાં મદદ કરવા બદલ આભાર.';

  @override
  String get alreadyReportedComment =>
      'તમે આ ટિપ્પણીની જાણ પહેલેથી કરી દીધી છે.';

  @override
  String commentTooLongError(int max) {
    return 'ટિપ્પણી $max અક્ષરો કે તેથી ઓછી હોવી જોઈએ';
  }

  @override
  String replyingToLabel(String username) {
    return '@$username ને જવાબ આપી રહ્યા છો';
  }

  @override
  String get editingCommentLabel => 'ટિપ્પણી સંપાદિત કરી રહ્યા છો';

  @override
  String get alertsFilterAll => 'બધા';

  @override
  String get alertsFilterQuotes => 'ક્વોટ';

  @override
  String get alertsFilterLikes => 'પસંદ';

  @override
  String get alertsFilterComments => 'ટિપ્પણીઓ';

  @override
  String get alertsFilterFollowers => 'ફોલોઅર્સ';

  @override
  String get alertTitleNewLike => 'નવી પસંદ';

  @override
  String get alertTitleNewComment => 'નવી ટિપ્પણી';

  @override
  String get alertTitleMention => 'ઉલ્લેખ';

  @override
  String get alertTitleReply => 'જવાબ';

  @override
  String get alertTitleNewFollower => 'નવો ફોલોઅર';

  @override
  String get alertTitleNewMessage => 'નવો સંદેશ';

  @override
  String get alertTitleVideoReady => 'વિડિઓ તૈયાર';

  @override
  String get alertTitleMilestone => 'માઈલસ્ટોન';

  @override
  String get alertTitleAlert => 'એલર્ટ';

  @override
  String get alertTitleQuoteAlert => 'ક્વોટ એલર્ટ';

  @override
  String get alertSubtitleNewFollowerNoActor => 'તમારો નવો ફોલોઅર છે.';

  @override
  String alertSubtitleNewFollowerActor(String actor) {
    return '$actor તમને ફોલો કરવાનું શરૂ કર્યું.';
  }

  @override
  String get alertSubtitleDefaultNoActor => 'તમારું નવું અપડેટ છે.';

  @override
  String alertSubtitleDefaultActor(String actor) {
    return '$actor એ અપડેટ મોકલ્યું છે.';
  }

  @override
  String get alertQuoteBestMatch => 'શ્રેષ્ઠ મેળ';

  @override
  String get alertQuoteHighlyRated => 'ઉચ્ચ રેટિંગ';

  @override
  String alertQuoteSubtitle(String actor) {
    return '$actor એ ક્વોટ મોકલ્યો.';
  }

  @override
  String get alertQuoteSubtitleFallback => 'કોઈએ ક્વોટ મોકલ્યો.';

  @override
  String get alertQuoteOutcomeAccepted => 'તમારો ક્વોટ સ્વીકારાયો.';

  @override
  String get alertQuoteOutcomeRejected => 'તમારો ક્વોટ પસંદ થયો નથી.';

  @override
  String get alertQuoteQuotaRefunded => 'તમારો ક્વોટા પરત કરવામાં આવ્યો છે.';

  @override
  String get alertSectionToday => 'આજે';

  @override
  String get alertSectionYesterday => 'ગઈકાલે';

  @override
  String get alertSectionLast7Days => 'છેલ્લા 7 દિવસ';

  @override
  String get alertSectionOlder => 'જૂના';

  @override
  String get alertActorAnd => 'અને';

  @override
  String alertActorOthers(int count) {
    return 'વધુ $count લોકો';
  }

  @override
  String get alertTailLikedYourVideo => 'એ તમારો વિડિઓ પસંદ કર્યો';

  @override
  String get alertTailStartedFollowingYou => 'એ તમને ફોલો કરવાનું શરૂ કર્યું';

  @override
  String get alertTailCommented => 'એ ટિપ્પણી કરી:';

  @override
  String get alertTailCommentedOnYourVideo => 'એ તમારા વિડિઓ પર ટિપ્પણી કરી';

  @override
  String get alertTailMentionedYou => 'એ તમારો ઉલ્લેખ કર્યો:';

  @override
  String get alertTailMentionedYouInComments =>
      'એ ટિપ્પણીઓમાં તમારો ઉલ્લેખ કર્યો';

  @override
  String get alertTailRepliedToYourComment => 'એ તમારી ટિપ્પણીનો જવાબ આપ્યો.';

  @override
  String get alertTailRepliedToYourCommentGrouped =>
      'એ તમારી ટિપ્પણીનો જવાબ આપ્યો';

  @override
  String get alertTailSentAQuote => 'એ ક્વોટ મોકલ્યો.';

  @override
  String get alertTailSharedYourVideo => 'એ તમારો વિડિઓ શેર કર્યો';

  @override
  String get alertQuoteAccepted => 'સ્વીકૃત';

  @override
  String get alertQuoteDenied => 'નકારાયેલ';

  @override
  String get alertQuoteCompleted => 'પૂર્ણ';

  @override
  String get alertActionAccept => 'સ્વીકારો';

  @override
  String get alertActionDeny => 'નકારો';

  @override
  String get alertActionChat => 'ચેટ';

  @override
  String get alertActionOpen => 'ખોલો';

  @override
  String get alertActionView => 'જુઓ';

  @override
  String get alertActionProfile => 'પ્રોફાઇલ';

  @override
  String get alertActionDefault => 'ક્રિયા';

  @override
  String get alertActionMessage => 'સંદેશ';

  @override
  String get alertActionFollowBack => 'ફોલો બેક';

  @override
  String get viewQuoteTitle => 'ક્વોટ જુઓ';

  @override
  String get viewQuoteQuotedPrice => 'ક્વોટેડ કિંમત';

  @override
  String get viewQuoteWithdrawn => 'પાછું ખેંચાયું';

  @override
  String get chatUnknownUser => 'અજ્ઞાત';

  @override
  String get chatPeerUnknown => 'ચেટ';

  @override
  String get chatPeerLoadFailed => 'પ્રોફાઇલ લોડ કરી શકાઈ નહીં';

  @override
  String get chatPeerOnline => 'ઓનલાઇન';

  @override
  String chatPeerLastSeen(String time) {
    return 'છેલ્લે ઓનલાઇન $time';
  }

  @override
  String get searchGigsPeopleOrServices => 'નોકરીઓ, લોકો અથવા સેવાઓ શોધો...';

  @override
  String get searchHintShort => 'શોધો';

  @override
  String get recentSearchesTitle => 'તાજેતરનું';

  @override
  String get suggestionsTitle => 'સૂચનો';

  @override
  String get continueTypingPrompt => 'સૂચનો જોવા માટે ટાઇપ કરતા રહો.';

  @override
  String get searchOverlayEmptyMessage => 'નોકરીઓ, લોકો અથવા વિષયો શોધો.';

  @override
  String get seeAllLabel => 'બધું જુઓ';

  @override
  String get searchActionLabel => 'શોધો';

  @override
  String get retryLabel => 'ફરી પ્રયાસ કરો';

  @override
  String get noResultsFoundLabel => 'કોઈ પરિણામ મળ્યું નથી';

  @override
  String get videosTabLabel => 'વિડિઓ';

  @override
  String get peopleTabLabel => 'લોકો';

  @override
  String get topicsTabLabel => 'વિષયો';

  @override
  String get urgentJobsTitle => 'તાત્કાલિક નોકરીઓ';

  @override
  String get nearbyJobsTitle => 'નજીકની નોકરીઓ';

  @override
  String get remoteHybridJobsTitle => 'રિમોટ અને હાઇબ્રિડ';

  @override
  String get discoverEmptyStateMessage =>
      'હજુ અહીં બતાવવા જેવી કોઈ વસ્તુ મળી નથી.';

  @override
  String get discoverPeopleEmptyMessage => 'હજુ સુધી લોકો માટે કોઈ સૂચન નથી.';

  @override
  String get discoverTopicsEmptyMessage => 'હજુ સુધી વિષયોની કોઈ સૂચનાઓ નથી.';

  @override
  String get locationPermissionNeededTitle =>
      'નજીકની નોકરીઓ માટે સ્થાન ચાલુ કરો';

  @override
  String get locationPermissionNeededMessage =>
      'નજીકની ઑન-સાઇટ ગિગ્સ અને વધુ સારી સ્થાનિક સૂચનાઓ મેળવવા માટે સ્થાનની પરવાનગી ચાલુ કરો.';

  @override
  String get locationServiceOffTitle => 'સ્થાન સેવાઓ ચાલુ કરો';

  @override
  String get locationServiceOffMessage =>
      'સ્થાન સેવાઓ હાલમાં બંધ છે, તેથી નજીકની નોકરી વિભાગો મર્યાદિત હોઈ શકે છે.';

  @override
  String kmAwayLabel(int count) {
    return '$count કિમી દૂર';
  }

  @override
  String postsCountLabel(String count) {
    return '$count પોસ્ટ';
  }

  @override
  String viewsCountLabel(String count) {
    return '$count વ્યૂ';
  }

  @override
  String likesCountLabel(String count) {
    return '$count લાઇક';
  }

  @override
  String get tryAgain => 'ફરી પ્રયાસ કરો';

  @override
  String get useCamera => 'કેમેરાનો ઉપયોગ કરો';

  @override
  String get useGallery => 'ગેલેરીનો ઉપયોગ કરો';

  @override
  String get photosTab => 'ફોટા';

  @override
  String get albumsTab => 'આલ્બમ';

  @override
  String get permissionNotificationPrimerMessage =>
      'ViHi uses notifications to keep you updated about messages, quotes, and activity that matters to you.';

  @override
  String get permissionNotificationPrimerFooter =>
      'ગોપનીયતા પ્રથમ: તમે સેટિંગ્સમાં ક્યારેય પણ આ બદલી શકો છો.';

  @override
  String get permissionMicrophonePrimerMessage =>
      'ViHi uses your microphone when you record voiceovers or videos with sound.';

  @override
  String get permissionMicrophonePrimerFooter =>
      'ગોપનીયતા પ્રથમ: તમે રેકોર્ડ કરવાનું પસંદ કરો ત્યારે જ ઑડિયો કૅપ્ચર થાય છે.';

  @override
  String get permissionPhotosPrimerMessage =>
      'ViHi uses your photo library so you can browse photos and videos when you choose to share or update content.';

  @override
  String get permissionCameraPrimerMessage =>
      'ViHi uses your camera so you can capture photos and videos when you choose to create content.';

  @override
  String get permissionLocationTitle => 'સ્થાન ઍક્સેસ';

  @override
  String get permissionLocationPrimerMessage =>
      'ViHi uses your location to tag posts, improve nearby matches, and support location-based features when you use them.';

  @override
  String get permissionMicrophoneBlockedTitle => 'માઇક્રોફોન નિષ્ક્રિય';

  @override
  String get permissionMicrophoneBlockedMessage =>
      'માઇક્રોફોન ઍક્સેસ બંધ છે. ઑડિયો રેકોર્ડ કરવા સેટિંગ્સમાં તેને ચાલુ કરો.';

  @override
  String get permissionMicrophoneRequired =>
      'ઑડિયો રેકોર્ડ કરવા માઇક્રોફોન ઍક્સેસ જરૂરી છે.';

  @override
  String get mediaPickerPermissionMessage =>
      'ViHi uses your photo library so you can browse photos and videos.';

  @override
  String get mediaPickerPermissionBlockedMessage =>
      'ફોટો ઍક્સેસ બંધ છે. લાઇબ્રેરી બ્રાઉઝ કરવાનું ચાલુ રાખવા સેટિંગ્સ ખોલો.';

  @override
  String get mediaPickerNoAlbumsFound => 'કોઈ આલ્બમ મળ્યા નથી.';

  @override
  String get cameraScreenPermissionMessage =>
      'ViHi uses your camera so you can capture photos and videos in ViHi.';

  @override
  String mediaPickerSelectedCount(int count) {
    return '$count પસંદ';
  }

  @override
  String get mediaPickerHdLabel => 'HD';

  @override
  String get cameraModeVideo => 'વિડિઓ';

  @override
  String get cameraModePhoto => 'ફોટો';

  @override
  String get createPostLocationPermissionRequiredMessage =>
      'પોસ્ટ બનાવવા અને AI વિશ્લેષણ ચલાવવા સ્થાનની પરવાનગી જરૂરી છે.';

  @override
  String get createPostInProgressMessage =>
      'હાલની પોસ્ટ પૂર્ણ થાય ત્યાં સુધી રાહ જુઓ.';

  @override
  String get createPostDialogTitle => 'તમે શું\nપોસ્ટ કરવા માંગો છો?';

  @override
  String get createPostNormalOptionTitle => 'સામાન્ય પોસ્ટ';

  @override
  String get createPostNormalOptionSubtitle => 'સામાન્ય વિડિઓ શેર કરો';

  @override
  String get createPostGigOptionTitle => 'ગિગ પોસ્ટ';

  @override
  String get createPostGigOptionSubtitle => 'ગિગ વિડિઓ શેર કરો';

  @override
  String get alertGenericLikedYourVideo => 'તમારો વિડિઓ પસંદ કરવામાં આવ્યો';

  @override
  String get alertGenericStartedFollowingYou => 'તમારો નવો ફોલોઅર છે';

  @override
  String get alertGenericCommented => 'નવી ટિપ્પણી:';

  @override
  String get alertGenericCommentedOnYourVideo =>
      'તમારા વિડિઓ પર નવી ટિપ્પણી આવી છે';

  @override
  String get alertGenericMentionedYou => 'તમારો ઉલ્લેખ થયો છે:';

  @override
  String get alertGenericMentionedYouInComments =>
      'ટિપ્પણીઓમાં તમારો ઉલ્લેખ થયો છે';

  @override
  String get alertGenericRepliedToYourComment =>
      'તમારી ટિપ્પણી પર નવો જવાબ આવ્યો છે.';

  @override
  String get alertGenericRepliedToYourCommentGrouped =>
      'તમારી ટિપ્પણી પર નવો જવાબ આવ્યો છે';

  @override
  String get alertGenericSentAQuote => 'કોઈએ ક્વોટ મોકલ્યો.';

  @override
  String get alertGenericSharedYourVideo => 'તમારો વિડિઓ શેર કરવામાં આવ્યો';

  @override
  String chatBlockTitle(String username) {
    return '$username ને બ્લોક કરશો?';
  }

  @override
  String get chatBlockDescription =>
      'તેઓ હવે તમને મેસેજ કરી, કૉલ કરી કે ચેટમાં તમારું પ્રોફાઇલ શોધી શકશે નહીં.';

  @override
  String get chatAlsoReportLabel => 'સાથે સાથે રિપોર્ટ કરો';

  @override
  String get chatAlsoReportMessage =>
      'અમારી ટીમ આ એકાઉન્ટની સમીક્ષા કરી શકે તે માટે રિપોર્ટ મોકલો.';

  @override
  String chatAlsoBlockLabel(String username) {
    return '$username ને પણ બ્લોક કરો';
  }

  @override
  String get chatAlsoBlockMessage =>
      'તેઓ હવે ViHi પર તમારો સંપર્ક કરી શકશે નહીં.';

  @override
  String get chatReportAndBlock => 'રિપોર્ટ કરો અને બ્લોક કરો';

  @override
  String get chatBlockRestrictedByWorkflow =>
      'તમારા વચ્ચે સક્રિય રીતે હાયર કરાયેલ ગિગ હોય ત્યારે તમે આ યુઝરને બ્લોક કરી શકશો નહીં.';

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
      'This person\'s identity is verified by government ID.';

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

/// The translations for Gujarati, as used in India (`gu_IN`).
class AppLocalizationsGuIn extends AppLocalizationsGu {
  AppLocalizationsGuIn() : super('gu_IN');

  @override
  String get appName => 'ViHi';

  @override
  String get continueButton => 'આગળ વધો';

  @override
  String get cancel => 'રદ કરો';

  @override
  String get skip => 'છોડી દો';

  @override
  String get save => 'સાચવો';

  @override
  String get done => 'સંપન્ન';

  @override
  String get next => 'આગળ';

  @override
  String get back => 'પાછળ';

  @override
  String get search => 'શોધો';

  @override
  String get home => 'હોમ';

  @override
  String get discover => 'શોધો';

  @override
  String get retry => 'ફરી પ્રયાસ કરો';

  @override
  String get chooseLanguageTitle => 'તમારી ભાષા\nપસંદ કરો';

  @override
  String get chooseLanguageSubtitle =>
      'આગળ વધવા માટે તમારી પસંદગીની ભાષા પસંદ કરો. આ એપની માહિતી અપડેટ કરશે.';

  @override
  String get searchLanguage => 'ભાષા શોધો';

  @override
  String get phoneScreenTitle => 'તમારો ફોન નંબર\nદાખલ કરો';

  @override
  String get phoneScreenSubtitle => 'અમે તમને એક વેરિફિકેશન કોડ મોકલીશું';

  @override
  String get otpTitle => 'OTP દાખલ કરો';

  @override
  String get otpSubtitle => 'તમારા ફોન પર 6 અંકનો કોડ આવ્યો હશે';

  @override
  String get resendCode => 'કોડ ફરીથી મોકલો';

  @override
  String resendCodeIn(int seconds) {
    return '$seconds સેકન્ડમાં કોડ ફરીથી મોકલો';
  }

  @override
  String get didNotReceiveCode => 'કોડ નથી મળ્યો?';

  @override
  String get splashTitle => 'ViHi માં સ્વાગત છે';

  @override
  String get splashSubtitle => 'જોડાઓ, શેર કરો, પ્રેરિત કરો';

  @override
  String get getStarted => 'શરૂ કરો';

  @override
  String get onboardingNameTitle => 'તમારું નામ શું છે?';

  @override
  String get onboardingNameSubtitle =>
      'તમારું નામ ઉમેરો જેથી અન્ય લોકો તમને શોધી શકે';

  @override
  String get firstName => 'પ્રથમ નામ';

  @override
  String get lastName => 'અટક';

  @override
  String get onboardingDobTitle => 'તમારો જન્મદિવસ ક્યારે છે?';

  @override
  String get onboardingDobSubtitle =>
      'ViHi uses your birthday to confirm you meet the 18+ requirement and personalize your experience.';

  @override
  String get minimumAgeRequirement => 'You must be at least 18 to use ViHi.';

  @override
  String get selectDate => 'તારીખ પસંદ કરો';

  @override
  String get onboardingProfileTitle => 'તમારી પ્રોફાઇલ સેટ કરો';

  @override
  String get onboardingProfileSubtitle =>
      'તમારી પ્રોફાઇલ પૂર્ણ કરવા માટે ફોટો અને યુઝરનેમ ઉમેરો';

  @override
  String get username => 'યુઝરનેમ';

  @override
  String get usernameAvailable => 'યુઝરનેમ ઉપલબ્ધ છે';

  @override
  String get usernameTaken => 'યુઝરનેમ પહેલેથી લેવાયેલું છે';

  @override
  String get addPhoto => 'ફોટો ઉમેરો';

  @override
  String get changePhoto => 'ફોટો બદલો';

  @override
  String get onboardingPermissionsTitle => 'પરવાનગીઓ સક્ષમ કરો';

  @override
  String get onboardingPermissionsSubtitle =>
      'આ પરવાનગીઓ અમને વધુ સારો અનુભવ આપવામાં મદદ કરે છે';

  @override
  String get cameraPermission => 'કેમેરા';

  @override
  String get cameraPermissionDesc => 'ફોટા અને વીડિયો લો';

  @override
  String get microphonePermission => 'માઇક્રોફોન';

  @override
  String get microphonePermissionDesc => 'વીડિયો માટે ઓડિયો રેકોર્ડ કરો';

  @override
  String get notificationPermission => 'સૂચનાઓ';

  @override
  String get notificationPermissionDesc => 'તાજી પ્રવૃત્તિઓથી અપડેટ રહો';

  @override
  String get allowAll => 'બધું મંજૂર કરો';

  @override
  String get onboardingFollowTitle => 'તમારા ઓળખીતા લોકો';

  @override
  String get onboardingFollowSubtitle =>
      'શરૂ કરવા માટે કેટલાક એકાઉન્ટ્સને ફોલો કરો';

  @override
  String get follow => 'ફોલો કરો';

  @override
  String get following => 'ફોલો કરી રહ્યા છો';

  @override
  String get profileTitle => 'પ્રોફાઇલ';

  @override
  String get settings => 'સેટિંગ્સ';

  @override
  String get gigRadius => 'ગિગ વિસ્તાર';

  @override
  String get showOnlyNearbyGigs => 'ફક્ત નજીકની ગિગ્સ બતાવો';

  @override
  String get gigRadiusPreferenceSubtitle =>
      'ઝડપી મુસાફરી માટે તમારી નોકરી શોધને નજીકના વિસ્તાર સુધી મર્યાદિત કરે છે.';

  @override
  String gigRadiusValue(int value) {
    return '$value કિમી';
  }

  @override
  String get turnOnCaptions => 'કૅપ્શન ચાલુ કરો';

  @override
  String get showCaptionsWhileWatchingVideos => 'વીડિયો જોતી વખતે કૅપ્શન બતાવો';

  @override
  String get captionSize => 'કૅપ્શન કદ';

  @override
  String get captionSizeSmall => 'નાનું';

  @override
  String get captionSizeDefault => 'ડિફૉલ્ટ';

  @override
  String get captionSizeMedium => 'મધ્યમ';

  @override
  String get captionSizeLarge => 'મોટું';

  @override
  String get captionSizeExtraLarge => 'ખૂબ મોટું';

  @override
  String get captionPreview => 'કૅપ્શન પૂર્વાવલોકન';

  @override
  String get captionsPreparingTitle => 'કૅપ્શન તૈયાર થઈ રહ્યાં છે';

  @override
  String get captionsPreparingMessage =>
      'કૅપ્શન તૈયાર થતા જ વિકલ્પો અહીં દેખાશે.';

  @override
  String get helpSupport => 'મદદ અને સહાય';

  @override
  String get about => 'વિશે';

  @override
  String get welcomeToVihi => 'ViHi માં સ્વાગત છે!';

  @override
  String get logout => 'લોગ આઉટ';

  @override
  String get logoutConfirmTitle => 'લોગ આઉટ';

  @override
  String get logoutConfirmMessage => 'શું તમે ખરેખર લોગ આઉટ કરવા માંગો છો?';

  @override
  String get feedForYou => 'તમારા માટે';

  @override
  String get feedFollowing => 'ફોલો કરી રહ્યા છો';

  @override
  String get feedGigs => 'નોકરીઓ';

  @override
  String get quote => 'બોલી';

  @override
  String get errorGeneric => 'કંઈક ખોટું થયું છે. કૃપા કરીને ફરી પ્રયાસ કરો.';

  @override
  String get errorNetwork => 'કનેક્શન ભૂલ. કૃપા કરીને તમારું ઇન્ટરનેટ તપાસો.';

  @override
  String get offlineBannerMessage =>
      'તમે ઓફલાઇન છો. કેટલીક સુવિધાઓ મર્યાદિત હોઈ શકે છે.';

  @override
  String get errorInvalidOtp => 'અમાન્ય OTP. કૃપા કરીને ફરી પ્રયાસ કરો.';

  @override
  String get pageNotFound => 'પેજ મળ્યું નથી';

  @override
  String get phoneNumber => 'ફોન નંબર';

  @override
  String get or => 'અથવા';

  @override
  String get signWithGoogle => 'Google થી સાઇન ઇન કરો';

  @override
  String get wrongCodeTryAgain => 'ખોટો કોડ, કૃપા કરીને ફરી પ્રયાસ કરો';

  @override
  String get failedToGetIdToken => 'ID ટોકન મેળવવામાં નિષ્ફળતા';

  @override
  String get phoneNumberNotSet => 'ફોન નંબર સેટ કરેલ નથી';

  @override
  String get blockedAccounts => 'બ્લોક કરેલા એકાઉન્ટ્સ';

  @override
  String get unblock => 'અનબ્લોક કરો';

  @override
  String get editProfile => 'પ્રોફાઇલ સંપાદિત કરો';

  @override
  String get fullName => 'આખું નામ';

  @override
  String get gender => 'જાતિ';

  @override
  String get bioAbout => 'બાયો / વિશે';

  @override
  String get phoneNo => 'ફોન નં.';

  @override
  String get gigHistory => 'નોકરીનો ઇતિહાસ';

  @override
  String get quoteHistory => 'બોલીનો ઇતિહાસ';

  @override
  String get profilePosts => 'પોસ્ટ્સ';

  @override
  String get profileFollowers => 'ફોલોઅર્સ';

  @override
  String get profileRatings => 'રેટિંગ્સ';

  @override
  String get profileGigs => 'નોકરીઓ';

  @override
  String get postUploadedSuccess => 'પોસ્ટ સફળતાપૂર્વક અપલોડ થઈ!';

  @override
  String get videoFeedComingSoon => 'વીડિયો ફીડ ટૂંક સમયમાં આવી રહ્યું છે';

  @override
  String get connectBackendToLoadVideos =>
      'વીડિયો લોડ કરવા માટે બેકએન્ડ સાથે કનેક્ટ કરો';

  @override
  String get addAudio => 'ઓડિયો ઉમેરો';

  @override
  String get royaltyFreeMusic => 'રોયલ્ટી ફ્રી સંગીત';

  @override
  String get browseBuiltInLibrary => 'અમારી લાઇબ્રેરી બ્રાઉઝ કરો';

  @override
  String get yourMusic => 'તમારું સંગીત';

  @override
  String get pickFromDevice => 'તમારા ઉપકરણમાંથી પસંદ કરો';

  @override
  String get recordVoice => 'અવાજ રેકોર્ડ કરો';

  @override
  String get recordYourOwnNarration => 'તમારું પોતાનું વર્ણન રેકર્ડ કરો';

  @override
  String get add => 'ઉમેરો';

  @override
  String get segmentRemoved => 'સેગમેન્ટ દૂર કરવામાં આવ્યું';

  @override
  String get segmentAdded => 'સેગમેન્ટ ઉમેરવામાં આવ્યું!';

  @override
  String get audioRemoved => 'ઓડિયો દૂર કરવામાં આવ્યો';

  @override
  String get exportError => 'એક્સપોર્ટ ભૂલ';

  @override
  String get failedToRenderVideo => 'વીડિયો રેન્ડર કરવામાં નિષ્ફળતા';

  @override
  String get processingVideo => 'વીડિયો પ્રક્રિયા હેઠળ છે...';

  @override
  String get exporting => 'એક્સપોર્ટ થઈ રહ્યું છે...';

  @override
  String get failedToDownloadMusic =>
      'સંગીત ડાઉનલોડ કરવામાં નિષ્ફળતા. ફરી પ્રયાસ કરો.';

  @override
  String get libraryMusicApplied => 'લાઇબ્રેરી સંગીત લાગુ કરવામાં આવ્યું';

  @override
  String get camera => 'કેમેરા';

  @override
  String get gallery => 'ગેલેરી';

  @override
  String get cameraAccess => 'કેમેરા એક્સેસ';

  @override
  String get photoLibraryAccess => 'ફોટો લાઇબ્રેરી એક્સેસ';

  @override
  String get cameraAccessMessage =>
      'ViHi uses your camera so you can take a profile photo when you choose. This helps others recognize you.';

  @override
  String get photoLibraryAccessMessage =>
      'ViHi uses your photo library so you can choose a profile photo when you choose. This helps others recognize you.';

  @override
  String get openSettings => 'સેટિંગ્સ ખોલો';

  @override
  String get cameraDisabled => 'કેમેરા અક્ષમ છે';

  @override
  String get photosDisabled => 'ફોટા અક્ષમ છે';

  @override
  String get cameraDisabledMessage =>
      'કેમેરા એક્સેસ અક્ષમ છે. ફોટા લેવા માટે કૃપા કરીને સેટિંગ્સમાં જઈ તેને સક્ષમ કરો.';

  @override
  String get photosDisabledMessage =>
      'ફોટો લાઇબ્રેરી એક્સેસ અક્ષમ છે. ફોટા પસંદ કરવા માટે કૃપા કરીને સેટિંગ્સમાં જઈ તેને સક્ષમ કરો.';

  @override
  String get deny => 'ના પાડો';

  @override
  String get ok => 'ઠીક છે';

  @override
  String get inbox => 'ઇનબોક્સ';

  @override
  String get searchInbox => 'ઇનબોક્સ શોધો...';

  @override
  String get inboxFilterAll => 'બધા';

  @override
  String get inboxFilterUnread => 'વાંચ્યા નથી';

  @override
  String get inboxFilterGigs => 'ગિગ્સ';

  @override
  String get inboxWorkflowQuoteAccepted => 'ક્વોટ સ્વીકારાયો';

  @override
  String get inboxWorkflowHired => 'હાયર કરવામાં આવ્યા';

  @override
  String get inboxWorkflowStartRequested => 'શરૂ કરવાની વિનંતી કરવામાં આવી';

  @override
  String get inboxWorkflowInProgress => 'પ્રગતિમાં';

  @override
  String get inboxWorkflowCompletionRequested =>
      'પૂર્ણ કરવાની વિનંતી કરવામાં આવી';

  @override
  String get inboxWorkflowReviewPending => 'રીવ્યુ બાકી છે';

  @override
  String get inboxWorkflowCancellationPending => 'રદ કરવાની પ્રક્રિયા બાકી છે';

  @override
  String get inboxWorkflowGigUpdate => 'ગિગ અપડેટ';

  @override
  String inboxWorkflowActiveGigs(int count) {
    return '$count સક્રિય ગિગ્સ';
  }

  @override
  String get typeAMessage => 'સંદેશ લખો...';

  @override
  String get messages => 'સંદેશાઓ';

  @override
  String get noChatsYet => 'હજી સુધી કોઈ ચેટ નથી';

  @override
  String get noChatsDescription =>
      'જ્યારે તમે કોઈની સાથે જોડાશો, ત્યારે તમારી વાતચીત અહીં દેખાશે.';

  @override
  String get accept => 'સ્વીકારો';

  @override
  String get reject => 'નકારો';

  @override
  String get decline => 'નકારશો';

  @override
  String get connectionRequest => 'કનેક્શન વિનંતી';

  @override
  String get viewProfile => 'પ્રોફાઇલ જુઓ';

  @override
  String get hired => 'કામ પર રાખ્યા';

  @override
  String get confirmHiring => 'કામ પર રાખવાની પુષ્ટિ કરો';

  @override
  String get confirmHiringTitle => 'તમે કામ પર રાખવા જઈ રહ્યા છો';

  @override
  String get addPost => 'પોસ્ટ ઉમેરો';

  @override
  String get newPost => 'નવી પોસ્ટ';

  @override
  String get createGigPost => 'નોકરીની પોસ્ટ બનાવો';

  @override
  String get selectMedia => 'મીડિયા પસંદ કરો';

  @override
  String get nextStep => 'આગળ';

  @override
  String get alerts => 'એલર્ટ્સ';

  @override
  String get noNotifications => 'હજી સુધી કોઈ સૂચના નથી';

  @override
  String get noNotificationsDescription =>
      'જ્યારે તમને સૂચનાઓ મળશે ત્યારે તે અહીં દેખાશે.';

  @override
  String get ratingsAndReviews => 'રેટિંગ્સ અને રિવ્યૂઝ';

  @override
  String get notificationSettings => 'સૂચના સેટિંગ્સ';

  @override
  String get language => 'ભાષા';

  @override
  String get locationSettings => 'લોકેશન સેટિંગ્સ';

  @override
  String get clearCache => 'કેશ સાફ કરો';

  @override
  String get cacheCleared => 'કેશ સાફ કરવામાં આવી';

  @override
  String get reportProblem => 'સમસ્યાની જાણ કરો';

  @override
  String get account => 'એકાઉન્ટ';

  @override
  String get preferences => 'પસંદગીઓ';

  @override
  String get support => 'સપોર્ટ';

  @override
  String get continueToChat => 'ચેટ શરૂ રાખો';

  @override
  String get youAreHired => 'તમને કામ પર રાખવામાં આવ્યા છે!';

  @override
  String get hiredExclamation => 'કામ પર રાખ્યા!';

  @override
  String youHaveBeenHiredBy(String name) {
    return 'તમને $name દ્વારા કામ પર રાખવામાં આવ્યા છે!\nકામ શરૂ કરવાનો સમય થઈ ગયો છે.';
  }

  @override
  String hiringOfConfirmed(String name) {
    return '$name ને કામ પર રાખવાની પુષ્ટિ થઈ ગઈ છે!\nમદદ જલ્દી પહોંચશે.';
  }

  @override
  String get yesHire => 'હા, કામ પર રાખો';

  @override
  String get confirmHiringQuestion => 'કામ પર રાખવાની પુષ્ટિ કરો છો?';

  @override
  String areYouSureWantToHire(String name) {
    return 'શું તમે ખરેખર $name ને\nકામ પર રાખવા માંગો છો?';
  }

  @override
  String get notificationsDisabled => 'સૂચનાઓ અક્ષમ છે';

  @override
  String get notificationsDisabledMessage =>
      'સૂચનાઓ અક્ષમ છે. અપડેટ્સ મેળવવા માટે કૃપા કરીને સેટિંગ્સમાં જઈ તેને સક્ષમ કરો.';

  @override
  String get locationDisabled => 'લોકેશન અક્ષમ છે';

  @override
  String get locationDisabledMessage =>
      'લોકેશન એક્સેસ અક્ષમ છે. આ આ સુવિધાનો ઉપયોગ કરવા માટે કૃપા કરીને સેટિંગ્સમાં જઈ તેને સક્ષમ કરો.';

  @override
  String get reportUser => 'વપરાશકર્તાની જાણ કરો';

  @override
  String get reportUserMessage =>
      'કૃપા કરીને આ વપરાશકર્તાની જાણ કરવા માટેનું કારણ પસંદ કરો.';

  @override
  String get report => 'રિપોર્ટ કરો';

  @override
  String get reportWhyTitle => 'તમે આ એકાઉન્ટની રિપોર્ટ શા માટે કરી રહ્યા છો?';

  @override
  String get reportWhySubtitle =>
      'તમારી રિપોર્ટ ગુપ્ત છે; ભયની સ્થિતિમાં સ્થાનિક ઇમર્જન્સી સેવાઓનો સંપર્ક કરો.';

  @override
  String get reportWhyPostTitle =>
      'તમે આ પોસ્ટનો રિપોર્ટ શા માટે કરી રહ્યા છો?';

  @override
  String get reportWhyPostSubtitle =>
      'તમારો ડેટા અનામી રહેશે અને તે ViHi ને સુરક્ષિત રાખવામાં મદદ કરે છે.';

  @override
  String get reportReasonFake => 'નકલી અથવા કોઈની નકલ કરવી';

  @override
  String get reportReasonScam => 'ઘોટાળો અથવા વંચનાત્મક પ્રવૃત્તિ';

  @override
  String get reportReasonMisleading => 'ગેરમાર્ગે દોરનાર સેવા પ્રદાતાની માહિતી';

  @override
  String get reportReasonHarassment => 'ઉત્પીড়ન અથવા અપમાનજનક વર્તન';

  @override
  String get reportReasonSpam => 'સ્પામ એકાઉન્ટ';

  @override
  String get reportReasonIllegal => 'ગેરકાયદેસર અથવા અસુરક્ષિત સેવાઓ ઓફર કરવી';

  @override
  String get reportReasonSuspicious => 'સંશયાસ્પદ પ્રવૃત્તિ';

  @override
  String get reportReasonOther => 'અન્ય';

  @override
  String get reportOtherPlaceholder => 'તમારા રિપોર્ટનું કારણ અહીં લખો.';

  @override
  String get reportThanksTitle => 'તમારા અભિપ્રાય માટે આભાર';

  @override
  String get reportThanksMessage =>
      'ViHi ને સુરક્ષિત રાખવામાં મદદ કરવા બદલ આભાર. અમારી ટીમ આ રિપોર્ટની સમીક્ષા કરશે અને જરૂરી હોય તો યોગ્ય કાર્યવાહી કરશે.';

  @override
  String get reportThanksButton => 'હોમ';

  @override
  String get reportAndBlock => 'રિપોર્ટ કરો અને બ્લૉક કરો';

  @override
  String blockUsername(String username) {
    return 'બ્લોક કરો $username';
  }

  @override
  String get blockUser => 'વપરાશકર્તાને બ્લોક કરો';

  @override
  String get blockUserMessage =>
      'શું તમે ખરેખર આ વપરાશકર્તાને બ્લોક કરવા માંગો છો? તમને હવે પછી તેમના તરફથી કોઈ સંદેશા મળશે નહીં.';

  @override
  String get chatSafetyActionError => 'આ ક્રિયા હાલમાં પૂર્ણ કરી શકાતી નથી.';

  @override
  String get chatSafetyStatusError =>
      'આ વાતચીત માટે બ્લોક સ્થિતિ ચકાસી શકાઈ નથી.';

  @override
  String get chatDeleteChat => 'ચેટ કાઢી નાખો';

  @override
  String get chatDeleteChatTitle => 'આ ચેટ કાઢી નાખવી?';

  @override
  String get chatDeleteChatMessage =>
      'આ વાતચીત તમારા ઇનબોક્સમાંથી દૂર કરી દેવામાં આવશે.';

  @override
  String get chatDeleteChatSuccess => 'ચેટ કાઢી નાખવામાં આવી';

  @override
  String chatUnblockTitle(String username) {
    return '$username ને અનબ્લોક કરશો?';
  }

  @override
  String get chatUnblockMessage => 'તેઓ ફરીથી તમને સંદેશ મોકલી શકશે.';

  @override
  String get chatBlockedByPeerTitle => 'તમે આ એકાઉન્ટને સંદેશ મોકલી શકતા નથી';

  @override
  String get chatBlockedByPeerMessage =>
      'આ એકાઉન્ટે આ વાતચીતને મર્યાદિત કરી છે.';

  @override
  String get chatBlockedByYouMessage =>
      'તમે આ એકાઉન્ટને બ્લોક કર્યું છે. ફરીથી સંદેશ મોકલવા માટે તેને અનબ્લોક કરો.';

  @override
  String get chatBlockedSendMessageError =>
      'આ વાતચીતમાં હવે તમે સંદેશ મોકલી શકતા નથી.';

  @override
  String chatBlockSuccess(String username) {
    return '$username બ્લોક કરવામાં આવ્યો';
  }

  @override
  String chatUnblockSuccess(String username) {
    return '$username અનબ્લોક કરવામાં આવ્યો';
  }

  @override
  String get block => 'બ્લોક';

  @override
  String get shareProfile => 'પ્રોફાઇલ શેર કરો';

  @override
  String get profileTabVideos => 'વિડિયો';

  @override
  String get profileTabGigsPosted => 'પોસ્ટ કરેલી નોકરીઓ';

  @override
  String get profileTabGigsDone => 'પૂર્ણ કરેલી નોકરીઓ';

  @override
  String get profileTabSaved => 'સાચવેલી';

  @override
  String get genderMale => 'પુરુષ';

  @override
  String get genderFemale => 'સ્ત્રી';

  @override
  String get genderOther => 'અન્ય';

  @override
  String get genderPreferNotToSay => 'કહેવું નથી ઇચ્છતા';

  @override
  String get dateOfBirth => 'જન્મ તારીખ';

  @override
  String get country => 'દેશ';

  @override
  String get change => 'ફેરફાર કરો';

  @override
  String nextUsernameChange(String date) {
    return 'આગલો ફેરફાર: $date';
  }

  @override
  String get tapAgainToExit => 'બહાર નીકળવા માટે ફરીથી ટેપ કરો';

  @override
  String get stopExportTitle => 'એક્સપોર્ટ રોકવો છે?';

  @override
  String get backToEditorExportMessage =>
      'જો તમે એડિટર પર પાછા જશો, તો વર્તમાન એક્સપોર્ટ રોકાઈ જશે અને તમારે ફરીથી એક્સપોર્ટ કરવું પડશે. પાછા જવું છે?';

  @override
  String get backExportGoBackMessage =>
      'જો તમે પાછા જશો, તો એક્સપોર્ટ રોકાઈ જશે અને તમારે ફરીથી એક્સપોર્ટ કરવું પડશે. આગળ વધવું છે?';

  @override
  String get goBack => 'પાછા જાઓ';

  @override
  String get stay => 'રહો';

  @override
  String get select => 'પસંદ કરો';

  @override
  String get mediaPickerRecents => 'તાજેતરના';

  @override
  String get mediaPickerPhotos => 'ફોટા';

  @override
  String get mediaPickerVideos => 'વીડિયો';

  @override
  String get mediaPickerAllAlbums => 'બધા આલ્બમ્સ';

  @override
  String get mediaPickerSelectAlbum => 'આલ્બમ પસંદ કરો';

  @override
  String get updateReadyTitle => 'અપડેટ તૈયાર';

  @override
  String get updateReadyMessage =>
      'નવીનતમ ફેરફારો લાગુ કરવા માટે હમણાં ફરી શરૂ કરો.';

  @override
  String get restartNow => 'હમણાં ફરી શરૂ કરો';

  @override
  String get remindMeIn5Min => '5 મિનિટ પછી યાદ કરાવો';

  @override
  String get updateAvailableTitle => 'અપડેટ ઉપલબ્ધ છે';

  @override
  String get updateAvailableMessage =>
      'પ્લે સ્ટોર પર નવી આવૃત્તિ ઉપલબ્ધ છે. નવીનતમ ફીચર્સ મેળવવા માટે હમણાં અપડેટ કરો.';

  @override
  String get update => 'અપડેટ કરો';

  @override
  String get appUpdate => 'એપ અપડેટ';

  @override
  String get appStore => 'એપ સ્ટોર';

  @override
  String get playStore => 'પ્લે સ્ટોર';

  @override
  String get shorebird => 'શોરબર્ડ';

  @override
  String get appUpdateInstalledVersion => 'હાલની આવૃત્તિ';

  @override
  String get appUpdateCheckAgain => 'ફરી તપાસો';

  @override
  String appUpdateCheckAgainCountdown(int seconds) {
    return '$seconds સેકંડમાં ફરી તપાસો';
  }

  @override
  String get appUpdateStatusNotChecked => 'હજુ તપાસ્યું નથી';

  @override
  String get appUpdateStatusUnsupported => 'ઉપલબ્ધ નથી';

  @override
  String get appUpdateStatusChecking => 'અપડેટ તપાસી રહ્યા છીએ...';

  @override
  String get appUpdateStatusUpToDate => 'નવીનતમ આવૃત્તિ';

  @override
  String get appUpdateStatusAvailable => 'અપડેટ ઉપલબ્ધ છે';

  @override
  String get appUpdateStatusInProgress => 'અપડેટ ચાલી રહ્યું છે';

  @override
  String get appUpdateStatusDownloaded => 'પૂર્ણ કરવા તૈયાર';

  @override
  String get appUpdateStatusOpenStore => 'પ્લે સ્ટોરમાં ખોલો';

  @override
  String get appUpdateStatusError => 'હમણાં તપાસી શક્યા નથી';

  @override
  String get appUpdateDownloadUpdate => 'હમણાં અપડેટ કરો';

  @override
  String get appUpdateRestartToInstall => 'પૂર્ણ કરવા ફરી શરૂ કરો';

  @override
  String get appUpdateOpenPlayStore => 'પ્લે સ્ટોર ખોલો';

  @override
  String get appUpdateDownloadPatch => 'હમણાં અપડેટ કરો';

  @override
  String get appUpdateInstallNow => 'હમણાં ઇન્સ્ટોલ કરો';

  @override
  String get appUpdateRequiredFromPlayStore => 'Play Storeમાંથી જરૂરી';

  @override
  String get appUpdatePatchForCurrentVersion => 'વર્તમાન વર્ઝન માટે પેચ';

  @override
  String get appUpdateShorebirdOutdated => 'પેચ ઉપલબ્ધ છે';

  @override
  String get appUpdateShorebirdRestartRequired => 'ફરી શરૂ કરવું જરૂરી છે';

  @override
  String get appUpdateShorebirdUnavailable => 'આ બિલ્ડમાં ઉપલબ્ધ નથી';

  @override
  String get appUpdateShorebirdBlockedByPlayStore =>
      'પ્લે સ્ટોર અપડેટને પ્રાથમિકતા મળશે';

  @override
  String get appUpdateIosTitle => 'અપડેટ્સ એપ સ્ટોર દ્વારા મળે છે';

  @override
  String get appUpdateIosPlaceholder =>
      'iPhone પર નવા વર્ઝન ઇન્સ્ટોલ કરવા માટે એપ સ્ટોરનો ઉપયોગ કરો. જો પહેલેથી ડાઉનલોડ થયેલા અપડેટને પૂર્ણ કરવા માટે ફરી શરૂ કરવું જરૂરી હોય, તો તમે તે અહીંથી કરી શકો છો.';

  @override
  String get appUpdateCheckingMessage =>
      'તમારા એપ માટે નવી આવૃત્તિ ઉપલબ્ધ છે કે નહીં તે અમે તપાસી રહ્યા છીએ.';

  @override
  String get appUpdateUpToDateMessage =>
      'તમારી પાસે પહેલેથી જ એપની નવીનતમ ઉપલબ્ધ આવૃત્તિ છે.';

  @override
  String get appUpdateAvailableMessageSimple =>
      'એપનું નવું વર્ઝન તૈયાર છે. બધું અપડેટ રાખવા માટે હમણાં અપડેટ કરો.';

  @override
  String get appUpdateStoreRequiredCardMessage =>
      'Play Storeમાં નવું જરૂરી વર્ઝન ઉપલબ્ધ છે. પેચિસ કરતાં સ્ટોર રિલીઝ હંમેશા આગળ રહે તે માટે હમણાં ઇન્સ્ટોલ કરો.';

  @override
  String get appUpdateStoreInProgressCardMessage =>
      'જરૂરી Play Store અપડેટ પહેલેથી ચાલુ છે. તે પૂર્ણ થાય ત્યાં સુધી એપ ખુલ્લી રાખો.';

  @override
  String get appUpdateStoreInstallReadyCardMessage =>
      'જરૂરી Play Store અપડેટ ઇન્સ્ટોલેશન પૂર્ણ કરવા તૈયાર છે.';

  @override
  String get appUpdateInProgressMessage =>
      'તમારું અપડેટ તૈયાર થઈ રહ્યું છે. પૂર્ણ થાય ત્યાં સુધી એપ ખુલ્લી રાખો.';

  @override
  String get appUpdateReadyMessage =>
      'અપડેટ ડાઉનલોડ થઈ ગયું છે. ઇન્સ્ટોલેશન પૂર્ણ કરવા એપને ફરી શરૂ કરો.';

  @override
  String get appUpdatePatchAvailableMessage =>
      'આ ડિવાઇસ પર પહેલેથી ઇન્સ્ટોલ કરેલા વર્ઝન માટે પેચ ઉપલબ્ધ છે.';

  @override
  String get appUpdatePatchReadyAutoRestartMessage =>
      'પેચ તૈયાર છે. હમણાં રીસ્ટાર્ટ કરો અને એપ આપમેળે ફરી શરૂ થશે.';

  @override
  String get appUpdateCloseAppToApply => 'લાગુ કરવા એપ બંધ કરો';

  @override
  String get appUpdateReopenManuallyMessage =>
      'અપડેટ ડાઉનલોડ થયું છે. તેને લાગુ કરવા એપ બંધ કરીને ફરી ખોલો.';

  @override
  String get appUpdateOpenStoreMessage =>
      'પ્લે સ્ટોરમાંથી એપનું નવીનતમ વર્ઝન મેળવો.';

  @override
  String get appUpdateStoreRequiredTitle => 'Play Storeમાંથી જરૂરી';

  @override
  String get appUpdateStoreRequiredMessage =>
      'આ એપને યોગ્ય અપડેટ્સ મળતા રહે તે પહેલાં નવું સ્ટોર વર્ઝન જરૂરી છે. ચાલુ રાખવા Google Playમાંથી અપડેટ કરો.';

  @override
  String get appUpdateStoreInstallRequiredTitle =>
      'જરૂરી Play Store અપડેટ પૂર્ણ કરો';

  @override
  String get appUpdateStoreInstallRequiredMessage =>
      'જરૂરી Play Store અપડેટ ઇન્સ્ટોલ કરવા તૈયાર છે. આ ડિવાઇસને તાજેતરના સમર્થિત વર્ઝન પર રાખવા હમણાં ઇન્સ્ટોલેશન પૂર્ણ કરો.';

  @override
  String get appUpdateUnsupportedBuildTitle => 'આ બિલ્ડમાં અપડેટ્સ ઉપલબ્ધ નથી';

  @override
  String get appUpdateUnsupportedBuildMessage =>
      'આ ડિવાઇસ પર એપનું પ્લે સ્ટોર વર્ઝન ઇન્સ્ટોલ કરો જેથી અહીં અપડેટ્સ મળી શકે.';

  @override
  String get appUpdateErrorMessage =>
      'હમણાં અપડેટ તપાસ પૂર્ણ થઈ શકી નથી. કૃપા કરીને થોડા સમયમાં ફરી પ્રયાસ કરો.';

  @override
  String appUpdateCurrentPatch(int number) {
    return 'હાલનો પેચ: $number';
  }

  @override
  String appUpdateNextPatch(int number) {
    return 'ડાઉનલોડ કરેલો પેચ: $number';
  }

  @override
  String appUpdateAvailableVersionCode(int code) {
    return 'ઉપલબ્ધ વર્ઝન કોડ: $code';
  }

  @override
  String appUpdateStalenessDays(int days) {
    return '$days દિવસથી ઉપલબ્ધ';
  }

  @override
  String get shareWith => 'સાથે શેર કરો';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get whatsappStatus => 'WhatsApp સ્ટેટસ';

  @override
  String get snapchat => 'Snapchat';

  @override
  String get copyLink => 'લિંક કૉપિ કરો';

  @override
  String get share => 'શેર કરો';

  @override
  String get send => 'મોકલો';

  @override
  String get linkCopied => 'લિંક ક્લિપબોર્ડ પર કૉપિ થયું';

  @override
  String get gigRibbonView => 'જુઓ';

  @override
  String get gigDetailsUrgent => 'જરૂરી';

  @override
  String get gigDetailsGigCompleted => 'કામ પૂર્ણ';

  @override
  String get gigDetailsGigInProgress => 'કામ ચાલુ છે';

  @override
  String get gigDetailsEngineerArriving => 'ઇજનેર આવી રહ્યા છે';

  @override
  String get gigDetailsGigStartPending => 'કામ શરૂ થવાની રાહ';

  @override
  String get gigDetailsCancelGig => 'કામ રદ કરો';

  @override
  String get gigDetailsReject => 'અસ્વીકાર';

  @override
  String get gigDetailsStart => 'શરૂ કરો';

  @override
  String get gigDetailsHire => 'નોકરી પર રાખો';

  @override
  String get gigDetailsMarkAsDone => 'પૂર્ણ તરીકે ચિહ્નિત કરો';

  @override
  String get gigHistoryAll => 'બધું';

  @override
  String get gigHistoryThisMonth => 'આ મહિને';

  @override
  String get gigHistoryCompleted => 'પૂર્ણ થયું';

  @override
  String get gigHistoryEmpty => 'હજુ સુધી કોઈ નોકરી નથી.';

  @override
  String get quoteHistoryAll => 'બધું';

  @override
  String get quoteHistoryHired => 'નિયુક્ત';

  @override
  String get quoteHistoryPending => 'બાકી';

  @override
  String get quoteHistoryRejected => 'નકારવામાં આવ્યું';

  @override
  String get notificationsTitle => 'નોટિફિકેશન્સ';

  @override
  String get notificationsPauseAllTitle => 'બધું રોકો';

  @override
  String get notificationsPauseAllSubtitle => 'બધા નોટિફિકેશનો તાત્કાલિક રોકો';

  @override
  String get notificationsPushOnlyInfo =>
      'આ સેટિંગ્સ માત્ર પુશ સૂચનાઓને અસર કરે છે. ઇન-ઍપ એલર્ટ્સ અને ચેટ બેનર્સ તો દેખાતા જ રહેશે.';

  @override
  String get notificationsSystemAlerts => 'સિસ્ટમ એલર્ટ્સ';

  @override
  String get notificationsSocialSection => 'સામાજિક';

  @override
  String get notificationsNewGigPostings => 'નવી નોકરીની જાહેરાતો';

  @override
  String get notificationsQuoteStatusUpdates => 'બિડ સ્થિતિ અપડેટ્સ';

  @override
  String get notificationsLikes => 'પસંદ';

  @override
  String get notificationsFollows => 'ફોલોઝ';

  @override
  String get notificationsMessagesSection => 'સંદેશાઓ';

  @override
  String get notificationsDirectMessages => 'ડાયરેક્ટ મેસેજીસ';

  @override
  String get notificationsComments => 'ટિપ્પણીઓ';

  @override
  String get notificationsMentions => 'ઉલ્લેખો';

  @override
  String get notificationsReplies => 'જવાબો';

  @override
  String get notificationsVideoSection => 'વિડિયો';

  @override
  String get notificationsVideoUpdates => 'વિડિયો અપડેટ્સ';

  @override
  String get notificationsPromotionSection => 'પ્રમોશન';

  @override
  String get notificationsPersonalizedOffers => 'વ્યક્તિગત ઓફર્સ';

  @override
  String get notificationsNewsletter => 'ન્યૂઝલેટર';

  @override
  String get contactSupportIntro =>
      'નીચે અમારો સંપર્ક કરો અથવા સમસ્યા રિપોર્ટ કરો. અમારી ટીમ શક્ય તેટલી વહેલી તકે તમારી સાથે સંપર્ક કરશે.';

  @override
  String get contactSupportSectionCustomerSupport => 'કસ્ટમર સપોર્ટ';

  @override
  String get contactSupportEmailLabel => 'ઇમેઇલ સરનામું';

  @override
  String get contactSupportEmailValue => 'hello@neosenth.com';

  @override
  String get contactSupportReportProblemSubtitle =>
      'અહીં કોઈ સમસ્યા અથવા ટેકનિકલ ફરિયાદ સબમિટ કરો';

  @override
  String get helpSupportSectionContactUs => 'અમારો સંપર્ક કરો';

  @override
  String get helpSupportSectionFaq => 'વારંવાર પૂછાતા પ્રશ્નો';

  @override
  String get helpSupportContactSupportButton => 'સપોર્ટનો સંપર્ક કરો';

  @override
  String get helpSupportFaqQ1 => 'નોકરી કેવી રીતે પોસ્ટ કરવી?';

  @override
  String get helpSupportFaqA1 =>
      'ફીડ ટૅબમાં જઈને + બટન ટૅપ કરો, અથવા નોકરીઓના વિભાગમાં જઈને \"નોકરી પોસ્ટ કરો\" પર ટૅપ કરો. વિગતો ભરીને પ્રકાશિત (પબ્લિશ) કરો.';

  @override
  String get helpSupportFaqQ2 => 'કઈ ચૂકવણીના માર્ગો સમર્થિત છે?';

  @override
  String get helpSupportFaqA2 =>
      'અમે કાર્ડ, UPI અને ડિજિટલ વૉલેટ દ્વારા ચૂકવણી લઈએ છીએ. સેટિંગ્સમાં જઈને ચૂકવણીની પદ્ધતિઓ ઉમેરી અથવા બદલી શકો છો.';

  @override
  String get helpSupportFaqQ3 => 'હું મારું એકાઉન્ટ કેવી રીતે સત્યાપિત કરું?';

  @override
  String get helpSupportFaqA3 =>
      'તમારી પ્રોફાઇલ પૂર્ણ કરો અને મોબાઇલ નંબર ઉમેરો. ઓળખ સત્યાપિત કરવા અમે OTP અથવા લિંક મોકલી શકીએ છીએ.';

  @override
  String get helpSupportFaqQ4 => 'શું હું નિમણૂક પામેલી સેવા રદ કરી શકું?';

  @override
  String get helpSupportFaqA4 =>
      'હા. કામ શરૂ થવા પહેલાં સંબંધિત નોકરી અથવા બિડની વિગતો ખોલીને \"રદ કરો\" પર ટૅપ કરો. રિફંડ અમારી રદ્દીકરણ નીતિ પ્રમાણે થશે.';

  @override
  String get reportProblemIssueTitleLabel => 'ઇશ્યૂ ટાઇટલ';

  @override
  String get reportProblemIssueTitleHint =>
      'ઉદાહરણ: જૉબ વિડિયો અપલોડ થઈ રહ્યો નથી';

  @override
  String get reportProblemDescriptionLabel => 'વર્ણન';

  @override
  String get reportProblemDescriptionHint => 'તમારી સમસ્યા અહીં લખો';

  @override
  String get reportProblemSupportingText => 'સપોર્ટિંગ ટેક્સ્ટ';

  @override
  String get reportProblemUploadProofLabel => 'પ્રૂફ અપલોડ કરો';

  @override
  String get reportProblemUploadButtonTitle => 'ઈમેજ અથવા વીડિયો ઉમેરો';

  @override
  String get reportProblemUploadButtonSubtitle =>
      'વધુમાં વધુ 3 ફાઇલ્સ (દરેક 100MB સુધી)';

  @override
  String get reportProblemSubmitButton => 'સબમિટ';

  @override
  String get customerReviews => 'ગ્રાહક સમીક્ષાઓ';

  @override
  String get gigDetailsAccept => 'સ્વીકારો';

  @override
  String get gigQuoteUnavailable => 'બોલી (અનુપલબ્ધ)';

  @override
  String get gigViewQuote => 'બોલી જુઓ';

  @override
  String get gigQuoteAction => 'બોલી';

  @override
  String get selectedDate => 'પસંદ કરેલી તારીખ';

  @override
  String get myQuotesTitle => 'મારી બોલીઓ';

  @override
  String get quotesFilterAll => 'બધા';

  @override
  String get quotesFilterHired => 'નિમણૂક થયેલ';

  @override
  String get quotesFilterPending => 'બાકી';

  @override
  String get quotesFilterRejected => 'અસ્વીકાર્ય';

  @override
  String get quotesNoQuotes => 'હજી સુધી કોઈ બોલી નથી.';

  @override
  String get quotesCancelConfirmTitle => 'આ બોલી રદ કરવી છે?';

  @override
  String get quotesCancelConfirmMessage =>
      'શું તમે ખરેખર આ બોલી રદ કરવા માંગો છો? આ ક્રિયા પાછી ખેંચી શકાશે નહીં.';

  @override
  String get quotesKeepQuote => 'બોલી રાખો';

  @override
  String get quotesConfirmCancel => 'રદ કરવાની પુષ્ટિ કરો';

  @override
  String get quotesCancelSuccess => 'બોલી સફળતાપૂર્વક રદ કરવામાં આવી';

  @override
  String get quotesCancelError => 'બોલી રદ કરવામાં નિષ્ફળ';

  @override
  String get quotesViewDetails => 'વિગતો જુઓ';

  @override
  String get quotesCancelling => 'રદ કરી રહ્યા છીએ...';

  @override
  String get quotesCancelQuote => 'બોલી રદ કરો';

  @override
  String get quotesStatusPending => 'બાકી';

  @override
  String get quotesStatusAccepted => 'સ્વીકૃત';

  @override
  String get quotesStatusRejected => 'અસ્વીકાર્ય';

  @override
  String get quotesStatusWithdrawn => 'પાછી ખેંચી લીધી';

  @override
  String get quotesStatusHired => 'નિમણૂક થયેલ';

  @override
  String get quotesStatusUnknown => 'અજ્ઞાત';

  @override
  String get quoteDetailsYourAmount => 'તમારી બોલીની રકમ';

  @override
  String get quoteDetailsGigDescription => 'કામનું વર્ણન';

  @override
  String quoteDetailsSubmittedAt(String time) {
    return '$time પહેલા સબમિટ કર્યું';
  }

  @override
  String get quoteDetailsEmployer => 'નિયોક્તા';

  @override
  String get quoteDetailsRejectedMessage =>
      'આ બોલી પસંદ કરવામાં આવી નથી. અન્ય નોકરીઓ શોધો અને અરજી કરવાનું ચાલુ રાખો.';

  @override
  String get quoteDetailsChatWithClient => 'ક્લાયંટ સાથે ચેટ કરો';

  @override
  String get gigDetailTitle => 'કામ';

  @override
  String get quotesSectionTitle => 'બોલીઓ';

  @override
  String get couldNotLoadQuotes => 'બોલીઓ લોડ થઈ શકી નથી';

  @override
  String get quoteAcceptedMessage => 'બોલી સ્વીકારવામાં આવી';

  @override
  String get quoteRejectedMessage => 'બોલી નકારવામાં આવી';

  @override
  String get failedToAcceptQuote => 'બોલી સ્વીકારવામાં નિષ્ફળ';

  @override
  String get failedToRejectQuote => 'બોલી નકારવામાં નિષ્ફળ';

  @override
  String get hiredSuccessMessage =>
      'નિમણૂક થયેલ! તમે વાતચીતમાં ચેટ કરી શકો છો.';

  @override
  String get failedToHire => 'નિમણૂક કરવામાં નિષ્ફળ';

  @override
  String get quoterLabel => 'બોલી લગાવનાર';

  @override
  String get chatAction => 'ચેટ';

  @override
  String get gigNotFound => 'જોબ મળી નથી';

  @override
  String gigQuoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count બિડ',
      one: '1 બિડ',
    );
    return '$_temp0';
  }

  @override
  String get gigPostedByYou =>
      'તમે આ જોબ પોસ્ટ કરી છે. જોબની વિગતોમાંથી બિડ જુઓ.';

  @override
  String get gigQuotedingClosed => 'આ જોબ માટે બિડિંગ બંધ છે.';

  @override
  String quotesLeftToday(int count) {
    return 'આજે બાકી બિડ: $count';
  }

  @override
  String get noQuotesLeftToday =>
      'તમારી પાસે આજે કોઈ બિડ બાકી નથી. આવતીકાલે ફરી પ્રયાસ કરો.';

  @override
  String get quoteAmountLabel => 'રકમ (INR)';

  @override
  String get quotePitchLabel => 'પિચ (વૈકલ્પિક)';

  @override
  String get submitQuoteAction => 'બિડ સબમિટ કરો';

  @override
  String get enterValidAmount => 'માન્ય રકમ દાખલ કરો';

  @override
  String get pitchTooLong => 'પિચ ખૂબ લાંબી છે';

  @override
  String get quoteQueuedOffline => 'ઓનલાઇન થયા પછી બિડ મૂકવામાં આવશે';

  @override
  String get quotePlacedSuccess => 'બિડ સફળતાપૂર્વક મૂકવામાં આવી છે';

  @override
  String get quoteSourceUnavailable =>
      'સ્ત્રોત વિડિઓ અનુપલબ્ધ છે. આ જોબ હવે બિડ સ્વીકારી શકશે નહીં.';

  @override
  String get quotePlaceError => 'બિડ મૂકવામાં નિષ્ફળતા';

  @override
  String get quotesQuotaUnavailable => 'ક્વોટા ઉપલબ્ધ નથી';

  @override
  String get quotesTimeJustNow => 'હમણાં જ';

  @override
  String quotesTimeMinsAgo(int minutes) {
    return '$minutes મિનિટ પહેલા';
  }

  @override
  String quotesTimeHrsAgo(int hours) {
    return '$hours કલાક પહેલા';
  }

  @override
  String quotesTimeDaysAgo(int days) {
    return '$days દિવસ પહેલા';
  }

  @override
  String quotesLeft(int left, int total) {
    return '$left/$total બાકી';
  }

  @override
  String get gigLabel => 'કામ';

  @override
  String quoteCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count બોલીઓ',
      one: '1 બોલી',
    );
    return '$_temp0';
  }

  @override
  String get remoteLabel => 'રિમોટ';

  @override
  String distanceAwayLabel(int km) {
    return '$km કિમી દૂર';
  }

  @override
  String get moreLabel => 'વધુ';

  @override
  String get lessLabel => 'ઓછું';

  @override
  String get editPostLabel => 'પોસ્ટમાં ફેરફાર કરો';

  @override
  String get deletePostLabel => 'કાઢી નાખો';

  @override
  String get deleteVideoTitle => 'વીડિયો કાઢી નાખો';

  @override
  String get deleteVideoConfirmation =>
      'શું તમે ખરેખર આ વીડિયો કાઢી નાખવા માંગો છો? આ પ્રક્રિયા પાછી ખેંચી શકાશે નહીં.';

  @override
  String get notInterestedInPost => 'આ પોસ્ટમાં રસ નથી';

  @override
  String get reportLabel => 'રિપોર્ટ કરો';

  @override
  String get interestedInPost => 'આ પોસ્ટમાં રસ છે';

  @override
  String get notInterestedInVideo => 'મને આ વીડિયોમાં રસ નથી';

  @override
  String notInterestedInCreator(String username) {
    return 'મને @$username માં રસ નથી';
  }

  @override
  String get alreadySeenVideo => 'મેં આ વીડિયો પહેલેથી જોઈ લીધો છે';

  @override
  String get otherLabel => 'અન્ય';

  @override
  String get notInterestedTitle => 'રસ નથી';

  @override
  String get reportReasonHateSpeech => 'ધૃણાસ્પદ ભાષણ';

  @override
  String get reportReasonViolence => 'હિંસા';

  @override
  String get reportReasonNudity => 'નગ્નતા';

  @override
  String get reportReasonMisinformation => 'ખોટી માહિતી';

  @override
  String get reportReasonCopyright => 'કોપીરાઈટ';

  @override
  String get reportReasonSelfHarm => 'સ્વ-નુકસાન';

  @override
  String get reportVideoReasonFake => 'બનાવટી અથવા ગેરમાર્ગે દોરનારું';

  @override
  String get reportVideoReasonScam => 'કૌભાંડ અથવા છેતરપિંડી';

  @override
  String get reportVideoReasonInappropriate => 'અયોગ્ય અથવા વાંધાજનક સામગ્રી';

  @override
  String get reportVideoReasonDangerous => 'ખતરનાક અથવા ગેરકાયદેસર પ્રવૃત્તિ';

  @override
  String get reportVideoReasonHarassment => 'ઉપદ્રવ અથવા અપમાનજનક ભાષા';

  @override
  String get reportVideoReasonNudity => 'નગ્નતા અથવા જાતીય પ્રવૃત્તિ';

  @override
  String get reportVideoReasonPrivacy => 'ગોપનીયતાનું ઉલ્લંઘન';

  @override
  String get originalSoundLabel => 'ઓરિજનલ સાઉન્ડ';

  @override
  String get creatorLabel => 'નિર્માતા';

  @override
  String get userLabel => 'વપરાશકર્તા';

  @override
  String get searchHint => 'શોધશો';

  @override
  String get copyLinkLabel => 'લિંક કોપી કરો';

  @override
  String get whatsappLabel => 'WhatsApp';

  @override
  String get smsLabel => 'SMS';

  @override
  String get facebookLabel => 'Facebook';

  @override
  String get threadsLabel => 'Threads';

  @override
  String get moreShareLabel => 'વધુ';

  @override
  String get linkCopiedMessage => 'લિંક ક્લિપબોર્ડ પર કોપી કરવામાં આવી છે';

  @override
  String get commentsTitle => 'ટિપ્પણીઓ';

  @override
  String get noCommentsMessage => 'હજુ સુધી કોઈ ટિપ્પણી નથી.';

  @override
  String get writeCommentHint => 'તમે આ વિશે શું વિચારો છો?';

  @override
  String get replyAction => 'જવાબ આપો';

  @override
  String viewReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count જવાબો જુઓ',
      one: '1 જવાબ જુઓ',
    );
    return '$_temp0';
  }

  @override
  String get hideReplies => 'જવાબો છુપાવો';

  @override
  String get editCommentAction => 'ટિપ્પણી સંપાદિત કરો';

  @override
  String get deleteCommentAction => 'ટિપ્પણી કાઢી નાખો';

  @override
  String get deleteCommentTitle => 'ટિપ્પણી કાઢી નાખવી છે?';

  @override
  String get deleteCommentConfirmation => 'આ ટિપ્પણી દૂર કરવામાં આવશે.';

  @override
  String get reportCommentTitle => 'ટિપ્પણીની જાણ કરો';

  @override
  String get commentReportedMessage =>
      'ટિપ્પણીની જાણ કરવામાં આવી છે. સમુદાયને સુરક્ષિત રાખવામાં મદદ કરવા બદલ આભાર.';

  @override
  String get alreadyReportedComment =>
      'તમે આ ટિપ્પણીની જાણ પહેલેથી કરી દીધી છે.';

  @override
  String commentTooLongError(int max) {
    return 'ટિપ્પણી $max અક્ષરો કે તેથી ઓછી હોવી જોઈએ';
  }

  @override
  String replyingToLabel(String username) {
    return '@$username ને જવાબ આપી રહ્યા છો';
  }

  @override
  String get editingCommentLabel => 'ટિપ્પણી સંપાદિત કરી રહ્યા છો';

  @override
  String get alertsFilterAll => 'બધા';

  @override
  String get alertsFilterQuotes => 'ક્વોટ';

  @override
  String get alertsFilterLikes => 'પસંદ';

  @override
  String get alertsFilterComments => 'ટિપ્પણીઓ';

  @override
  String get alertsFilterFollowers => 'ફોલોઅર્સ';

  @override
  String get alertTitleNewLike => 'નવી પસંદ';

  @override
  String get alertTitleNewComment => 'નવી ટિપ્પણી';

  @override
  String get alertTitleMention => 'ઉલ્લેખ';

  @override
  String get alertTitleReply => 'જવાબ';

  @override
  String get alertTitleNewFollower => 'નવો ફોલોઅર';

  @override
  String get alertTitleNewMessage => 'નવો સંદેશ';

  @override
  String get alertTitleVideoReady => 'વિડિઓ તૈયાર';

  @override
  String get alertTitleMilestone => 'માઈલસ્ટોન';

  @override
  String get alertTitleAlert => 'એલર્ટ';

  @override
  String get alertTitleQuoteAlert => 'ક્વોટ એલર્ટ';

  @override
  String get alertSubtitleNewFollowerNoActor => 'તમારો નવો ફોલોઅર છે.';

  @override
  String alertSubtitleNewFollowerActor(String actor) {
    return '$actor તમને ફોલો કરવાનું શરૂ કર્યું.';
  }

  @override
  String get alertSubtitleDefaultNoActor => 'તમારું નવું અપડેટ છે.';

  @override
  String alertSubtitleDefaultActor(String actor) {
    return '$actor એ અપડેટ મોકલ્યું છે.';
  }

  @override
  String get alertQuoteBestMatch => 'શ્રેષ્ઠ મેળ';

  @override
  String get alertQuoteHighlyRated => 'ઉચ્ચ રેટિંગ';

  @override
  String alertQuoteSubtitle(String actor) {
    return '$actor એ ક્વોટ મોકલ્યો.';
  }

  @override
  String get alertQuoteSubtitleFallback => 'કોઈએ ક્વોટ મોકલ્યો.';

  @override
  String get alertQuoteOutcomeAccepted => 'તમારો ક્વોટ સ્વીકારાયો.';

  @override
  String get alertQuoteOutcomeRejected => 'તમારો ક્વોટ પસંદ થયો નથી.';

  @override
  String get alertQuoteQuotaRefunded => 'તમારો ક્વોટા પરત કરવામાં આવ્યો છે.';

  @override
  String get alertSectionToday => 'આજે';

  @override
  String get alertSectionYesterday => 'ગઈકાલે';

  @override
  String get alertSectionLast7Days => 'છેલ્લા 7 દિવસ';

  @override
  String get alertSectionOlder => 'જૂના';

  @override
  String get alertActorAnd => 'અને';

  @override
  String alertActorOthers(int count) {
    return 'વધુ $count લોકો';
  }

  @override
  String get alertTailLikedYourVideo => 'એ તમારો વિડિઓ પસંદ કર્યો';

  @override
  String get alertTailStartedFollowingYou => 'એ તમને ફોલો કરવાનું શરૂ કર્યું';

  @override
  String get alertTailCommented => 'એ ટિપ્પણી કરી:';

  @override
  String get alertTailCommentedOnYourVideo => 'એ તમારા વિડિઓ પર ટિપ્પણી કરી';

  @override
  String get alertTailMentionedYou => 'એ તમારો ઉલ્લેખ કર્યો:';

  @override
  String get alertTailMentionedYouInComments =>
      'એ ટિપ્પણીઓમાં તમારો ઉલ્લેખ કર્યો';

  @override
  String get alertTailRepliedToYourComment => 'એ તમારી ટિપ્પણીનો જવાબ આપ્યો.';

  @override
  String get alertTailRepliedToYourCommentGrouped =>
      'એ તમારી ટિપ્પણીનો જવાબ આપ્યો';

  @override
  String get alertTailSentAQuote => 'એ ક્વોટ મોકલ્યો.';

  @override
  String get alertTailSharedYourVideo => 'એ તમારો વિડિઓ શેર કર્યો';

  @override
  String get alertQuoteAccepted => 'સ્વીકૃત';

  @override
  String get alertQuoteDenied => 'નકારાયેલ';

  @override
  String get alertQuoteCompleted => 'પૂર્ણ';

  @override
  String get alertActionAccept => 'સ્વીકારો';

  @override
  String get alertActionDeny => 'નકારો';

  @override
  String get alertActionChat => 'ચેટ';

  @override
  String get alertActionOpen => 'ખોલો';

  @override
  String get alertActionView => 'જુઓ';

  @override
  String get alertActionProfile => 'પ્રોફાઇલ';

  @override
  String get alertActionDefault => 'ક્રિયા';

  @override
  String get alertActionMessage => 'સંદેશ';

  @override
  String get alertActionFollowBack => 'ફોલો બેક';

  @override
  String get viewQuoteTitle => 'ક્વોટ જુઓ';

  @override
  String get viewQuoteQuotedPrice => 'ક્વોટેડ કિંમત';

  @override
  String get viewQuoteWithdrawn => 'પાછું ખેંચાયું';

  @override
  String get chatUnknownUser => 'અજ્ઞાત';

  @override
  String get chatPeerUnknown => 'ચেટ';

  @override
  String get chatPeerLoadFailed => 'પ્રોફાઇલ લોડ કરી શકાઈ નહીં';

  @override
  String get chatPeerOnline => 'ઓનલાઇન';

  @override
  String chatPeerLastSeen(String time) {
    return 'છેલ્લે ઓનલાઇન $time';
  }

  @override
  String get searchGigsPeopleOrServices => 'નોકરીઓ, લોકો અથવા સેવાઓ શોધો...';

  @override
  String get searchHintShort => 'શોધો';

  @override
  String get recentSearchesTitle => 'તાજેતરનું';

  @override
  String get suggestionsTitle => 'સૂચનો';

  @override
  String get continueTypingPrompt => 'સૂચનો જોવા માટે ટાઇપ કરતા રહો.';

  @override
  String get searchOverlayEmptyMessage => 'નોકરીઓ, લોકો અથવા વિષયો શોધો.';

  @override
  String get seeAllLabel => 'બધું જુઓ';

  @override
  String get searchActionLabel => 'શોધો';

  @override
  String get retryLabel => 'ફરી પ્રયાસ કરો';

  @override
  String get noResultsFoundLabel => 'કોઈ પરિણામ મળ્યું નથી';

  @override
  String get videosTabLabel => 'વિડિઓ';

  @override
  String get peopleTabLabel => 'લોકો';

  @override
  String get topicsTabLabel => 'વિષયો';

  @override
  String get urgentJobsTitle => 'તાત્કાલિક નોકરીઓ';

  @override
  String get nearbyJobsTitle => 'નજીકની નોકરીઓ';

  @override
  String get remoteHybridJobsTitle => 'રિમોટ અને હાઇબ્રિડ';

  @override
  String get discoverEmptyStateMessage =>
      'હજુ અહીં બતાવવા જેવી કોઈ વસ્તુ મળી નથી.';

  @override
  String get discoverPeopleEmptyMessage => 'હજુ સુધી લોકો માટે કોઈ સૂચન નથી.';

  @override
  String get discoverTopicsEmptyMessage => 'હજુ સુધી વિષયોની કોઈ સૂચનાઓ નથી.';

  @override
  String get locationPermissionNeededTitle =>
      'નજીકની નોકરીઓ માટે સ્થાન ચાલુ કરો';

  @override
  String get locationPermissionNeededMessage =>
      'નજીકની ઑન-સાઇટ ગિગ્સ અને વધુ સારી સ્થાનિક સૂચનાઓ મેળવવા માટે સ્થાનની પરવાનગી ચાલુ કરો.';

  @override
  String get locationServiceOffTitle => 'સ્થાન સેવાઓ ચાલુ કરો';

  @override
  String get locationServiceOffMessage =>
      'સ્થાન સેવાઓ હાલમાં બંધ છે, તેથી નજીકની નોકરી વિભાગો મર્યાદિત હોઈ શકે છે.';

  @override
  String kmAwayLabel(int count) {
    return '$count કિમી દૂર';
  }

  @override
  String postsCountLabel(String count) {
    return '$count પોસ્ટ';
  }

  @override
  String viewsCountLabel(String count) {
    return '$count વ્યૂ';
  }

  @override
  String likesCountLabel(String count) {
    return '$count લાઇક';
  }

  @override
  String get tryAgain => 'ફરી પ્રયાસ કરો';

  @override
  String get useCamera => 'કેમેરાનો ઉપયોગ કરો';

  @override
  String get useGallery => 'ગેલેરીનો ઉપયોગ કરો';

  @override
  String get photosTab => 'ફોટા';

  @override
  String get albumsTab => 'આલ્બમ';

  @override
  String get permissionNotificationPrimerMessage =>
      'ViHi uses notifications to keep you updated about messages, quotes, and activity that matters to you.';

  @override
  String get permissionNotificationPrimerFooter =>
      'ગોપનીયતા પ્રથમ: તમે સેટિંગ્સમાં ક્યારેય પણ આ બદલી શકો છો.';

  @override
  String get permissionMicrophonePrimerMessage =>
      'ViHi uses your microphone when you record voiceovers or videos with sound.';

  @override
  String get permissionMicrophonePrimerFooter =>
      'ગોપનીયતા પ્રથમ: તમે રેકોર્ડ કરવાનું પસંદ કરો ત્યારે જ ઑડિયો કૅપ્ચર થાય છે.';

  @override
  String get permissionPhotosPrimerMessage =>
      'ViHi uses your photo library so you can browse photos and videos when you choose to share or update content.';

  @override
  String get permissionCameraPrimerMessage =>
      'ViHi uses your camera so you can capture photos and videos when you choose to create content.';

  @override
  String get permissionLocationTitle => 'સ્થાન ઍક્સેસ';

  @override
  String get permissionLocationPrimerMessage =>
      'ViHi uses your location to tag posts, improve nearby matches, and support location-based features when you use them.';

  @override
  String get permissionMicrophoneBlockedTitle => 'માઇક્રોફોન નિષ્ક્રિય';

  @override
  String get permissionMicrophoneBlockedMessage =>
      'માઇક્રોફોન ઍક્સેસ બંધ છે. ઑડિયો રેકોર્ડ કરવા સેટિંગ્સમાં તેને ચાલુ કરો.';

  @override
  String get permissionMicrophoneRequired =>
      'ઑડિયો રેકોર્ડ કરવા માઇક્રોફોન ઍક્સેસ જરૂરી છે.';

  @override
  String get mediaPickerPermissionMessage =>
      'ViHi uses your photo library so you can browse photos and videos.';

  @override
  String get mediaPickerPermissionBlockedMessage =>
      'ફોટો ઍક્સેસ બંધ છે. લાઇબ્રેરી બ્રાઉઝ કરવાનું ચાલુ રાખવા સેટિંગ્સ ખોલો.';

  @override
  String get mediaPickerNoAlbumsFound => 'કોઈ આલ્બમ મળ્યા નથી.';

  @override
  String get cameraScreenPermissionMessage =>
      'ViHi uses your camera so you can capture photos and videos in ViHi.';

  @override
  String mediaPickerSelectedCount(int count) {
    return '$count પસંદ';
  }

  @override
  String get mediaPickerHdLabel => 'HD';

  @override
  String get cameraModeVideo => 'વિડિઓ';

  @override
  String get cameraModePhoto => 'ફોટો';

  @override
  String get createPostLocationPermissionRequiredMessage =>
      'પોસ્ટ બનાવવા અને AI વિશ્લેષણ ચલાવવા સ્થાનની પરવાનગી જરૂરી છે.';

  @override
  String get createPostInProgressMessage =>
      'હાલની પોસ્ટ પૂર્ણ થાય ત્યાં સુધી રાહ જુઓ.';

  @override
  String get createPostDialogTitle => 'તમે શું\nપોસ્ટ કરવા માંગો છો?';

  @override
  String get createPostNormalOptionTitle => 'સામાન્ય પોસ્ટ';

  @override
  String get createPostNormalOptionSubtitle => 'સામાન્ય વિડિઓ શેર કરો';

  @override
  String get createPostGigOptionTitle => 'ગિગ પોસ્ટ';

  @override
  String get createPostGigOptionSubtitle => 'ગિગ વિડિઓ શેર કરો';

  @override
  String get alertGenericLikedYourVideo => 'તમારો વિડિઓ પસંદ કરવામાં આવ્યો';

  @override
  String get alertGenericStartedFollowingYou => 'તમારો નવો ફોલોઅર છે';

  @override
  String get alertGenericCommented => 'નવી ટિપ્પણી:';

  @override
  String get alertGenericCommentedOnYourVideo =>
      'તમારા વિડિઓ પર નવી ટિપ્પણી આવી છે';

  @override
  String get alertGenericMentionedYou => 'તમારો ઉલ્લેખ થયો છે:';

  @override
  String get alertGenericMentionedYouInComments =>
      'ટિપ્પણીઓમાં તમારો ઉલ્લેખ થયો છે';

  @override
  String get alertGenericRepliedToYourComment =>
      'તમારી ટિપ્પણી પર નવો જવાબ આવ્યો છે.';

  @override
  String get alertGenericRepliedToYourCommentGrouped =>
      'તમારી ટિપ્પણી પર નવો જવાબ આવ્યો છે';

  @override
  String get alertGenericSentAQuote => 'કોઈએ ક્વોટ મોકલ્યો.';

  @override
  String get alertGenericSharedYourVideo => 'તમારો વિડિઓ શેર કરવામાં આવ્યો';

  @override
  String chatBlockTitle(String username) {
    return '$username ને બ્લોક કરશો?';
  }

  @override
  String get chatBlockDescription =>
      'તેઓ હવે તમને મેસેજ કરી, કૉલ કરી કે ચેટમાં તમારું પ્રોફાઇલ શોધી શકશે નહીં.';

  @override
  String get chatAlsoReportLabel => 'સાથે સાથે રિપોર્ટ કરો';

  @override
  String get chatAlsoReportMessage =>
      'અમારી ટીમ આ એકાઉન્ટની સમીક્ષા કરી શકે તે માટે રિપોર્ટ મોકલો.';

  @override
  String chatAlsoBlockLabel(String username) {
    return '$username ને પણ બ્લોક કરો';
  }

  @override
  String get chatAlsoBlockMessage =>
      'તેઓ હવે ViHi પર તમારો સંપર્ક કરી શકશે નહીં.';

  @override
  String get chatReportAndBlock => 'રિપોર્ટ કરો અને બ્લોક કરો';

  @override
  String get chatBlockRestrictedByWorkflow =>
      'તમારા વચ્ચે સક્રિય રીતે હાયર કરાયેલ ગિગ હોય ત્યારે તમે આ યુઝરને બ્લોક કરી શકશો નહીં.';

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
      'This person\'s identity is verified by government ID.';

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
