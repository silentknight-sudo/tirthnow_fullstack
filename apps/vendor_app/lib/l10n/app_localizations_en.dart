// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'TirthNow Partner';

  @override
  String get emptyList => 'Nothing here yet';

  @override
  String get errorOffline => 'You\'re offline. Check your connection.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get retry => 'Retry';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get next => 'Continue';

  @override
  String get back => 'Back';

  @override
  String get saved => 'Saved';

  @override
  String get required => 'Required';

  @override
  String get invalidValue => 'Check this value';

  @override
  String get loginTitle => 'Grow your business with pilgrims';

  @override
  String get loginSub => 'Cabs, stays, restaurants and temple stores — one partner app for Braj.';

  @override
  String get phoneLabel => 'Mobile number';

  @override
  String get phoneHint => '10-digit mobile number';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get otpLabel => '6-digit OTP';

  @override
  String otpSentTo(String phone) {
    return 'OTP sent to $phone';
  }

  @override
  String get mockOtpHint => 'Demo mode: use 123456';

  @override
  String get verify => 'Verify & continue';

  @override
  String get changeNumber => 'Change number';

  @override
  String get language => 'हिंदी';

  @override
  String get obChooseTitle => 'Which service do you offer?';

  @override
  String get obChooseSub => 'Pick one. You can register another business later.';

  @override
  String get svcCab => 'Cab & Taxi';

  @override
  String get svcCabSub => 'Bike, auto and car rides';

  @override
  String get svcHotel => 'Hotel';

  @override
  String get svcHotelSub => 'Rooms listed under Stay';

  @override
  String get svcDharamshala => 'Dharamshala';

  @override
  String get svcDharamshalaSub => 'Pilgrim rest houses, under Stay';

  @override
  String get svcRestaurant => 'Restaurant';

  @override
  String get svcRestaurantSub => 'Satvik food, dine-in and orders';

  @override
  String get svcStore => 'Temple Store';

  @override
  String get svcStoreSub => 'Pooja items, prasad, poshak';

  @override
  String get obBusinessTitle => 'Business details';

  @override
  String get displayName => 'Business name (shown to pilgrims)';

  @override
  String get legalName => 'Legal name (as on PAN)';

  @override
  String get city => 'City';

  @override
  String get pan => 'PAN';

  @override
  String get gstin => 'GSTIN (optional)';

  @override
  String get createAccount => 'Create partner account';

  @override
  String get kycTitle => 'Verify your business';

  @override
  String get kycSub => 'Upload clear photos. Each document is checked before you go live.';

  @override
  String get kycHow => 'How verification works';

  @override
  String get kycHowBody =>
      '1. PAN and GSTIN are matched with government records.\n2. Aadhaar is verified through DigiLocker / e-KYC with your consent.\n3. Licences (FSSAI, trade licence, RC, driving licence) are checked by our team.\n4. Your bank account is confirmed with a ₹1 test deposit.\nIn demo mode documents are accepted instantly.';

  @override
  String get docPan => 'PAN card';

  @override
  String get docAadhaar => 'Aadhaar card';

  @override
  String get docGst => 'GST certificate';

  @override
  String get docFssai => 'FSSAI licence';

  @override
  String get docTradeLicense => 'Trade licence';

  @override
  String get docRc => 'Vehicle RC';

  @override
  String get docDrivingLicence => 'Driving licence';

  @override
  String get docPermit => 'Permit';

  @override
  String get docOther => 'Other document';

  @override
  String get upload => 'Upload';

  @override
  String get uploaded => 'Uploaded';

  @override
  String get docApproved => 'Verified';

  @override
  String get docRejected => 'Rejected';

  @override
  String get docPending => 'In review';

  @override
  String get bankTitle => 'Payout bank account';

  @override
  String get accountHolder => 'Account holder name';

  @override
  String get accountNumber => 'Account number';

  @override
  String get ifsc => 'IFSC';

  @override
  String get addBank => 'Add bank account';

  @override
  String get submitKyc => 'Submit for verification';

  @override
  String missingDocs(String docs) {
    return 'Still needed: $docs';
  }

  @override
  String get waitingTitle => 'Waiting for approval';

  @override
  String get waitingBody =>
      'Thanks! Our team is reviewing your documents. You\'ll be listed for pilgrims as soon as you\'re approved.';

  @override
  String get rejectedTitle => 'Some documents need attention';

  @override
  String get fixDocs => 'Fix documents';

  @override
  String get suspendedTitle => 'Account suspended';

  @override
  String get checkStatus => 'Check status';

  @override
  String get signOut => 'Sign out';

  @override
  String get tabDashboard => 'Dashboard';

  @override
  String get tabOrders => 'Orders';

  @override
  String get tabListings => 'Listings';

  @override
  String get tabMore => 'More';

  @override
  String hello(String name) {
    return 'Namaste, $name';
  }

  @override
  String get live => 'Live for pilgrims';

  @override
  String get days7 => '7 days';

  @override
  String get days30 => '30 days';

  @override
  String get days90 => '90 days';

  @override
  String get earnings => 'Your earnings';

  @override
  String get earningsNote =>
      'After the 5% platform fee. GST collected is paid out to you for filing.';

  @override
  String get statOrders => 'Orders';

  @override
  String get statGross => 'Gross sales';

  @override
  String get statAvg => 'Avg order';

  @override
  String get statDiscounts => 'Coupon discounts';

  @override
  String get salesTrend => 'Daily earnings';

  @override
  String get topItems => 'Best sellers';

  @override
  String get ratings => 'Customer ratings';

  @override
  String ratingCount(String count) {
    return '$count ratings';
  }

  @override
  String get seeReviews => 'See reviews';

  @override
  String get ordersPending => 'New';

  @override
  String get ordersActive => 'Active';

  @override
  String get ordersDone => 'Completed';

  @override
  String get ordersCancelled => 'Cancelled';

  @override
  String get accept => 'Accept';

  @override
  String get reject => 'Reject';

  @override
  String get start => 'Start';

  @override
  String get complete => 'Mark complete';

  @override
  String get rejectReason => 'Reason';

  @override
  String youGet(String amount) {
    return 'You get $amount';
  }

  @override
  String customerPays(String amount) {
    return 'Pilgrim pays $amount';
  }

  @override
  String get priceNote => 'Pilgrims see your price + 18% GST + 5% platform fee.';

  @override
  String get basePrice => 'Your price (₹)';

  @override
  String get vehicles => 'Vehicles';

  @override
  String get fares => 'Fares';

  @override
  String get addVehicle => 'Add vehicle';

  @override
  String get vehicleClass => 'Vehicle type';

  @override
  String get regNo => 'Registration no.';

  @override
  String get model => 'Model';

  @override
  String get seats => 'Seats';

  @override
  String get driverName => 'Driver name';

  @override
  String get baseFare => 'Base fare (₹)';

  @override
  String get perKm => 'Per km (₹)';

  @override
  String get perMin => 'Per minute (₹)';

  @override
  String get minFare => 'Minimum fare (₹)';

  @override
  String get nightPct => 'Night surcharge %';

  @override
  String get setFare => 'Set fare';

  @override
  String get cabBike => 'Bike';

  @override
  String get cabAuto => 'Auto';

  @override
  String get cabERickshaw => 'E-rickshaw';

  @override
  String get cabHatchback => 'Hatchback';

  @override
  String get cabSedan => 'Sedan';

  @override
  String get cabSuv => 'SUV';

  @override
  String get cabTempo => 'Tempo traveller';

  @override
  String get properties => 'Properties';

  @override
  String get addProperty => 'Add property';

  @override
  String get propertyName => 'Property name';

  @override
  String get address => 'Address';

  @override
  String get roomTypes => 'Room types';

  @override
  String get addRoomType => 'Add room type';

  @override
  String get roomName => 'Room name';

  @override
  String get maxGuests => 'Max guests';

  @override
  String get totalRooms => 'Rooms';

  @override
  String get perNight => 'per night';

  @override
  String get published => 'Published';

  @override
  String get hidden => 'Hidden';

  @override
  String get restaurants => 'Restaurants';

  @override
  String get addRestaurant => 'Add restaurant';

  @override
  String get restaurantName => 'Restaurant name';

  @override
  String get pureVeg => 'Pure veg';

  @override
  String get satvik => 'Satvik (no onion-garlic)';

  @override
  String get menu => 'Menu';

  @override
  String get addMenuItem => 'Add dish';

  @override
  String get dishName => 'Dish name';

  @override
  String get category => 'Category';

  @override
  String get jain => 'Jain';

  @override
  String get available => 'Available';

  @override
  String get products => 'Products';

  @override
  String get addProduct => 'Add product';

  @override
  String get productName => 'Product name';

  @override
  String get description => 'Description';

  @override
  String get mrp => 'MRP (₹, optional)';

  @override
  String get stock => 'Stock';

  @override
  String get unit => 'Unit (piece, pack, kg)';

  @override
  String get addPhoto => 'Add photo';

  @override
  String inStock(String n) {
    return '$n in stock';
  }

  @override
  String sold(String n) {
    return '$n sold';
  }

  @override
  String get delete => 'Delete';

  @override
  String get catPoojaThali => 'Pooja thali';

  @override
  String get catDiyaDhoop => 'Diya & dhoop';

  @override
  String get catGarland => 'Garlands';

  @override
  String get catPrasad => 'Prasad';

  @override
  String get catPoshak => 'Poshak';

  @override
  String get catTilakMala => 'Tilak & mala';

  @override
  String get catIdols => 'Idols';

  @override
  String get catBooks => 'Books';

  @override
  String get catOther => 'Other';

  @override
  String get coupons => 'Coupons';

  @override
  String get couponsSub => 'Offer discounts to bring more pilgrims';

  @override
  String get addCoupon => 'Create coupon';

  @override
  String get couponCode => 'Code (e.g. RADHE10)';

  @override
  String get percentOff => '% off';

  @override
  String get flatOff => 'Flat ₹ off';

  @override
  String get discountValue => 'Discount';

  @override
  String get minOrder => 'Minimum order (₹)';

  @override
  String get maxDiscount => 'Max discount (₹, optional)';

  @override
  String get usageLimit => 'Usage limit (optional)';

  @override
  String get validDays => 'Valid for days (optional)';

  @override
  String used(String n) {
    return 'Used $n';
  }

  @override
  String get active => 'Active';

  @override
  String get reviews => 'Reviews';

  @override
  String get reply => 'Reply';

  @override
  String get yourReply => 'Your reply';

  @override
  String get profile => 'Business profile';

  @override
  String get kycStatus => 'Verification';

  @override
  String get statusActive => 'Approved';

  @override
  String get statusPending => 'Under review';

  @override
  String get statusDraft => 'Incomplete';

  @override
  String get statusRejected => 'Needs changes';

  @override
  String get statusSuspended => 'Suspended';

  @override
  String get switchLanguage => 'Language';

  @override
  String get help => 'Partner support';

  @override
  String get splashTitle => 'Grow your Pilgrimage Business with TirthNow';

  @override
  String get splashSub =>
      'List your cab, hotel, dharamshala, restaurant or temple store and reach thousands of pilgrims.';

  @override
  String get getStarted => 'Get Started';

  @override
  String get login => 'Login';

  @override
  String get register => 'Register';

  @override
  String get verifyNumber => 'Verify your number';

  @override
  String otpEnter(String phone) {
    return 'Enter the 6-digit OTP sent to $phone';
  }

  @override
  String resendIn(String sec) {
    return 'Resend OTP in ${sec}s';
  }

  @override
  String get resend => 'Resend OTP';

  @override
  String get partnerTag => 'Partner';

  @override
  String get overview => 'Business overview';

  @override
  String lastDays(String n) {
    return 'Last $n days';
  }

  @override
  String get revenue => 'Revenue';

  @override
  String get aov => 'Avg order';

  @override
  String get rating => 'Rating';

  @override
  String get addListing => 'Add listing';

  @override
  String get payouts => 'Payouts';

  @override
  String get analytics => 'Analytics';

  @override
  String get aiTips => 'AI business tips';

  @override
  String get tipNoListings =>
      'Add your first listing with a clear photo — pilgrims book what they can see.';

  @override
  String get tipCoupon => 'Create a festival coupon (10% off) to get your first orders faster.';

  @override
  String get tipRating => 'Reply to reviews — partners who reply get more repeat pilgrims.';

  @override
  String tipGrowth(String pct) {
    return 'Sales are up $pct% — keep stock ready for the weekend rush.';
  }

  @override
  String tipDown(String pct) {
    return 'Sales dipped $pct% — try a limited-time coupon or new photos.';
  }

  @override
  String get businessAnalytics => 'Business analytics';

  @override
  String get bestDay => 'Best day';

  @override
  String get marketing => 'Marketing & growth';

  @override
  String get shareStore => 'Share on WhatsApp';

  @override
  String get shareStoreSub => 'Send your listing to customers and groups';

  @override
  String shareText(String name) {
    return 'Book with $name on TirthNow — trusted service for your Braj yatra 🙏';
  }

  @override
  String get festivalCampaign => 'Festival campaigns';

  @override
  String get festivalCampaignSub => 'Ready coupons for Janmashtami, Holi, Kartik';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get promotions => 'Run promotions';

  @override
  String get promotionsSub => 'Boost your listing in search and home';

  @override
  String get loyalty => 'Loyalty program';

  @override
  String get loyaltySub => 'Reward repeat pilgrims';

  @override
  String get support => 'Help & support';

  @override
  String get howHelp => 'How can we help you?';

  @override
  String get chatSupport => 'Chat on WhatsApp';

  @override
  String get callUs => 'Request a callback';

  @override
  String get emailUs => 'Email us';

  @override
  String get faqs => 'FAQs';

  @override
  String get faq1q => 'When do I get paid?';

  @override
  String get faq1a =>
      'Earnings are settled to your bank account after the service is completed, minus the 5% platform fee.';

  @override
  String get faq2q => 'Why does the pilgrim pay more than my price?';

  @override
  String get faq2a => '18% GST and the 5% platform fee are added on top of your price at checkout.';

  @override
  String get faq3q => 'How long does verification take?';

  @override
  String get faq3a => 'Usually within 24 hours once all documents and the bank account are added.';

  @override
  String get all => 'All';

  @override
  String get draft => 'Draft';

  @override
  String get stepDetails => 'Details';

  @override
  String get stepKyc => 'KYC';

  @override
  String get stepVerify => 'Verify';

  @override
  String get docsSecure => 'Your documents are encrypted and used only for verification.';

  @override
  String get businessType => 'Business type';

  @override
  String get account => 'My account';

  @override
  String get settings => 'Settings';

  @override
  String get radheRadhe => 'RADHE RADHE 🙏';

  @override
  String needsAction(String n) {
    return '$n new orders are waiting for you';
  }

  @override
  String get total => 'total';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get tabAccount => 'Account';

  @override
  String get orderPlaced => 'Placed';

  @override
  String get orderAccepted => 'Accepted';

  @override
  String get orderStarted => 'Started';

  @override
  String get orderDone => 'Done';

  @override
  String get subCategory => 'Sub-category';

  @override
  String get examples => 'Examples';

  @override
  String get svcPandit => 'Pandit Ji';

  @override
  String get svcPanditSub => 'Puja, path, jyotish, palmistry, astrology';

  @override
  String get pkPuja => 'Puja';

  @override
  String get pkPath => 'Path';

  @override
  String get pkJyotish => 'Jyotish';

  @override
  String get pkPalmistry => 'Palmistry';

  @override
  String get pkAstrology => 'Astrology';

  @override
  String get pkPujaSub => 'Katha, havan, sanskar';

  @override
  String get pkPathSub => 'Sundarkand, Bhagwat';

  @override
  String get pkJyotishSub => 'Kundli, milan';

  @override
  String get pkPalmistrySub => 'Hast rekha';

  @override
  String get pkAstrologySub => 'Rashi, numerology';

  @override
  String get pandChooseService => 'Choose at least one service';

  @override
  String get pandChooseLanguage => 'Choose at least one language';

  @override
  String get pandServicesQ => 'Which services do you offer?';

  @override
  String get pandYears => 'Years of experience';

  @override
  String get pandSampradaya => 'Sampradaya (optional)';

  @override
  String get pandLanguages => 'Languages you perform in';

  @override
  String get pandHomeVisits => 'Home visits';

  @override
  String get pandHomeVisitsSub => 'Go to the family\'s home or hotel';

  @override
  String get pandVideo => 'Video consultations';

  @override
  String get pandVideoSub => 'Jyotish or path on a video call';

  @override
  String get pandAbout => 'About you (pilgrims see this)';

  @override
  String get pandAboutHint => 'Gurukul, years in Braj, special pujas';

  @override
  String get pandProfile => 'Pandit Ji profile';

  @override
  String get pandProfileSub => 'Shown to pilgrims on every service';

  @override
  String pandYearsShort(String n) {
    return '$n yrs';
  }

  @override
  String get pandServicesTitle => 'Pandit Ji services';

  @override
  String pandServicesSub(String n) {
    return '$n services · dakshina and open times';
  }

  @override
  String get pandEmpty =>
      'No services yet. Start with a template — Satyanarayan Katha, Sundarkand, Kundli…';

  @override
  String get pandAddFirst => 'Add my first service';

  @override
  String get pandAddService => 'Add service';

  @override
  String pandMinutes(String n) {
    return '$n min';
  }

  @override
  String get pandDakshina => 'Dakshina';

  @override
  String get pandPilgrimPays => 'Pilgrim pays';

  @override
  String get pandOpenTimes => 'Open times';

  @override
  String get pandBooked => 'Booked';

  @override
  String get pandOpenDates => 'Open dates & times';

  @override
  String get pandTemplates => 'Start from a template';

  @override
  String get pandServiceName => 'Service name';

  @override
  String get pandDuration => 'Duration (minutes)';

  @override
  String get pandDakshinaRs => 'Dakshina (₹)';

  @override
  String get pandIncluded => 'What is included';

  @override
  String get pandIncludedHint => 'Vidhi, samagri (who brings it), number of pandits';

  @override
  String get pandFrom => 'Starting from';

  @override
  String get pandForDays => 'For';

  @override
  String pandDays(String n) {
    return '$n days';
  }

  @override
  String get pandTimes => 'Times (IST)';

  @override
  String get pandFamilies => 'Families per time';

  @override
  String pandOpenN(String n) {
    return 'Open $n times';
  }

  @override
  String get pandUpcoming => 'Open times (tap × to remove an unbooked one)';

  @override
  String get pandModeHome => 'At the family\'s home';

  @override
  String get pandModeTemple => 'At temple';

  @override
  String get pandModeOnline => 'Video call';

  @override
  String get wildlifeDeclaration =>
      'I confirm these peacock feathers are naturally shed and not from any protected wildlife.';

  @override
  String get fssaiNeeded =>
      'Upload your FSSAI licence in Business & KYC to sell prasad and other food.';

  @override
  String get svcExperience => 'Experiences';

  @override
  String get svcExperienceSub => 'Boat rides, darshan tours, parikrama guides';

  @override
  String get expServicesTitle => 'Your experiences';

  @override
  String get ekBoat => 'Boat ride';

  @override
  String get ekTour => 'Darshan tour';

  @override
  String get ekParikrama => 'Parikrama guide';

  @override
  String get ekCooking => 'Cooking class';

  @override
  String get ekWorkshop => 'Workshop';

  @override
  String get ekOther => 'Other';

  @override
  String get docsTitle => 'Business documents';

  @override
  String get docsAddFssai => 'Add FSSAI licence';

  @override
  String get docsFssaiHint => 'Needed to list prasad, sweets and other food in the Temple Store.';

  @override
  String get docsNone => 'No documents yet.';

  @override
  String get rideOtpTitle => 'Enter ride OTP';

  @override
  String get rideOtpHelp => 'Ask the passenger for the 4-digit OTP in their app';

  @override
  String get splashPartnerBadge => 'PARTNER';

  @override
  String get splashPartnerSub => 'Serve every pilgrim of Braj';

  @override
  String get registerNameNeeded => 'Please enter your name';

  @override
  String get loginIntro => 'Welcome back. Sign in with the mobile number you registered with.';

  @override
  String get registerIntro =>
      'Join TirthNow as a partner and reach pilgrims coming to Braj. Free to join.';

  @override
  String get registerName => 'Your full name';

  @override
  String get registerNameHint => 'e.g. Shyam Sharma';

  @override
  String get registerStep1 => 'Verify your mobile with OTP';

  @override
  String get registerStep2 => 'Pick your service and add business details';

  @override
  String get registerStep3 => 'Upload KYC and bank — go live after approval';

  @override
  String get haveAccount => 'Already a partner? Login';

  @override
  String get newPartner => 'New partner? Register';

  @override
  String get gsTitle => 'Get your first booking';

  @override
  String get gsSub => 'Four quick steps to start earning';

  @override
  String get gsVerified => 'Business verified';

  @override
  String get gsVerifiedSub => 'Your KYC is approved';

  @override
  String get gsListing => 'Add your first listing';

  @override
  String get gsListingSub => 'Set prices pilgrims will see in the app';

  @override
  String get gsBank => 'Check documents & bank';

  @override
  String get gsBankSub => 'Payouts go to this account every week';

  @override
  String get gsCoupon => 'Create a welcome coupon';

  @override
  String get gsCouponSub => 'A small discount brings first pilgrims faster';

  @override
  String get emptyHint =>
      'Tap + below to add one. It shows in the pilgrim app as soon as it is published.';

  @override
  String get ordersEmpty => 'No bookings here yet';

  @override
  String get ordersEmptyHint =>
      'New bookings ring here with a notification. Accept them quickly — pilgrims see your response time.';

  @override
  String get listingsSub => 'What pilgrims can book from you';

  @override
  String get emptyStays => 'Add your first property';

  @override
  String get emptyStaysHint =>
      'Add your hotel or dharamshala, then its rooms and prices. Pilgrims can book as soon as it is live.';

  @override
  String get emptyFood => 'Add your restaurant';

  @override
  String get emptyFoodHint => 'Add your restaurant, then the menu with photos and prices.';

  @override
  String get storeTitle => 'Temple Store';

  @override
  String get storeProducts => 'Products';

  @override
  String get storeLive => 'Live';

  @override
  String get storeLow => 'Low stock';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get emptyStore => 'Add your first product';

  @override
  String get emptyStoreHint =>
      'Pooja items, prasad, poshak, murtis — add photos and prices. Pilgrims order from the Temple Store.';

  @override
  String get cabTitle => 'Cabs & fares';

  @override
  String get cabOnline => 'Online';

  @override
  String get cabOffline => 'Offline';

  @override
  String get cabNoDriver => 'No driver set';

  @override
  String get emptyCab => 'Add your first vehicle';

  @override
  String get emptyCabHint =>
      'Add your bike, auto or car with its number and driver, then set per-km fares.';

  @override
  String get skTitle => 'Sankalp mantras';

  @override
  String get skSub => 'Mantra, jaap count and pandit for each sankalp';

  @override
  String get skTotal => 'Total';

  @override
  String get skActive => 'Active';

  @override
  String get skArchived => 'Archived';

  @override
  String get skAll => 'All';

  @override
  String get skSearch => 'Search mantra or category';

  @override
  String get skAdd => 'Add mantra';

  @override
  String get skEdit => 'Edit mantra';

  @override
  String get skCategory => 'Sankalp category';

  @override
  String get skName => 'Mantra name';

  @override
  String get skText => 'Mantra (Sanskrit)';

  @override
  String get skMeaning => 'Meaning (optional)';

  @override
  String get skJap => 'Jaap count';

  @override
  String get skPandit => 'Pandit Ji (optional)';

  @override
  String get skStatus => 'Active — shown to pilgrims';

  @override
  String get skSave => 'Save mantra';

  @override
  String get skDelete => 'Delete this mantra?';

  @override
  String get skEmpty => 'No mantras yet. Add one for each sankalp you offer.';

  @override
  String get skRequired => 'Required';

  @override
  String skJapN(String count) {
    return '$count jaap';
  }

  @override
  String skOrderSankalp(String category) {
    return 'Sankalp: $category';
  }

  @override
  String get pkSankalp => 'Sankalp Seva';

  @override
  String get pkSankalpSub => 'Sankalp and mantra jaap for the pilgrim\'s wish';

  @override
  String get pkAbhishek => 'Abhishek Seva';

  @override
  String get pkAbhishekSub => 'Abhishek at the temple with live darshan, recording and prasad';
}
