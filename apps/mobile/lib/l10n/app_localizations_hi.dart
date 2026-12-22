// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'तीर्थ नाउ';

  @override
  String get navHome => 'होम';

  @override
  String get navTemples => 'मंदिर';

  @override
  String get navBook => 'बुक करें';

  @override
  String get navGuide => 'गाइड';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get save => 'सेव करें';

  @override
  String get delete => 'हटाएँ';

  @override
  String get done => 'हो गया';

  @override
  String get continueLabel => 'आगे बढ़ें';

  @override
  String get seeAll => 'सभी देखें';

  @override
  String get loading => 'लोड हो रहा है…';

  @override
  String get errorGeneric => 'कुछ गड़बड़ हो गई।';

  @override
  String get errorOffline => 'आप ऑफ़लाइन हैं। जहाँ संभव हो, सेव किया डेटा दिख रहा है।';

  @override
  String get emptyList => 'अभी यहाँ कुछ नहीं है।';

  @override
  String get signInToContinue => 'आगे बढ़ने के लिए फ़ोन से साइन इन करें।';

  @override
  String get signIn => 'साइन इन करें';

  @override
  String get welcomeTitle => 'हर तीर्थ, अभी।';

  @override
  String get welcomeSub => 'ब्रज यात्रा के लिए आरती समय, दर्शन, ठहरना, सवारी, SOS और AI गाइड।';

  @override
  String get chooseLanguage => 'भाषा चुनें';

  @override
  String get phoneLabel => 'मोबाइल नंबर';

  @override
  String get phoneHint => '10 अंकों का नंबर';

  @override
  String get phoneInvalid => 'सही 10 अंकों का भारतीय मोबाइल नंबर डालें।';

  @override
  String get sendOtp => 'OTP भेजें';

  @override
  String get otpLabel => '6 अंकों का OTP';

  @override
  String otpSentTo(Object phone) {
    return 'हमने $phone पर कोड भेजा है';
  }

  @override
  String get otpInvalid => '6 अंकों का कोड डालें।';

  @override
  String get verify => 'सत्यापित करें';

  @override
  String get mockOtpHint => 'टेस्ट मोड: 123456 डालें';

  @override
  String get continueAsGuest => 'मेहमान के रूप में जारी रखें';

  @override
  String get guestNote =>
      'मेहमान देख सकते हैं, गाइड से पूछ सकते हैं और SOS इस्तेमाल कर सकते हैं। बुकिंग के लिए साइन इन करें।';

  @override
  String greeting(Object name) {
    return 'राधे राधे$name';
  }

  @override
  String get nextAarti => 'अगली आरती';

  @override
  String get startsIn => 'शुरू होने में';

  @override
  String get upcomingAartis => 'आने वाली आरतियाँ';

  @override
  String get festivals => 'त्योहार';

  @override
  String get weather => 'मौसम';

  @override
  String get quickActions => 'तुरंत';

  @override
  String get nearbyTemples => 'मंदिर';

  @override
  String get noUpcomingAarti => 'अगले कुछ घंटों में कोई आरती नहीं है।';

  @override
  String feelsLike(Object temp) {
    return 'महसूस $temp';
  }

  @override
  String get searchTemples => 'मंदिर खोजें';

  @override
  String get crowd => 'भीड़';

  @override
  String get crowdLevel0 => 'बहुत कम';

  @override
  String get crowdLevel1 => 'कम';

  @override
  String get crowdLevel2 => 'मध्यम';

  @override
  String get crowdLevel3 => 'ज़्यादा';

  @override
  String get crowdLevel4 => 'बहुत ज़्यादा';

  @override
  String get aartiSchedule => 'आरती समय-सारणी';

  @override
  String get today => 'आज';

  @override
  String get tomorrow => 'कल';

  @override
  String get remindMe => 'याद दिलाएँ';

  @override
  String get reminderSet => 'रिमाइंडर लग गया';

  @override
  String get reminderRemoved => 'रिमाइंडर हटा';

  @override
  String get directions => 'रास्ता';

  @override
  String get dressCode => 'वेशभूषा';

  @override
  String get about => 'परिचय';

  @override
  String get live => 'लाइव';

  @override
  String get watchLive => 'लाइव देखें';

  @override
  String get timesFromTemple => 'समय मंदिर की प्रकाशित समय-सारणी से हैं।';

  @override
  String get bookTitle => 'बुकिंग';

  @override
  String get stays => 'ठहरना';

  @override
  String get cabs => 'कैब';

  @override
  String get food => 'भोजन';

  @override
  String get experiences => 'अनुभव';

  @override
  String get myBookings => 'मेरी बुकिंग';

  @override
  String get checkIn => 'चेक-इन';

  @override
  String get checkOut => 'चेक-आउट';

  @override
  String get guests => 'मेहमान';

  @override
  String get rooms => 'कमरे';

  @override
  String get perNight => 'प्रति रात';

  @override
  String get selectRoom => 'कमरा चुनें';

  @override
  String get bookNow => 'अभी बुक करें';

  @override
  String payNow(Object amount) {
    return '$amount भुगतान करें';
  }

  @override
  String get total => 'कुल';

  @override
  String get taxes => 'कर';

  @override
  String get fees => 'शुल्क';

  @override
  String get cancellationPolicy => 'रद्दीकरण नियम';

  @override
  String get pickup => 'पिकअप';

  @override
  String get drop => 'ड्रॉप';

  @override
  String get getQuotes => 'किराया देखें';

  @override
  String get veg => 'शुद्ध शाकाहारी';

  @override
  String get satvik => 'सात्विक';

  @override
  String get addToOrder => 'जोड़ें';

  @override
  String get slots => 'उपलब्ध स्लॉट';

  @override
  String get seats => 'सीटें';

  @override
  String get orderStatus_pending => 'भुगतान बाकी';

  @override
  String get orderStatus_confirmed => 'पक्का';

  @override
  String get orderStatus_in_progress => 'जारी';

  @override
  String get orderStatus_completed => 'पूरा';

  @override
  String get orderStatus_cancelled => 'रद्द';

  @override
  String get orderStatus_refunded => 'रिफ़ंड हुआ';

  @override
  String get cancelBooking => 'बुकिंग रद्द करें';

  @override
  String refundAmount(Object amount) {
    return 'रिफ़ंड: $amount';
  }

  @override
  String get paymentSuccess => 'भुगतान सफल। आपकी बुकिंग पक्की है।';

  @override
  String get paymentFailed => 'भुगतान पूरा नहीं हुआ।';

  @override
  String get mockCheckoutTitle => 'टेस्ट चेकआउट';

  @override
  String get mockCheckoutBody => 'टेस्ट मोड में असली पैसे नहीं कटते।';

  @override
  String get mockPaySucceed => 'भुगतान (सफल)';

  @override
  String get mockPayFail => 'भुगतान विफल';

  @override
  String get trackRide => 'सवारी ट्रैक करें';

  @override
  String get writeReview => 'समीक्षा लिखें';

  @override
  String get rating => 'रेटिंग';

  @override
  String get reviewHint => 'अपना अनुभव बताएँ';

  @override
  String get sosTitle => 'SOS';

  @override
  String get sosHold => 'मदद के लिए दबाकर रखें';

  @override
  String sosCountdown(Object seconds) {
    return '$seconds में अलर्ट जाएगा';
  }

  @override
  String get sosActive => 'मदद आ रही है। परिवार को सूचना दे दी गई है।';

  @override
  String get sosShareLink => 'लाइव लोकेशन शेयर करें';

  @override
  String get sosCancel => 'अलर्ट रद्द करें';

  @override
  String get sosSafe => 'मैं सुरक्षित हूँ';

  @override
  String get sosNoContacts => 'आपात संपर्क जोड़ें ताकि हम परिवार को सूचना दे सकें।';

  @override
  String get callEmergency => '112 पर कॉल करें';

  @override
  String get nearbyHelp => 'पास में मदद';

  @override
  String get emergencyContacts => 'आपात संपर्क';

  @override
  String get addContact => 'संपर्क जोड़ें';

  @override
  String get name => 'नाम';

  @override
  String get relation => 'रिश्ता';

  @override
  String get locationDenied => 'लोकेशन अनुमति बंद है। अलर्ट बिना लोकेशन के जाएगा।';

  @override
  String get notifications => 'सूचनाएँ';

  @override
  String get markAllRead => 'सभी पढ़ लिया';

  @override
  String get notificationPrefs => 'सूचना सेटिंग';

  @override
  String get aartiReminders => 'आरती रिमाइंडर';

  @override
  String minutesBefore(Object minutes) {
    return '$minutes मिनट पहले';
  }

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get language => 'भाषा';

  @override
  String get displayName => 'आपका नाम';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get deleteAccount => 'अकाउंट हटाएँ';

  @override
  String get deleteAccountConfirm => 'इससे आपका अकाउंट और डेटा हमेशा के लिए हट जाएगा। जारी रखें?';

  @override
  String get guestUser => 'मेहमान';

  @override
  String get weatherAndTrains => 'मौसम और ट्रेन';

  @override
  String get trainsTo => 'ट्रेनें';

  @override
  String get fromStation => 'से';

  @override
  String get toStation => 'तक';

  @override
  String get search => 'खोजें';

  @override
  String get reels => 'रील्स';

  @override
  String get comments => 'टिप्पणियाँ';

  @override
  String get addComment => 'टिप्पणी लिखें';

  @override
  String get saved => 'सेव किए';

  @override
  String get guideTitle => 'तीर्थ AI';

  @override
  String get guideHint => 'मंदिर, आरती, ठहरने के बारे में पूछें…';

  @override
  String get guideIntro =>
      'राधे राधे! ब्रज के बारे में कुछ भी पूछिए। आरती का समय हमेशा मंदिर की सूची से आता है।';

  @override
  String get newChat => 'नई बातचीत';

  @override
  String get sources => 'स्रोत';

  @override
  String get planner => 'यात्रा योजनाकार';

  @override
  String get planTrip => 'मेरी यात्रा बनाएँ';

  @override
  String get days => 'दिन';

  @override
  String get pace => 'गति';

  @override
  String get paceRelaxed => 'आराम से';

  @override
  String get paceModerate => 'सामान्य';

  @override
  String get paceIntense => 'भरपूर';

  @override
  String get startDate => 'शुरुआत की तारीख';

  @override
  String get sharePlan => 'शेयर करें';

  @override
  String get downloadPdf => 'PDF डाउनलोड';

  @override
  String get voiceAsk => 'बोलने के लिए दबाएँ';

  @override
  String get identifyTemple => 'मंदिर पहचानें';

  @override
  String quotaLeft(Object count) {
    return 'आज $count सवाल बाकी';
  }

  @override
  String get changeNumber => 'नंबर बदलें';

  @override
  String freeCancellation(Object pct, Object hours) {
    return 'चेक-इन से $hours घंटे पहले तक मुफ़्त रद्दीकरण; उसके बाद $pct% शुल्क।';
  }

  @override
  String nightsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रातें',
      one: '1 रात',
    );
    return '$_temp0';
  }

  @override
  String roomsLeft(int count) {
    return '$count बाकी';
  }

  @override
  String get nightFare => 'रात का किराया';

  @override
  String driverAt(Object km) {
    return 'ड्राइवर $km किमी दूर है';
  }

  @override
  String get driverLocation => 'ड्राइवर की लाइव लोकेशन';

  @override
  String get eldersInGroup => 'समूह में बुज़ुर्ग';

  @override
  String get wheelchairAccess => 'व्हीलचेयर सुविधा';

  @override
  String minTravel(Object minutes) {
    return '$minutes मिनट यात्रा';
  }

  @override
  String get allBraj => 'पूरा ब्रज';

  @override
  String dayN(Object n) {
    return 'दिन $n';
  }

  @override
  String get send => 'भेजें';

  @override
  String get happeningNow => 'अभी चल रही है';

  @override
  String get tagline => 'आपका तीर्थ साथी';

  @override
  String get askGuide => 'तीर्थ AI से कुछ भी पूछें…';

  @override
  String get aiVoice => 'AI आवाज़';

  @override
  String get quickAccess => 'त्वरित सेवाएँ';

  @override
  String get liveCrowd => 'लाइव भीड़';

  @override
  String get viewAll => 'सभी देखें';

  @override
  String get brajDarshan => 'ब्रज दर्शन';

  @override
  String templeCount(int count) {
    return '$count मंदिर';
  }

  @override
  String get viewPlan => 'योजना देखें';

  @override
  String get trains => 'ट्रेनें';

  @override
  String get popularTemples => 'लोकप्रिय मंदिर';

  @override
  String get tripPlannerTitle => 'AI यात्रा योजनाकार';

  @override
  String get tripPlannerBody => 'AI से सेकंडों में अपनी ब्रज यात्रा की योजना बनाएँ';

  @override
  String get trustAartiTitle => 'लाइव आरती समय';

  @override
  String get trustAartiBody => 'मंदिर की समय-सारणी से';

  @override
  String get trustPayTitle => 'सुरक्षित बुकिंग';

  @override
  String get trustPayBody => 'सत्यापित भुगतान';

  @override
  String get trustSosTitle => 'SOS 24×7';

  @override
  String get trustSosBody => 'मदद बस एक टैप दूर';

  @override
  String get staysSub => 'मंदिरों के पास धर्मशालाएँ व होटल';

  @override
  String get cabsSub => 'मंदिरों के बीच तय किराया';

  @override
  String get foodSub => 'शुद्ध शाकाहारी व सात्विक भोजन';

  @override
  String get experiencesSub => 'नाव सवारी, पदयात्रा व आरती सीट';

  @override
  String get bookSub => 'आपकी यात्रा की हर ज़रूरत, एक जगह';

  @override
  String get brandTagline => 'हर तीर्थ, आपके साथ';

  @override
  String get welcomeBack => 'फिर से स्वागत है';

  @override
  String get welcomeBackSub => 'अपनी आध्यात्मिक यात्रा जारी रखने के लिए लॉगिन करें';

  @override
  String get registerTitle => 'अपना खाता बनाएँ';

  @override
  String get registerSub => 'अपनी ब्रज यात्रा शुरू करने के लिए खाता बनाएँ';

  @override
  String get tabLogin => 'लॉगिन';

  @override
  String get tabRegister => 'रजिस्टर';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get fullNameHint => 'आपका पूरा नाम';

  @override
  String get nameRequired => 'कृपया अपना पूरा नाम लिखें';

  @override
  String get guestSub => 'मेहमान के रूप में देखें (सीमित सुविधा)';

  @override
  String get orLabel => 'या';

  @override
  String get loginFooter => 'यात्रा, दर्शन, सुविधा और सुरक्षा – सब कुछ एक ही ऐप में';

  @override
  String get splashSub => 'भारत का आध्यात्मिक यात्रा ऐप';

  @override
  String get scan => 'स्कैन';

  @override
  String get myTrips => 'मेरी यात्राएँ';

  @override
  String get aiGuide => 'तीर्थ AI';

  @override
  String get newReel => 'नई रील';

  @override
  String get recordVideo => 'वीडियो रिकॉर्ड करें';

  @override
  String get chooseFromGallery => 'गैलरी से चुनें';

  @override
  String get reelComposerHint => 'दर्शन, आरती या परिक्रमा का पल साझा करें (90 सेकंड तक)।';

  @override
  String get writeCaption => 'कैप्शन लिखें… #हैशटैग जोड़ें';

  @override
  String get tagTemple => 'मंदिर टैग करें';

  @override
  String get noTemple => 'कोई मंदिर नहीं';

  @override
  String get cover => 'कवर';

  @override
  String get chooseCover => 'कवर चुनें';

  @override
  String get changeVideo => 'वीडियो बदलें';

  @override
  String get shareReel => 'साझा करें';

  @override
  String uploadingReel(int percent) {
    return 'अपलोड हो रहा है $percent%';
  }

  @override
  String get reelProcessing => 'पोस्ट हो गई! प्रोसेस होते ही आपकी रील फ़ीड में दिखेगी।';

  @override
  String get myReels => 'मेरी रील्स';

  @override
  String get reelsCount => 'रील्स';

  @override
  String get followers => 'फ़ॉलोअर्स';

  @override
  String get following => 'फ़ॉलोइंग';

  @override
  String get editReel => 'रील संपादित करें';

  @override
  String get deleteReel => 'रील हटाएँ';

  @override
  String get deleteReelConfirm => 'यह रील हटाएँ? इसे वापस नहीं लाया जा सकता।';

  @override
  String get reelStatus_processing => 'प्रोसेस हो रही है';

  @override
  String get reelStatus_removed => 'हटाई गई';

  @override
  String get reelStatus_pending => 'समीक्षा में';

  @override
  String get videoTooLong => 'कृपया 90 सेकंड या उससे छोटा वीडियो चुनें।';

  @override
  String get videoTooBig => 'यह वीडियो बहुत बड़ा है (अधिकतम 100 MB)।';

  @override
  String get forYou => 'आपके लिए';

  @override
  String get noReelsYet => 'अभी कोई रील नहीं। अपना पहला दर्शन पल साझा करें!';

  @override
  String get reelSaved => 'रील अपडेट हो गई';

  @override
  String get editVideo => 'वीडियो संपादित करें';

  @override
  String get editVideoHint => 'ट्रिम, फ़िल्टर, गति, टेक्स्ट, आवाज़';

  @override
  String get reset => 'रीसेट';

  @override
  String get trim => 'ट्रिम';

  @override
  String get filters => 'फ़िल्टर';

  @override
  String get speed => 'गति';

  @override
  String get text => 'टेक्स्ट';

  @override
  String get sound => 'आवाज़';

  @override
  String get trimHint => 'साझा करने वाला हिस्सा चुनने के लिए किनारे खींचें';

  @override
  String get addText => 'टेक्स्ट जोड़ें';

  @override
  String get textHint => 'टेक्स्ट हिलाने के लिए खींचें · बदलने के लिए टैप करें';

  @override
  String get originalSound => 'मूल आवाज़';

  @override
  String get typeSomething => 'कुछ लिखें…';

  @override
  String get textPlain => 'सादा';

  @override
  String get textBox => 'बॉक्स';

  @override
  String get textOutline => 'आउटलाइन';

  @override
  String get filter_none => 'सामान्य';

  @override
  String get filter_warm => 'गर्म';

  @override
  String get filter_cool => 'ठंडा';

  @override
  String get filter_vivid => 'चटक';

  @override
  String get filter_mono => 'मोनो';

  @override
  String get filter_sepia => 'सीपिया';

  @override
  String get filter_fade => 'फ़ेड';

  @override
  String get filter_saffron => 'केसरिया';

  @override
  String get followingEmpty => 'क्रिएटर्स को फ़ॉलो करें, उनकी रील्स यहाँ दिखेंगी';

  @override
  String get follow => 'फ़ॉलो';

  @override
  String get followingButton => 'फ़ॉलो कर रहे हैं';

  @override
  String get viewProfile => 'प्रोफ़ाइल देखें';

  @override
  String get report => 'रिपोर्ट करें';

  @override
  String get reportWhy => 'आप यह रील क्यों रिपोर्ट कर रहे हैं?';

  @override
  String get reportSpam => 'स्पैम';

  @override
  String get reportNudity => 'अश्लील सामग्री';

  @override
  String get reportHate => 'नफ़रत भरी भाषा';

  @override
  String get reportViolence => 'हिंसा';

  @override
  String get reportHarassment => 'धमकाना या उत्पीड़न';

  @override
  String get reportMisinformation => 'गलत जानकारी';

  @override
  String get reportScam => 'धोखाधड़ी';

  @override
  String get reportOther => 'कुछ और';

  @override
  String get reportThanks => 'धन्यवाद — हमारी टीम इसकी जाँच करेगी';

  @override
  String get share => 'साझा करें';

  @override
  String get noCommentsYet => 'अभी कोई टिप्पणी नहीं। बातचीत शुरू करें।';

  @override
  String get commentPosted => 'टिप्पणी भेजी गई — स्वीकृति के बाद दिखेगी';

  @override
  String get reply => 'जवाब दें';

  @override
  String get justNow => 'अभी';

  @override
  String replyingTo(String name) {
    return '$name को जवाब';
  }

  @override
  String get originalAudio => 'मूल ऑडियो';

  @override
  String get aartiDisclaimer =>
      'आरती और दर्शन के समय मंदिर की सूची से हैं; त्योहारों पर बदल सकते हैं।';

  @override
  String get addMember => 'सदस्य जोड़ें';

  @override
  String get addMembersFirst => 'अपने समूह का कम से कम एक सदस्य जोड़ें';

  @override
  String get addStop => 'पड़ाव जोड़ें';

  @override
  String get address => 'पता';

  @override
  String get age => 'आयु';

  @override
  String get arrivalTime => 'आगमन (पहला दिन)';

  @override
  String get arrivingBy => 'आगमन का साधन';

  @override
  String get checkInTime => 'चेक-इन समय';

  @override
  String get cities => 'शहर';

  @override
  String get createAiPlan => 'AI योजना बनाएँ';

  @override
  String get createCustomPlan => 'मेरी योजना बनाएँ';

  @override
  String get customEmpty => 'हर दिन के लिए अपने पड़ाव जोड़ें: मंदिर, भोजन, ख़रीदारी, कुछ भी।';

  @override
  String get customNeedsStops =>
      'अपनी योजना के लिए कम से कम एक पड़ाव, ठहरना या यात्रा विवरण जोड़ें';

  @override
  String get departureTime => 'वापसी (अंतिम दिन)';

  @override
  String get editMember => 'सदस्य बदलें';

  @override
  String get estCost => 'अनुमानित ख़र्च';

  @override
  String get gettingAround => 'स्थानीय साधन';

  @override
  String get groupName => 'समूह का नाम';

  @override
  String get groupNameHint => 'जैसे शर्मा परिवार यात्रा';

  @override
  String get interest_aarti => 'आरती';

  @override
  String get interest_festivals => 'त्योहार';

  @override
  String get interest_food => 'भोजन';

  @override
  String get interest_ghats => 'घाट';

  @override
  String get interest_parikrama => 'परिक्रमा';

  @override
  String get interest_shopping => 'ख़रीदारी';

  @override
  String get interest_temples => 'मंदिर';

  @override
  String get interests => 'रुचियाँ';

  @override
  String get invalidAge => '0 से 120 के बीच आयु लिखें';

  @override
  String get invalidPhone => '10 अंकों का मोबाइल नंबर लिखें';

  @override
  String get modeAi => 'AI योजना';

  @override
  String get modeCustom => 'अपनी योजना';

  @override
  String get modeAiHint =>
      'हम असली आरती समय, आराम और यात्रा के अनुसार हर दिन बनाते हैं, फिर आपके पड़ाव जोड़ते हैं।';

  @override
  String get modeCustomHint => 'सिर्फ़ जो आप जोड़ें: आपके पड़ाव, ठहरना और यात्रा, सुंदर रूप में।';

  @override
  String get noteOptional => 'नोट (वैकल्पिक)';

  @override
  String get notesForGroup => 'समूह के लिए नोट्स';

  @override
  String get notesHint => 'साथ ले जाने का सामान, मिलने की जगह, पहनावा…';

  @override
  String get ownStay => 'या अपना ठहरना';

  @override
  String get ownStayHint => 'धर्मशाला, आश्रम या होटल का नाम';

  @override
  String get ownStopsHint => 'वैकल्पिक: ज़रूरी जगहें जोड़ें; हम उन्हें योजना में शामिल करेंगे।';

  @override
  String get phoneOptional => 'फ़ोन (वैकल्पिक)';

  @override
  String get pickHotel => 'TirthNow पर ठहरना चुनें';

  @override
  String get pilgrims => 'यात्री';

  @override
  String get planAnother => 'बदलें या नई यात्रा बनाएँ';

  @override
  String get planYourYatra => 'अपनी यात्रा प्लान करें';

  @override
  String get plannerHeroHint =>
      'अकेले, परिवार या पूरा समूह: ठहरना, यात्रा और दर्शन एक ही योजना में।';

  @override
  String get planningStyle => 'योजना का तरीका';

  @override
  String get pricePerNight => 'कीमत / कमरा / रात';

  @override
  String get required => 'ज़रूरी';

  @override
  String get role_child => 'बच्चा';

  @override
  String get role_elder => 'बुज़ुर्ग';

  @override
  String get role_member => 'सदस्य';

  @override
  String get role_organiser => 'आयोजक';

  @override
  String get stay => 'ठहरना';

  @override
  String get stayOff => 'योजना में ठहरना नहीं जोड़ा जाएगा।';

  @override
  String get stopTitle => 'क्या';

  @override
  String get stopTitleHint => 'जैसे लोई बाज़ार में लस्सी';

  @override
  String get templeOptional => 'मंदिर (वैकल्पिक)';

  @override
  String get ticketDetails => 'टिकट विवरण';

  @override
  String get ticketDetailsHint => 'ट्रेन नंबर, PNR, कोच…';

  @override
  String get time => 'समय';

  @override
  String get travelDetails => 'यात्रा';

  @override
  String get travelOff => 'आगमन या वापसी नहीं जोड़ी जाएगी।';

  @override
  String get travel_bus => 'बस';

  @override
  String get travel_cab => 'कैब';

  @override
  String get travel_car => 'कार';

  @override
  String get travel_e_rickshaw => 'ई-रिक्शा';

  @override
  String get travel_flight => 'फ़्लाइट';

  @override
  String get travel_own_vehicle => 'अपना वाहन';

  @override
  String get travel_train => 'ट्रेन';

  @override
  String get travel_walk => 'पैदल';

  @override
  String get travellingFrom => 'कहाँ से';

  @override
  String get tripFamily => 'परिवार';

  @override
  String get tripGroup => 'समूह';

  @override
  String get tripSolo => 'अकेले';

  @override
  String get whenWhere => 'कब और कहाँ';

  @override
  String get whoIsTravelling => 'कौन जा रहा है';

  @override
  String get yatraGroup => 'यात्रा समूह';

  @override
  String get yourItinerary => 'आपका कार्यक्रम';

  @override
  String get yourOwnStops => 'आपके अपने पड़ाव';

  @override
  String get yourYatra => 'आपकी यात्रा';

  @override
  String ageYears(int age) {
    return '$age वर्ष';
  }

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सदस्य',
      one: '1 सदस्य',
      zero: 'अभी कोई सदस्य नहीं',
    );
    return '$_temp0';
  }

  @override
  String get night => 'रात';

  @override
  String get reelsFromBraj => 'ब्रज की रील्स';

  @override
  String get goodMorning => 'सुप्रभात · आज के दर्शन की योजना बनाएँ';

  @override
  String get goodAfternoon => 'शुभ दोपहर · आराम करें, फिर संध्या आरती';

  @override
  String get goodEvening => 'शुभ संध्या · संध्या आरती का समय';

  @override
  String get radheRadhe => 'राधे राधे';

  @override
  String get slide1Title => 'रात में प्रेम मंदिर';

  @override
  String get slide1Sub => 'रोशनी, संगमरमर और संगीतमय फव्वारा';

  @override
  String get slide2Title => 'परिवार या समूह की यात्रा प्लान करें';

  @override
  String get slide2Sub => 'सदस्य, ठहरना, यात्रा और सुंदर PDF';

  @override
  String get slide3Title => 'ब्रज की रील्स देखें';

  @override
  String get slide3Sub => 'दर्शन, आरती और यात्रा के पल';

  @override
  String get explore => 'देखें';

  @override
  String get planGroupYatra => 'समूह यात्रा प्लान करें';

  @override
  String get planGroupYatraSub =>
      'अपना समूह, ठहरना और यात्रा जोड़ें। असली आरती समय के साथ दिन-प्रतिदिन की योजना पाएँ।';

  @override
  String get featMembers => 'सदस्य';

  @override
  String get aartiAudioNote => 'गायन ऑडियो (AI से बना)। बोल पारंपरिक हैं।';

  @override
  String get aartiIntro =>
      'हर देवता और ब्रज के मंदिरों की आरती: बोल पढ़ें और साथ गाएँ। जो पंक्ति गाई जा रही है, वह हाइलाइट होती है।';

  @override
  String get aartiTitle => 'आरती';

  @override
  String get changePhoto => 'फ़ोटो बदलें';

  @override
  String get createFamilyGroup => 'परिवार समूह बनाएँ';

  @override
  String get createGroup => 'समूह बनाएँ';

  @override
  String get createProfile => 'प्रोफ़ाइल बनाएँ';

  @override
  String get creatorsToFollow => 'फ़ॉलो करने के लिए क्रिएटर';

  @override
  String get deleteGroup => 'समूह हटाएँ';

  @override
  String get deleteGroupConfirm => 'यह सभी के लिए समूह हटा देगा। जारी रखें?';

  @override
  String get demo => 'डेमो';

  @override
  String get demoPeopleNote => 'डेमो के लिए नमूना प्रोफ़ाइल। ये असली यात्री नहीं हैं।';

  @override
  String get editProfile => 'आपकी प्रोफ़ाइल';

  @override
  String get endTrip => 'यात्रा समाप्त करें';

  @override
  String get endTripConfirm => 'इस यात्रा को पूरा मानें? लोकेशन शेयर करना बंद हो जाएगा।';

  @override
  String get enterYourName => 'कृपया अपना नाम लिखें';

  @override
  String get familyNameHint => 'जैसे शर्मा परिवार';

  @override
  String get familyPrivacy =>
      'केवल वही लोग जुड़ सकते हैं जिन्हें आप कोड देते हैं। आपकी लोकेशन तभी दिखती है जब आप यात्रा पर हों और इस समूह के लिए शेयर करना चालू हो। आप कभी भी बंद कर सकते हैं।';

  @override
  String get familyTracking => 'परिवार ट्रैकिंग';

  @override
  String get familyTrackingSub => 'आपकी अनुमति से घर पर परिवार आपकी यात्रा देख सके';

  @override
  String get invite => 'आमंत्रित करें';

  @override
  String get inviteFamilyHint => 'परिवार के साथ जॉइन कोड शेयर करें ताकि वे आपकी यात्रा देख सकें।';

  @override
  String get joinCode => 'जॉइन कोड';

  @override
  String get joinFamilyGroup => 'परिवार समूह से जुड़ें';

  @override
  String get joinWithCode => 'कोड से जुड़ें';

  @override
  String get joinedGroup => 'आप समूह से जुड़ गए। चाहें तो शेयर करना चालू करें।';

  @override
  String get leaveGroup => 'समूह छोड़ें';

  @override
  String get leaveGroupConfirm => 'इस परिवार समूह को छोड़ें?';

  @override
  String get listening => 'सुन रहे हैं… अब बोलें';

  @override
  String get liveLyricsAudio => 'लाइव · बोल · ऑडियो';

  @override
  String get lyricsAudio => 'बोल + ऑडियो';

  @override
  String get micPermission => 'आवाज़ से पूछने के लिए माइक्रोफ़ोन की अनुमति दें';

  @override
  String get myBookingsSub => 'आपकी बुक की गई जगहें, भोजन, कैब और अनुभव';

  @override
  String get myTrip => 'मेरी यात्रा';

  @override
  String get noActiveTrip => 'कोई यात्रा जारी नहीं';

  @override
  String get noFamilyGroups => 'अभी कोई परिवार समूह नहीं। एक बनाएँ या कोड से जुड़ें।';

  @override
  String get noPastTrips => 'आपकी पूरी की गई यात्राएँ यहाँ दिखेंगी।';

  @override
  String get notOnTrip => 'यात्रा पर नहीं';

  @override
  String get ok => 'ठीक है';

  @override
  String get onTrip => 'यात्रा पर';

  @override
  String get onTripNotSharing => 'लोकेशन शेयर नहीं';

  @override
  String get openInMaps => 'मैप में खोलें';

  @override
  String get pause => 'रोकें';

  @override
  String get people => 'लोग';

  @override
  String get pilgrimsInBraj => 'ब्रज में यात्री';

  @override
  String get play => 'चलाएँ';

  @override
  String get poojaAarti => 'आरती';

  @override
  String get poojaAll => 'सभी';

  @override
  String get poojaDeity => 'ठाकुर जी';

  @override
  String get poojaIntro => 'ब्रज में दर्शन और पूजा का ज़रूरी सामान।';

  @override
  String get poojaItems => 'मंदिर स्टोर';

  @override
  String get poojaOffering => 'भोग व अर्पण';

  @override
  String get poojaSoon => 'स्थानीय दुकानों से ऑर्डर जल्द आ रहा है।';

  @override
  String get poojaTilak => 'तुलसी माला';

  @override
  String get profilePublicNote => 'आपका नाम और फ़ोटो आपकी रील्स और टिप्पणियों पर दिखते हैं।';

  @override
  String get profileSaved => 'प्रोफ़ाइल सहेजी गई';

  @override
  String get repeat => 'दोहराएँ';

  @override
  String get replay => 'फिर से चलाएँ';

  @override
  String get shareConsent => 'केवल आपके चुने परिवार वाले देख सकते हैं। कभी भी बंद करें।';

  @override
  String get shareLiveLocation => 'परिवार के साथ लाइव लोकेशन शेयर करें';

  @override
  String get shareWhatsApp => 'व्हाट्सऐप';

  @override
  String get shareWithGroup => 'मेरी यात्रा की लोकेशन शेयर करें';

  @override
  String get shareWithGroupSub => 'केवल यात्रा के दौरान इस समूह को दिखेगी';

  @override
  String get sharingOn => 'लाइव लोकेशन शेयर हो रही है';

  @override
  String get sharingPaused => 'लोकेशन शेयर करना रुका है';

  @override
  String get speaking => 'उत्तर बोल रहे हैं…';

  @override
  String get speakingPaused => 'रुका हुआ';

  @override
  String get startPilgrimage => 'अपनी यात्रा शुरू करें';

  @override
  String get startPilgrimageSub => 'हम आपको सूचित करेंगे, और आपकी अनुमति से परिवार साथ बना रहेगा।';

  @override
  String get startTrip => 'यात्रा शुरू करें';

  @override
  String get stop => 'बंद करें';

  @override
  String get stopListening => 'हो गया';

  @override
  String get textSize => 'अक्षर का आकार';

  @override
  String get tripEndedMsg =>
      'आपकी तीर्थयात्रा पूरी हो गई है। TirthNow के साथ यात्रा करने के लिए धन्यवाद!';

  @override
  String get tripHistory => 'यात्रा इतिहास';

  @override
  String get tripInProgress => 'यात्रा जारी है';

  @override
  String get tripStartedMsg =>
      'आपकी TirthNow तीर्थयात्रा शुरू हो गई है। आपकी यात्रा सुरक्षित और मंगलमय हो!';

  @override
  String get tripTitleHint => 'यात्रा का नाम (जैसे वृंदावन यात्रा)';

  @override
  String get uploadReel => 'रील अपलोड करें';

  @override
  String get voiceLangApp => 'ऐप की भाषा में बोलें';

  @override
  String get voiceReplies => 'बोलकर उत्तर';

  @override
  String get voiceSettings => 'आवाज़';

  @override
  String atPlace(String place) {
    return '$place पर';
  }

  @override
  String fromPlace(String place) {
    return 'कहाँ से: $place';
  }

  @override
  String lastUpdated(String time) {
    return 'अपडेट $time';
  }

  @override
  String startedAt(String time) {
    return 'शुरू: $time';
  }

  @override
  String familyInvite(String name, String code) {
    return 'हमारी तीर्थयात्रा देखने के लिए TirthNow परिवार समूह \"$name\" से जुड़ें 🙏 TirthNow खोलें → मेरी यात्राएँ → परिवार ट्रैकिंग → कोड से जुड़ें: $code';
  }

  @override
  String get yatraJourney => 'यात्रा जर्नी';

  @override
  String get yatraJourneySub =>
      'वॉइस गाइड, किराया और दर्शन सुझावों के साथ ब्रज यात्रा पड़ाव-दर-पड़ाव';

  @override
  String get rideYatraJourney => 'यात्रा जर्नी पर चलें';

  @override
  String get journeyStop => 'पड़ाव';

  @override
  String get journeyKm => 'किमी';

  @override
  String get journeyFare => 'किराया (अनुमान)';

  @override
  String get journeySpeed => 'गति';

  @override
  String get journeyPrev => 'पिछला पड़ाव';

  @override
  String get journeyNext => 'अगला पड़ाव';

  @override
  String get journeyStart => 'यात्रा शुरू करें';

  @override
  String get journeyContinue => 'जारी रखें';

  @override
  String get journeyRestart => 'फिर से चलें';

  @override
  String get voiceGuide => 'वॉइस गाइड';

  @override
  String get pilgrimTips => 'यात्री सुझाव';

  @override
  String get journeyNote =>
      'चित्रात्मक नक्शा, पैमाने पर नहीं। दूरी और किराया नमूना अनुमान हैं; दर्शन का समय हर मंदिर के पेज पर देखें।';

  @override
  String visitMins(int mins) {
    return 'लगभग $mins मिनट';
  }

  @override
  String nextStopIn(String km) {
    return 'अगला पड़ाव $km किमी';
  }

  @override
  String get heroTabTravel => 'यात्रा';

  @override
  String get heroTabPooja => 'पूजा';

  @override
  String get heroTabPlace => 'स्थान';

  @override
  String get heroTabTemple => 'मंदिर';

  @override
  String get heroTravelTitle => 'यात्रा';

  @override
  String get heroTravelSub => 'परिवार या समूह यात्रा की पूरी योजना एक ही जगह।';

  @override
  String get heroTravelCta => 'यात्रा प्लान करें';

  @override
  String get heroBrajGuide => 'तीर्थ AI';

  @override
  String get heroPickupDrop => 'पिकअप व ड्रॉप';

  @override
  String get heroPoojaTitle => 'पूजा व आरती';

  @override
  String get heroPoojaSub => 'आरती का समय, ऑडियो के साथ आरती और दर्शन बुकिंग।';

  @override
  String get heroPoojaCta => 'आरती देखें';

  @override
  String get heroAarti => 'आरती समय';

  @override
  String get heroLyrics => 'आरती व ऑडियो';

  @override
  String get heroDarshan => 'दर्शन';

  @override
  String get heroPlaceTitle => 'ब्रज के स्थान';

  @override
  String get heroPlaceSub => 'वृंदावन, मथुरा और गोवर्धन के मंदिर, कुंड और परिक्रमा मार्ग।';

  @override
  String get heroPlaceCta => 'यात्रा जर्नी शुरू करें';

  @override
  String get heroTemples => 'मंदिर';

  @override
  String get heroPlanTrip => 'यात्रा प्लान';

  @override
  String get heroStoreSub => 'प्रसाद, पोशाक, तुलसी माला और पूजा का सामान, मंदिर नगरी से।';

  @override
  String get heroStoreCta => 'मंदिर स्टोर देखें';

  @override
  String get heroPrasad => 'प्रसाद';

  @override
  String get heroGarland => 'माला';

  @override
  String get heroPoshak => 'पोशाक';

  @override
  String get heroDiya => 'दीया व धूप';

  @override
  String get heroTravelVideo => 'यात्रा वीडियो';

  @override
  String get aiTripPlanner => 'AI ट्रिप प्लानर';

  @override
  String get planYourYatraSub => 'ठहरने, सफ़र, दर्शन, आरती समय के साथ अपनी ब्रज यात्रा बनाएँ।';

  @override
  String get planTravellers => 'यात्री';

  @override
  String get planDateDays => 'तारीख़ व दिन';

  @override
  String get planTravel => 'सफ़र';

  @override
  String get planPace => 'गति व प्लान';

  @override
  String get planStops => 'आपके पड़ाव';

  @override
  String get cpUsernameRule => 'यूज़रनेम: 3-30 छोटे अक्षर, अंक, _ या .';

  @override
  String get cpPickInterest => 'कम से कम एक रुचि चुनें';

  @override
  String get cpIntBraj => 'ब्रज यात्रा';

  @override
  String get cpIntTips => 'यात्रा टिप्स';

  @override
  String get cpIntVlogs => 'यात्रा व्लॉग';

  @override
  String get cpIntFestivals => 'त्योहार व आयोजन';

  @override
  String get cpIntBhakti => 'भक्ति / कीर्तन';

  @override
  String get cpIntFood => 'स्थानीय भोजन';

  @override
  String get cpIntHistory => 'इतिहास व संस्कृति';

  @override
  String get cpIntOther => 'अन्य';

  @override
  String get cpAccountTitle => 'अकाउंट बनाएँ';

  @override
  String get cpAccountSub => 'TirthNow पर बनाना और शेयर करना शुरू करने के लिए साइन अप करें';

  @override
  String get cpWithGoogle => 'Google से जारी रखें';

  @override
  String get cpWithPhone => 'फ़ोन से जारी रखें';

  @override
  String get cpWithEmail => 'ईमेल से जारी रखें';

  @override
  String get cpSignInNote => 'साइन इन के बाद आप यहीं लौट आएँगे।';

  @override
  String get cpFemale => 'महिला';

  @override
  String get cpMale => 'पुरुष';

  @override
  String get cpOther => 'अन्य';

  @override
  String get cpUndisclosed => 'नहीं बताना';

  @override
  String get cpDetailsTitle => 'बुनियादी जानकारी';

  @override
  String get cpDetailsSub => 'अपने बारे में थोड़ा बताइए';

  @override
  String get cpUsername => 'यूज़रनेम';

  @override
  String cpUsernameHint(String name) {
    return 'यह आपका प्रोफ़ाइल लिंक होगा tirthnow.com/@$name';
  }

  @override
  String get cpDob => 'जन्म तिथि';

  @override
  String get cpDobHint => 'अपनी जन्म तिथि चुनें';

  @override
  String get cpGender => 'लिंग';

  @override
  String get cpGenderHint => 'लिंग चुनें';

  @override
  String get cpProfileTitle => 'अपनी प्रोफ़ाइल बनाएँ';

  @override
  String get cpProfileSub => 'दूसरों को आपको जानने में आसानी हो';

  @override
  String get cpAddPhoto => 'प्रोफ़ाइल फ़ोटो जोड़ें';

  @override
  String get cpBio => 'बायो (वैकल्पिक)';

  @override
  String get cpBioHint => 'जैसे: ब्रज यात्रा, मंदिर, यात्रा व भक्ति कंटेंट 🙏';

  @override
  String get cpLocation => 'स्थान';

  @override
  String get cpLocationHint => 'अपना शहर (जैसे मथुरा)';

  @override
  String get cpInterestsTitle => 'अपनी रुचियाँ चुनें';

  @override
  String get cpInterestsSub => 'वे विषय चुनें जिन पर आप बनाते या देखते हैं';

  @override
  String get cpInterests => 'रुचियाँ';

  @override
  String get cpReviewTitle => 'जाँचें व बनाएँ';

  @override
  String get cpReviewSub => 'प्रोफ़ाइल बनाने से पहले जानकारी जाँच लें';

  @override
  String get cpIntroTitle => 'अपनी TirthNow क्रिएटर प्रोफ़ाइल बनाएँ';

  @override
  String get cpIntroSub => 'अपनी यात्रा, दर्शन, टिप्स और ब्रज के अनुभव सबके साथ शेयर करें।';

  @override
  String get cpPointVideos => 'छोटे वीडियो बनाएँ व शेयर करें';

  @override
  String get cpPointCommunity => 'अपना भक्त समुदाय बनाएँ';

  @override
  String get cpPointFollowers => 'फ़ॉलोअर्स व जुड़ाव पाएँ';

  @override
  String get cpHaveProfile => 'मेरी प्रोफ़ाइल पहले से है';

  @override
  String get cpSignIn => 'साइन इन';

  @override
  String get cpDoneTitle => 'प्रोफ़ाइल बन गई!';

  @override
  String get cpDoneSub =>
      'TirthNow क्रिएटर्स समुदाय में स्वागत है। अपनी यात्रा और ब्रज के अनुभव शेयर करना शुरू करें।';

  @override
  String get cpGoProfile => 'मेरी प्रोफ़ाइल देखें';

  @override
  String get cpFirstPost => 'पहली पोस्ट बनाएँ';

  @override
  String get cpStepAccount => 'अकाउंट';

  @override
  String get cpStepDetails => 'जानकारी';

  @override
  String get cpStepProfile => 'प्रोफ़ाइल';

  @override
  String get cpStepInterests => 'रुचियाँ';

  @override
  String get guideOnline => 'ऑनलाइन · हिन्दी व English';

  @override
  String get guideTyping => 'लिख रहे हैं…';

  @override
  String get guideWelcome => 'राधे राधे! 🙏';

  @override
  String get guideToolScan => 'मंदिर पहचानें';

  @override
  String get guideToolPlan => 'यात्रा प्लान करें';

  @override
  String get guideToolAarti => 'आरती समय';

  @override
  String get guideTryAsking => 'ऐसे पूछें';

  @override
  String get guideListen => 'सुनें';

  @override
  String get gTagline => 'खोजें • जानें • अनुभव करें';

  @override
  String get gHello => 'मैं तीर्थ AI हूँ। आज मैं आपकी क्या मदद करूँ?';

  @override
  String get gHelloSub => 'मंदिर, आरती, दर्शन या यात्रा के बारे में कुछ भी पूछें।';

  @override
  String get gHint => 'मंदिरों के बारे में कुछ भी पूछें…';

  @override
  String get gTapToSpeak => 'बोलने के लिए दबाएँ';

  @override
  String get gAttach => 'जोड़ें';

  @override
  String get gHistory => 'आपकी बातचीत';

  @override
  String get gSignInHistory => 'अपनी बातचीत देखने के लिए साइन इन करें';

  @override
  String get gTempleInfo => 'मंदिर जानकारी';

  @override
  String get gAartiTimings => 'आरती समय';

  @override
  String get gTravelGuide => 'यात्रा गाइड';

  @override
  String get gMore => 'और';

  @override
  String get gGallery => 'गैलरी';

  @override
  String get gCamera => 'कैमरा';

  @override
  String get gLocation => 'लोकेशन';

  @override
  String get gTripPdf => 'यात्रा PDF';

  @override
  String get gHighlights => 'मुख्य बातें:';

  @override
  String get gViewOnMap => 'मैप पर देखें';

  @override
  String get gTempleDetails => 'मंदिर विवरण';

  @override
  String get gNearby => 'आपके पास के मंदिर';

  @override
  String get gNearbyAsk => 'मेरे पास कौन से मंदिर हैं?';

  @override
  String get gPhotoNoMatch => 'यह मंदिर पहचाना नहीं गया। सामने से साफ़ फ़ोटो लें।';

  @override
  String get gPromptAarti => 'आज की आरती का समय बताओ';

  @override
  String get gPromptTravel => 'वृंदावन, मथुरा और गोवर्धन में कैसे घूमें?';

  @override
  String get gPromptWear => 'दर्शन के लिए क्या पहनें?';

  @override
  String get gPromptParikrama => 'गोवर्धन परिक्रमा कितने किमी है?';

  @override
  String get gPromptFood => 'प्रेम मंदिर के पास अच्छा सात्विक भोजन?';

  @override
  String get gPromptFestival => 'ब्रज में आने वाले त्योहार कौन से हैं?';

  @override
  String get gPromptHolyPlaces => 'वृंदावन धाम के बारे में बताओ';

  @override
  String gAskAbout(String name) {
    return '$name के बारे में बताओ';
  }

  @override
  String gDham(String name) {
    return '$name धाम';
  }

  @override
  String gNextAarti(String name, String time) {
    return 'अगली आरती: $name, $time बजे';
  }

  @override
  String gKmAway(String km) {
    return '$km किमी दूर';
  }

  @override
  String get stCatThali => 'पूजा थाली';

  @override
  String get stCatDiya => 'दीया व धूप';

  @override
  String get stCatGarland => 'माला (फूल)';

  @override
  String get stCatPrasad => 'प्रसाद';

  @override
  String get stCatPoshak => 'पोशाक';

  @override
  String get stCatTilak => 'तुलसी माला';

  @override
  String get stCatIdols => 'मूर्तियाँ';

  @override
  String get stCatBooks => 'पुस्तकें';

  @override
  String get stCatOther => 'अन्य';

  @override
  String get stHeroTitle => 'ब्रज से पूजा का सामान';

  @override
  String get stHeroSub => 'वृंदावन की सत्यापित दुकानों से प्रसाद, पोशाक, दीया और बहुत कुछ';

  @override
  String get stSearch => 'प्रसाद, माला, पोशाक खोजें…';

  @override
  String get stTrust => 'सत्यापित स्थानीय दुकानें · दाम में 18% GST + 5% प्लेटफ़ॉर्म शुल्क शामिल';

  @override
  String get stEmpty => 'अभी यहाँ कुछ नहीं है';

  @override
  String get stCart => 'आपका कार्ट';

  @override
  String get stAdd => 'जोड़ें';

  @override
  String get stAddToCart => 'कार्ट में जोड़ें';

  @override
  String get stViewCart => 'कार्ट देखें';

  @override
  String get stInclTax => 'GST व शुल्क सहित';

  @override
  String get stSoldOut => 'स्टॉक ख़त्म';

  @override
  String get stPrice => 'दुकान का दाम';

  @override
  String get stTaxAndFee => 'GST 18% + प्लेटफ़ॉर्म शुल्क 5%';

  @override
  String get stYouPay => 'आप देंगे';

  @override
  String get stReplaceTitle => 'नया कार्ट शुरू करें?';

  @override
  String get stReplaceOk => 'नया कार्ट';

  @override
  String get stCartEmpty => 'आपका कार्ट ख़ाली है';

  @override
  String get stHowGet => 'कैसे लेना चाहेंगे?';

  @override
  String get stDelivery => 'डिलीवरी';

  @override
  String get stPickup => 'दुकान से लें';

  @override
  String get stPhone => 'मोबाइल नंबर';

  @override
  String get stPhoneInvalid => 'सही 10 अंकों का मोबाइल नंबर डालें';

  @override
  String get stAddress => 'मकान / कमरा, गली, पहचान';

  @override
  String get stAddressInvalid => 'पूरा पता डालें';

  @override
  String get stCity => 'शहर';

  @override
  String get stPincode => 'पिनकोड';

  @override
  String get stPickupNote => 'दुकान से लें; तैयार होने पर आपको संदेश मिलेगा।';

  @override
  String get stNotes => 'दुकान के लिए नोट (वैकल्पिक)';

  @override
  String get stCouponHint => 'कूपन कोड डालें';

  @override
  String get stApply => 'लगाएँ';

  @override
  String get stRemove => 'हटाएँ';

  @override
  String get stBill => 'बिल';

  @override
  String get stItemTotal => 'सामान का कुल';

  @override
  String get stCouponDiscount => 'कूपन छूट';

  @override
  String get stGst => 'GST (18%)';

  @override
  String get stPlatformFee => 'प्लेटफ़ॉर्म शुल्क (5%)';

  @override
  String get stToPay => 'कुल भुगतान';

  @override
  String get stPlaceOrder => 'ऑर्डर करें';

  @override
  String stItems(int n) {
    return '$n सामान';
  }

  @override
  String stOnlyLeft(int n) {
    return 'सिर्फ़ $n बचे';
  }

  @override
  String stOff(int n) {
    return '$n% छूट';
  }

  @override
  String stSold(int n) {
    return '$n बिके';
  }

  @override
  String stCouponApplied(String code) {
    return '$code लगा';
  }

  @override
  String stReplaceBody(String a, String b) {
    return 'आपके कार्ट में $a का सामान है। $b के लिए नया कार्ट शुरू करें?';
  }

  @override
  String get stayHotels => 'होटल';

  @override
  String get stayDharamshala => 'धर्मशाला';

  @override
  String get cabBike => 'बाइक';

  @override
  String get cabAuto => 'ऑटो';

  @override
  String get cabERickshaw => 'ई-रिक्शा';

  @override
  String get cabHatchback => 'कार (हैचबैक)';

  @override
  String get cabSedan => 'कार (सेडान)';

  @override
  String get cabSuv => 'कार (SUV)';

  @override
  String get cabTempo => 'टेम्पो ट्रैवलर';

  @override
  String get cabAll => 'सभी';

  @override
  String get cabCar => 'कार';

  @override
  String get heroAudio => 'आरती ऑडियो';

  @override
  String get placeMathura => 'मथुरा';

  @override
  String get placeVrindavan => 'वृंदावन';

  @override
  String get placeGovardhan => 'गोवर्धन';

  @override
  String get placeBarsana => 'बरसाना';

  @override
  String get placeGokul => 'गोकुल';

  @override
  String get placeNandgaon => 'नंदगाँव';

  @override
  String get plannerHeading => 'तीर्थनाउ के साथ अपनी यात्रा प्लान करें';

  @override
  String get stShopByCategory => 'श्रेणी के अनुसार खरीदें';

  @override
  String get stComingSoon => 'इस श्रेणी के उत्पाद जल्द आ रहे हैं। यहाँ मिलेंगे:';

  @override
  String get prohibited => 'वर्जित';

  @override
  String get whyFamous => 'क्यों प्रसिद्ध है';

  @override
  String get builtWhen => 'निर्माण';

  @override
  String get visitorsYear => 'हर साल श्रद्धालु';

  @override
  String get specialities => 'इस मंदिर की ख़ासियत';

  @override
  String get aartiAlertTitle => 'आरती शुरू होने पर सूचना दें';

  @override
  String get aartiAlertSub => 'हर आरती शुरू होते ही सूचना, ऐप बंद हो तब भी';

  @override
  String get aartiAlertOn => 'आरती शुरू होने पर आपको सूचना मिलेगी';

  @override
  String get aartiAlertOff => 'आरती सूचनाएँ बंद';

  @override
  String get arrival => 'आगमन';

  @override
  String get departure => 'वापसी';

  @override
  String get localTravel => 'स्थानीय यात्रा';

  @override
  String get localErickshaw => 'ई-रिक्शा';

  @override
  String get localCab => 'कैब';

  @override
  String get localWalk => 'पैदल';

  @override
  String get localOwn => 'अपना वाहन';

  @override
  String get currentLocation => 'वर्तमान स्थान';

  @override
  String get locationApprox => 'अनुमानित — सही पिकअप के लिए GPS चालू करें';

  @override
  String get locating => 'आपका स्थान ढूँढ रहे हैं…';

  @override
  String get whereTo => 'कहाँ जाना है?';

  @override
  String get searchPlaces => 'मंदिर, स्टेशन, घाट खोजें…';

  @override
  String get popularPlaces => 'लोकप्रिय स्थान';

  @override
  String get temples => 'मंदिर';

  @override
  String get heroMorpankh => 'मोरपंख';

  @override
  String get heroMurti => 'मूर्ति';

  @override
  String get panditJi => 'पंडित जी';

  @override
  String get panditHeroSub => 'पूजा, पाठ, ज्योतिष के लिए विद्वान पंडित जी बुक करें';

  @override
  String get panditPuja => 'पूजा';

  @override
  String get panditPath => 'पाठ';

  @override
  String get panditJyotish => 'ज्योतिष';

  @override
  String get panditPalmistry => 'हस्तरेखा';

  @override
  String get panditAstrology => 'राशिफल';

  @override
  String get panditPujaSub => 'कथा, हवन, गृह प्रवेश';

  @override
  String get panditPathSub => 'सुंदरकांड, भागवत, गीता';

  @override
  String get panditJyotishSub => 'कुंडली, मिलान, मुहूर्त';

  @override
  String get panditPalmistrySub => 'हस्तरेखा विचार';

  @override
  String get panditAstrologySub => 'राशि, अंक ज्योतिष, उपाय';

  @override
  String get panditTrust => 'ब्रज के सत्यापित पंडित · मूल्य + 18% GST + 5% प्लेटफ़ॉर्म शुल्क';

  @override
  String get panditEmpty => 'यहाँ अभी कोई सेवा नहीं है।';

  @override
  String panditHours(String h) {
    return '$h घंटे';
  }

  @override
  String panditMinutes(String m) {
    return '$m मिनट';
  }

  @override
  String get panditChooseDate => 'तारीख और समय चुनें';

  @override
  String get panditNoSlots => 'अगले दो हफ़्तों में कोई समय खाली नहीं।';

  @override
  String get panditWhere => 'कहाँ';

  @override
  String get panditAtHome => 'घर पर';

  @override
  String get panditAtTemple => 'मंदिर में';

  @override
  String get panditOnline => 'वीडियो कॉल';

  @override
  String get panditAddress => 'पूजा का पता';

  @override
  String get panditAddressRequired => 'पूरा पता लिखें';

  @override
  String get panditSankalp => 'संकल्प विवरण';

  @override
  String get panditSankalpHint => 'परिवार के सदस्यों के नाम, गोत्र, अवसर';

  @override
  String get panditBirthDetails => 'जन्म विवरण';

  @override
  String get panditBirthHint => 'हर व्यक्ति की जन्म तिथि, समय और स्थान';

  @override
  String get panditSamagriNote => 'बुकिंग के बाद पंडित जी आपको फ़ोन करके सामग्री सूची बताएँगे।';

  @override
  String panditBook(String price) {
    return '$price में बुक करें';
  }

  @override
  String get quickPandit => 'पंडित जी';

  @override
  String get heroTabPandit => 'पंडित जी';

  @override
  String get heroPanditTitle => 'पंडित जी';

  @override
  String get heroPanditSub => 'ब्रज के विद्वान पंडितों से पूजा, पाठ और ज्योतिष।';

  @override
  String get heroKundli => 'कुंडली';

  @override
  String get heroHavan => 'हवन';

  @override
  String get panditHeroTitle => 'पंडित जी बुक करें';

  @override
  String get panditSearch => 'पूजा, पाठ, कुंडली खोजें…';

  @override
  String get panditStep1 => 'पूजा या परामर्श चुनें';

  @override
  String get panditStep2 => 'तारीख, समय और स्थान चुनें';

  @override
  String get panditStep3 => 'पंडित जी फ़ोन करके पुष्टि करेंगे';

  @override
  String get panditOurPandits => 'हमारे पंडित जी';

  @override
  String get panditAllServices => 'सभी सेवाएँ';

  @override
  String get panditVerified => 'सत्यापित';

  @override
  String panditYears(String y) {
    return '$y+ वर्ष अनुभव';
  }

  @override
  String panditServicesCount(String n) {
    return '$n सेवाएँ';
  }

  @override
  String get panditInclTax => 'GST व शुल्क सहित';

  @override
  String get panditStepWhen => 'कब';

  @override
  String get panditStepWhere => 'कहाँ';

  @override
  String get panditStepDetails => 'विवरण';

  @override
  String get panditChooseTime => 'समय चुनें';

  @override
  String get panditAtHomeSub => 'पंडित जी आपके घर या होटल आएँगे';

  @override
  String get panditOnlineSub => 'आपके फ़ोन पर वीडियो कॉल';

  @override
  String get panditAtTempleSub => 'ब्रज में मंदिर या पंडित जी के स्थान पर';

  @override
  String get panditSummary => 'बुकिंग सारांश';

  @override
  String get panditDakshina => 'दक्षिणा';

  @override
  String get panditTaxes => 'GST और प्लेटफ़ॉर्म शुल्क';

  @override
  String get panditTotal => 'कुल';

  @override
  String panditPromise(String h) {
    return '$h घंटे पहले तक मुफ़्त रद्द करें। पंडित जी सामग्री सूची के साथ फ़ोन करेंगे।';
  }

  @override
  String get panditBack => 'पीछे';

  @override
  String get panditContinue => 'आगे';

  @override
  String get panditPayBook => 'भुगतान करें और बुक करें';

  @override
  String get panditPromiseNoFree => 'बुकिंग के बाद पंडित जी सामग्री सूची के साथ फ़ोन करेंगे।';

  @override
  String get chantRadhe => 'राधे राधे';

  @override
  String get chantRam => 'सिया राम';

  @override
  String get chantTap => 'जप के लिए टैप करें';

  @override
  String get chantReset => 'रीसेट';

  @override
  String chantMalas(int count) {
    return '$count माला';
  }

  @override
  String get chantTitle => 'जाप';

  @override
  String get chantGreeting => 'जय श्री राधे कृष्ण';

  @override
  String get chantHubSub => 'आपका रोज़ का जाप साथी';

  @override
  String get chantCounter => 'जाप काउंटर';

  @override
  String get chantCounterSub => 'माला काउंटर से जाप शुरू करें';

  @override
  String get chantAll => 'सभी मंत्र';

  @override
  String get chantMine => 'मेरा जाप';

  @override
  String get chantFavourites => 'पसंदीदा';

  @override
  String get chantContinue => 'अपनी साधना जारी रखें';

  @override
  String get chantRecommended => 'आज का सुझाव';

  @override
  String get chantPopular => 'लोकप्रिय';

  @override
  String get chantSearch => 'मंत्र या देवता खोजें';

  @override
  String get chantCatAll => 'सभी';

  @override
  String get chantCatNaam => 'नाम जाप';

  @override
  String get chantCatMantra => 'मंत्र';

  @override
  String get chantCatVedic => 'वैदिक';

  @override
  String get chantCount => 'गिनती';

  @override
  String get chantSetTarget => 'लक्ष्य';

  @override
  String get chantAuto => 'बोलकर जाप';

  @override
  String get chantAloudOn => 'बोलकर जाप चालू — हर पाठ गिना जा रहा है';

  @override
  String get chantTapHint => 'गिनने के लिए माला पर टैप करें';

  @override
  String get chantTimer => 'टाइमर';

  @override
  String get chantTimerOff => 'बंद';

  @override
  String get chantVibrate => 'कंपन';

  @override
  String get chantShare => 'साझा करें';

  @override
  String get chantMalaComplete => 'एक माला पूर्ण। राधे राधे!';

  @override
  String get chantToday => 'आज';

  @override
  String get chantTotal => 'कुल';

  @override
  String get chantStreakLabel => 'लगातार दिन';

  @override
  String get chantLast7 => 'पिछले 7 दिन';

  @override
  String get chantNoFavourites => 'किसी मंत्र पर दिल दबाएँ, वह यहाँ दिखेगा।';

  @override
  String get chantNoResults => 'कोई मंत्र नहीं मिला।';

  @override
  String get chantNoJapa => 'आपका जाप इतिहास यहाँ दिखेगा।';

  @override
  String get chantAllLink => 'सभी मंत्र';

  @override
  String chantProgress(int target, int count) {
    return 'लक्ष्य $target · पूर्ण $count';
  }

  @override
  String chantMinutes(int n) {
    return '$n मिनट';
  }

  @override
  String chantShareText(String mantra, int count) {
    return 'मैंने TirthNow पर $mantra का $count बार जाप किया।';
  }

  @override
  String get legalTitle => 'कानूनी जानकारी और नीतियाँ';

  @override
  String get legalLicences => 'ओपन-सोर्स लाइसेंस';

  @override
  String legalUpdated(String date) {
    return 'अंतिम अपडेट: $date';
  }

  @override
  String get legalNotAffiliated =>
      'TirthNow किसी मंदिर या मंदिर ट्रस्ट से संबद्ध या उनके द्वारा अनुमोदित नहीं है। मंदिरों के नाम और जानकारी यात्रियों के मार्गदर्शन के लिए दिखाए गए हैं।';

  @override
  String get disclaimerSos =>
      'SOS आपके चुने हुए संपर्कों को सूचना भेजता है। यह 112 या स्थानीय आपातकालीन सेवाओं का विकल्प नहीं है, और सूचना पहुँचना नेटवर्क पर निर्भर है।';

  @override
  String get disclaimerAi =>
      'AI के उत्तर अधूरे या गलत हो सकते हैं। आरती के समय मंदिर डेटाबेस से आते हैं और बदल सकते हैं; कृपया स्थानीय रूप से पुष्टि करें।';

  @override
  String get disclaimerPandit =>
      'पंडित, ज्योतिष और एस्ट्रोलॉजी सेवाएँ स्वतंत्र पंडितों द्वारा आध्यात्मिक मार्गदर्शन के लिए दी जाती हैं। किसी विशेष परिणाम का वादा नहीं किया जाता।';

  @override
  String get disclaimerTemple =>
      'जानकारी मार्गदर्शन के लिए है और बदल सकती है। TirthNow इस मंदिर या इसके ट्रस्ट से संबद्ध नहीं है।';

  @override
  String disclaimerMarketplace(String partner) {
    return '$partner द्वारा बेचा और पूरा किया गया, जो एक स्वतंत्र पार्टनर है। कीमत में GST और TirthNow प्लेटफ़ॉर्म शुल्क शामिल है।';
  }

  @override
  String get locationDisclosureTitle => 'अपनी लाइव लोकेशन साझा करें?';

  @override
  String get locationDisclosureBody =>
      'जब तक यह यात्रा चालू है, TirthNow आपकी लोकेशन लेता है और उन परिवार समूहों को दिखाता है जिन्हें आपने अनुमति दी है, और आपके द्वारा साझा किए गए ट्रैकिंग लिंक में भी। यात्रा खत्म करने या इसे बंद करने पर साझा करना रुक जाता है। लोकेशन का उपयोग विज्ञापनों के लिए नहीं होता।';

  @override
  String get locationAllow => 'अनुमति दें और शुरू करें';

  @override
  String get locationNotNow => 'बिना साझा किए शुरू करें';

  @override
  String get aartiAudioUnavailable => 'इस आरती की मंदिर की अधिकृत रिकॉर्डिंग जल्द आ रही है।';

  @override
  String chantYourTotal(int count) {
    return 'आपके जाप: $count';
  }

  @override
  String get chantTodays => 'आज के जाप';

  @override
  String get chantStartBtn => 'शुरू करें';

  @override
  String get chantStopBtn => 'रोकें';

  @override
  String get chantAutoOn => 'जाप चालू… अपने आप गिनती';

  @override
  String get walletTitle => 'वॉलेट और इनाम';

  @override
  String get walletSignIn =>
      'TirthNow सिक्के कमाने के लिए साइन इन करें: स्वागत बोनस, रोज़ चेक-इन और रेफ़रल।';

  @override
  String get walletCoins => 'TirthNow सिक्के';

  @override
  String get walletSpendSoon =>
      'चेकआउट पर कॉइन इस्तेमाल करें: 1 कॉइन = प्लेटफ़ॉर्म फ़ीस में 1 पैसा छूट।';

  @override
  String get walletDaily => 'रोज़ का चेक-इन';

  @override
  String walletDailySub(int coins, int bonus) {
    return 'हर दिन +$coins सिक्के, 7वें दिन +$bonus बोनस';
  }

  @override
  String walletDay(int n) {
    return 'दिन $n';
  }

  @override
  String walletCheckIn(int coins) {
    return 'चेक-इन करें · +$coins';
  }

  @override
  String walletCheckedIn(int coins) {
    return '+$coins सिक्के जुड़ गए। राधे राधे!';
  }

  @override
  String walletCheckedInToday(int streak) {
    return 'आज चेक-इन हो गया · $streak दिन लगातार';
  }

  @override
  String get walletRefer => 'रेफ़र करें और कमाएँ';

  @override
  String walletReferSub(int inviter, int friend) {
    return 'आपको $inviter सिक्के, आपके मित्र को $friend';
  }

  @override
  String walletInvited(int count) {
    return '$count मित्र आपके कोड से जुड़े';
  }

  @override
  String get walletInvite => 'आमंत्रित करें';

  @override
  String walletShareText(String code, int coins) {
    return 'ब्रज यात्रा के लिए TirthNow पर जुड़ें — लाइव आरती, ठहरना, पंडित जी और बहुत कुछ। मेरा कोड $code डालें और $coins सिक्के पाएँ: https://tirthnow.com';
  }

  @override
  String get walletHaveCode => 'मित्र का कोड है?';

  @override
  String walletHaveCodeSub(int coins, int days) {
    return '$coins सिक्के पाएँ। साइन-अप के $days दिनों के भीतर मान्य।';
  }

  @override
  String get walletCodeHint => 'रेफ़रल कोड';

  @override
  String get walletApply => 'लागू करें';

  @override
  String walletCodeApplied(int coins) {
    return 'कोड लागू: +$coins सिक्के';
  }

  @override
  String get walletHistory => 'सिक्कों का इतिहास';

  @override
  String get walletNoHistory => 'अभी कोई सिक्का नहीं।';

  @override
  String get copy => 'कॉपी करें';

  @override
  String get copied => 'कॉपी हो गया';

  @override
  String get chantPause => 'रोकें';

  @override
  String get chantResume => 'चलाएँ';

  @override
  String get chantSwitch => 'बदलें';

  @override
  String get chantPaused => 'रुका हुआ';

  @override
  String walletUseCoinsTitle(int coins) {
    return 'अपने $coins कॉइन इस्तेमाल करें?';
  }

  @override
  String get walletUseCoinsBody =>
      'कॉइन प्लेटफ़ॉर्म फ़ीस का हिस्सा चुकाते हैं (1 कॉइन = 1 पैसा)। अंतिम राशि भुगतान पर दिखेगी।';

  @override
  String get walletUseCoinsYes => 'कॉइन इस्तेमाल करें';

  @override
  String get walletUseCoinsNo => 'बिना कॉइन के भुगतान';

  @override
  String get chantPrev => 'पिछला जाप';

  @override
  String get chantNext => 'अगला जाप';

  @override
  String get chadhavaTitle => 'चढ़ावा';

  @override
  String get chadhavaSub => 'ब्रज के मंदिर में आपके नाम से फूल, भोग और दीप चढ़ाएँ';

  @override
  String get chadhavaStep1 => 'मंदिर चुनें';

  @override
  String get chadhavaStep2 => 'चढ़ावा चुनें';

  @override
  String get chadhavaStep3 => 'आपके नाम से संकल्प';

  @override
  String get chadhavaTemple => 'कहाँ चढ़ाएँ?';

  @override
  String get chadhavaOfferings => 'चढ़ावा';

  @override
  String get chadhavaAll => 'सभी';

  @override
  String get chadhavaSankalp => 'संकल्प विवरण';

  @override
  String get chadhavaName => 'संकल्प के लिए नाम';

  @override
  String get chadhavaGotra => 'गोत्र (वैकल्पिक)';

  @override
  String get chadhavaWish => 'आपकी प्रार्थना (वैकल्पिक)';

  @override
  String get chadhavaOffer => 'चढ़ावा अर्पित करें';

  @override
  String chadhavaItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n चढ़ावे',
      one: '1 चढ़ावा',
    );
    return '$_temp0';
  }

  @override
  String get chadhavaNeedTemple => 'पहले मंदिर चुनें';

  @override
  String get chadhavaNeedItem => 'कम से कम एक चढ़ावा जोड़ें';

  @override
  String get chadhavaNeedName => 'संकल्प के लिए नाम लिखें';

  @override
  String get chadhavaNote =>
      'हमारे सेवा साथी आपके संकल्प के साथ मंदिर में चढ़ावा अर्पित करते हैं; प्रसाद वहीं सेवकों में बाँटा जाता है।';

  @override
  String get chadhavaEmpty => 'अभी कोई चढ़ावा उपलब्ध नहीं है। कृपया जल्द फिर देखें।';

  @override
  String get chadhavaAdd => 'जोड़ें';

  @override
  String get panchangTitle => 'पंचांग';

  @override
  String get panchangSub => 'ब्रज के लिए तिथि, नक्षत्र और मुहूर्त';

  @override
  String get panchangToday => 'आज';

  @override
  String get panchangTithi => 'तिथि';

  @override
  String get panchangNakshatra => 'नक्षत्र';

  @override
  String get panchangYoga => 'योग';

  @override
  String get panchangKarana => 'करण';

  @override
  String get panchangVara => 'वार';

  @override
  String get panchangShukla => 'शुक्ल पक्ष';

  @override
  String get panchangKrishna => 'कृष्ण पक्ष';

  @override
  String get panchangSunrise => 'सूर्योदय';

  @override
  String get panchangSunset => 'सूर्यास्त';

  @override
  String panchangUntil(String time) {
    return '$time तक';
  }

  @override
  String panchangMonth(String month, int year) {
    return '$month · विक्रम संवत $year';
  }

  @override
  String get panchangGood => 'शुभ समय';

  @override
  String get panchangAvoid => 'वर्जित समय';

  @override
  String get panchangAbhijit => 'अभिजीत मुहूर्त';

  @override
  String get panchangBrahma => 'ब्रह्म मुहूर्त';

  @override
  String get panchangRahu => 'राहु काल';

  @override
  String get panchangYama => 'यमगंड';

  @override
  String get panchangGulika => 'गुलिक काल';

  @override
  String get panchangNote =>
      'मथुरा–वृंदावन के लिए आपके फ़ोन पर गणना की गई; समय में कुछ मिनट का अंतर हो सकता है। मुहूर्त तय करने से पहले पंडित जी से पूछें।';

  @override
  String get crowdTempleWise => 'मंदिर अनुसार भीड़';

  @override
  String crowdTotalNow(String count) {
    return 'अभी ब्रज के मंदिरों में $count लोग';
  }

  @override
  String get crowdLive => 'लाइव (Google Maps)';

  @override
  String get crowdEstimate => 'अनुमान';

  @override
  String crowdUpdatedAt(String time) {
    return '$time पर अपडेट';
  }

  @override
  String get crowdHigh => 'ज़्यादा';

  @override
  String get crowdModerate => 'मध्यम';

  @override
  String get crowdLow => 'कम';

  @override
  String crowdPeopleApprox(String people, String percent) {
    return '$people लोग · $percent% भीड़';
  }

  @override
  String get crowdNoteEstimate =>
      'सामान्य दिन और मंदिर की आम भीड़ के आधार पर अनुमान। Google Maps का लाइव डेटा जुड़ने पर दिखेगा। लोगों की संख्या अनुमानित है।';

  @override
  String get crowdNoteGoogle =>
      'भीड़ Google Maps के popular times से (जहाँ उपलब्ध हो लाइव, वरना इस घंटे का अनुमान)। लोगों की संख्या अनुमानित है।';

  @override
  String get quickMore => 'और';

  @override
  String get quickLess => 'कम';

  @override
  String get nearbyTitle => 'मेरे पास के मंदिर';

  @override
  String get nearbySub => 'आपके आस-पास के मंदिर: दूरी, लाइव भीड़ और Google Maps से रास्ता';

  @override
  String get nearbyCta => 'मंदिर खोजें';

  @override
  String get nearbyLocating => 'आपकी लोकेशन ढूँढ रहे हैं…';

  @override
  String get nearbyApprox =>
      'लोकेशन बंद है या अनुमति नहीं मिली, इसलिए वृंदावन के आस-पास के मंदिर दिखा रहे हैं। लोकेशन चालू करके नीचे खींचें।';

  @override
  String nearbyFound(int count) {
    return 'आपसे 50 किमी के अंदर $count मंदिर, सबसे पास वाले पहले';
  }

  @override
  String kmAway(String km) {
    return '$km किमी दूर';
  }

  @override
  String get bookingsSub => 'आपकी यात्रा की जानकारी एक नज़र में';

  @override
  String get noMoreBookings => 'और कोई बुकिंग नहीं';

  @override
  String get noBookingsYet => 'अभी कोई बुकिंग नहीं';

  @override
  String get bookNextTrip => 'TirthNow के साथ अपनी अगली यात्रा बुक करें';

  @override
  String get bookATrip => 'यात्रा बुक करें';

  @override
  String get tripDate => 'यात्रा की तारीख';

  @override
  String get tripDateTime => 'यात्रा की तारीख और समय';

  @override
  String get bookingDetails => 'बुकिंग विवरण';

  @override
  String get paymentStatus => 'भुगतान की स्थिति';

  @override
  String get tripCompleted => 'यात्रा पूरी हुई!';

  @override
  String get thanksForTravelling => 'TirthNow के साथ यात्रा करने के लिए धन्यवाद 🙏';

  @override
  String get discount => 'छूट';

  @override
  String get bookingFrom => 'कहाँ से';

  @override
  String get sendLinkToFamily => 'परिवार को लिंक भेजें';

  @override
  String get sendLinkHint =>
      'उन्हें WhatsApp या SMS से ट्रैकिंग लिंक मिलेगा। यह किसी भी ब्राउज़र में खुलता है, ऐप की ज़रूरत नहीं।';

  @override
  String get sendLink => 'लिंक भेजें';

  @override
  String get addFamilyContactsFirst => 'पहले परिवार के संपर्क जोड़ें';

  @override
  String get waitingForGps => 'पहली GPS लोकेशन का इंतज़ार…';

  @override
  String get whatsappUpdates => 'WhatsApp अपडेट';

  @override
  String get whatsappUpdatesHint => 'बुकिंग, पिकअप और ड्रॉप संदेश WhatsApp पर';

  @override
  String get emailUpdates => 'ईमेल अपडेट';

  @override
  String get emailUpdatesHint => 'बुकिंग और यात्रा संदेश ईमेल पर';

  @override
  String linkSentTo(String names) {
    return '$names को लिंक भेजा गया';
  }

  @override
  String locationStale(int mins) {
    return 'आख़िरी लोकेशन $mins मिनट पहले · पुरानी हो सकती है';
  }

  @override
  String get otpTooMany => 'बहुत ज़्यादा कोशिशें। कुछ मिनट बाद फिर कोशिश करें।';

  @override
  String get gAnswerLanguage => 'जवाब की भाषा';

  @override
  String get gAnswerAppLang => 'ऐप की भाषा';

  @override
  String get gModeChat => 'चैट';

  @override
  String get guideCallTitle => 'लाइव बात करें';

  @override
  String get guideCallConnecting => 'जुड़ रहे हैं…';

  @override
  String get guideCallListening => 'सुन रही हूँ… कभी भी बोलिए';

  @override
  String get guideCallSpeaking => 'गाइड बोल रही हैं';

  @override
  String get guideCallEnd => 'कॉल समाप्त';

  @override
  String get guideCallMute => 'म्यूट';

  @override
  String get guideCallUnmute => 'अनम्यूट';

  @override
  String get guideCallFailed => 'कॉल शुरू नहीं हो सकी। फिर से कोशिश करें।';

  @override
  String get guideCallStart => 'कॉल शुरू करें';

  @override
  String get guideCallHint =>
      'भारत के किसी भी मंदिर, खासकर ब्रज के बारे में पूछिए। आप बीच में कभी भी टोक सकते हैं।';

  @override
  String get guideCallName => 'तीर्थ नाउ गाइड';

  @override
  String get guideCallLive => 'लाइव';

  @override
  String get guideCallReady => 'बात करने के लिए तैयार';

  @override
  String get guideCallTry => 'आप पूछ सकते हैं';

  @override
  String get guideCallQ1 => 'बांके बिहारी कब जाना अच्छा है?';

  @override
  String get guideCallQ2 => 'गोवर्धन की कथा सुनाइए';

  @override
  String get guideCallQ3 => 'काशी में कौन से मंदिर देखें?';

  @override
  String get ridePickupHint => 'पिकअप स्थान';

  @override
  String get rideDropHint => 'कहाँ जाना है?';

  @override
  String get rideNoResults => 'कोई जगह नहीं मिली। दूसरा नाम लिखें या मैप पर चुनें।';

  @override
  String get rideSetOnMap => 'मैप पर जगह चुनें';

  @override
  String get ridePopular => 'लोकप्रिय जगहें';

  @override
  String get rideDroppedPin => 'चुनी हुई जगह';

  @override
  String get rideMapNeedsKey => 'Google Maps key जुड़ते ही लाइव मैप दिखेगा।';

  @override
  String get rideConfirmLocation => 'जगह पक्की करें';

  @override
  String get rideGreeting => 'ब्रज में कहीं भी सवारी';

  @override
  String get rideNow => 'अभी चलें';

  @override
  String get rideSchedule => 'समय चुनें';

  @override
  String get noCabs => 'इस रास्ते पर अभी कोई सवारी उपलब्ध नहीं है।';

  @override
  String get ridePayOnline => 'ऑनलाइन भुगतान · किराया पहले से तय';

  @override
  String get rideChoose => 'सवारी चुनें';

  @override
  String get rideFinding => 'ड्राइवर ढूँढ रहे हैं…';

  @override
  String get rideFindingSub => 'पास के ड्राइवरों को आपका अनुरोध दिख रहा है';

  @override
  String get rideDriverComing => 'ड्राइवर आ रहे हैं';

  @override
  String get rideShareOtp => 'सवारी शुरू करने के लिए ड्राइवर को OTP बताएँ';

  @override
  String get rideOnTrip => 'जा रहे हैं';

  @override
  String get rideDone => 'आप पहुँच गए। जय श्री कृष्ण!';

  @override
  String get rideCancelled => 'सवारी रद्द';

  @override
  String get ridePaying => 'भुगतान पूरा हो रहा है…';

  @override
  String get rideDriver => 'आपके ड्राइवर';

  @override
  String get rideOtp => 'सवारी OTP';

  @override
  String get rideCancel => 'सवारी रद्द करें';

  @override
  String get rideRate => 'सवारी को रेट करें';

  @override
  String rideBook(String vehicle) {
    return '$vehicle बुक करें';
  }

  @override
  String rideMinAway(int minutes) {
    return '$minutes मिनट दूर';
  }

  @override
  String rideDropBy(String time) {
    return '$time तक पहुँचें';
  }

  @override
  String get foodWhere => 'वृंदावन · मथुरा · ब्रज';

  @override
  String get foodSearch => 'रेस्टोरेंट या व्यंजन खोजें';

  @override
  String get foodPromoTitle => 'मंदिरों के पास शुद्ध सात्विक भोजन';

  @override
  String get foodPromoSub => 'पहले ऑर्डर करें, दर्शन के बाद गरम लें';

  @override
  String get foodOnYourMind => 'आज क्या खाएँगे?';

  @override
  String get foodNearest => 'सबसे पास';

  @override
  String get foodOpenNow => 'ऑर्डर ले रहे हैं';

  @override
  String get foodPickupReady => 'पहले ऑर्डर · पिकअप';

  @override
  String get foodClosed => 'अभी ऑर्डर बंद';

  @override
  String get foodJain => 'जैन';

  @override
  String get foodCheckout => 'आगे बढ़ें';

  @override
  String get tourMenu => 'ऐप टूर';

  @override
  String get tourSkip => 'छोड़ें';

  @override
  String get tourNext => 'आगे';

  @override
  String get tourStart => 'शुरू करें · राधे राधे';

  @override
  String get tourTryIt => 'अभी देखें';

  @override
  String get tourTemplesTitle => 'मंदिर और लाइव आरती';

  @override
  String get tourTemplesBody =>
      'ब्रज के हर मंदिर की अगली आरती, इतिहास, वर्जित चीज़ें और रास्ता। घंटी चालू करें, आरती शुरू होते ही सूचना मिलेगी।';

  @override
  String get tourCrowdTitle => 'लाइव भीड़';

  @override
  String get tourCrowdBody =>
      'देखें अभी किस मंदिर में कितनी भीड़ है — ज़्यादा, मध्यम या कम — और शांत समय पर दर्शन करें।';

  @override
  String get tourGuideTitle => 'AI गाइड और वॉइस कॉल';

  @override
  String get tourGuideBody =>
      'ब्रज और भारत के मंदिरों के बारे में लिखकर या बोलकर पूछें, फोटो स्कैन करें, या गाइड को कॉल करके बात करें।';

  @override
  String get tourJaapTitle => 'जाप, आरती और पंचांग';

  @override
  String get tourJaapBody =>
      'समुदाय काउंटर के साथ राधे राधे जपें, आरती साथ गाएँ और आज की तिथि देखें।';

  @override
  String get tourChadhavaTitle => 'चढ़ावा और मंदिर स्टोर';

  @override
  String get tourChadhavaBody =>
      'अपने नाम से फूल, भोग या दीप दान चढ़ाएँ, और पोशाक, मूर्तियाँ व पूजा सामग्री खरीदें।';

  @override
  String get tourBookTitle => 'ठहरना, भोजन और कैब';

  @override
  String get tourBookBody =>
      'होटल और धर्मशाला बुक करें, सात्विक भोजन पहले ऑर्डर करें और तय किराये पर ब्रज में कहीं भी जाएँ।';

  @override
  String get tourPanditTitle => 'पंडित जी';

  @override
  String get tourPanditBody =>
      'पूजा, पाठ या ज्योतिष परामर्श बुक करें — घर पर, मंदिर में या ऑनलाइन।';

  @override
  String get tourSafetyTitle => 'मेरी यात्रा, परिवार और SOS';

  @override
  String get tourSafetyBody =>
      'परिवार के साथ यात्रा साझा करें, भीड़ में एक-दूसरे को देखें और ज़रूरत पड़ने पर SOS दबाएँ।';

  @override
  String foodCount(int count) {
    return 'आपके पास $count रेस्टोरेंट';
  }

  @override
  String foodFrom(String price) {
    return '$price से व्यंजन';
  }

  @override
  String foodItems(int count) {
    return '$count आइटम';
  }

  @override
  String get aartiFeatured => 'आज की आरती';

  @override
  String get aartiAll => 'सभी';

  @override
  String get aartiListen => 'सुनें';

  @override
  String aartiVerseCount(int count) {
    return '$count पद';
  }

  @override
  String get aartiNowSinging => 'अभी गायन';

  @override
  String get tripsMore => 'यात्रा के लिए और';

  @override
  String tripsDone(int count) {
    return '$count यात्राएँ पूरी';
  }

  @override
  String get aartiHeroSub => 'श्रीकृष्ण और सभी देवताओं की पावन आरतियों से दिव्य अनुभूति पाएँ';

  @override
  String get aartiTabAll => 'सभी आरती';

  @override
  String get aartiTabFav => 'पसंदीदा';

  @override
  String get aartiSearch => 'आरती खोजें…';

  @override
  String get aartiLyrics => 'बोल';

  @override
  String get aartiAudio => 'ऑडियो';

  @override
  String get aartiNoFav => 'आरती पर दिल दबाकर उसे यहाँ सहेजें';

  @override
  String get aartiNoResults => 'कोई आरती नहीं मिली';

  @override
  String get aartiFilterDeity => 'देवता से छाँटें';

  @override
  String get tripsHeroSub => 'अपनी अगली ब्रज यात्रा की योजना बनाएँ';

  @override
  String get tripsTagline => 'यात्रा • खोज • भक्ति';

  @override
  String get guideCallUnavailable =>
      'वॉइस गाइड अभी उपलब्ध नहीं है। कृपया बाद में फिर कोशिश करें, या AI गाइड में अपना सवाल लिखें।';

  @override
  String get liveTitle => 'लाइव आरती दर्शन';

  @override
  String get liveSub => 'ब्रज के मंदिरों की आरती उनके अपने YouTube चैनल पर लाइव देखें।';

  @override
  String get liveNote => 'स्ट्रीम मंदिरों के अपने YouTube चैनल से आती है और ऐप में ही चलती है।';

  @override
  String get liveWatch => 'लाइव देखें';

  @override
  String get liveBadge => 'लाइव';

  @override
  String get liveBannerTitle => 'ब्रज से लाइव आरती';

  @override
  String get liveBannerSub => 'बांके बिहारी · इस्कॉन · चंद्रोदय';

  @override
  String get liveTempleAction => 'लाइव';

  @override
  String get liveOpenYoutube => 'YouTube में खोलें';

  @override
  String get livePlayerHint =>
      'अगर मंदिर अभी लाइव नहीं है तो प्लेयर बताएगा; हाल की आरतियों के लिए YouTube में खोलें दबाएँ।';

  @override
  String get liveMore => 'और लाइव दर्शन';

  @override
  String get liveHomeTitle => 'ब्रज लाइव दर्शन';

  @override
  String get liveBadgeChip => 'लाइव';

  @override
  String get liveChipAarti => 'आरती';

  @override
  String get liveChipDarshan => 'दर्शन';

  @override
  String get liveChipKirtan => 'कीर्तन';

  @override
  String get liveChipLibrary => 'संग्रह';

  @override
  String get liveNow => 'अभी लाइव';

  @override
  String get liveTemples => 'लाइव मंदिर';

  @override
  String get liveAlertsTitle => 'रोज़ की आरती सूचना';

  @override
  String get liveAlertsSub => 'मंदिर खोलें और उसकी आरती सूचना चालू करें';

  @override
  String get profileSectionApp => 'ऐप और पसंद';

  @override
  String get profileSectionSafety => 'सुरक्षा और सहायता';

  @override
  String get profileSectionAccount => 'खाता';

  @override
  String get profileSosSub => 'आपात स्थिति में तुरंत मदद';

  @override
  String get sankalpTitle => 'संकल्प सेवा';

  @override
  String get sankalpTagline =>
      'आपकी मनोकामना, गिरिराज जी के सामने पंडित जी द्वारा मंत्र जाप के साथ';

  @override
  String get sankalpChoose => 'अपना संकल्प चुनें';

  @override
  String get sankalpChooseService => 'संकल्प कहाँ लिया जाएगा';

  @override
  String get sankalpMantraTitle => 'मंत्र और जाप विधि';

  @override
  String sankalpJapCount(String count) {
    return '$count जाप';
  }

  @override
  String sankalpByPandit(String name) {
    return '$name द्वारा';
  }

  @override
  String get sankalpNoMantra => 'इस संकल्प का मंत्र पंडित जी चुनेंगे और सेवा से पहले आपको बताएँगे।';

  @override
  String get sankalpDetails => 'बुकिंग विवरण';

  @override
  String get sankalpName => 'भक्त का नाम *';

  @override
  String get sankalpGotra => 'गोत्र';

  @override
  String get sankalpWish => 'मनोकामना';

  @override
  String get sankalpDate => 'पूजा तिथि';

  @override
  String get sankalpTime => 'समय';

  @override
  String get sankalpFee => 'सेवा शुल्क';

  @override
  String get sankalpContinue => 'आगे बढ़ें';

  @override
  String get sankalpTrust => 'मंदिर द्वारा पुष्टि • सुरक्षित बुकिंग';

  @override
  String get sankalpNone => 'अभी कोई संकल्प सेवा उपलब्ध नहीं है। कृपया जल्द फिर देखें।';

  @override
  String get sankalpPickCategory => 'पहले संकल्प चुनें';

  @override
  String get sankalpPickSlot => 'तिथि और समय चुनें';

  @override
  String get sankalpHomeLine => 'गिरिराज जी सेवा →';

  @override
  String get sankalpNotesName => 'नाम';

  @override
  String get abhTitle => 'गिरिराज जी अभिषेक सेवा';

  @override
  String get abhPlace => 'दानघाटी मंदिर · गोवर्धन';

  @override
  String get abhDeity => 'श्री गिरिराज जी महाराज';

  @override
  String get abhSub => 'दानघाटी मंदिर में अभिषेक कराएँ और श्री गिरिराज जी महाराज का आशीर्वाद पाएँ।';

  @override
  String get abhFrom => 'शुरुआत';

  @override
  String get abhIncluded => 'सेवा में शामिल';

  @override
  String get abhGanga => 'गंगा जल से अभिषेक';

  @override
  String get abhRabdi => 'रबड़ी से अभिषेक';

  @override
  String get abhItar => 'इत्र समर्पण';

  @override
  String get abhLive => 'लाइव वीडियो दर्शन';

  @override
  String get abhRecording => 'वीडियो रिकॉर्डिंग';

  @override
  String get abhPrasad => 'प्रसाद और आशीर्वाद';

  @override
  String get abhPackage => 'स्टैंडर्ड अभिषेक सेवा';

  @override
  String get abhPackageSub => 'गंगा जल, रबड़ी, इत्र + लाइव दर्शन और रिकॉर्डिंग';

  @override
  String get abhAtTemple => 'दानघाटी मंदिर में सेवा';

  @override
  String get abhSecure => '100% सुरक्षित भुगतान';

  @override
  String get abhPickDate => 'तिथि चुनें और बुक करें';

  @override
  String get abhBook => 'अभी बुक करें';

  @override
  String get abhCard => 'दानघाटी मंदिर में अभिषेक, लाइव दर्शन';

  @override
  String get abhNone => 'अभिषेक सेवा अभी उपलब्ध नहीं है। कृपया जल्द फिर देखें।';

  @override
  String get aiPandit => 'एआई पंडित जी';

  @override
  String get panditCallTitle => 'पूजा · पाठ · ज्योतिष · हस्तरेखा';

  @override
  String get panditCallHint =>
      'पूजा विधि, पाठ, कुंडली, ग्रह दोष, हस्तरेखा या कौन-सी सेवा आपके लिए सही है — पंडित जी से पूछिए। आप कभी भी बीच में बोल सकते हैं।';

  @override
  String get panditCallSpeaking => 'पंडित जी बोल रहे हैं';

  @override
  String get panditCallQ1 => 'गृह प्रवेश के लिए कौन-सी पूजा?';

  @override
  String get panditCallQ2 => 'साढ़े साती का मुझ पर क्या असर?';

  @override
  String get panditCallQ3 => 'मेरी हृदय रेखा बताइए';

  @override
  String walletWorth(String amount) {
    return 'चेकआउट पर $amount की छूट';
  }

  @override
  String get walletStreakLabel => 'दिन लगातार';

  @override
  String get walletFriendsLabel => 'मित्र';

  @override
  String get walletEarnedLabel => 'कमाए';

  @override
  String get walletWays => 'सिक्के कमाने के तरीके';

  @override
  String get walletWayCheckIn => 'रोज़ चेक-इन';

  @override
  String get walletWayInvite => 'मित्र को बुलाएँ';

  @override
  String get walletWayWelcome => 'स्वागत उपहार';

  @override
  String walletBonusIn(int days, int bonus) {
    return '+$bonus बोनस में $days दिन बाकी';
  }

  @override
  String get walletFilterAll => 'सभी';

  @override
  String get walletFilterIn => 'कमाए';

  @override
  String get walletFilterOut => 'खर्च';

  @override
  String get regStepDetails => 'आपकी जानकारी';

  @override
  String get regStepVerify => 'सत्यापन';

  @override
  String get regPerkCoins => 'स्वागत सिक्के';

  @override
  String get regPerkSeva => 'सेवा और ठहरना बुक करें';

  @override
  String get regPerkFamily => 'परिवार की सुरक्षा';
}
