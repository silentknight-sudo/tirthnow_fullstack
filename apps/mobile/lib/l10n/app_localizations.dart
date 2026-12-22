import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('hi')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Tirth Now'**
  String get appName;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTemples.
  ///
  /// In en, this message translates to:
  /// **'Temples'**
  String get navTemples;

  /// No description provided for @navBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get navBook;

  /// No description provided for @navGuide.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get navGuide;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get errorGeneric;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Showing saved data where possible.'**
  String get errorOffline;

  /// No description provided for @emptyList.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get emptyList;

  /// No description provided for @signInToContinue.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your phone to continue.'**
  String get signInToContinue;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Every tirth, right now.'**
  String get welcomeTitle;

  /// No description provided for @welcomeSub.
  ///
  /// In en, this message translates to:
  /// **'Aarti times, darshan, stays, rides, SOS and an AI guide for your yatra in Braj.'**
  String get welcomeSub;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get chooseLanguage;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'10-digit number'**
  String get phoneHint;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit Indian mobile number.'**
  String get phoneInvalid;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @otpLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit OTP'**
  String get otpLabel;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {phone}'**
  String otpSentTo(Object phone);

  /// No description provided for @otpInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code.'**
  String get otpInvalid;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @mockOtpHint.
  ///
  /// In en, this message translates to:
  /// **'Test mode: use 123456'**
  String get mockOtpHint;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get continueAsGuest;

  /// No description provided for @guestNote.
  ///
  /// In en, this message translates to:
  /// **'Guests can browse, ask the guide and use SOS. Sign in to book.'**
  String get guestNote;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Radhe Radhe{name}'**
  String greeting(Object name);

  /// No description provided for @nextAarti.
  ///
  /// In en, this message translates to:
  /// **'Next aarti'**
  String get nextAarti;

  /// No description provided for @startsIn.
  ///
  /// In en, this message translates to:
  /// **'Starts in'**
  String get startsIn;

  /// No description provided for @upcomingAartis.
  ///
  /// In en, this message translates to:
  /// **'Upcoming aartis'**
  String get upcomingAartis;

  /// No description provided for @festivals.
  ///
  /// In en, this message translates to:
  /// **'Festivals'**
  String get festivals;

  /// No description provided for @weather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get weather;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @nearbyTemples.
  ///
  /// In en, this message translates to:
  /// **'Temples'**
  String get nearbyTemples;

  /// No description provided for @noUpcomingAarti.
  ///
  /// In en, this message translates to:
  /// **'No aarti scheduled in the next few hours.'**
  String get noUpcomingAarti;

  /// No description provided for @feelsLike.
  ///
  /// In en, this message translates to:
  /// **'Feels like {temp}'**
  String feelsLike(Object temp);

  /// No description provided for @searchTemples.
  ///
  /// In en, this message translates to:
  /// **'Search temples'**
  String get searchTemples;

  /// No description provided for @crowd.
  ///
  /// In en, this message translates to:
  /// **'Crowd'**
  String get crowd;

  /// No description provided for @crowdLevel0.
  ///
  /// In en, this message translates to:
  /// **'Very low'**
  String get crowdLevel0;

  /// No description provided for @crowdLevel1.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get crowdLevel1;

  /// No description provided for @crowdLevel2.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get crowdLevel2;

  /// No description provided for @crowdLevel3.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get crowdLevel3;

  /// No description provided for @crowdLevel4.
  ///
  /// In en, this message translates to:
  /// **'Very high'**
  String get crowdLevel4;

  /// No description provided for @aartiSchedule.
  ///
  /// In en, this message translates to:
  /// **'Aarti schedule'**
  String get aartiSchedule;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @remindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get remindMe;

  /// No description provided for @reminderSet.
  ///
  /// In en, this message translates to:
  /// **'Reminder set'**
  String get reminderSet;

  /// No description provided for @reminderRemoved.
  ///
  /// In en, this message translates to:
  /// **'Reminder removed'**
  String get reminderRemoved;

  /// No description provided for @directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directions;

  /// No description provided for @dressCode.
  ///
  /// In en, this message translates to:
  /// **'Dress code'**
  String get dressCode;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @live.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get live;

  /// No description provided for @watchLive.
  ///
  /// In en, this message translates to:
  /// **'Watch live'**
  String get watchLive;

  /// No description provided for @timesFromTemple.
  ///
  /// In en, this message translates to:
  /// **'Times come from the temple\'s published schedule.'**
  String get timesFromTemple;

  /// No description provided for @bookTitle.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get bookTitle;

  /// No description provided for @stays.
  ///
  /// In en, this message translates to:
  /// **'Stays'**
  String get stays;

  /// No description provided for @cabs.
  ///
  /// In en, this message translates to:
  /// **'Cabs'**
  String get cabs;

  /// No description provided for @food.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get food;

  /// No description provided for @experiences.
  ///
  /// In en, this message translates to:
  /// **'Experiences'**
  String get experiences;

  /// No description provided for @myBookings.
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get myBookings;

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get checkIn;

  /// No description provided for @checkOut.
  ///
  /// In en, this message translates to:
  /// **'Check-out'**
  String get checkOut;

  /// No description provided for @guests.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get guests;

  /// No description provided for @rooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get rooms;

  /// No description provided for @perNight.
  ///
  /// In en, this message translates to:
  /// **'per night'**
  String get perNight;

  /// No description provided for @selectRoom.
  ///
  /// In en, this message translates to:
  /// **'Select room'**
  String get selectRoom;

  /// No description provided for @bookNow.
  ///
  /// In en, this message translates to:
  /// **'Book now'**
  String get bookNow;

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String payNow(Object amount);

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @taxes.
  ///
  /// In en, this message translates to:
  /// **'Taxes'**
  String get taxes;

  /// No description provided for @fees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get fees;

  /// No description provided for @cancellationPolicy.
  ///
  /// In en, this message translates to:
  /// **'Cancellation policy'**
  String get cancellationPolicy;

  /// No description provided for @pickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickup;

  /// No description provided for @drop.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get drop;

  /// No description provided for @getQuotes.
  ///
  /// In en, this message translates to:
  /// **'Get fares'**
  String get getQuotes;

  /// No description provided for @veg.
  ///
  /// In en, this message translates to:
  /// **'Pure veg'**
  String get veg;

  /// No description provided for @satvik.
  ///
  /// In en, this message translates to:
  /// **'Satvik'**
  String get satvik;

  /// No description provided for @addToOrder.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addToOrder;

  /// No description provided for @slots.
  ///
  /// In en, this message translates to:
  /// **'Available slots'**
  String get slots;

  /// No description provided for @seats.
  ///
  /// In en, this message translates to:
  /// **'Seats'**
  String get seats;

  /// No description provided for @orderStatus_pending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting payment'**
  String get orderStatus_pending;

  /// No description provided for @orderStatus_confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get orderStatus_confirmed;

  /// No description provided for @orderStatus_in_progress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get orderStatus_in_progress;

  /// No description provided for @orderStatus_completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get orderStatus_completed;

  /// No description provided for @orderStatus_cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderStatus_cancelled;

  /// No description provided for @orderStatus_refunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get orderStatus_refunded;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBooking;

  /// No description provided for @refundAmount.
  ///
  /// In en, this message translates to:
  /// **'Refund: {amount}'**
  String refundAmount(Object amount);

  /// No description provided for @paymentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment successful. Your booking is confirmed.'**
  String get paymentSuccess;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment did not complete.'**
  String get paymentFailed;

  /// No description provided for @mockCheckoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Test checkout'**
  String get mockCheckoutTitle;

  /// No description provided for @mockCheckoutBody.
  ///
  /// In en, this message translates to:
  /// **'No real money is charged in test mode.'**
  String get mockCheckoutBody;

  /// No description provided for @mockPaySucceed.
  ///
  /// In en, this message translates to:
  /// **'Pay (succeed)'**
  String get mockPaySucceed;

  /// No description provided for @mockPayFail.
  ///
  /// In en, this message translates to:
  /// **'Fail payment'**
  String get mockPayFail;

  /// No description provided for @trackRide.
  ///
  /// In en, this message translates to:
  /// **'Track ride'**
  String get trackRide;

  /// No description provided for @writeReview.
  ///
  /// In en, this message translates to:
  /// **'Write a review'**
  String get writeReview;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @reviewHint.
  ///
  /// In en, this message translates to:
  /// **'Share your experience'**
  String get reviewHint;

  /// No description provided for @sosTitle.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get sosTitle;

  /// No description provided for @sosHold.
  ///
  /// In en, this message translates to:
  /// **'Press and hold for help'**
  String get sosHold;

  /// No description provided for @sosCountdown.
  ///
  /// In en, this message translates to:
  /// **'Sending alert in {seconds}'**
  String sosCountdown(Object seconds);

  /// No description provided for @sosActive.
  ///
  /// In en, this message translates to:
  /// **'Help is on the way. Your family has been alerted.'**
  String get sosActive;

  /// No description provided for @sosShareLink.
  ///
  /// In en, this message translates to:
  /// **'Share live location'**
  String get sosShareLink;

  /// No description provided for @sosCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel alert'**
  String get sosCancel;

  /// No description provided for @sosSafe.
  ///
  /// In en, this message translates to:
  /// **'I am safe'**
  String get sosSafe;

  /// No description provided for @sosNoContacts.
  ///
  /// In en, this message translates to:
  /// **'Add emergency contacts so we can alert your family.'**
  String get sosNoContacts;

  /// No description provided for @callEmergency.
  ///
  /// In en, this message translates to:
  /// **'Call 112'**
  String get callEmergency;

  /// No description provided for @nearbyHelp.
  ///
  /// In en, this message translates to:
  /// **'Nearby help'**
  String get nearbyHelp;

  /// No description provided for @emergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'Emergency contacts'**
  String get emergencyContacts;

  /// No description provided for @addContact.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get addContact;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @relation.
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get relation;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission is off. Alerts will go without your location.'**
  String get locationDenied;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @notificationPrefs.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notificationPrefs;

  /// No description provided for @aartiReminders.
  ///
  /// In en, this message translates to:
  /// **'Aarti reminders'**
  String get aartiReminders;

  /// No description provided for @minutesBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before'**
  String minutesBefore(Object minutes);

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get displayName;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and data. Continue?'**
  String get deleteAccountConfirm;

  /// No description provided for @guestUser.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guestUser;

  /// No description provided for @weatherAndTrains.
  ///
  /// In en, this message translates to:
  /// **'Weather & trains'**
  String get weatherAndTrains;

  /// No description provided for @trainsTo.
  ///
  /// In en, this message translates to:
  /// **'Trains'**
  String get trainsTo;

  /// No description provided for @fromStation.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromStation;

  /// No description provided for @toStation.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toStation;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @reels.
  ///
  /// In en, this message translates to:
  /// **'Reels'**
  String get reels;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @addComment.
  ///
  /// In en, this message translates to:
  /// **'Add a comment'**
  String get addComment;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @guideTitle.
  ///
  /// In en, this message translates to:
  /// **'Tirth AI'**
  String get guideTitle;

  /// No description provided for @guideHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about temples, aarti, stays…'**
  String get guideHint;

  /// No description provided for @guideIntro.
  ///
  /// In en, this message translates to:
  /// **'Radhe Radhe! Ask me anything about Braj. Aarti times always come from the temple schedule.'**
  String get guideIntro;

  /// No description provided for @newChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get newChat;

  /// No description provided for @sources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get sources;

  /// No description provided for @planner.
  ///
  /// In en, this message translates to:
  /// **'Trip planner'**
  String get planner;

  /// No description provided for @planTrip.
  ///
  /// In en, this message translates to:
  /// **'Plan my trip'**
  String get planTrip;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @pace.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get pace;

  /// No description provided for @paceRelaxed.
  ///
  /// In en, this message translates to:
  /// **'Relaxed'**
  String get paceRelaxed;

  /// No description provided for @paceModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get paceModerate;

  /// No description provided for @paceIntense.
  ///
  /// In en, this message translates to:
  /// **'Packed'**
  String get paceIntense;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @sharePlan.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get sharePlan;

  /// No description provided for @downloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get downloadPdf;

  /// No description provided for @voiceAsk.
  ///
  /// In en, this message translates to:
  /// **'Hold to speak'**
  String get voiceAsk;

  /// No description provided for @identifyTemple.
  ///
  /// In en, this message translates to:
  /// **'Identify a temple'**
  String get identifyTemple;

  /// No description provided for @quotaLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} questions left today'**
  String quotaLeft(Object count);

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get changeNumber;

  /// No description provided for @freeCancellation.
  ///
  /// In en, this message translates to:
  /// **'Free cancellation until {hours} h before check-in; {pct}% charge after that.'**
  String freeCancellation(Object pct, Object hours);

  /// No description provided for @nightsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 night} other{{count} nights}}'**
  String nightsCount(int count);

  /// No description provided for @roomsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String roomsLeft(int count);

  /// No description provided for @nightFare.
  ///
  /// In en, this message translates to:
  /// **'night fare'**
  String get nightFare;

  /// No description provided for @driverAt.
  ///
  /// In en, this message translates to:
  /// **'Driver is {km} km away'**
  String driverAt(Object km);

  /// No description provided for @driverLocation.
  ///
  /// In en, this message translates to:
  /// **'Driver\'s live location'**
  String get driverLocation;

  /// No description provided for @eldersInGroup.
  ///
  /// In en, this message translates to:
  /// **'Elders in the group'**
  String get eldersInGroup;

  /// No description provided for @wheelchairAccess.
  ///
  /// In en, this message translates to:
  /// **'Wheelchair access'**
  String get wheelchairAccess;

  /// No description provided for @minTravel.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min travel'**
  String minTravel(Object minutes);

  /// No description provided for @allBraj.
  ///
  /// In en, this message translates to:
  /// **'All Braj'**
  String get allBraj;

  /// No description provided for @dayN.
  ///
  /// In en, this message translates to:
  /// **'Day {n}'**
  String dayN(Object n);

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @happeningNow.
  ///
  /// In en, this message translates to:
  /// **'Happening now'**
  String get happeningNow;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Your tirth companion'**
  String get tagline;

  /// No description provided for @askGuide.
  ///
  /// In en, this message translates to:
  /// **'Ask Tirth AI anything…'**
  String get askGuide;

  /// No description provided for @aiVoice.
  ///
  /// In en, this message translates to:
  /// **'AI Voice'**
  String get aiVoice;

  /// No description provided for @quickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick access'**
  String get quickAccess;

  /// No description provided for @liveCrowd.
  ///
  /// In en, this message translates to:
  /// **'Live crowd'**
  String get liveCrowd;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @brajDarshan.
  ///
  /// In en, this message translates to:
  /// **'Braj darshan'**
  String get brajDarshan;

  /// No description provided for @templeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} temples'**
  String templeCount(int count);

  /// No description provided for @viewPlan.
  ///
  /// In en, this message translates to:
  /// **'View plan'**
  String get viewPlan;

  /// No description provided for @trains.
  ///
  /// In en, this message translates to:
  /// **'Trains'**
  String get trains;

  /// No description provided for @popularTemples.
  ///
  /// In en, this message translates to:
  /// **'Popular temples'**
  String get popularTemples;

  /// No description provided for @tripPlannerTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Trip Planner'**
  String get tripPlannerTitle;

  /// No description provided for @tripPlannerBody.
  ///
  /// In en, this message translates to:
  /// **'Plan your Braj yatra with AI in seconds'**
  String get tripPlannerBody;

  /// No description provided for @trustAartiTitle.
  ///
  /// In en, this message translates to:
  /// **'Live aarti times'**
  String get trustAartiTitle;

  /// No description provided for @trustAartiBody.
  ///
  /// In en, this message translates to:
  /// **'From temple schedules'**
  String get trustAartiBody;

  /// No description provided for @trustPayTitle.
  ///
  /// In en, this message translates to:
  /// **'Secure booking'**
  String get trustPayTitle;

  /// No description provided for @trustPayBody.
  ///
  /// In en, this message translates to:
  /// **'Verified payments'**
  String get trustPayBody;

  /// No description provided for @trustSosTitle.
  ///
  /// In en, this message translates to:
  /// **'SOS 24×7'**
  String get trustSosTitle;

  /// No description provided for @trustSosBody.
  ///
  /// In en, this message translates to:
  /// **'Help is one tap away'**
  String get trustSosBody;

  /// No description provided for @staysSub.
  ///
  /// In en, this message translates to:
  /// **'Dharamshalas & hotels near temples'**
  String get staysSub;

  /// No description provided for @cabsSub.
  ///
  /// In en, this message translates to:
  /// **'Fixed fares between temples'**
  String get cabsSub;

  /// No description provided for @foodSub.
  ///
  /// In en, this message translates to:
  /// **'Pure veg & satvik meals'**
  String get foodSub;

  /// No description provided for @experiencesSub.
  ///
  /// In en, this message translates to:
  /// **'Boat rides, walks & aarti seats'**
  String get experiencesSub;

  /// No description provided for @bookSub.
  ///
  /// In en, this message translates to:
  /// **'Everything for your yatra, in one place'**
  String get bookSub;

  /// No description provided for @brandTagline.
  ///
  /// In en, this message translates to:
  /// **'हर तीर्थ, आपके साथ'**
  String get brandTagline;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @welcomeBackSub.
  ///
  /// In en, this message translates to:
  /// **'Login to continue your spiritual journey'**
  String get welcomeBackSub;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get registerTitle;

  /// No description provided for @registerSub.
  ///
  /// In en, this message translates to:
  /// **'Create an account to begin your Braj journey'**
  String get registerSub;

  /// No description provided for @tabLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get tabLogin;

  /// No description provided for @tabRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get tabRegister;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your full name'**
  String get fullNameHint;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get nameRequired;

  /// No description provided for @guestSub.
  ///
  /// In en, this message translates to:
  /// **'Explore as guest (limited access)'**
  String get guestSub;

  /// No description provided for @orLabel.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get orLabel;

  /// No description provided for @loginFooter.
  ///
  /// In en, this message translates to:
  /// **'Yatra, darshan, stays and safety — all in one app'**
  String get loginFooter;

  /// No description provided for @splashSub.
  ///
  /// In en, this message translates to:
  /// **'India\'s spiritual journey app'**
  String get splashSub;

  /// No description provided for @scan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scan;

  /// No description provided for @myTrips.
  ///
  /// In en, this message translates to:
  /// **'My Trips'**
  String get myTrips;

  /// No description provided for @aiGuide.
  ///
  /// In en, this message translates to:
  /// **'Tirth AI'**
  String get aiGuide;

  /// No description provided for @newReel.
  ///
  /// In en, this message translates to:
  /// **'New reel'**
  String get newReel;

  /// No description provided for @recordVideo.
  ///
  /// In en, this message translates to:
  /// **'Record video'**
  String get recordVideo;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @reelComposerHint.
  ///
  /// In en, this message translates to:
  /// **'Share a darshan, aarti or parikrama moment (up to 90 seconds).'**
  String get reelComposerHint;

  /// No description provided for @writeCaption.
  ///
  /// In en, this message translates to:
  /// **'Write a caption… use #hashtags'**
  String get writeCaption;

  /// No description provided for @tagTemple.
  ///
  /// In en, this message translates to:
  /// **'Tag a temple'**
  String get tagTemple;

  /// No description provided for @noTemple.
  ///
  /// In en, this message translates to:
  /// **'No temple'**
  String get noTemple;

  /// No description provided for @cover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get cover;

  /// No description provided for @chooseCover.
  ///
  /// In en, this message translates to:
  /// **'Choose cover'**
  String get chooseCover;

  /// No description provided for @changeVideo.
  ///
  /// In en, this message translates to:
  /// **'Change video'**
  String get changeVideo;

  /// No description provided for @shareReel.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareReel;

  /// No description provided for @uploadingReel.
  ///
  /// In en, this message translates to:
  /// **'Uploading {percent}%'**
  String uploadingReel(int percent);

  /// No description provided for @reelProcessing.
  ///
  /// In en, this message translates to:
  /// **'Posted! Your reel will appear in the feed once it has processed.'**
  String get reelProcessing;

  /// No description provided for @myReels.
  ///
  /// In en, this message translates to:
  /// **'My reels'**
  String get myReels;

  /// No description provided for @reelsCount.
  ///
  /// In en, this message translates to:
  /// **'Reels'**
  String get reelsCount;

  /// No description provided for @followers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get followers;

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @editReel.
  ///
  /// In en, this message translates to:
  /// **'Edit reel'**
  String get editReel;

  /// No description provided for @deleteReel.
  ///
  /// In en, this message translates to:
  /// **'Delete reel'**
  String get deleteReel;

  /// No description provided for @deleteReelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this reel? This cannot be undone.'**
  String get deleteReelConfirm;

  /// No description provided for @reelStatus_processing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get reelStatus_processing;

  /// No description provided for @reelStatus_removed.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get reelStatus_removed;

  /// No description provided for @reelStatus_pending.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get reelStatus_pending;

  /// No description provided for @videoTooLong.
  ///
  /// In en, this message translates to:
  /// **'Please pick a video of 90 seconds or less.'**
  String get videoTooLong;

  /// No description provided for @videoTooBig.
  ///
  /// In en, this message translates to:
  /// **'This video is too large (max 100 MB).'**
  String get videoTooBig;

  /// No description provided for @forYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get forYou;

  /// No description provided for @noReelsYet.
  ///
  /// In en, this message translates to:
  /// **'No reels yet. Share your first darshan moment!'**
  String get noReelsYet;

  /// No description provided for @reelSaved.
  ///
  /// In en, this message translates to:
  /// **'Reel updated'**
  String get reelSaved;

  /// No description provided for @editVideo.
  ///
  /// In en, this message translates to:
  /// **'Edit video'**
  String get editVideo;

  /// No description provided for @editVideoHint.
  ///
  /// In en, this message translates to:
  /// **'Trim, filters, speed, text, sound'**
  String get editVideoHint;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @trim.
  ///
  /// In en, this message translates to:
  /// **'Trim'**
  String get trim;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speed;

  /// No description provided for @text.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get text;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @trimHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the ends to choose the part to share'**
  String get trimHint;

  /// No description provided for @addText.
  ///
  /// In en, this message translates to:
  /// **'Add text'**
  String get addText;

  /// No description provided for @textHint.
  ///
  /// In en, this message translates to:
  /// **'Drag text to move it · tap to edit'**
  String get textHint;

  /// No description provided for @originalSound.
  ///
  /// In en, this message translates to:
  /// **'Original sound'**
  String get originalSound;

  /// No description provided for @typeSomething.
  ///
  /// In en, this message translates to:
  /// **'Type something…'**
  String get typeSomething;

  /// No description provided for @textPlain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get textPlain;

  /// No description provided for @textBox.
  ///
  /// In en, this message translates to:
  /// **'Box'**
  String get textBox;

  /// No description provided for @textOutline.
  ///
  /// In en, this message translates to:
  /// **'Outline'**
  String get textOutline;

  /// No description provided for @filter_none.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get filter_none;

  /// No description provided for @filter_warm.
  ///
  /// In en, this message translates to:
  /// **'Warm'**
  String get filter_warm;

  /// No description provided for @filter_cool.
  ///
  /// In en, this message translates to:
  /// **'Cool'**
  String get filter_cool;

  /// No description provided for @filter_vivid.
  ///
  /// In en, this message translates to:
  /// **'Vivid'**
  String get filter_vivid;

  /// No description provided for @filter_mono.
  ///
  /// In en, this message translates to:
  /// **'Mono'**
  String get filter_mono;

  /// No description provided for @filter_sepia.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get filter_sepia;

  /// No description provided for @filter_fade.
  ///
  /// In en, this message translates to:
  /// **'Fade'**
  String get filter_fade;

  /// No description provided for @filter_saffron.
  ///
  /// In en, this message translates to:
  /// **'Saffron'**
  String get filter_saffron;

  /// No description provided for @followingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Follow creators to see their reels here'**
  String get followingEmpty;

  /// No description provided for @follow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// No description provided for @followingButton.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get followingButton;

  /// No description provided for @viewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get viewProfile;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @reportWhy.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this reel?'**
  String get reportWhy;

  /// No description provided for @reportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get reportSpam;

  /// No description provided for @reportNudity.
  ///
  /// In en, this message translates to:
  /// **'Nudity or sexual content'**
  String get reportNudity;

  /// No description provided for @reportHate.
  ///
  /// In en, this message translates to:
  /// **'Hate speech'**
  String get reportHate;

  /// No description provided for @reportViolence.
  ///
  /// In en, this message translates to:
  /// **'Violence'**
  String get reportViolence;

  /// No description provided for @reportHarassment.
  ///
  /// In en, this message translates to:
  /// **'Bullying or harassment'**
  String get reportHarassment;

  /// No description provided for @reportMisinformation.
  ///
  /// In en, this message translates to:
  /// **'False information'**
  String get reportMisinformation;

  /// No description provided for @reportScam.
  ///
  /// In en, this message translates to:
  /// **'Scam or fraud'**
  String get reportScam;

  /// No description provided for @reportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportOther;

  /// No description provided for @reportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks — our team will review it'**
  String get reportThanks;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @noCommentsYet.
  ///
  /// In en, this message translates to:
  /// **'No comments yet. Start the conversation.'**
  String get noCommentsYet;

  /// No description provided for @commentPosted.
  ///
  /// In en, this message translates to:
  /// **'Comment posted — it appears once approved'**
  String get commentPosted;

  /// No description provided for @reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get justNow;

  /// No description provided for @replyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String replyingTo(String name);

  /// No description provided for @originalAudio.
  ///
  /// In en, this message translates to:
  /// **'Original audio'**
  String get originalAudio;

  /// No description provided for @aartiDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Aarti and darshan times come from temple schedules and can change on festival days.'**
  String get aartiDisclaimer;

  /// No description provided for @addMember.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get addMember;

  /// No description provided for @addMembersFirst.
  ///
  /// In en, this message translates to:
  /// **'Add at least one member of your group'**
  String get addMembersFirst;

  /// No description provided for @addStop.
  ///
  /// In en, this message translates to:
  /// **'Add a stop'**
  String get addStop;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @arrivalTime.
  ///
  /// In en, this message translates to:
  /// **'Arrival (day 1)'**
  String get arrivalTime;

  /// No description provided for @arrivingBy.
  ///
  /// In en, this message translates to:
  /// **'Arriving by'**
  String get arrivingBy;

  /// No description provided for @checkInTime.
  ///
  /// In en, this message translates to:
  /// **'Check-in time'**
  String get checkInTime;

  /// No description provided for @cities.
  ///
  /// In en, this message translates to:
  /// **'Cities'**
  String get cities;

  /// No description provided for @createAiPlan.
  ///
  /// In en, this message translates to:
  /// **'Create AI plan'**
  String get createAiPlan;

  /// No description provided for @createCustomPlan.
  ///
  /// In en, this message translates to:
  /// **'Create my plan'**
  String get createCustomPlan;

  /// No description provided for @customEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add your own stops for each day: temples, meals, shopping, anything.'**
  String get customEmpty;

  /// No description provided for @customNeedsStops.
  ///
  /// In en, this message translates to:
  /// **'Add at least one stop, a stay or travel details for a custom plan'**
  String get customNeedsStops;

  /// No description provided for @departureTime.
  ///
  /// In en, this message translates to:
  /// **'Departure (last day)'**
  String get departureTime;

  /// No description provided for @editMember.
  ///
  /// In en, this message translates to:
  /// **'Edit member'**
  String get editMember;

  /// No description provided for @estCost.
  ///
  /// In en, this message translates to:
  /// **'Est. cost'**
  String get estCost;

  /// No description provided for @gettingAround.
  ///
  /// In en, this message translates to:
  /// **'Getting around'**
  String get gettingAround;

  /// No description provided for @groupName.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get groupName;

  /// No description provided for @groupNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sharma parivar yatra'**
  String get groupNameHint;

  /// No description provided for @interest_aarti.
  ///
  /// In en, this message translates to:
  /// **'Aarti'**
  String get interest_aarti;

  /// No description provided for @interest_festivals.
  ///
  /// In en, this message translates to:
  /// **'Festivals'**
  String get interest_festivals;

  /// No description provided for @interest_food.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get interest_food;

  /// No description provided for @interest_ghats.
  ///
  /// In en, this message translates to:
  /// **'Ghats'**
  String get interest_ghats;

  /// No description provided for @interest_parikrama.
  ///
  /// In en, this message translates to:
  /// **'Parikrama'**
  String get interest_parikrama;

  /// No description provided for @interest_shopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get interest_shopping;

  /// No description provided for @interest_temples.
  ///
  /// In en, this message translates to:
  /// **'Temples'**
  String get interest_temples;

  /// No description provided for @interests.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get interests;

  /// No description provided for @invalidAge.
  ///
  /// In en, this message translates to:
  /// **'Enter an age from 0 to 120'**
  String get invalidAge;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit mobile number'**
  String get invalidPhone;

  /// No description provided for @modeAi.
  ///
  /// In en, this message translates to:
  /// **'AI plan'**
  String get modeAi;

  /// No description provided for @modeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom plan'**
  String get modeCustom;

  /// No description provided for @modeAiHint.
  ///
  /// In en, this message translates to:
  /// **'We build each day around real aarti times, rest and travel, then add your own stops.'**
  String get modeAiHint;

  /// No description provided for @modeCustomHint.
  ///
  /// In en, this message translates to:
  /// **'Only what you add: your stops, stay and travel, nicely laid out.'**
  String get modeCustomHint;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @notesForGroup.
  ///
  /// In en, this message translates to:
  /// **'Notes for the group'**
  String get notesForGroup;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Things to carry, meeting point, dress code…'**
  String get notesHint;

  /// No description provided for @ownStay.
  ///
  /// In en, this message translates to:
  /// **'Or your own stay'**
  String get ownStay;

  /// No description provided for @ownStayHint.
  ///
  /// In en, this message translates to:
  /// **'Dharamshala, ashram or hotel name'**
  String get ownStayHint;

  /// No description provided for @ownStopsHint.
  ///
  /// In en, this message translates to:
  /// **'Optional: add places you must visit; we fit them into the plan.'**
  String get ownStopsHint;

  /// No description provided for @phoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phoneOptional;

  /// No description provided for @pickHotel.
  ///
  /// In en, this message translates to:
  /// **'Pick a TirthNow stay'**
  String get pickHotel;

  /// No description provided for @pilgrims.
  ///
  /// In en, this message translates to:
  /// **'Pilgrims'**
  String get pilgrims;

  /// No description provided for @planAnother.
  ///
  /// In en, this message translates to:
  /// **'Edit or plan another trip'**
  String get planAnother;

  /// No description provided for @planYourYatra.
  ///
  /// In en, this message translates to:
  /// **'Plan your yatra'**
  String get planYourYatra;

  /// No description provided for @plannerHeroHint.
  ///
  /// In en, this message translates to:
  /// **'Solo, family or a whole group: stays, travel and darshan in one plan.'**
  String get plannerHeroHint;

  /// No description provided for @planningStyle.
  ///
  /// In en, this message translates to:
  /// **'Planning style'**
  String get planningStyle;

  /// No description provided for @pricePerNight.
  ///
  /// In en, this message translates to:
  /// **'Price / room / night'**
  String get pricePerNight;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @role_child.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get role_child;

  /// No description provided for @role_elder.
  ///
  /// In en, this message translates to:
  /// **'Elder'**
  String get role_elder;

  /// No description provided for @role_member.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get role_member;

  /// No description provided for @role_organiser.
  ///
  /// In en, this message translates to:
  /// **'Organiser'**
  String get role_organiser;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @stayOff.
  ///
  /// In en, this message translates to:
  /// **'We won\'t add a stay to the plan.'**
  String get stayOff;

  /// No description provided for @stopTitle.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get stopTitle;

  /// No description provided for @stopTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Lassi at Loi Bazaar'**
  String get stopTitleHint;

  /// No description provided for @templeOptional.
  ///
  /// In en, this message translates to:
  /// **'Temple (optional)'**
  String get templeOptional;

  /// No description provided for @ticketDetails.
  ///
  /// In en, this message translates to:
  /// **'Ticket details'**
  String get ticketDetails;

  /// No description provided for @ticketDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Train no., PNR, coach…'**
  String get ticketDetailsHint;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @travelDetails.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get travelDetails;

  /// No description provided for @travelOff.
  ///
  /// In en, this message translates to:
  /// **'We won\'t add arrival or departure.'**
  String get travelOff;

  /// No description provided for @travel_bus.
  ///
  /// In en, this message translates to:
  /// **'Bus'**
  String get travel_bus;

  /// No description provided for @travel_cab.
  ///
  /// In en, this message translates to:
  /// **'Cab'**
  String get travel_cab;

  /// No description provided for @travel_car.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get travel_car;

  /// No description provided for @travel_e_rickshaw.
  ///
  /// In en, this message translates to:
  /// **'E-rickshaw'**
  String get travel_e_rickshaw;

  /// No description provided for @travel_flight.
  ///
  /// In en, this message translates to:
  /// **'Flight'**
  String get travel_flight;

  /// No description provided for @travel_own_vehicle.
  ///
  /// In en, this message translates to:
  /// **'Own vehicle'**
  String get travel_own_vehicle;

  /// No description provided for @travel_train.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get travel_train;

  /// No description provided for @travel_walk.
  ///
  /// In en, this message translates to:
  /// **'On foot'**
  String get travel_walk;

  /// No description provided for @travellingFrom.
  ///
  /// In en, this message translates to:
  /// **'Travelling from'**
  String get travellingFrom;

  /// No description provided for @tripFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get tripFamily;

  /// No description provided for @tripGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get tripGroup;

  /// No description provided for @tripSolo.
  ///
  /// In en, this message translates to:
  /// **'Solo'**
  String get tripSolo;

  /// No description provided for @whenWhere.
  ///
  /// In en, this message translates to:
  /// **'When & where'**
  String get whenWhere;

  /// No description provided for @whoIsTravelling.
  ///
  /// In en, this message translates to:
  /// **'Who\'s travelling'**
  String get whoIsTravelling;

  /// No description provided for @yatraGroup.
  ///
  /// In en, this message translates to:
  /// **'Yatra group'**
  String get yatraGroup;

  /// No description provided for @yourItinerary.
  ///
  /// In en, this message translates to:
  /// **'Your itinerary'**
  String get yourItinerary;

  /// No description provided for @yourOwnStops.
  ///
  /// In en, this message translates to:
  /// **'Your own stops'**
  String get yourOwnStops;

  /// No description provided for @yourYatra.
  ///
  /// In en, this message translates to:
  /// **'Your yatra'**
  String get yourYatra;

  /// No description provided for @ageYears.
  ///
  /// In en, this message translates to:
  /// **'{age} yrs'**
  String ageYears(int age);

  /// No description provided for @membersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No members yet} =1{1 member} other{{count} members}}'**
  String membersCount(int count);

  /// No description provided for @night.
  ///
  /// In en, this message translates to:
  /// **'night'**
  String get night;

  /// No description provided for @reelsFromBraj.
  ///
  /// In en, this message translates to:
  /// **'Reels from Braj'**
  String get reelsFromBraj;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning · plan your darshan'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon · rest, then evening aarti'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening · time for sandhya aarti'**
  String get goodEvening;

  /// No description provided for @radheRadhe.
  ///
  /// In en, this message translates to:
  /// **'Radhe Radhe'**
  String get radheRadhe;

  /// No description provided for @slide1Title.
  ///
  /// In en, this message translates to:
  /// **'Prem Mandir by night'**
  String get slide1Title;

  /// No description provided for @slide1Sub.
  ///
  /// In en, this message translates to:
  /// **'Lights, marble and the musical fountain'**
  String get slide1Sub;

  /// No description provided for @slide2Title.
  ///
  /// In en, this message translates to:
  /// **'Plan a family or group yatra'**
  String get slide2Title;

  /// No description provided for @slide2Sub.
  ///
  /// In en, this message translates to:
  /// **'Members, stays, travel and a beautiful PDF'**
  String get slide2Sub;

  /// No description provided for @slide3Title.
  ///
  /// In en, this message translates to:
  /// **'Watch reels from Braj'**
  String get slide3Title;

  /// No description provided for @slide3Sub.
  ///
  /// In en, this message translates to:
  /// **'Darshan, aarti and yatra moments'**
  String get slide3Sub;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @planGroupYatra.
  ///
  /// In en, this message translates to:
  /// **'Plan a group yatra'**
  String get planGroupYatra;

  /// No description provided for @planGroupYatraSub.
  ///
  /// In en, this message translates to:
  /// **'Add your group, stay and travel. Get a day-by-day plan around real aarti times.'**
  String get planGroupYatraSub;

  /// No description provided for @featMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get featMembers;

  /// No description provided for @aartiAudioNote.
  ///
  /// In en, this message translates to:
  /// **'Sung audio (AI-generated). Lyrics are traditional.'**
  String get aartiAudioNote;

  /// No description provided for @aartiIntro.
  ///
  /// In en, this message translates to:
  /// **'Aartis for every deity and Braj temple: read the lyrics and sing along. The verse being sung is highlighted.'**
  String get aartiIntro;

  /// No description provided for @aartiTitle.
  ///
  /// In en, this message translates to:
  /// **'Aarti'**
  String get aartiTitle;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @createFamilyGroup.
  ///
  /// In en, this message translates to:
  /// **'Create family group'**
  String get createFamilyGroup;

  /// No description provided for @createGroup.
  ///
  /// In en, this message translates to:
  /// **'Create group'**
  String get createGroup;

  /// No description provided for @createProfile.
  ///
  /// In en, this message translates to:
  /// **'Create Profile'**
  String get createProfile;

  /// No description provided for @creatorsToFollow.
  ///
  /// In en, this message translates to:
  /// **'Creators to follow'**
  String get creatorsToFollow;

  /// No description provided for @deleteGroup.
  ///
  /// In en, this message translates to:
  /// **'Delete group'**
  String get deleteGroup;

  /// No description provided for @deleteGroupConfirm.
  ///
  /// In en, this message translates to:
  /// **'This removes the group for everyone. Continue?'**
  String get deleteGroupConfirm;

  /// No description provided for @demo.
  ///
  /// In en, this message translates to:
  /// **'DEMO'**
  String get demo;

  /// No description provided for @demoPeopleNote.
  ///
  /// In en, this message translates to:
  /// **'Sample profiles for the demo. They are not real visitors.'**
  String get demoPeopleNote;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get editProfile;

  /// No description provided for @endTrip.
  ///
  /// In en, this message translates to:
  /// **'End trip'**
  String get endTrip;

  /// No description provided for @endTripConfirm.
  ///
  /// In en, this message translates to:
  /// **'Mark this pilgrimage as completed? Location sharing will stop.'**
  String get endTripConfirm;

  /// No description provided for @enterYourName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get enterYourName;

  /// No description provided for @familyNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sharma parivar'**
  String get familyNameHint;

  /// No description provided for @familyPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Only people you invite with the code can join. Your location is visible only while you are on a trip AND you have turned sharing on for this group. You can stop at any time.'**
  String get familyPrivacy;

  /// No description provided for @familyTracking.
  ///
  /// In en, this message translates to:
  /// **'Family tracking'**
  String get familyTracking;

  /// No description provided for @familyTrackingSub.
  ///
  /// In en, this message translates to:
  /// **'Let family at home follow your trip, with your permission'**
  String get familyTrackingSub;

  /// No description provided for @invite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get invite;

  /// No description provided for @inviteFamilyHint.
  ///
  /// In en, this message translates to:
  /// **'Share the join code with family so they can follow your trip.'**
  String get inviteFamilyHint;

  /// No description provided for @joinCode.
  ///
  /// In en, this message translates to:
  /// **'Join code'**
  String get joinCode;

  /// No description provided for @joinFamilyGroup.
  ///
  /// In en, this message translates to:
  /// **'Join a family group'**
  String get joinFamilyGroup;

  /// No description provided for @joinWithCode.
  ///
  /// In en, this message translates to:
  /// **'Join with code'**
  String get joinWithCode;

  /// No description provided for @joinedGroup.
  ///
  /// In en, this message translates to:
  /// **'You joined the group. Turn on sharing if you want them to see you.'**
  String get joinedGroup;

  /// No description provided for @leaveGroup.
  ///
  /// In en, this message translates to:
  /// **'Leave group'**
  String get leaveGroup;

  /// No description provided for @leaveGroupConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave this family group?'**
  String get leaveGroupConfirm;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening… speak now'**
  String get listening;

  /// No description provided for @liveLyricsAudio.
  ///
  /// In en, this message translates to:
  /// **'Live · Lyrics · Audio'**
  String get liveLyricsAudio;

  /// No description provided for @lyricsAudio.
  ///
  /// In en, this message translates to:
  /// **'Lyrics + audio'**
  String get lyricsAudio;

  /// No description provided for @micPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone access to ask by voice'**
  String get micPermission;

  /// No description provided for @myBookingsSub.
  ///
  /// In en, this message translates to:
  /// **'Stays, food, cabs and experiences you booked'**
  String get myBookingsSub;

  /// No description provided for @myTrip.
  ///
  /// In en, this message translates to:
  /// **'My Trip'**
  String get myTrip;

  /// No description provided for @noActiveTrip.
  ///
  /// In en, this message translates to:
  /// **'No trip in progress'**
  String get noActiveTrip;

  /// No description provided for @noFamilyGroups.
  ///
  /// In en, this message translates to:
  /// **'No family groups yet. Create one or join with a code.'**
  String get noFamilyGroups;

  /// No description provided for @noPastTrips.
  ///
  /// In en, this message translates to:
  /// **'Your completed trips will appear here.'**
  String get noPastTrips;

  /// No description provided for @notOnTrip.
  ///
  /// In en, this message translates to:
  /// **'Not on a trip'**
  String get notOnTrip;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @onTrip.
  ///
  /// In en, this message translates to:
  /// **'ON TRIP'**
  String get onTrip;

  /// No description provided for @onTripNotSharing.
  ///
  /// In en, this message translates to:
  /// **'Location not shared'**
  String get onTripNotSharing;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get openInMaps;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @people.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get people;

  /// No description provided for @pilgrimsInBraj.
  ///
  /// In en, this message translates to:
  /// **'Pilgrims in Braj'**
  String get pilgrimsInBraj;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @poojaAarti.
  ///
  /// In en, this message translates to:
  /// **'Aarti'**
  String get poojaAarti;

  /// No description provided for @poojaAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get poojaAll;

  /// No description provided for @poojaDeity.
  ///
  /// In en, this message translates to:
  /// **'Thakur ji'**
  String get poojaDeity;

  /// No description provided for @poojaIntro.
  ///
  /// In en, this message translates to:
  /// **'Essentials for darshan and pooja in Braj.'**
  String get poojaIntro;

  /// No description provided for @poojaItems.
  ///
  /// In en, this message translates to:
  /// **'Temple Store'**
  String get poojaItems;

  /// No description provided for @poojaOffering.
  ///
  /// In en, this message translates to:
  /// **'Offerings'**
  String get poojaOffering;

  /// No description provided for @poojaSoon.
  ///
  /// In en, this message translates to:
  /// **'Ordering from local shops is coming soon.'**
  String get poojaSoon;

  /// No description provided for @poojaTilak.
  ///
  /// In en, this message translates to:
  /// **'Tulsi mala'**
  String get poojaTilak;

  /// No description provided for @profilePublicNote.
  ///
  /// In en, this message translates to:
  /// **'Your name and photo appear on your reels and comments.'**
  String get profilePublicNote;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @replay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get replay;

  /// No description provided for @shareConsent.
  ///
  /// In en, this message translates to:
  /// **'Only family you choose can see it. Stop any time.'**
  String get shareConsent;

  /// No description provided for @shareLiveLocation.
  ///
  /// In en, this message translates to:
  /// **'Share live location with family'**
  String get shareLiveLocation;

  /// No description provided for @shareWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get shareWhatsApp;

  /// No description provided for @shareWithGroup.
  ///
  /// In en, this message translates to:
  /// **'Share my trip location'**
  String get shareWithGroup;

  /// No description provided for @shareWithGroupSub.
  ///
  /// In en, this message translates to:
  /// **'Visible to this group only while you are on a trip'**
  String get shareWithGroupSub;

  /// No description provided for @sharingOn.
  ///
  /// In en, this message translates to:
  /// **'Sharing live location'**
  String get sharingOn;

  /// No description provided for @sharingPaused.
  ///
  /// In en, this message translates to:
  /// **'Location sharing paused'**
  String get sharingPaused;

  /// No description provided for @speaking.
  ///
  /// In en, this message translates to:
  /// **'Speaking the answer…'**
  String get speaking;

  /// No description provided for @speakingPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get speakingPaused;

  /// No description provided for @startPilgrimage.
  ///
  /// In en, this message translates to:
  /// **'Start your pilgrimage'**
  String get startPilgrimage;

  /// No description provided for @startPilgrimageSub.
  ///
  /// In en, this message translates to:
  /// **'We\'ll notify you, and your family can follow along if you allow it.'**
  String get startPilgrimageSub;

  /// No description provided for @startTrip.
  ///
  /// In en, this message translates to:
  /// **'Start trip'**
  String get startTrip;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @stopListening.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stopListening;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @tripEndedMsg.
  ///
  /// In en, this message translates to:
  /// **'Your pilgrimage has been completed. Thank you for travelling with TirthNow!'**
  String get tripEndedMsg;

  /// No description provided for @tripHistory.
  ///
  /// In en, this message translates to:
  /// **'Trip history'**
  String get tripHistory;

  /// No description provided for @tripInProgress.
  ///
  /// In en, this message translates to:
  /// **'Trip In Progress'**
  String get tripInProgress;

  /// No description provided for @tripStartedMsg.
  ///
  /// In en, this message translates to:
  /// **'Your TirthNow pilgrimage has started. We wish you a safe and blessed journey!'**
  String get tripStartedMsg;

  /// No description provided for @tripTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Trip name (e.g. Vrindavan yatra)'**
  String get tripTitleHint;

  /// No description provided for @uploadReel.
  ///
  /// In en, this message translates to:
  /// **'Upload a reel'**
  String get uploadReel;

  /// No description provided for @voiceLangApp.
  ///
  /// In en, this message translates to:
  /// **'Speak in app language'**
  String get voiceLangApp;

  /// No description provided for @voiceReplies.
  ///
  /// In en, this message translates to:
  /// **'Spoken replies'**
  String get voiceReplies;

  /// No description provided for @voiceSettings.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get voiceSettings;

  /// No description provided for @atPlace.
  ///
  /// In en, this message translates to:
  /// **'At {place}'**
  String atPlace(String place);

  /// No description provided for @fromPlace.
  ///
  /// In en, this message translates to:
  /// **'From: {place}'**
  String fromPlace(String place);

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String lastUpdated(String time);

  /// No description provided for @startedAt.
  ///
  /// In en, this message translates to:
  /// **'Started: {time}'**
  String startedAt(String time);

  /// No description provided for @familyInvite.
  ///
  /// In en, this message translates to:
  /// **'Join our TirthNow family group \"{name}\" to follow our pilgrimage 🙏 Open TirthNow → My Trips → Family tracking → Join with code: {code}'**
  String familyInvite(String name, String code);

  /// No description provided for @yatraJourney.
  ///
  /// In en, this message translates to:
  /// **'Yatra Journey'**
  String get yatraJourney;

  /// No description provided for @yatraJourneySub.
  ///
  /// In en, this message translates to:
  /// **'Ride a Braj yatra stop by stop with a voice guide, fares and darshan tips'**
  String get yatraJourneySub;

  /// No description provided for @rideYatraJourney.
  ///
  /// In en, this message translates to:
  /// **'Ride the Yatra Journey'**
  String get rideYatraJourney;

  /// No description provided for @journeyStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get journeyStop;

  /// No description provided for @journeyKm.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get journeyKm;

  /// No description provided for @journeyFare.
  ///
  /// In en, this message translates to:
  /// **'Fare (est.)'**
  String get journeyFare;

  /// No description provided for @journeySpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get journeySpeed;

  /// No description provided for @journeyPrev.
  ///
  /// In en, this message translates to:
  /// **'Previous stop'**
  String get journeyPrev;

  /// No description provided for @journeyNext.
  ///
  /// In en, this message translates to:
  /// **'Next stop'**
  String get journeyNext;

  /// No description provided for @journeyStart.
  ///
  /// In en, this message translates to:
  /// **'Start journey'**
  String get journeyStart;

  /// No description provided for @journeyContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get journeyContinue;

  /// No description provided for @journeyRestart.
  ///
  /// In en, this message translates to:
  /// **'Ride again'**
  String get journeyRestart;

  /// No description provided for @voiceGuide.
  ///
  /// In en, this message translates to:
  /// **'Voice guide'**
  String get voiceGuide;

  /// No description provided for @pilgrimTips.
  ///
  /// In en, this message translates to:
  /// **'Pilgrim tips'**
  String get pilgrimTips;

  /// No description provided for @journeyNote.
  ///
  /// In en, this message translates to:
  /// **'Illustrative map, not to scale. Distances and fares are sample estimates; check live darshan timings on each temple page.'**
  String get journeyNote;

  /// No description provided for @visitMins.
  ///
  /// In en, this message translates to:
  /// **'~{mins} min visit'**
  String visitMins(int mins);

  /// No description provided for @nextStopIn.
  ///
  /// In en, this message translates to:
  /// **'Next stop {km} km'**
  String nextStopIn(String km);

  /// No description provided for @heroTabTravel.
  ///
  /// In en, this message translates to:
  /// **'Traveling'**
  String get heroTabTravel;

  /// No description provided for @heroTabPooja.
  ///
  /// In en, this message translates to:
  /// **'Pooja'**
  String get heroTabPooja;

  /// No description provided for @heroTabPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get heroTabPlace;

  /// No description provided for @heroTabTemple.
  ///
  /// In en, this message translates to:
  /// **'Temple'**
  String get heroTabTemple;

  /// No description provided for @heroTravelTitle.
  ///
  /// In en, this message translates to:
  /// **'Traveling'**
  String get heroTravelTitle;

  /// No description provided for @heroTravelSub.
  ///
  /// In en, this message translates to:
  /// **'Plan a family or group yatra with all your travel needs in one place.'**
  String get heroTravelSub;

  /// No description provided for @heroTravelCta.
  ///
  /// In en, this message translates to:
  /// **'Plan your yatra'**
  String get heroTravelCta;

  /// No description provided for @heroBrajGuide.
  ///
  /// In en, this message translates to:
  /// **'Tirth AI'**
  String get heroBrajGuide;

  /// No description provided for @heroPickupDrop.
  ///
  /// In en, this message translates to:
  /// **'Pickup & Drop'**
  String get heroPickupDrop;

  /// No description provided for @heroPoojaTitle.
  ///
  /// In en, this message translates to:
  /// **'Pooja & Aarti'**
  String get heroPoojaTitle;

  /// No description provided for @heroPoojaSub.
  ///
  /// In en, this message translates to:
  /// **'Live aarti times, lyrics with audio and darshan bookings.'**
  String get heroPoojaSub;

  /// No description provided for @heroPoojaCta.
  ///
  /// In en, this message translates to:
  /// **'Open aarti'**
  String get heroPoojaCta;

  /// No description provided for @heroAarti.
  ///
  /// In en, this message translates to:
  /// **'Aarti times'**
  String get heroAarti;

  /// No description provided for @heroLyrics.
  ///
  /// In en, this message translates to:
  /// **'Lyrics & audio'**
  String get heroLyrics;

  /// No description provided for @heroDarshan.
  ///
  /// In en, this message translates to:
  /// **'Darshan'**
  String get heroDarshan;

  /// No description provided for @heroPlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Places in Braj'**
  String get heroPlaceTitle;

  /// No description provided for @heroPlaceSub.
  ///
  /// In en, this message translates to:
  /// **'Temples, kunds and parikrama routes across Vrindavan, Mathura and Govardhan.'**
  String get heroPlaceSub;

  /// No description provided for @heroPlaceCta.
  ///
  /// In en, this message translates to:
  /// **'Start Yatra Journey'**
  String get heroPlaceCta;

  /// No description provided for @heroTemples.
  ///
  /// In en, this message translates to:
  /// **'Temples'**
  String get heroTemples;

  /// No description provided for @heroPlanTrip.
  ///
  /// In en, this message translates to:
  /// **'Plan trip'**
  String get heroPlanTrip;

  /// No description provided for @heroStoreSub.
  ///
  /// In en, this message translates to:
  /// **'Prasad, poshak, tulsi mala and pooja essentials from the temple town.'**
  String get heroStoreSub;

  /// No description provided for @heroStoreCta.
  ///
  /// In en, this message translates to:
  /// **'Visit Temple Store'**
  String get heroStoreCta;

  /// No description provided for @heroPrasad.
  ///
  /// In en, this message translates to:
  /// **'Prasad'**
  String get heroPrasad;

  /// No description provided for @heroGarland.
  ///
  /// In en, this message translates to:
  /// **'Garlands'**
  String get heroGarland;

  /// No description provided for @heroPoshak.
  ///
  /// In en, this message translates to:
  /// **'Poshak'**
  String get heroPoshak;

  /// No description provided for @heroDiya.
  ///
  /// In en, this message translates to:
  /// **'Diya & dhoop'**
  String get heroDiya;

  /// No description provided for @heroTravelVideo.
  ///
  /// In en, this message translates to:
  /// **'Travel Video'**
  String get heroTravelVideo;

  /// No description provided for @aiTripPlanner.
  ///
  /// In en, this message translates to:
  /// **'AI Trip Planner'**
  String get aiTripPlanner;

  /// No description provided for @planYourYatraSub.
  ///
  /// In en, this message translates to:
  /// **'Create a personalized Braj yatra with stays, travel, darshan, aarti times and more.'**
  String get planYourYatraSub;

  /// No description provided for @planTravellers.
  ///
  /// In en, this message translates to:
  /// **'Travellers'**
  String get planTravellers;

  /// No description provided for @planDateDays.
  ///
  /// In en, this message translates to:
  /// **'Date & Days'**
  String get planDateDays;

  /// No description provided for @planTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get planTravel;

  /// No description provided for @planPace.
  ///
  /// In en, this message translates to:
  /// **'Pace & Plan'**
  String get planPace;

  /// No description provided for @planStops.
  ///
  /// In en, this message translates to:
  /// **'Your Stops'**
  String get planStops;

  /// No description provided for @cpUsernameRule.
  ///
  /// In en, this message translates to:
  /// **'Username: 3-30 lowercase letters, numbers, _ or .'**
  String get cpUsernameRule;

  /// No description provided for @cpPickInterest.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one interest'**
  String get cpPickInterest;

  /// No description provided for @cpIntBraj.
  ///
  /// In en, this message translates to:
  /// **'Braj Yatra'**
  String get cpIntBraj;

  /// No description provided for @cpIntTips.
  ///
  /// In en, this message translates to:
  /// **'Travel Tips'**
  String get cpIntTips;

  /// No description provided for @cpIntVlogs.
  ///
  /// In en, this message translates to:
  /// **'Yatra Vlogs'**
  String get cpIntVlogs;

  /// No description provided for @cpIntFestivals.
  ///
  /// In en, this message translates to:
  /// **'Festival & Events'**
  String get cpIntFestivals;

  /// No description provided for @cpIntBhakti.
  ///
  /// In en, this message translates to:
  /// **'Bhakti / Kirtan'**
  String get cpIntBhakti;

  /// No description provided for @cpIntFood.
  ///
  /// In en, this message translates to:
  /// **'Local Food'**
  String get cpIntFood;

  /// No description provided for @cpIntHistory.
  ///
  /// In en, this message translates to:
  /// **'History & Culture'**
  String get cpIntHistory;

  /// No description provided for @cpIntOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get cpIntOther;

  /// No description provided for @cpAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get cpAccountTitle;

  /// No description provided for @cpAccountSub.
  ///
  /// In en, this message translates to:
  /// **'Sign up to start creating and sharing on TirthNow'**
  String get cpAccountSub;

  /// No description provided for @cpWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get cpWithGoogle;

  /// No description provided for @cpWithPhone.
  ///
  /// In en, this message translates to:
  /// **'Continue with Phone'**
  String get cpWithPhone;

  /// No description provided for @cpWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with Email'**
  String get cpWithEmail;

  /// No description provided for @cpSignInNote.
  ///
  /// In en, this message translates to:
  /// **'You\'ll come back here after signing in.'**
  String get cpSignInNote;

  /// No description provided for @cpFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get cpFemale;

  /// No description provided for @cpMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get cpMale;

  /// No description provided for @cpOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get cpOther;

  /// No description provided for @cpUndisclosed.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get cpUndisclosed;

  /// No description provided for @cpDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Basic Details'**
  String get cpDetailsTitle;

  /// No description provided for @cpDetailsSub.
  ///
  /// In en, this message translates to:
  /// **'Tell us a bit about yourself'**
  String get cpDetailsSub;

  /// No description provided for @cpUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get cpUsername;

  /// No description provided for @cpUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'This will be your unique profile link tirthnow.com/@{name}'**
  String cpUsernameHint(String name);

  /// No description provided for @cpDob.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get cpDob;

  /// No description provided for @cpDobHint.
  ///
  /// In en, this message translates to:
  /// **'Select your date of birth'**
  String get cpDobHint;

  /// No description provided for @cpGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get cpGender;

  /// No description provided for @cpGenderHint.
  ///
  /// In en, this message translates to:
  /// **'Select gender'**
  String get cpGenderHint;

  /// No description provided for @cpProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Your Profile'**
  String get cpProfileTitle;

  /// No description provided for @cpProfileSub.
  ///
  /// In en, this message translates to:
  /// **'Make it easy for others to know you'**
  String get cpProfileSub;

  /// No description provided for @cpAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add Profile Photo'**
  String get cpAddPhoto;

  /// No description provided for @cpBio.
  ///
  /// In en, this message translates to:
  /// **'Bio (optional)'**
  String get cpBio;

  /// No description provided for @cpBioHint.
  ///
  /// In en, this message translates to:
  /// **'Eg. Braj yatra, temples, travel & bhakti content creator 🙏'**
  String get cpBioHint;

  /// No description provided for @cpLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get cpLocation;

  /// No description provided for @cpLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Add your city (e.g. Mathura)'**
  String get cpLocationHint;

  /// No description provided for @cpInterestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Interests'**
  String get cpInterestsTitle;

  /// No description provided for @cpInterestsSub.
  ///
  /// In en, this message translates to:
  /// **'Select topics you create or enjoy'**
  String get cpInterestsSub;

  /// No description provided for @cpInterests.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get cpInterests;

  /// No description provided for @cpReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review & Create'**
  String get cpReviewTitle;

  /// No description provided for @cpReviewSub.
  ///
  /// In en, this message translates to:
  /// **'Check your details before creating your profile'**
  String get cpReviewSub;

  /// No description provided for @cpIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your TirthNow Creator Profile'**
  String get cpIntroTitle;

  /// No description provided for @cpIntroSub.
  ///
  /// In en, this message translates to:
  /// **'Share your yatra, darshan, travel tips and Braj experiences with the community.'**
  String get cpIntroSub;

  /// No description provided for @cpPointVideos.
  ///
  /// In en, this message translates to:
  /// **'Create & share short videos'**
  String get cpPointVideos;

  /// No description provided for @cpPointCommunity.
  ///
  /// In en, this message translates to:
  /// **'Build your devotee community'**
  String get cpPointCommunity;

  /// No description provided for @cpPointFollowers.
  ///
  /// In en, this message translates to:
  /// **'Get followers & engagement'**
  String get cpPointFollowers;

  /// No description provided for @cpHaveProfile.
  ///
  /// In en, this message translates to:
  /// **'I already have a profile'**
  String get cpHaveProfile;

  /// No description provided for @cpSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get cpSignIn;

  /// No description provided for @cpDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile Created Successfully!'**
  String get cpDoneTitle;

  /// No description provided for @cpDoneSub.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the TirthNow Creators community. Start sharing your yatra and Braj experiences.'**
  String get cpDoneSub;

  /// No description provided for @cpGoProfile.
  ///
  /// In en, this message translates to:
  /// **'Go to My Profile'**
  String get cpGoProfile;

  /// No description provided for @cpFirstPost.
  ///
  /// In en, this message translates to:
  /// **'Create Your First Post'**
  String get cpFirstPost;

  /// No description provided for @cpStepAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get cpStepAccount;

  /// No description provided for @cpStepDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get cpStepDetails;

  /// No description provided for @cpStepProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get cpStepProfile;

  /// No description provided for @cpStepInterests.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get cpStepInterests;

  /// No description provided for @guideOnline.
  ///
  /// In en, this message translates to:
  /// **'Online · Hindi & English'**
  String get guideOnline;

  /// No description provided for @guideTyping.
  ///
  /// In en, this message translates to:
  /// **'Typing…'**
  String get guideTyping;

  /// No description provided for @guideWelcome.
  ///
  /// In en, this message translates to:
  /// **'Radhe Radhe! 🙏'**
  String get guideWelcome;

  /// No description provided for @guideToolScan.
  ///
  /// In en, this message translates to:
  /// **'Scan a temple'**
  String get guideToolScan;

  /// No description provided for @guideToolPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan my yatra'**
  String get guideToolPlan;

  /// No description provided for @guideToolAarti.
  ///
  /// In en, this message translates to:
  /// **'Aarti times'**
  String get guideToolAarti;

  /// No description provided for @guideTryAsking.
  ///
  /// In en, this message translates to:
  /// **'Try asking'**
  String get guideTryAsking;

  /// No description provided for @guideListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get guideListen;

  /// No description provided for @gTagline.
  ///
  /// In en, this message translates to:
  /// **'Explore • Learn • Experience'**
  String get gTagline;

  /// No description provided for @gHello.
  ///
  /// In en, this message translates to:
  /// **'I\'m Tirth AI. How can I help you today?'**
  String get gHello;

  /// No description provided for @gHelloSub.
  ///
  /// In en, this message translates to:
  /// **'Ask anything about temples, aarti, darshan, or travel plans.'**
  String get gHelloSub;

  /// No description provided for @gHint.
  ///
  /// In en, this message translates to:
  /// **'Ask anything about temples…'**
  String get gHint;

  /// No description provided for @gTapToSpeak.
  ///
  /// In en, this message translates to:
  /// **'Tap to speak'**
  String get gTapToSpeak;

  /// No description provided for @gAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get gAttach;

  /// No description provided for @gHistory.
  ///
  /// In en, this message translates to:
  /// **'Your chats'**
  String get gHistory;

  /// No description provided for @gSignInHistory.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your chats'**
  String get gSignInHistory;

  /// No description provided for @gTempleInfo.
  ///
  /// In en, this message translates to:
  /// **'Temple Info'**
  String get gTempleInfo;

  /// No description provided for @gAartiTimings.
  ///
  /// In en, this message translates to:
  /// **'Aarti Timings'**
  String get gAartiTimings;

  /// No description provided for @gTravelGuide.
  ///
  /// In en, this message translates to:
  /// **'Travel Guide'**
  String get gTravelGuide;

  /// No description provided for @gMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get gMore;

  /// No description provided for @gGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gGallery;

  /// No description provided for @gCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get gCamera;

  /// No description provided for @gLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get gLocation;

  /// No description provided for @gTripPdf.
  ///
  /// In en, this message translates to:
  /// **'Trip PDF'**
  String get gTripPdf;

  /// No description provided for @gHighlights.
  ///
  /// In en, this message translates to:
  /// **'Key Highlights:'**
  String get gHighlights;

  /// No description provided for @gViewOnMap.
  ///
  /// In en, this message translates to:
  /// **'View on Map'**
  String get gViewOnMap;

  /// No description provided for @gTempleDetails.
  ///
  /// In en, this message translates to:
  /// **'Temple details'**
  String get gTempleDetails;

  /// No description provided for @gNearby.
  ///
  /// In en, this message translates to:
  /// **'Temples near you'**
  String get gNearby;

  /// No description provided for @gNearbyAsk.
  ///
  /// In en, this message translates to:
  /// **'Which temples are near me?'**
  String get gNearbyAsk;

  /// No description provided for @gPhotoNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t recognise this temple. Try a clearer photo of the front.'**
  String get gPhotoNoMatch;

  /// No description provided for @gPromptAarti.
  ///
  /// In en, this message translates to:
  /// **'Aaj ki aarti timings batao'**
  String get gPromptAarti;

  /// No description provided for @gPromptTravel.
  ///
  /// In en, this message translates to:
  /// **'How do I travel around Vrindavan, Mathura and Govardhan?'**
  String get gPromptTravel;

  /// No description provided for @gPromptWear.
  ///
  /// In en, this message translates to:
  /// **'What should I wear for darshan?'**
  String get gPromptWear;

  /// No description provided for @gPromptParikrama.
  ///
  /// In en, this message translates to:
  /// **'Govardhan parikrama kitne km hai?'**
  String get gPromptParikrama;

  /// No description provided for @gPromptFood.
  ///
  /// In en, this message translates to:
  /// **'Best sattvik food near Prem Mandir?'**
  String get gPromptFood;

  /// No description provided for @gPromptFestival.
  ///
  /// In en, this message translates to:
  /// **'Which festivals are coming up in Braj?'**
  String get gPromptFestival;

  /// No description provided for @gPromptHolyPlaces.
  ///
  /// In en, this message translates to:
  /// **'Show me details about Vrindavan Dham'**
  String get gPromptHolyPlaces;

  /// No description provided for @gAskAbout.
  ///
  /// In en, this message translates to:
  /// **'Show me details about {name}'**
  String gAskAbout(String name);

  /// No description provided for @gDham.
  ///
  /// In en, this message translates to:
  /// **'{name} Dham'**
  String gDham(String name);

  /// No description provided for @gNextAarti.
  ///
  /// In en, this message translates to:
  /// **'Next aarti: {name} at {time}'**
  String gNextAarti(String name, String time);

  /// No description provided for @gKmAway.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String gKmAway(String km);

  /// No description provided for @stCatThali.
  ///
  /// In en, this message translates to:
  /// **'Pooja thali'**
  String get stCatThali;

  /// No description provided for @stCatDiya.
  ///
  /// In en, this message translates to:
  /// **'Diya & dhoop'**
  String get stCatDiya;

  /// No description provided for @stCatGarland.
  ///
  /// In en, this message translates to:
  /// **'Garlands'**
  String get stCatGarland;

  /// No description provided for @stCatPrasad.
  ///
  /// In en, this message translates to:
  /// **'Prasad'**
  String get stCatPrasad;

  /// No description provided for @stCatPoshak.
  ///
  /// In en, this message translates to:
  /// **'Poshak'**
  String get stCatPoshak;

  /// No description provided for @stCatTilak.
  ///
  /// In en, this message translates to:
  /// **'Tulsi mala'**
  String get stCatTilak;

  /// No description provided for @stCatIdols.
  ///
  /// In en, this message translates to:
  /// **'Idols'**
  String get stCatIdols;

  /// No description provided for @stCatBooks.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get stCatBooks;

  /// No description provided for @stCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get stCatOther;

  /// No description provided for @stHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Pooja essentials from Braj'**
  String get stHeroTitle;

  /// No description provided for @stHeroSub.
  ///
  /// In en, this message translates to:
  /// **'Prasad, poshak, diya and more from verified Vrindavan stores'**
  String get stHeroSub;

  /// No description provided for @stSearch.
  ///
  /// In en, this message translates to:
  /// **'Search prasad, mala, poshak…'**
  String get stSearch;

  /// No description provided for @stTrust.
  ///
  /// In en, this message translates to:
  /// **'Verified local stores · Prices include 18% GST + 5% platform charge'**
  String get stTrust;

  /// No description provided for @stEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items here yet'**
  String get stEmpty;

  /// No description provided for @stCart.
  ///
  /// In en, this message translates to:
  /// **'Your cart'**
  String get stCart;

  /// No description provided for @stAdd.
  ///
  /// In en, this message translates to:
  /// **'ADD'**
  String get stAdd;

  /// No description provided for @stAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get stAddToCart;

  /// No description provided for @stViewCart.
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get stViewCart;

  /// No description provided for @stInclTax.
  ///
  /// In en, this message translates to:
  /// **'incl. GST & charges'**
  String get stInclTax;

  /// No description provided for @stSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get stSoldOut;

  /// No description provided for @stPrice.
  ///
  /// In en, this message translates to:
  /// **'Store price'**
  String get stPrice;

  /// No description provided for @stTaxAndFee.
  ///
  /// In en, this message translates to:
  /// **'GST 18% + platform charge 5%'**
  String get stTaxAndFee;

  /// No description provided for @stYouPay.
  ///
  /// In en, this message translates to:
  /// **'You pay'**
  String get stYouPay;

  /// No description provided for @stReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Start a new cart?'**
  String get stReplaceTitle;

  /// No description provided for @stReplaceOk.
  ///
  /// In en, this message translates to:
  /// **'Start new cart'**
  String get stReplaceOk;

  /// No description provided for @stCartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get stCartEmpty;

  /// No description provided for @stHowGet.
  ///
  /// In en, this message translates to:
  /// **'How do you want it?'**
  String get stHowGet;

  /// No description provided for @stDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get stDelivery;

  /// No description provided for @stPickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get stPickup;

  /// No description provided for @stPhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get stPhone;

  /// No description provided for @stPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number'**
  String get stPhoneInvalid;

  /// No description provided for @stAddress.
  ///
  /// In en, this message translates to:
  /// **'House / room, street, landmark'**
  String get stAddress;

  /// No description provided for @stAddressInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter your full address'**
  String get stAddressInvalid;

  /// No description provided for @stCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get stCity;

  /// No description provided for @stPincode.
  ///
  /// In en, this message translates to:
  /// **'Pincode'**
  String get stPincode;

  /// No description provided for @stPickupNote.
  ///
  /// In en, this message translates to:
  /// **'Collect from the store; you\'ll get a message when it is ready.'**
  String get stPickupNote;

  /// No description provided for @stNotes.
  ///
  /// In en, this message translates to:
  /// **'Note for the store (optional)'**
  String get stNotes;

  /// No description provided for @stCouponHint.
  ///
  /// In en, this message translates to:
  /// **'Enter coupon code'**
  String get stCouponHint;

  /// No description provided for @stApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get stApply;

  /// No description provided for @stRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get stRemove;

  /// No description provided for @stBill.
  ///
  /// In en, this message translates to:
  /// **'Bill details'**
  String get stBill;

  /// No description provided for @stItemTotal.
  ///
  /// In en, this message translates to:
  /// **'Item total'**
  String get stItemTotal;

  /// No description provided for @stCouponDiscount.
  ///
  /// In en, this message translates to:
  /// **'Coupon discount'**
  String get stCouponDiscount;

  /// No description provided for @stGst.
  ///
  /// In en, this message translates to:
  /// **'GST (18%)'**
  String get stGst;

  /// No description provided for @stPlatformFee.
  ///
  /// In en, this message translates to:
  /// **'Platform charge (5%)'**
  String get stPlatformFee;

  /// No description provided for @stToPay.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get stToPay;

  /// No description provided for @stPlaceOrder.
  ///
  /// In en, this message translates to:
  /// **'Place order'**
  String get stPlaceOrder;

  /// No description provided for @stItems.
  ///
  /// In en, this message translates to:
  /// **'{n} items'**
  String stItems(int n);

  /// No description provided for @stOnlyLeft.
  ///
  /// In en, this message translates to:
  /// **'Only {n} left'**
  String stOnlyLeft(int n);

  /// No description provided for @stOff.
  ///
  /// In en, this message translates to:
  /// **'{n}% OFF'**
  String stOff(int n);

  /// No description provided for @stSold.
  ///
  /// In en, this message translates to:
  /// **'{n} sold'**
  String stSold(int n);

  /// No description provided for @stCouponApplied.
  ///
  /// In en, this message translates to:
  /// **'{code} applied'**
  String stCouponApplied(String code);

  /// No description provided for @stReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'Your cart has items from {a}. Start a new cart for {b}?'**
  String stReplaceBody(String a, String b);

  /// No description provided for @stayHotels.
  ///
  /// In en, this message translates to:
  /// **'Hotels'**
  String get stayHotels;

  /// No description provided for @stayDharamshala.
  ///
  /// In en, this message translates to:
  /// **'Dharamshala'**
  String get stayDharamshala;

  /// No description provided for @cabBike.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get cabBike;

  /// No description provided for @cabAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get cabAuto;

  /// No description provided for @cabERickshaw.
  ///
  /// In en, this message translates to:
  /// **'E-rickshaw'**
  String get cabERickshaw;

  /// No description provided for @cabHatchback.
  ///
  /// In en, this message translates to:
  /// **'Car (hatchback)'**
  String get cabHatchback;

  /// No description provided for @cabSedan.
  ///
  /// In en, this message translates to:
  /// **'Car (sedan)'**
  String get cabSedan;

  /// No description provided for @cabSuv.
  ///
  /// In en, this message translates to:
  /// **'Car (SUV)'**
  String get cabSuv;

  /// No description provided for @cabTempo.
  ///
  /// In en, this message translates to:
  /// **'Tempo traveller'**
  String get cabTempo;

  /// No description provided for @cabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get cabAll;

  /// No description provided for @cabCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get cabCar;

  /// No description provided for @heroAudio.
  ///
  /// In en, this message translates to:
  /// **'Aarti audio'**
  String get heroAudio;

  /// No description provided for @placeMathura.
  ///
  /// In en, this message translates to:
  /// **'Mathura'**
  String get placeMathura;

  /// No description provided for @placeVrindavan.
  ///
  /// In en, this message translates to:
  /// **'Vrindavan'**
  String get placeVrindavan;

  /// No description provided for @placeGovardhan.
  ///
  /// In en, this message translates to:
  /// **'Govardhan'**
  String get placeGovardhan;

  /// No description provided for @placeBarsana.
  ///
  /// In en, this message translates to:
  /// **'Barsana'**
  String get placeBarsana;

  /// No description provided for @placeGokul.
  ///
  /// In en, this message translates to:
  /// **'Gokul'**
  String get placeGokul;

  /// No description provided for @placeNandgaon.
  ///
  /// In en, this message translates to:
  /// **'Nandgaon'**
  String get placeNandgaon;

  /// No description provided for @plannerHeading.
  ///
  /// In en, this message translates to:
  /// **'Plan your Yatra with TirthNow'**
  String get plannerHeading;

  /// No description provided for @stShopByCategory.
  ///
  /// In en, this message translates to:
  /// **'Shop by category'**
  String get stShopByCategory;

  /// No description provided for @stComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Products for this category are being listed. Items you will find here:'**
  String get stComingSoon;

  /// No description provided for @prohibited.
  ///
  /// In en, this message translates to:
  /// **'Prohibited'**
  String get prohibited;

  /// No description provided for @whyFamous.
  ///
  /// In en, this message translates to:
  /// **'Why it is famous'**
  String get whyFamous;

  /// No description provided for @builtWhen.
  ///
  /// In en, this message translates to:
  /// **'Built'**
  String get builtWhen;

  /// No description provided for @visitorsYear.
  ///
  /// In en, this message translates to:
  /// **'Pilgrims a year'**
  String get visitorsYear;

  /// No description provided for @specialities.
  ///
  /// In en, this message translates to:
  /// **'What makes it special'**
  String get specialities;

  /// No description provided for @aartiAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Notify me when aarti starts'**
  String get aartiAlertTitle;

  /// No description provided for @aartiAlertSub.
  ///
  /// In en, this message translates to:
  /// **'A notification as each aarti begins, even if the app is closed'**
  String get aartiAlertSub;

  /// No description provided for @aartiAlertOn.
  ///
  /// In en, this message translates to:
  /// **'You will be notified when aarti starts'**
  String get aartiAlertOn;

  /// No description provided for @aartiAlertOff.
  ///
  /// In en, this message translates to:
  /// **'Aarti notifications turned off'**
  String get aartiAlertOff;

  /// No description provided for @arrival.
  ///
  /// In en, this message translates to:
  /// **'Arrival'**
  String get arrival;

  /// No description provided for @departure.
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get departure;

  /// No description provided for @localTravel.
  ///
  /// In en, this message translates to:
  /// **'Local travel'**
  String get localTravel;

  /// No description provided for @localErickshaw.
  ///
  /// In en, this message translates to:
  /// **'E-rickshaw'**
  String get localErickshaw;

  /// No description provided for @localCab.
  ///
  /// In en, this message translates to:
  /// **'Cab'**
  String get localCab;

  /// No description provided for @localWalk.
  ///
  /// In en, this message translates to:
  /// **'On foot'**
  String get localWalk;

  /// No description provided for @localOwn.
  ///
  /// In en, this message translates to:
  /// **'Own vehicle'**
  String get localOwn;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocation;

  /// No description provided for @locationApprox.
  ///
  /// In en, this message translates to:
  /// **'Approximate — turn on GPS for exact pickup'**
  String get locationApprox;

  /// No description provided for @locating.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get locating;

  /// No description provided for @whereTo.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get whereTo;

  /// No description provided for @searchPlaces.
  ///
  /// In en, this message translates to:
  /// **'Search temples, stations, ghats…'**
  String get searchPlaces;

  /// No description provided for @popularPlaces.
  ///
  /// In en, this message translates to:
  /// **'Popular places'**
  String get popularPlaces;

  /// No description provided for @temples.
  ///
  /// In en, this message translates to:
  /// **'Temples'**
  String get temples;

  /// No description provided for @heroMorpankh.
  ///
  /// In en, this message translates to:
  /// **'Morpankh'**
  String get heroMorpankh;

  /// No description provided for @heroMurti.
  ///
  /// In en, this message translates to:
  /// **'Murti'**
  String get heroMurti;

  /// No description provided for @panditJi.
  ///
  /// In en, this message translates to:
  /// **'Pandit Ji'**
  String get panditJi;

  /// No description provided for @panditHeroSub.
  ///
  /// In en, this message translates to:
  /// **'Book a learned pandit for puja, path, jyotish and more'**
  String get panditHeroSub;

  /// No description provided for @panditPuja.
  ///
  /// In en, this message translates to:
  /// **'Puja'**
  String get panditPuja;

  /// No description provided for @panditPath.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get panditPath;

  /// No description provided for @panditJyotish.
  ///
  /// In en, this message translates to:
  /// **'Jyotish'**
  String get panditJyotish;

  /// No description provided for @panditPalmistry.
  ///
  /// In en, this message translates to:
  /// **'Palmistry'**
  String get panditPalmistry;

  /// No description provided for @panditAstrology.
  ///
  /// In en, this message translates to:
  /// **'Astrology'**
  String get panditAstrology;

  /// No description provided for @panditPujaSub.
  ///
  /// In en, this message translates to:
  /// **'Katha, havan, griha pravesh'**
  String get panditPujaSub;

  /// No description provided for @panditPathSub.
  ///
  /// In en, this message translates to:
  /// **'Sundarkand, Bhagwat, Gita'**
  String get panditPathSub;

  /// No description provided for @panditJyotishSub.
  ///
  /// In en, this message translates to:
  /// **'Kundli, milan, muhurat'**
  String get panditJyotishSub;

  /// No description provided for @panditPalmistrySub.
  ///
  /// In en, this message translates to:
  /// **'Hast rekha reading'**
  String get panditPalmistrySub;

  /// No description provided for @panditAstrologySub.
  ///
  /// In en, this message translates to:
  /// **'Rashi, numerology, remedies'**
  String get panditAstrologySub;

  /// No description provided for @panditTrust.
  ///
  /// In en, this message translates to:
  /// **'Verified pandits of Braj · Prices + 18% GST + 5% platform charge'**
  String get panditTrust;

  /// No description provided for @panditEmpty.
  ///
  /// In en, this message translates to:
  /// **'No pandit services here yet.'**
  String get panditEmpty;

  /// No description provided for @panditHours.
  ///
  /// In en, this message translates to:
  /// **'{h} hr'**
  String panditHours(String h);

  /// No description provided for @panditMinutes.
  ///
  /// In en, this message translates to:
  /// **'{m} min'**
  String panditMinutes(String m);

  /// No description provided for @panditChooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose date and time'**
  String get panditChooseDate;

  /// No description provided for @panditNoSlots.
  ///
  /// In en, this message translates to:
  /// **'No free times in the next two weeks.'**
  String get panditNoSlots;

  /// No description provided for @panditWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get panditWhere;

  /// No description provided for @panditAtHome.
  ///
  /// In en, this message translates to:
  /// **'At home'**
  String get panditAtHome;

  /// No description provided for @panditAtTemple.
  ///
  /// In en, this message translates to:
  /// **'At temple'**
  String get panditAtTemple;

  /// No description provided for @panditOnline.
  ///
  /// In en, this message translates to:
  /// **'Video call'**
  String get panditOnline;

  /// No description provided for @panditAddress.
  ///
  /// In en, this message translates to:
  /// **'Address for the puja'**
  String get panditAddress;

  /// No description provided for @panditAddressRequired.
  ///
  /// In en, this message translates to:
  /// **'Add the full address'**
  String get panditAddressRequired;

  /// No description provided for @panditSankalp.
  ///
  /// In en, this message translates to:
  /// **'Sankalp details'**
  String get panditSankalp;

  /// No description provided for @panditSankalpHint.
  ///
  /// In en, this message translates to:
  /// **'Names of family members, gotra, occasion'**
  String get panditSankalpHint;

  /// No description provided for @panditBirthDetails.
  ///
  /// In en, this message translates to:
  /// **'Birth details'**
  String get panditBirthDetails;

  /// No description provided for @panditBirthHint.
  ///
  /// In en, this message translates to:
  /// **'Date, time and place of birth for each person'**
  String get panditBirthHint;

  /// No description provided for @panditSamagriNote.
  ///
  /// In en, this message translates to:
  /// **'The pandit will call you after booking and share the samagri list.'**
  String get panditSamagriNote;

  /// No description provided for @panditBook.
  ///
  /// In en, this message translates to:
  /// **'Book for {price}'**
  String panditBook(String price);

  /// No description provided for @quickPandit.
  ///
  /// In en, this message translates to:
  /// **'Pandit Ji'**
  String get quickPandit;

  /// No description provided for @heroTabPandit.
  ///
  /// In en, this message translates to:
  /// **'Pandit Ji'**
  String get heroTabPandit;

  /// No description provided for @heroPanditTitle.
  ///
  /// In en, this message translates to:
  /// **'Pandit Ji'**
  String get heroPanditTitle;

  /// No description provided for @heroPanditSub.
  ///
  /// In en, this message translates to:
  /// **'Puja, path and jyotish by learned pandits of Braj.'**
  String get heroPanditSub;

  /// No description provided for @heroKundli.
  ///
  /// In en, this message translates to:
  /// **'Kundli'**
  String get heroKundli;

  /// No description provided for @heroHavan.
  ///
  /// In en, this message translates to:
  /// **'Havan'**
  String get heroHavan;

  /// No description provided for @panditHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Book Pandit Ji'**
  String get panditHeroTitle;

  /// No description provided for @panditSearch.
  ///
  /// In en, this message translates to:
  /// **'Search puja, path, kundli…'**
  String get panditSearch;

  /// No description provided for @panditStep1.
  ///
  /// In en, this message translates to:
  /// **'Choose a puja or consultation'**
  String get panditStep1;

  /// No description provided for @panditStep2.
  ///
  /// In en, this message translates to:
  /// **'Pick date, time and place'**
  String get panditStep2;

  /// No description provided for @panditStep3.
  ///
  /// In en, this message translates to:
  /// **'Pandit Ji calls you to confirm'**
  String get panditStep3;

  /// No description provided for @panditOurPandits.
  ///
  /// In en, this message translates to:
  /// **'Our pandits'**
  String get panditOurPandits;

  /// No description provided for @panditAllServices.
  ///
  /// In en, this message translates to:
  /// **'All services'**
  String get panditAllServices;

  /// No description provided for @panditVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get panditVerified;

  /// No description provided for @panditYears.
  ///
  /// In en, this message translates to:
  /// **'{y}+ yrs experience'**
  String panditYears(String y);

  /// No description provided for @panditServicesCount.
  ///
  /// In en, this message translates to:
  /// **'{n} services'**
  String panditServicesCount(String n);

  /// No description provided for @panditInclTax.
  ///
  /// In en, this message translates to:
  /// **'incl. GST & fee'**
  String get panditInclTax;

  /// No description provided for @panditStepWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get panditStepWhen;

  /// No description provided for @panditStepWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get panditStepWhere;

  /// No description provided for @panditStepDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get panditStepDetails;

  /// No description provided for @panditChooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get panditChooseTime;

  /// No description provided for @panditAtHomeSub.
  ///
  /// In en, this message translates to:
  /// **'Pandit Ji comes to your home or hotel'**
  String get panditAtHomeSub;

  /// No description provided for @panditOnlineSub.
  ///
  /// In en, this message translates to:
  /// **'Video call on your phone'**
  String get panditOnlineSub;

  /// No description provided for @panditAtTempleSub.
  ///
  /// In en, this message translates to:
  /// **'At a temple or the pandit\'s place in Braj'**
  String get panditAtTempleSub;

  /// No description provided for @panditSummary.
  ///
  /// In en, this message translates to:
  /// **'Booking summary'**
  String get panditSummary;

  /// No description provided for @panditDakshina.
  ///
  /// In en, this message translates to:
  /// **'Dakshina'**
  String get panditDakshina;

  /// No description provided for @panditTaxes.
  ///
  /// In en, this message translates to:
  /// **'GST & platform fee'**
  String get panditTaxes;

  /// No description provided for @panditTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get panditTotal;

  /// No description provided for @panditPromise.
  ///
  /// In en, this message translates to:
  /// **'Free cancellation up to {h} hours before. Pandit Ji will call you with the samagri list.'**
  String panditPromise(String h);

  /// No description provided for @panditBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get panditBack;

  /// No description provided for @panditContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get panditContinue;

  /// No description provided for @panditPayBook.
  ///
  /// In en, this message translates to:
  /// **'Pay & book'**
  String get panditPayBook;

  /// No description provided for @panditPromiseNoFree.
  ///
  /// In en, this message translates to:
  /// **'Pandit Ji will call you after booking with the samagri list.'**
  String get panditPromiseNoFree;

  /// No description provided for @chantRadhe.
  ///
  /// In en, this message translates to:
  /// **'Radhe Radhe'**
  String get chantRadhe;

  /// No description provided for @chantRam.
  ///
  /// In en, this message translates to:
  /// **'Siya Ram'**
  String get chantRam;

  /// No description provided for @chantTap.
  ///
  /// In en, this message translates to:
  /// **'Tap to chant'**
  String get chantTap;

  /// No description provided for @chantReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get chantReset;

  /// No description provided for @chantMalas.
  ///
  /// In en, this message translates to:
  /// **'{count} mala'**
  String chantMalas(int count);

  /// No description provided for @chantTitle.
  ///
  /// In en, this message translates to:
  /// **'Jaap'**
  String get chantTitle;

  /// No description provided for @chantGreeting.
  ///
  /// In en, this message translates to:
  /// **'Jai Shri Radhe Krishna'**
  String get chantGreeting;

  /// No description provided for @chantHubSub.
  ///
  /// In en, this message translates to:
  /// **'Your daily jaap companion'**
  String get chantHubSub;

  /// No description provided for @chantCounter.
  ///
  /// In en, this message translates to:
  /// **'Chant Counter'**
  String get chantCounter;

  /// No description provided for @chantCounterSub.
  ///
  /// In en, this message translates to:
  /// **'Start your jaap with a mala counter'**
  String get chantCounterSub;

  /// No description provided for @chantAll.
  ///
  /// In en, this message translates to:
  /// **'All Chants'**
  String get chantAll;

  /// No description provided for @chantMine.
  ///
  /// In en, this message translates to:
  /// **'My Japa'**
  String get chantMine;

  /// No description provided for @chantFavourites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get chantFavourites;

  /// No description provided for @chantContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue your sadhana'**
  String get chantContinue;

  /// No description provided for @chantRecommended.
  ///
  /// In en, this message translates to:
  /// **'Today\'s recommended'**
  String get chantRecommended;

  /// No description provided for @chantPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get chantPopular;

  /// No description provided for @chantSearch.
  ///
  /// In en, this message translates to:
  /// **'Search mantra or deity'**
  String get chantSearch;

  /// No description provided for @chantCatAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get chantCatAll;

  /// No description provided for @chantCatNaam.
  ///
  /// In en, this message translates to:
  /// **'Naam jaap'**
  String get chantCatNaam;

  /// No description provided for @chantCatMantra.
  ///
  /// In en, this message translates to:
  /// **'Mantra'**
  String get chantCatMantra;

  /// No description provided for @chantCatVedic.
  ///
  /// In en, this message translates to:
  /// **'Vedic'**
  String get chantCatVedic;

  /// No description provided for @chantCount.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get chantCount;

  /// No description provided for @chantSetTarget.
  ///
  /// In en, this message translates to:
  /// **'Set target'**
  String get chantSetTarget;

  /// No description provided for @chantAuto.
  ///
  /// In en, this message translates to:
  /// **'Chant aloud'**
  String get chantAuto;

  /// No description provided for @chantAloudOn.
  ///
  /// In en, this message translates to:
  /// **'Chanting aloud — each recitation counts'**
  String get chantAloudOn;

  /// No description provided for @chantTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the mala to count'**
  String get chantTapHint;

  /// No description provided for @chantTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get chantTimer;

  /// No description provided for @chantTimerOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get chantTimerOff;

  /// No description provided for @chantVibrate.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get chantVibrate;

  /// No description provided for @chantShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get chantShare;

  /// No description provided for @chantMalaComplete.
  ///
  /// In en, this message translates to:
  /// **'One mala complete. Radhe Radhe!'**
  String get chantMalaComplete;

  /// No description provided for @chantToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chantToday;

  /// No description provided for @chantTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get chantTotal;

  /// No description provided for @chantStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get chantStreakLabel;

  /// No description provided for @chantLast7.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get chantLast7;

  /// No description provided for @chantNoFavourites.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on a chant to keep it here.'**
  String get chantNoFavourites;

  /// No description provided for @chantNoResults.
  ///
  /// In en, this message translates to:
  /// **'No chant found.'**
  String get chantNoResults;

  /// No description provided for @chantNoJapa.
  ///
  /// In en, this message translates to:
  /// **'Your jaap history will appear here.'**
  String get chantNoJapa;

  /// No description provided for @chantAllLink.
  ///
  /// In en, this message translates to:
  /// **'All chants'**
  String get chantAllLink;

  /// No description provided for @chantProgress.
  ///
  /// In en, this message translates to:
  /// **'Target {target} · Done {count}'**
  String chantProgress(int target, int count);

  /// No description provided for @chantMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String chantMinutes(int n);

  /// No description provided for @chantShareText.
  ///
  /// In en, this message translates to:
  /// **'I have chanted {mantra} {count} times on TirthNow.'**
  String chantShareText(String mantra, int count);

  /// No description provided for @legalTitle.
  ///
  /// In en, this message translates to:
  /// **'Legal & policies'**
  String get legalTitle;

  /// No description provided for @legalLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get legalLicences;

  /// No description provided for @legalUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {date}'**
  String legalUpdated(String date);

  /// No description provided for @legalNotAffiliated.
  ///
  /// In en, this message translates to:
  /// **'TirthNow is not affiliated with, or endorsed by, any temple or temple trust. Temple names and information are shown for pilgrim guidance.'**
  String get legalNotAffiliated;

  /// No description provided for @disclaimerSos.
  ///
  /// In en, this message translates to:
  /// **'SOS alerts your chosen contacts. It does not replace calling 112 or local emergency services, and delivery depends on your network.'**
  String get disclaimerSos;

  /// No description provided for @disclaimerAi.
  ///
  /// In en, this message translates to:
  /// **'AI answers can be incomplete or wrong. Aarti times come from the temple database and may change; please confirm locally.'**
  String get disclaimerAi;

  /// No description provided for @disclaimerPandit.
  ///
  /// In en, this message translates to:
  /// **'Pandit, jyotish and astrology services are offered by independent pandits for spiritual guidance. No particular outcome is promised.'**
  String get disclaimerPandit;

  /// No description provided for @disclaimerTemple.
  ///
  /// In en, this message translates to:
  /// **'Information is for guidance and may change. TirthNow is not affiliated with this temple or its trust.'**
  String get disclaimerTemple;

  /// No description provided for @disclaimerMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Sold and fulfilled by {partner}, an independent partner. Price includes GST and the TirthNow platform fee.'**
  String disclaimerMarketplace(String partner);

  /// No description provided for @locationDisclosureTitle.
  ///
  /// In en, this message translates to:
  /// **'Share your live location?'**
  String get locationDisclosureTitle;

  /// No description provided for @locationDisclosureBody.
  ///
  /// In en, this message translates to:
  /// **'While this trip is active, TirthNow collects your location and shows it to the family groups you have allowed, and in the tracking link you share. Sharing stops when you end the trip or turn it off. Location is not used for ads.'**
  String get locationDisclosureBody;

  /// No description provided for @locationAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow and start'**
  String get locationAllow;

  /// No description provided for @locationNotNow.
  ///
  /// In en, this message translates to:
  /// **'Start without sharing'**
  String get locationNotNow;

  /// No description provided for @aartiAudioUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Licensed temple recordings of this aarti are coming soon.'**
  String get aartiAudioUnavailable;

  /// No description provided for @chantYourTotal.
  ///
  /// In en, this message translates to:
  /// **'Your chants: {count}'**
  String chantYourTotal(int count);

  /// No description provided for @chantTodays.
  ///
  /// In en, this message translates to:
  /// **'Today\'s chants'**
  String get chantTodays;

  /// No description provided for @chantStartBtn.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get chantStartBtn;

  /// No description provided for @chantStopBtn.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get chantStopBtn;

  /// No description provided for @chantAutoOn.
  ///
  /// In en, this message translates to:
  /// **'Chanting… auto count'**
  String get chantAutoOn;

  /// No description provided for @walletTitle.
  ///
  /// In en, this message translates to:
  /// **'Wallet & rewards'**
  String get walletTitle;

  /// No description provided for @walletSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to earn TirthNow coins: welcome bonus, daily check-in and referrals.'**
  String get walletSignIn;

  /// No description provided for @walletCoins.
  ///
  /// In en, this message translates to:
  /// **'TirthNow coins'**
  String get walletCoins;

  /// No description provided for @walletSpendSoon.
  ///
  /// In en, this message translates to:
  /// **'Use coins at checkout: 1 coin = 1 paisa off the platform fee.'**
  String get walletSpendSoon;

  /// No description provided for @walletDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily check-in'**
  String get walletDaily;

  /// No description provided for @walletDailySub.
  ///
  /// In en, this message translates to:
  /// **'+{coins} coins every day, +{bonus} bonus on day 7'**
  String walletDailySub(int coins, int bonus);

  /// No description provided for @walletDay.
  ///
  /// In en, this message translates to:
  /// **'Day {n}'**
  String walletDay(int n);

  /// No description provided for @walletCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in · +{coins}'**
  String walletCheckIn(int coins);

  /// No description provided for @walletCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'+{coins} coins added. Radhe Radhe!'**
  String walletCheckedIn(int coins);

  /// No description provided for @walletCheckedInToday.
  ///
  /// In en, this message translates to:
  /// **'Checked in today · {streak}-day streak'**
  String walletCheckedInToday(int streak);

  /// No description provided for @walletRefer.
  ///
  /// In en, this message translates to:
  /// **'Refer & earn'**
  String get walletRefer;

  /// No description provided for @walletReferSub.
  ///
  /// In en, this message translates to:
  /// **'You get {inviter} coins, your friend gets {friend}'**
  String walletReferSub(int inviter, int friend);

  /// No description provided for @walletInvited.
  ///
  /// In en, this message translates to:
  /// **'{count} friends joined with your code'**
  String walletInvited(int count);

  /// No description provided for @walletInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get walletInvite;

  /// No description provided for @walletShareText.
  ///
  /// In en, this message translates to:
  /// **'Join me on TirthNow for your Braj yatra — live aarti, stays, Pandit Ji and more. Use my code {code} to get {coins} coins: https://tirthnow.com'**
  String walletShareText(String code, int coins);

  /// No description provided for @walletHaveCode.
  ///
  /// In en, this message translates to:
  /// **'Have a friend\'s code?'**
  String get walletHaveCode;

  /// No description provided for @walletHaveCodeSub.
  ///
  /// In en, this message translates to:
  /// **'Get {coins} coins. Valid within {days} days of sign-up.'**
  String walletHaveCodeSub(int coins, int days);

  /// No description provided for @walletCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Referral code'**
  String get walletCodeHint;

  /// No description provided for @walletApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get walletApply;

  /// No description provided for @walletCodeApplied.
  ///
  /// In en, this message translates to:
  /// **'Code applied: +{coins} coins'**
  String walletCodeApplied(int coins);

  /// No description provided for @walletHistory.
  ///
  /// In en, this message translates to:
  /// **'Coin history'**
  String get walletHistory;

  /// No description provided for @walletNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No coins yet.'**
  String get walletNoHistory;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @chantPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get chantPause;

  /// No description provided for @chantResume.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get chantResume;

  /// No description provided for @chantSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get chantSwitch;

  /// No description provided for @chantPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get chantPaused;

  /// No description provided for @walletUseCoinsTitle.
  ///
  /// In en, this message translates to:
  /// **'Use your {coins} coins?'**
  String walletUseCoinsTitle(int coins);

  /// No description provided for @walletUseCoinsBody.
  ///
  /// In en, this message translates to:
  /// **'Coins pay part of the platform fee (1 coin = 1 paisa). The final amount is shown at payment.'**
  String get walletUseCoinsBody;

  /// No description provided for @walletUseCoinsYes.
  ///
  /// In en, this message translates to:
  /// **'Use coins'**
  String get walletUseCoinsYes;

  /// No description provided for @walletUseCoinsNo.
  ///
  /// In en, this message translates to:
  /// **'Pay without coins'**
  String get walletUseCoinsNo;

  /// No description provided for @chantPrev.
  ///
  /// In en, this message translates to:
  /// **'Previous chant'**
  String get chantPrev;

  /// No description provided for @chantNext.
  ///
  /// In en, this message translates to:
  /// **'Next chant'**
  String get chantNext;

  /// No description provided for @chadhavaTitle.
  ///
  /// In en, this message translates to:
  /// **'Chadhava'**
  String get chadhavaTitle;

  /// No description provided for @chadhavaSub.
  ///
  /// In en, this message translates to:
  /// **'Offer flowers, bhog and diya at a Braj temple in your name'**
  String get chadhavaSub;

  /// No description provided for @chadhavaStep1.
  ///
  /// In en, this message translates to:
  /// **'Choose temple'**
  String get chadhavaStep1;

  /// No description provided for @chadhavaStep2.
  ///
  /// In en, this message translates to:
  /// **'Pick offerings'**
  String get chadhavaStep2;

  /// No description provided for @chadhavaStep3.
  ///
  /// In en, this message translates to:
  /// **'Sankalp in your name'**
  String get chadhavaStep3;

  /// No description provided for @chadhavaTemple.
  ///
  /// In en, this message translates to:
  /// **'Where should we offer?'**
  String get chadhavaTemple;

  /// No description provided for @chadhavaOfferings.
  ///
  /// In en, this message translates to:
  /// **'Offerings'**
  String get chadhavaOfferings;

  /// No description provided for @chadhavaAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get chadhavaAll;

  /// No description provided for @chadhavaSankalp.
  ///
  /// In en, this message translates to:
  /// **'Sankalp details'**
  String get chadhavaSankalp;

  /// No description provided for @chadhavaName.
  ///
  /// In en, this message translates to:
  /// **'Name for the sankalp'**
  String get chadhavaName;

  /// No description provided for @chadhavaGotra.
  ///
  /// In en, this message translates to:
  /// **'Gotra (optional)'**
  String get chadhavaGotra;

  /// No description provided for @chadhavaWish.
  ///
  /// In en, this message translates to:
  /// **'Your prayer (optional)'**
  String get chadhavaWish;

  /// No description provided for @chadhavaOffer.
  ///
  /// In en, this message translates to:
  /// **'Offer chadhava'**
  String get chadhavaOffer;

  /// No description provided for @chadhavaItems.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 offering} other{{n} offerings}}'**
  String chadhavaItems(int n);

  /// No description provided for @chadhavaNeedTemple.
  ///
  /// In en, this message translates to:
  /// **'Choose a temple first'**
  String get chadhavaNeedTemple;

  /// No description provided for @chadhavaNeedItem.
  ///
  /// In en, this message translates to:
  /// **'Add at least one offering'**
  String get chadhavaNeedItem;

  /// No description provided for @chadhavaNeedName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for the sankalp'**
  String get chadhavaNeedName;

  /// No description provided for @chadhavaNote.
  ///
  /// In en, this message translates to:
  /// **'Our seva partner places the offering at the temple with your sankalp; prasad is shared with sevaks there.'**
  String get chadhavaNote;

  /// No description provided for @chadhavaEmpty.
  ///
  /// In en, this message translates to:
  /// **'No offerings are listed yet. Please check back soon.'**
  String get chadhavaEmpty;

  /// No description provided for @chadhavaAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get chadhavaAdd;

  /// No description provided for @panchangTitle.
  ///
  /// In en, this message translates to:
  /// **'Panchang'**
  String get panchangTitle;

  /// No description provided for @panchangSub.
  ///
  /// In en, this message translates to:
  /// **'Tithi, nakshatra and muhurat for Braj'**
  String get panchangSub;

  /// No description provided for @panchangToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get panchangToday;

  /// No description provided for @panchangTithi.
  ///
  /// In en, this message translates to:
  /// **'Tithi'**
  String get panchangTithi;

  /// No description provided for @panchangNakshatra.
  ///
  /// In en, this message translates to:
  /// **'Nakshatra'**
  String get panchangNakshatra;

  /// No description provided for @panchangYoga.
  ///
  /// In en, this message translates to:
  /// **'Yoga'**
  String get panchangYoga;

  /// No description provided for @panchangKarana.
  ///
  /// In en, this message translates to:
  /// **'Karana'**
  String get panchangKarana;

  /// No description provided for @panchangVara.
  ///
  /// In en, this message translates to:
  /// **'Vaar'**
  String get panchangVara;

  /// No description provided for @panchangShukla.
  ///
  /// In en, this message translates to:
  /// **'Shukla Paksha'**
  String get panchangShukla;

  /// No description provided for @panchangKrishna.
  ///
  /// In en, this message translates to:
  /// **'Krishna Paksha'**
  String get panchangKrishna;

  /// No description provided for @panchangSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get panchangSunrise;

  /// No description provided for @panchangSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get panchangSunset;

  /// No description provided for @panchangUntil.
  ///
  /// In en, this message translates to:
  /// **'until {time}'**
  String panchangUntil(String time);

  /// No description provided for @panchangMonth.
  ///
  /// In en, this message translates to:
  /// **'{month} · Vikram Samvat {year}'**
  String panchangMonth(String month, int year);

  /// No description provided for @panchangGood.
  ///
  /// In en, this message translates to:
  /// **'Auspicious times'**
  String get panchangGood;

  /// No description provided for @panchangAvoid.
  ///
  /// In en, this message translates to:
  /// **'Times to avoid'**
  String get panchangAvoid;

  /// No description provided for @panchangAbhijit.
  ///
  /// In en, this message translates to:
  /// **'Abhijit muhurat'**
  String get panchangAbhijit;

  /// No description provided for @panchangBrahma.
  ///
  /// In en, this message translates to:
  /// **'Brahma muhurat'**
  String get panchangBrahma;

  /// No description provided for @panchangRahu.
  ///
  /// In en, this message translates to:
  /// **'Rahu kaal'**
  String get panchangRahu;

  /// No description provided for @panchangYama.
  ///
  /// In en, this message translates to:
  /// **'Yamaganda'**
  String get panchangYama;

  /// No description provided for @panchangGulika.
  ///
  /// In en, this message translates to:
  /// **'Gulika kaal'**
  String get panchangGulika;

  /// No description provided for @panchangNote.
  ///
  /// In en, this message translates to:
  /// **'Calculated on your phone for Mathura–Vrindavan; times can differ by a few minutes. Ask a pandit before fixing a muhurat.'**
  String get panchangNote;

  /// No description provided for @crowdTempleWise.
  ///
  /// In en, this message translates to:
  /// **'Temple-wise crowd'**
  String get crowdTempleWise;

  /// No description provided for @crowdTotalNow.
  ///
  /// In en, this message translates to:
  /// **'{count} people at Braj temples now'**
  String crowdTotalNow(String count);

  /// No description provided for @crowdLive.
  ///
  /// In en, this message translates to:
  /// **'Live (Google Maps)'**
  String get crowdLive;

  /// No description provided for @crowdEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get crowdEstimate;

  /// No description provided for @crowdUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'updated {time}'**
  String crowdUpdatedAt(String time);

  /// No description provided for @crowdHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get crowdHigh;

  /// No description provided for @crowdModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get crowdModerate;

  /// No description provided for @crowdLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get crowdLow;

  /// No description provided for @crowdPeopleApprox.
  ///
  /// In en, this message translates to:
  /// **'{people} people · {percent}% busy'**
  String crowdPeopleApprox(String people, String percent);

  /// No description provided for @crowdNoteEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate from a typical temple day and each temple\'s usual crowd. Live Google Maps data appears once it is connected. People counts are approximate.'**
  String get crowdNoteEstimate;

  /// No description provided for @crowdNoteGoogle.
  ///
  /// In en, this message translates to:
  /// **'Busyness from Google Maps popular times (live where available, otherwise this hour\'s forecast). People counts are approximate.'**
  String get crowdNoteGoogle;

  /// No description provided for @quickMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get quickMore;

  /// No description provided for @quickLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get quickLess;

  /// No description provided for @nearbyTitle.
  ///
  /// In en, this message translates to:
  /// **'Find Temples Near Me'**
  String get nearbyTitle;

  /// No description provided for @nearbySub.
  ///
  /// In en, this message translates to:
  /// **'Temples around you with distance, live crowd and Google Maps directions'**
  String get nearbySub;

  /// No description provided for @nearbyCta.
  ///
  /// In en, this message translates to:
  /// **'Find temples'**
  String get nearbyCta;

  /// No description provided for @nearbyLocating.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get nearbyLocating;

  /// No description provided for @nearbyApprox.
  ///
  /// In en, this message translates to:
  /// **'Location is off or not allowed, so we are showing temples around Vrindavan. Turn on location and pull down to refresh.'**
  String get nearbyApprox;

  /// No description provided for @nearbyFound.
  ///
  /// In en, this message translates to:
  /// **'{count} temples within 50 km of you, nearest first'**
  String nearbyFound(int count);

  /// No description provided for @kmAway.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String kmAway(String km);

  /// No description provided for @bookingsSub.
  ///
  /// In en, this message translates to:
  /// **'Your travel details at a glance'**
  String get bookingsSub;

  /// No description provided for @noMoreBookings.
  ///
  /// In en, this message translates to:
  /// **'No more bookings'**
  String get noMoreBookings;

  /// No description provided for @noBookingsYet.
  ///
  /// In en, this message translates to:
  /// **'No bookings yet'**
  String get noBookingsYet;

  /// No description provided for @bookNextTrip.
  ///
  /// In en, this message translates to:
  /// **'Book your next trip with TirthNow'**
  String get bookNextTrip;

  /// No description provided for @bookATrip.
  ///
  /// In en, this message translates to:
  /// **'Book a trip'**
  String get bookATrip;

  /// No description provided for @tripDate.
  ///
  /// In en, this message translates to:
  /// **'Trip date'**
  String get tripDate;

  /// No description provided for @tripDateTime.
  ///
  /// In en, this message translates to:
  /// **'Trip date & time'**
  String get tripDateTime;

  /// No description provided for @bookingDetails.
  ///
  /// In en, this message translates to:
  /// **'Booking details'**
  String get bookingDetails;

  /// No description provided for @paymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment status'**
  String get paymentStatus;

  /// No description provided for @tripCompleted.
  ///
  /// In en, this message translates to:
  /// **'Trip completed!'**
  String get tripCompleted;

  /// No description provided for @thanksForTravelling.
  ///
  /// In en, this message translates to:
  /// **'Thank you for travelling with TirthNow 🙏'**
  String get thanksForTravelling;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @bookingFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get bookingFrom;

  /// No description provided for @sendLinkToFamily.
  ///
  /// In en, this message translates to:
  /// **'Send link to family'**
  String get sendLinkToFamily;

  /// No description provided for @sendLinkHint.
  ///
  /// In en, this message translates to:
  /// **'They get a tracking link by WhatsApp or SMS. It opens in any browser, no app needed.'**
  String get sendLinkHint;

  /// No description provided for @sendLink.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get sendLink;

  /// No description provided for @addFamilyContactsFirst.
  ///
  /// In en, this message translates to:
  /// **'Add family contacts first'**
  String get addFamilyContactsFirst;

  /// No description provided for @waitingForGps.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the first GPS fix…'**
  String get waitingForGps;

  /// No description provided for @whatsappUpdates.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp updates'**
  String get whatsappUpdates;

  /// No description provided for @whatsappUpdatesHint.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmation, pickup and drop messages on WhatsApp'**
  String get whatsappUpdatesHint;

  /// No description provided for @emailUpdates.
  ///
  /// In en, this message translates to:
  /// **'Email updates'**
  String get emailUpdates;

  /// No description provided for @emailUpdatesHint.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmation and trip messages by email'**
  String get emailUpdatesHint;

  /// No description provided for @linkSentTo.
  ///
  /// In en, this message translates to:
  /// **'Link sent to {names}'**
  String linkSentTo(String names);

  /// No description provided for @locationStale.
  ///
  /// In en, this message translates to:
  /// **'Last location {mins} min ago · may be out of date'**
  String locationStale(int mins);

  /// No description provided for @otpTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a few minutes and try again.'**
  String get otpTooMany;

  /// No description provided for @gAnswerLanguage.
  ///
  /// In en, this message translates to:
  /// **'Answer language'**
  String get gAnswerLanguage;

  /// No description provided for @gAnswerAppLang.
  ///
  /// In en, this message translates to:
  /// **'Same as the app'**
  String get gAnswerAppLang;

  /// No description provided for @gModeChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get gModeChat;

  /// No description provided for @guideCallTitle.
  ///
  /// In en, this message translates to:
  /// **'Talk live'**
  String get guideCallTitle;

  /// No description provided for @guideCallConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get guideCallConnecting;

  /// No description provided for @guideCallListening.
  ///
  /// In en, this message translates to:
  /// **'Listening… speak any time'**
  String get guideCallListening;

  /// No description provided for @guideCallSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Guide is speaking'**
  String get guideCallSpeaking;

  /// No description provided for @guideCallEnd.
  ///
  /// In en, this message translates to:
  /// **'End call'**
  String get guideCallEnd;

  /// No description provided for @guideCallMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get guideCallMute;

  /// No description provided for @guideCallUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get guideCallUnmute;

  /// No description provided for @guideCallFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start the call. Please try again.'**
  String get guideCallFailed;

  /// No description provided for @guideCallStart.
  ///
  /// In en, this message translates to:
  /// **'Start call'**
  String get guideCallStart;

  /// No description provided for @guideCallHint.
  ///
  /// In en, this message translates to:
  /// **'Ask anything about temples across India, especially Braj. You can interrupt any time.'**
  String get guideCallHint;

  /// No description provided for @guideCallName.
  ///
  /// In en, this message translates to:
  /// **'TirthNow Guide'**
  String get guideCallName;

  /// No description provided for @guideCallLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get guideCallLive;

  /// No description provided for @guideCallReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to talk'**
  String get guideCallReady;

  /// No description provided for @guideCallTry.
  ///
  /// In en, this message translates to:
  /// **'YOU CAN ASK'**
  String get guideCallTry;

  /// No description provided for @guideCallQ1.
  ///
  /// In en, this message translates to:
  /// **'When should I visit Banke Bihari?'**
  String get guideCallQ1;

  /// No description provided for @guideCallQ2.
  ///
  /// In en, this message translates to:
  /// **'Tell me the story of Govardhan'**
  String get guideCallQ2;

  /// No description provided for @guideCallQ3.
  ///
  /// In en, this message translates to:
  /// **'Best temples to see in Kashi'**
  String get guideCallQ3;

  /// No description provided for @ridePickupHint.
  ///
  /// In en, this message translates to:
  /// **'Pickup location'**
  String get ridePickupHint;

  /// No description provided for @rideDropHint.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get rideDropHint;

  /// No description provided for @rideNoResults.
  ///
  /// In en, this message translates to:
  /// **'No places found. Try another name or set on map.'**
  String get rideNoResults;

  /// No description provided for @rideSetOnMap.
  ///
  /// In en, this message translates to:
  /// **'Set location on map'**
  String get rideSetOnMap;

  /// No description provided for @ridePopular.
  ///
  /// In en, this message translates to:
  /// **'Popular places'**
  String get ridePopular;

  /// No description provided for @rideDroppedPin.
  ///
  /// In en, this message translates to:
  /// **'Pinned location'**
  String get rideDroppedPin;

  /// No description provided for @rideMapNeedsKey.
  ///
  /// In en, this message translates to:
  /// **'Live map appears once the Google Maps key is added.'**
  String get rideMapNeedsKey;

  /// No description provided for @rideConfirmLocation.
  ///
  /// In en, this message translates to:
  /// **'Confirm location'**
  String get rideConfirmLocation;

  /// No description provided for @rideGreeting.
  ///
  /// In en, this message translates to:
  /// **'Ride anywhere in Braj'**
  String get rideGreeting;

  /// No description provided for @rideNow.
  ///
  /// In en, this message translates to:
  /// **'Ride now'**
  String get rideNow;

  /// No description provided for @rideSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get rideSchedule;

  /// No description provided for @noCabs.
  ///
  /// In en, this message translates to:
  /// **'No rides available on this route right now.'**
  String get noCabs;

  /// No description provided for @ridePayOnline.
  ///
  /// In en, this message translates to:
  /// **'Pay online · fare fixed before you ride'**
  String get ridePayOnline;

  /// No description provided for @rideChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a ride'**
  String get rideChoose;

  /// No description provided for @rideFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding your driver…'**
  String get rideFinding;

  /// No description provided for @rideFindingSub.
  ///
  /// In en, this message translates to:
  /// **'Nearby drivers are seeing your request'**
  String get rideFindingSub;

  /// No description provided for @rideDriverComing.
  ///
  /// In en, this message translates to:
  /// **'Driver is on the way'**
  String get rideDriverComing;

  /// No description provided for @rideShareOtp.
  ///
  /// In en, this message translates to:
  /// **'Share the OTP with your driver to start the ride'**
  String get rideShareOtp;

  /// No description provided for @rideOnTrip.
  ///
  /// In en, this message translates to:
  /// **'On the way to'**
  String get rideOnTrip;

  /// No description provided for @rideDone.
  ///
  /// In en, this message translates to:
  /// **'You have arrived. Jai Shri Krishna!'**
  String get rideDone;

  /// No description provided for @rideCancelled.
  ///
  /// In en, this message translates to:
  /// **'Ride cancelled'**
  String get rideCancelled;

  /// No description provided for @ridePaying.
  ///
  /// In en, this message translates to:
  /// **'Completing payment…'**
  String get ridePaying;

  /// No description provided for @rideDriver.
  ///
  /// In en, this message translates to:
  /// **'Your driver'**
  String get rideDriver;

  /// No description provided for @rideOtp.
  ///
  /// In en, this message translates to:
  /// **'Ride OTP'**
  String get rideOtp;

  /// No description provided for @rideCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel ride'**
  String get rideCancel;

  /// No description provided for @rideRate.
  ///
  /// In en, this message translates to:
  /// **'Rate your ride'**
  String get rideRate;

  /// No description provided for @rideBook.
  ///
  /// In en, this message translates to:
  /// **'Book {vehicle}'**
  String rideBook(String vehicle);

  /// No description provided for @rideMinAway.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min away'**
  String rideMinAway(int minutes);

  /// No description provided for @rideDropBy.
  ///
  /// In en, this message translates to:
  /// **'Drop {time}'**
  String rideDropBy(String time);

  /// No description provided for @foodWhere.
  ///
  /// In en, this message translates to:
  /// **'Vrindavan · Mathura · Braj'**
  String get foodWhere;

  /// No description provided for @foodSearch.
  ///
  /// In en, this message translates to:
  /// **'Search restaurant or dish'**
  String get foodSearch;

  /// No description provided for @foodPromoTitle.
  ///
  /// In en, this message translates to:
  /// **'Pure satvik bhojan near the temples'**
  String get foodPromoTitle;

  /// No description provided for @foodPromoSub.
  ///
  /// In en, this message translates to:
  /// **'Order ahead, pick up hot after darshan'**
  String get foodPromoSub;

  /// No description provided for @foodOnYourMind.
  ///
  /// In en, this message translates to:
  /// **'WHAT\'S ON YOUR MIND?'**
  String get foodOnYourMind;

  /// No description provided for @foodNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get foodNearest;

  /// No description provided for @foodOpenNow.
  ///
  /// In en, this message translates to:
  /// **'Taking orders'**
  String get foodOpenNow;

  /// No description provided for @foodPickupReady.
  ///
  /// In en, this message translates to:
  /// **'Order ahead · Pickup'**
  String get foodPickupReady;

  /// No description provided for @foodClosed.
  ///
  /// In en, this message translates to:
  /// **'Not taking orders now'**
  String get foodClosed;

  /// No description provided for @foodJain.
  ///
  /// In en, this message translates to:
  /// **'Jain'**
  String get foodJain;

  /// No description provided for @foodCheckout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get foodCheckout;

  /// No description provided for @tourMenu.
  ///
  /// In en, this message translates to:
  /// **'App tour'**
  String get tourMenu;

  /// No description provided for @tourSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get tourSkip;

  /// No description provided for @tourNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// No description provided for @tourStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s begin · Radhe Radhe'**
  String get tourStart;

  /// No description provided for @tourTryIt.
  ///
  /// In en, this message translates to:
  /// **'Try it now'**
  String get tourTryIt;

  /// No description provided for @tourTemplesTitle.
  ///
  /// In en, this message translates to:
  /// **'Temples & live aarti'**
  String get tourTemplesTitle;

  /// No description provided for @tourTemplesBody.
  ///
  /// In en, this message translates to:
  /// **'Every Braj temple with its next aarti, history, prohibited items and directions. Turn on the bell to get a push when aarti starts.'**
  String get tourTemplesBody;

  /// No description provided for @tourCrowdTitle.
  ///
  /// In en, this message translates to:
  /// **'Live crowd'**
  String get tourCrowdTitle;

  /// No description provided for @tourCrowdBody.
  ///
  /// In en, this message translates to:
  /// **'See how busy each temple is right now — High, Moderate or Low — and plan your darshan for a calmer time.'**
  String get tourCrowdBody;

  /// No description provided for @tourGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Guide & voice call'**
  String get tourGuideTitle;

  /// No description provided for @tourGuideBody.
  ///
  /// In en, this message translates to:
  /// **'Ask anything about Braj and Indian temples by text or voice, scan a photo, or call the guide and just talk.'**
  String get tourGuideBody;

  /// No description provided for @tourJaapTitle.
  ///
  /// In en, this message translates to:
  /// **'Jaap, aarti & panchang'**
  String get tourJaapTitle;

  /// No description provided for @tourJaapBody.
  ///
  /// In en, this message translates to:
  /// **'Chant Radhe Radhe with the community counter, sing along with aartis and check today’s tithi.'**
  String get tourJaapBody;

  /// No description provided for @tourChadhavaTitle.
  ///
  /// In en, this message translates to:
  /// **'Chadhava & Temple Store'**
  String get tourChadhavaTitle;

  /// No description provided for @tourChadhavaBody.
  ///
  /// In en, this message translates to:
  /// **'Offer phool, bhog or deep daan in your name, and buy poshak, murtis and pooja items.'**
  String get tourChadhavaBody;

  /// No description provided for @tourBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Stays, food & cabs'**
  String get tourBookTitle;

  /// No description provided for @tourBookBody.
  ///
  /// In en, this message translates to:
  /// **'Book hotels and dharamshalas, order satvik food ahead and ride anywhere in Braj with a fixed fare.'**
  String get tourBookBody;

  /// No description provided for @tourPanditTitle.
  ///
  /// In en, this message translates to:
  /// **'Pandit Ji'**
  String get tourPanditTitle;

  /// No description provided for @tourPanditBody.
  ///
  /// In en, this message translates to:
  /// **'Book a puja, path or jyotish consultation — at home, at the temple or online.'**
  String get tourPanditBody;

  /// No description provided for @tourSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'My Trips, family & SOS'**
  String get tourSafetyTitle;

  /// No description provided for @tourSafetyBody.
  ///
  /// In en, this message translates to:
  /// **'Share your trip with family, track each other in crowds and press SOS if you ever need help.'**
  String get tourSafetyBody;

  /// No description provided for @foodCount.
  ///
  /// In en, this message translates to:
  /// **'{count} restaurants around you'**
  String foodCount(int count);

  /// No description provided for @foodFrom.
  ///
  /// In en, this message translates to:
  /// **'Dishes from {price}'**
  String foodFrom(String price);

  /// No description provided for @foodItems.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String foodItems(int count);

  /// No description provided for @aartiFeatured.
  ///
  /// In en, this message translates to:
  /// **'Aarti of the day'**
  String get aartiFeatured;

  /// No description provided for @aartiAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get aartiAll;

  /// No description provided for @aartiListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get aartiListen;

  /// No description provided for @aartiVerseCount.
  ///
  /// In en, this message translates to:
  /// **'{count} verses'**
  String aartiVerseCount(int count);

  /// No description provided for @aartiNowSinging.
  ///
  /// In en, this message translates to:
  /// **'Now singing'**
  String get aartiNowSinging;

  /// No description provided for @tripsMore.
  ///
  /// In en, this message translates to:
  /// **'More for your yatra'**
  String get tripsMore;

  /// No description provided for @tripsDone.
  ///
  /// In en, this message translates to:
  /// **'{count} yatras completed'**
  String tripsDone(int count);

  /// No description provided for @aartiHeroSub.
  ///
  /// In en, this message translates to:
  /// **'Feel the divine vibes with sacred aartis of Shri Krishna and every deity'**
  String get aartiHeroSub;

  /// No description provided for @aartiTabAll.
  ///
  /// In en, this message translates to:
  /// **'All Aarti'**
  String get aartiTabAll;

  /// No description provided for @aartiTabFav.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get aartiTabFav;

  /// No description provided for @aartiSearch.
  ///
  /// In en, this message translates to:
  /// **'Search aarti…'**
  String get aartiSearch;

  /// No description provided for @aartiLyrics.
  ///
  /// In en, this message translates to:
  /// **'Lyrics'**
  String get aartiLyrics;

  /// No description provided for @aartiAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get aartiAudio;

  /// No description provided for @aartiNoFav.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on an aarti to save it here'**
  String get aartiNoFav;

  /// No description provided for @aartiNoResults.
  ///
  /// In en, this message translates to:
  /// **'No aarti found'**
  String get aartiNoResults;

  /// No description provided for @aartiFilterDeity.
  ///
  /// In en, this message translates to:
  /// **'Filter by deity'**
  String get aartiFilterDeity;

  /// No description provided for @tripsHeroSub.
  ///
  /// In en, this message translates to:
  /// **'Plan your next Braj Yatra'**
  String get tripsHeroSub;

  /// No description provided for @tripsTagline.
  ///
  /// In en, this message translates to:
  /// **'Travel • Explore • Devote'**
  String get tripsTagline;

  /// No description provided for @guideCallUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The voice guide is not available right now. Please try again later, or type your question in the AI Guide.'**
  String get guideCallUnavailable;

  /// No description provided for @liveTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Aarti Darshan'**
  String get liveTitle;

  /// No description provided for @liveSub.
  ///
  /// In en, this message translates to:
  /// **'Watch aarti live from Braj temples on their own YouTube channels.'**
  String get liveSub;

  /// No description provided for @liveNote.
  ///
  /// In en, this message translates to:
  /// **'Streams come from the temples\' own YouTube channels and play here in the app.'**
  String get liveNote;

  /// No description provided for @liveWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch live'**
  String get liveWatch;

  /// No description provided for @liveBadge.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get liveBadge;

  /// No description provided for @liveBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Aarti from Braj'**
  String get liveBannerTitle;

  /// No description provided for @liveBannerSub.
  ///
  /// In en, this message translates to:
  /// **'Banke Bihari · ISKCON · Chandrodaya'**
  String get liveBannerSub;

  /// No description provided for @liveTempleAction.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get liveTempleAction;

  /// No description provided for @liveOpenYoutube.
  ///
  /// In en, this message translates to:
  /// **'Open in YouTube'**
  String get liveOpenYoutube;

  /// No description provided for @livePlayerHint.
  ///
  /// In en, this message translates to:
  /// **'If the temple is not live right now the player says so; tap Open in YouTube for its recent aartis.'**
  String get livePlayerHint;

  /// No description provided for @liveMore.
  ///
  /// In en, this message translates to:
  /// **'More live darshan'**
  String get liveMore;

  /// No description provided for @liveHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Braj Live Darshan'**
  String get liveHomeTitle;

  /// No description provided for @liveBadgeChip.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get liveBadgeChip;

  /// No description provided for @liveChipAarti.
  ///
  /// In en, this message translates to:
  /// **'Aarti'**
  String get liveChipAarti;

  /// No description provided for @liveChipDarshan.
  ///
  /// In en, this message translates to:
  /// **'Darshan'**
  String get liveChipDarshan;

  /// No description provided for @liveChipKirtan.
  ///
  /// In en, this message translates to:
  /// **'Kirtan'**
  String get liveChipKirtan;

  /// No description provided for @liveChipLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get liveChipLibrary;

  /// No description provided for @liveNow.
  ///
  /// In en, this message translates to:
  /// **'Live now'**
  String get liveNow;

  /// No description provided for @liveTemples.
  ///
  /// In en, this message translates to:
  /// **'Temples streaming'**
  String get liveTemples;

  /// No description provided for @liveAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily aarti alerts'**
  String get liveAlertsTitle;

  /// No description provided for @liveAlertsSub.
  ///
  /// In en, this message translates to:
  /// **'Open a temple and turn on its aarti alert'**
  String get liveAlertsSub;

  /// No description provided for @profileSectionApp.
  ///
  /// In en, this message translates to:
  /// **'App & preferences'**
  String get profileSectionApp;

  /// No description provided for @profileSectionSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety & support'**
  String get profileSectionSafety;

  /// No description provided for @profileSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileSectionAccount;

  /// No description provided for @profileSosSub.
  ///
  /// In en, this message translates to:
  /// **'Instant help in an emergency'**
  String get profileSosSub;

  /// No description provided for @sankalpTitle.
  ///
  /// In en, this message translates to:
  /// **'Sankalp Seva'**
  String get sankalpTitle;

  /// No description provided for @sankalpTagline.
  ///
  /// In en, this message translates to:
  /// **'Your wish, offered at Giriraj Ji by a pandit with mantra jaap'**
  String get sankalpTagline;

  /// No description provided for @sankalpChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose your sankalp'**
  String get sankalpChoose;

  /// No description provided for @sankalpChooseService.
  ///
  /// In en, this message translates to:
  /// **'Where the sankalp is taken'**
  String get sankalpChooseService;

  /// No description provided for @sankalpMantraTitle.
  ///
  /// In en, this message translates to:
  /// **'Mantra and jaap'**
  String get sankalpMantraTitle;

  /// No description provided for @sankalpJapCount.
  ///
  /// In en, this message translates to:
  /// **'{count} jaap'**
  String sankalpJapCount(String count);

  /// No description provided for @sankalpByPandit.
  ///
  /// In en, this message translates to:
  /// **'By {name}'**
  String sankalpByPandit(String name);

  /// No description provided for @sankalpNoMantra.
  ///
  /// In en, this message translates to:
  /// **'Panditji chooses the mantra for this sankalp and tells you before the seva.'**
  String get sankalpNoMantra;

  /// No description provided for @sankalpDetails.
  ///
  /// In en, this message translates to:
  /// **'Booking details'**
  String get sankalpDetails;

  /// No description provided for @sankalpName.
  ///
  /// In en, this message translates to:
  /// **'Devotee\'s name *'**
  String get sankalpName;

  /// No description provided for @sankalpGotra.
  ///
  /// In en, this message translates to:
  /// **'Gotra'**
  String get sankalpGotra;

  /// No description provided for @sankalpWish.
  ///
  /// In en, this message translates to:
  /// **'Your wish (manokamna)'**
  String get sankalpWish;

  /// No description provided for @sankalpDate.
  ///
  /// In en, this message translates to:
  /// **'Puja date'**
  String get sankalpDate;

  /// No description provided for @sankalpTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get sankalpTime;

  /// No description provided for @sankalpFee.
  ///
  /// In en, this message translates to:
  /// **'Seva fee'**
  String get sankalpFee;

  /// No description provided for @sankalpContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get sankalpContinue;

  /// No description provided for @sankalpTrust.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by the temple • Secure booking'**
  String get sankalpTrust;

  /// No description provided for @sankalpNone.
  ///
  /// In en, this message translates to:
  /// **'No sankalp seva is open right now. Please check again soon.'**
  String get sankalpNone;

  /// No description provided for @sankalpPickCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a sankalp first'**
  String get sankalpPickCategory;

  /// No description provided for @sankalpPickSlot.
  ///
  /// In en, this message translates to:
  /// **'Choose a date and time'**
  String get sankalpPickSlot;

  /// No description provided for @sankalpHomeLine.
  ///
  /// In en, this message translates to:
  /// **'Giriraj Ji seva →'**
  String get sankalpHomeLine;

  /// No description provided for @sankalpNotesName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sankalpNotesName;

  /// No description provided for @abhTitle.
  ///
  /// In en, this message translates to:
  /// **'Giriraj Ji Abhishek Seva'**
  String get abhTitle;

  /// No description provided for @abhPlace.
  ///
  /// In en, this message translates to:
  /// **'Danghati Mandir · Govardhan'**
  String get abhPlace;

  /// No description provided for @abhDeity.
  ///
  /// In en, this message translates to:
  /// **'Shri Giriraj Ji Maharaj'**
  String get abhDeity;

  /// No description provided for @abhSub.
  ///
  /// In en, this message translates to:
  /// **'Offer abhishek at Danghati Mandir and seek the blessings of Shri Giriraj Ji Maharaj.'**
  String get abhSub;

  /// No description provided for @abhFrom.
  ///
  /// In en, this message translates to:
  /// **'Starting from'**
  String get abhFrom;

  /// No description provided for @abhIncluded.
  ///
  /// In en, this message translates to:
  /// **'What\'s included'**
  String get abhIncluded;

  /// No description provided for @abhGanga.
  ///
  /// In en, this message translates to:
  /// **'Ganga jal abhishek'**
  String get abhGanga;

  /// No description provided for @abhRabdi.
  ///
  /// In en, this message translates to:
  /// **'Rabdi abhishek'**
  String get abhRabdi;

  /// No description provided for @abhItar.
  ///
  /// In en, this message translates to:
  /// **'Itar samarpan'**
  String get abhItar;

  /// No description provided for @abhLive.
  ///
  /// In en, this message translates to:
  /// **'Live video darshan'**
  String get abhLive;

  /// No description provided for @abhRecording.
  ///
  /// In en, this message translates to:
  /// **'Video recording'**
  String get abhRecording;

  /// No description provided for @abhPrasad.
  ///
  /// In en, this message translates to:
  /// **'Prasad & blessings'**
  String get abhPrasad;

  /// No description provided for @abhPackage.
  ///
  /// In en, this message translates to:
  /// **'Standard Abhishek Seva'**
  String get abhPackage;

  /// No description provided for @abhPackageSub.
  ///
  /// In en, this message translates to:
  /// **'Ganga jal, rabdi, itar + live darshan & recording'**
  String get abhPackageSub;

  /// No description provided for @abhAtTemple.
  ///
  /// In en, this message translates to:
  /// **'Seva at Danghati Mandir'**
  String get abhAtTemple;

  /// No description provided for @abhSecure.
  ///
  /// In en, this message translates to:
  /// **'100% secure payment'**
  String get abhSecure;

  /// No description provided for @abhPickDate.
  ///
  /// In en, this message translates to:
  /// **'Select date & book'**
  String get abhPickDate;

  /// No description provided for @abhBook.
  ///
  /// In en, this message translates to:
  /// **'Book now'**
  String get abhBook;

  /// No description provided for @abhCard.
  ///
  /// In en, this message translates to:
  /// **'Abhishek at Danghati Mandir, live darshan'**
  String get abhCard;

  /// No description provided for @abhNone.
  ///
  /// In en, this message translates to:
  /// **'Abhishek Seva is not open right now. Please check again soon.'**
  String get abhNone;

  /// No description provided for @aiPandit.
  ///
  /// In en, this message translates to:
  /// **'AI Pandit Ji'**
  String get aiPandit;

  /// No description provided for @panditCallTitle.
  ///
  /// In en, this message translates to:
  /// **'Puja · Path · Jyotish · Palmistry'**
  String get panditCallTitle;

  /// No description provided for @panditCallHint.
  ///
  /// In en, this message translates to:
  /// **'Ask Pandit Ji about puja vidhi, path, kundli, grah dosh, palmistry or which seva suits your wish. You can interrupt any time.'**
  String get panditCallHint;

  /// No description provided for @panditCallSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Pandit Ji is speaking'**
  String get panditCallSpeaking;

  /// No description provided for @panditCallQ1.
  ///
  /// In en, this message translates to:
  /// **'Which puja for griha pravesh?'**
  String get panditCallQ1;

  /// No description provided for @panditCallQ2.
  ///
  /// In en, this message translates to:
  /// **'What does sade sati mean for me?'**
  String get panditCallQ2;

  /// No description provided for @panditCallQ3.
  ///
  /// In en, this message translates to:
  /// **'Read my heart line'**
  String get panditCallQ3;

  /// No description provided for @walletWorth.
  ///
  /// In en, this message translates to:
  /// **'Worth {amount} off at checkout'**
  String walletWorth(String amount);

  /// No description provided for @walletStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get walletStreakLabel;

  /// No description provided for @walletFriendsLabel.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get walletFriendsLabel;

  /// No description provided for @walletEarnedLabel.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get walletEarnedLabel;

  /// No description provided for @walletWays.
  ///
  /// In en, this message translates to:
  /// **'Ways to earn'**
  String get walletWays;

  /// No description provided for @walletWayCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Daily check-in'**
  String get walletWayCheckIn;

  /// No description provided for @walletWayInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite a friend'**
  String get walletWayInvite;

  /// No description provided for @walletWayWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome gift'**
  String get walletWayWelcome;

  /// No description provided for @walletBonusIn.
  ///
  /// In en, this message translates to:
  /// **'{days} more days to the +{bonus} bonus'**
  String walletBonusIn(int days, int bonus);

  /// No description provided for @walletFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get walletFilterAll;

  /// No description provided for @walletFilterIn.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get walletFilterIn;

  /// No description provided for @walletFilterOut.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get walletFilterOut;

  /// No description provided for @regStepDetails.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get regStepDetails;

  /// No description provided for @regStepVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get regStepVerify;

  /// No description provided for @regPerkCoins.
  ///
  /// In en, this message translates to:
  /// **'Welcome coins'**
  String get regPerkCoins;

  /// No description provided for @regPerkSeva.
  ///
  /// In en, this message translates to:
  /// **'Book seva & stays'**
  String get regPerkSeva;

  /// No description provided for @regPerkFamily.
  ///
  /// In en, this message translates to:
  /// **'Family safety'**
  String get regPerkFamily;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
