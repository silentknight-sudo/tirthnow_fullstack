// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'तीर्थनाउ पार्टनर';

  @override
  String get emptyList => 'अभी यहाँ कुछ नहीं है';

  @override
  String get errorOffline => 'आप ऑफ़लाइन हैं। कनेक्शन जाँचें।';

  @override
  String get errorGeneric => 'कुछ गड़बड़ हुई। फिर से कोशिश करें।';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get save => 'सेव करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get add => 'जोड़ें';

  @override
  String get edit => 'बदलें';

  @override
  String get next => 'आगे बढ़ें';

  @override
  String get back => 'पीछे';

  @override
  String get saved => 'सेव हो गया';

  @override
  String get required => 'ज़रूरी है';

  @override
  String get invalidValue => 'यह मान जाँचें';

  @override
  String get loginTitle => 'तीर्थयात्रियों के साथ अपना व्यापार बढ़ाएँ';

  @override
  String get loginSub => 'कैब, ठहरना, भोजनालय और मंदिर स्टोर — ब्रज के लिए एक पार्टनर ऐप।';

  @override
  String get phoneLabel => 'मोबाइल नंबर';

  @override
  String get phoneHint => '10 अंकों का मोबाइल नंबर';

  @override
  String get sendOtp => 'OTP भेजें';

  @override
  String get otpLabel => '6 अंकों का OTP';

  @override
  String otpSentTo(String phone) {
    return '$phone पर OTP भेजा गया';
  }

  @override
  String get mockOtpHint => 'डेमो मोड: 123456 डालें';

  @override
  String get verify => 'सत्यापित करें';

  @override
  String get changeNumber => 'नंबर बदलें';

  @override
  String get language => 'English';

  @override
  String get obChooseTitle => 'आप कौन-सी सेवा देते हैं?';

  @override
  String get obChooseSub => 'एक चुनें। दूसरा व्यवसाय बाद में जोड़ सकते हैं।';

  @override
  String get svcCab => 'कैब और टैक्सी';

  @override
  String get svcCabSub => 'बाइक, ऑटो और कार की सवारी';

  @override
  String get svcHotel => 'होटल';

  @override
  String get svcHotelSub => 'ठहरने में दिखने वाले कमरे';

  @override
  String get svcDharamshala => 'धर्मशाला';

  @override
  String get svcDharamshalaSub => 'यात्री विश्राम गृह, ठहरने में';

  @override
  String get svcRestaurant => 'भोजनालय';

  @override
  String get svcRestaurantSub => 'सात्विक भोजन, ऑर्डर';

  @override
  String get svcStore => 'मंदिर स्टोर';

  @override
  String get svcStoreSub => 'पूजा सामग्री, प्रसाद, पोशाक';

  @override
  String get obBusinessTitle => 'व्यवसाय की जानकारी';

  @override
  String get displayName => 'व्यवसाय का नाम (यात्रियों को दिखेगा)';

  @override
  String get legalName => 'कानूनी नाम (PAN के अनुसार)';

  @override
  String get city => 'शहर';

  @override
  String get pan => 'PAN';

  @override
  String get gstin => 'GSTIN (वैकल्पिक)';

  @override
  String get createAccount => 'पार्टनर खाता बनाएँ';

  @override
  String get kycTitle => 'व्यवसाय सत्यापित करें';

  @override
  String get kycSub => 'साफ़ फ़ोटो अपलोड करें। लाइव होने से पहले हर दस्तावेज़ जाँचा जाता है।';

  @override
  String get kycHow => 'सत्यापन कैसे होता है';

  @override
  String get kycHowBody =>
      '1. PAN और GSTIN सरकारी रिकॉर्ड से मिलाए जाते हैं।\n2. आधार आपकी अनुमति से DigiLocker / e-KYC से सत्यापित होता है।\n3. लाइसेंस (FSSAI, ट्रेड लाइसेंस, RC, ड्राइविंग लाइसेंस) हमारी टीम जाँचती है।\n4. बैंक खाता ₹1 के टेस्ट जमा से पक्का होता है।\nडेमो मोड में दस्तावेज़ तुरंत स्वीकार होते हैं।';

  @override
  String get docPan => 'PAN कार्ड';

  @override
  String get docAadhaar => 'आधार कार्ड';

  @override
  String get docGst => 'GST प्रमाणपत्र';

  @override
  String get docFssai => 'FSSAI लाइसेंस';

  @override
  String get docTradeLicense => 'ट्रेड लाइसेंस';

  @override
  String get docRc => 'वाहन RC';

  @override
  String get docDrivingLicence => 'ड्राइविंग लाइसेंस';

  @override
  String get docPermit => 'परमिट';

  @override
  String get docOther => 'अन्य दस्तावेज़';

  @override
  String get upload => 'अपलोड';

  @override
  String get uploaded => 'अपलोड हुआ';

  @override
  String get docApproved => 'सत्यापित';

  @override
  String get docRejected => 'अस्वीकृत';

  @override
  String get docPending => 'जाँच में';

  @override
  String get bankTitle => 'भुगतान बैंक खाता';

  @override
  String get accountHolder => 'खाताधारक का नाम';

  @override
  String get accountNumber => 'खाता संख्या';

  @override
  String get ifsc => 'IFSC';

  @override
  String get addBank => 'बैंक खाता जोड़ें';

  @override
  String get submitKyc => 'सत्यापन के लिए भेजें';

  @override
  String missingDocs(String docs) {
    return 'अभी चाहिए: $docs';
  }

  @override
  String get waitingTitle => 'मंज़ूरी का इंतज़ार';

  @override
  String get waitingBody =>
      'धन्यवाद! हमारी टीम आपके दस्तावेज़ जाँच रही है। मंज़ूरी मिलते ही आप यात्रियों को दिखेंगे।';

  @override
  String get rejectedTitle => 'कुछ दस्तावेज़ ठीक करने हैं';

  @override
  String get fixDocs => 'दस्तावेज़ ठीक करें';

  @override
  String get suspendedTitle => 'खाता निलंबित';

  @override
  String get checkStatus => 'स्थिति देखें';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get tabDashboard => 'डैशबोर्ड';

  @override
  String get tabOrders => 'ऑर्डर';

  @override
  String get tabListings => 'लिस्टिंग';

  @override
  String get tabMore => 'और';

  @override
  String hello(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String get live => 'यात्रियों के लिए लाइव';

  @override
  String get days7 => '7 दिन';

  @override
  String get days30 => '30 दिन';

  @override
  String get days90 => '90 दिन';

  @override
  String get earnings => 'आपकी कमाई';

  @override
  String get earningsNote =>
      '5% प्लेटफ़ॉर्म शुल्क के बाद। वसूला गया GST फ़ाइलिंग के लिए आपको मिलता है।';

  @override
  String get statOrders => 'ऑर्डर';

  @override
  String get statGross => 'कुल बिक्री';

  @override
  String get statAvg => 'औसत ऑर्डर';

  @override
  String get statDiscounts => 'कूपन छूट';

  @override
  String get salesTrend => 'रोज़ की कमाई';

  @override
  String get topItems => 'सबसे ज़्यादा बिकने वाले';

  @override
  String get ratings => 'ग्राहक रेटिंग';

  @override
  String ratingCount(String count) {
    return '$count रेटिंग';
  }

  @override
  String get seeReviews => 'समीक्षाएँ देखें';

  @override
  String get ordersPending => 'नए';

  @override
  String get ordersActive => 'चालू';

  @override
  String get ordersDone => 'पूरे';

  @override
  String get ordersCancelled => 'रद्द';

  @override
  String get accept => 'स्वीकार';

  @override
  String get reject => 'अस्वीकार';

  @override
  String get start => 'शुरू करें';

  @override
  String get complete => 'पूरा करें';

  @override
  String get rejectReason => 'कारण';

  @override
  String youGet(String amount) {
    return 'आपको मिलेगा $amount';
  }

  @override
  String customerPays(String amount) {
    return 'यात्री देगा $amount';
  }

  @override
  String get priceNote => 'यात्रियों को आपकी कीमत + 18% GST + 5% प्लेटफ़ॉर्म शुल्क दिखता है।';

  @override
  String get basePrice => 'आपकी कीमत (₹)';

  @override
  String get vehicles => 'वाहन';

  @override
  String get fares => 'किराया';

  @override
  String get addVehicle => 'वाहन जोड़ें';

  @override
  String get vehicleClass => 'वाहन प्रकार';

  @override
  String get regNo => 'रजिस्ट्रेशन नंबर';

  @override
  String get model => 'मॉडल';

  @override
  String get seats => 'सीटें';

  @override
  String get driverName => 'ड्राइवर का नाम';

  @override
  String get baseFare => 'बेस किराया (₹)';

  @override
  String get perKm => 'प्रति किमी (₹)';

  @override
  String get perMin => 'प्रति मिनट (₹)';

  @override
  String get minFare => 'न्यूनतम किराया (₹)';

  @override
  String get nightPct => 'रात्रि अधिभार %';

  @override
  String get setFare => 'किराया तय करें';

  @override
  String get cabBike => 'बाइक';

  @override
  String get cabAuto => 'ऑटो';

  @override
  String get cabERickshaw => 'ई-रिक्शा';

  @override
  String get cabHatchback => 'हैचबैक';

  @override
  String get cabSedan => 'सेडान';

  @override
  String get cabSuv => 'SUV';

  @override
  String get cabTempo => 'टेम्पो ट्रैवलर';

  @override
  String get properties => 'प्रॉपर्टी';

  @override
  String get addProperty => 'प्रॉपर्टी जोड़ें';

  @override
  String get propertyName => 'प्रॉपर्टी का नाम';

  @override
  String get address => 'पता';

  @override
  String get roomTypes => 'कमरे के प्रकार';

  @override
  String get addRoomType => 'कमरे का प्रकार जोड़ें';

  @override
  String get roomName => 'कमरे का नाम';

  @override
  String get maxGuests => 'अधिकतम मेहमान';

  @override
  String get totalRooms => 'कमरे';

  @override
  String get perNight => 'प्रति रात';

  @override
  String get published => 'प्रकाशित';

  @override
  String get hidden => 'छिपा हुआ';

  @override
  String get restaurants => 'भोजनालय';

  @override
  String get addRestaurant => 'भोजनालय जोड़ें';

  @override
  String get restaurantName => 'भोजनालय का नाम';

  @override
  String get pureVeg => 'शुद्ध शाकाहारी';

  @override
  String get satvik => 'सात्विक (बिना प्याज़-लहसुन)';

  @override
  String get menu => 'मेन्यू';

  @override
  String get addMenuItem => 'व्यंजन जोड़ें';

  @override
  String get dishName => 'व्यंजन का नाम';

  @override
  String get category => 'श्रेणी';

  @override
  String get jain => 'जैन';

  @override
  String get available => 'उपलब्ध';

  @override
  String get products => 'उत्पाद';

  @override
  String get addProduct => 'उत्पाद जोड़ें';

  @override
  String get productName => 'उत्पाद का नाम';

  @override
  String get description => 'विवरण';

  @override
  String get mrp => 'MRP (₹, वैकल्पिक)';

  @override
  String get stock => 'स्टॉक';

  @override
  String get unit => 'इकाई (पीस, पैक, किग्रा)';

  @override
  String get addPhoto => 'फ़ोटो जोड़ें';

  @override
  String inStock(String n) {
    return '$n स्टॉक में';
  }

  @override
  String sold(String n) {
    return '$n बिके';
  }

  @override
  String get delete => 'हटाएँ';

  @override
  String get catPoojaThali => 'पूजा थाली';

  @override
  String get catDiyaDhoop => 'दीया और धूप';

  @override
  String get catGarland => 'माला';

  @override
  String get catPrasad => 'प्रसाद';

  @override
  String get catPoshak => 'पोशाक';

  @override
  String get catTilakMala => 'तिलक और माला';

  @override
  String get catIdols => 'मूर्तियाँ';

  @override
  String get catBooks => 'पुस्तकें';

  @override
  String get catOther => 'अन्य';

  @override
  String get coupons => 'कूपन';

  @override
  String get couponsSub => 'ज़्यादा यात्री लाने के लिए छूट दें';

  @override
  String get addCoupon => 'कूपन बनाएँ';

  @override
  String get couponCode => 'कोड (जैसे RADHE10)';

  @override
  String get percentOff => '% छूट';

  @override
  String get flatOff => 'फ़्लैट ₹ छूट';

  @override
  String get discountValue => 'छूट';

  @override
  String get minOrder => 'न्यूनतम ऑर्डर (₹)';

  @override
  String get maxDiscount => 'अधिकतम छूट (₹, वैकल्पिक)';

  @override
  String get usageLimit => 'उपयोग सीमा (वैकल्पिक)';

  @override
  String get validDays => 'कितने दिन मान्य (वैकल्पिक)';

  @override
  String used(String n) {
    return '$n बार उपयोग';
  }

  @override
  String get active => 'सक्रिय';

  @override
  String get reviews => 'समीक्षाएँ';

  @override
  String get reply => 'जवाब दें';

  @override
  String get yourReply => 'आपका जवाब';

  @override
  String get profile => 'व्यवसाय प्रोफ़ाइल';

  @override
  String get kycStatus => 'सत्यापन';

  @override
  String get statusActive => 'स्वीकृत';

  @override
  String get statusPending => 'जाँच में';

  @override
  String get statusDraft => 'अधूरा';

  @override
  String get statusRejected => 'बदलाव चाहिए';

  @override
  String get statusSuspended => 'निलंबित';

  @override
  String get switchLanguage => 'भाषा';

  @override
  String get help => 'पार्टनर सहायता';

  @override
  String get splashTitle => 'तीर्थनाउ के साथ अपना तीर्थ व्यवसाय बढ़ाएँ';

  @override
  String get splashSub =>
      'अपनी कैब, होटल, धर्मशाला, भोजनालय या मंदिर स्टोर जोड़ें और हज़ारों यात्रियों तक पहुँचें।';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get login => 'लॉगिन';

  @override
  String get register => 'रजिस्टर';

  @override
  String get verifyNumber => 'अपना नंबर सत्यापित करें';

  @override
  String otpEnter(String phone) {
    return '$phone पर भेजा गया 6 अंकों का OTP डालें';
  }

  @override
  String resendIn(String sec) {
    return '$sec सेकंड में दोबारा भेजें';
  }

  @override
  String get resend => 'OTP दोबारा भेजें';

  @override
  String get partnerTag => 'पार्टनर';

  @override
  String get overview => 'व्यवसाय का सार';

  @override
  String lastDays(String n) {
    return 'पिछले $n दिन';
  }

  @override
  String get revenue => 'कमाई';

  @override
  String get aov => 'औसत ऑर्डर';

  @override
  String get rating => 'रेटिंग';

  @override
  String get addListing => 'लिस्टिंग जोड़ें';

  @override
  String get payouts => 'भुगतान';

  @override
  String get analytics => 'एनालिटिक्स';

  @override
  String get aiTips => 'AI व्यवसाय सुझाव';

  @override
  String get tipNoListings =>
      'साफ़ फ़ोटो के साथ पहली लिस्टिंग जोड़ें — यात्री वही बुक करते हैं जो दिखता है।';

  @override
  String get tipCoupon => 'त्योहार कूपन (10% छूट) बनाएँ ताकि पहले ऑर्डर जल्दी आएँ।';

  @override
  String get tipRating =>
      'समीक्षाओं का जवाब दें — जवाब देने वाले पार्टनर को ज़्यादा यात्री लौटते हैं।';

  @override
  String tipGrowth(String pct) {
    return 'बिक्री $pct% बढ़ी है — सप्ताहांत की भीड़ के लिए स्टॉक तैयार रखें।';
  }

  @override
  String tipDown(String pct) {
    return 'बिक्री $pct% घटी है — सीमित समय का कूपन या नई फ़ोटो आज़माएँ।';
  }

  @override
  String get businessAnalytics => 'व्यवसाय एनालिटिक्स';

  @override
  String get bestDay => 'सबसे अच्छा दिन';

  @override
  String get marketing => 'मार्केटिंग और ग्रोथ';

  @override
  String get shareStore => 'WhatsApp पर शेयर करें';

  @override
  String get shareStoreSub => 'ग्राहकों और ग्रुप में अपनी लिस्टिंग भेजें';

  @override
  String shareText(String name) {
    return 'तीर्थनाउ पर $name के साथ बुक करें — आपकी ब्रज यात्रा के लिए भरोसेमंद सेवा 🙏';
  }

  @override
  String get festivalCampaign => 'त्योहार अभियान';

  @override
  String get festivalCampaignSub => 'जन्माष्टमी, होली, कार्तिक के लिए तैयार कूपन';

  @override
  String get comingSoon => 'जल्द आ रहा है';

  @override
  String get promotions => 'प्रमोशन चलाएँ';

  @override
  String get promotionsSub => 'सर्च और होम में अपनी लिस्टिंग आगे लाएँ';

  @override
  String get loyalty => 'लॉयल्टी प्रोग्राम';

  @override
  String get loyaltySub => 'बार-बार आने वाले यात्रियों को इनाम';

  @override
  String get support => 'सहायता';

  @override
  String get howHelp => 'हम आपकी कैसे मदद करें?';

  @override
  String get chatSupport => 'WhatsApp पर बात करें';

  @override
  String get callUs => 'कॉलबैक मंगाएँ';

  @override
  String get emailUs => 'ईमेल करें';

  @override
  String get faqs => 'सामान्य प्रश्न';

  @override
  String get faq1q => 'भुगतान कब मिलता है?';

  @override
  String get faq1a =>
      'सेवा पूरी होने के बाद 5% प्लेटफ़ॉर्म शुल्क घटाकर कमाई आपके बैंक खाते में आती है।';

  @override
  String get faq2q => 'यात्री मेरी कीमत से ज़्यादा क्यों देता है?';

  @override
  String get faq2a => 'चेकआउट पर आपकी कीमत में 18% GST और 5% प्लेटफ़ॉर्म शुल्क जुड़ता है।';

  @override
  String get faq3q => 'सत्यापन में कितना समय लगता है?';

  @override
  String get faq3a => 'सभी दस्तावेज़ और बैंक खाता जुड़ने के बाद आमतौर पर 24 घंटे में।';

  @override
  String get all => 'सभी';

  @override
  String get draft => 'ड्राफ़्ट';

  @override
  String get stepDetails => 'जानकारी';

  @override
  String get stepKyc => 'KYC';

  @override
  String get stepVerify => 'सत्यापन';

  @override
  String get docsSecure => 'आपके दस्तावेज़ एन्क्रिप्टेड हैं और केवल सत्यापन के लिए उपयोग होते हैं।';

  @override
  String get businessType => 'व्यवसाय का प्रकार';

  @override
  String get account => 'मेरा खाता';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get radheRadhe => 'राधे राधे 🙏';

  @override
  String needsAction(String n) {
    return '$n नए ऑर्डर आपका इंतज़ार कर रहे हैं';
  }

  @override
  String get total => 'कुल';

  @override
  String get quickActions => 'त्वरित कार्य';

  @override
  String get tabAccount => 'खाता';

  @override
  String get orderPlaced => 'मिला';

  @override
  String get orderAccepted => 'स्वीकृत';

  @override
  String get orderStarted => 'शुरू';

  @override
  String get orderDone => 'पूरा';

  @override
  String get subCategory => 'उप-श्रेणी';

  @override
  String get examples => 'उदाहरण';

  @override
  String get svcPandit => 'पंडित जी';

  @override
  String get svcPanditSub => 'पूजा, पाठ, ज्योतिष, हस्तरेखा, राशिफल';

  @override
  String get pkPuja => 'पूजा';

  @override
  String get pkPath => 'पाठ';

  @override
  String get pkJyotish => 'ज्योतिष';

  @override
  String get pkPalmistry => 'हस्तरेखा';

  @override
  String get pkAstrology => 'राशिफल';

  @override
  String get pkPujaSub => 'कथा, हवन, संस्कार';

  @override
  String get pkPathSub => 'सुंदरकांड, भागवत';

  @override
  String get pkJyotishSub => 'कुंडली, मिलान';

  @override
  String get pkPalmistrySub => 'हस्तरेखा विचार';

  @override
  String get pkAstrologySub => 'राशि, अंक ज्योतिष';

  @override
  String get pandChooseService => 'कम से कम एक सेवा चुनें';

  @override
  String get pandChooseLanguage => 'कम से कम एक भाषा चुनें';

  @override
  String get pandServicesQ => 'आप कौन सी सेवाएँ देते हैं?';

  @override
  String get pandYears => 'अनुभव (वर्ष)';

  @override
  String get pandSampradaya => 'संप्रदाय (वैकल्पिक)';

  @override
  String get pandLanguages => 'किन भाषाओं में करते हैं';

  @override
  String get pandHomeVisits => 'घर पर जाना';

  @override
  String get pandHomeVisitsSub => 'परिवार के घर या होटल जाएँ';

  @override
  String get pandVideo => 'वीडियो परामर्श';

  @override
  String get pandVideoSub => 'ज्योतिष या पाठ वीडियो कॉल पर';

  @override
  String get pandAbout => 'आपका परिचय (यात्री देखेंगे)';

  @override
  String get pandAboutHint => 'गुरुकुल, ब्रज में कितने वर्ष, विशेष पूजाएँ';

  @override
  String get pandProfile => 'पंडित जी प्रोफ़ाइल';

  @override
  String get pandProfileSub => 'हर सेवा पर यात्रियों को दिखेगी';

  @override
  String pandYearsShort(String n) {
    return '$n वर्ष';
  }

  @override
  String get pandServicesTitle => 'पंडित जी सेवाएँ';

  @override
  String pandServicesSub(String n) {
    return '$n सेवाएँ · दक्षिणा और समय';
  }

  @override
  String get pandEmpty =>
      'अभी कोई सेवा नहीं। टेम्पलेट से शुरू करें — सत्यनारायण कथा, सुंदरकांड, कुंडली…';

  @override
  String get pandAddFirst => 'मेरी पहली सेवा जोड़ें';

  @override
  String get pandAddService => 'सेवा जोड़ें';

  @override
  String pandMinutes(String n) {
    return '$n मिनट';
  }

  @override
  String get pandDakshina => 'दक्षिणा';

  @override
  String get pandPilgrimPays => 'यात्री देगा';

  @override
  String get pandOpenTimes => 'खुले समय';

  @override
  String get pandBooked => 'बुक';

  @override
  String get pandOpenDates => 'तारीख और समय खोलें';

  @override
  String get pandTemplates => 'टेम्पलेट से शुरू करें';

  @override
  String get pandServiceName => 'सेवा का नाम';

  @override
  String get pandDuration => 'समय (मिनट)';

  @override
  String get pandDakshinaRs => 'दक्षिणा (₹)';

  @override
  String get pandIncluded => 'क्या शामिल है';

  @override
  String get pandIncludedHint => 'विधि, सामग्री (कौन लाएगा), पंडितों की संख्या';

  @override
  String get pandFrom => 'कब से';

  @override
  String get pandForDays => 'कितने दिन';

  @override
  String pandDays(String n) {
    return '$n दिन';
  }

  @override
  String get pandTimes => 'समय (IST)';

  @override
  String get pandFamilies => 'एक समय में परिवार';

  @override
  String pandOpenN(String n) {
    return '$n समय खोलें';
  }

  @override
  String get pandUpcoming => 'खुले समय (बिना बुकिंग वाले को × से हटाएँ)';

  @override
  String get pandModeHome => 'परिवार के घर पर';

  @override
  String get pandModeTemple => 'मंदिर में';

  @override
  String get pandModeOnline => 'वीडियो कॉल';

  @override
  String get wildlifeDeclaration =>
      'मैं पुष्टि करता/करती हूँ कि ये मोरपंख प्राकृतिक रूप से गिरे हुए हैं और किसी संरक्षित वन्यजीव से नहीं हैं।';

  @override
  String get fssaiNeeded =>
      'प्रसाद और अन्य खाद्य बेचने के लिए बिज़नेस और KYC में अपना FSSAI लाइसेंस अपलोड करें।';

  @override
  String get svcExperience => 'अनुभव / दर्शन';

  @override
  String get svcExperienceSub => 'नौका विहार, दर्शन टूर, परिक्रमा गाइड';

  @override
  String get expServicesTitle => 'आपके अनुभव';

  @override
  String get ekBoat => 'नौका विहार';

  @override
  String get ekTour => 'दर्शन टूर';

  @override
  String get ekParikrama => 'परिक्रमा गाइड';

  @override
  String get ekCooking => 'कुकिंग क्लास';

  @override
  String get ekWorkshop => 'वर्कशॉप';

  @override
  String get ekOther => 'अन्य';

  @override
  String get docsTitle => 'व्यवसाय के दस्तावेज़';

  @override
  String get docsAddFssai => 'FSSAI लाइसेंस जोड़ें';

  @override
  String get docsFssaiHint =>
      'टेम्पल स्टोर में प्रसाद, मिठाई और अन्य खाद्य सूचीबद्ध करने के लिए ज़रूरी।';

  @override
  String get docsNone => 'अभी कोई दस्तावेज़ नहीं।';

  @override
  String get rideOtpTitle => 'राइड OTP डालें';

  @override
  String get rideOtpHelp => 'यात्री से उनके ऐप में दिखा 4 अंकों का OTP पूछें';

  @override
  String get splashPartnerBadge => 'पार्टनर';

  @override
  String get splashPartnerSub => 'ब्रज के हर तीर्थयात्री की सेवा';

  @override
  String get registerNameNeeded => 'कृपया अपना नाम लिखें';

  @override
  String get loginIntro => 'फिर से स्वागत है। अपने रजिस्टर्ड मोबाइल नंबर से लॉगिन करें।';

  @override
  String get registerIntro =>
      'तीर्थनाउ पार्टनर बनें और ब्रज आने वाले तीर्थयात्रियों तक पहुँचें। जुड़ना मुफ़्त है।';

  @override
  String get registerName => 'आपका पूरा नाम';

  @override
  String get registerNameHint => 'जैसे श्याम शर्मा';

  @override
  String get registerStep1 => 'OTP से मोबाइल वेरिफ़ाई करें';

  @override
  String get registerStep2 => 'अपनी सेवा चुनें और व्यवसाय की जानकारी दें';

  @override
  String get registerStep3 => 'KYC और बैंक जोड़ें — मंज़ूरी के बाद लाइव';

  @override
  String get haveAccount => 'पहले से पार्टनर हैं? लॉगिन करें';

  @override
  String get newPartner => 'नए पार्टनर? रजिस्टर करें';

  @override
  String get gsTitle => 'पहली बुकिंग पाएँ';

  @override
  String get gsSub => 'कमाई शुरू करने के चार आसान कदम';

  @override
  String get gsVerified => 'व्यवसाय वेरिफ़ाइड';

  @override
  String get gsVerifiedSub => 'आपका KYC मंज़ूर है';

  @override
  String get gsListing => 'पहली लिस्टिंग जोड़ें';

  @override
  String get gsListingSub => 'वह दाम रखें जो तीर्थयात्री ऐप में देखेंगे';

  @override
  String get gsBank => 'दस्तावेज़ और बैंक जाँचें';

  @override
  String get gsBankSub => 'हर हफ़्ते भुगतान इसी खाते में आता है';

  @override
  String get gsCoupon => 'स्वागत कूपन बनाएँ';

  @override
  String get gsCouponSub => 'छोटी छूट से पहले तीर्थयात्री जल्दी आते हैं';

  @override
  String get emptyHint =>
      'जोड़ने के लिए नीचे + दबाएँ। पब्लिश होते ही यह तीर्थयात्री ऐप में दिखेगा।';

  @override
  String get ordersEmpty => 'अभी यहाँ कोई बुकिंग नहीं';

  @override
  String get ordersEmptyHint =>
      'नई बुकिंग आने पर नोटिफ़िकेशन आएगा। जल्दी स्वीकार करें — तीर्थयात्री आपका जवाब देने का समय देखते हैं।';

  @override
  String get listingsSub => 'तीर्थयात्री आपसे क्या बुक कर सकते हैं';

  @override
  String get emptyStays => 'अपनी पहली प्रॉपर्टी जोड़ें';

  @override
  String get emptyStaysHint =>
      'अपना होटल या धर्मशाला जोड़ें, फिर कमरे और दाम। लाइव होते ही तीर्थयात्री बुक कर सकेंगे।';

  @override
  String get emptyFood => 'अपना रेस्टोरेंट जोड़ें';

  @override
  String get emptyFoodHint => 'अपना रेस्टोरेंट जोड़ें, फिर फ़ोटो और दाम के साथ मेन्यू।';

  @override
  String get storeTitle => 'मंदिर स्टोर';

  @override
  String get storeProducts => 'प्रोडक्ट';

  @override
  String get storeLive => 'लाइव';

  @override
  String get storeLow => 'कम स्टॉक';

  @override
  String get outOfStock => 'स्टॉक खत्म';

  @override
  String get emptyStore => 'पहला प्रोडक्ट जोड़ें';

  @override
  String get emptyStoreHint =>
      'पूजा सामग्री, प्रसाद, पोशाक, मूर्तियाँ — फ़ोटो और दाम के साथ जोड़ें। तीर्थयात्री मंदिर स्टोर से ऑर्डर करते हैं।';

  @override
  String get cabTitle => 'कैब और किराया';

  @override
  String get cabOnline => 'ऑनलाइन';

  @override
  String get cabOffline => 'ऑफ़लाइन';

  @override
  String get cabNoDriver => 'ड्राइवर नहीं जोड़ा';

  @override
  String get emptyCab => 'पहली गाड़ी जोड़ें';

  @override
  String get emptyCabHint =>
      'अपनी बाइक, ऑटो या कार नंबर और ड्राइवर के साथ जोड़ें, फिर प्रति किमी किराया तय करें।';

  @override
  String get skTitle => 'संकल्प मंत्र';

  @override
  String get skSub => 'हर संकल्प के लिए मंत्र, जाप संख्या और पंडित';

  @override
  String get skTotal => 'कुल';

  @override
  String get skActive => 'सक्रिय';

  @override
  String get skArchived => 'संग्रहित';

  @override
  String get skAll => 'सभी';

  @override
  String get skSearch => 'मंत्र या श्रेणी खोजें';

  @override
  String get skAdd => 'मंत्र जोड़ें';

  @override
  String get skEdit => 'मंत्र बदलें';

  @override
  String get skCategory => 'संकल्प श्रेणी';

  @override
  String get skName => 'मंत्र का नाम';

  @override
  String get skText => 'मंत्र (संस्कृत)';

  @override
  String get skMeaning => 'अर्थ (वैकल्पिक)';

  @override
  String get skJap => 'जाप संख्या';

  @override
  String get skPandit => 'पंडित जी (वैकल्पिक)';

  @override
  String get skStatus => 'सक्रिय — भक्तों को दिखेगा';

  @override
  String get skSave => 'मंत्र सहेजें';

  @override
  String get skDelete => 'यह मंत्र हटाएँ?';

  @override
  String get skEmpty => 'अभी कोई मंत्र नहीं। हर संकल्प के लिए मंत्र जोड़ें।';

  @override
  String get skRequired => 'आवश्यक';

  @override
  String skJapN(String count) {
    return '$count जाप';
  }

  @override
  String skOrderSankalp(String category) {
    return 'संकल्प: $category';
  }

  @override
  String get pkSankalp => 'संकल्प सेवा';

  @override
  String get pkSankalpSub => 'भक्त की मनोकामना के लिए संकल्प और मंत्र जाप';

  @override
  String get pkAbhishek => 'अभिषेक सेवा';

  @override
  String get pkAbhishekSub => 'मंदिर में अभिषेक, लाइव दर्शन, रिकॉर्डिंग और प्रसाद';
}
