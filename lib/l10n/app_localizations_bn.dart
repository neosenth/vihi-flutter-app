// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'ViHi';

  @override
  String get continueButton => 'এগিয়ে যান';

  @override
  String get cancel => 'বাতিল করুন';

  @override
  String get skip => 'এড়িয়ে যান';

  @override
  String get save => 'সংরক্ষণ করুন';

  @override
  String get done => 'সম্পন্ন';

  @override
  String get next => 'পরবর্তী';

  @override
  String get back => 'পিছনে';

  @override
  String get search => 'অনুসন্ধান';

  @override
  String get home => 'হোম';

  @override
  String get discover => 'Discover';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get chooseLanguageTitle => 'আপনার ভাষা\nনির্বাচন করুন';

  @override
  String get chooseLanguageSubtitle =>
      'এগিয়ে যাওয়ার জন্য আপনার পছন্দের ভাষা নির্বাচন করুন। এটি অ্যাপের বিষয়বস্তু আপডেট করবে।';

  @override
  String get searchLanguage => 'ভাষা খুঁজুন';

  @override
  String get phoneScreenTitle => 'আপনার ফোন নম্বর\nলিখুন';

  @override
  String get phoneScreenSubtitle => 'আমরা আপনাকে একটি যাচাইকরণ পাঠাব code';

  @override
  String get otpTitle => 'OTP লিখুন';

  @override
  String get otpSubtitle => 'আপনি আপনার ফোনে 6 সংখ্যার code পেয়েছেন';

  @override
  String get resendCode => 'আবার পাঠান Code';

  @override
  String resendCodeIn(int seconds) {
    return '$seconds সেকেন্ডে code আবার পাঠান';
  }

  @override
  String get didNotReceiveCode => 'code পাননি?';

  @override
  String get splashTitle => 'ViHi এ স্বাগতম';

  @override
  String get splashSubtitle => 'সংযুক্ত হন, শেয়ার করুন, অনুপ্রাণিত করুন';

  @override
  String get getStarted => 'শুরু করুন';

  @override
  String get onboardingNameTitle => 'আপনার নাম কি?';

  @override
  String get onboardingNameSubtitle =>
      'আপনার নাম যোগ করুন যাতে অন্যরা আপনাকে খুঁজে পায়';

  @override
  String get firstName => 'নামের প্রথম অংশ';

  @override
  String get lastName => 'পদবি';

  @override
  String get onboardingDobTitle => 'আপনার জন্মদিন কবে?';

  @override
  String get onboardingDobSubtitle =>
      'ViHi আপনার birthday ব্যবহার করে নিশ্চিত করুন যে আপনি 18+ এর প্রয়োজনীয়তা পূরণ করেছেন এবং আপনার অভিজ্ঞতা ব্যক্তিগতকৃত করেছেন।';

  @override
  String get minimumAgeRequirement =>
      'ViHi ব্যবহার করার জন্য আপনার বয়স কমপক্ষে ১৮ হতে হবে।';

  @override
  String get selectDate => 'তারিখ নির্বাচন করুন';

  @override
  String get onboardingProfileTitle => 'আপনার profile সেট আপ করুন';

  @override
  String get onboardingProfileSubtitle =>
      'আপনার profile সম্পূর্ণ করতে একটি ছবি এবং ব্যবহারকারীর নাম যোগ করুন';

  @override
  String get username => 'ব্যবহারকারীর নাম';

  @override
  String get usernameAvailable => 'ব্যবহারকারীর নাম available';

  @override
  String get usernameTaken => 'ব্যবহারকারীর নাম ইতিমধ্যে নেওয়া হয়েছে';

  @override
  String get addPhoto => 'ছবি যোগ করুন';

  @override
  String get changePhoto => 'ছবি পরিবর্তন করুন';

  @override
  String get onboardingPermissionsTitle => 'অনুমতি সক্ষম করুন';

  @override
  String get onboardingPermissionsSubtitle =>
      'এই অনুমতিগুলি আমাদের একটি উন্নত অভিজ্ঞতা প্রদান করতে সাহায্য করে';

  @override
  String get cameraPermission => 'ক্যামেরা';

  @override
  String get cameraPermissionDesc => 'ছবি এবং ভিডিও তুলুন';

  @override
  String get microphonePermission => 'মাইক্রোফোন';

  @override
  String get microphonePermissionDesc => 'ভিডিওর জন্য অডিও রেকর্ড করুন';

  @override
  String get notificationPermission => 'বিজ্ঞপ্তি';

  @override
  String get notificationPermissionDesc =>
      'সাম্প্রতিক কার্যকলাপের সাথে আপডেট থাকুন';

  @override
  String get allowAll => 'সব অনুমতি দিন';

  @override
  String get onboardingFollowTitle => 'আপনি যাদের চিনতে পারেন';

  @override
  String get onboardingFollowSubtitle => 'শুরু করতে কিছু অ্যাকাউন্ট ফলো করুন';

  @override
  String get follow => 'ফলো করুন';

  @override
  String get following => 'ফলো করছেন';

  @override
  String get profileTitle => 'Profile';

  @override
  String get settings => 'সেটিংস';

  @override
  String get gigRadius => 'গিগ ব্যাসার্ধ';

  @override
  String get showOnlyNearbyGigs => 'শুধুমাত্র কাছাকাছি দেখান গিগ';

  @override
  String get gigRadiusPreferenceSubtitle =>
      'দ্রুত যাতায়াতের জন্য আপনার গিগ খোঁজা নিকটবর্তী স্থানীয় এলাকায় সীমাবদ্ধ রাখে।';

  @override
  String gigRadiusValue(int value) {
    return '$value কিমি';
  }

  @override
  String get turnOnCaptions => 'ক্যাপশন চালু করুন';

  @override
  String get showCaptionsWhileWatchingVideos =>
      'ভিডিও দেখার সময় ক্যাপশন দেখান';

  @override
  String get captionSize => 'ক্যাপশনের আকার';

  @override
  String get captionSizeSmall => 'ছোট';

  @override
  String get captionSizeDefault => 'ডিফল্ট';

  @override
  String get captionSizeMedium => 'মাঝারি';

  @override
  String get captionSizeLarge => 'বড়';

  @override
  String get captionSizeExtraLarge => 'খুব বড়';

  @override
  String get captionPreview => 'ক্যাপশন preview';

  @override
  String get captionsPreparingTitle => 'ক্যাপশন প্রস্তুত হচ্ছে';

  @override
  String get captionsPreparingMessage =>
      'ক্যাপশন প্রস্তুত হলেই বিকল্পগুলি এখানে দেখা যাবে।';

  @override
  String get helpSupport => 'সাহায্য ও সহযোগিতা';

  @override
  String get about => 'সম্পর্কে';

  @override
  String get welcomeToVihi => 'ViHi এ স্বাগতম!';

  @override
  String get logout => 'লগ আউট';

  @override
  String get logoutConfirmTitle => 'লগ আউট';

  @override
  String get logoutConfirmMessage => 'আপনি কি নিশ্চিত যে আপনি লগ আউট করতে চান?';

  @override
  String get feedForYou => 'আপনার জন্য';

  @override
  String get feedFollowing => 'ফলো করছেন';

  @override
  String get feedGigs => 'গিগ';

  @override
  String get quote => 'কোট';

  @override
  String get errorGeneric => 'কিছু ভুল হয়েছে অনুগ্রহ করে again চেষ্টা করুন৷';

  @override
  String get errorNetwork =>
      'সংযোগ ত্রুটি। অনুগ্রহ করে আপনার ইন্টারনেট পরীক্ষা করুন।';

  @override
  String get offlineBannerMessage =>
      'আপনি অফলাইনে আছেন। কিছু ফিচার সীমিত হতে পারে।';

  @override
  String get errorInvalidOtp => 'অবৈধ OTP। অনুগ্রহ করে again চেষ্টা করুন৷';

  @override
  String get pageNotFound => 'পৃষ্ঠা পাওয়া যায়নি';

  @override
  String get phoneNumber => 'ফোন নম্বর';

  @override
  String get or => 'অথবা';

  @override
  String get signWithGoogle => 'গুগল দিয়ে সাইন ইন করুন';

  @override
  String get wrongCodeTryAgain => 'ভুল Code, অনুগ্রহ করে again চেষ্টা করুন৷';

  @override
  String get failedToGetIdToken => 'Fai ID টোকেন পেতে নেতৃত্বে';

  @override
  String get phoneNumberNotSet => 'ফোন নম্বর সেট করা নেই';

  @override
  String get blockedAccounts => 'ব্লক করা অ্যাকাউন্ট';

  @override
  String get unblock => 'আনব্লক করুন';

  @override
  String get editProfile => 'সম্পাদনা করুন Profile';

  @override
  String get fullName => 'পুরো নাম';

  @override
  String get gender => 'লিঙ্গ';

  @override
  String get bioAbout => 'বায়ো / সম্পর্কে';

  @override
  String get phoneNo => 'ফোন নং';

  @override
  String get gigHistory => 'গিগ ইতিহাস';

  @override
  String get quoteHistory => 'কোট ইতিহাস';

  @override
  String get profilePosts => 'পোস্ট';

  @override
  String get profileFollowers => 'ফলোয়ার';

  @override
  String get profileRatings => 'রেটিং';

  @override
  String get profileGigs => 'গিগ';

  @override
  String get postUploadedSuccess => 'পোস্ট সফলভাবে আপলোড হয়েছে!';

  @override
  String get videoFeedComingSoon => 'ভিডিও Feed শীঘ্রই আসছে';

  @override
  String get connectBackendToLoadVideos =>
      'ভিডিও লোড করতে ব্যাকএন্ডে সংযোগ করুন';

  @override
  String get addAudio => 'অডিও যোগ করুন';

  @override
  String get royaltyFreeMusic => 'রয়্যালটি ফ্রি মিউজিক';

  @override
  String get browseBuiltInLibrary => 'আমাদের বিল্ট-ইন লাইব্রেরি ব্রাউজ করুন';

  @override
  String get yourMusic => 'আপনার মিউজিক';

  @override
  String get pickFromDevice => 'আপনার ডিভাইস থেকে বেছে নিন';

  @override
  String get recordVoice => 'কণ্ঠ রেকর্ড করুন';

  @override
  String get recordYourOwnNarration => 'আপনার নিজস্ব বর্ণনা রেকর্ড করুন';

  @override
  String get add => 'যোগ করুন';

  @override
  String get segmentRemoved => 'সেগমেন্ট সরানো হয়েছে';

  @override
  String get segmentAdded => 'সেগমেন্ট যোগ করা হয়েছে!';

  @override
  String get audioRemoved => 'অডিও সরানো হয়েছে';

  @override
  String get exportError => 'রপ্তানি ত্রুটি';

  @override
  String get failedToRenderVideo => 'ভিডিও রেন্ডার করার জন্য Fai নেতৃত্বে';

  @override
  String get processingVideo => 'ভিডিও প্রসেস করা হচ্ছে...';

  @override
  String get exporting => 'রপ্তানি করা হচ্ছে...';

  @override
  String get failedToDownloadMusic =>
      'Fai সঙ্গীত ডাউনলোড করতে নেতৃত্বে। again চেষ্টা করুন।';

  @override
  String get libraryMusicApplied => 'লাইব্রেরি মিউজিক প্রয়োগ করা হয়েছে';

  @override
  String get camera => 'ক্যামেরা';

  @override
  String get gallery => 'গ্যালারি';

  @override
  String get cameraAccess => 'ক্যামেরা অ্যাক্সেস';

  @override
  String get photoLibraryAccess => 'ফটো লাইব্রেরি অ্যাক্সেস';

  @override
  String get cameraAccessMessage =>
      'ViHi আপনার ক্যামেরা ব্যবহার করে যাতে আপনি যখন চয়ন করেন তখন আপনি একটি profile ছবি তুলতে পারেন৷ এটি অন্যদের আপনাকে চিনতে সাহায্য করে।';

  @override
  String get photoLibraryAccessMessage =>
      'ViHi আপনার ফটো লাইব্রেরি ব্যবহার করে যাতে আপনি যখন চয়ন করেন তখন আপনি একটি profile ফটো চয়ন করতে পারেন৷ এটি অন্যদের আপনাকে চিনতে সাহায্য করে।';

  @override
  String get openSettings => 'সেটিংস খুলুন';

  @override
  String get cameraDisabled => 'ক্যামেরা নিষ্ক্রিয়';

  @override
  String get photosDisabled => 'ফটো নিষ্ক্রিয়';

  @override
  String get cameraDisabledMessage =>
      'ক্যামেরা অ্যাক্সেস অক্ষম করা হয়েছে। সেটিংস খুলুন, ViHi-এর জন্য ক্যামেরার অনুমতি দিন, তারপর ফটো তুলতে এখানে ফিরে আসুন।';

  @override
  String get photosDisabledMessage =>
      'ফটো লাইব্রেরি অ্যাক্সেস অক্ষম করা হয়েছে৷ সেটিংস খুলুন, ViHi-এর জন্য ফটোগুলিকে অনুমতি দিন, তারপর ফটোগুলি নির্বাচন করতে এখানে ফিরে আসুন৷';

  @override
  String get deny => 'প্রত্যাখ্যান করুন';

  @override
  String get ok => 'ঠিক আছে';

  @override
  String get inbox => 'ইনবক্স';

  @override
  String get searchInbox => 'ইনবক্স অনুসন্ধান করুন...';

  @override
  String get inboxFilterAll => 'সব';

  @override
  String get inboxFilterUnread => 'অপঠিত';

  @override
  String get inboxFilterGigs => 'গিগ';

  @override
  String get inboxWorkflowQuoteAccepted => 'কোট গৃহীত';

  @override
  String get inboxWorkflowHired => 'হায়ার করা হয়েছে';

  @override
  String get inboxWorkflowStartRequested => 'শুরু করার অনুরোধ করা হয়েছে';

  @override
  String get inboxWorkflowInProgress => 'চলমান';

  @override
  String get inboxWorkflowCompletionRequested =>
      'সম্পূর্ণ করার অনুরোধ করা হয়েছে';

  @override
  String get inboxWorkflowReviewPending => 'রিভিউ মুলতুবি';

  @override
  String get inboxWorkflowCancellationPending => 'বাতিলকরণ বাকি';

  @override
  String get inboxWorkflowGigUpdate => 'গিগ আপডেট';

  @override
  String inboxWorkflowActiveGigs(int count) {
    return '$count সক্রিয় গিগ';
  }

  @override
  String get typeAMessage => 'একটি message টাইপ করুন...';

  @override
  String get messages => 'Messages';

  @override
  String get noChatsYet => 'এখনও chats নেই৷';

  @override
  String get noChatsDescription =>
      'যখন আপনি কারো সাথে সংযুক্ত হবেন, আপনার কথোপকথনগুলি এখানে প্রদর্শিত হবে।';

  @override
  String get accept => 'গ্রহণ করুন';

  @override
  String get reject => 'প্রত্যাখ্যান করুন';

  @override
  String get decline => 'প্রত্যাখ্যান করুন';

  @override
  String get connectionRequest => 'সংযোগ অনুরোধ';

  @override
  String get viewProfile => 'দেখুন Profile';

  @override
  String get hired => 'নিয়োগপ্রাপ্ত';

  @override
  String get confirmHiring => 'নিয়োগ নিশ্চিত করুন';

  @override
  String get confirmHiringTitle => 'আপনি নিয়োগ করতে যাচ্ছেন';

  @override
  String get addPost => 'পোস্ট যোগ করুন';

  @override
  String get newPost => 'নতুন পোস্ট';

  @override
  String get createGigPost => 'গিগ পোস্ট তৈরি করুন';

  @override
  String get selectMedia => 'মিডিয়া নির্বাচন করুন';

  @override
  String get nextStep => 'পরবর্তী';

  @override
  String get alerts => 'অ্যালার্ট';

  @override
  String get noNotifications => 'এখনো কোনো বিজ্ঞপ্তি নেই';

  @override
  String get noNotificationsDescription =>
      'যখন আপনি বিজ্ঞপ্তি পাবেন, সেগুলি এখানে প্রদর্শিত হবে।';

  @override
  String get ratingsAndReviews => 'রেটিং এবং রিভিউ';

  @override
  String get notificationSettings => 'বিজ্ঞপ্তি সেটিংস';

  @override
  String get notification => 'বিজ্ঞপ্তি';

  @override
  String get privacy => 'গোপনীয়তা';

  @override
  String get language => 'ভাষা';

  @override
  String get locationSettings => 'অবস্থান সেটিংস';

  @override
  String get clearCache => 'ক্যাশ পরিষ্কার করুন';

  @override
  String get cacheCleared => 'ক্যাশ পরিষ্কার করা হয়েছে';

  @override
  String get reportProblem => 'সমস্যা রিপোর্ট করুন';

  @override
  String get account => 'অ্যাকাউন্ট';

  @override
  String get preferences => 'পছন্দসমূহ';

  @override
  String get support => 'সহযোগিতা';

  @override
  String get developerSettingsSectionTitle => 'ডেভেলপার';

  @override
  String get restartOnboardingFlow => 'অনবোর্ডিং ফ্লো আবার শুরু করুন';

  @override
  String get continueToChat => 'চ্যাট এ চালিয়ে যান';

  @override
  String get youAreHired => 'আপনি নিয়োগ পেয়েছেন!';

  @override
  String get hiredExclamation => 'নিয়োগপ্রাপ্ত!';

  @override
  String youHaveBeenHiredBy(String name) {
    return 'আপনি $name দ্বারা নিয়োগ পেয়েছেন!\nকাজ শুরু করার সময়।';
  }

  @override
  String hiringOfConfirmed(String name) {
    return '$name-এর নিয়োগ নিশ্চিত করা হয়েছে!\nসাহায্য আসছে।';
  }

  @override
  String get yesHire => 'হ্যাঁ, নিয়োগ করুন';

  @override
  String get confirmHiringQuestion => 'নিয়োগ নিশ্চিত করবেন?';

  @override
  String areYouSureWantToHire(String name) {
    return 'আপনি কি নিশ্চিত যে আপনি\n$name-কে নিয়োগ করতে চান?';
  }

  @override
  String get notificationsDisabled => 'বিজ্ঞপ্তি নিষ্ক্রিয়';

  @override
  String get notificationsDisabledMessage =>
      'বিজ্ঞপ্তি অক্ষম করা হয়. সেটিংস খুলুন, ViHi এর জন্য বিজ্ঞপ্তিগুলিকে অনুমতি দিন, তারপরে আপডেটগুলি পেতে এখানে ফিরে আসুন৷';

  @override
  String get notificationsDisabledInlineMessage =>
      'Turn them on for messages, কোট, and activity updates.';

  @override
  String get locationDisabled => 'অবস্থান নিষ্ক্রিয়';

  @override
  String get locationDisabledMessage =>
      'অবস্থান অ্যাক্সেস নিষ্ক্রিয় করা হয়েছে. সেটিংস খুলুন, ViHi এর জন্য অবস্থানের অনুমতি দিন, তারপর এই বৈশিষ্ট্যটি ব্যবহার করতে এখানে ফিরে আসুন।';

  @override
  String get reportUser => 'ব্যবহারকারী রিপোর্ট করুন';

  @override
  String get reportUserMessage =>
      'দয়া করে এই ব্যবহারকারীকে রিপোর্ট করার কারণ নির্বাচন করুন।';

  @override
  String get report => 'রিপোর্ট';

  @override
  String get reportWhyTitle => 'আপনি এই অ্যাকাউন্টটি কেন রিপোর্ট করছেন?';

  @override
  String get reportWhySubtitle =>
      'আপনার প্রতিবেদন বেনামী এবং ViHi কে নিরাপদ রাখতে সাহায্য করে৷';

  @override
  String get reportWhyPostTitle => 'কেন আপনি এই পোস্ট রিপোর্ট করছেন?';

  @override
  String get reportWhyPostSubtitle =>
      'আপনার প্রতিবেদন বেনামী এবং ViHi কে নিরাপদ রাখতে সাহায্য করে৷';

  @override
  String get reportReasonFake => 'জাল বা কাউকে অনুকরণ করা';

  @override
  String get reportReasonScam => 'কেলেঙ্কারি বা প্রতারণামূলক কার্যকলাপ';

  @override
  String get reportReasonMisleading => 'ভ্রান্তিকর সেবা প্রদানকারীর তথ্য';

  @override
  String get reportReasonHarassment => 'হয়রানি বা অপব্যবহারমূলক আচরণ';

  @override
  String get reportReasonSpam => 'স্প্যাম অ্যাকাউন্ট';

  @override
  String get reportReasonIllegal => 'অবৈধ বা অনিরাপদ সেবা প্রদান';

  @override
  String get reportReasonSuspicious => 'সন্দেহজনক কার্যকলাপ';

  @override
  String get reportReasonOther => 'অন্যান্য';

  @override
  String get reportOtherPlaceholder => 'এখানে আপনার রিপোর্টের কারণ লিখুন।';

  @override
  String get reportThanksTitle => 'আপনার মতামতের জন্য ধন্যবাদ';

  @override
  String get reportThanksMessage =>
      'আমাদের জানানোর জন্য ধন্যবাদ. আমাদের দল শীঘ্রই রিভিউ করবে। আপনার রিপোর্ট গোপনীয়.';

  @override
  String get reportThanksButton => 'হোম';

  @override
  String get reportAndBlock => 'রিপোর্ট ও ব্লক করুন';

  @override
  String blockUsername(String username) {
    return 'ব্লক করুন $username';
  }

  @override
  String get blockUser => 'ব্যবহারকারী ব্লক করুন';

  @override
  String get blockUserMessage =>
      'আপনি কি এই ব্যবহারকারীকে ব্লক করার বিষয়ে নিশ্চিত? আপনি তাদের থেকে আর messages পাবেন না।';

  @override
  String get chatSafetyActionError => 'এই কাজটি এখনই সম্পন্ন করা যাচ্ছে না।';

  @override
  String get chatSafetyStatusError =>
      'এই কথোপকথনের ব্লক স্ট্যাটাস যাচাই করা যায়নি।';

  @override
  String get chatDeleteChat => 'মুছুন চ্যাট';

  @override
  String get chatDeleteChatTitle => 'এই চ্যাট মুছবেন?';

  @override
  String get chatDeleteChatMessage =>
      'এই কথোপকথনটি আপনার ইনবক্স থেকে সরিয়ে দেওয়া হবে।';

  @override
  String get chatDeleteChatSuccess => 'চ্যাট মোছা হয়েছে৷';

  @override
  String chatUnblockTitle(String username) {
    return '$username-কে আনব্লক করবেন?';
  }

  @override
  String get chatUnblockMessage => 'তারা আপনাকে message again করতে সক্ষম হবে।';

  @override
  String get chatBlockedByPeerTitle =>
      'আপনি এই অ্যাকাউন্টটি message করতে পারবেন না';

  @override
  String get chatBlockedByPeerMessage =>
      'এই অ্যাকাউন্টটি এই কথোপকথন সীমাবদ্ধ করেছে।';

  @override
  String get chatBlockedByYouMessage =>
      'আপনি এই অ্যাকাউন্ট ব্লক. messages again পাঠাতে তাদের অবরোধ মুক্ত করুন৷';

  @override
  String get chatBlockedSendMessageError =>
      'আপনি এই কথোপকথনে আর messages পাঠাতে পারবেন না৷';

  @override
  String chatBlockSuccess(String username) {
    return '$username ব্লক করা হয়েছে';
  }

  @override
  String chatUnblockSuccess(String username) {
    return '$username আনব্লক করা হয়েছে';
  }

  @override
  String get block => 'ব্লক';

  @override
  String get shareProfile => 'শেয়ার করুন profile';

  @override
  String get profileTabVideos => 'ভিডিও';

  @override
  String get profileTabGigsPosted => 'গিগ Posted';

  @override
  String get profileTabGigsDone => 'গিগ সম্পন্ন';

  @override
  String get profileTabSaved => 'সংরক্ষিত';

  @override
  String get genderMale => 'পুরুষ';

  @override
  String get genderFemale => 'মহিলা';

  @override
  String get genderOther => 'অন্যান্য';

  @override
  String get genderPreferNotToSay => 'বলতে অনিচ্ছুক';

  @override
  String get dateOfBirth => 'জন্ম তারিখ';

  @override
  String get country => 'দেশ';

  @override
  String get change => 'পরিবর্তন করুন';

  @override
  String nextUsernameChange(String date) {
    return 'পরবর্তী পরিবর্তন: $date';
  }

  @override
  String get tapAgainToExit => 'প্রস্থান করতে again এ আলতো চাপুন';

  @override
  String get stopExportTitle => 'রপ্তানি বন্ধ করবেন?';

  @override
  String get backToEditorExportMessage =>
      'আপনি যদি সম্পাদকে ফিরে যান, তাহলে বর্তমান রপ্তানি বন্ধ হয়ে যাবে এবং আপনাকে again রপ্তানি করতে হবে৷ ফিরে যাবেন?';

  @override
  String get backExportGoBackMessage =>
      'আপনি যদি ফিরে যান, রপ্তানি বন্ধ হয়ে যাবে এবং আপনাকে again রপ্তানি করতে হবে৷ চালিয়ে যান?';

  @override
  String get goBack => 'ফিরে যান';

  @override
  String get stay => 'থাক';

  @override
  String get select => 'নির্বাচন করুন';

  @override
  String get mediaPickerRecents => 'সাম্প্রতিক';

  @override
  String get mediaPickerPhotos => 'ফটো';

  @override
  String get mediaPickerVideos => 'ভিডিও';

  @override
  String get mediaPickerAllAlbums => 'সব অ্যালবাম';

  @override
  String get mediaPickerSelectAlbum => 'অ্যালবাম নির্বাচন করুন';

  @override
  String get updateReadyTitle => 'আপডেট প্রস্তুত';

  @override
  String get updateReadyMessage =>
      'সর্বশেষ পরিবর্তন প্রয়োগ করতে এখনই পুনরায় চালু করুন।';

  @override
  String get restartNow => 'এখনই পুনরায় চালু করুন';

  @override
  String get remindMeIn5Min => '৫ মিনিট পরে মনে করিয়ে দিন';

  @override
  String get updateAvailableTitle => 'available আপডেট করুন';

  @override
  String get updateAvailableMessage =>
      'একটি নতুন সংস্করণ available Play Store এ। সাম্প্রতিক বৈশিষ্ট্যগুলি পেতে এখনই আপডেট করুন৷';

  @override
  String get update => 'আপডেট করুন';

  @override
  String get appUpdate => 'অ্যাপ আপডেট';

  @override
  String get appStore => 'App Store';

  @override
  String get playStore => 'Play Store';

  @override
  String get shorebird => 'শোরবার্ড';

  @override
  String get appUpdateInstalledVersion => 'বর্তমান সংস্করণ';

  @override
  String get appUpdateCheckAgain => 'again চেক করুন';

  @override
  String appUpdateCheckAgainCountdown(int seconds) {
    return '$seconds সেকেন্ডে again চেক করুন';
  }

  @override
  String get appUpdateStatusNotChecked => 'এখনও পরীক্ষা করা হয়নি';

  @override
  String get appUpdateStatusUnsupported => 'Unavailable';

  @override
  String get appUpdateStatusChecking => 'আপডেটের জন্য পরীক্ষা করা হচ্ছে...';

  @override
  String get appUpdateStatusUpToDate => 'সর্বশেষ সংস্করণে আছে';

  @override
  String get appUpdateStatusAvailable => 'available আপডেট করুন';

  @override
  String get appUpdateStatusInProgress => 'আপডেট চলছে';

  @override
  String get appUpdateStatusDownloaded => 'শেষ করার জন্য প্রস্তুত';

  @override
  String get appUpdateStatusOpenStore => 'Play Store এ খুলুন';

  @override
  String get appUpdateStatusError => 'এখনই পরীক্ষা করা গেল না';

  @override
  String get appUpdateDownloadUpdate => 'এখনই আপডেট করুন';

  @override
  String get appUpdateRestartToInstall => 'শেষ করতে পুনরায় চালু করুন';

  @override
  String get appUpdateOpenPlayStore => 'Play Store খুলুন';

  @override
  String get appUpdateDownloadPatch => 'এখনই আপডেট করুন';

  @override
  String get appUpdateInstallNow => 'এখনই ইনস্টল করুন';

  @override
  String get appUpdateRequiredFromPlayStore => 'Play Store থেকে প্রয়োজনীয়';

  @override
  String get appUpdatePatchForCurrentVersion => 'বর্তমান সংস্করণের জন্য প্যাচ';

  @override
  String get appUpdateShorebirdOutdated => 'প্যাচ available';

  @override
  String get appUpdateShorebirdRestartRequired => 'পুনরায় চালু করা প্রয়োজন';

  @override
  String get appUpdateShorebirdUnavailable => 'এই বিল্ডে Unavailable';

  @override
  String get appUpdateShorebirdBlockedByPlayStore =>
      'Play Store আপডেট অগ্রাধিকার নেয়';

  @override
  String get appUpdateIosTitle => 'আপডেটগুলি App Store এর মাধ্যমে আসে';

  @override
  String get appUpdateIosPlaceholder =>
      'iPhone এ App Store থেকে নতুন সংস্করণ ইনস্টল করুন। যদি ইতিমধ্যেই ডাউনলোড করা আপডেটটি পুনরায় চালু করার প্রয়োজন হয়, আপনি এটি এখানে শেষ করতে পারেন।';

  @override
  String get appUpdateCheckingMessage =>
      'আপনার অ্যাপের জন্য একটি নতুন সংস্করণ available কিনা আমরা পরীক্ষা করছি।';

  @override
  String get appUpdateUpToDateMessage =>
      'আপনার কাছে ইতিমধ্যেই অ্যাপটির সর্বশেষতম available সংস্করণ রয়েছে৷';

  @override
  String get appUpdateAvailableMessageSimple =>
      'অ্যাপের একটি নতুন সংস্করণ প্রস্তুত। সবকিছু আপডেট রাখতে এখনই আপডেট করুন।';

  @override
  String get appUpdateStoreRequiredCardMessage =>
      'একটি নতুন প্রয়োজনীয় সংস্করণ হল available Play Store এ। এটি এখনই ইনস্টল করুন যাতে স্টোর রিলিজগুলি সর্বদা প্যাচের চেয়ে এগিয়ে থাকে।';

  @override
  String get appUpdateStoreInProgressCardMessage =>
      'প্রয়োজনীয় Play Store আপডেট ইতিমধ্যেই চলছে৷ অ্যাপটি শেষ না হওয়া পর্যন্ত খোলা রাখুন।';

  @override
  String get appUpdateStoreInstallReadyCardMessage =>
      'প্রয়োজনীয় Play Store আপডেটটি ইনস্টল করা শেষ করার জন্য প্রস্তুত৷';

  @override
  String get appUpdateInProgressMessage =>
      'আপডেট প্রস্তুত করা হচ্ছে। শেষ না হওয়া পর্যন্ত অ্যাপটি খোলা রাখুন।';

  @override
  String get appUpdateReadyMessage =>
      'আপডেট ডাউনলোড হয়েছে। ইনস্টলেশন শেষ করতে অ্যাপটি পুনরায় চালু করুন।';

  @override
  String get appUpdatePatchAvailableMessage =>
      'এই ডিভাইসে ইতিমধ্যে ইনস্টল করা সংস্করণের জন্য একটি প্যাচ available৷';

  @override
  String get appUpdatePatchReadyAutoRestartMessage =>
      'প্যাচ প্রস্তুত। এখন রিস্টার্ট করলে অ্যাপ স্বয়ংক্রিয়ভাবে আবার চালু হবে।';

  @override
  String get appUpdateCloseAppToApply => 'প্রয়োগ করতে অ্যাপ বন্ধ করুন';

  @override
  String get appUpdateReopenManuallyMessage =>
      'আপডেট ডাউনলোড হয়েছে। এটি প্রয়োগ করতে অ্যাপ বন্ধ করে আবার খুলুন।';

  @override
  String get appUpdateOpenStoreMessage =>
      'Play Store থেকে সর্বশেষ সংস্করণ পান।';

  @override
  String get appUpdateStoreRequiredTitle => 'Play Store থেকে প্রয়োজনীয়';

  @override
  String get appUpdateStoreRequiredMessage =>
      'সঠিক আপডেট পেতে চালিয়ে যাওয়ার আগে একটি নতুন স্টোর সংস্করণ প্রয়োজন। চালিয়ে যেতে Google Play থেকে আপডেট করুন।';

  @override
  String get appUpdateStoreInstallRequiredTitle =>
      'প্রয়োজনীয় Play Store আপডেট শেষ করুন';

  @override
  String get appUpdateStoreInstallRequiredMessage =>
      'প্রয়োজনীয় Play Store আপডেট ইনস্টল করার জন্য প্রস্তুত। এটি এখনই ইনস্টল করা শেষ করুন যাতে এই ডিভাইসটি সর্বশেষ সমর্থিত সংস্করণে থাকে৷';

  @override
  String get appUpdateUnsupportedBuildTitle =>
      'এই বিল্ডে আপডেটগুলি available নয়';

  @override
  String get appUpdateUnsupportedBuildMessage =>
      'এখানে আপডেট পেতে এই ডিভাইসে অ্যাপটির Play Store সংস্করণ ইনস্টল করুন।';

  @override
  String get appUpdateErrorMessage =>
      'আমরা এখনই আপডেট চেক সম্পূর্ণ করতে পারিনি। অনুগ্রহ করে এক মুহূর্তের মধ্যে again চেষ্টা করুন৷';

  @override
  String appUpdateCurrentPatch(int number) {
    return 'বর্তমান প্যাচ: $number';
  }

  @override
  String appUpdateNextPatch(int number) {
    return 'ডাউনলোড করা প্যাচ: $number';
  }

  @override
  String appUpdateAvailableVersionCode(int code) {
    return 'Avaiযোগ্য সংস্করণ code: $code';
  }

  @override
  String appUpdateStalenessDays(int days) {
    return 'AvaiLable $days দিনের জন্য';
  }

  @override
  String get shareWith => 'সাথে শেয়ার করুন';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get whatsappStatus => 'WhatsApp স্ট্যাটাস';

  @override
  String get snapchat => 'স্ন্যাপchat';

  @override
  String get copyLink => 'লিংক কপি করুন';

  @override
  String get share => 'শেয়ার';

  @override
  String get send => 'পাঠান';

  @override
  String get writeAMessageHint => 'একটি message লিখুন…';

  @override
  String get linkCopied => 'লিংক ক্লিপবোর্ডে কপি হয়েছে';

  @override
  String get gigRibbonView => 'দেখুন';

  @override
  String get gigDetailsUrgent => 'জরুরি';

  @override
  String get gigDetailsGigCompleted => 'গিগ সম্পূর্ণ হয়েছে';

  @override
  String get gigDetailsCancelGig => 'বাতিল করুন গিগ';

  @override
  String get gigDetailsReject => 'প্রত্যাখ্যান';

  @override
  String get gigDetailsHire => 'নিয়োগ দিন';

  @override
  String get gigHistoryAll => 'সব';

  @override
  String get gigHistoryThisMonth => 'এই মাস';

  @override
  String get gigHistoryCompleted => 'সম্পন্ন';

  @override
  String get gigHistoryEmpty => 'এখনো নেই গিগ';

  @override
  String get quoteHistoryAll => 'সব';

  @override
  String get quoteHistoryHired => 'নিয়োগপ্রাপ্ত';

  @override
  String get quoteHistoryPending => 'অপেক্ষমাণ';

  @override
  String get quoteHistoryRejected => 'প্রত্যাখ্যাত';

  @override
  String get notificationsTitle => 'বিজ্ঞপ্তি';

  @override
  String get notificationsPauseAllTitle => 'সব বিরতি';

  @override
  String get notificationsPauseAllSubtitle => 'সমস্ত বিজ্ঞপ্তি সাময়িক বিরতি';

  @override
  String get notificationsPushOnlyInfo =>
      'এই সেটিংস শুধুমাত্র পুশ বিজ্ঞপ্তি প্রভাবিত. ইন-অ্যাপ সতর্কতা এবং চ্যাট ব্যানার এখনও প্রদর্শিত হবে৷';

  @override
  String get notificationsSystemAlerts => 'সিস্টেম সতর্কতা';

  @override
  String get notificationsSocialSection => 'সামাজিক';

  @override
  String get notificationsNewGigPostings => 'নতুন গিগ';

  @override
  String get notificationsQuoteStatusUpdates => 'কোট স্থিতি আপডেট';

  @override
  String get notificationsLikes => 'পছন্দ';

  @override
  String get notificationsFollows => 'অনুসরণ';

  @override
  String get notificationsMessagesSection => 'Messages';

  @override
  String get notificationsDirectMessages => 'সরাসরি Messages';

  @override
  String get notificationsComments => 'মন্তব্য';

  @override
  String get notificationsMentions => 'উল্লেখ';

  @override
  String get notificationsReplies => 'জবাব';

  @override
  String get notificationsVideoSection => 'ভিডিও';

  @override
  String get notificationsVideoUpdates => 'ভিডিও আপডেট';

  @override
  String get notificationsPromotionSection => 'প্রচার';

  @override
  String get notificationsPersonalizedOffers => 'ব্যক্তিগত অফার';

  @override
  String get notificationsNewsletter => 'নিউজলেটার';

  @override
  String get contactSupportIntro =>
      'নীচে আমাদের সাথে যোগাযোগ করুন বা সমস্যা জানান। সম্ভব হলে আমাদের দল শীঘ্রই আপনার সাথে যোগাযোগ করবে।';

  @override
  String get contactSupportSectionCustomerSupport => 'কাস্টমার সাপোর্ট';

  @override
  String get contactSupportEmailLabel => 'Email ঠিকানা';

  @override
  String get contactSupportEmailValue => 'hello@neosenth.com';

  @override
  String get contactSupportReportProblemSubtitle =>
      'এখানে একটি সমস্যা বা একটি প্রযুক্তিগত সম্মতি জমা দিনaint';

  @override
  String get helpSupportSectionContactUs => 'যোগাযোগ';

  @override
  String get helpSupportSectionFaq => 'সচরাচর জিজ্ঞাসা';

  @override
  String get helpSupportContactSupportButton => 'সাপোর্টে যোগাযোগ';

  @override
  String get helpSupportFaqQ1 => 'কিভাবে পোস্ট a গিগ?';

  @override
  String get helpSupportFaqA1 =>
      'Feed ট্যাবে যান এবং + বোতামে আলতো চাপুন, অথবা গিগ বিভাগটি খুলুন এবং \"পোস্ট a গিগ\" এ আলতো চাপুন। details পূরণ করুন এবং প্রকাশ করুন।';

  @override
  String get helpSupportFaqQ2 => 'কোন পেমেন্ট পদ্ধতি ব্যবহার করা যায়?';

  @override
  String get helpSupportFaqA2 =>
      'আমরা কার্ড পেমেন্ট, UPI ও ডিজিটাল ওয়ালেট গ্রহণ করি। সেটিংস থেকে পেমেন্ট পদ্ধতি যোগ বা পরিবর্তন করতে পারবেন।';

  @override
  String get helpSupportFaqQ3 => 'আমার অ্যাকাউন্ট কীভাবে যাচাই করব?';

  @override
  String get helpSupportFaqA3 =>
      'আপনার profile সম্পূর্ণ করুন এবং একটি ফোন নম্বর যোগ করুন। আমরা আপনার পরিচয় যাচাই করার জন্য একটি যাচাইকরণ code বা লিঙ্ক পাঠাতে পারি।';

  @override
  String get helpSupportFaqQ4 => 'নিয়োগকৃত সেবা কি বাতিল করা যায়?';

  @override
  String get helpSupportFaqA4 =>
      'হ্যাঁ। গিগ বা কোট details খুলুন এবং কাজ শুরু করার আগে \"বাতিল\" ব্যবহার করুন। রিফান্ড আমাদের বাতিলকরণ নীতি অনুসরণ করে।';

  @override
  String get reportProblemIssueTitleLabel => 'সমস্যার শিরোনাম';

  @override
  String get reportProblemIssueTitleHint => 'যেমন গিগ ভিডিও আপলোড করতে অক্ষম৷';

  @override
  String get reportProblemDescriptionLabel => 'বিবরণ';

  @override
  String get reportProblemDescriptionHint => 'আপনার সমস্যা এখানে লিখুন';

  @override
  String get reportProblemSupportingText => 'সহায়ক লেখা';

  @override
  String get reportProblemUploadProofLabel => 'প্রমাণ আপলোড';

  @override
  String get reportProblemUploadButtonTitle => 'ছবি বা ভিডিও যোগ করুন';

  @override
  String get reportProblemUploadMoreButtonTitle => 'আরও ছবি বা ভিডিও যোগ করুন';

  @override
  String reportProblemAttachmentsSelected(int current, int max) {
    return '$current/$max নির্বাচিত';
  }

  @override
  String get reportProblemVideoAttachment => 'ভিডিও সংযুক্তি';

  @override
  String get reportProblemImageAttachment => 'ছবি সংযুক্তি';

  @override
  String get reportProblemUploadButtonSubtitle =>
      'সর্বোচ্চ ৩টি ফাইল (প্রতিটি ১০০MB পর্যন্ত)';

  @override
  String get reportProblemSubmitButton => 'জমা দিন';

  @override
  String get customerReviews => 'গ্রাহক রিভিউ';

  @override
  String get gigDetailsAccept => 'গ্রহণ করুন';

  @override
  String get gigQuoteUnavailable => 'কোট (Unavailable)';

  @override
  String get gigViewQuote => 'VIEW কোট';

  @override
  String get gigQuoteAction => 'কোট';

  @override
  String get selectedDate => 'নির্বাচিত তারিখ';

  @override
  String get myQuotesTitle => 'আমার কোট';

  @override
  String get quotesFilterAll => 'সব';

  @override
  String get quotesFilterHired => 'নিয়োগপ্রাপ্ত';

  @override
  String get quotesFilterPending => 'অপেক্ষমাণ';

  @override
  String get quotesFilterRejected => 'প্রত্যাখ্যাত';

  @override
  String get quotesNoQuotes => 'এখনো নেই কোট';

  @override
  String get quotesCancelConfirmTitle => 'এই কোট বাতিল করবেন?';

  @override
  String get quotesCancelConfirmMessage =>
      'আপনি কি এই কোট বাতিল করার বিষয়ে নিশ্চিত? এই ক্রিয়াটি পূর্বাবস্থায় ফেরানো যাবে না৷';

  @override
  String get quotesKeepQuote => 'কোট রাখুন';

  @override
  String get quotesConfirmCancel => 'বাতিল নিশ্চিত করুন';

  @override
  String get quotesCancelSuccess => 'কোট সফলভাবে বাতিল হয়েছে৷';

  @override
  String get quotesCancelError => 'Fai কে বাতিল করতে পরিচালিত কোট';

  @override
  String get quotesViewDetails => 'Details দেখুন';

  @override
  String get quotesCancelling => 'বাতিল করা হচ্ছে...';

  @override
  String get quotesCancelQuote => 'বাতিল করুন কোট';

  @override
  String get quotesStatusPending => 'অপেক্ষমাণ';

  @override
  String get quotesStatusAccepted => 'গৃহীত';

  @override
  String get quotesStatusRejected => 'প্রত্যাখ্যাত';

  @override
  String get quotesStatusWithdrawn => 'প্রত্যাহৃত';

  @override
  String get quotesStatusHired => 'নিয়োগপ্রাপ্ত';

  @override
  String get quotesStatusUnknown => 'অজানা';

  @override
  String get quoteDetailsYourAmount => 'আপনার কোটের পরিমাণ';

  @override
  String get quoteDetailsGigDescription => 'গিগের বিবরণ';

  @override
  String quoteDetailsSubmittedAt(String time) {
    return 'জমা: $time';
  }

  @override
  String get quoteDetailsRejectedMessage =>
      'এই কোট প্রত্যাখ্যান করা হয়েছে। অন্যান্য গিগ অন্বেষণ করুন এবং আবেদন করতে থাকুন।';

  @override
  String get quoteDetailsChatWithClient => 'ক্লায়েন্টের সাথে চ্যাট';

  @override
  String get gigDetailTitle => 'গিগ';

  @override
  String get quotesSectionTitle => 'কোট';

  @override
  String get couldNotLoadQuotes => 'কোট লোড করা যায়নি';

  @override
  String get quoteAcceptedMessage =>
      'কোট শর্টলিস্ট হয়েছে। চ্যাটে বিবরণ নিশ্চিত করুন।';

  @override
  String get quoteRejectedMessage => 'কোট প্রত্যাখ্যান করা হয়েছে';

  @override
  String get failedToAcceptQuote => 'Faiকে কোট গ্রহণ করতে পরিচালিত';

  @override
  String get failedToRejectQuote => 'কোট আপডেট করা যায়নি';

  @override
  String get hiredSuccessMessage =>
      'ভাড়া করা! আপনি কথোপকথনে চ্যাট করতে পারেন৷';

  @override
  String get failedToHire => 'Fai ভাড়া করতে নেতৃত্বে';

  @override
  String get quoterLabel => 'প্রো';

  @override
  String get chatAction => 'চ্যাট';

  @override
  String get gigNotFound => 'গিগ পাওয়া যায়নি';

  @override
  String gigQuoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count কোট',
      one: '1 কোট',
    );
    return '$_temp0';
  }

  @override
  String get gigPostedByYou =>
      'আপনি postএটি গিগ এড করেছেন। গিগ detail থেকে কোট দেখুন।';

  @override
  String get gigQuotedingClosed => 'এই গিগ এর জন্য কোটিং বন্ধ আছে।';

  @override
  String get quoteAlreadyPlacedNotice =>
      'আপনি ইতিমধ্যে এই গিগে একটি কোট দিয়েছেন।';

  @override
  String quotesLeftToday(int count) {
    return 'কোট আজ বাকি আছে: $count';
  }

  @override
  String get noQuotesLeftToday =>
      'আজ আপনার কাছে কোনো কোট অবশিষ্ট নেই। আগামীকাল again চেষ্টা করুন৷';

  @override
  String get quoteAmountLabel => 'পরিমাণ (INR)';

  @override
  String get quotePitchLabel => 'পিচ (ঐচ্ছিক)';

  @override
  String get submitQuoteAction => 'জমা দিন কোট';

  @override
  String get enterValidAmount => 'সঠিক পরিমাণ লিখুন';

  @override
  String get pitchTooLong => 'পিচ অনেক দীর্ঘ';

  @override
  String get quoteQueuedOffline => 'অনলাইন হলে কোট স্থাপন করা হবে';

  @override
  String get quotePlacedSuccess => 'কোট সফলভাবে স্থাপন করা হয়েছে৷';

  @override
  String get quoteSourceUnavailable =>
      'উৎস ভিডিও unavailable. এই গিগ আর কোট গ্রহণ করতে পারবে না।';

  @override
  String get quotePlaceError => 'Faiকে কোট স্থান দেওয়া হয়েছে';

  @override
  String get quotesQuotaUnavailable => 'কোটা unavailable';

  @override
  String get quotesTimeJustNow => 'এখনই';

  @override
  String quotesTimeMinsAgo(int minutes) {
    return '$minutes মিনিট আগে';
  }

  @override
  String quotesTimeHrsAgo(int hours) {
    return '$hours ঘণ্টা আগে';
  }

  @override
  String quotesTimeDaysAgo(int days) {
    return '$days দিন আগে';
  }

  @override
  String quotesLeft(int left, int total) {
    return '$left/$total বাকি';
  }

  @override
  String get gigLabel => 'গিগ';

  @override
  String quoteCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count কোট',
      one: '1 কোট',
    );
    return '$_temp0';
  }

  @override
  String get remoteLabel => 'রিমোট';

  @override
  String distanceAwayLabel(int km) {
    return '$km কিমি দূরে';
  }

  @override
  String get moreLabel => 'আরও';

  @override
  String get lessLabel => 'কম';

  @override
  String get editPostLabel => 'সম্পাদনা করুন পোস্ট';

  @override
  String get deletePostLabel => 'মুছুন';

  @override
  String get deleteVideoTitle => 'ভিডিও মুছুন';

  @override
  String get deleteVideoConfirmation =>
      'আপনি কি নিশ্চিত যে এই ভিডিওটি মুছতে চান? পূর্বাবস্থায় ফেরানো যাবে না।';

  @override
  String get notInterestedInPost => 'এই পোস্ট এ আগ্রহী নন';

  @override
  String get reportLabel => 'রিপোর্ট';

  @override
  String get interestedInPost => 'এতে আগ্রহী পোস্ট';

  @override
  String get notInterestedInVideo => 'এই ভিডিওতে আগ্রহী নই';

  @override
  String notInterestedInCreator(String username) {
    return '@$username এ আগ্রহী নই';
  }

  @override
  String get alreadySeenVideo => 'আমি ইতিমধ্যে এই ভিডিওটি দেখেছি';

  @override
  String get otherLabel => 'অন্যান্য';

  @override
  String get notInterestedTitle => 'আগ্রহী নই';

  @override
  String get reportReasonHateSpeech => 'ঘৃণামূলক বক্তব্য';

  @override
  String get reportReasonViolence => 'সহিংসতা';

  @override
  String get reportReasonNudity => 'নগ্নতা';

  @override
  String get reportReasonMisinformation => 'ভুল তথ্য';

  @override
  String get reportReasonCopyright => 'কপিরাইট';

  @override
  String get reportReasonSelfHarm => 'আত্মহানি';

  @override
  String get reportVideoReasonFake => 'ভুল বা বিভ্রান্তিকর';

  @override
  String get reportVideoReasonScam => 'প্রতারণা বা স্ক্যাম';

  @override
  String get reportVideoReasonInappropriate => 'অনুপযুক্ত বা আপত্তিকর কন্টেন্ট';

  @override
  String get reportVideoReasonDangerous => 'বিপজ্জনক বা বেআইনি কার্যকলাপ';

  @override
  String get reportVideoReasonHarassment => 'হয়রানি বা গালিগালাজ';

  @override
  String get reportVideoReasonNudity => 'নগ্নতা বা যৌন কার্যকলাপ';

  @override
  String get reportVideoReasonPrivacy => 'গোপনীয়তার লঙ্ঘন';

  @override
  String get originalSoundLabel => 'অরিজিনাল সাউন্ড';

  @override
  String get creatorLabel => 'নির্মাতা';

  @override
  String get userLabel => 'ব্যবহারকারী';

  @override
  String get searchHint => 'অনুসন্ধান করুন';

  @override
  String get copyLinkLabel => 'লিংক কপি করুন';

  @override
  String get whatsappLabel => 'হোয়াটসঅ্যাপ';

  @override
  String get smsLabel => 'SMS';

  @override
  String get facebookLabel => 'ফেসবুক';

  @override
  String get threadsLabel => 'থ্রেড';

  @override
  String get moreShareLabel => 'আরও';

  @override
  String get linkCopiedMessage => 'লিংক ক্লিপবোর্ডে কপি হয়েছে';

  @override
  String get commentsTitle => 'মন্তব্য';

  @override
  String get noCommentsMessage => 'এখনও কোনো মন্তব্য নেই।';

  @override
  String get writeCommentHint => 'আপনার মতামত?';

  @override
  String get replyAction => 'উত্তর';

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
  String get hideReplies => 'উত্তর লুকান';

  @override
  String get editCommentAction => 'মন্তব্য সম্পাদনা';

  @override
  String get deleteCommentAction => 'মন্তব্য মুছুন';

  @override
  String get deleteCommentTitle => 'মন্তব্য মুছবেন?';

  @override
  String get deleteCommentConfirmation => 'এই মন্তব্যটি সরানো হবে।';

  @override
  String get reportCommentTitle => 'মন্তব্য রিপোর্ট';

  @override
  String get commentReportedMessage =>
      'মন্তব্য রিপোর্ট করা হয়েছে। সম্প্রদায় নিরাপদ রাখার জন্য ধন্যবাদ।';

  @override
  String get alreadyReportedComment =>
      'আপনি ইতিমধ্যে এই মন্তব্যটি রিপোর্ট করেছেন।';

  @override
  String commentTooLongError(int max) {
    return 'মন্তব্য সর্বোচ্চ $max অক্ষরের মধ্যে হতে হবে';
  }

  @override
  String replyingToLabel(String username) {
    return '@$username কে উত্তর দিচ্ছেন';
  }

  @override
  String get editingCommentLabel => 'মন্তব্য সম্পাদনা করছেন';

  @override
  String get alertsFilterAll => 'সব';

  @override
  String get alertsFilterQuotes => 'কোট';

  @override
  String get alertsFilterLikes => 'পছন্দ';

  @override
  String get alertsFilterComments => 'মন্তব্য';

  @override
  String get alertsFilterFollowers => 'অনুসারী';

  @override
  String get alertTitleNewLike => 'নতুন পছন্দ';

  @override
  String get alertTitleNewComment => 'নতুন মন্তব্য';

  @override
  String get alertTitleMention => 'উল্লেখ';

  @override
  String get alertTitleReply => 'উত্তর';

  @override
  String get alertTitleNewFollower => 'নতুন অনুসারী';

  @override
  String get alertTitleNewMessage => 'নতুন Message';

  @override
  String get alertTitleVideoReady => 'ভিডিও প্রস্তুত';

  @override
  String get alertTitleMilestone => 'মাইলফলক';

  @override
  String get alertTitleAlert => 'সতর্কতা';

  @override
  String get alertTitleQuoteAlert => 'কোট সতর্কতা';

  @override
  String get alertSubtitleNewFollowerNoActor => 'আপনার নতুন অনুসারী আছে।';

  @override
  String alertSubtitleNewFollowerActor(String actor) {
    return '$actor আপনাকে অনুসরণ করা শুরু করেছে।';
  }

  @override
  String get alertSubtitleDefaultNoActor => 'আপনার নতুন আপডেট আছে।';

  @override
  String alertSubtitleDefaultActor(String actor) {
    return '$actor একটি আপডেট পাঠিয়েছে।';
  }

  @override
  String get alertQuoteBestMatch => 'সেরা মিল';

  @override
  String get alertQuoteHighlyRated => 'উচ্চ রেটেড';

  @override
  String alertQuoteSubtitle(String actor) {
    return '$actor একটি কোট পাঠিয়েছে।';
  }

  @override
  String get alertQuoteSubtitleFallback => 'কেউ একটি কোট পাঠিয়েছে৷';

  @override
  String get alertQuoteOutcomeAccepted => 'আপনার কোট গৃহীত হয়েছে।';

  @override
  String get alertQuoteOutcomeRejected => 'আপনার কোট প্রত্যাখ্যান করা হয়েছে।';

  @override
  String get alertQuoteQuotaRefunded => 'আপনার কোট কোটা ফেরত দেওয়া হয়েছে।';

  @override
  String get alertSectionToday => 'আজ';

  @override
  String get alertSectionYesterday => 'গতকাল';

  @override
  String get alertSectionLast7Days => 'গত ৭ দিন';

  @override
  String get alertSectionOlder => 'পুরোনো';

  @override
  String get alertActorAnd => 'এবং';

  @override
  String alertActorOthers(int count) {
    return 'আরও $count জন';
  }

  @override
  String get alertTailLikedYourVideo => 'আপনার ভিডিও পছন্দ করেছেন';

  @override
  String get alertTailStartedFollowingYou => 'আপনাকে অনুসরণ করা শুরু করেছেন';

  @override
  String get alertTailCommented => 'মন্তব্য করেছেন:';

  @override
  String get alertTailCommentedOnYourVideo => 'আপনার ভিডিওতে মন্তব্য করেছেন';

  @override
  String get alertTailMentionedYou => 'আপনাকে উল্লেখ করেছেন:';

  @override
  String get alertTailMentionedYouInComments => 'মন্তব্যে আপনাকে উল্লেখ করেছেন';

  @override
  String get alertTailRepliedToYourComment => 'আপনার মন্তব্যের জবাব দিয়েছেন।';

  @override
  String get alertTailRepliedToYourCommentGrouped =>
      'আপনার মন্তব্যের জবাব দিয়েছেন';

  @override
  String get alertTailSentAQuote => 'একটি কোট পাঠিয়েছে।';

  @override
  String get alertTailSharedYourVideo => 'আপনার ভিডিও শেয়ার করেছেন';

  @override
  String get alertQuoteAccepted => 'গৃহীত';

  @override
  String get alertQuoteCompleted => 'সম্পন্ন';

  @override
  String get alertActionAccept => 'গ্রহণ করুন';

  @override
  String get alertActionDeny => 'প্রত্যাখ্যান করুন';

  @override
  String get alertActionChat => 'চ্যাট';

  @override
  String get alertActionOpen => 'খুলুন';

  @override
  String get alertActionView => 'দেখুন';

  @override
  String get alertActionProfile => 'Profile';

  @override
  String get alertActionDefault => 'অ্যাকশন';

  @override
  String get alertActionMessage => 'Message';

  @override
  String get alertActionFollowBack => 'ফলো ব্যাক';

  @override
  String get viewQuoteTitle => 'দেখুন কোট';

  @override
  String get viewQuoteQuotedPrice => 'কোট করা মূল্য';

  @override
  String get viewQuoteWithdrawn => 'প্রত্যাহৃত';

  @override
  String get chatUnknownUser => 'অজ্ঞাত';

  @override
  String get chatPeerUnknown => 'চ্যাট';

  @override
  String get chatPeerLoadFailed => 'profile লোড করা যায়নি';

  @override
  String get chatPeerOnline => 'অনলাইন';

  @override
  String chatPeerLastSeen(String time) {
    return 'সর্বশেষ দেখা গেছে $time';
  }

  @override
  String get searchGigsPeopleOrServices =>
      'গিগ, মানুষ, বা পরিষেবাগুলি অনুসন্ধান করুন...';

  @override
  String get searchHintShort => 'অনুসন্ধান';

  @override
  String get recentSearchesTitle => 'সাম্প্রতিক';

  @override
  String get suggestionsTitle => 'প্রস্তাবনা';

  @override
  String get continueTypingPrompt => 'প্রস্তাবনা দেখতে টাইপ করতে থাকুন।';

  @override
  String get searchOverlayEmptyMessage => 'কাজ, মানুষ বা বিষয় খুঁজুন।';

  @override
  String get seeAllLabel => 'সব দেখুন';

  @override
  String get searchActionLabel => 'অনুসন্ধান';

  @override
  String get retryLabel => 'পুনরায় চেষ্টা করুন';

  @override
  String get noResultsFoundLabel => 'কোনো ফল পাওয়া যায়নি';

  @override
  String get videosTabLabel => 'ভিডিও';

  @override
  String get peopleTabLabel => 'মানুষ';

  @override
  String get topicsTabLabel => 'বিষয়';

  @override
  String get urgentJobsTitle => 'জরুরি কাজ';

  @override
  String get nearbyJobsTitle => 'কাছাকাছি কাজ';

  @override
  String get remoteHybridJobsTitle => 'রিমোট ও হাইব্রিড';

  @override
  String get discoverEmptyStateMessage =>
      'এখানে দেখানোর মতো কিছু এখনো পাওয়া যায়নি।';

  @override
  String get discoverPeopleEmptyMessage => 'এখনো কোনো লোক-প্রস্তাবনা নেই।';

  @override
  String get discoverTopicsEmptyMessage => 'এখনো কোনো বিষয়-প্রস্তাবনা নেই।';

  @override
  String get locationPermissionNeededTitle =>
      'কাছাকাছি কাজের জন্য লোকেশন চালু করুন';

  @override
  String get locationPermissionNeededMessage =>
      'কাছাকাছি অন-সাইট গিগ এবং আরও ভালো স্থানীয় পরামর্শ আনলক করতে অবস্থান অ্যাক্সেস চালু করুন।';

  @override
  String get locationServiceOffTitle => 'লোকেশন সার্ভিস চালু করুন';

  @override
  String get locationServiceOffMessage =>
      'লোকেশন সার্ভিস এখন বন্ধ আছে, তাই কাছাকাছি কাজের বিভাগগুলো সীমিত হতে পারে।';

  @override
  String kmAwayLabel(int count) {
    return '$count কিমি দূরে';
  }

  @override
  String postsCountLabel(String count) {
    return '$count পোস্ট';
  }

  @override
  String viewsCountLabel(String count) {
    return '$countটি ভিউ';
  }

  @override
  String likesCountLabel(String count) {
    return '$countটি লাইক';
  }

  @override
  String get tryAgain => 'Again চেষ্টা করুন';

  @override
  String get useCamera => 'ক্যামেরা ব্যবহার করুন';

  @override
  String get useGallery => 'গ্যালারি ব্যবহার করুন';

  @override
  String get photosTab => 'ফটো';

  @override
  String get albumsTab => 'অ্যালবাম';

  @override
  String get permissionNotificationPrimerMessage =>
      'ViHi আপনাকে messages, কোট, এবং আপনার কাছে গুরুত্বপূর্ণ কার্যকলাপ সম্পর্কে আপডেট রাখতে বিজ্ঞপ্তি ব্যবহার করে।';

  @override
  String get permissionNotificationPrimerFooter =>
      'গোপনীয়তা আগে: সেটিংস থেকে যেকোনো সময় এটি পরিবর্তন করতে পারবেন।';

  @override
  String get permissionMicrophonePrimerMessage =>
      'ViHi আপনার মাইক্রোফোন ব্যবহার করে যখন আপনি শব্দ সহ ভয়েসওভার বা ভিডিও রেকর্ড করেন।';

  @override
  String get permissionMicrophonePrimerFooter =>
      'গোপনীয়তা আগে: আপনি রেকর্ড করতে বেছে নিলে তবেই অডিও ধারণ করা হয়।';

  @override
  String get permissionPhotosPrimerMessage =>
      'ViHi আপনার ফটো লাইব্রেরি ব্যবহার করে যাতে আপনি যখন সামগ্রী ভাগ বা আপডেট করতে চান তখন আপনি ফটো এবং ভিডিও ব্রাউজ করতে পারেন৷';

  @override
  String get permissionCameraPrimerMessage =>
      'ViHi আপনার ক্যামেরা ব্যবহার করে যাতে আপনি যখন সামগ্রী তৈরি করতে চান তখন আপনি ফটো এবং ভিডিও ক্যাপচার করতে পারেন৷';

  @override
  String get permissionLocationTitle => 'লোকেশন অ্যাক্সেস';

  @override
  String get permissionLocationPrimerMessage =>
      'ViHi আপনার অবস্থান ব্যবহার করে পোস্ট ট্যাগ করতে, কাছাকাছি মিলগুলি উন্নত করতে এবং অবস্থান-ভিত্তিক বৈশিষ্ট্যগুলিকে সমর্থন করার জন্য যখন আপনি সেগুলি ব্যবহার করেন৷';

  @override
  String get permissionMicrophoneBlockedTitle => 'মাইক্রোফোন বন্ধ';

  @override
  String get permissionMicrophoneBlockedMessage =>
      'মাইক্রোফোন অ্যাক্সেস অক্ষম করা হয়েছে৷ সেটিংস খুলুন, ViHi এর জন্য মাইক্রোফোনের অনুমতি দিন, তারপর অডিও রেকর্ড করতে এখানে ফিরে আসুন।';

  @override
  String get permissionMicrophoneRequired =>
      'অডিও রেকর্ড করতে মাইক্রোফোন অ্যাক্সেস প্রয়োজন।';

  @override
  String get mediaPickerPermissionMessage =>
      'ViHi আপনার ফটো লাইব্রেরি ব্যবহার করে যাতে আপনি ফটো এবং ভিডিও ব্রাউজ করতে পারেন৷';

  @override
  String get mediaPickerPermissionBlockedMessage =>
      'ফটো অ্যাক্সেস বন্ধ আছে. সেটিংস খুলুন, ViHi এর জন্য ফটোগুলিকে অনুমতি দিন, তারপর আপনার লাইব্রেরি ব্রাউজ করতে এখানে ফিরে আসুন৷';

  @override
  String get mediaPickerNoAlbumsFound => 'কোনো অ্যালবাম পাওয়া যায়নি।';

  @override
  String get cameraScreenPermissionMessage =>
      'ViHi আপনার ক্যামেরা ব্যবহার করে যাতে আপনি ViHi এ ফটো এবং ভিডিও ক্যাপচার করতে পারেন।';

  @override
  String mediaPickerSelectedCount(int count) {
    return '$countটি নির্বাচিত';
  }

  @override
  String get mediaPickerHdLabel => 'HD';

  @override
  String get cameraModeVideo => 'ভিডিও';

  @override
  String get cameraModePhoto => 'ফটো';

  @override
  String get createPostLocationPermissionRequiredMessage =>
      'পোস্ট তৈরি করতে এবং AI বিশ্লেষণ চালাতে লোকেশন অ্যাক্সেস প্রয়োজন।';

  @override
  String get createPostInProgressMessage =>
      'বর্তমান পোস্ট শেষ করার জন্য দয়া করে wait করুন৷';

  @override
  String get createPostDialogTitle => 'আপনি কি করতে চান\nপোস্ট?';

  @override
  String get createPostNormalOptionTitle => 'ভিডিও শেয়ার করুন';

  @override
  String get createPostNormalOptionSubtitle =>
      'আপডেট, কাজের নমুনা, টিপস বা সাধারণ ভিডিও পোস্ট করুন।';

  @override
  String get createPostGigOptionTitle => 'গিগ পোস্ট করুন';

  @override
  String get createPostGigOptionSubtitle =>
      'আপনার যে কাজটি করানো দরকার তা দেখান, যাতে কাছাকাছি প্রো কোট পাঠাতে পারেন।';

  @override
  String get alertGenericLikedYourVideo => 'আপনার ভিডিও পছন্দ করা হয়েছে';

  @override
  String get alertGenericStartedFollowingYou => 'আপনার নতুন অনুসারী আছে';

  @override
  String get alertGenericCommented => 'নতুন মন্তব্য:';

  @override
  String get alertGenericCommentedOnYourVideo =>
      'আপনার ভিডিওতে নতুন মন্তব্য এসেছে';

  @override
  String get alertGenericMentionedYou => 'আপনাকে উল্লেখ করা হয়েছে:';

  @override
  String get alertGenericMentionedYouInComments =>
      'মন্তব্যে আপনাকে উল্লেখ করা হয়েছে';

  @override
  String get alertGenericRepliedToYourComment =>
      'আপনার মন্তব্যে নতুন জবাব এসেছে।';

  @override
  String get alertGenericRepliedToYourCommentGrouped =>
      'আপনার মন্তব্যে নতুন জবাব এসেছে';

  @override
  String get alertGenericSentAQuote => 'কেউ একটি কোট পাঠিয়েছে৷';

  @override
  String get alertGenericSharedYourVideo => 'আপনার ভিডিও শেয়ার করা হয়েছে';

  @override
  String chatBlockTitle(String username) {
    return '$username কে ব্লক করবেন?';
  }

  @override
  String get chatBlockDescription =>
      'তারা আপনাকে message করতে, আপনাকে কল করতে বা আপনার profile কে চ্যাট এ খুঁজে পাবে না।';

  @override
  String get chatAlsoReportLabel => 'একই সঙ্গে রিপোর্ট করুন';

  @override
  String get chatAlsoReportMessage =>
      'একটি প্রতিবেদন পাঠান যাতে আমাদের দল এই অ্যাকাউন্টটি রিভিউ করতে পারে৷';

  @override
  String chatAlsoBlockLabel(String username) {
    return '$username কে-ও ব্লক করুন';
  }

  @override
  String get chatAlsoBlockMessage =>
      'তারা ViHi এ again আপনার সাথে যোগাযোগ করতে পারবে না।';

  @override
  String get chatReportAndBlock => 'রিপোর্ট করুন এবং ব্লক করুন';

  @override
  String get chatBlockRestrictedByWorkflow =>
      'আপনার মধ্যে একজন সক্রিয় ভাড়া করা গিগ থাকাকালীন আপনি এই ব্যবহারকারীকে অবরুদ্ধ করতে পারবেন না৷';

  @override
  String get seeOriginal => 'আসল দেখুন';

  @override
  String get seeTranslated => 'অনুবাদ দেখুন';

  @override
  String get identityVerificationTitle => 'পরিচয় যাচাইকরণ';

  @override
  String get verificationStatusVerified => 'যাচাই করা হয়েছে';

  @override
  String get verificationStatusFailed => 'Fai নেতৃত্বাধীন';

  @override
  String get verificationStatusInProgress => 'চলছে';

  @override
  String get verificationStatusReviewing => 'Reviewing';

  @override
  String get verificationStatusExpired => 'মেয়াদ শেষ';

  @override
  String get verificationStatusRevoked => 'প্রত্যাহার করা হয়েছে';

  @override
  String get verificationStatusNotStarted => 'শুরু হয়নি';

  @override
  String get verificationStatusPreparing => 'প্রস্তুতি নিচ্ছে';

  @override
  String get verificationStatusReady => 'প্রস্তুত';

  @override
  String get verificationStatusCheckingResult => 'ফলাফল পরীক্ষা করা হচ্ছে';

  @override
  String get verificationStatusChecking => 'চেক করা হচ্ছে';

  @override
  String get verificationStatusDigiLocker => 'DigiLocker';

  @override
  String get verifyNow => 'এখন যাচাই করুন';

  @override
  String get agreeAndStart => 'সম্মত হন এবং শুরু করুন';

  @override
  String get verificationCancelled => 'যাচাইকরণ বাতিল করা হয়েছে।';

  @override
  String get verificationTimedOut =>
      'যাচাইকরণ সময়মতো শেষ হয়নি। অনুগ্রহ করে আপনার সংযোগ পরীক্ষা করুন এবং again চেষ্টা করুন৷';

  @override
  String get verificationFailedTitle => 'যাচাইকরণ failed';

  @override
  String get identitySelfieVerificationTitle => 'সেলফি যাচাই';

  @override
  String get identitySelfieVerificationSubtitle =>
      'আপনি কোট স্থাপন করার আগে একটি দ্রুত ভিডিও পরীক্ষা করুন৷';

  @override
  String get identityRetryAfterCooldown => 'কুলডাউনের পরে again চেষ্টা করুন।';

  @override
  String get identityVerifySelfie => 'সেলফি যাচাই করুন';

  @override
  String get identityAadhaarVerificationTitle => 'Aadhaar যাচাইকরণ';

  @override
  String get identityCompleteSelfieFirst => 'প্রথমে সেলফি যাচাই সম্পূর্ণ করুন।';

  @override
  String get identityAadhaarRequiredNowSubtitle =>
      'কোটিং নিরাপদে রাখার জন্য এখন প্রয়োজন।';

  @override
  String get identityAadhaarLaterSubtitle =>
      'আপনার সম্পূর্ণ হওয়ার পরে নিরাপদ DigiLocker চেক করুন-গিগ মাইলফলক।';

  @override
  String get identityVerifyAadhaar => 'যাচাই করুন Aadhaar';

  @override
  String get identityRequiredBadge => 'প্রয়োজন';

  @override
  String get identityOverviewVerifiedTitle => 'যাচাই এবং প্রস্তুত';

  @override
  String get identityOverviewSelfieTitle => 'কোট এর জন্য প্রস্তুত';

  @override
  String get identityOverviewRequiredTitle => 'কোটিং শুরু করতে যাচাই করুন';

  @override
  String get identityOverviewVerifiedMessage =>
      'আপনার পরিচয় পরীক্ষা সম্পূর্ণ হয়েছে. আপনার profile যাচাইকৃত ব্যাজ দেখাতে পারে।';

  @override
  String get identityOverviewSelfieMessage =>
      'আপনি এখন কোট রাখতে পারেন। আপনার সম্পূর্ণ-গিগ মাইলফলকের পরে Aadhaar যাচাইকরণ প্রয়োজন।';

  @override
  String get identityOverviewRequiredMessage =>
      'আপনার প্রথম কোট রাখার আগে একটি দ্রুত সেলফি পরীক্ষা সম্পূর্ণ করুন৷';

  @override
  String get identityOverviewAadhaarProcessingTitle => 'Aadhaar যাচাইকরণ চলছে';

  @override
  String get identityOverviewAadhaarProcessingMessage =>
      'আমরা আপনার Aadhaar যাচাইকরণের ফলাফল পরীক্ষা করছি৷';

  @override
  String get identityOverviewAadhaarFailedTitle => 'Aadhaar যাচাইকরণ failed';

  @override
  String get identityOverviewAadhaarFailedMessage =>
      'কোটিং চালিয়ে যেতে Aadhaar যাচাইকরণ again চেষ্টা করুন।';

  @override
  String get identityOverviewAadhaarRequiredTitle =>
      'Aadhaar যাচাইকরণ প্রয়োজন';

  @override
  String get identityOverviewAadhaarRequiredMessage =>
      'কোটিং রাখতে Aadhaar যাচাইকরণ সম্পূর্ণ করুন।';

  @override
  String get identityOverviewSelfieProcessingTitle => 'সেলফি যাচাইকরণ চলছে';

  @override
  String get identityOverviewSelfieProcessingMessage =>
      'আমরা আপনার সেলফি যাচাইয়ের ফলাফল পরীক্ষা করছি।';

  @override
  String get identityOverviewSelfieCooldownTitle =>
      'সেলফি কুলডাউন করার চেষ্টা করুন';

  @override
  String get identityOverviewSelfieCooldownMessage =>
      'অনুগ্রহ করে সেলফি যাচাইকরণ again চেষ্টা করার আগে wait করুন৷';

  @override
  String get identityOverviewSelfieFailedTitle => 'সেলফি যাচাইকরণ failed';

  @override
  String get identityOverviewSelfieFailedMessage =>
      'চালিয়ে যেতে সেলফি চেক again চেষ্টা করুন।';

  @override
  String get identitySelfieVerifiedSubtitle => 'সেলফি যাচাইকরণ সম্পূর্ণ।';

  @override
  String get identitySelfieCheckingSubtitle =>
      'আপনার সেলফি যাচাইকরণ পরীক্ষা করা হচ্ছে।';

  @override
  String get identitySelfieCooldownSubtitle =>
      'কুলডাউনের পরে আপনি সেলফি যাচাইকরণের পুনরায় চেষ্টা করতে পারেন।';

  @override
  String get identitySelfieFailedSubtitle =>
      'সেলফি যাচাইয়ের জন্য আরেকটি প্রচেষ্টা প্রয়োজন।';

  @override
  String get identityAadhaarVerifiedSubtitle => 'Aadhaar যাচাইকরণ সম্পূর্ণ।';

  @override
  String get identityAadhaarCheckingSubtitle =>
      'আপনার Aadhaar যাচাইকরণ পরীক্ষা করা হচ্ছে।';

  @override
  String get identityAadhaarFailedSubtitle =>
      'Aadhaar যাচাইকরণের জন্য আরেকটি প্রচেষ্টা প্রয়োজন।';

  @override
  String get identityAadhaarLockedSubtitle =>
      'Aadhaar এর আগে সেলফি যাচাই সম্পূর্ণ করুন।';

  @override
  String get identityAadhaarMilestoneTitle => 'Aadhaar মাইলফলক';

  @override
  String get identityAadhaarMilestoneVerified => 'Aadhaar যাচাই করা হয়েছে';

  @override
  String get identityAadhaarMilestoneRequiredNow => 'Aadhaar এখন প্রয়োজন';

  @override
  String get identityAadhaarMilestoneNoGigs => 'এখনো কোনো গিগ সম্পূর্ণ হয়নি';

  @override
  String identityAadhaarMilestoneProgress(int completed, int total) {
    return '$total গিগ এর মধ্যে $completed সম্পন্ন হয়েছে';
  }

  @override
  String get identityAadhaarMilestoneVerifiedDescription =>
      'আপনার Aadhaar চেক সম্পূর্ণ হয়েছে৷';

  @override
  String get identityAadhaarMilestoneRequiredDescription =>
      'কোটিং চালিয়ে যেতে Aadhaar যাচাই করুন।';

  @override
  String get identityAadhaarMilestoneOneRemaining =>
      'Aadhaar এর আগে আরও 1টি গিগ সম্পন্ন হয়েছে।';

  @override
  String identityAadhaarMilestoneDescription(int count) {
    return '$count সম্পন্ন হওয়ার পর গিগ, কোটিং রাখতে Aadhaar যাচাইকরণ প্রয়োজন।';
  }

  @override
  String get selfieHeroSubtitle =>
      'একটি ছোট সেলফি ভিডিও নিশ্চিত করে যে ব্যক্তি কোটিং বাস্তব।';

  @override
  String get selfieStageCheckingVideo => 'ভিডিও চেক করা হচ্ছে';

  @override
  String get selfieProcessingAsyncMessage =>
      'আমরা আপনার সেলফি যাচাইকরণ প্রক্রিয়া করার সময় আপনি এই স্ক্রিনটি ছেড়ে যেতে পারেন।';

  @override
  String get selfieStageUploadingSecurely => 'নিরাপদে আপলোড করা হচ্ছে';

  @override
  String get selfieStageRecordingChallenge => 'রেকর্ডিং সেলফি';

  @override
  String get selfieStageCheckingFace => 'মুখ চেক করছে';

  @override
  String get selfieStageRequiredBeforeQuoting => 'কোটিং এর আগে প্রয়োজন';

  @override
  String get selfiePreparingTitle => 'যাচাইকরণের প্রস্তুতি নিচ্ছে';

  @override
  String get selfiePreparingMessage =>
      'অনুমতি, অবস্থান, এবং নিরাপদ আপলোড লক্ষ্য পরীক্ষা করা হচ্ছে।';

  @override
  String get selfieCheckingFaceMessage =>
      'আমরা রেকর্ডিং প্রস্তুত করার সময় আপনার মুখ পরিষ্কারভাবে দৃশ্যমান রাখুন।';

  @override
  String selfieUploadingMessage(int percent) {
    return 'সেলফি আর্টিফ্যাক্ট আপলোড করা হচ্ছে। $percent%';
  }

  @override
  String selfieProcessingMessage(int attempt) {
    return 'AI যাচাইকরণ আপনার সেলফি ভিডিও পরীক্ষা করছে। প্রচেষ্টা $attempt';
  }

  @override
  String get selfieVerifiedTitle => 'সেলফি যাচাই করা হয়েছে';

  @override
  String get selfieVerifiedMessage =>
      'আপনি এখন গিগ এ কোট করতে পারেন যার জন্য সেলফি যাচাইকরণ প্রয়োজন।';

  @override
  String get selfieFailedMessage =>
      'সেলফি চেক পাস হয়নি। অনুগ্রহ করে আরও ভালো আলোতে again রেকর্ড করুন৷';

  @override
  String get selfieRecordVideo => 'সেলফি ভিডিও রেকর্ড করুন';

  @override
  String get selfieKeepFaceCentered => 'আপনার মুখ কেন্দ্রীভূত রাখুন';

  @override
  String get selfieCameraPermissionRequired =>
      'সেলফি যাচাইয়ের জন্য ক্যামেরার অনুমতি প্রয়োজন।';

  @override
  String get selfieCouldNotStart => 'সেলফি যাচাইকরণ শুরু করা যায়নি।';

  @override
  String get selfieLocationPermissionRequired =>
      'সেলফি যাচাইয়ের জন্য অবস্থানের অনুমতি প্রয়োজন।';

  @override
  String get selfieNoCameraAvailable =>
      'এই ডিভাইসে কোনো ক্যামেরা available নেই।';

  @override
  String get selfieOneFaceRequired =>
      'অনুগ্রহ করে ঠিক একটি মুখ পরিষ্কারভাবে দৃশ্যমান রাখুন, তারপর again চেষ্টা করুন৷';

  @override
  String get selfieVideoTooShort =>
      'সেলফি ভিডিওটি খুব ছোট ছিল। অনুগ্রহ করে again চেষ্টা করুন৷';

  @override
  String get selfieRecordingInterrupted =>
      'রেকর্ডিং বিঘ্নিত হয়. অনুগ্রহ করে again চেষ্টা করুন৷';

  @override
  String get selfieVideoNotRecorded => 'সেলফি ভিডিও রেকর্ড করা যায়নি।';

  @override
  String get selfieVideoUploadTargetMissing =>
      'সেলফি ভিডিও আপলোড লক্ষ্য অনুপস্থিত.';

  @override
  String get selfieImageUploadFailed => 'ছবি আপলোড failed.';

  @override
  String get selfieVideoUploadFailed => 'ভিডিও আপলোড failed.';

  @override
  String get selfieCouldNotSubmit => 'সেলফি যাচাইকরণ জমা দেওয়া যায়নি।';

  @override
  String get selfieChecklistFrontCamera => 'ফ্রন্ট ক্যামেরা সেলফি ভিডিও';

  @override
  String get selfieChecklistOneFace => 'ভাল আলোতে একটি পরিষ্কার মুখ';

  @override
  String get selfieChecklistLocation => 'প্রচেষ্টার সাথে অবস্থান সংরক্ষিত';

  @override
  String get selfieConsentText =>
      'আমি একটি সেলফি ছবি, সেলফি ভিডিও, স্থানীয় মুখ সনাক্তকরণ টেলিমেট্রি এবং ViHi পরিচয় যাচাইয়ের জন্য অবস্থান ক্যাপচার করতে এবং আপলোড করতে সম্মতি দিচ্ছি।';

  @override
  String get selfieRecordingAutoStops =>
      'রেকর্ডিং স্বয়ংক্রিয়ভাবে বন্ধ না হওয়া পর্যন্ত আপনার মুখ কেন্দ্রে রাখুন।';

  @override
  String get selfieDuringRecordingTitle => 'রেকর্ডিংয়ের সময়';

  @override
  String get selfieStartVerification => 'যাচাইকরণ শুরু করুন';

  @override
  String get selfiePreparingCamera => 'ক্যামেরা প্রস্তুত করা হচ্ছে';

  @override
  String get selfieInstructionPositionFace => 'আপনার মুখের অবস্থান';

  @override
  String get selfieInstructionMoveCloser => 'Move কাছাকাছি';

  @override
  String get selfieInstructionMoveFarther => 'Move আরও দূরে';

  @override
  String get selfieInstructionCenterFace => 'আপনার মুখ কেন্দ্রে';

  @override
  String get selfieInstructionLookStraight => 'straight দেখুন';

  @override
  String get selfieInstructionHoldStill => 'স্থির থাকুন';

  @override
  String get selfieInstructionBlinkOnce => 'একবার চোখ বুলিয়ে নিন';

  @override
  String get selfieInstructionRecording => 'রেকর্ডিং';

  @override
  String get selfiePassiveIntroHelper =>
      'বৃত্তের ভিতরে একটি পরিষ্কার মুখ রাখুন। আপনার মুখ স্থির হওয়ার পরে আমরা একটি ছোট ভিডিও রেকর্ড করব৷';

  @override
  String get selfiePassivePositioningHelper =>
      'একটি মুখ ভাল আলোতে বৃত্তের ভিতরে রাখুন।';

  @override
  String get selfiePassiveRecordingHelper =>
      'আমরা একটি ছোট ভিডিও রেকর্ড করার সময় ক্যামেরার দিকে তাকাতে থাকুন।';

  @override
  String get selfieUploadingHelper =>
      'আপনার সেলফি ভিডিও এবং ছবি নিরাপদে আপলোড করা হচ্ছে।';

  @override
  String get selfiePositioningTimedOut =>
      'আমরা সময় মতো পরিষ্কার মুখ পেতে পারিনি। ভালো আলোতে again চেষ্টা করুন।';

  @override
  String get selfieMultipleFacesRestart =>
      'ফ্রেমে শুধুমাত্র একটি মুখ থাকতে পারে। again শুরু হচ্ছে।';

  @override
  String get selfieFramingLostRestart =>
      'আপনার মুখ mov ফ্রেমের বাইরে। again শুরু হচ্ছে।';

  @override
  String get selfiePassiveCheckFailed =>
      'আমরা সজীবতা নিশ্চিত করতে পারিনি। অনুগ্রহ করে again চেষ্টা করুন৷';

  @override
  String get selfieImageNotCaptured => 'সেলফি তোলা যায়নি।';

  @override
  String get selfieImageUploadTargetMissing =>
      'সেলফি ফটো আপলোড লক্ষ্য অনুপস্থিত.';

  @override
  String get selfiePreviewTitle => 'স্থানীয় ক্যাপচার preview';

  @override
  String get selfiePreviewHelper =>
      'রিভিউ সার্ভার আপলোড সক্ষম হওয়ার আগে রেকর্ড করা ক্লিপ এবং টেলিমেট্রি।';

  @override
  String get selfiePreviewLocalOnly =>
      'অস্থায়ী পরীক্ষার মোড: কিছুই আপলোড বা জমা দেওয়া হয় না।';

  @override
  String get selfiePreviewMetadataTitle => 'ক্যাপচার মেটাডেটা';

  @override
  String get selfiePreviewLocalPass => 'স্থানীয় পাস';

  @override
  String get selfiePreviewVideoFile => 'ভিডিও';

  @override
  String get selfiePreviewStillFile => 'ছবি';

  @override
  String get selfiePreviewRetake => 'again রেকর্ড করুন';

  @override
  String get selfiePreviewYes => 'হ্যাঁ';

  @override
  String get selfiePreviewNo => 'না';

  @override
  String get governmentIdHeroSubtitle =>
      'সরকারী ID যাচাইকরণ আনলক চলতে থাকে কোটিং সম্পূর্ণ হওয়ার পরে গিগ।';

  @override
  String get aadhaarStartingTitle => 'যাচাইকরণ শুরু হচ্ছে';

  @override
  String get aadhaarStartingMessage =>
      'একটি নিরাপদ DigiLocker সেশন তৈরি করা হচ্ছে।';

  @override
  String get aadhaarConfirmingTitle => 'ডিজিওর সাথে নিশ্চিত করা হচ্ছে';

  @override
  String get aadhaarWaitingResult => 'চূড়ান্ত যাচাই ফলাফলের জন্য Waiting.';

  @override
  String get aadhaarStillCheckingResult => 'এখনও চূড়ান্ত ফলাফল পরীক্ষা.';

  @override
  String get aadhaarVerifiedTitle => 'Aadhaar যাচাই করা হয়েছে';

  @override
  String get aadhaarVerifiedMessage =>
      'আপনার profile এখন সরকারকে ID যাচাইকৃত ব্যাজ দেখাতে পারে।';

  @override
  String get aadhaarFailedMessage =>
      'যাচাইকরণ সম্পন্ন করা যায়নি. অনুগ্রহ করে DigiLocker দিয়ে again শুরু করুন৷';

  @override
  String get aadhaarDigiLockerOnlyTitle => 'DigiLocker শুধুমাত্র';

  @override
  String get aadhaarDigiLockerOnlySubtitle =>
      'Aadhaar আপনার DigiLocker অ্যাকাউন্টের মাধ্যমে আনা হয়েছে।';

  @override
  String get aadhaarLimitedStorageTitle => 'সীমিত স্টোরেজ';

  @override
  String get aadhaarLimitedStorageSubtitle =>
      'ViHi ফলাফল সঞ্চয় করে এবং ন্যূনতম ID মেটাডেটা।';

  @override
  String get aadhaarLocationCapturedTitle => 'অবস্থান ক্যাপচার করা হয়েছে';

  @override
  String get aadhaarLocationCapturedSubtitle =>
      'এই যাচাইকরণ প্রচেষ্টার সাথে অবস্থান সংযুক্ত করা হয়েছে৷';

  @override
  String get aadhaarConsentText =>
      'আমি Digio ব্যবহার করে DigiLocker এর মাধ্যমে আমার Aadhaar যাচাই করতে সম্মতি দিচ্ছি এবং ViHi কে যাচাইকরণের ফলাফল এবং জালিয়াতি প্রতিরোধের জন্য নথির মেটাডেটা সংক্ষিপ্ত করার অনুমতি দিচ্ছি।';

  @override
  String get aadhaarLoadingDigiLockerTitle => 'লোড হচ্ছে DigiLocker';

  @override
  String get aadhaarLoadingDigiLockerMessage =>
      'নিরাপদ যাচাইকরণ স্ক্রীন খোলা হচ্ছে।';

  @override
  String get aadhaarCompletedVerification => 'আমি যাচাইকরণ সম্পন্ন করেছি';

  @override
  String get aadhaarCouldNotStart => 'Aadhaar যাচাইকরণ শুরু করা যায়নি।';

  @override
  String get aadhaarDigiLockerLoadFailed =>
      'DigiLocker লোড করা যায়নি। অনুগ্রহ করে আপনার সংযোগ পরীক্ষা করুন এবং again চেষ্টা করুন৷';

  @override
  String get aadhaarLocationPermissionRequired =>
      'Aadhaar যাচাইকরণের জন্য অবস্থানের অনুমতি প্রয়োজন৷';

  @override
  String get aadhaarAttemptUnavailable =>
      'Aadhaar যাচাইকরণের প্রয়াস unavailable.';

  @override
  String get aadhaarNotApproved => 'Aadhaar যাচাইকরণ অনুমোদিত হয়নি।';

  @override
  String get aadhaarCouldNotBeStarted => 'Aadhaar যাচাইকরণ শুরু করা যায়নি।';

  @override
  String get profileGovernmentIdVerifiedTitle => 'সরকার ID যাচাই করা হয়েছে';

  @override
  String get profileGovernmentIdVerifiedMessage =>
      'এই ব্যক্তির পরিচয় সরকার ID দ্বারা যাচাই করা হয়েছে।';

  @override
  String get quoteAadhaarVerificationRequiredTitle =>
      'Aadhaar যাচাইকরণ প্রয়োজন';

  @override
  String get quoteSelfieVerificationRequiredTitle => 'সেলফি যাচাইকরণ প্রয়োজন';

  @override
  String get quoteAadhaarVerificationRequiredMessage =>
      'কোটিং again এর আগে DigiLocker থেকে Aadhaar যাচাইকরণ সম্পূর্ণ করুন।';

  @override
  String get quoteSelfieVerificationRequiredMessage =>
      'এটি কোট রাখার আগে সম্পূর্ণ সেলফি যাচাই করুন।';

  @override
  String get quoteSelfieVerificationPanelMessage =>
      'কোট রাখার আগে সম্পূর্ণ সেলফি যাচাই করুন।';

  @override
  String get identityCouldNotLoadVerificationStatus =>
      'যাচাইকরণের স্থিতি লোড করা যায়নি।';

  @override
  String get verificationStatusUnavailable =>
      'যাচাইকরণের স্থিতি এখনও available নয়৷';

  @override
  String get verificationFileUnavailable => 'যাচাইকরণ ফাইল unavailable.';

  @override
  String get verificationFileTooLarge =>
      'যাচাইকরণ ফাইলটি খুব বড়। অনুগ্রহ করে again চেষ্টা করুন৷';

  @override
  String verificationUploadFailed(String statusCode) {
    return 'যাচাইকরণ আপলোড failed ($statusCode)।';
  }

  @override
  String get verificationUploadTimedOut =>
      'যাচাইকরণ আপলোডের সময় শেষ। অনুগ্রহ করে again চেষ্টা করুন৷';

  @override
  String get verificationResultUnavailable =>
      'যাচাইকরণের ফলাফল এখনও available নয়।';

  @override
  String get selfieBackendOnlyRecordingHelper =>
      'আমরা রেকর্ড করার সময় ক্যামেরার দিকে তাকাতে থাকুন। সার্ভার সম্পূর্ণ ভিডিও চেক করবে।';

  @override
  String get selfiePreviewCaptureMode => 'মোড';

  @override
  String get selfiePreviewQuality => 'গুণমান';

  @override
  String get selfiePreviewLocalCheck => 'স্থানীয় চেক';

  @override
  String get selfieCaptureModeParallel => 'লাইভ চেক + সার্ভার রিভিউ';

  @override
  String get selfieCaptureModeBackendOnly => 'সার্ভার রিভিউ';

  @override
  String get selfieCaptureModeUnsupported => 'অসমর্থিত';

  @override
  String get selfieLocalCheckPassed => 'পাস করেছে';

  @override
  String get selfieLocalCheckNeedsServer => 'সার্ভার সিদ্ধান্ত নেয়';

  @override
  String get deleteAccountMenuTitle => 'অ্যাকাউন্ট মুছুন';

  @override
  String get showActivityStatusTitle => 'কার্যকলাপ স্থিতি দেখান';

  @override
  String get showActivityStatusSubtitle =>
      'আপনি যখন অনলাইনে থাকেন তখন শুধুমাত্র মিউচুয়াল ফলোয়াররা দেখতে পারেন।';

  @override
  String get termsPrivacyMenuTitle => 'শর্তাবলী এবং গোপনীয়তা নীতি';

  @override
  String get noUserFound => 'ব্যবহারকারী নেই';

  @override
  String get userNotFound => 'ব্যবহারকারী পাওয়া যায়নি';

  @override
  String get messageAction => 'Message';

  @override
  String get followBack => 'অনুসরণ করুন';

  @override
  String get requested => 'অনুরোধ করেছেন';

  @override
  String get profileReviewsTitle => 'রিভিউ';

  @override
  String get profileReviewsLoadError => 'এই মুহূর্তে রিভিউ লোড করতে অক্ষম৷';

  @override
  String get profileNoReviewsTitle => 'এখনো নেই রিভিউ';

  @override
  String get profileNoReviewsSubtitle =>
      'সম্পূর্ণ গিগ রিভিউ এখানে উপস্থিত হবে৷';

  @override
  String get reviewFallbackMedia => 'শেয়ার করা ছবি/ভিডিও feedback৷';

  @override
  String get reviewFallbackRatingOnly => 'একটি রেটিং রেখে গেছে।';

  @override
  String get reviewDeleteTitle => 'রিভিউ মুছবেন?';

  @override
  String get reviewDeletedMessage => 'রিভিউ মোছা হয়েছে৷';

  @override
  String get reviewsLoadError => 'রিভিউ লোড করতে অক্ষম৷';

  @override
  String get reviewsSortNewest => 'সবথেকে নতুন';

  @override
  String get reviewsSortOldest => 'প্রাচীনতম';

  @override
  String get reviewAttachmentLimitReached => 'সংযুক্তি সীমা পৌঁছেছে';

  @override
  String get reviewUnsupportedAttachmentSingle =>
      'একটি সংযুক্তি ব্যবহার করা যাবে না. অনুগ্রহ করে একটি JPG, PNG, WEBP, HEIC, MP4, MOV, অথবা WEBM ফাইল বেছে নিন।';

  @override
  String reviewUnsupportedAttachmentMultiple(int count) {
    return '$count সংযুক্তিগুলি ব্যবহার করা যায়নি৷ অনুগ্রহ করে JPG, PNG, WEBP, HEIC, MP4, MOV, বা WEBM ফাইল বেছে নিন।';
  }

  @override
  String get reviewSubmitFailed => 'Fai জমা দিতে পরিচালিত রিভিউ';

  @override
  String get reviewRateExperienceTitle => 'আপনার অভিজ্ঞতা রেট';

  @override
  String get reviewEditTitle => 'আপনার রিভিউ সম্পাদনা করুন';

  @override
  String get reviewProfessionalFallback => 'প্রফেশনাল';

  @override
  String get reviewExperiencePrompt => 'HOW WAS THE EXPERIENCE?';

  @override
  String get reviewSelectRatingSemantic => 'রিভিউ রেটিং নির্বাচন করুন';

  @override
  String get reviewWriteHint => 'একটি রিভিউ লিখুন (ঐচ্ছিক)...';

  @override
  String get reviewAddPhotosVideos => 'ফটো/ভিডিও যোগ করুন';

  @override
  String get reviewSubmitAction => 'জমা দিন রিভিউ';

  @override
  String get reviewUpdateAction => 'আপডেট করুন রিভিউ';

  @override
  String get reviewEditAction => 'সম্পাদনা করুন রিভিউ';

  @override
  String get reviewDeleteAction => 'মুছুন রিভিউ';

  @override
  String get reviewReportAction => 'রিপোর্ট রিভিউ';

  @override
  String get reviewEditedLabel => 'সম্পাদিত';

  @override
  String get readMore => 'আরও পড়ুন';

  @override
  String get showLess => 'কম দেখান';

  @override
  String get helpful => 'সহায়ক';

  @override
  String get notHelpful => 'সহায়ক নয়';

  @override
  String get searchCountryHint => 'দেশ অনুসন্ধান করুন...';

  @override
  String get searchCurrencyHint => 'সার্চ কারেন্সি';

  @override
  String get noCurrenciesMatchSearch =>
      'কোনো মুদ্রা আপনার অনুসন্ধানের সাথে মেলে না।';

  @override
  String get locationAccessTitle => 'অবস্থান অ্যাক্সেস চালু করুন';

  @override
  String get locationAccessMessage =>
      'আপনার বর্তমান অবস্থানে যেতে, সেটিংস খুলুন এবং ViHi-এর জন্য অবস্থানের অনুমতি দিন। তারপর এখানে ফিরে যান এবং বর্তমান-অবস্থান বোতাম again এ আলতো চাপুন৷';

  @override
  String get locationResolveCurrentAreaError =>
      'আমরা এখনও আপনার বর্তমান এলাকা সমাধান করতে পারিনি. again চেষ্টা করুন।';

  @override
  String locationUnavailableWithError(String error) {
    return 'অবস্থান unavailable: $error';
  }

  @override
  String get locationOpenPlaceError =>
      'সেই জায়গাটা খুলতে পারিনি। অন্য ফলাফল চেষ্টা করুন.';

  @override
  String get searchAddressHint => 'অনুসন্ধান করুন বা একটি ঠিকানা লিখুন';

  @override
  String get limitedPhotoAccessTitle => 'শুধুমাত্র নির্বাচিত মিডিয়া';

  @override
  String get limitedPhotoAccessBody =>
      'আপনার নির্বাচিত লাইব্রেরিতে আরও ফটো এবং ভিডিও যোগ করুন।';

  @override
  String get addMore => 'আরো যোগ করুন';

  @override
  String get locationTitle => 'অবস্থান';

  @override
  String get notificationPermissionStillOff =>
      'অনুমতি সক্ষম না হওয়া পর্যন্ত বিজ্ঞপ্তিগুলি বন্ধ থাকে৷';

  @override
  String get currentUsernameLabel => 'বর্তমান ব্যবহারকারীর নাম';

  @override
  String get newUsernameLabel => 'নতুন ব্যবহারকারীর নাম';

  @override
  String get removeAttachmentTooltip => 'Remove সংযুক্তি';

  @override
  String get cancelDeletion => 'মোছা বাতিল করুন';

  @override
  String get cropAvatarTitle => 'ক্রপ অবতার';

  @override
  String get cropAvatarAction => 'ফসল';

  @override
  String get imageNotFound => 'ছবি পাওয়া যায়নি';

  @override
  String cropFailedWithError(String error) {
    return 'ক্রপ failed: $error';
  }

  @override
  String get deleteAccountDialogTitle => 'অ্যাকাউন্ট মুছবেন?';

  @override
  String get deleteAccountAction => 'অ্যাকাউন্ট মুছুন';

  @override
  String get postDeletedMessage => 'পোস্ট মোছা হয়েছে৷';

  @override
  String deleteFailedWithError(String error) {
    return 'মুছুন failed: $error';
  }

  @override
  String get couldNotLoadVideoForEditing =>
      'সম্পাদনার জন্য ভিডিও লোড করা যায়নি';

  @override
  String get viewQuotesAction => 'দেখুন কোট';

  @override
  String get viewQuoteAction => 'দেখুন কোট';

  @override
  String get quoteActionsTooltip => 'কোট কর্ম';

  @override
  String get chooseCoverTitle => 'কভার চয়ন করুন';

  @override
  String get useDetectedArea => 'সনাক্ত এলাকা ব্যবহার করুন';

  @override
  String get adjustOnMap => 'মানচিত্রে সামঞ্জস্য করুন';

  @override
  String get voiceRecordingComingSoon =>
      'ভয়েস রেকর্ডিং বৈশিষ্ট্য শীঘ্রই আসছে!';

  @override
  String get gigCurrencyUnavailable => 'গিগ মুদ্রা এখনও available নয়।';

  @override
  String get pleaseAddDescription => 'একটি বিবরণ যোগ করুন';

  @override
  String updateFailedWithError(String error) {
    return 'আপডেট failed: $error';
  }

  @override
  String get postUpdatedMessage => 'পোস্ট সফলভাবে আপডেট হয়েছে৷';

  @override
  String get exportingVideoPleaseWait =>
      'ভিডিও রপ্তানি করা হচ্ছে... অনুগ্রহ করে wait';

  @override
  String get aiAnalysisRequiredBeforePosting =>
      'এই ভিডিওটি পোস্ট করার আগে AI বিশ্লেষণ প্রয়োজন।';

  @override
  String get preparingCoverTryAgain =>
      'কভার প্রস্তুত করা হচ্ছে... wait একটি মুহূর্ত এবং again চেষ্টা করুন৷';

  @override
  String get selectLocationBeforePosting =>
      'অনুগ্রহ করে posting এর আগে একটি অবস্থান নির্বাচন করুন৷';

  @override
  String get preparedVideoNotFound =>
      'প্রস্তুত ভিডিও পাওয়া যায়নি. অনুগ্রহ করে again চেষ্টা করুন৷';

  @override
  String get editVideoLabel => 'ভিডিও সম্পাদনা করুন';

  @override
  String get exportingYourVideo => 'আপনার ভিডিও রপ্তানি করা হচ্ছে...';

  @override
  String get waitingForExport => 'রপ্তানির জন্য অপেক্ষা করা হচ্ছে...';

  @override
  String get couldNotPrepareVideoRetry =>
      'এই ভিডিও প্রস্তুত করা যায়নি. অনুগ্রহ করে ফিরে যান এবং পুনরায় চেষ্টা করুন।';

  @override
  String get locationDetectAreaAdjustOnMap =>
      'আমরা আপনার এলাকা সনাক্ত করতে পারিনি. ম্যাপে এটি সামঞ্জস্য করুন.';

  @override
  String get doNotCloseAppTitle => 'অনুগ্রহ করে অ্যাপটি বন্ধ করবেন না';

  @override
  String get doNotCloseAppSubtitle =>
      'অ্যাপটি বন্ধ করলে এই ধাপটি বন্ধ হয়ে যেতে পারে।';

  @override
  String get aiErrorTitle => 'আমরা একটি ধাক্কা আঘাত';

  @override
  String get aiErrorSubtitle =>
      'আপনার ভিডিও নিরাপদ. আপনি প্রস্তুত হলে আবার চেষ্টা করুন.';

  @override
  String get aiErrorOverlayReady => 'আপনি যখন প্রস্তুত';

  @override
  String get aiErrorOverlaySubtitle => 'আমরা এখান থেকে চালিয়ে যেতে পারি।';

  @override
  String get aiErrorTipTitle => 'এখনও কিছু পোস্ট করা হয়নি.';

  @override
  String get aiErrorTipBody =>
      'আপনি আবার চেষ্টা করতে পারেন বা আপনার ভিডিও সম্পাদনা করতে ফিরে যেতে পারেন৷';

  @override
  String get aiRetryingTitle => 'একটি পরিষ্কার মুহূর্ত খোঁজা';

  @override
  String get aiRetryingSubtitle => 'আমরা স্বয়ংক্রিয়ভাবে চলতে থাকব।';

  @override
  String get aiRetryOverlayFinding => 'একটি পরিষ্কার মুহূর্ত খুঁজে পাওয়া...';

  @override
  String get aiRetryOverlayKeepingReady => 'আপনার ভিডিও প্রস্তুত রাখা হচ্ছে...';

  @override
  String get aiRetryOverlayAlmostBack => 'প্রায় ট্র্যাকে ফিরে এসেছে...';

  @override
  String get aiRetryOverlaySubtitle =>
      'এটি সাধারণত কয়েক সেকেন্ডের মধ্যে পরিষ্কার হয়ে যায়।';

  @override
  String get aiRetryTipTitle => 'রিস্টার্ট করার দরকার নেই।';

  @override
  String get aiRetryTipBody =>
      'অ্যাপটি খোলা রাখুন এবং আমরা আপনার জন্য চালিয়ে যাব।';

  @override
  String get aiGigTitle => 'আপনার কাজ বোঝা';

  @override
  String get aiGigSubtitleExporting =>
      'আমরা আপনার ভিডিও প্রস্তুত করছি যাতে আমরা কাজটি পরিষ্কারভাবে বুঝতে পারি।';

  @override
  String get aiGigSubtitleAnalysing =>
      'আমরা বিশদ বিবরণ দেখছি যাতে আপনার গিগ বর্ণনা করা সহজ হয়৷';

  @override
  String get aiGigOverlayUnderstanding => 'আপনার কাজ বোঝা...';

  @override
  String get aiGigOverlaySpottingDetails => 'স্পটিং পরিষেবার বিবরণ...';

  @override
  String get aiGigOverlayPreparingDraft =>
      'একটি পরিষ্কার গিগ খসড়া প্রস্তুত করা হচ্ছে...';

  @override
  String get aiGigOverlayCheckingContext =>
      'দরকারী পরিষেবা প্রসঙ্গে পরীক্ষা করা হচ্ছে...';

  @override
  String get aiAnalysisMayTakeMoments => 'এতে কয়েক মুহূর্ত সময় লাগতে পারে।';

  @override
  String get aiGigTipTitle => 'টিপ: সাফ বিবরণ সাহায্য.';

  @override
  String get aiGigTipBody =>
      'আমরা একটি শিরোনাম, বিবরণ এবং দরকারী পরিষেবার তথ্য প্রস্তাব করব৷';

  @override
  String get aiPostTitle => 'আপনার পোস্ট প্রস্তুত করা হচ্ছে';

  @override
  String get aiPostSubtitleExporting =>
      'আমরা স্মার্ট পরামর্শের জন্য আপনার ভিডিও প্রস্তুত করছি।';

  @override
  String get aiPostSubtitleAnalysing =>
      'একটি ক্যাপশন, বিষয় এবং অডিওর বিশদ বিবরণ দেওয়ার জন্য আমরা আপনার ভিডিওটি পড়ছি।';

  @override
  String get aiPostOverlayReadingScene => 'দৃশ্যটি পড়া...';

  @override
  String get aiPostOverlayCaptionIdeas => 'পরিচয়লিপি ধারণা খোঁজা হচ্ছে...';

  @override
  String get aiPostOverlayListeningSpeech => 'বক্তৃতা শুনছি...';

  @override
  String get aiPostOverlayPickingTags => 'দরকারী ট্যাগ বাছাই করা হচ্ছে...';

  @override
  String get aiPostTipTitle => 'টিপ: আরও ভাল প্রসঙ্গ, আরও ভাল পোস্ট।';

  @override
  String get aiPostTipBody =>
      'আমরা ক্যাপশন ধারনা, বিষয় এবং ভাষার ইঙ্গিত দিয়ে সাহায্য করব।';

  @override
  String get backToEditorTitle => 'সম্পাদকে ফিরে যাবেন?';

  @override
  String get backToEditorPreparingMessage =>
      'আপনার ভিডিও এখনও প্রস্তুত করা হচ্ছে. আপনি যদি এখন ফিরে যান, আমরা এই পদক্ষেপটি বন্ধ করে দেব এবং আপনাকে পোস্ট করার আগে ভিডিওটি আবার প্রস্তুত করতে হবে৷';

  @override
  String get backToEditorExportErrorMessage =>
      'ভিডিওর প্রস্তুতি শেষ হয়নি। আপনি এখানে থাকতে পারেন এবং আবার চেষ্টা করতে পারেন, অথবা আপনার ভিডিও সম্পাদনা করতে ফিরে যেতে পারেন৷';

  @override
  String get backToEditorReadyMessage =>
      'আপনার ভিডিও পোস্ট করার জন্য প্রস্তুত. ফিরে যাওয়া এই প্রস্তুত সংস্করণটি বাতিল করে দেবে, তাই আপনাকে সম্পাদনা করার পরে এটি আবার প্রস্তুত করতে হবে।';

  @override
  String get backToEditorNotReadyMessage =>
      'আপনার ভিডিও এখনও প্রস্তুত নয়. ফিরে যাওয়া আপনাকে সম্পাদকের কাছে ফিরিয়ে দেবে এবং পোস্ট করার আগে আপনাকে এটি আবার প্রস্তুত করতে হবে।';

  @override
  String get stayHere => 'এখানেই থাক';

  @override
  String get stopAndGoBack => 'থামুন এবং ফিরে যান';

  @override
  String get keepEditingPost => 'পোস্ট সম্পাদনা করতে থাকুন';

  @override
  String get couldNotStartKeepAppOpen =>
      'শুরু করতে পারিনি। অনুগ্রহ করে অ্যাপটি খোলা রাখুন এবং আবার চেষ্টা করুন।';

  @override
  String get couldNotFinishPreparingVideoTryAgain =>
      'আমরা আপনার ভিডিও প্রস্তুত করা শেষ করতে পারিনি৷ আবার চেষ্টা করুন.';

  @override
  String get aiSuggestionsApplied =>
      'AI পরামর্শ প্রয়োগ করা হয়েছে। আপনি পোস্ট করার আগে সবকিছু সম্পাদনা করতে পারেন.';

  @override
  String get aiPreparingGigPostSuggestions =>
      'AI এই অনুরোধের জন্য পরামর্শ প্রস্তুত করছে।';

  @override
  String get aiPreparingPostSuggestions =>
      'AI এই পোস্ট এর জন্য পরামর্শ প্রস্তুত করছে৷';

  @override
  String get aiAnalysed => 'AI বিশ্লেষণ করা হয়েছে';

  @override
  String get estimatedAmountLabel => 'আনুমানিক পরিমাণ';

  @override
  String aiSuggestsAmount(String amount) {
    return 'AI $amount প্রস্তাব করে৷';
  }

  @override
  String get chooseUrgency => 'জরুরী নির্বাচন করুন';

  @override
  String get postAction => 'পোস্ট';

  @override
  String publicPostsCount(int count) {
    return '$count সর্বজনীন পোস্ট';
  }

  @override
  String couldNotResolveMentions(String mentions) {
    return 'সমাধান করা যায়নি: $mentions';
  }

  @override
  String mentionMaxCountError(int count) {
    return 'আপনি $count পর্যন্ত লোকদের উল্লেখ করতে পারেন।';
  }

  @override
  String get couldNotVerifyVideoLength =>
      'ভিডিওর দৈর্ঘ্য যাচাই করা যায়নি। অনুগ্রহ করে সম্পাদকটি আবার খুলুন এবং আবার চেষ্টা করুন৷';

  @override
  String get changeCover => 'কভার পরিবর্তন করুন';

  @override
  String get gigTitleHint => 'যেমন রান্নাঘরের সিঙ্কের প্রতিনিধিair';

  @override
  String get gigDescriptionHint => 'সমস্যাটি সংক্ষেপে বর্ণনা করুন';

  @override
  String get gigTimelineHint => 'যেমন 2 দিন বা 4 ঘন্টা';

  @override
  String get cannotRemoveLastClip => 'শেষ ক্লিপটি পুনরায়move করা যাবে না।';

  @override
  String get splitPlayheadInsideSegment =>
      'বিভক্ত করার জন্য নির্বাচিত অংশের ভিতরে Move প্লেহেড।';

  @override
  String get trimWithTimelineHandles =>
      'ট্রিম করতে টাইমলাইনে সাদা হ্যান্ডলগুলি ব্যবহার করুন।';

  @override
  String get splitComingSoon => 'শীঘ্রই বিচ্ছেদ আসছে';

  @override
  String get reorderSingleClipUnavailable =>
      'একটি একক ক্লিপ দিয়ে পুনঃক্রম avaiযোগ্য নয়।';

  @override
  String get addVideoFirst => 'প্রথমে একটি ভিডিও যোগ করুন';

  @override
  String get preparing => 'প্রস্তুত হচ্ছে...';

  @override
  String get exitEditorTitle => 'সম্পাদক থেকে প্রস্থান করবেন?';

  @override
  String get exit => 'প্রস্থান করুন';

  @override
  String get videoTooLongTitle => 'ভিডিওটি অনেক লম্বা৷';

  @override
  String get maximumOverlayLimitReached => 'সর্বোচ্চ ওভারলে সীমা পৌঁছেছে';

  @override
  String get comingSoon => 'শীঘ্রই আসছে';

  @override
  String get videoEditorTypeSomethingHint => 'কিছু টাইপ করুন...';

  @override
  String get videoEditorTrimTitle => 'ছাঁটা';

  @override
  String get videoEditorYourDeviceTitle => 'আপনার ডিভাইস';

  @override
  String get apply => 'আবেদন করুন';

  @override
  String get gigOfferReceivedTitle => 'গিগ অফার গৃহীত হয়েছে';

  @override
  String get cancelGigReasonHint =>
      'অনুগ্রহ করে এখানে সংক্ষেপে আপনার কারণ বর্ণনা করুন...';

  @override
  String get typeMessageHint => 'একটি message টাইপ করুন...';

  @override
  String get addCaptionHint => 'একটি ক্যাপশন যোগ করুন...';

  @override
  String failedToLoadVideoWithError(String error) {
    return 'Fai ভিডিও লোড করার জন্য পরিচালিত হয়েছে: $error';
  }

  @override
  String get noMedia => 'মিডিয়া নেই';

  @override
  String get discardRecordingTitle => 'রেকর্ডিং বাতিল করবেন?';

  @override
  String get discard => 'বাতিল করুন';

  @override
  String failedToOpenFileWithError(String error) {
    return 'Fai ফাইল খোলার জন্য পরিচালিত হয়েছে: $error';
  }

  @override
  String get couldNotPrepareMedia =>
      'মিডিয়া প্রস্তুত করতে পারেনি। অনুগ্রহ করে again চেষ্টা করুন৷';

  @override
  String failedToOpenGalleryWithError(String error) {
    return 'Faiকে গ্যালারি খুলতে পরিচালিত করেছে: $error';
  }

  @override
  String uploadFailedWithError(String error) {
    return 'আপলোড failed: $error';
  }

  @override
  String get unsupportedMediaType => 'অসমর্থিত মিডিয়া প্রকার';

  @override
  String unsupportedFileTypeWithName(String fileName) {
    return 'অসমর্থিত ফাইল প্রকার: $fileName';
  }

  @override
  String get noGigContextForRating =>
      'রেটিং এর জন্য কোনো গিগ প্রসঙ্গ পাওয়া যায়নি';

  @override
  String get confirmed => 'নিশ্চিত!';

  @override
  String failedToUpdateLikeWithError(String error) {
    return 'Fai এর মত আপডেট করতে পরিচালিত হয়েছে: $error';
  }

  @override
  String failedToUpdateBookmarkWithError(String error) {
    return 'Fai বুকমার্ক আপডেট করতে পরিচালিত: $error';
  }

  @override
  String failedToPostCommentWithError(String error) {
    return 'Faiকে পোস্ট মন্তব্যের দিকে পরিচালিত করেছে: $error';
  }

  @override
  String failedToUpdateCommentWithError(String error) {
    return 'Fai মন্তব্য আপডেট করার জন্য নেতৃত্ব দিয়েছে: $error';
  }

  @override
  String failedToDeleteCommentWithError(String error) {
    return 'Fai মন্তব্য মুছে দিয়েছে: $error';
  }

  @override
  String get videoReportedThanks => 'ভিডিও রিপোর্ট করা হয়েছে। ধন্যবাদ';

  @override
  String get commentReportedThanks => 'মন্তব্য রিপোর্ট করা হয়েছে. ধন্যবাদ';

  @override
  String failedToFollowWithError(String error) {
    return 'Fai অনুসরণ করতে পরিচালিত: $error';
  }

  @override
  String failedToUnfollowWithError(String error) {
    return 'Faiঅনুসরণ ত্যাগ করতে পরিচালিত: $error';
  }

  @override
  String get errorNoImagePath => 'ত্রুটি: কোনো চিত্রের পথ নেই৷';

  @override
  String get addHashtagsLabel => 'হ্যাশট্যাগ যোগ করুন';

  @override
  String get allReviews => 'সমস্ত রিভিউ';

  @override
  String get deleteAccountCleanupBody =>
      'আপনার profile, পোস্ট, রিভিউ, messages, এবং সংরক্ষিত অ্যাক্টিভিটি অতিরিক্ত সময়ের পরে সরিয়ে দেওয়া হবে।';

  @override
  String get deleteAccountCleanupTitle => 'কি মুছে যায়';

  @override
  String get deleteAccountConfirmationMessage =>
      'এটি 30-দিনের গ্রেস পিরিয়ডের পরে অ্যাকাউন্ট মুছে ফেলার সময়সূচী করে। আপনি তার আগে বাতিল করতে পারেন.';

  @override
  String get deleteAccountGracePeriodBody =>
      'পরবর্তী 30 দিনের জন্য, আপনি যদি আবার সাইন ইন করেন এবং মুছে ফেলা বাতিল করেন তবে আপনার অ্যাকাউন্ট পুনরুদ্ধার করা যেতে পারে।';

  @override
  String get deleteAccountGracePeriodTitle => '30 দিনের গ্রেস পিরিয়ড';

  @override
  String get deleteAccountNewAccountBody =>
      'মুছে ফেলার পরে, আপনি একই ফোন নম্বর দিয়ে একটি নতুন ViHi অ্যাকাউন্ট তৈরি করতে পারেন৷';

  @override
  String get deleteAccountNewAccountTitle => 'আবার শুরু হচ্ছে';

  @override
  String get deleteAccountScheduling => 'সময়সূচী মুছে ফেলা হচ্ছে...';

  @override
  String get deleteAccountSignInAgain =>
      'আপনার অ্যাকাউন্ট মুছে ফেলার জন্য আবার সাইন ইন করুন.';

  @override
  String get deleteAccountStartError =>
      'অ্যাকাউন্ট মোছা শুরু করতে অক্ষম। আবার চেষ্টা করুন.';

  @override
  String get deleteAccountWarningBody =>
      'এই ক্রিয়াটি গ্রেস পিরিয়ডের পরে আপনার অ্যাকাউন্ট মুছে ফেলবে। এটি সম্পূর্ণ হওয়ার আগে আপনি মুছে ফেলা বাতিল করতে পারেন।';

  @override
  String get deleteAccountWarningTitle => 'আপনি মুছে ফেলার আগে';

  @override
  String get descriptionLabel => 'বর্ণনা';

  @override
  String descriptionMaxLengthError(int maxLength) {
    return 'বর্ণনা অবশ্যই $maxLength অক্ষর বা তার কম হতে হবে।';
  }

  @override
  String get editGigPost => 'গিগ সম্পাদনা করুন';

  @override
  String get estimatedDurationLabel => 'আনুমানিক সময়কাল';

  @override
  String get generatedWithAi => 'AI দিয়ে তৈরি';

  @override
  String get gigCurrencyCodeInvalid => 'এই গিগ এর জন্য একটি মুদ্রা চয়ন করুন৷';

  @override
  String get gigEstimatedAmountInvalid =>
      'এই গিগ এর জন্য একটি বৈধ আনুমানিক পরিমাণ লিখুন৷';

  @override
  String gigEstimatedDurationMaxLengthError(int maxLength) {
    return 'আনুমানিক সময়কাল অবশ্যই $maxLength অক্ষর বা তার কম হতে হবে।';
  }

  @override
  String get gigTitleLabel => 'গিগ শিরোনাম';

  @override
  String gigTitleMaxLengthError(int maxLength) {
    return 'গিগ শিরোনাম অবশ্যই $maxLength অক্ষর বা তার কম হতে হবে।';
  }

  @override
  String get gigTypeLabel => 'গিগ প্রকার';

  @override
  String get gigTypeRequired => 'একটি গিগ প্রকার চয়ন করুন৷';

  @override
  String get eventCategoryLabel => 'বিভাগ';

  @override
  String get eventCategoryMakeup => 'মেকআপ';

  @override
  String get eventCategoryDecor => 'ডেকর';

  @override
  String get eventCategoryRequired =>
      'আপনার ইভেন্টের জন্য একটি বিভাগ বেছে নিন।';

  @override
  String get eventTypeLabel => 'ইভেন্টের ধরন';

  @override
  String get eventTypeHint => 'যেমন বিয়ে, জন্মদিন, রিসেপশন';

  @override
  String get eventDateLabel => 'ইভেন্টের তারিখ';

  @override
  String get eventDateHint => 'একটি তারিখ বেছে নিন';

  @override
  String get eventDateRequired => 'আপনার ইভেন্টের তারিখ বেছে নিন।';

  @override
  String get budgetRangeLabel => 'বাজেটের পরিসর';

  @override
  String get budgetMinHint => 'সর্বনিম্ন';

  @override
  String get budgetMaxHint => 'সর্বোচ্চ';

  @override
  String get budgetMinInvalid => '০ এর বেশি একটি বৈধ সর্বনিম্ন বাজেট লিখুন।';

  @override
  String get budgetMaxInvalid =>
      'সর্বোচ্চ বাজেট সর্বনিম্নের সমান বা তার বেশি হতে হবে।';

  @override
  String hashtagMaxCountError(int maxCount) {
    return '$maxCount হ্যাশট্যাগ পর্যন্ত যোগ করুন।';
  }

  @override
  String hashtagMaxLengthError(int maxLength) {
    return 'প্রতিটি হ্যাশট্যাগ অবশ্যই $maxLength অক্ষর বা তার কম হতে হবে।';
  }

  @override
  String get highPriority => 'উচ্চ অগ্রাধিকার';

  @override
  String get hybrid => 'হাইব্রিড';

  @override
  String get newGigPost => 'নতুন গিগ';

  @override
  String get onsite => 'অন-সাইটে';

  @override
  String phoneEnterDigitRange(int minLength, int maxLength) {
    return '$minLength-$maxLength সংখ্যাগুলি লিখুন৷';
  }

  @override
  String phoneEnterDigits(int count) {
    return '$count সংখ্যা লিখুন';
  }

  @override
  String get phoneEnterMobileNumber => 'আপনার মোবাইল নম্বর লিখুন';

  @override
  String get pleaseAddGigTitle => 'অনুগ্রহ করে একটি গিগ শিরোনাম যোগ করুন।';

  @override
  String postDurationOverLimit(String duration) {
    return 'এই পোস্ট সময়সীমার বেশি $duration।';
  }

  @override
  String get profileNoGigsDoneSubtitle => 'সম্পন্ন কাজ এখানে দেখা যাবে।';

  @override
  String get profileNoGigsDoneTitle => 'গিগ এখনও সম্পূর্ণ হয়নি';

  @override
  String get profileNoGigsPostedSubtitle =>
      'আপনার পোস্ট করা গিগ এখানে দেখা যাবে।';

  @override
  String get profileNoGigsPostedTitle => 'এখনও কোনো গিগ পোস্ট হয়নি';

  @override
  String get profileNoSavedVideosSubtitle =>
      'আপনার সংরক্ষণ করা ভিডিওগুলি এখানে প্রদর্শিত হবে৷';

  @override
  String get profileNoSavedVideosTitle => 'এখনও কোনো সংরক্ষিত ভিডিও নেই';

  @override
  String get profileNoVideosSubtitle => 'এই profile-এর পোস্ট এখানে দেখা যাবে।';

  @override
  String get profileNoVideosTitle => 'এখনও কোন ভিডিও নেই';

  @override
  String get ratingSummaryLoadError => 'রেটিং সারাংশ লোড করতে অক্ষম৷';

  @override
  String get recordOwnNarration => 'আপনার নিজের বর্ণনা রেকর্ড করুন';

  @override
  String get regular => 'নিয়মিত';

  @override
  String get reviewDeleteFailed => 'রিভিউ মুছে ফেলা যায়নি৷ আবার চেষ্টা করুন.';

  @override
  String get reviewDeleteMessage => 'এই রিভিউ স্থায়ীভাবে মুছে ফেলা হবে।';

  @override
  String get signOut => 'সাইন আউট করুন';

  @override
  String get signingOut => 'সাইন আউট হচ্ছে...';

  @override
  String get thisPost => 'এই পোস্ট';

  @override
  String get thisPostUpdate => 'এই পোস্ট আপডেট';

  @override
  String usingLocation(String label) {
    return '$label ব্যবহার করে';
  }

  @override
  String locationDetectAreaForContext(String contextLabel) {
    return 'আমাদের $contextLabel এর জন্য একটি এলাকা সনাক্ত করতে হবে।';
  }

  @override
  String get locatingYourArea => 'আপনার এলাকা সনাক্ত করা হচ্ছে...';

  @override
  String get addLocation => 'অবস্থান যোগ করুন';

  @override
  String get detectedAreaOldHelper =>
      'সনাক্ত এলাকা একটু পুরানো. আপনি এটি রাখতে পারেন বা মানচিত্রে এটি পরিমার্জন করতে পারেন৷';

  @override
  String get locationBroadHelper =>
      'অবস্থান বিস্তৃত হতে পারে. আপনি এই অঞ্চলটি রাখতে পারেন বা মানচিত্রে এটি পরিমার্জন করতে পারেন৷';

  @override
  String get detectedAreaLabel => 'সনাক্ত এলাকা';

  @override
  String get detectedAreaOldTitle => 'সনাক্ত এলাকা একটু পুরানো';

  @override
  String get locationMayBeBroadTitle => 'অবস্থান বিস্তৃত হতে পারে';

  @override
  String detectedAreaOldMessage(String label) {
    return 'আমরা $label খুঁজে পেয়েছি, কিন্তু অবস্থান সংশোধন একটু পুরানো। আপনি এটি রাখতে পারেন বা মানচিত্রে এটি পরিমার্জন করতে পারেন৷';
  }

  @override
  String approximateRadius(String radius) {
    return 'প্রায় $radius ব্যাসার্ধ';
  }

  @override
  String locationMayBeBroadMessage(String label) {
    return 'আমরা $label সনাক্ত করেছি, কিন্তু অবস্থানটি এখনও একটু বিস্তৃত। আপনি এই অঞ্চলটি রাখতে পারেন বা মানচিত্রে এটি পরিমার্জন করতে পারেন৷';
  }

  @override
  String get approximateLocationWarning =>
      'আপনার ফোন বর্তমানে আনুমানিক অবস্থান ভাগ করছে, তাই এই এলাকাটি স্বাভাবিকের থেকে আরও প্রশস্ত হতে পারে৷';

  @override
  String bestQuoteAmount(String amount) {
    return 'সেরা কোট: $amount';
  }

  @override
  String completedGigsCount(int count) {
    return '$count গিগ সম্পন্ন হয়েছে৷';
  }

  @override
  String get uploadFailed => 'আপলোড ব্যর্থ হয়েছে';

  @override
  String get confirmContinueMessage => 'আপনি কি চালিয়ে যেতে চান?';

  @override
  String get notNow => 'এখন না';

  @override
  String get cancelGigQuestion => 'কেন আপনি এই গিগ বাতিল করছেন?';

  @override
  String get keepGig => 'গিগ রাখুন';

  @override
  String get cancelGigOtherReason => 'অন্য কারণ';

  @override
  String get cancelGigReasonResolved =>
      'সমস্যা সমাধান করা হয়েছে / গিগ আর প্রয়োজন নেই';

  @override
  String get cancelGigReasonProviderElsewhere =>
      'অন্য কোথাও একটি পরিষেবা প্রদানকারী পাওয়া গেছে';

  @override
  String get cancelGigReasonProviderNotResponding =>
      'প্রদানকারী সাড়া দিচ্ছে না';

  @override
  String get cancelGigReasonProviderLate => 'প্রদানকারী বিলম্বিত / বিলম্বিত';

  @override
  String get cancelGigReasonPlansChanged => 'পরিকল্পনায় পরিবর্তন';

  @override
  String get cancelGigReasonBudgetIssue => 'দাম বা বাজেট সমস্যা';

  @override
  String get discardRecordingMessage =>
      'আপনার বর্তমান রেকর্ডিং মুছে ফেলা হবে এবং পাঠানো হবে না.';

  @override
  String gigOfferReceivedMessage(String gigTitle, String budget) {
    return 'আপনি \"$gigTitle\" এর জন্য একটি গিগ অফার পেয়েছেন।\nবাজেট: $budget\n\nআপনি এই প্রস্তাব গ্রহণ করতে চান?';
  }

  @override
  String get exitEditorProcessingMessage =>
      'প্রক্রিয়াকরণ চলছে। আপনি এখন চলে গেলে, রপ্তানি বন্ধ হয়ে যাবে এবং পরিবর্তন বাতিল করা হবে।';

  @override
  String get exitEditorDiscardMessage =>
      'আপনি এখন ছেড়ে গেলে, আপনার সম্পাদক পরিবর্তন বাতিল করা হবে।';

  @override
  String videoTooLongMessage(int seconds) {
    return 'আপনার ভিডিও $seconds সেকেন্ডের চেয়ে দীর্ঘ৷ চালিয়ে যেতে দয়া করে এটি ছাঁটাই করুন।';
  }

  @override
  String get videoEditorDragHandlesSubtitle =>
      'টাইমলাইনে হ্যান্ডলগুলি টেনে আনুন';

  @override
  String get textStylePresetNone => 'কোনোটিই নয়';

  @override
  String get textStylePresetHardShadow => 'কঠিন ছায়া';

  @override
  String get textStylePresetNeon => 'নিয়ন';

  @override
  String get textStylePresetShimmer => 'শিমার';

  @override
  String get textStylePresetHalo => 'হ্যালো';

  @override
  String get textStylePresetBlockOffset => 'ব্লক অফসেট';

  @override
  String get filterPresetNone => 'কোনোটিই নয়';

  @override
  String get filterPresetVintage => 'ভিন্টেজ';

  @override
  String get filterPresetBlackAndWhite => 'B&W';

  @override
  String get filterPresetVivid => 'উজ্জ্বল';

  @override
  String get filterPresetWarm => 'ওয়ার্ম';

  @override
  String get filterPresetCool => 'কুল';

  @override
  String get splashHeroTitle => 'একটি টাস্ক আছে?\nএকটি ভিডিও শ্যুট করুন';

  @override
  String get splashStartupSlowTitle => 'ViHi শুরু হতে খুব বেশি সময় নিচ্ছে৷';

  @override
  String get splashStartupSlowMessage =>
      'আপনার ইন্টারনেট সংযোগ পরীক্ষা করুন এবং আবার চেষ্টা করুন. যদি এটি এখনও আটকে যায়, অ্যাপটি বন্ধ করে আবার খুলুন।';

  @override
  String get closeApp => 'অ্যাপ বন্ধ করুন';

  @override
  String get loading => 'লোড হচ্ছে';

  @override
  String get chatUploadStartFailed =>
      'আপলোড শুরু করা যায়নি। অনুগ্রহ করে অ্যাপটি খোলা রাখুন এবং আবার চেষ্টা করুন।';

  @override
  String get chooseDocument => 'নথি নির্বাচন করুন';

  @override
  String get chooseFromFiles => 'ফাইল থেকে চয়ন করুন';

  @override
  String get choosePhotoOrVideo => 'ছবি বা ভিডিও বেছে নিন';

  @override
  String get messageSendFailed => 'Message পাঠাতে ব্যর্থ হয়েছে৷';

  @override
  String get gigContextUnavailable => 'গিগ প্রসঙ্গ অনুপলব্ধ৷';

  @override
  String get startConversation => 'একটি কথোপকথন শুরু করুন';

  @override
  String get unreadMessages => 'অপঠিত messages৷';

  @override
  String sendingMediaProgress(int current, int total) {
    return '$total এর $current পাঠানো হচ্ছে';
  }

  @override
  String get quickChatTitle => 'দ্রুত চ্যাট';

  @override
  String get quickChatReachedLocation => 'আমি লোকেশনে পৌঁছে গেছি';

  @override
  String get quickChatWhenShouldArrive => 'আমার কখন পৌঁছানো উচিত?';

  @override
  String get quickChatShareExactAddress => 'সঠিক ঠিকানা শেয়ার করুন';

  @override
  String get quickChatCanYouFixSink => 'আপনি কি আমার সিঙ্ক ঠিক করতে পারেন?';

  @override
  String get quickChatCanYouComeTomorrow => 'কাল আসতে পারবে?';

  @override
  String get quickChatSimilarWorkBefore => 'আপনি কি আগে অনুরূপ কাজ করেছেন?';

  @override
  String get sendCurrentLocation => 'বর্তমান অবস্থান পাঠান';

  @override
  String get scheduleTiming => 'সময় নির্ধারণ করুন';

  @override
  String get gigInProgress => 'গিগ চলছে';

  @override
  String get gigStartPending => 'গিগ শুরু মুলতুবি৷';

  @override
  String get chatBannerDetailsUnavailable => 'বিবরণ অনুপলব্ধ';

  @override
  String get view => 'দেখুন';

  @override
  String get connectionRequestMessage =>
      'আপনি এবং এই ব্যবহারকারী প্ল্যাটফর্মে কোনো সক্রিয় গিগ এর মাধ্যমে সংযুক্ত নন।';

  @override
  String get allow => 'অনুমতি দিন';

  @override
  String get scheduledArrival => 'নির্ধারিত আগমন';

  @override
  String get yesConfirm => 'হ্যাঁ, নিশ্চিত করুন';

  @override
  String get changeTime => 'সময় পরিবর্তন করুন';

  @override
  String get selectDateTime => 'তারিখ এবং সময় নির্বাচন করুন';

  @override
  String get scheduleDialogSubtitle =>
      'গিগ এর জন্য একটি উপযুক্ত সময় এবং তারিখ বেছে নিন';

  @override
  String get date => 'তারিখ';

  @override
  String get time => 'সময়';

  @override
  String get setScheduleAction => 'সেট';

  @override
  String get openCamera => 'ক্যামেরা খুলুন';

  @override
  String get location => 'অবস্থান';

  @override
  String get file => 'ফাইল';

  @override
  String get couldNotLoadConversations => 'কথোপকথন লোড করা যায়নি';

  @override
  String get gigCreatedSuccessfully => 'অনুরোধ সফলভাবে পোস্ট করা হয়েছে।';

  @override
  String get gigCreationRetryFailed =>
      'গিগ তৈরির পুনরায় চেষ্টা করতে ব্যর্থ হয়েছে৷';

  @override
  String get unableToLoadSharedVideos => 'আরও শেয়ার করা ভিডিও লোড করতে অক্ষম৷';

  @override
  String get sharedListSyncFailed => 'ভাগ করা তালিকা সিঙ্ক ব্যর্থ হয়েছে৷';

  @override
  String get trendingHashtags => 'ট্রেন্ডিং হ্যাশট্যাগ';

  @override
  String get trendingSearches => 'প্রবণতা অনুসন্ধান';

  @override
  String get tryDifferentSearchTerm => 'একটি ভিন্ন অনুসন্ধান শব্দ চেষ্টা করুন.';

  @override
  String get useDeviceLocation => 'আপনার ডিভাইস অবস্থান ব্যবহার করুন';

  @override
  String get noNearbyPlacesFound => 'আশেপাশের কোনো জায়গা পাওয়া যায়নি';

  @override
  String get tryMovingMapOrSearchArea =>
      'মানচিত্র সরানোর চেষ্টা করুন বা একটি ভিন্ন এলাকা অনুসন্ধান করুন৷';

  @override
  String get selected => 'নির্বাচিত';

  @override
  String get googleMapsNotConfigured => 'Google Maps কনফিগার করা নেই।';

  @override
  String get googleMapsConfigInstructions =>
      'Add a Google Maps API key and rebuild the app.\n\nAndroid: set GOOGLE_MAPS_ANDROID_API_KEY in .env or android/local.properties.\niOS: set GOOGLE_MAPS_IOS_API_KEY in .env or ios/Flutter/Secrets.xcconfig.';

  @override
  String get musicLibraryTitle => 'মিউজিক লাইব্রেরি';

  @override
  String get useAction => 'ব্যবহার করুন';

  @override
  String get mediaPickerNoAlbumsMessage =>
      'আপনার ডিভাইস থেকে অ্যালবাম এখানে প্রদর্শিত হবে.';

  @override
  String get textTool => 'পাঠ্য';

  @override
  String get editTool => 'সম্পাদনা করুন';

  @override
  String get audioTool => 'অডিও';

  @override
  String get filterTool => 'ফিল্টার';

  @override
  String get addClipsTool => 'ক্লিপ যোগ করুন';

  @override
  String get close => 'বন্ধ';

  @override
  String get quoteSentTitle => 'আপনার কোট পাঠানো হয়েছে!';

  @override
  String quoteSentMessage(String amount, String recipientName) {
    return 'এই গিগ এর জন্য আপনার $amount-এর কোট $recipientName পাঠানো হয়েছে৷';
  }

  @override
  String get seePost => 'পোস্ট দেখুন';

  @override
  String get confirmYourQuote => 'আপনার কোট নিশ্চিত করুন';

  @override
  String get quoteConfirmPrefix =>
      'আপনি কি নিশ্চিত যে আপনি একটি কোট জমা দিতে চান৷';

  @override
  String get quoteConfirmSuffix => 'এই গিগ জন্য?';

  @override
  String get whatHappensNext => 'এরপর কি হবে?';

  @override
  String get reportReviewStep => 'আমাদের দল রিভিউ আপনার প্রতিবেদন';

  @override
  String get reportActionStep => 'প্রয়োজনে ব্যবস্থা নেওয়া হয়';

  @override
  String get linkNotFound => 'লিঙ্ক পাওয়া যায়নি';

  @override
  String get reviewSubmittedTitle => 'রিভিউ জমা দেওয়া হয়েছে!';

  @override
  String get reviewSubmittedMessage =>
      'আপনার প্রতিক্রিয়া জন্য ধন্যবাদ. এটি অন্যদের আরও ভাল চয়ন করতে সাহায্য করে।';

  @override
  String get submittedStatus => 'জমা দেওয়া হয়েছে';

  @override
  String get noPeopleFound => 'কোনো মানুষ পাওয়া যায়নি';

  @override
  String get tryDifferentNameOrUsername =>
      'একটি ভিন্ন নাম বা ব্যবহারকারীর নাম চেষ্টা করুন.';

  @override
  String get accountDeletionPendingTitle => 'অ্যাকাউন্ট মুছে ফেলা মুলতুবি আছে';

  @override
  String accountDeletionPendingMessage(String date) {
    return 'আপনার অ্যাকাউন্ট $date-এ স্থায়ীভাবে মুছে ফেলার জন্য নির্ধারিত হয়েছে। এই গ্রেস পিরিয়ডে স্বাভাবিক অ্যাপ অ্যাক্সেস পজ করা হয়েছে।';
  }

  @override
  String get noBlockedAccounts => 'কোনো ব্লক করা অ্যাকাউন্ট নেই';

  @override
  String get noBlockedAccountsMessage =>
      'আপনার ব্লক করা অ্যাকাউন্টগুলি এখানে দেখানো হবে।';

  @override
  String get viewDetails => 'বিস্তারিত দেখুন';

  @override
  String get quotesPlacedEmptyMessage =>
      'আপনি এখনও কোনো কোট রাখেননি৷ গিগ এক্সপ্লোর করুন এবং উদ্ধৃতি শুরু করুন!';

  @override
  String chatWithUser(String userName) {
    return 'চ্যাট এর সাথে $userName';
  }

  @override
  String ratingsReviewsSummary(int totalRatings, int totalReviews) {
    return '$totalRatings রেটিং এবং $totalReviews রিভিউ এর উপর ভিত্তি করে';
  }

  @override
  String get changeUsername => 'ব্যবহারকারীর নাম পরিবর্তন করুন';

  @override
  String get usernameChangeLimitMessage =>
      'আপনি প্রতি 30 দিনে একবার আপনার ব্যবহারকারীর নাম পরিবর্তন করতে পারেন।';

  @override
  String nextUsernameChangeAllowed(String date) {
    return 'পরবর্তী পরিবর্তন অনুমোদিত: $date';
  }

  @override
  String get profileNotFound => 'Profile পাওয়া যায়নি';

  @override
  String get quotesReceived => 'কোট প্রাপ্ত';

  @override
  String get quotesPlaced => 'কোট স্থাপন করা হয়েছে';

  @override
  String get noReceivedQuotesYet => 'এখনও কোট প্রাপ্ত হয়নি৷';

  @override
  String get quotesFromProfessionalsMessage =>
      'পেশাদারদের থেকে কোট যখন তারা আসবে তখন এখানে দেখাবে৷';

  @override
  String get unableToLoadGig => 'গিগ লোড করতে অক্ষম৷';

  @override
  String get sortByNewest => 'অনুসারে সাজান: নতুন';

  @override
  String get noActiveQuotesYet => 'এখনও কোন সক্রিয় কোট';

  @override
  String get couldNotOpenEditor =>
      'সম্পাদক খুলতে পারেনি. আবার একটি ভিডিও চয়ন করুন.';

  @override
  String get couldNotOpenPostDetails =>
      'পোস্ট বিস্তারিত খোলা যায়নি। আবার চেষ্টা করুন.';

  @override
  String reportReviewSubtitle(String reviewerName) {
    return '$reviewerName এর রিভিউ সম্পর্কে কী ভুল মনে হচ্ছে তা আমাদের বলুন৷';
  }

  @override
  String get addCommentHint => 'একটি মন্তব্য যোগ করুন...';

  @override
  String get startConversationFirstComment =>
      'প্রথম মন্তব্য রেখে কথোপকথন শুরু করুন।';

  @override
  String get videoPlayerNoVideosTitle => 'এখনও কোন ভিডিও নেই';

  @override
  String get videoPlayerNoVideosMessage =>
      'পরে আবার চেক করুন বা লোকেদের তাদের পোস্ট দেখতে অনুসরণ করুন।';

  @override
  String get videoPlayerFeedLoadErrorTitle => 'feed লোড করা যায়নি';

  @override
  String get findingMoreVideos => 'আরও ভিডিও খোঁজা হচ্ছে...';

  @override
  String postingToUser(String username) {
    return '@$username-এ পোস্ট করা হচ্ছে';
  }

  @override
  String get replaceVideo => 'video প্রতিস্থাপন করুন';

  @override
  String get trimBeforeAddingClip =>
      'অন্য ক্লিপ যোগ করার আগে 60s এ ট্রিম করুন।';

  @override
  String get videoLimitReachedAddClip =>
      'আপনি 60s সীমাতে পৌঁছেছেন৷ অন্য ক্লিপ যোগ করতে ট্রিম বা মুছুন।';

  @override
  String get editClips => 'ক্লিপ সম্পাদনা করুন';

  @override
  String get exploreAudio => 'অডিও অন্বেষণ';

  @override
  String get tapToBrowse => 'ব্রাউজ করতে আলতো চাপুন';

  @override
  String get swipeUpToEdit => 'সম্পাদনা করতে উপরে সোয়াইপ করুন';

  @override
  String get timelineTrimHint =>
      'ট্রিম করতে একটি ট্র্যাকে আলতো চাপুন৷ জুম করতে চিমটি করুন।';

  @override
  String get editorTooltipPlay => 'চালান';

  @override
  String get editorTooltipPause => 'বিরতি';

  @override
  String get editorTooltipUndo => 'পূর্বাবস্থায় ফেরান';

  @override
  String get editorTooltipRedo => 'আবার করুন';

  @override
  String get editorTooltipClose => 'এডিটর বন্ধ করুন';

  @override
  String get editorTooltipCollapse => 'প্রিভিউ ছোট করুন';

  @override
  String get editorTooltipExport => 'ভিডিও এক্সপোর্ট করুন';

  @override
  String get editorTooltipDelete => 'মুছুন';

  @override
  String get voiceoverTool => 'ভয়েসওভার';

  @override
  String get dragToReorder => 'পুনরায় সাজাতে টেনে আনুন';

  @override
  String get addVoiceover => 'voiceover যোগ করুন';

  @override
  String get addText => 'পাঠ্য যোগ করুন';

  @override
  String get noVideo => 'video নেই';

  @override
  String get filtersTool => 'ফিল্টার';

  @override
  String get browseRoyaltyFreeTracks =>
      'রয়্যালটি-মুক্ত ট্র্যাকগুলি ব্রাউজ করুন৷';

  @override
  String get recordVoiceover => 'voiceover রেকর্ড করুন';

  @override
  String get pickFromDeviceGallery => 'ডিভাইস গ্যালারি থেকে চয়ন করুন';

  @override
  String get redo => 'আবার করুন';

  @override
  String get useRecording => 'রেকর্ডিং ব্যবহার করুন';

  @override
  String get adjust => 'সামঞ্জস্য করুন';

  @override
  String get brightness => 'উজ্জ্বলতা';

  @override
  String get contrast => 'বৈপরীত্য';

  @override
  String get addTool => 'যোগ করুন';

  @override
  String get stickersTool => 'স্টিকার';

  @override
  String get reorderTool => 'পুনরায় সাজান';

  @override
  String get captionsTool => 'ক্যাপশন';

  @override
  String get drawTool => 'আঁকা';

  @override
  String get adjustTool => 'সামঞ্জস্য করুন';

  @override
  String get linksTool => 'লিঙ্ক';

  @override
  String get delete => 'মুছে দিন';

  @override
  String get cropTool => 'ফসল';

  @override
  String get splitTool => 'বিভক্ত';

  @override
  String get replaceTool => 'প্রতিস্থাপন করুন';

  @override
  String get currentLocationSection => 'বর্তমান অবস্থান';

  @override
  String get defaultAddress => 'ডিফল্ট ঠিকানা';

  @override
  String get workRadiusSection => 'কাজের ব্যাসার্ধ';

  @override
  String get savedAddressesSection => 'সংরক্ষিত ঠিকানা';

  @override
  String get addNew => 'নতুন যোগ করুন';

  @override
  String get work => 'কাজ';

  @override
  String get accountSetupTitle => 'আপনার অ্যাকাউন্ট সেট আপ করুন';

  @override
  String get accountSetupSubtitle =>
      'আর মাত্র কয়েকটি তথ্য, যাতে লোকেরা বুঝতে পারে তারা কার সঙ্গে কথা বলছে।';

  @override
  String get accountSetupDisplayNameLabel => 'প্রদর্শিত নাম';

  @override
  String get accountSetupDisplayNameHint => 'আপনার নাম';

  @override
  String get accountSetupDisplayNameHelper =>
      'এটি আপনার profile-এ দেখা যাবে। পরে আপনি এটি বদলাতে পারবেন।';

  @override
  String get accountSetupBirthdayLabel => 'জন্মদিন';

  @override
  String get accountSetupBirthdayHelper =>
      'আপনি অ্যাপ ব্যবহার করার মতো বয়সী কি না তা নিশ্চিত করতে ViHi এটি ব্যবহার করে।';

  @override
  String get accountSetupDisplayNameError =>
      'অনুগ্রহ করে আপনার প্রদর্শিত নাম লিখুন।';

  @override
  String get accountSetupUsernameError =>
      'ব্যবহারকারীর নাম তৈরি করা যায়নি। অনুগ্রহ করে আবার চেষ্টা করুন।';

  @override
  String get firstUseChoiceTitle => 'ViHi প্রতিদিনের সাহায্য সহজ করে';

  @override
  String get firstUseChoiceSubtitle =>
      'আপনার যে কাজটি করানো দরকার তার ছোট ভিডিও পোস্ট করুন, অথবা কাছাকাছি যে কাজ করতে পারেন তা দেখুন।';

  @override
  String get firstUseGetHelpTitle => 'গিগ পোস্ট করুন';

  @override
  String get firstUseGetHelpBody =>
      'আপনার যে কাজটি করানো দরকার তা ছোট ভিডিওতে দেখান। কাছাকাছি প্রো অফার পাঠাতে পারবেন।';

  @override
  String get firstUseFindWorkTitle => 'কাছাকাছি কাজ খুঁজুন';

  @override
  String get firstUseFindWorkBody =>
      'কাছাকাছি ভিডিও tasks দেখুন, কোট পাঠান, এবং কাজ পান।';

  @override
  String get firstUseServiceAcRepair => 'AC মেরামত';

  @override
  String get firstUseServiceHomeCleaning => 'ঘর পরিষ্কার';

  @override
  String get firstUseServiceWaterPurifier => 'ওয়াটার পিউরিফায়ার';

  @override
  String get firstUseClientIntroTitle =>
      'আপনার যে কাজটি করানো দরকার তা দেখান। দ্রুত অফার পান।';

  @override
  String get firstUseClientIntroBody =>
      'একটি ছোট ভিডিও রেকর্ড বা আপলোড করুন, যাতে কাছাকাছি প্রো task বুঝে পরিষ্কারভাবে উত্তর দিতে পারেন।';

  @override
  String get firstUseClientInfoTitle => 'এর পরে কী হবে';

  @override
  String get firstUseClientInfoBody =>
      'পোস্ট করার আগে অবস্থান, জরুরি প্রয়োজন এবং বাজেটের মতো তথ্য যোগ করতে আমরা সাহায্য করব।';

  @override
  String get firstUseClientCta => 'আমাকে অ্যাপটি দেখান';

  @override
  String get firstUseProIntroTitle => 'কাছাকাছি যে কাজ করতে পারেন তা খুঁজুন';

  @override
  String get firstUseProIntroBody =>
      'স্থানীয় ভিডিও অনুরোধ দেখুন, পরিষ্কার কোট পাঠান, এবং যাদের সাহায্য দরকার তাদের সঙ্গে চ্যাট করুন।';

  @override
  String get firstUseProTrustTitle => 'দ্রুত কাজ পেতে আস্থা তৈরি করুন';

  @override
  String get firstUseProTrustBody =>
      'আপনার profile সম্পূর্ণ করুন এবং পরে কাজের ভিডিও যোগ করুন, যাতে মানুষ আপনাকে বেছে নিতে পারে।';

  @override
  String get firstUseProCta => 'অনুরোধ দেখুন';

  @override
  String get acceptedChatSafetyTitle => 'কাজ শুরু হওয়ার আগে';

  @override
  String get acceptedChatSafetyClientStep1Title =>
      'আপনি যাকে নিয়েছেন তাকে যাচাই করুন';

  @override
  String get acceptedChatSafetyClientStep1Body =>
      'কাজ শুরু হওয়ার আগে প্রো profile, কোট এবং চ্যাট বিবরণ রিভিউ করুন।';

  @override
  String get acceptedChatSafetyClientStep2Title => 'কাজ শেষ হলে পেমেন্ট করুন';

  @override
  String get acceptedChatSafetyClientStep2Body =>
      'কাজ সম্পূর্ণ হয়ে আপনি সন্তুষ্ট হওয়ার পরেই টাকা পাঠান।';

  @override
  String get acceptedChatSafetyClientStep3Title =>
      'সন্তুষ্ট হলে তবেই পেমেন্ট করুন';

  @override
  String get acceptedChatSafetyClientStep3Body =>
      'কখনও অগ্রিম দেবেন না। কাজ শেষ ও পেমেন্টের পরেই আপনার কমপ্লিশন কোড জানান।';

  @override
  String get acceptedChatSafetyProStep1Title => 'কাজের বিস্তারিত নিশ্চিত করুন';

  @override
  String get acceptedChatSafetyProStep1Body =>
      'শুরু করার আগে চ্যাট-এ সময়, জায়গা, কাজের পরিধি এবং দাম নিশ্চিত করুন।';

  @override
  String get acceptedChatSafetyProStep2Title => 'আগে কাজ সম্পূর্ণ করুন';

  @override
  String get acceptedChatSafetyProStep2Body =>
      'কাজ শেষ হওয়ার পরেই সম্পূর্ণ হওয়ার নিশ্চিতকরণ চান।';

  @override
  String get acceptedChatSafetyProStep3Title => 'সবকিছু ViHi-তেই রাখুন';

  @override
  String get acceptedChatSafetyProStep3Body =>
      'দুই পক্ষ যেন কাজটি পরিষ্কারভাবে ট্র্যাক করতে পারে, সে জন্য ViHi চ্যাট ব্যবহার করুন।';

  @override
  String get acceptedChatSafetyGotIt => 'বুঝেছি';

  @override
  String get createPostHelpMeChoose => 'আমাকে বেছে নিতে সাহায্য করুন';

  @override
  String get createPostHelpTitle => 'আমি কোনটি বেছে নেব?';

  @override
  String get createPostHelpShareVideoTitle => 'ভিডিও শেয়ার করুন';

  @override
  String get createPostHelpShareVideoBody =>
      'আপডেট, কাজের নমুনা, টিপস বা সাধারণ ভিডিওর জন্য এটি ব্যবহার করুন। মানুষ দেখতে, লাইক, কমেন্ট এবং শেয়ার করতে পারবে।';

  @override
  String get createPostHelpShareVideoExamples =>
      'একটি ছোট repair tip, কাজের sample, আগে-পরে ভিডিও, বা নিয়মিত update।';

  @override
  String get createPostHelpRequestHelpTitle => 'task পোস্ট করুন';

  @override
  String get createPostHelpRequestHelpBody =>
      'যখন কোনো কাজ করানো দরকার, তখন এটি ব্যবহার করুন। কাছাকাছি প্রো অফার পাঠাতে পারেন, আপনার সঙ্গে চ্যাট করতে পারেন, এবং আপনি কাকে নিয়োগ করবেন তা বেছে নিতে পারেন।';

  @override
  String get createPostHelpRequestHelpExamples =>
      'AC ঠান্ডা করছে না, ট্যাপ leak করছে, ঘর cleaning, furniture assembly, বা আপনার করাতে চাওয়া যেকোনো কাজ।';

  @override
  String get createPostHelpExamplesLabel => 'উদাহরণ';

  @override
  String get firstUseFeedClientNudgeTitle => 'task পোস্ট করতে প্রস্তুত?';

  @override
  String get firstUseFeedClientNudgeBody =>
      'ছোট ভিডিও task পোস্ট করতে প্লাসে ট্যাপ করুন। কাছাকাছি প্রো অফার পাঠাতে পারেন।';

  @override
  String get firstUseFeedClientNudgeCta => 'task পোস্ট করুন';

  @override
  String get firstUseFeedProNudgeTitle => 'feed থেকে কাজ খুঁজুন';

  @override
  String get firstUseFeedProNudgeBody =>
      'অনুরোধ দেখুন, কাজটি মানানসই হলে কোট ট্যাপ করুন, এবং পাঠানো কোট My কোট থেকে ট্র্যাক করুন।';

  @override
  String firstUseCoachStepOf(int current, int total) {
    return '$total-এর মধ্যে ধাপ $current';
  }

  @override
  String get firstUseCoachGotIt => 'বুঝেছি';

  @override
  String get firstUseCoachClientPostTitle => 'task পোস্ট করুন';

  @override
  String get firstUseCoachClientPostBody =>
      'কাজ করাতে হলে প্লাসে ট্যাপ করুন। task পোস্ট করুন বেছে নিয়ে কাছাকাছি প্রো-এর জন্য একটি ছোট ভিডিও শেয়ার করুন।';

  @override
  String get firstUseCoachClientInboxTitle => 'উত্তরের জন্য নজর রাখুন';

  @override
  String get firstUseCoachClientInboxBody =>
      'messages এবং গৃহীত কাজের চ্যাট এখানে দেখা যাবে।';

  @override
  String get firstUseCoachClientQuotesTitle => 'অফার তুলনা করুন';

  @override
  String get firstUseCoachClientQuotesBody =>
      'আপনার অনুরোধে পাঠানো অফার রিভিউ করতে কোট খুলুন।';

  @override
  String get firstUseCoachProQuoteTitle => 'কোট পাঠান';

  @override
  String get firstUseCoachProQuoteBody =>
      'অনুরোধটি আপনার দক্ষতার সঙ্গে মিলে গেলে, আপনার দাম ও message পাঠাতে কোট-এ ট্যাপ করুন।';

  @override
  String get firstUseCoachProLanguageTitle => 'ভাষার সহায়তা ব্যবহার করুন';

  @override
  String get firstUseCoachProLanguageBody =>
      'অনুরোধটি পরিষ্কারভাবে বুঝতে captions বা আসল দেখুন ব্যবহার করুন।';

  @override
  String get firstUseCoachProInboxTitle => 'পোস্টারের সঙ্গে চ্যাট করুন';

  @override
  String get firstUseCoachProInboxBody =>
      'কেউ উত্তর দিলে বা আপনার কোট গ্রহণ করলে, কথোপকথন এখানে দেখা যাবে।';

  @override
  String get firstUseCoachProQuotesTitle => 'আপনার কোট ট্র্যাক করুন';

  @override
  String get firstUseCoachProQuotesBody =>
      'পাঠানো কোট, গৃহীত কাজ এবং follow-up দেখতে My কোট খুলুন।';

  @override
  String get firstUseMediaPickerNudgeTitle => 'পরিষ্কার ভিডিও দিয়ে শুরু করুন';

  @override
  String get firstUseMediaPickerNudgeBody =>
      'সমস্যাটি রেকর্ড করুন বা কী কাজ করতে হবে তা দেখায় এমন একটি ছোট ভিডিও বেছে নিন।';

  @override
  String get firstUsePostDetailsNudgeTitle => 'পোস্ট করার আগে রিভিউ করুন';

  @override
  String get firstUsePostDetailsNudgeBody =>
      'শিরোনাম, বিবরণ, অবস্থান, জরুরি প্রয়োজন এবং বাজেট পরীক্ষা করুন। লাইভ হওয়ার আগে যেকোনো কিছু সম্পাদনা করতে পারবেন।';

  @override
  String get firstUseInboxNudgeTitle => 'কাজের চ্যাট এখানে রাখুন';

  @override
  String get firstUseInboxNudgeBody =>
      'প্রশ্ন, প্রস্তাব এবং গৃহীত কাজ ইনবক্সে থাকে, যাতে দুই পক্ষই কথোপকথন ট্র্যাক করতে পারে।';

  @override
  String get firstUseQuotesNudgeTitle => 'প্রস্তাব ও কোট ট্র্যাক করুন';

  @override
  String get firstUseQuotesNudgeBody =>
      'আপনার অনুরোধে পাওয়া প্রস্তাব তুলনা করতে প্রাপ্ত অংশ ব্যবহার করুন। আপনি যে কোট পাঠিয়েছেন সেগুলো পরিচালনা করতে পাঠানো অংশ ব্যবহার করুন।';

  @override
  String get firstUseProfileTrustNudgeTitle => 'দ্রুত আস্থা গড়ুন';

  @override
  String get firstUseProfileTrustNudgeBody =>
      'ফটো, profile বিবরণ এবং কাজের ভিডিও যোগ করুন, যাতে মানুষ আপনাকে আত্মবিশ্বাসের সঙ্গে বেছে নেয়।';

  @override
  String get firstUseProfileTrustNudgeCta => 'profile সম্পাদনা করুন';

  @override
  String get workflowActionRequestStart => 'কাজ শুরু করুন';

  @override
  String get workflowActionApproveStart => 'শুরুর অনুমোদন দিন';

  @override
  String get workflowActionImFinished => 'কাজ শেষ হয়েছে';

  @override
  String get workflowActionPay => 'পেমেন্ট করুন';

  @override
  String workflowActionPayAmount(String amount) {
    return '$amount পেমেন্ট করুন';
  }

  @override
  String get workflowActionLeaveReview => 'রিভিউ লিখুন';

  @override
  String get workflowActionViewGig => 'গিগ দেখুন';

  @override
  String get workflowActionDeclineQuote => 'কোট প্রত্যাখ্যান করুন';

  @override
  String get workflowActionContinue => 'চালিয়ে যান';

  @override
  String get workflowHeadlineQuoteAccepted => 'কোট গৃহীত';

  @override
  String get workflowHeadlineHireConfirmed => 'হায়ার নিশ্চিত হয়েছে';

  @override
  String get workflowHeadlineStartRequested => 'শুরুর অনুরোধ';

  @override
  String get workflowHeadlineInProgress => 'কাজ চলছে';

  @override
  String get workflowHeadlineWorkFinished => 'কাজ শেষ';

  @override
  String get workflowHeadlineCompleted => 'গিগ সম্পূর্ণ';

  @override
  String get workflowHeadlineCancelled => 'গিগ বাতিল';

  @override
  String get workflowHeadlineCancellationRequested => 'বাতিলের অনুরোধ';

  @override
  String get workflowHeadlineSuperseded => 'অন্য প্রোকে হায়ার করা হয়েছে';

  @override
  String get workflowHeadlineUpdate => 'গিগ আপডেট';

  @override
  String workflowBodyAwaitingHireClient(String name) {
    return 'আপনি $name-এর কোট শর্টলিস্ট করেছেন। চ্যাটে বিবরণ নিশ্চিত করুন, তারপর হায়ার করুন বা প্রত্যাখ্যান করুন।';
  }

  @override
  String workflowBodyAwaitingHirePro(String name) {
    return '$name আপনার কোট গ্রহণ করেছেন। তাঁর হায়ার করার অপেক্ষায়।';
  }

  @override
  String workflowBodyAwaitingStartPro(String name) {
    return '$name আপনাকে হায়ার করেছেন। প্রস্তুত হলে কাজ শুরু করুন।';
  }

  @override
  String workflowBodyAwaitingStartClient(String name) {
    return '$name হায়ার হয়েছেন। তাঁর কাজ শুরুর অপেক্ষায়।';
  }

  @override
  String workflowBodyStartApprovalClient(String name) {
    return '$name শুরু করতে প্রস্তুত। প্রস্তুত হলে শুরুর অনুমোদন দিন।';
  }

  @override
  String workflowBodyStartApprovalPro(String name) {
    return 'শুরুর অনুরোধ পাঠানো হয়েছে। $name-এর অনুমোদনের অপেক্ষায়।';
  }

  @override
  String workflowBodyInProgressPro(String name) {
    return '$name শুরুর অনুমোদন দিয়েছেন। কাজ দেখানোর জন্য প্রস্তুত হলে \'কাজ শেষ হয়েছে\' চাপুন।';
  }

  @override
  String workflowBodyInProgressClient(String name) {
    return '$name কাজ শুরু করেছেন। শেষ হলে তিনি আপনাকে জানাবেন।';
  }

  @override
  String workflowBodyFinishedClient(String name) {
    return '$name জানিয়েছেন কাজ শেষ। দেখে নিন, তারপর পেমেন্ট করে গিগ সম্পূর্ণ করুন।';
  }

  @override
  String workflowBodyFinishedClientWithPrice(String name, String price) {
    return '$name জানিয়েছেন কাজ শেষ। দেখে নিন, তারপর $price পেমেন্ট করে গিগ সম্পূর্ণ করুন।';
  }

  @override
  String workflowBodyFinishedPro(String name) {
    return '$name-এর কাজ দেখে গিগ সম্পূর্ণ করার অপেক্ষায়।';
  }

  @override
  String get workflowBodyCompletedReview =>
      'গিগ সম্পূর্ণ হয়েছে। প্রস্তুত হলে রিভিউ লিখুন।';

  @override
  String get workflowBodyCompleted => 'গিগ সম্পূর্ণ হয়েছে।';

  @override
  String get workflowBodyCancelled => 'এই গিগ বাতিল করা হয়েছে।';

  @override
  String get workflowBodyCancellationRequestedSelf =>
      'বাতিলের অনুরোধ পাঠানো হয়েছে। সাপোর্টের পর্যালোচনার অপেক্ষায়।';

  @override
  String workflowBodyCancellationRequestedPeer(String name) {
    return '$name এই গিগ বাতিলের অনুরোধ করেছেন। সাপোর্টের পর্যালোচনার অপেক্ষায়।';
  }

  @override
  String workflowBodySuperseded(String name) {
    return '$name এই গিগের জন্য অন্য প্রোকে হায়ার করেছেন।';
  }

  @override
  String get workflowBodyFallback => 'সর্বশেষ আপডেটের জন্য গিগ খুলুন।';

  @override
  String workflowPriceQuote(String price) {
    return 'কোট মূল্য: $price';
  }

  @override
  String workflowPriceFinal(String price) {
    return 'চূড়ান্ত মূল্য: $price';
  }

  @override
  String workflowPriceYourQuote(String price) {
    return 'আপনার কোট: $price';
  }

  @override
  String workflowPriceThisQuote(String price) {
    return 'এই কোট: $price';
  }

  @override
  String workflowPriceGeneric(String price) {
    return 'মূল্য: $price';
  }

  @override
  String get workflowPeerFallbackName => 'তিনি';

  @override
  String workflowSnackbarHired(String name) {
    return '$name-কে হায়ার করা হয়েছে';
  }

  @override
  String get workflowSnackbarQuoteDeclined => 'কোট প্রত্যাখ্যাত';

  @override
  String get workflowSnackbarStartRequested => 'শুরুর অনুরোধ পাঠানো হয়েছে';

  @override
  String get workflowSnackbarStarted => 'গিগ শুরু হয়েছে';

  @override
  String workflowSnackbarFinishRequested(String name) {
    return 'কাজ শেষ চিহ্নিত হয়েছে। $name-এর অপেক্ষায়।';
  }

  @override
  String get workflowSnackbarUpdated => 'গিগ আপডেট হয়েছে';

  @override
  String workflowPayConfirmTitle(String amount) {
    return '$amount পেমেন্ট করবেন?';
  }

  @override
  String workflowPayConfirmBody(String amount, String name) {
    return 'এতে এসক্রো থেকে $amount $name-কে ছেড়ে দেওয়া হবে এবং বুকিং সম্পূর্ণ হবে।';
  }

  @override
  String get escrowBookingTitle => 'এই বুকিং সুরক্ষিত করুন';

  @override
  String escrowBookingSubtitle(String name) {
    return '$name-কে নিশ্চিত করতে এখনই অগ্রিম পরিশোধ করুন। এটি এসক্রোতে নিরাপদে রাখা হয়।';
  }

  @override
  String get escrowBookingServiceRow => 'সেবার মূল্য';

  @override
  String get escrowBookingFeeRow => 'প্ল্যাটফর্ম ফি';

  @override
  String get escrowBookingTotalRow => 'এখন পরিশোধযোগ্য মোট';

  @override
  String escrowBookingProtection(String name) {
    return 'আপনার টাকা ViHi-তে রাখা থাকে এবং কাজ শেষ হওয়ার পরেই $name-কে ছেড়ে দেওয়া হয়।';
  }

  @override
  String escrowBookingPayCta(String amount) {
    return 'নিরাপদে $amount পরিশোধ করুন';
  }

  @override
  String get mockCheckoutTitle => 'নিরাপদ চেকআউট';

  @override
  String get mockCheckoutTestModeBanner =>
      'টেস্ট মোড — কোনো প্রকৃত টাকা লেনদেন হয় না';

  @override
  String get mockCheckoutAmountCaption => 'পরিশোধযোগ্য পরিমাণ';

  @override
  String mockCheckoutPayCta(String amount) {
    return '$amount পরিশোধ করুন';
  }

  @override
  String get mockCheckoutCancel => 'পেমেন্ট বাতিল করুন';

  @override
  String get escrowCheckoutCancelled =>
      'পেমেন্ট বাতিল হয়েছে — আপনার বুকিং এখনও নিশ্চিত হয়নি।';

  @override
  String escrowAdvancePaid(String name) {
    return 'অগ্রিম পরিশোধ হয়েছে — $name এখন কাজ শুরু করতে পারেন।';
  }

  @override
  String get workflowActionPayAdvance => 'অগ্রিম পরিশোধ করুন';

  @override
  String workflowActionPayAdvanceAmount(String amount) {
    return 'অগ্রিম $amount পরিশোধ করুন';
  }

  @override
  String get workflowActionRaiseDispute => 'একটি সমস্যা জানান';

  @override
  String get workflowSnackbarDisputeRaised =>
      'জানানো হয়েছে — আমাদের টিম এটি পর্যালোচনা করবে।';

  @override
  String get workflowDisputeTitle => 'একটি সমস্যা জানান';

  @override
  String workflowDisputeHint(String name) {
    return '$name-এর সঙ্গে কী ভুল হয়েছে আমাদের জানান। আমরা বিষয়টি খতিয়ে দেখার সময় আপনার পেমেন্ট এসক্রোতে নিরাপদ থাকে।';
  }

  @override
  String get workflowDisputeFieldHint => 'সমস্যাটি বর্ণনা করুন';

  @override
  String get workflowDisputeSubmit => 'রিপোর্ট জমা দিন';

  @override
  String get workflowHeadlineAwaitingAdvance => 'নিশ্চিত করতে পরিশোধ করুন';

  @override
  String get workflowHeadlineDisputeRaised => 'পর্যালোচনাধীন';

  @override
  String workflowBodyAwaitingAdvanceClient(String name) {
    return '$name-কে নিশ্চিত করতে এবং বুকিং পাকা করতে অগ্রিম পরিশোধ করুন।';
  }

  @override
  String workflowBodyAwaitingAdvanceClientWithPrice(String name, String price) {
    return '$name-কে নিশ্চিত করতে এবং বুকিং পাকা করতে $price পরিশোধ করুন।';
  }

  @override
  String workflowBodyAwaitingAdvancePro(String name) {
    return '$name অগ্রিম পরিশোধ করে বুকিং নিশ্চিত করার অপেক্ষায়।';
  }

  @override
  String workflowBodyDisputeRaised(String name) {
    return 'আমাদের টিম $name-এর সঙ্গে এই বুকিংটি পর্যালোচনা করছে। সমাধান না হওয়া পর্যন্ত আপনার পেমেন্ট এসক্রোতে থাকে।';
  }

  @override
  String get escrowChipPending => 'অগ্রিম বাকি';

  @override
  String get escrowChipHeld => 'এসক্রোতে';

  @override
  String get escrowChipReleasing => 'ছাড়া হচ্ছে';

  @override
  String get escrowChipPaidOut => 'পরিশোধিত';

  @override
  String get escrowChipRefunded => 'ফেরত দেওয়া হয়েছে';

  @override
  String get escrowChipFailed => 'পেমেন্ট ব্যর্থ';

  @override
  String get categoryMakeup => 'মেকআপ';

  @override
  String get categoryDecor => 'ডেকর';

  @override
  String get becomeProviderTitle => 'প্রোভাইডার হন';

  @override
  String get becomeProviderSubtitle =>
      'ইভেন্ট বুকিং পাওয়া শুরু করতে আপনার প্রোভাইডার profile সেট আপ করুন। আপনি পরে সবকিছু সম্পাদনা করতে পারবেন।';

  @override
  String get becomeProviderCategoriesLabel => 'আপনি কী অফার করেন?';

  @override
  String get becomeProviderHeadlineLabel => 'আপনার হেডলাইন';

  @override
  String get becomeProviderHeadlineHint =>
      'যেমন ব্রাইডাল মেকআপ আর্টিস্ট · ৮ বছর';

  @override
  String becomeProviderServiceAreaNote(String city) {
    return 'আপনি $city-এ বুকিং পাবেন।';
  }

  @override
  String get becomeProviderKycNote =>
      'আপনার ViHi যাচাইকরণ এখানেও প্রযোজ্য — অতিরিক্ত কোনো কাগজপত্র লাগবে না।';

  @override
  String get becomeProviderCta => 'লাইভ হন';

  @override
  String get becomeProviderError =>
      'আপনার প্রোভাইডার profile সেট আপ করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get becomeProviderSuccess =>
      'আপনি এখন লাইভ! ক্লায়েন্টরা এখন আপনাকে খুঁজে পেয়ে বুক করতে পারবেন।';

  @override
  String get modeSwitchSectionTitle => 'যে হিসেবে কাজ করছেন';

  @override
  String get modeSwitchSubtitle =>
      'সার্ভিস বুক করা এবং সার্ভিস প্রদানের মধ্যে স্যুইচ করুন।';

  @override
  String get modeClient => 'ক্লায়েন্ট';

  @override
  String get modeProvider => 'প্রোভাইডার';

  @override
  String get modeSwitchToClient => 'ক্লায়েন্ট ভিউ';

  @override
  String get providerStatusLive => 'লাইভ';

  @override
  String get providerStatusOnboarding => 'সেট আপ হচ্ছে';

  @override
  String get providerDashboardTitle => 'ড্যাশবোর্ড';

  @override
  String providerDashboardGreeting(String name) {
    return 'হাই $name 👋';
  }

  @override
  String get providerDashboardGreetingPlain => 'আবার স্বাগতম 👋';

  @override
  String get providerDashboardCompletedBookings => 'সম্পন্ন বুকিং';

  @override
  String get providerDashboardCategories => 'সার্ভিস বিভাগ';

  @override
  String get providerDashboardYourWork => 'আপনার কাজ';

  @override
  String get providerDashboardBrowseRequests => 'খোলা অনুরোধ';

  @override
  String get providerDashboardBrowseRequestsHint =>
      'কোট দেওয়ার জন্য নতুন ইভেন্ট খুঁজুন';

  @override
  String get providerDashboardMyQuotes => 'আমার কোট';

  @override
  String get providerDashboardMyQuotesHint => 'আপনার পাঠানো কোট';

  @override
  String get providerDashboardMyJobs => 'আমার কাজ';

  @override
  String get providerDashboardMyJobsHint => 'চলমান ও সম্পন্ন বুকিং';

  @override
  String get providerDashboardEditProfile => 'আমার profile সম্পাদনা করুন';

  @override
  String get providerDashboardEditProfileHint => 'হেডলাইন, ছবি ও বিবরণ';

  @override
  String get providerDashboardMyStorefront => 'আমার স্টোরফ্রন্ট';

  @override
  String get providerDashboardMyStorefrontHint =>
      'আপনার পাবলিক পেজ প্রিভিউ ও শেয়ার করুন';

  @override
  String get storefrontLoadError =>
      'এই স্টোরফ্রন্ট লোড করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get storefrontNotProvider =>
      'এই ব্যবহারকারী এখনো কোনো সার্ভিস অফার করছেন না।';

  @override
  String storefrontReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি রিভিউ',
      one: '১টি রিভিউ',
    );
    return '$_temp0';
  }

  @override
  String get storefrontPortfolio => 'পোর্টফোলিও';

  @override
  String get storefrontBookCta => 'এই প্রোভাইডারকে বুক করুন';

  @override
  String get categoryBrowseTitle => 'প্রোভাইডার ব্রাউজ করুন';

  @override
  String get categoryBrowseSubtitle =>
      'আপনার উদযাপনের জন্য বিশ্বস্ত প্রোভাইডার খুঁজুন।';

  @override
  String get clientAccountTitle => 'অ্যাকাউন্ট';

  @override
  String get clientAccountSubtitle => 'আপনার বুকিং ও সংরক্ষিত প্রোভাইডার';

  @override
  String get clientAccountBookings => 'আমার বুকিং';

  @override
  String get clientAccountSavedProviders => 'সংরক্ষিত প্রোভাইডার';

  @override
  String get clientAccountMyReviews => 'আমার দেওয়া রিভিউ';

  @override
  String get clientAccountEditProfile => 'profile সম্পাদনা করুন';

  @override
  String get clientAccountMyStorefront => 'আমার স্টোরফ্রন্ট';

  @override
  String get savedProvidersError =>
      'সংরক্ষিত প্রোভাইডার লোড করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get savedProvidersEmpty =>
      'আপনি এখনো কোনো প্রোভাইডার সংরক্ষণ করেননি। এখানে সংরক্ষণ করতে কোনো স্টোরফ্রন্টে হার্ট আইকনে ট্যাপ করুন।';

  @override
  String get untitledGig => 'শিরোনামহীন গিগ';

  @override
  String get noDescriptionProvided => 'কোনো বিবরণ দেওয়া হয়নি।';

  @override
  String get unableToLoadQuote => 'কোট লোড করা যায়নি';

  @override
  String quotesReceivedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি কোট পাওয়া গেছে',
      one: '1টি কোট পাওয়া গেছে',
    );
    return '$_temp0';
  }

  @override
  String get quoteActionShortlist => 'শর্টলিস্ট করুন ও চ্যাট করুন';

  @override
  String get declineQuoteConfirmTitle => 'এই কোট প্রত্যাখ্যান করবেন?';

  @override
  String get declineQuoteConfirmBody => 'এতে এই কোট বন্ধ হয়ে যাবে।';

  @override
  String get hireConfirmSafetyNote =>
      'শুধু নগদে, কাজ শেষ হওয়ার পরে পেমেন্ট করুন। কখনও অগ্রিম দেবেন না।';

  @override
  String quoteRatingLabel(String rating) {
    return '$rating ★';
  }

  @override
  String workflowCompletionCodeLabel(String code) {
    return 'কমপ্লিশন কোড: $code';
  }

  @override
  String workflowCompletionCodeHint(String name) {
    return 'কাজ শেষ ও পেমেন্টের পরেই এই কোড $name-কে জানান।';
  }

  @override
  String get workflowActionEnterCode => 'কমপ্লিশন কোড দিন';

  @override
  String workflowEnterCodeHint(String name) {
    return 'কাজ দেখে পেমেন্ট করার পরে $name-এর কাছে ৪ সংখ্যার কোড চান।';
  }

  @override
  String workflowEnterCodeError(String name) {
    return 'কোডটি সঠিক নয়। $name-এর সাথে মিলিয়ে আবার চেষ্টা করুন।';
  }

  @override
  String get workflowEnterCodeLocked =>
      'অনেকবার ভুল চেষ্টা হয়েছে। এই গিগ সম্পূর্ণ করতে সাপোর্টের সাথে যোগাযোগ করুন।';

  @override
  String get workflowActionReportNotPaid => 'পেমেন্ট না পাওয়ার রিপোর্ট করুন';

  @override
  String get workflowNotPaidConfirmTitle => 'পেমেন্ট না পাওয়ার রিপোর্ট করবেন?';

  @override
  String workflowNotPaidConfirmBody(String name) {
    return 'কাজ শেষ হয়েও $name পেমেন্ট না করলেই এটি ব্যবহার করুন। সাপোর্ট পর্যালোচনা করবে।';
  }

  @override
  String workflowBodyNotPaidPro(String name) {
    return 'আপনি পেমেন্ট না পাওয়ার রিপোর্ট করেছেন। সাপোর্ট পর্যালোচনা করবে। $name এখনও পেমেন্ট করে কোড জানিয়ে শেষ করতে পারেন।';
  }

  @override
  String workflowBodyNotPaidClient(String name) {
    return '$name জানিয়েছেন পেমেন্ট পাওয়া যায়নি। নগদে পেমেন্ট করে আপনার কমপ্লিশন কোড জানান, বা সাপোর্টের সাথে যোগাযোগ করুন।';
  }

  @override
  String get workflowSnackbarNotPaidReported =>
      'রিপোর্ট পাঠানো হয়েছে। সাপোর্ট পর্যালোচনা করবে।';

  @override
  String get gigPostBlockedUnpaid =>
      'আপনার একটি গিগে পেমেন্ট না পাওয়ার রিপোর্ট আছে। নতুন গিগ পোস্ট করার আগে সেটি সমাধান করুন।';

  @override
  String get workflowActionProposePrice => 'নতুন মূল্য প্রস্তাব করুন';

  @override
  String get workflowActionAcceptPrice => 'নতুন মূল্য মেনে নিন';

  @override
  String get workflowActionDeclinePrice => 'বর্তমান মূল্য রাখুন';

  @override
  String get workflowProposePriceTitle => 'নতুন মূল্য প্রস্তাব করুন';

  @override
  String workflowProposePriceHint(String name) {
    return 'মূল্য বদলের আগে আপনি ও $name দুজনের সম্মতি দরকার।';
  }

  @override
  String workflowProposedPriceLabel(String price) {
    return 'প্রস্তাবিত মূল্য: $price';
  }

  @override
  String workflowProposedPricePendingYou(String name) {
    return 'আপনার প্রস্তাবিত মূল্যে $name-এর জবাবের অপেক্ষা।';
  }

  @override
  String workflowProposedPricePendingPeer(String name) {
    return '$name এই মূল্য প্রস্তাব করেছেন। মেনে নিন বা বর্তমান মূল্য রাখুন।';
  }

  @override
  String workflowAcceptPriceConfirmBody(String price) {
    return 'সম্মত মূল্য হবে $price। শুধু নগদে, কাজ শেষে পেমেন্ট করুন।';
  }

  @override
  String get workflowSnackbarPriceProposed =>
      'নতুন মূল্য অনুমোদনের জন্য পাঠানো হয়েছে';

  @override
  String get workflowSnackbarPriceAccepted => 'মূল্য আপডেট হয়েছে';

  @override
  String get workflowSnackbarPriceDeclined => 'বর্তমান মূল্য রাখা হয়েছে';

  @override
  String get workflowActionCancelPrice => 'দাম পরিবর্তন বাতিল করুন';

  @override
  String get workflowSnackbarPriceCancelled => 'দাম পরিবর্তন বাতিল করা হয়েছে';

  @override
  String get workflowPriceEventProposedTitle => 'নতুন দাম প্রস্তাব করা হয়েছে';

  @override
  String get workflowPriceEventAcceptedTitle => 'দাম আপডেট হয়েছে';

  @override
  String get workflowPriceEventDeclinedTitle => 'দাম পরিবর্তন প্রত্যাখ্যাত';

  @override
  String get workflowPriceEventCancelledTitle => 'দাম পরিবর্তন বাতিল';

  @override
  String workflowPriceEventProposedBody(String name, String price) {
    return '$name এই গিগের জন্য $price প্রস্তাব করেছেন।';
  }

  @override
  String workflowPriceEventProposedBodyPlain(String name) {
    return '$name এই গিগের জন্য একটি নতুন দাম প্রস্তাব করেছেন।';
  }

  @override
  String workflowPriceEventAcceptedBody(String price) {
    return 'সম্মত দাম এখন $price।';
  }

  @override
  String get workflowPriceEventAcceptedBodyPlain =>
      'নতুন দাম গ্রহণ করা হয়েছে।';

  @override
  String get workflowPriceEventDeclinedBody => 'বর্তমান দাম বহাল থাকবে।';

  @override
  String get workflowPriceEventCancelledBody =>
      'দাম পরিবর্তন বাতিল করা হয়েছে — বর্তমান দাম বহাল থাকবে।';

  @override
  String workflowFinishCodeHint(String name) {
    return '$name-এর চ্যাটে দেখানো সম্পূর্ণকরণ কোডটি চেয়ে নিন, তারপর শেষ করতে এটি লিখুন।';
  }

  @override
  String get workflowFinishCodeCooldown =>
      'অনেকবার ভুল কোড দেওয়া হয়েছে। একটু অপেক্ষা করে আবার চেষ্টা করুন।';

  @override
  String workflowFinishCodeError(String name) {
    return 'এই কোডটি মিলছে না। $name-এর সঙ্গে যাচাই করে আবার চেষ্টা করুন।';
  }

  @override
  String get workflowPaySheetTitle => 'পেমেন্ট রেকর্ড করুন';

  @override
  String workflowPaySheetTitleAmount(String amount) {
    return '$amount পরিশোধ করুন';
  }

  @override
  String workflowPaySheetSubtitle(String name) {
    return 'আপনি $name-কে কীভাবে পরিশোধ করেছেন? এটি গিগটি সম্পূর্ণ করবে।';
  }

  @override
  String get workflowPayOnline => 'UPI / অনলাইনে পরিশোধ';

  @override
  String get workflowPayOnlineHint => 'UPI, কার্ড বা ওয়ালেটে পরিশোধিত';

  @override
  String get workflowPayCash => 'নগদে পরিশোধ';

  @override
  String get workflowPayCashHint => 'সরাসরি নগদে পরিশোধিত';

  @override
  String get workflowProofLabel => 'কাজের ছবি';

  @override
  String get chatOffPlatformWarning =>
      'নিরাপত্তার জন্য চ্যাট ও পেমেন্ট ViHi-তেই রাখুন। শুধু নগদে, কাজ শেষ হওয়ার পরে পেমেন্ট করুন — কখনও অগ্রিম দেবেন না।';

  @override
  String get reportReviewReasonExtortion =>
      'রিভিউ হুমকি বা আদায়ের জন্য ব্যবহার হয়েছে';

  @override
  String workflowProofHint(String name) {
    return 'শেষ হওয়া কাজের সর্বোচ্চ ৩টি ছবি যোগ করুন (ঐচ্ছিক)। $name সমস্যা জানালে এগুলো সাপোর্টের কাজে লাগে।';
  }

  @override
  String get workflowProofAddPhotos => 'ছবি যোগ করুন';

  @override
  String get workflowProofUploadFailed =>
      'ছবি আপলোড করা যায়নি। আবার চেষ্টা করুন, বা সেগুলো সরিয়ে ছবি ছাড়াই শেষ করুন।';

  @override
  String get cancelBookingConfirmTitle => 'বুকিং বাতিল করবেন?';

  @override
  String get keepBookingAction => 'থাক';

  @override
  String get cancelBookingAction => 'বুকিং বাতিল করুন';

  @override
  String get bookingScreenTitle => 'বুকিং';

  @override
  String get reviewNoteHint => 'কেমন হলো জানান (ঐচ্ছিক)';

  @override
  String get jobScreenTitle => 'কাজ';

  @override
  String get completionCodeHint => '0000';

  @override
  String get fromPriceLabel => 'থেকে';

  @override
  String get cancelBookingPolicyBody =>
      'বাতিলকরণ নীতি অনুযায়ী আপনার এসক্রো পেমেন্ট ফেরত দেওয়া হবে।';
}
