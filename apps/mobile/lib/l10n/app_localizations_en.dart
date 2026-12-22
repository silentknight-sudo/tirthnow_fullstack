// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Tirth Now';

  @override
  String get navHome => 'Home';

  @override
  String get navTemples => 'Temples';

  @override
  String get navBook => 'Book';

  @override
  String get navGuide => 'Guide';

  @override
  String get navProfile => 'Profile';

  @override
  String get retry => 'Try again';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get done => 'Done';

  @override
  String get continueLabel => 'Continue';

  @override
  String get seeAll => 'See all';

  @override
  String get loading => 'Loading…';

  @override
  String get errorGeneric => 'Something went wrong.';

  @override
  String get errorOffline => 'You are offline. Showing saved data where possible.';

  @override
  String get emptyList => 'Nothing here yet.';

  @override
  String get signInToContinue => 'Sign in with your phone to continue.';

  @override
  String get signIn => 'Sign in';

  @override
  String get welcomeTitle => 'Every tirth, right now.';

  @override
  String get welcomeSub =>
      'Aarti times, darshan, stays, rides, SOS and an AI guide for your yatra in Braj.';

  @override
  String get chooseLanguage => 'Choose language';

  @override
  String get phoneLabel => 'Mobile number';

  @override
  String get phoneHint => '10-digit number';

  @override
  String get phoneInvalid => 'Enter a valid 10-digit Indian mobile number.';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get otpLabel => '6-digit OTP';

  @override
  String otpSentTo(Object phone) {
    return 'We sent a code to $phone';
  }

  @override
  String get otpInvalid => 'Enter the 6-digit code.';

  @override
  String get verify => 'Verify';

  @override
  String get mockOtpHint => 'Test mode: use 123456';

  @override
  String get continueAsGuest => 'Continue as guest';

  @override
  String get guestNote => 'Guests can browse, ask the guide and use SOS. Sign in to book.';

  @override
  String greeting(Object name) {
    return 'Radhe Radhe$name';
  }

  @override
  String get nextAarti => 'Next aarti';

  @override
  String get startsIn => 'Starts in';

  @override
  String get upcomingAartis => 'Upcoming aartis';

  @override
  String get festivals => 'Festivals';

  @override
  String get weather => 'Weather';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get nearbyTemples => 'Temples';

  @override
  String get noUpcomingAarti => 'No aarti scheduled in the next few hours.';

  @override
  String feelsLike(Object temp) {
    return 'Feels like $temp';
  }

  @override
  String get searchTemples => 'Search temples';

  @override
  String get crowd => 'Crowd';

  @override
  String get crowdLevel0 => 'Very low';

  @override
  String get crowdLevel1 => 'Low';

  @override
  String get crowdLevel2 => 'Moderate';

  @override
  String get crowdLevel3 => 'High';

  @override
  String get crowdLevel4 => 'Very high';

  @override
  String get aartiSchedule => 'Aarti schedule';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get remindMe => 'Remind me';

  @override
  String get reminderSet => 'Reminder set';

  @override
  String get reminderRemoved => 'Reminder removed';

  @override
  String get directions => 'Directions';

  @override
  String get dressCode => 'Dress code';

  @override
  String get about => 'About';

  @override
  String get live => 'Live';

  @override
  String get watchLive => 'Watch live';

  @override
  String get timesFromTemple => 'Times come from the temple\'s published schedule.';

  @override
  String get bookTitle => 'Book';

  @override
  String get stays => 'Stays';

  @override
  String get cabs => 'Cabs';

  @override
  String get food => 'Food';

  @override
  String get experiences => 'Experiences';

  @override
  String get myBookings => 'My bookings';

  @override
  String get checkIn => 'Check-in';

  @override
  String get checkOut => 'Check-out';

  @override
  String get guests => 'Guests';

  @override
  String get rooms => 'Rooms';

  @override
  String get perNight => 'per night';

  @override
  String get selectRoom => 'Select room';

  @override
  String get bookNow => 'Book now';

  @override
  String payNow(Object amount) {
    return 'Pay $amount';
  }

  @override
  String get total => 'Total';

  @override
  String get taxes => 'Taxes';

  @override
  String get fees => 'Fees';

  @override
  String get cancellationPolicy => 'Cancellation policy';

  @override
  String get pickup => 'Pickup';

  @override
  String get drop => 'Drop';

  @override
  String get getQuotes => 'Get fares';

  @override
  String get veg => 'Pure veg';

  @override
  String get satvik => 'Satvik';

  @override
  String get addToOrder => 'Add';

  @override
  String get slots => 'Available slots';

  @override
  String get seats => 'Seats';

  @override
  String get orderStatus_pending => 'Awaiting payment';

  @override
  String get orderStatus_confirmed => 'Confirmed';

  @override
  String get orderStatus_in_progress => 'In progress';

  @override
  String get orderStatus_completed => 'Completed';

  @override
  String get orderStatus_cancelled => 'Cancelled';

  @override
  String get orderStatus_refunded => 'Refunded';

  @override
  String get cancelBooking => 'Cancel booking';

  @override
  String refundAmount(Object amount) {
    return 'Refund: $amount';
  }

  @override
  String get paymentSuccess => 'Payment successful. Your booking is confirmed.';

  @override
  String get paymentFailed => 'Payment did not complete.';

  @override
  String get mockCheckoutTitle => 'Test checkout';

  @override
  String get mockCheckoutBody => 'No real money is charged in test mode.';

  @override
  String get mockPaySucceed => 'Pay (succeed)';

  @override
  String get mockPayFail => 'Fail payment';

  @override
  String get trackRide => 'Track ride';

  @override
  String get writeReview => 'Write a review';

  @override
  String get rating => 'Rating';

  @override
  String get reviewHint => 'Share your experience';

  @override
  String get sosTitle => 'SOS';

  @override
  String get sosHold => 'Press and hold for help';

  @override
  String sosCountdown(Object seconds) {
    return 'Sending alert in $seconds';
  }

  @override
  String get sosActive => 'Help is on the way. Your family has been alerted.';

  @override
  String get sosShareLink => 'Share live location';

  @override
  String get sosCancel => 'Cancel alert';

  @override
  String get sosSafe => 'I am safe';

  @override
  String get sosNoContacts => 'Add emergency contacts so we can alert your family.';

  @override
  String get callEmergency => 'Call 112';

  @override
  String get nearbyHelp => 'Nearby help';

  @override
  String get emergencyContacts => 'Emergency contacts';

  @override
  String get addContact => 'Add contact';

  @override
  String get name => 'Name';

  @override
  String get relation => 'Relation';

  @override
  String get locationDenied => 'Location permission is off. Alerts will go without your location.';

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get notificationPrefs => 'Notification settings';

  @override
  String get aartiReminders => 'Aarti reminders';

  @override
  String minutesBefore(Object minutes) {
    return '$minutes min before';
  }

  @override
  String get profile => 'Profile';

  @override
  String get language => 'Language';

  @override
  String get displayName => 'Your name';

  @override
  String get signOut => 'Sign out';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountConfirm => 'This permanently deletes your account and data. Continue?';

  @override
  String get guestUser => 'Guest';

  @override
  String get weatherAndTrains => 'Weather & trains';

  @override
  String get trainsTo => 'Trains';

  @override
  String get fromStation => 'From';

  @override
  String get toStation => 'To';

  @override
  String get search => 'Search';

  @override
  String get reels => 'Reels';

  @override
  String get comments => 'Comments';

  @override
  String get addComment => 'Add a comment';

  @override
  String get saved => 'Saved';

  @override
  String get guideTitle => 'Tirth AI';

  @override
  String get guideHint => 'Ask about temples, aarti, stays…';

  @override
  String get guideIntro =>
      'Radhe Radhe! Ask me anything about Braj. Aarti times always come from the temple schedule.';

  @override
  String get newChat => 'New chat';

  @override
  String get sources => 'Sources';

  @override
  String get planner => 'Trip planner';

  @override
  String get planTrip => 'Plan my trip';

  @override
  String get days => 'Days';

  @override
  String get pace => 'Pace';

  @override
  String get paceRelaxed => 'Relaxed';

  @override
  String get paceModerate => 'Moderate';

  @override
  String get paceIntense => 'Packed';

  @override
  String get startDate => 'Start date';

  @override
  String get sharePlan => 'Share';

  @override
  String get downloadPdf => 'Download PDF';

  @override
  String get voiceAsk => 'Hold to speak';

  @override
  String get identifyTemple => 'Identify a temple';

  @override
  String quotaLeft(Object count) {
    return '$count questions left today';
  }

  @override
  String get changeNumber => 'Change number';

  @override
  String freeCancellation(Object pct, Object hours) {
    return 'Free cancellation until $hours h before check-in; $pct% charge after that.';
  }

  @override
  String nightsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nights',
      one: '1 night',
    );
    return '$_temp0';
  }

  @override
  String roomsLeft(int count) {
    return '$count left';
  }

  @override
  String get nightFare => 'night fare';

  @override
  String driverAt(Object km) {
    return 'Driver is $km km away';
  }

  @override
  String get driverLocation => 'Driver\'s live location';

  @override
  String get eldersInGroup => 'Elders in the group';

  @override
  String get wheelchairAccess => 'Wheelchair access';

  @override
  String minTravel(Object minutes) {
    return '$minutes min travel';
  }

  @override
  String get allBraj => 'All Braj';

  @override
  String dayN(Object n) {
    return 'Day $n';
  }

  @override
  String get send => 'Send';

  @override
  String get happeningNow => 'Happening now';

  @override
  String get tagline => 'Your tirth companion';

  @override
  String get askGuide => 'Ask Tirth AI anything…';

  @override
  String get aiVoice => 'AI Voice';

  @override
  String get quickAccess => 'Quick access';

  @override
  String get liveCrowd => 'Live crowd';

  @override
  String get viewAll => 'View all';

  @override
  String get brajDarshan => 'Braj darshan';

  @override
  String templeCount(int count) {
    return '$count temples';
  }

  @override
  String get viewPlan => 'View plan';

  @override
  String get trains => 'Trains';

  @override
  String get popularTemples => 'Popular temples';

  @override
  String get tripPlannerTitle => 'AI Trip Planner';

  @override
  String get tripPlannerBody => 'Plan your Braj yatra with AI in seconds';

  @override
  String get trustAartiTitle => 'Live aarti times';

  @override
  String get trustAartiBody => 'From temple schedules';

  @override
  String get trustPayTitle => 'Secure booking';

  @override
  String get trustPayBody => 'Verified payments';

  @override
  String get trustSosTitle => 'SOS 24×7';

  @override
  String get trustSosBody => 'Help is one tap away';

  @override
  String get staysSub => 'Dharamshalas & hotels near temples';

  @override
  String get cabsSub => 'Fixed fares between temples';

  @override
  String get foodSub => 'Pure veg & satvik meals';

  @override
  String get experiencesSub => 'Boat rides, walks & aarti seats';

  @override
  String get bookSub => 'Everything for your yatra, in one place';

  @override
  String get brandTagline => 'हर तीर्थ, आपके साथ';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get welcomeBackSub => 'Login to continue your spiritual journey';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get registerSub => 'Create an account to begin your Braj journey';

  @override
  String get tabLogin => 'Login';

  @override
  String get tabRegister => 'Register';

  @override
  String get fullName => 'Full name';

  @override
  String get fullNameHint => 'Your full name';

  @override
  String get nameRequired => 'Please enter your full name';

  @override
  String get guestSub => 'Explore as guest (limited access)';

  @override
  String get orLabel => 'OR';

  @override
  String get loginFooter => 'Yatra, darshan, stays and safety — all in one app';

  @override
  String get splashSub => 'India\'s spiritual journey app';

  @override
  String get scan => 'Scan';

  @override
  String get myTrips => 'My Trips';

  @override
  String get aiGuide => 'Tirth AI';

  @override
  String get newReel => 'New reel';

  @override
  String get recordVideo => 'Record video';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get reelComposerHint => 'Share a darshan, aarti or parikrama moment (up to 90 seconds).';

  @override
  String get writeCaption => 'Write a caption… use #hashtags';

  @override
  String get tagTemple => 'Tag a temple';

  @override
  String get noTemple => 'No temple';

  @override
  String get cover => 'Cover';

  @override
  String get chooseCover => 'Choose cover';

  @override
  String get changeVideo => 'Change video';

  @override
  String get shareReel => 'Share';

  @override
  String uploadingReel(int percent) {
    return 'Uploading $percent%';
  }

  @override
  String get reelProcessing => 'Posted! Your reel will appear in the feed once it has processed.';

  @override
  String get myReels => 'My reels';

  @override
  String get reelsCount => 'Reels';

  @override
  String get followers => 'Followers';

  @override
  String get following => 'Following';

  @override
  String get editReel => 'Edit reel';

  @override
  String get deleteReel => 'Delete reel';

  @override
  String get deleteReelConfirm => 'Delete this reel? This cannot be undone.';

  @override
  String get reelStatus_processing => 'Processing';

  @override
  String get reelStatus_removed => 'Removed';

  @override
  String get reelStatus_pending => 'Under review';

  @override
  String get videoTooLong => 'Please pick a video of 90 seconds or less.';

  @override
  String get videoTooBig => 'This video is too large (max 100 MB).';

  @override
  String get forYou => 'For you';

  @override
  String get noReelsYet => 'No reels yet. Share your first darshan moment!';

  @override
  String get reelSaved => 'Reel updated';

  @override
  String get editVideo => 'Edit video';

  @override
  String get editVideoHint => 'Trim, filters, speed, text, sound';

  @override
  String get reset => 'Reset';

  @override
  String get trim => 'Trim';

  @override
  String get filters => 'Filters';

  @override
  String get speed => 'Speed';

  @override
  String get text => 'Text';

  @override
  String get sound => 'Sound';

  @override
  String get trimHint => 'Drag the ends to choose the part to share';

  @override
  String get addText => 'Add text';

  @override
  String get textHint => 'Drag text to move it · tap to edit';

  @override
  String get originalSound => 'Original sound';

  @override
  String get typeSomething => 'Type something…';

  @override
  String get textPlain => 'Plain';

  @override
  String get textBox => 'Box';

  @override
  String get textOutline => 'Outline';

  @override
  String get filter_none => 'Normal';

  @override
  String get filter_warm => 'Warm';

  @override
  String get filter_cool => 'Cool';

  @override
  String get filter_vivid => 'Vivid';

  @override
  String get filter_mono => 'Mono';

  @override
  String get filter_sepia => 'Sepia';

  @override
  String get filter_fade => 'Fade';

  @override
  String get filter_saffron => 'Saffron';

  @override
  String get followingEmpty => 'Follow creators to see their reels here';

  @override
  String get follow => 'Follow';

  @override
  String get followingButton => 'Following';

  @override
  String get viewProfile => 'View profile';

  @override
  String get report => 'Report';

  @override
  String get reportWhy => 'Why are you reporting this reel?';

  @override
  String get reportSpam => 'Spam';

  @override
  String get reportNudity => 'Nudity or sexual content';

  @override
  String get reportHate => 'Hate speech';

  @override
  String get reportViolence => 'Violence';

  @override
  String get reportHarassment => 'Bullying or harassment';

  @override
  String get reportMisinformation => 'False information';

  @override
  String get reportScam => 'Scam or fraud';

  @override
  String get reportOther => 'Something else';

  @override
  String get reportThanks => 'Thanks — our team will review it';

  @override
  String get share => 'Share';

  @override
  String get noCommentsYet => 'No comments yet. Start the conversation.';

  @override
  String get commentPosted => 'Comment posted — it appears once approved';

  @override
  String get reply => 'Reply';

  @override
  String get justNow => 'now';

  @override
  String replyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get originalAudio => 'Original audio';

  @override
  String get aartiDisclaimer =>
      'Aarti and darshan times come from temple schedules and can change on festival days.';

  @override
  String get addMember => 'Add member';

  @override
  String get addMembersFirst => 'Add at least one member of your group';

  @override
  String get addStop => 'Add a stop';

  @override
  String get address => 'Address';

  @override
  String get age => 'Age';

  @override
  String get arrivalTime => 'Arrival (day 1)';

  @override
  String get arrivingBy => 'Arriving by';

  @override
  String get checkInTime => 'Check-in time';

  @override
  String get cities => 'Cities';

  @override
  String get createAiPlan => 'Create AI plan';

  @override
  String get createCustomPlan => 'Create my plan';

  @override
  String get customEmpty => 'Add your own stops for each day: temples, meals, shopping, anything.';

  @override
  String get customNeedsStops =>
      'Add at least one stop, a stay or travel details for a custom plan';

  @override
  String get departureTime => 'Departure (last day)';

  @override
  String get editMember => 'Edit member';

  @override
  String get estCost => 'Est. cost';

  @override
  String get gettingAround => 'Getting around';

  @override
  String get groupName => 'Group name';

  @override
  String get groupNameHint => 'e.g. Sharma parivar yatra';

  @override
  String get interest_aarti => 'Aarti';

  @override
  String get interest_festivals => 'Festivals';

  @override
  String get interest_food => 'Food';

  @override
  String get interest_ghats => 'Ghats';

  @override
  String get interest_parikrama => 'Parikrama';

  @override
  String get interest_shopping => 'Shopping';

  @override
  String get interest_temples => 'Temples';

  @override
  String get interests => 'Interests';

  @override
  String get invalidAge => 'Enter an age from 0 to 120';

  @override
  String get invalidPhone => 'Enter a 10-digit mobile number';

  @override
  String get modeAi => 'AI plan';

  @override
  String get modeCustom => 'Custom plan';

  @override
  String get modeAiHint =>
      'We build each day around real aarti times, rest and travel, then add your own stops.';

  @override
  String get modeCustomHint => 'Only what you add: your stops, stay and travel, nicely laid out.';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get notesForGroup => 'Notes for the group';

  @override
  String get notesHint => 'Things to carry, meeting point, dress code…';

  @override
  String get ownStay => 'Or your own stay';

  @override
  String get ownStayHint => 'Dharamshala, ashram or hotel name';

  @override
  String get ownStopsHint => 'Optional: add places you must visit; we fit them into the plan.';

  @override
  String get phoneOptional => 'Phone (optional)';

  @override
  String get pickHotel => 'Pick a TirthNow stay';

  @override
  String get pilgrims => 'Pilgrims';

  @override
  String get planAnother => 'Edit or plan another trip';

  @override
  String get planYourYatra => 'Plan your yatra';

  @override
  String get plannerHeroHint =>
      'Solo, family or a whole group: stays, travel and darshan in one plan.';

  @override
  String get planningStyle => 'Planning style';

  @override
  String get pricePerNight => 'Price / room / night';

  @override
  String get required => 'Required';

  @override
  String get role_child => 'Child';

  @override
  String get role_elder => 'Elder';

  @override
  String get role_member => 'Member';

  @override
  String get role_organiser => 'Organiser';

  @override
  String get stay => 'Stay';

  @override
  String get stayOff => 'We won\'t add a stay to the plan.';

  @override
  String get stopTitle => 'What';

  @override
  String get stopTitleHint => 'e.g. Lassi at Loi Bazaar';

  @override
  String get templeOptional => 'Temple (optional)';

  @override
  String get ticketDetails => 'Ticket details';

  @override
  String get ticketDetailsHint => 'Train no., PNR, coach…';

  @override
  String get time => 'Time';

  @override
  String get travelDetails => 'Travel';

  @override
  String get travelOff => 'We won\'t add arrival or departure.';

  @override
  String get travel_bus => 'Bus';

  @override
  String get travel_cab => 'Cab';

  @override
  String get travel_car => 'Car';

  @override
  String get travel_e_rickshaw => 'E-rickshaw';

  @override
  String get travel_flight => 'Flight';

  @override
  String get travel_own_vehicle => 'Own vehicle';

  @override
  String get travel_train => 'Train';

  @override
  String get travel_walk => 'On foot';

  @override
  String get travellingFrom => 'Travelling from';

  @override
  String get tripFamily => 'Family';

  @override
  String get tripGroup => 'Group';

  @override
  String get tripSolo => 'Solo';

  @override
  String get whenWhere => 'When & where';

  @override
  String get whoIsTravelling => 'Who\'s travelling';

  @override
  String get yatraGroup => 'Yatra group';

  @override
  String get yourItinerary => 'Your itinerary';

  @override
  String get yourOwnStops => 'Your own stops';

  @override
  String get yourYatra => 'Your yatra';

  @override
  String ageYears(int age) {
    return '$age yrs';
  }

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
      zero: 'No members yet',
    );
    return '$_temp0';
  }

  @override
  String get night => 'night';

  @override
  String get reelsFromBraj => 'Reels from Braj';

  @override
  String get goodMorning => 'Good morning · plan your darshan';

  @override
  String get goodAfternoon => 'Good afternoon · rest, then evening aarti';

  @override
  String get goodEvening => 'Good evening · time for sandhya aarti';

  @override
  String get radheRadhe => 'Radhe Radhe';

  @override
  String get slide1Title => 'Prem Mandir by night';

  @override
  String get slide1Sub => 'Lights, marble and the musical fountain';

  @override
  String get slide2Title => 'Plan a family or group yatra';

  @override
  String get slide2Sub => 'Members, stays, travel and a beautiful PDF';

  @override
  String get slide3Title => 'Watch reels from Braj';

  @override
  String get slide3Sub => 'Darshan, aarti and yatra moments';

  @override
  String get explore => 'Explore';

  @override
  String get planGroupYatra => 'Plan a group yatra';

  @override
  String get planGroupYatraSub =>
      'Add your group, stay and travel. Get a day-by-day plan around real aarti times.';

  @override
  String get featMembers => 'Members';

  @override
  String get aartiAudioNote => 'Sung audio (AI-generated). Lyrics are traditional.';

  @override
  String get aartiIntro =>
      'Aartis for every deity and Braj temple: read the lyrics and sing along. The verse being sung is highlighted.';

  @override
  String get aartiTitle => 'Aarti';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get createFamilyGroup => 'Create family group';

  @override
  String get createGroup => 'Create group';

  @override
  String get createProfile => 'Create Profile';

  @override
  String get creatorsToFollow => 'Creators to follow';

  @override
  String get deleteGroup => 'Delete group';

  @override
  String get deleteGroupConfirm => 'This removes the group for everyone. Continue?';

  @override
  String get demo => 'DEMO';

  @override
  String get demoPeopleNote => 'Sample profiles for the demo. They are not real visitors.';

  @override
  String get editProfile => 'Your profile';

  @override
  String get endTrip => 'End trip';

  @override
  String get endTripConfirm => 'Mark this pilgrimage as completed? Location sharing will stop.';

  @override
  String get enterYourName => 'Please enter your name';

  @override
  String get familyNameHint => 'e.g. Sharma parivar';

  @override
  String get familyPrivacy =>
      'Only people you invite with the code can join. Your location is visible only while you are on a trip AND you have turned sharing on for this group. You can stop at any time.';

  @override
  String get familyTracking => 'Family tracking';

  @override
  String get familyTrackingSub => 'Let family at home follow your trip, with your permission';

  @override
  String get invite => 'Invite';

  @override
  String get inviteFamilyHint => 'Share the join code with family so they can follow your trip.';

  @override
  String get joinCode => 'Join code';

  @override
  String get joinFamilyGroup => 'Join a family group';

  @override
  String get joinWithCode => 'Join with code';

  @override
  String get joinedGroup => 'You joined the group. Turn on sharing if you want them to see you.';

  @override
  String get leaveGroup => 'Leave group';

  @override
  String get leaveGroupConfirm => 'Leave this family group?';

  @override
  String get listening => 'Listening… speak now';

  @override
  String get liveLyricsAudio => 'Live · Lyrics · Audio';

  @override
  String get lyricsAudio => 'Lyrics + audio';

  @override
  String get micPermission => 'Allow microphone access to ask by voice';

  @override
  String get myBookingsSub => 'Stays, food, cabs and experiences you booked';

  @override
  String get myTrip => 'My Trip';

  @override
  String get noActiveTrip => 'No trip in progress';

  @override
  String get noFamilyGroups => 'No family groups yet. Create one or join with a code.';

  @override
  String get noPastTrips => 'Your completed trips will appear here.';

  @override
  String get notOnTrip => 'Not on a trip';

  @override
  String get ok => 'OK';

  @override
  String get onTrip => 'ON TRIP';

  @override
  String get onTripNotSharing => 'Location not shared';

  @override
  String get openInMaps => 'Open in Maps';

  @override
  String get pause => 'Pause';

  @override
  String get people => 'People';

  @override
  String get pilgrimsInBraj => 'Pilgrims in Braj';

  @override
  String get play => 'Play';

  @override
  String get poojaAarti => 'Aarti';

  @override
  String get poojaAll => 'All';

  @override
  String get poojaDeity => 'Thakur ji';

  @override
  String get poojaIntro => 'Essentials for darshan and pooja in Braj.';

  @override
  String get poojaItems => 'Temple Store';

  @override
  String get poojaOffering => 'Offerings';

  @override
  String get poojaSoon => 'Ordering from local shops is coming soon.';

  @override
  String get poojaTilak => 'Tulsi mala';

  @override
  String get profilePublicNote => 'Your name and photo appear on your reels and comments.';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get repeat => 'Repeat';

  @override
  String get replay => 'Replay';

  @override
  String get shareConsent => 'Only family you choose can see it. Stop any time.';

  @override
  String get shareLiveLocation => 'Share live location with family';

  @override
  String get shareWhatsApp => 'WhatsApp';

  @override
  String get shareWithGroup => 'Share my trip location';

  @override
  String get shareWithGroupSub => 'Visible to this group only while you are on a trip';

  @override
  String get sharingOn => 'Sharing live location';

  @override
  String get sharingPaused => 'Location sharing paused';

  @override
  String get speaking => 'Speaking the answer…';

  @override
  String get speakingPaused => 'Paused';

  @override
  String get startPilgrimage => 'Start your pilgrimage';

  @override
  String get startPilgrimageSub =>
      'We\'ll notify you, and your family can follow along if you allow it.';

  @override
  String get startTrip => 'Start trip';

  @override
  String get stop => 'Stop';

  @override
  String get stopListening => 'Done';

  @override
  String get textSize => 'Text size';

  @override
  String get tripEndedMsg =>
      'Your pilgrimage has been completed. Thank you for travelling with TirthNow!';

  @override
  String get tripHistory => 'Trip history';

  @override
  String get tripInProgress => 'Trip In Progress';

  @override
  String get tripStartedMsg =>
      'Your TirthNow pilgrimage has started. We wish you a safe and blessed journey!';

  @override
  String get tripTitleHint => 'Trip name (e.g. Vrindavan yatra)';

  @override
  String get uploadReel => 'Upload a reel';

  @override
  String get voiceLangApp => 'Speak in app language';

  @override
  String get voiceReplies => 'Spoken replies';

  @override
  String get voiceSettings => 'Voice';

  @override
  String atPlace(String place) {
    return 'At $place';
  }

  @override
  String fromPlace(String place) {
    return 'From: $place';
  }

  @override
  String lastUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String startedAt(String time) {
    return 'Started: $time';
  }

  @override
  String familyInvite(String name, String code) {
    return 'Join our TirthNow family group \"$name\" to follow our pilgrimage 🙏 Open TirthNow → My Trips → Family tracking → Join with code: $code';
  }

  @override
  String get yatraJourney => 'Yatra Journey';

  @override
  String get yatraJourneySub =>
      'Ride a Braj yatra stop by stop with a voice guide, fares and darshan tips';

  @override
  String get rideYatraJourney => 'Ride the Yatra Journey';

  @override
  String get journeyStop => 'Stop';

  @override
  String get journeyKm => 'km';

  @override
  String get journeyFare => 'Fare (est.)';

  @override
  String get journeySpeed => 'Speed';

  @override
  String get journeyPrev => 'Previous stop';

  @override
  String get journeyNext => 'Next stop';

  @override
  String get journeyStart => 'Start journey';

  @override
  String get journeyContinue => 'Continue';

  @override
  String get journeyRestart => 'Ride again';

  @override
  String get voiceGuide => 'Voice guide';

  @override
  String get pilgrimTips => 'Pilgrim tips';

  @override
  String get journeyNote =>
      'Illustrative map, not to scale. Distances and fares are sample estimates; check live darshan timings on each temple page.';

  @override
  String visitMins(int mins) {
    return '~$mins min visit';
  }

  @override
  String nextStopIn(String km) {
    return 'Next stop $km km';
  }

  @override
  String get heroTabTravel => 'Traveling';

  @override
  String get heroTabPooja => 'Pooja';

  @override
  String get heroTabPlace => 'Place';

  @override
  String get heroTabTemple => 'Temple';

  @override
  String get heroTravelTitle => 'Traveling';

  @override
  String get heroTravelSub =>
      'Plan a family or group yatra with all your travel needs in one place.';

  @override
  String get heroTravelCta => 'Plan your yatra';

  @override
  String get heroBrajGuide => 'Tirth AI';

  @override
  String get heroPickupDrop => 'Pickup & Drop';

  @override
  String get heroPoojaTitle => 'Pooja & Aarti';

  @override
  String get heroPoojaSub => 'Live aarti times, lyrics with audio and darshan bookings.';

  @override
  String get heroPoojaCta => 'Open aarti';

  @override
  String get heroAarti => 'Aarti times';

  @override
  String get heroLyrics => 'Lyrics & audio';

  @override
  String get heroDarshan => 'Darshan';

  @override
  String get heroPlaceTitle => 'Places in Braj';

  @override
  String get heroPlaceSub =>
      'Temples, kunds and parikrama routes across Vrindavan, Mathura and Govardhan.';

  @override
  String get heroPlaceCta => 'Start Yatra Journey';

  @override
  String get heroTemples => 'Temples';

  @override
  String get heroPlanTrip => 'Plan trip';

  @override
  String get heroStoreSub =>
      'Prasad, poshak, tulsi mala and pooja essentials from the temple town.';

  @override
  String get heroStoreCta => 'Visit Temple Store';

  @override
  String get heroPrasad => 'Prasad';

  @override
  String get heroGarland => 'Garlands';

  @override
  String get heroPoshak => 'Poshak';

  @override
  String get heroDiya => 'Diya & dhoop';

  @override
  String get heroTravelVideo => 'Travel Video';

  @override
  String get aiTripPlanner => 'AI Trip Planner';

  @override
  String get planYourYatraSub =>
      'Create a personalized Braj yatra with stays, travel, darshan, aarti times and more.';

  @override
  String get planTravellers => 'Travellers';

  @override
  String get planDateDays => 'Date & Days';

  @override
  String get planTravel => 'Travel';

  @override
  String get planPace => 'Pace & Plan';

  @override
  String get planStops => 'Your Stops';

  @override
  String get cpUsernameRule => 'Username: 3-30 lowercase letters, numbers, _ or .';

  @override
  String get cpPickInterest => 'Pick at least one interest';

  @override
  String get cpIntBraj => 'Braj Yatra';

  @override
  String get cpIntTips => 'Travel Tips';

  @override
  String get cpIntVlogs => 'Yatra Vlogs';

  @override
  String get cpIntFestivals => 'Festival & Events';

  @override
  String get cpIntBhakti => 'Bhakti / Kirtan';

  @override
  String get cpIntFood => 'Local Food';

  @override
  String get cpIntHistory => 'History & Culture';

  @override
  String get cpIntOther => 'Other';

  @override
  String get cpAccountTitle => 'Create Account';

  @override
  String get cpAccountSub => 'Sign up to start creating and sharing on TirthNow';

  @override
  String get cpWithGoogle => 'Continue with Google';

  @override
  String get cpWithPhone => 'Continue with Phone';

  @override
  String get cpWithEmail => 'Continue with Email';

  @override
  String get cpSignInNote => 'You\'ll come back here after signing in.';

  @override
  String get cpFemale => 'Female';

  @override
  String get cpMale => 'Male';

  @override
  String get cpOther => 'Other';

  @override
  String get cpUndisclosed => 'Prefer not to say';

  @override
  String get cpDetailsTitle => 'Basic Details';

  @override
  String get cpDetailsSub => 'Tell us a bit about yourself';

  @override
  String get cpUsername => 'Username';

  @override
  String cpUsernameHint(String name) {
    return 'This will be your unique profile link tirthnow.com/@$name';
  }

  @override
  String get cpDob => 'Date of Birth';

  @override
  String get cpDobHint => 'Select your date of birth';

  @override
  String get cpGender => 'Gender';

  @override
  String get cpGenderHint => 'Select gender';

  @override
  String get cpProfileTitle => 'Create Your Profile';

  @override
  String get cpProfileSub => 'Make it easy for others to know you';

  @override
  String get cpAddPhoto => 'Add Profile Photo';

  @override
  String get cpBio => 'Bio (optional)';

  @override
  String get cpBioHint => 'Eg. Braj yatra, temples, travel & bhakti content creator 🙏';

  @override
  String get cpLocation => 'Location';

  @override
  String get cpLocationHint => 'Add your city (e.g. Mathura)';

  @override
  String get cpInterestsTitle => 'Choose Your Interests';

  @override
  String get cpInterestsSub => 'Select topics you create or enjoy';

  @override
  String get cpInterests => 'Interests';

  @override
  String get cpReviewTitle => 'Review & Create';

  @override
  String get cpReviewSub => 'Check your details before creating your profile';

  @override
  String get cpIntroTitle => 'Create your TirthNow Creator Profile';

  @override
  String get cpIntroSub =>
      'Share your yatra, darshan, travel tips and Braj experiences with the community.';

  @override
  String get cpPointVideos => 'Create & share short videos';

  @override
  String get cpPointCommunity => 'Build your devotee community';

  @override
  String get cpPointFollowers => 'Get followers & engagement';

  @override
  String get cpHaveProfile => 'I already have a profile';

  @override
  String get cpSignIn => 'Sign In';

  @override
  String get cpDoneTitle => 'Profile Created Successfully!';

  @override
  String get cpDoneSub =>
      'Welcome to the TirthNow Creators community. Start sharing your yatra and Braj experiences.';

  @override
  String get cpGoProfile => 'Go to My Profile';

  @override
  String get cpFirstPost => 'Create Your First Post';

  @override
  String get cpStepAccount => 'Account';

  @override
  String get cpStepDetails => 'Details';

  @override
  String get cpStepProfile => 'Profile';

  @override
  String get cpStepInterests => 'Interests';

  @override
  String get guideOnline => 'Online · Hindi & English';

  @override
  String get guideTyping => 'Typing…';

  @override
  String get guideWelcome => 'Radhe Radhe! 🙏';

  @override
  String get guideToolScan => 'Scan a temple';

  @override
  String get guideToolPlan => 'Plan my yatra';

  @override
  String get guideToolAarti => 'Aarti times';

  @override
  String get guideTryAsking => 'Try asking';

  @override
  String get guideListen => 'Listen';

  @override
  String get gTagline => 'Explore • Learn • Experience';

  @override
  String get gHello => 'I\'m Tirth AI. How can I help you today?';

  @override
  String get gHelloSub => 'Ask anything about temples, aarti, darshan, or travel plans.';

  @override
  String get gHint => 'Ask anything about temples…';

  @override
  String get gTapToSpeak => 'Tap to speak';

  @override
  String get gAttach => 'Attach';

  @override
  String get gHistory => 'Your chats';

  @override
  String get gSignInHistory => 'Sign in to see your chats';

  @override
  String get gTempleInfo => 'Temple Info';

  @override
  String get gAartiTimings => 'Aarti Timings';

  @override
  String get gTravelGuide => 'Travel Guide';

  @override
  String get gMore => 'More';

  @override
  String get gGallery => 'Gallery';

  @override
  String get gCamera => 'Camera';

  @override
  String get gLocation => 'Location';

  @override
  String get gTripPdf => 'Trip PDF';

  @override
  String get gHighlights => 'Key Highlights:';

  @override
  String get gViewOnMap => 'View on Map';

  @override
  String get gTempleDetails => 'Temple details';

  @override
  String get gNearby => 'Temples near you';

  @override
  String get gNearbyAsk => 'Which temples are near me?';

  @override
  String get gPhotoNoMatch => 'Couldn\'t recognise this temple. Try a clearer photo of the front.';

  @override
  String get gPromptAarti => 'Aaj ki aarti timings batao';

  @override
  String get gPromptTravel => 'How do I travel around Vrindavan, Mathura and Govardhan?';

  @override
  String get gPromptWear => 'What should I wear for darshan?';

  @override
  String get gPromptParikrama => 'Govardhan parikrama kitne km hai?';

  @override
  String get gPromptFood => 'Best sattvik food near Prem Mandir?';

  @override
  String get gPromptFestival => 'Which festivals are coming up in Braj?';

  @override
  String get gPromptHolyPlaces => 'Show me details about Vrindavan Dham';

  @override
  String gAskAbout(String name) {
    return 'Show me details about $name';
  }

  @override
  String gDham(String name) {
    return '$name Dham';
  }

  @override
  String gNextAarti(String name, String time) {
    return 'Next aarti: $name at $time';
  }

  @override
  String gKmAway(String km) {
    return '$km km away';
  }

  @override
  String get stCatThali => 'Pooja thali';

  @override
  String get stCatDiya => 'Diya & dhoop';

  @override
  String get stCatGarland => 'Garlands';

  @override
  String get stCatPrasad => 'Prasad';

  @override
  String get stCatPoshak => 'Poshak';

  @override
  String get stCatTilak => 'Tulsi mala';

  @override
  String get stCatIdols => 'Idols';

  @override
  String get stCatBooks => 'Books';

  @override
  String get stCatOther => 'Other';

  @override
  String get stHeroTitle => 'Pooja essentials from Braj';

  @override
  String get stHeroSub => 'Prasad, poshak, diya and more from verified Vrindavan stores';

  @override
  String get stSearch => 'Search prasad, mala, poshak…';

  @override
  String get stTrust => 'Verified local stores · Prices include 18% GST + 5% platform charge';

  @override
  String get stEmpty => 'No items here yet';

  @override
  String get stCart => 'Your cart';

  @override
  String get stAdd => 'ADD';

  @override
  String get stAddToCart => 'Add to cart';

  @override
  String get stViewCart => 'View cart';

  @override
  String get stInclTax => 'incl. GST & charges';

  @override
  String get stSoldOut => 'Sold out';

  @override
  String get stPrice => 'Store price';

  @override
  String get stTaxAndFee => 'GST 18% + platform charge 5%';

  @override
  String get stYouPay => 'You pay';

  @override
  String get stReplaceTitle => 'Start a new cart?';

  @override
  String get stReplaceOk => 'Start new cart';

  @override
  String get stCartEmpty => 'Your cart is empty';

  @override
  String get stHowGet => 'How do you want it?';

  @override
  String get stDelivery => 'Delivery';

  @override
  String get stPickup => 'Pickup';

  @override
  String get stPhone => 'Mobile number';

  @override
  String get stPhoneInvalid => 'Enter a valid 10-digit mobile number';

  @override
  String get stAddress => 'House / room, street, landmark';

  @override
  String get stAddressInvalid => 'Enter your full address';

  @override
  String get stCity => 'City';

  @override
  String get stPincode => 'Pincode';

  @override
  String get stPickupNote => 'Collect from the store; you\'ll get a message when it is ready.';

  @override
  String get stNotes => 'Note for the store (optional)';

  @override
  String get stCouponHint => 'Enter coupon code';

  @override
  String get stApply => 'Apply';

  @override
  String get stRemove => 'Remove';

  @override
  String get stBill => 'Bill details';

  @override
  String get stItemTotal => 'Item total';

  @override
  String get stCouponDiscount => 'Coupon discount';

  @override
  String get stGst => 'GST (18%)';

  @override
  String get stPlatformFee => 'Platform charge (5%)';

  @override
  String get stToPay => 'To pay';

  @override
  String get stPlaceOrder => 'Place order';

  @override
  String stItems(int n) {
    return '$n items';
  }

  @override
  String stOnlyLeft(int n) {
    return 'Only $n left';
  }

  @override
  String stOff(int n) {
    return '$n% OFF';
  }

  @override
  String stSold(int n) {
    return '$n sold';
  }

  @override
  String stCouponApplied(String code) {
    return '$code applied';
  }

  @override
  String stReplaceBody(String a, String b) {
    return 'Your cart has items from $a. Start a new cart for $b?';
  }

  @override
  String get stayHotels => 'Hotels';

  @override
  String get stayDharamshala => 'Dharamshala';

  @override
  String get cabBike => 'Bike';

  @override
  String get cabAuto => 'Auto';

  @override
  String get cabERickshaw => 'E-rickshaw';

  @override
  String get cabHatchback => 'Car (hatchback)';

  @override
  String get cabSedan => 'Car (sedan)';

  @override
  String get cabSuv => 'Car (SUV)';

  @override
  String get cabTempo => 'Tempo traveller';

  @override
  String get cabAll => 'All';

  @override
  String get cabCar => 'Car';

  @override
  String get heroAudio => 'Aarti audio';

  @override
  String get placeMathura => 'Mathura';

  @override
  String get placeVrindavan => 'Vrindavan';

  @override
  String get placeGovardhan => 'Govardhan';

  @override
  String get placeBarsana => 'Barsana';

  @override
  String get placeGokul => 'Gokul';

  @override
  String get placeNandgaon => 'Nandgaon';

  @override
  String get plannerHeading => 'Plan your Yatra with TirthNow';

  @override
  String get stShopByCategory => 'Shop by category';

  @override
  String get stComingSoon =>
      'Products for this category are being listed. Items you will find here:';

  @override
  String get prohibited => 'Prohibited';

  @override
  String get whyFamous => 'Why it is famous';

  @override
  String get builtWhen => 'Built';

  @override
  String get visitorsYear => 'Pilgrims a year';

  @override
  String get specialities => 'What makes it special';

  @override
  String get aartiAlertTitle => 'Notify me when aarti starts';

  @override
  String get aartiAlertSub => 'A notification as each aarti begins, even if the app is closed';

  @override
  String get aartiAlertOn => 'You will be notified when aarti starts';

  @override
  String get aartiAlertOff => 'Aarti notifications turned off';

  @override
  String get arrival => 'Arrival';

  @override
  String get departure => 'Departure';

  @override
  String get localTravel => 'Local travel';

  @override
  String get localErickshaw => 'E-rickshaw';

  @override
  String get localCab => 'Cab';

  @override
  String get localWalk => 'On foot';

  @override
  String get localOwn => 'Own vehicle';

  @override
  String get currentLocation => 'Current location';

  @override
  String get locationApprox => 'Approximate — turn on GPS for exact pickup';

  @override
  String get locating => 'Finding your location…';

  @override
  String get whereTo => 'Where to?';

  @override
  String get searchPlaces => 'Search temples, stations, ghats…';

  @override
  String get popularPlaces => 'Popular places';

  @override
  String get temples => 'Temples';

  @override
  String get heroMorpankh => 'Morpankh';

  @override
  String get heroMurti => 'Murti';

  @override
  String get panditJi => 'Pandit Ji';

  @override
  String get panditHeroSub => 'Book a learned pandit for puja, path, jyotish and more';

  @override
  String get panditPuja => 'Puja';

  @override
  String get panditPath => 'Path';

  @override
  String get panditJyotish => 'Jyotish';

  @override
  String get panditPalmistry => 'Palmistry';

  @override
  String get panditAstrology => 'Astrology';

  @override
  String get panditPujaSub => 'Katha, havan, griha pravesh';

  @override
  String get panditPathSub => 'Sundarkand, Bhagwat, Gita';

  @override
  String get panditJyotishSub => 'Kundli, milan, muhurat';

  @override
  String get panditPalmistrySub => 'Hast rekha reading';

  @override
  String get panditAstrologySub => 'Rashi, numerology, remedies';

  @override
  String get panditTrust => 'Verified pandits of Braj · Prices + 18% GST + 5% platform charge';

  @override
  String get panditEmpty => 'No pandit services here yet.';

  @override
  String panditHours(String h) {
    return '$h hr';
  }

  @override
  String panditMinutes(String m) {
    return '$m min';
  }

  @override
  String get panditChooseDate => 'Choose date and time';

  @override
  String get panditNoSlots => 'No free times in the next two weeks.';

  @override
  String get panditWhere => 'Where';

  @override
  String get panditAtHome => 'At home';

  @override
  String get panditAtTemple => 'At temple';

  @override
  String get panditOnline => 'Video call';

  @override
  String get panditAddress => 'Address for the puja';

  @override
  String get panditAddressRequired => 'Add the full address';

  @override
  String get panditSankalp => 'Sankalp details';

  @override
  String get panditSankalpHint => 'Names of family members, gotra, occasion';

  @override
  String get panditBirthDetails => 'Birth details';

  @override
  String get panditBirthHint => 'Date, time and place of birth for each person';

  @override
  String get panditSamagriNote =>
      'The pandit will call you after booking and share the samagri list.';

  @override
  String panditBook(String price) {
    return 'Book for $price';
  }

  @override
  String get quickPandit => 'Pandit Ji';

  @override
  String get heroTabPandit => 'Pandit Ji';

  @override
  String get heroPanditTitle => 'Pandit Ji';

  @override
  String get heroPanditSub => 'Puja, path and jyotish by learned pandits of Braj.';

  @override
  String get heroKundli => 'Kundli';

  @override
  String get heroHavan => 'Havan';

  @override
  String get panditHeroTitle => 'Book Pandit Ji';

  @override
  String get panditSearch => 'Search puja, path, kundli…';

  @override
  String get panditStep1 => 'Choose a puja or consultation';

  @override
  String get panditStep2 => 'Pick date, time and place';

  @override
  String get panditStep3 => 'Pandit Ji calls you to confirm';

  @override
  String get panditOurPandits => 'Our pandits';

  @override
  String get panditAllServices => 'All services';

  @override
  String get panditVerified => 'Verified';

  @override
  String panditYears(String y) {
    return '$y+ yrs experience';
  }

  @override
  String panditServicesCount(String n) {
    return '$n services';
  }

  @override
  String get panditInclTax => 'incl. GST & fee';

  @override
  String get panditStepWhen => 'When';

  @override
  String get panditStepWhere => 'Where';

  @override
  String get panditStepDetails => 'Details';

  @override
  String get panditChooseTime => 'Choose a time';

  @override
  String get panditAtHomeSub => 'Pandit Ji comes to your home or hotel';

  @override
  String get panditOnlineSub => 'Video call on your phone';

  @override
  String get panditAtTempleSub => 'At a temple or the pandit\'s place in Braj';

  @override
  String get panditSummary => 'Booking summary';

  @override
  String get panditDakshina => 'Dakshina';

  @override
  String get panditTaxes => 'GST & platform fee';

  @override
  String get panditTotal => 'Total';

  @override
  String panditPromise(String h) {
    return 'Free cancellation up to $h hours before. Pandit Ji will call you with the samagri list.';
  }

  @override
  String get panditBack => 'Back';

  @override
  String get panditContinue => 'Continue';

  @override
  String get panditPayBook => 'Pay & book';

  @override
  String get panditPromiseNoFree => 'Pandit Ji will call you after booking with the samagri list.';

  @override
  String get chantRadhe => 'Radhe Radhe';

  @override
  String get chantRam => 'Siya Ram';

  @override
  String get chantTap => 'Tap to chant';

  @override
  String get chantReset => 'Reset';

  @override
  String chantMalas(int count) {
    return '$count mala';
  }

  @override
  String get chantTitle => 'Jaap';

  @override
  String get chantGreeting => 'Jai Shri Radhe Krishna';

  @override
  String get chantHubSub => 'Your daily jaap companion';

  @override
  String get chantCounter => 'Chant Counter';

  @override
  String get chantCounterSub => 'Start your jaap with a mala counter';

  @override
  String get chantAll => 'All Chants';

  @override
  String get chantMine => 'My Japa';

  @override
  String get chantFavourites => 'Favourites';

  @override
  String get chantContinue => 'Continue your sadhana';

  @override
  String get chantRecommended => 'Today\'s recommended';

  @override
  String get chantPopular => 'Popular';

  @override
  String get chantSearch => 'Search mantra or deity';

  @override
  String get chantCatAll => 'All';

  @override
  String get chantCatNaam => 'Naam jaap';

  @override
  String get chantCatMantra => 'Mantra';

  @override
  String get chantCatVedic => 'Vedic';

  @override
  String get chantCount => 'Count';

  @override
  String get chantSetTarget => 'Set target';

  @override
  String get chantAuto => 'Chant aloud';

  @override
  String get chantAloudOn => 'Chanting aloud — each recitation counts';

  @override
  String get chantTapHint => 'Tap the mala to count';

  @override
  String get chantTimer => 'Timer';

  @override
  String get chantTimerOff => 'Off';

  @override
  String get chantVibrate => 'Vibration';

  @override
  String get chantShare => 'Share';

  @override
  String get chantMalaComplete => 'One mala complete. Radhe Radhe!';

  @override
  String get chantToday => 'Today';

  @override
  String get chantTotal => 'Total';

  @override
  String get chantStreakLabel => 'Day streak';

  @override
  String get chantLast7 => 'Last 7 days';

  @override
  String get chantNoFavourites => 'Tap the heart on a chant to keep it here.';

  @override
  String get chantNoResults => 'No chant found.';

  @override
  String get chantNoJapa => 'Your jaap history will appear here.';

  @override
  String get chantAllLink => 'All chants';

  @override
  String chantProgress(int target, int count) {
    return 'Target $target · Done $count';
  }

  @override
  String chantMinutes(int n) {
    return '$n min';
  }

  @override
  String chantShareText(String mantra, int count) {
    return 'I have chanted $mantra $count times on TirthNow.';
  }

  @override
  String get legalTitle => 'Legal & policies';

  @override
  String get legalLicences => 'Open-source licences';

  @override
  String legalUpdated(String date) {
    return 'Last updated: $date';
  }

  @override
  String get legalNotAffiliated =>
      'TirthNow is not affiliated with, or endorsed by, any temple or temple trust. Temple names and information are shown for pilgrim guidance.';

  @override
  String get disclaimerSos =>
      'SOS alerts your chosen contacts. It does not replace calling 112 or local emergency services, and delivery depends on your network.';

  @override
  String get disclaimerAi =>
      'AI answers can be incomplete or wrong. Aarti times come from the temple database and may change; please confirm locally.';

  @override
  String get disclaimerPandit =>
      'Pandit, jyotish and astrology services are offered by independent pandits for spiritual guidance. No particular outcome is promised.';

  @override
  String get disclaimerTemple =>
      'Information is for guidance and may change. TirthNow is not affiliated with this temple or its trust.';

  @override
  String disclaimerMarketplace(String partner) {
    return 'Sold and fulfilled by $partner, an independent partner. Price includes GST and the TirthNow platform fee.';
  }

  @override
  String get locationDisclosureTitle => 'Share your live location?';

  @override
  String get locationDisclosureBody =>
      'While this trip is active, TirthNow collects your location and shows it to the family groups you have allowed, and in the tracking link you share. Sharing stops when you end the trip or turn it off. Location is not used for ads.';

  @override
  String get locationAllow => 'Allow and start';

  @override
  String get locationNotNow => 'Start without sharing';

  @override
  String get aartiAudioUnavailable => 'Licensed temple recordings of this aarti are coming soon.';

  @override
  String chantYourTotal(int count) {
    return 'Your chants: $count';
  }

  @override
  String get chantTodays => 'Today\'s chants';

  @override
  String get chantStartBtn => 'Start';

  @override
  String get chantStopBtn => 'Stop';

  @override
  String get chantAutoOn => 'Chanting… auto count';

  @override
  String get walletTitle => 'Wallet & rewards';

  @override
  String get walletSignIn =>
      'Sign in to earn TirthNow coins: welcome bonus, daily check-in and referrals.';

  @override
  String get walletCoins => 'TirthNow coins';

  @override
  String get walletSpendSoon => 'Use coins at checkout: 1 coin = 1 paisa off the platform fee.';

  @override
  String get walletDaily => 'Daily check-in';

  @override
  String walletDailySub(int coins, int bonus) {
    return '+$coins coins every day, +$bonus bonus on day 7';
  }

  @override
  String walletDay(int n) {
    return 'Day $n';
  }

  @override
  String walletCheckIn(int coins) {
    return 'Check in · +$coins';
  }

  @override
  String walletCheckedIn(int coins) {
    return '+$coins coins added. Radhe Radhe!';
  }

  @override
  String walletCheckedInToday(int streak) {
    return 'Checked in today · $streak-day streak';
  }

  @override
  String get walletRefer => 'Refer & earn';

  @override
  String walletReferSub(int inviter, int friend) {
    return 'You get $inviter coins, your friend gets $friend';
  }

  @override
  String walletInvited(int count) {
    return '$count friends joined with your code';
  }

  @override
  String get walletInvite => 'Invite';

  @override
  String walletShareText(String code, int coins) {
    return 'Join me on TirthNow for your Braj yatra — live aarti, stays, Pandit Ji and more. Use my code $code to get $coins coins: https://tirthnow.com';
  }

  @override
  String get walletHaveCode => 'Have a friend\'s code?';

  @override
  String walletHaveCodeSub(int coins, int days) {
    return 'Get $coins coins. Valid within $days days of sign-up.';
  }

  @override
  String get walletCodeHint => 'Referral code';

  @override
  String get walletApply => 'Apply';

  @override
  String walletCodeApplied(int coins) {
    return 'Code applied: +$coins coins';
  }

  @override
  String get walletHistory => 'Coin history';

  @override
  String get walletNoHistory => 'No coins yet.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get chantPause => 'Pause';

  @override
  String get chantResume => 'Play';

  @override
  String get chantSwitch => 'Switch';

  @override
  String get chantPaused => 'Paused';

  @override
  String walletUseCoinsTitle(int coins) {
    return 'Use your $coins coins?';
  }

  @override
  String get walletUseCoinsBody =>
      'Coins pay part of the platform fee (1 coin = 1 paisa). The final amount is shown at payment.';

  @override
  String get walletUseCoinsYes => 'Use coins';

  @override
  String get walletUseCoinsNo => 'Pay without coins';

  @override
  String get chantPrev => 'Previous chant';

  @override
  String get chantNext => 'Next chant';

  @override
  String get chadhavaTitle => 'Chadhava';

  @override
  String get chadhavaSub => 'Offer flowers, bhog and diya at a Braj temple in your name';

  @override
  String get chadhavaStep1 => 'Choose temple';

  @override
  String get chadhavaStep2 => 'Pick offerings';

  @override
  String get chadhavaStep3 => 'Sankalp in your name';

  @override
  String get chadhavaTemple => 'Where should we offer?';

  @override
  String get chadhavaOfferings => 'Offerings';

  @override
  String get chadhavaAll => 'All';

  @override
  String get chadhavaSankalp => 'Sankalp details';

  @override
  String get chadhavaName => 'Name for the sankalp';

  @override
  String get chadhavaGotra => 'Gotra (optional)';

  @override
  String get chadhavaWish => 'Your prayer (optional)';

  @override
  String get chadhavaOffer => 'Offer chadhava';

  @override
  String chadhavaItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n offerings',
      one: '1 offering',
    );
    return '$_temp0';
  }

  @override
  String get chadhavaNeedTemple => 'Choose a temple first';

  @override
  String get chadhavaNeedItem => 'Add at least one offering';

  @override
  String get chadhavaNeedName => 'Enter a name for the sankalp';

  @override
  String get chadhavaNote =>
      'Our seva partner places the offering at the temple with your sankalp; prasad is shared with sevaks there.';

  @override
  String get chadhavaEmpty => 'No offerings are listed yet. Please check back soon.';

  @override
  String get chadhavaAdd => 'Add';

  @override
  String get panchangTitle => 'Panchang';

  @override
  String get panchangSub => 'Tithi, nakshatra and muhurat for Braj';

  @override
  String get panchangToday => 'Today';

  @override
  String get panchangTithi => 'Tithi';

  @override
  String get panchangNakshatra => 'Nakshatra';

  @override
  String get panchangYoga => 'Yoga';

  @override
  String get panchangKarana => 'Karana';

  @override
  String get panchangVara => 'Vaar';

  @override
  String get panchangShukla => 'Shukla Paksha';

  @override
  String get panchangKrishna => 'Krishna Paksha';

  @override
  String get panchangSunrise => 'Sunrise';

  @override
  String get panchangSunset => 'Sunset';

  @override
  String panchangUntil(String time) {
    return 'until $time';
  }

  @override
  String panchangMonth(String month, int year) {
    return '$month · Vikram Samvat $year';
  }

  @override
  String get panchangGood => 'Auspicious times';

  @override
  String get panchangAvoid => 'Times to avoid';

  @override
  String get panchangAbhijit => 'Abhijit muhurat';

  @override
  String get panchangBrahma => 'Brahma muhurat';

  @override
  String get panchangRahu => 'Rahu kaal';

  @override
  String get panchangYama => 'Yamaganda';

  @override
  String get panchangGulika => 'Gulika kaal';

  @override
  String get panchangNote =>
      'Calculated on your phone for Mathura–Vrindavan; times can differ by a few minutes. Ask a pandit before fixing a muhurat.';

  @override
  String get crowdTempleWise => 'Temple-wise crowd';

  @override
  String crowdTotalNow(String count) {
    return '$count people at Braj temples now';
  }

  @override
  String get crowdLive => 'Live (Google Maps)';

  @override
  String get crowdEstimate => 'Estimate';

  @override
  String crowdUpdatedAt(String time) {
    return 'updated $time';
  }

  @override
  String get crowdHigh => 'High';

  @override
  String get crowdModerate => 'Moderate';

  @override
  String get crowdLow => 'Low';

  @override
  String crowdPeopleApprox(String people, String percent) {
    return '$people people · $percent% busy';
  }

  @override
  String get crowdNoteEstimate =>
      'Estimate from a typical temple day and each temple\'s usual crowd. Live Google Maps data appears once it is connected. People counts are approximate.';

  @override
  String get crowdNoteGoogle =>
      'Busyness from Google Maps popular times (live where available, otherwise this hour\'s forecast). People counts are approximate.';

  @override
  String get quickMore => 'More';

  @override
  String get quickLess => 'Less';

  @override
  String get nearbyTitle => 'Find Temples Near Me';

  @override
  String get nearbySub => 'Temples around you with distance, live crowd and Google Maps directions';

  @override
  String get nearbyCta => 'Find temples';

  @override
  String get nearbyLocating => 'Finding your location…';

  @override
  String get nearbyApprox =>
      'Location is off or not allowed, so we are showing temples around Vrindavan. Turn on location and pull down to refresh.';

  @override
  String nearbyFound(int count) {
    return '$count temples within 50 km of you, nearest first';
  }

  @override
  String kmAway(String km) {
    return '$km km away';
  }

  @override
  String get bookingsSub => 'Your travel details at a glance';

  @override
  String get noMoreBookings => 'No more bookings';

  @override
  String get noBookingsYet => 'No bookings yet';

  @override
  String get bookNextTrip => 'Book your next trip with TirthNow';

  @override
  String get bookATrip => 'Book a trip';

  @override
  String get tripDate => 'Trip date';

  @override
  String get tripDateTime => 'Trip date & time';

  @override
  String get bookingDetails => 'Booking details';

  @override
  String get paymentStatus => 'Payment status';

  @override
  String get tripCompleted => 'Trip completed!';

  @override
  String get thanksForTravelling => 'Thank you for travelling with TirthNow 🙏';

  @override
  String get discount => 'Discount';

  @override
  String get bookingFrom => 'From';

  @override
  String get sendLinkToFamily => 'Send link to family';

  @override
  String get sendLinkHint =>
      'They get a tracking link by WhatsApp or SMS. It opens in any browser, no app needed.';

  @override
  String get sendLink => 'Send link';

  @override
  String get addFamilyContactsFirst => 'Add family contacts first';

  @override
  String get waitingForGps => 'Waiting for the first GPS fix…';

  @override
  String get whatsappUpdates => 'WhatsApp updates';

  @override
  String get whatsappUpdatesHint => 'Booking confirmation, pickup and drop messages on WhatsApp';

  @override
  String get emailUpdates => 'Email updates';

  @override
  String get emailUpdatesHint => 'Booking confirmation and trip messages by email';

  @override
  String linkSentTo(String names) {
    return 'Link sent to $names';
  }

  @override
  String locationStale(int mins) {
    return 'Last location $mins min ago · may be out of date';
  }

  @override
  String get otpTooMany => 'Too many attempts. Please wait a few minutes and try again.';

  @override
  String get gAnswerLanguage => 'Answer language';

  @override
  String get gAnswerAppLang => 'Same as the app';

  @override
  String get gModeChat => 'Chat';

  @override
  String get guideCallTitle => 'Talk live';

  @override
  String get guideCallConnecting => 'Connecting…';

  @override
  String get guideCallListening => 'Listening… speak any time';

  @override
  String get guideCallSpeaking => 'Guide is speaking';

  @override
  String get guideCallEnd => 'End call';

  @override
  String get guideCallMute => 'Mute';

  @override
  String get guideCallUnmute => 'Unmute';

  @override
  String get guideCallFailed => 'Could not start the call. Please try again.';

  @override
  String get guideCallStart => 'Start call';

  @override
  String get guideCallHint =>
      'Ask anything about temples across India, especially Braj. You can interrupt any time.';

  @override
  String get guideCallName => 'TirthNow Guide';

  @override
  String get guideCallLive => 'Live';

  @override
  String get guideCallReady => 'Ready to talk';

  @override
  String get guideCallTry => 'YOU CAN ASK';

  @override
  String get guideCallQ1 => 'When should I visit Banke Bihari?';

  @override
  String get guideCallQ2 => 'Tell me the story of Govardhan';

  @override
  String get guideCallQ3 => 'Best temples to see in Kashi';

  @override
  String get ridePickupHint => 'Pickup location';

  @override
  String get rideDropHint => 'Where to?';

  @override
  String get rideNoResults => 'No places found. Try another name or set on map.';

  @override
  String get rideSetOnMap => 'Set location on map';

  @override
  String get ridePopular => 'Popular places';

  @override
  String get rideDroppedPin => 'Pinned location';

  @override
  String get rideMapNeedsKey => 'Live map appears once the Google Maps key is added.';

  @override
  String get rideConfirmLocation => 'Confirm location';

  @override
  String get rideGreeting => 'Ride anywhere in Braj';

  @override
  String get rideNow => 'Ride now';

  @override
  String get rideSchedule => 'Schedule';

  @override
  String get noCabs => 'No rides available on this route right now.';

  @override
  String get ridePayOnline => 'Pay online · fare fixed before you ride';

  @override
  String get rideChoose => 'Choose a ride';

  @override
  String get rideFinding => 'Finding your driver…';

  @override
  String get rideFindingSub => 'Nearby drivers are seeing your request';

  @override
  String get rideDriverComing => 'Driver is on the way';

  @override
  String get rideShareOtp => 'Share the OTP with your driver to start the ride';

  @override
  String get rideOnTrip => 'On the way to';

  @override
  String get rideDone => 'You have arrived. Jai Shri Krishna!';

  @override
  String get rideCancelled => 'Ride cancelled';

  @override
  String get ridePaying => 'Completing payment…';

  @override
  String get rideDriver => 'Your driver';

  @override
  String get rideOtp => 'Ride OTP';

  @override
  String get rideCancel => 'Cancel ride';

  @override
  String get rideRate => 'Rate your ride';

  @override
  String rideBook(String vehicle) {
    return 'Book $vehicle';
  }

  @override
  String rideMinAway(int minutes) {
    return '$minutes min away';
  }

  @override
  String rideDropBy(String time) {
    return 'Drop $time';
  }

  @override
  String get foodWhere => 'Vrindavan · Mathura · Braj';

  @override
  String get foodSearch => 'Search restaurant or dish';

  @override
  String get foodPromoTitle => 'Pure satvik bhojan near the temples';

  @override
  String get foodPromoSub => 'Order ahead, pick up hot after darshan';

  @override
  String get foodOnYourMind => 'WHAT\'S ON YOUR MIND?';

  @override
  String get foodNearest => 'Nearest';

  @override
  String get foodOpenNow => 'Taking orders';

  @override
  String get foodPickupReady => 'Order ahead · Pickup';

  @override
  String get foodClosed => 'Not taking orders now';

  @override
  String get foodJain => 'Jain';

  @override
  String get foodCheckout => 'Checkout';

  @override
  String get tourMenu => 'App tour';

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourNext => 'Next';

  @override
  String get tourStart => 'Let\'s begin · Radhe Radhe';

  @override
  String get tourTryIt => 'Try it now';

  @override
  String get tourTemplesTitle => 'Temples & live aarti';

  @override
  String get tourTemplesBody =>
      'Every Braj temple with its next aarti, history, prohibited items and directions. Turn on the bell to get a push when aarti starts.';

  @override
  String get tourCrowdTitle => 'Live crowd';

  @override
  String get tourCrowdBody =>
      'See how busy each temple is right now — High, Moderate or Low — and plan your darshan for a calmer time.';

  @override
  String get tourGuideTitle => 'AI Guide & voice call';

  @override
  String get tourGuideBody =>
      'Ask anything about Braj and Indian temples by text or voice, scan a photo, or call the guide and just talk.';

  @override
  String get tourJaapTitle => 'Jaap, aarti & panchang';

  @override
  String get tourJaapBody =>
      'Chant Radhe Radhe with the community counter, sing along with aartis and check today’s tithi.';

  @override
  String get tourChadhavaTitle => 'Chadhava & Temple Store';

  @override
  String get tourChadhavaBody =>
      'Offer phool, bhog or deep daan in your name, and buy poshak, murtis and pooja items.';

  @override
  String get tourBookTitle => 'Stays, food & cabs';

  @override
  String get tourBookBody =>
      'Book hotels and dharamshalas, order satvik food ahead and ride anywhere in Braj with a fixed fare.';

  @override
  String get tourPanditTitle => 'Pandit Ji';

  @override
  String get tourPanditBody =>
      'Book a puja, path or jyotish consultation — at home, at the temple or online.';

  @override
  String get tourSafetyTitle => 'My Trips, family & SOS';

  @override
  String get tourSafetyBody =>
      'Share your trip with family, track each other in crowds and press SOS if you ever need help.';

  @override
  String foodCount(int count) {
    return '$count restaurants around you';
  }

  @override
  String foodFrom(String price) {
    return 'Dishes from $price';
  }

  @override
  String foodItems(int count) {
    return '$count items';
  }

  @override
  String get aartiFeatured => 'Aarti of the day';

  @override
  String get aartiAll => 'All';

  @override
  String get aartiListen => 'Listen';

  @override
  String aartiVerseCount(int count) {
    return '$count verses';
  }

  @override
  String get aartiNowSinging => 'Now singing';

  @override
  String get tripsMore => 'More for your yatra';

  @override
  String tripsDone(int count) {
    return '$count yatras completed';
  }

  @override
  String get aartiHeroSub =>
      'Feel the divine vibes with sacred aartis of Shri Krishna and every deity';

  @override
  String get aartiTabAll => 'All Aarti';

  @override
  String get aartiTabFav => 'Favorites';

  @override
  String get aartiSearch => 'Search aarti…';

  @override
  String get aartiLyrics => 'Lyrics';

  @override
  String get aartiAudio => 'Audio';

  @override
  String get aartiNoFav => 'Tap the heart on an aarti to save it here';

  @override
  String get aartiNoResults => 'No aarti found';

  @override
  String get aartiFilterDeity => 'Filter by deity';

  @override
  String get tripsHeroSub => 'Plan your next Braj Yatra';

  @override
  String get tripsTagline => 'Travel • Explore • Devote';

  @override
  String get guideCallUnavailable =>
      'The voice guide is not available right now. Please try again later, or type your question in the AI Guide.';

  @override
  String get liveTitle => 'Live Aarti Darshan';

  @override
  String get liveSub => 'Watch aarti live from Braj temples on their own YouTube channels.';

  @override
  String get liveNote =>
      'Streams come from the temples\' own YouTube channels and play here in the app.';

  @override
  String get liveWatch => 'Watch live';

  @override
  String get liveBadge => 'LIVE';

  @override
  String get liveBannerTitle => 'Live Aarti from Braj';

  @override
  String get liveBannerSub => 'Banke Bihari · ISKCON · Chandrodaya';

  @override
  String get liveTempleAction => 'Live';

  @override
  String get liveOpenYoutube => 'Open in YouTube';

  @override
  String get livePlayerHint =>
      'If the temple is not live right now the player says so; tap Open in YouTube for its recent aartis.';

  @override
  String get liveMore => 'More live darshan';

  @override
  String get liveHomeTitle => 'Braj Live Darshan';

  @override
  String get liveBadgeChip => 'Live';

  @override
  String get liveChipAarti => 'Aarti';

  @override
  String get liveChipDarshan => 'Darshan';

  @override
  String get liveChipKirtan => 'Kirtan';

  @override
  String get liveChipLibrary => 'Library';

  @override
  String get liveNow => 'Live now';

  @override
  String get liveTemples => 'Temples streaming';

  @override
  String get liveAlertsTitle => 'Daily aarti alerts';

  @override
  String get liveAlertsSub => 'Open a temple and turn on its aarti alert';

  @override
  String get profileSectionApp => 'App & preferences';

  @override
  String get profileSectionSafety => 'Safety & support';

  @override
  String get profileSectionAccount => 'Account';

  @override
  String get profileSosSub => 'Instant help in an emergency';

  @override
  String get sankalpTitle => 'Sankalp Seva';

  @override
  String get sankalpTagline => 'Your wish, offered at Giriraj Ji by a pandit with mantra jaap';

  @override
  String get sankalpChoose => 'Choose your sankalp';

  @override
  String get sankalpChooseService => 'Where the sankalp is taken';

  @override
  String get sankalpMantraTitle => 'Mantra and jaap';

  @override
  String sankalpJapCount(String count) {
    return '$count jaap';
  }

  @override
  String sankalpByPandit(String name) {
    return 'By $name';
  }

  @override
  String get sankalpNoMantra =>
      'Panditji chooses the mantra for this sankalp and tells you before the seva.';

  @override
  String get sankalpDetails => 'Booking details';

  @override
  String get sankalpName => 'Devotee\'s name *';

  @override
  String get sankalpGotra => 'Gotra';

  @override
  String get sankalpWish => 'Your wish (manokamna)';

  @override
  String get sankalpDate => 'Puja date';

  @override
  String get sankalpTime => 'Time';

  @override
  String get sankalpFee => 'Seva fee';

  @override
  String get sankalpContinue => 'Continue';

  @override
  String get sankalpTrust => 'Confirmed by the temple • Secure booking';

  @override
  String get sankalpNone => 'No sankalp seva is open right now. Please check again soon.';

  @override
  String get sankalpPickCategory => 'Choose a sankalp first';

  @override
  String get sankalpPickSlot => 'Choose a date and time';

  @override
  String get sankalpHomeLine => 'Giriraj Ji seva →';

  @override
  String get sankalpNotesName => 'Name';

  @override
  String get abhTitle => 'Giriraj Ji Abhishek Seva';

  @override
  String get abhPlace => 'Danghati Mandir · Govardhan';

  @override
  String get abhDeity => 'Shri Giriraj Ji Maharaj';

  @override
  String get abhSub =>
      'Offer abhishek at Danghati Mandir and seek the blessings of Shri Giriraj Ji Maharaj.';

  @override
  String get abhFrom => 'Starting from';

  @override
  String get abhIncluded => 'What\'s included';

  @override
  String get abhGanga => 'Ganga jal abhishek';

  @override
  String get abhRabdi => 'Rabdi abhishek';

  @override
  String get abhItar => 'Itar samarpan';

  @override
  String get abhLive => 'Live video darshan';

  @override
  String get abhRecording => 'Video recording';

  @override
  String get abhPrasad => 'Prasad & blessings';

  @override
  String get abhPackage => 'Standard Abhishek Seva';

  @override
  String get abhPackageSub => 'Ganga jal, rabdi, itar + live darshan & recording';

  @override
  String get abhAtTemple => 'Seva at Danghati Mandir';

  @override
  String get abhSecure => '100% secure payment';

  @override
  String get abhPickDate => 'Select date & book';

  @override
  String get abhBook => 'Book now';

  @override
  String get abhCard => 'Abhishek at Danghati Mandir, live darshan';

  @override
  String get abhNone => 'Abhishek Seva is not open right now. Please check again soon.';

  @override
  String get aiPandit => 'AI Pandit Ji';

  @override
  String get panditCallTitle => 'Puja · Path · Jyotish · Palmistry';

  @override
  String get panditCallHint =>
      'Ask Pandit Ji about puja vidhi, path, kundli, grah dosh, palmistry or which seva suits your wish. You can interrupt any time.';

  @override
  String get panditCallSpeaking => 'Pandit Ji is speaking';

  @override
  String get panditCallQ1 => 'Which puja for griha pravesh?';

  @override
  String get panditCallQ2 => 'What does sade sati mean for me?';

  @override
  String get panditCallQ3 => 'Read my heart line';

  @override
  String walletWorth(String amount) {
    return 'Worth $amount off at checkout';
  }

  @override
  String get walletStreakLabel => 'Day streak';

  @override
  String get walletFriendsLabel => 'Friends';

  @override
  String get walletEarnedLabel => 'Earned';

  @override
  String get walletWays => 'Ways to earn';

  @override
  String get walletWayCheckIn => 'Daily check-in';

  @override
  String get walletWayInvite => 'Invite a friend';

  @override
  String get walletWayWelcome => 'Welcome gift';

  @override
  String walletBonusIn(int days, int bonus) {
    return '$days more days to the +$bonus bonus';
  }

  @override
  String get walletFilterAll => 'All';

  @override
  String get walletFilterIn => 'Earned';

  @override
  String get walletFilterOut => 'Spent';

  @override
  String get regStepDetails => 'Your details';

  @override
  String get regStepVerify => 'Verify';

  @override
  String get regPerkCoins => 'Welcome coins';

  @override
  String get regPerkSeva => 'Book seva & stays';

  @override
  String get regPerkFamily => 'Family safety';
}
