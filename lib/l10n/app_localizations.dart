import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_pa.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
    Locale('es'),
    Locale('gu'),
    Locale('hi'),
    Locale('kn'),
    Locale('ml'),
    Locale('mr'),
    Locale('pa'),
    Locale('ta'),
    Locale('te'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'RV Astro Vastu'**
  String get appName;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to RV Astro Vastu'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your personalized astrology journey starts here.'**
  String get welcomeSubtitle;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @languagePreference.
  ///
  /// In en, this message translates to:
  /// **'Language Preference'**
  String get languagePreference;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @birthProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Your Birth Profile'**
  String get birthProfileTitle;

  /// No description provided for @birthProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accurate birth details help us create your personalized astrology experience.'**
  String get birthProfileSubtitle;

  /// No description provided for @basicInformation.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInformation;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @enterYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterYourName;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @exactBirthTime.
  ///
  /// In en, this message translates to:
  /// **'Exact Birth Time'**
  String get exactBirthTime;

  /// No description provided for @selectTime.
  ///
  /// In en, this message translates to:
  /// **'Select time'**
  String get selectTime;

  /// No description provided for @placeOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Place of Birth'**
  String get placeOfBirth;

  /// No description provided for @searchCity.
  ///
  /// In en, this message translates to:
  /// **'Search city'**
  String get searchCity;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @kundali.
  ///
  /// In en, this message translates to:
  /// **'Kundali'**
  String get kundali;

  /// No description provided for @horoscope.
  ///
  /// In en, this message translates to:
  /// **'Horoscope'**
  String get horoscope;

  /// No description provided for @panchang.
  ///
  /// In en, this message translates to:
  /// **'Panchang'**
  String get panchang;

  /// No description provided for @dasha.
  ///
  /// In en, this message translates to:
  /// **'Dasha'**
  String get dasha;

  /// No description provided for @vastu.
  ///
  /// In en, this message translates to:
  /// **'Vastu'**
  String get vastu;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @dailyHoroscope.
  ///
  /// In en, this message translates to:
  /// **'Daily Horoscope'**
  String get dailyHoroscope;

  /// No description provided for @todaysHoroscope.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Horoscope'**
  String get todaysHoroscope;

  /// No description provided for @birthChart.
  ///
  /// In en, this message translates to:
  /// **'Birth Chart'**
  String get birthChart;

  /// No description provided for @planetaryPositions.
  ///
  /// In en, this message translates to:
  /// **'Planetary Positions'**
  String get planetaryPositions;

  /// No description provided for @currentDasha.
  ///
  /// In en, this message translates to:
  /// **'Current Dasha'**
  String get currentDasha;

  /// No description provided for @mahadasha.
  ///
  /// In en, this message translates to:
  /// **'Mahadasha'**
  String get mahadasha;

  /// No description provided for @antardasha.
  ///
  /// In en, this message translates to:
  /// **'Antardasha'**
  String get antardasha;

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

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @pleaseEnterName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get pleaseEnterName;

  /// No description provided for @pleaseSelectGender.
  ///
  /// In en, this message translates to:
  /// **'Please select gender'**
  String get pleaseSelectGender;

  /// No description provided for @pleaseSelectDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Please select date of birth'**
  String get pleaseSelectDateOfBirth;

  /// No description provided for @pleaseSelectBirthTime.
  ///
  /// In en, this message translates to:
  /// **'Please select birth time'**
  String get pleaseSelectBirthTime;

  /// No description provided for @pleaseEnterBirthLocation.
  ///
  /// In en, this message translates to:
  /// **'Please enter your place of birth'**
  String get pleaseEnterBirthLocation;

  /// No description provided for @pleaseSelectBirthLocation.
  ///
  /// In en, this message translates to:
  /// **'Please select a birth location from the suggestions'**
  String get pleaseSelectBirthLocation;

  /// No description provided for @timezone.
  ///
  /// In en, this message translates to:
  /// **'Timezone'**
  String get timezone;

  /// No description provided for @selectedBirthLocation.
  ///
  /// In en, this message translates to:
  /// **'Selected Birth Location'**
  String get selectedBirthLocation;

  /// No description provided for @searching.
  ///
  /// In en, this message translates to:
  /// **'Searching...'**
  String get searching;

  /// No description provided for @noLocationsFound.
  ///
  /// In en, this message translates to:
  /// **'No locations found'**
  String get noLocationsFound;

  /// No description provided for @rashiChart.
  ///
  /// In en, this message translates to:
  /// **'Rashi Chart'**
  String get rashiChart;

  /// No description provided for @nakshatra.
  ///
  /// In en, this message translates to:
  /// **'Nakshatra'**
  String get nakshatra;

  /// No description provided for @tithi.
  ///
  /// In en, this message translates to:
  /// **'Tithi'**
  String get tithi;

  /// No description provided for @astrology.
  ///
  /// In en, this message translates to:
  /// **'Astrology'**
  String get astrology;

  /// No description provided for @muhurta.
  ///
  /// In en, this message translates to:
  /// **'Muhurat'**
  String get muhurta;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @createBirthProfile.
  ///
  /// In en, this message translates to:
  /// **'Create Birth Profile'**
  String get createBirthProfile;

  /// No description provided for @yourBirthProfile.
  ///
  /// In en, this message translates to:
  /// **'Your Birth Profile'**
  String get yourBirthProfile;

  /// No description provided for @personalizedAstrology.
  ///
  /// In en, this message translates to:
  /// **'Your Personalized Astrology'**
  String get personalizedAstrology;

  /// No description provided for @loadingKundali.
  ///
  /// In en, this message translates to:
  /// **'Preparing your Kundali...'**
  String get loadingKundali;

  /// No description provided for @calculatingChart.
  ///
  /// In en, this message translates to:
  /// **'Calculating your birth chart...'**
  String get calculatingChart;

  /// No description provided for @noBirthProfile.
  ///
  /// In en, this message translates to:
  /// **'No birth profile found'**
  String get noBirthProfile;

  /// No description provided for @pleaseCreateBirthProfile.
  ///
  /// In en, this message translates to:
  /// **'Please create your birth profile first.'**
  String get pleaseCreateBirthProfile;

  /// No description provided for @planet.
  ///
  /// In en, this message translates to:
  /// **'Planet'**
  String get planet;

  /// No description provided for @sign.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get sign;

  /// No description provided for @house.
  ///
  /// In en, this message translates to:
  /// **'House'**
  String get house;

  /// No description provided for @degree.
  ///
  /// In en, this message translates to:
  /// **'Degree'**
  String get degree;

  /// No description provided for @ascendant.
  ///
  /// In en, this message translates to:
  /// **'Ascendant'**
  String get ascendant;

  /// No description provided for @sun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get sun;

  /// No description provided for @moon.
  ///
  /// In en, this message translates to:
  /// **'Moon'**
  String get moon;

  /// No description provided for @mars.
  ///
  /// In en, this message translates to:
  /// **'Mars'**
  String get mars;

  /// No description provided for @mercury.
  ///
  /// In en, this message translates to:
  /// **'Mercury'**
  String get mercury;

  /// No description provided for @jupiter.
  ///
  /// In en, this message translates to:
  /// **'Jupiter'**
  String get jupiter;

  /// No description provided for @venus.
  ///
  /// In en, this message translates to:
  /// **'Venus'**
  String get venus;

  /// No description provided for @saturn.
  ///
  /// In en, this message translates to:
  /// **'Saturn'**
  String get saturn;

  /// No description provided for @rahu.
  ///
  /// In en, this message translates to:
  /// **'Rahu'**
  String get rahu;

  /// No description provided for @ketu.
  ///
  /// In en, this message translates to:
  /// **'Ketu'**
  String get ketu;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @calculatingYourKundali.
  ///
  /// In en, this message translates to:
  /// **'Calculating your Kundali...'**
  String get calculatingYourKundali;

  /// No description provided for @unableToCalculateKundali.
  ///
  /// In en, this message translates to:
  /// **'Unable to calculate Kundali'**
  String get unableToCalculateKundali;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @birthProfileRequired.
  ///
  /// In en, this message translates to:
  /// **'Birth Profile Required'**
  String get birthProfileRequired;

  /// No description provided for @createBirthProfileBeforeViewingKundali.
  ///
  /// In en, this message translates to:
  /// **'Create your birth profile before viewing your Kundali.'**
  String get createBirthProfileBeforeViewingKundali;

  /// No description provided for @currentVimshottariDasha.
  ///
  /// In en, this message translates to:
  /// **'Current Vimshottari Dasha'**
  String get currentVimshottariDasha;

  /// Remaining Mahadasha at the moment of birth, as in a printed kundli.
  ///
  /// In en, this message translates to:
  /// **'Balance at birth: {planet} Mahadasha, {years} y {months} m {days} d'**
  String dashaBirthBalance(
    String planet,
    String years,
    String months,
    String days,
  );

  /// No description provided for @currentAntardasha.
  ///
  /// In en, this message translates to:
  /// **'Current Antardasha'**
  String get currentAntardasha;

  /// No description provided for @dashaTimeline.
  ///
  /// In en, this message translates to:
  /// **'Dasha Timeline'**
  String get dashaTimeline;

  /// No description provided for @elapsed.
  ///
  /// In en, this message translates to:
  /// **'Elapsed'**
  String get elapsed;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @antardashaTimeline.
  ///
  /// In en, this message translates to:
  /// **'Antardasha Timeline'**
  String get antardashaTimeline;

  /// No description provided for @pratyantardasha.
  ///
  /// In en, this message translates to:
  /// **'Pratyantardasha'**
  String get pratyantardasha;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get active;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'NOW'**
  String get now;

  /// No description provided for @birthProfile.
  ///
  /// In en, this message translates to:
  /// **'Birth Profile'**
  String get birthProfile;

  /// No description provided for @kundaliChart.
  ///
  /// In en, this message translates to:
  /// **'Kundali Chart'**
  String get kundaliChart;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @continueText.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueText;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @transits.
  ///
  /// In en, this message translates to:
  /// **'Transits'**
  String get transits;

  /// No description provided for @planetary.
  ///
  /// In en, this message translates to:
  /// **'Planetary'**
  String get planetary;

  /// No description provided for @marriage.
  ///
  /// In en, this message translates to:
  /// **'Marriage'**
  String get marriage;

  /// No description provided for @analysis.
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get analysis;

  /// No description provided for @lagna.
  ///
  /// In en, this message translates to:
  /// **'Lagna'**
  String get lagna;

  /// No description provided for @rashi.
  ///
  /// In en, this message translates to:
  /// **'Rashi'**
  String get rashi;

  /// No description provided for @viewKundali.
  ///
  /// In en, this message translates to:
  /// **'View Kundali'**
  String get viewKundali;

  /// No description provided for @viewCompleteKundali.
  ///
  /// In en, this message translates to:
  /// **'View Complete Kundali'**
  String get viewCompleteKundali;

  /// No description provided for @dailyHoroscopeComingNext.
  ///
  /// In en, this message translates to:
  /// **'Daily Horoscope coming next'**
  String get dailyHoroscopeComingNext;

  /// No description provided for @panchangComingNext.
  ///
  /// In en, this message translates to:
  /// **'Panchang coming next'**
  String get panchangComingNext;

  /// No description provided for @planetaryTransitsComingNext.
  ///
  /// In en, this message translates to:
  /// **'Planetary Transits coming next'**
  String get planetaryTransitsComingNext;

  /// No description provided for @marriageAnalysisComingNext.
  ///
  /// In en, this message translates to:
  /// **'Marriage analysis coming next'**
  String get marriageAnalysisComingNext;

  /// No description provided for @myKundali.
  ///
  /// In en, this message translates to:
  /// **'My Kundali'**
  String get myKundali;

  /// No description provided for @moonSign.
  ///
  /// In en, this message translates to:
  /// **'Moon Sign'**
  String get moonSign;

  /// No description provided for @sunSign.
  ///
  /// In en, this message translates to:
  /// **'Sun Sign'**
  String get sunSign;

  /// No description provided for @retrograde.
  ///
  /// In en, this message translates to:
  /// **'Retrograde'**
  String get retrograde;

  /// No description provided for @padaMoonIn.
  ///
  /// In en, this message translates to:
  /// **'Pada {pada} • Moon in {moonSign}'**
  String padaMoonIn(String pada, Object moonSign, String rashi);

  /// No description provided for @northIndianWholeSign.
  ///
  /// In en, this message translates to:
  /// **'North Indian • Whole Sign'**
  String get northIndianWholeSign;

  /// No description provided for @houseShort.
  ///
  /// In en, this message translates to:
  /// **'H{house}'**
  String houseShort(Object house);

  /// No description provided for @unableToContinue.
  ///
  /// In en, this message translates to:
  /// **'Unable to continue: {error}'**
  String unableToContinue(Object error);

  /// No description provided for @rvAstroVastu.
  ///
  /// In en, this message translates to:
  /// **'RV Astro Vastu'**
  String get rvAstroVastu;

  /// No description provided for @yourAstrologyDashboard.
  ///
  /// In en, this message translates to:
  /// **'Your Astrology Dashboard'**
  String get yourAstrologyDashboard;

  /// No description provided for @yourPersonalizedCosmicJourney.
  ///
  /// In en, this message translates to:
  /// **'Your personalized cosmic journey'**
  String get yourPersonalizedCosmicJourney;

  /// No description provided for @viewYourBirthChart.
  ///
  /// In en, this message translates to:
  /// **'View your birth chart, planets, houses, Nakshatra and Dasha'**
  String get viewYourBirthChart;

  /// No description provided for @yourKundaliSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Your Kundali Snapshot'**
  String get yourKundaliSnapshot;

  /// No description provided for @vedicKundali.
  ///
  /// In en, this message translates to:
  /// **'Vedic Kundali'**
  String get vedicKundali;

  /// No description provided for @yourPersonalizedBirthChart.
  ///
  /// In en, this message translates to:
  /// **'Your personalized birth chart'**
  String get yourPersonalizedBirthChart;

  /// No description provided for @birthNakshatra.
  ///
  /// In en, this message translates to:
  /// **'Birth Nakshatra'**
  String get birthNakshatra;

  /// No description provided for @moonIn.
  ///
  /// In en, this message translates to:
  /// **'Moon in'**
  String get moonIn;

  /// No description provided for @astrologyHighlights.
  ///
  /// In en, this message translates to:
  /// **'Astrology Highlights'**
  String get astrologyHighlights;

  /// No description provided for @comingNext.
  ///
  /// In en, this message translates to:
  /// **'Coming Next'**
  String get comingNext;

  /// No description provided for @navamsaD9.
  ///
  /// In en, this message translates to:
  /// **'Navamsa D9'**
  String get navamsaD9;

  /// No description provided for @detailedDivisionalChart.
  ///
  /// In en, this message translates to:
  /// **'Detailed divisional chart'**
  String get detailedDivisionalChart;

  /// No description provided for @vimshottariDasha.
  ///
  /// In en, this message translates to:
  /// **'Vimshottari Dasha'**
  String get vimshottariDasha;

  /// No description provided for @mahadashaAndAntardashaTimeline.
  ///
  /// In en, this message translates to:
  /// **'Mahadasha and Antardasha timeline'**
  String get mahadashaAndAntardashaTimeline;

  /// No description provided for @yogasAndDoshas.
  ///
  /// In en, this message translates to:
  /// **'Yogas & Doshas'**
  String get yogasAndDoshas;

  /// No description provided for @importantCombinationsInChart.
  ///
  /// In en, this message translates to:
  /// **'Important combinations in your chart'**
  String get importantCombinationsInChart;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'RV Astro Vastu'**
  String get appTitle;

  /// No description provided for @astrologyDashboard.
  ///
  /// In en, this message translates to:
  /// **'Your Astrology Dashboard'**
  String get astrologyDashboard;

  /// No description provided for @personalizedCosmicJourney.
  ///
  /// In en, this message translates to:
  /// **'Your personalized cosmic journey'**
  String get personalizedCosmicJourney;

  /// No description provided for @viewBirthChartDescription.
  ///
  /// In en, this message translates to:
  /// **'View your birth chart, planets, houses, Nakshatra and Dasha'**
  String get viewBirthChartDescription;

  /// No description provided for @kundaliSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Your Kundali Snapshot'**
  String get kundaliSnapshot;

  /// No description provided for @personalizedBirthChart.
  ///
  /// In en, this message translates to:
  /// **'Your personalized birth chart'**
  String get personalizedBirthChart;

  /// No description provided for @mahadashaAntardashaTimeline.
  ///
  /// In en, this message translates to:
  /// **'Mahadasha and Antardasha timeline'**
  String get mahadashaAntardashaTimeline;

  /// No description provided for @yogasDoshas.
  ///
  /// In en, this message translates to:
  /// **'Yogas & Doshas'**
  String get yogasDoshas;

  /// No description provided for @importantCombinations.
  ///
  /// In en, this message translates to:
  /// **'Important combinations in your chart'**
  String get importantCombinations;

  /// No description provided for @editBirthProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Birth Profile'**
  String get editBirthProfile;

  /// No description provided for @aries.
  ///
  /// In en, this message translates to:
  /// **'Aries'**
  String get aries;

  /// No description provided for @taurus.
  ///
  /// In en, this message translates to:
  /// **'Taurus'**
  String get taurus;

  /// No description provided for @gemini.
  ///
  /// In en, this message translates to:
  /// **'Gemini'**
  String get gemini;

  /// No description provided for @cancer.
  ///
  /// In en, this message translates to:
  /// **'Cancer'**
  String get cancer;

  /// No description provided for @leo.
  ///
  /// In en, this message translates to:
  /// **'Leo'**
  String get leo;

  /// No description provided for @virgo.
  ///
  /// In en, this message translates to:
  /// **'Virgo'**
  String get virgo;

  /// No description provided for @libra.
  ///
  /// In en, this message translates to:
  /// **'Libra'**
  String get libra;

  /// No description provided for @scorpio.
  ///
  /// In en, this message translates to:
  /// **'Scorpio'**
  String get scorpio;

  /// No description provided for @sagittarius.
  ///
  /// In en, this message translates to:
  /// **'Sagittarius'**
  String get sagittarius;

  /// No description provided for @capricorn.
  ///
  /// In en, this message translates to:
  /// **'Capricorn'**
  String get capricorn;

  /// No description provided for @aquarius.
  ///
  /// In en, this message translates to:
  /// **'Aquarius'**
  String get aquarius;

  /// No description provided for @pisces.
  ///
  /// In en, this message translates to:
  /// **'Pisces'**
  String get pisces;

  /// No description provided for @ashwini.
  ///
  /// In en, this message translates to:
  /// **'Ashwini'**
  String get ashwini;

  /// No description provided for @bharani.
  ///
  /// In en, this message translates to:
  /// **'Bharani'**
  String get bharani;

  /// No description provided for @krittika.
  ///
  /// In en, this message translates to:
  /// **'Krittika'**
  String get krittika;

  /// No description provided for @rohini.
  ///
  /// In en, this message translates to:
  /// **'Rohini'**
  String get rohini;

  /// No description provided for @mrigashira.
  ///
  /// In en, this message translates to:
  /// **'Mrigashira'**
  String get mrigashira;

  /// No description provided for @ardra.
  ///
  /// In en, this message translates to:
  /// **'Ardra'**
  String get ardra;

  /// No description provided for @punarvasu.
  ///
  /// In en, this message translates to:
  /// **'Punarvasu'**
  String get punarvasu;

  /// No description provided for @pushya.
  ///
  /// In en, this message translates to:
  /// **'Pushya'**
  String get pushya;

  /// No description provided for @ashlesha.
  ///
  /// In en, this message translates to:
  /// **'Ashlesha'**
  String get ashlesha;

  /// No description provided for @magha.
  ///
  /// In en, this message translates to:
  /// **'Magha'**
  String get magha;

  /// No description provided for @purvaPhalguni.
  ///
  /// In en, this message translates to:
  /// **'Purva Phalguni'**
  String get purvaPhalguni;

  /// No description provided for @uttaraPhalguni.
  ///
  /// In en, this message translates to:
  /// **'Uttara Phalguni'**
  String get uttaraPhalguni;

  /// No description provided for @hasta.
  ///
  /// In en, this message translates to:
  /// **'Hasta'**
  String get hasta;

  /// No description provided for @chitra.
  ///
  /// In en, this message translates to:
  /// **'Chitra'**
  String get chitra;

  /// No description provided for @swati.
  ///
  /// In en, this message translates to:
  /// **'Swati'**
  String get swati;

  /// No description provided for @vishakha.
  ///
  /// In en, this message translates to:
  /// **'Vishakha'**
  String get vishakha;

  /// No description provided for @anuradha.
  ///
  /// In en, this message translates to:
  /// **'Anuradha'**
  String get anuradha;

  /// No description provided for @jyeshtha.
  ///
  /// In en, this message translates to:
  /// **'Jyeshtha'**
  String get jyeshtha;

  /// No description provided for @mula.
  ///
  /// In en, this message translates to:
  /// **'Mula'**
  String get mula;

  /// No description provided for @purvaAshadha.
  ///
  /// In en, this message translates to:
  /// **'Purva Ashadha'**
  String get purvaAshadha;

  /// No description provided for @uttaraAshadha.
  ///
  /// In en, this message translates to:
  /// **'Uttara Ashadha'**
  String get uttaraAshadha;

  /// No description provided for @shravana.
  ///
  /// In en, this message translates to:
  /// **'Shravana'**
  String get shravana;

  /// No description provided for @dhanishta.
  ///
  /// In en, this message translates to:
  /// **'Dhanishta'**
  String get dhanishta;

  /// No description provided for @shatabhisha.
  ///
  /// In en, this message translates to:
  /// **'Shatabhisha'**
  String get shatabhisha;

  /// No description provided for @purvaBhadrapada.
  ///
  /// In en, this message translates to:
  /// **'Purva Bhadrapada'**
  String get purvaBhadrapada;

  /// No description provided for @uttaraBhadrapada.
  ///
  /// In en, this message translates to:
  /// **'Uttara Bhadrapada'**
  String get uttaraBhadrapada;

  /// No description provided for @revati.
  ///
  /// In en, this message translates to:
  /// **'Revati'**
  String get revati;

  /// No description provided for @pada.
  ///
  /// In en, this message translates to:
  /// **'Pada'**
  String get pada;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get homeGreetingEvening;

  /// No description provided for @homeGreetingNight.
  ///
  /// In en, this message translates to:
  /// **'Good Night'**
  String get homeGreetingNight;

  /// No description provided for @homeCosmicSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Cosmic Snapshot'**
  String get homeCosmicSnapshot;

  /// No description provided for @homeCosmicSnapshotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your personal celestial overview'**
  String get homeCosmicSnapshotSubtitle;

  /// No description provided for @homeCurrentDasha.
  ///
  /// In en, this message translates to:
  /// **'CURRENT DASHA'**
  String get homeCurrentDasha;

  /// No description provided for @homeCalculatingPlanetaryPeriod.
  ///
  /// In en, this message translates to:
  /// **'Calculating your planetary period…'**
  String get homeCalculatingPlanetaryPeriod;

  /// No description provided for @homeAntardasha.
  ///
  /// In en, this message translates to:
  /// **'Antardasha: {planet}'**
  String homeAntardasha(Object planet);

  /// No description provided for @homeTodaysPanchang.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Panchang'**
  String get homeTodaysPanchang;

  /// No description provided for @homePanchangTimezone.
  ///
  /// In en, this message translates to:
  /// **'Panchang calculated for your current location.'**
  String get homePanchangTimezone;

  /// No description provided for @homeUnableToDetermineLocation.
  ///
  /// In en, this message translates to:
  /// **'Unable to determine current location.'**
  String get homeUnableToDetermineLocation;

  /// No description provided for @homeEnableLocationAccess.
  ///
  /// In en, this message translates to:
  /// **'Enable location access and try again.'**
  String get homeEnableLocationAccess;

  /// No description provided for @homeUseCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use Current Location'**
  String get homeUseCurrentLocation;

  /// No description provided for @homeCurrentLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Current location is unavailable.'**
  String get homeCurrentLocationUnavailable;

  /// No description provided for @homeUnableToCalculatePanchang.
  ///
  /// In en, this message translates to:
  /// **'Unable to calculate Panchang.'**
  String get homeUnableToCalculatePanchang;

  /// No description provided for @homeMoonrise.
  ///
  /// In en, this message translates to:
  /// **'Moonrise'**
  String get homeMoonrise;

  /// No description provided for @homeViewTimings.
  ///
  /// In en, this message translates to:
  /// **'View timings'**
  String get homeViewTimings;

  /// No description provided for @homeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeToday;

  /// No description provided for @homeDailyHoroscope.
  ///
  /// In en, this message translates to:
  /// **'Your Daily Horoscope'**
  String get homeDailyHoroscope;

  /// No description provided for @homeDailyHoroscopeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Personalized guidance from your chart'**
  String get homeDailyHoroscopeSubtitle;

  /// No description provided for @homeCareer.
  ///
  /// In en, this message translates to:
  /// **'Career'**
  String get homeCareer;

  /// No description provided for @homeCareerGuidance.
  ///
  /// In en, this message translates to:
  /// **'Focus on priorities, communication and steady execution today.'**
  String get homeCareerGuidance;

  /// No description provided for @homeFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get homeFinance;

  /// No description provided for @homeFinanceGuidance.
  ///
  /// In en, this message translates to:
  /// **'Review important financial decisions carefully and avoid unnecessary impulsive choices.'**
  String get homeFinanceGuidance;

  /// No description provided for @homeRelationships.
  ///
  /// In en, this message translates to:
  /// **'Relationships'**
  String get homeRelationships;

  /// No description provided for @homeRelationshipsGuidance.
  ///
  /// In en, this message translates to:
  /// **'Patience and clear communication can create better understanding today.'**
  String get homeRelationshipsGuidance;

  /// No description provided for @homeDashaInsight.
  ///
  /// In en, this message translates to:
  /// **'Dasha Insight'**
  String get homeDashaInsight;

  /// No description provided for @homeDashaInsightDescription.
  ///
  /// In en, this message translates to:
  /// **'Your current planetary period will appear here.'**
  String get homeDashaInsightDescription;

  /// No description provided for @homeDashaInsightDescriptionWithPlanet.
  ///
  /// In en, this message translates to:
  /// **'Your current planetary period is {planet}. Tap to explore the complete Dasha timeline.'**
  String homeDashaInsightDescriptionWithPlanet(Object planet);

  /// No description provided for @homeTransitInsight.
  ///
  /// In en, this message translates to:
  /// **'Transit Insight'**
  String get homeTransitInsight;

  /// No description provided for @homeTransitInsightDescription.
  ///
  /// In en, this message translates to:
  /// **'See how current planetary movements interact with your birth chart.'**
  String get homeTransitInsightDescription;

  /// No description provided for @homeVastuTipOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Vastu Tip of the Day'**
  String get homeVastuTipOfTheDay;

  /// No description provided for @homeVastuTipDescription.
  ///
  /// In en, this message translates to:
  /// **'Keep the entrance area clean, welcoming and free from unnecessary clutter.'**
  String get homeVastuTipDescription;

  /// No description provided for @homeMyKundali.
  ///
  /// In en, this message translates to:
  /// **'My Kundali'**
  String get homeMyKundali;

  /// No description provided for @homeBirthProfile.
  ///
  /// In en, this message translates to:
  /// **'Birth Profile'**
  String get homeBirthProfile;

  /// No description provided for @homeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get homeLanguage;

  /// No description provided for @homeEditBirthProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit birth profile'**
  String get homeEditBirthProfile;

  /// No description provided for @homeUnableToCalculateKundali.
  ///
  /// In en, this message translates to:
  /// **'Unable to calculate your Kundali'**
  String get homeUnableToCalculateKundali;

  /// No description provided for @homePleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get homePleaseTryAgain;

  /// No description provided for @homeRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get homeRetry;

  /// No description provided for @homeCompleteBirthProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete your Birth Profile'**
  String get homeCompleteBirthProfile;

  /// No description provided for @homeBirthProfileDescription.
  ///
  /// In en, this message translates to:
  /// **'Add your birth details to unlock your personalized cosmic dashboard.'**
  String get homeBirthProfileDescription;

  /// No description provided for @homeSetUpProfile.
  ///
  /// In en, this message translates to:
  /// **'Set Up Profile'**
  String get homeSetUpProfile;

  /// No description provided for @homeYourCosmicJourney.
  ///
  /// In en, this message translates to:
  /// **'Your Cosmic Journey'**
  String get homeYourCosmicJourney;

  /// No description provided for @homeRashi.
  ///
  /// In en, this message translates to:
  /// **'Rashi'**
  String get homeRashi;

  /// No description provided for @homeNakshatra.
  ///
  /// In en, this message translates to:
  /// **'Nakshatra'**
  String get homeNakshatra;

  /// No description provided for @homeLagna.
  ///
  /// In en, this message translates to:
  /// **'Lagna'**
  String get homeLagna;

  /// No description provided for @homeMuhurat.
  ///
  /// In en, this message translates to:
  /// **'Muhurat'**
  String get homeMuhurat;

  /// No description provided for @homeAuspicious.
  ///
  /// In en, this message translates to:
  /// **'Auspicious'**
  String get homeAuspicious;

  /// No description provided for @homeRahuKaal.
  ///
  /// In en, this message translates to:
  /// **'Rahu Kaal'**
  String get homeRahuKaal;

  /// No description provided for @homeAvoidImportantWork.
  ///
  /// In en, this message translates to:
  /// **'Avoid important work'**
  String get homeAvoidImportantWork;

  /// No description provided for @homeYourDay.
  ///
  /// In en, this message translates to:
  /// **'Your Day'**
  String get homeYourDay;

  /// No description provided for @homeViewDasha.
  ///
  /// In en, this message translates to:
  /// **'View Dasha'**
  String get homeViewDasha;

  /// No description provided for @homeViewTransits.
  ///
  /// In en, this message translates to:
  /// **'View Transits'**
  String get homeViewTransits;

  /// No description provided for @homeExploreVastu.
  ///
  /// In en, this message translates to:
  /// **'Explore Vastu'**
  String get homeExploreVastu;

  /// No description provided for @homePersonalizedPlanetaryAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Personalized planetary analysis'**
  String get homePersonalizedPlanetaryAnalysis;

  /// No description provided for @homeDailyVastuGuidance.
  ///
  /// In en, this message translates to:
  /// **'Daily Vastu guidance'**
  String get homeDailyVastuGuidance;

  /// No description provided for @homeDashaInsightDescriptionDashboard.
  ///
  /// In en, this message translates to:
  /// **'Your current planetary period and its influence on today.'**
  String get homeDashaInsightDescriptionDashboard;

  /// No description provided for @homeTransitInsightDescriptionDashboard.
  ///
  /// In en, this message translates to:
  /// **'Discover planetary movements influencing your chart.'**
  String get homeTransitInsightDescriptionDashboard;

  /// No description provided for @homeVastuTipDescriptionDashboard.
  ///
  /// In en, this message translates to:
  /// **'One practical Vastu action for your home or workspace.'**
  String get homeVastuTipDescriptionDashboard;

  /// No description provided for @homePersonalizedGuidanceComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Personalized guidance coming soon.'**
  String get homePersonalizedGuidanceComingSoon;

  /// No description provided for @homeTodaysGuidance.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S GUIDANCE'**
  String get homeTodaysGuidance;

  /// No description provided for @homeTithi.
  ///
  /// In en, this message translates to:
  /// **'Tithi'**
  String get homeTithi;

  /// No description provided for @homeYoga.
  ///
  /// In en, this message translates to:
  /// **'Yoga'**
  String get homeYoga;

  /// No description provided for @homeSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get homeSunrise;

  /// No description provided for @homeSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get homeSunset;

  /// No description provided for @homeWeekdayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get homeWeekdayMonday;

  /// No description provided for @homeWeekdayTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get homeWeekdayTuesday;

  /// No description provided for @homeWeekdayWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get homeWeekdayWednesday;

  /// No description provided for @homeWeekdayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get homeWeekdayThursday;

  /// No description provided for @homeWeekdayFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get homeWeekdayFriday;

  /// No description provided for @homeWeekdaySaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get homeWeekdaySaturday;

  /// No description provided for @homeWeekdaySunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get homeWeekdaySunday;

  /// No description provided for @homeMonthJanuary.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get homeMonthJanuary;

  /// No description provided for @homeMonthFebruary.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get homeMonthFebruary;

  /// No description provided for @homeMonthMarch.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get homeMonthMarch;

  /// No description provided for @homeMonthApril.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get homeMonthApril;

  /// No description provided for @homeMonthMay.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get homeMonthMay;

  /// No description provided for @homeMonthJune.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get homeMonthJune;

  /// No description provided for @homeMonthJuly.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get homeMonthJuly;

  /// No description provided for @homeMonthAugust.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get homeMonthAugust;

  /// No description provided for @homeMonthSeptember.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get homeMonthSeptember;

  /// No description provided for @homeMonthOctober.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get homeMonthOctober;

  /// No description provided for @homeMonthNovember.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get homeMonthNovember;

  /// No description provided for @homeMonthDecember.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get homeMonthDecember;

  /// No description provided for @shukla.
  ///
  /// In en, this message translates to:
  /// **'Shukla'**
  String get shukla;

  /// No description provided for @krishna.
  ///
  /// In en, this message translates to:
  /// **'Krishna'**
  String get krishna;

  /// No description provided for @pratipada.
  ///
  /// In en, this message translates to:
  /// **'Pratipada'**
  String get pratipada;

  /// No description provided for @dwitiya.
  ///
  /// In en, this message translates to:
  /// **'Dwitiya'**
  String get dwitiya;

  /// No description provided for @tritiya.
  ///
  /// In en, this message translates to:
  /// **'Tritiya'**
  String get tritiya;

  /// No description provided for @chaturthi.
  ///
  /// In en, this message translates to:
  /// **'Chaturthi'**
  String get chaturthi;

  /// No description provided for @panchami.
  ///
  /// In en, this message translates to:
  /// **'Panchami'**
  String get panchami;

  /// No description provided for @shashthi.
  ///
  /// In en, this message translates to:
  /// **'Shashthi'**
  String get shashthi;

  /// No description provided for @saptami.
  ///
  /// In en, this message translates to:
  /// **'Saptami'**
  String get saptami;

  /// No description provided for @ashtami.
  ///
  /// In en, this message translates to:
  /// **'Ashtami'**
  String get ashtami;

  /// No description provided for @navami.
  ///
  /// In en, this message translates to:
  /// **'Navami'**
  String get navami;

  /// No description provided for @dashami.
  ///
  /// In en, this message translates to:
  /// **'Dashami'**
  String get dashami;

  /// No description provided for @ekadashi.
  ///
  /// In en, this message translates to:
  /// **'Ekadashi'**
  String get ekadashi;

  /// No description provided for @dwadashi.
  ///
  /// In en, this message translates to:
  /// **'Dwadashi'**
  String get dwadashi;

  /// No description provided for @trayodashi.
  ///
  /// In en, this message translates to:
  /// **'Trayodashi'**
  String get trayodashi;

  /// No description provided for @chaturdashi.
  ///
  /// In en, this message translates to:
  /// **'Chaturdashi'**
  String get chaturdashi;

  /// No description provided for @purnima.
  ///
  /// In en, this message translates to:
  /// **'Purnima'**
  String get purnima;

  /// No description provided for @amavasya.
  ///
  /// In en, this message translates to:
  /// **'Amavasya'**
  String get amavasya;

  /// No description provided for @muhurat.
  ///
  /// In en, this message translates to:
  /// **'Muhurat'**
  String get muhurat;

  /// No description provided for @auspicious.
  ///
  /// In en, this message translates to:
  /// **'Auspicious'**
  String get auspicious;

  /// No description provided for @career.
  ///
  /// In en, this message translates to:
  /// **'Career'**
  String get career;

  /// No description provided for @finance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get finance;

  /// No description provided for @relationships.
  ///
  /// In en, this message translates to:
  /// **'Relationships'**
  String get relationships;

  /// No description provided for @yoga.
  ///
  /// In en, this message translates to:
  /// **'Yoga'**
  String get yoga;

  /// No description provided for @sunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get sunrise;

  /// No description provided for @sunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get sunset;

  /// No description provided for @tithiNameKrishnaDwitiya.
  ///
  /// In en, this message translates to:
  /// **'Krishna Dwitiya'**
  String get tithiNameKrishnaDwitiya;

  /// No description provided for @nakshatraNamePurvaBhadrapada.
  ///
  /// In en, this message translates to:
  /// **'Purva Bhadrapada'**
  String get nakshatraNamePurvaBhadrapada;

  /// Localized Panchang Tithi name selected from the canonical calculation value.
  ///
  /// In en, this message translates to:
  /// **'{value, select, Shukla_Pratipada{Shukla Pratipada} Shukla_Dwitiya{Shukla Dwitiya} Shukla_Tritiya{Shukla Tritiya} Shukla_Chaturthi{Shukla Chaturthi} Shukla_Panchami{Shukla Panchami} Shukla_Shashthi{Shukla Shashthi} Shukla_Saptami{Shukla Saptami} Shukla_Ashtami{Shukla Ashtami} Shukla_Navami{Shukla Navami} Shukla_Dashami{Shukla Dashami} Shukla_Ekadashi{Shukla Ekadashi} Shukla_Dwadashi{Shukla Dwadashi} Shukla_Trayodashi{Shukla Trayodashi} Shukla_Chaturdashi{Shukla Chaturdashi} Purnima{Purnima} Krishna_Pratipada{Krishna Pratipada} Krishna_Dwitiya{Krishna Dwitiya} Krishna_Tritiya{Krishna Tritiya} Krishna_Chaturthi{Krishna Chaturthi} Krishna_Panchami{Krishna Panchami} Krishna_Shashthi{Krishna Shashthi} Krishna_Saptami{Krishna Saptami} Krishna_Ashtami{Krishna Ashtami} Krishna_Navami{Krishna Navami} Krishna_Dashami{Krishna Dashami} Krishna_Ekadashi{Krishna Ekadashi} Krishna_Dwadashi{Krishna Dwadashi} Krishna_Trayodashi{Krishna Trayodashi} Krishna_Chaturdashi{Krishna Chaturdashi} Amavasya{Amavasya} other{{value}}}'**
  String tithiName(String value);

  /// Localized Panchang Nakshatra name selected from the canonical calculation value.
  ///
  /// In en, this message translates to:
  /// **'{value, select, Ashwini{Ashwini} Bharani{Bharani} Krittika{Krittika} Rohini{Rohini} Mrigashira{Mrigashira} Ardra{Ardra} Punarvasu{Punarvasu} Pushya{Pushya} Ashlesha{Ashlesha} Magha{Magha} Purva_Phalguni{Purva Phalguni} Uttara_Phalguni{Uttara Phalguni} Hasta{Hasta} Chitra{Chitra} Swati{Swati} Vishakha{Vishakha} Anuradha{Anuradha} Jyeshtha{Jyeshtha} Mula{Mula} Purva_Ashadha{Purva Ashadha} Uttara_Ashadha{Uttara Ashadha} Shravana{Shravana} Dhanishtha{Dhanishtha} Shatabhisha{Shatabhisha} Purva_Bhadrapada{Purva Bhadrapada} Uttara_Bhadrapada{Uttara Bhadrapada} Revati{Revati} other{{value}}}'**
  String nakshatraName(String value);

  /// Localized Panchang Yoga name selected from the canonical calculation value.
  ///
  /// In en, this message translates to:
  /// **'{value, select, Vishkambha{Vishkambha} Priti{Priti} Ayushman{Ayushman} Saubhagya{Saubhagya} Shobhana{Shobhana} Atiganda{Atiganda} Sukarma{Sukarma} Dhriti{Dhriti} Shula{Shula} Ganda{Ganda} Vriddhi{Vriddhi} Dhruva{Dhruva} Vyaghata{Vyaghata} Harshana{Harshana} Vajra{Vajra} Siddhi{Siddhi} Vyatipata{Vyatipata} Variyana{Variyana} Parigha{Parigha} Shiva{Shiva} Siddha{Siddha} Sadhya{Sadhya} Shubha{Shubha} Shukla{Shukla} Brahma{Brahma} Indra{Indra} Vaidhriti{Vaidhriti} other{{value}}}'**
  String yogaName(String value);

  /// No description provided for @horoscopeCareer.
  ///
  /// In en, this message translates to:
  /// **'{variant, select, mercury{Career favors communication, analysis and focused execution. Use your Mercury influence to organize priorities and turn ideas into measurable progress.} jupiter{Professional growth is supported through learning, guidance and long-term decisions. Stay open to opportunities that expand your responsibilities or expertise.} saturn{Steady effort is more valuable than quick results today. Take responsibility for important tasks and build progress through disciplined execution.} retrograde{Review ongoing work before pushing ahead. A thoughtful second look at communication, commitments and unfinished tasks can prevent avoidable delays.} other{Focus on clear priorities and consistent execution. Your {mahadasha}–{antardasha} period favors deliberate decisions rather than unnecessary distractions.}}'**
  String horoscopeCareer(String variant, Object mahadasha, Object antardasha);

  /// No description provided for @horoscopeFinance.
  ///
  /// In en, this message translates to:
  /// **'{variant, select, jupiter{Financial prospects benefit from practical planning and long-term thinking. Review opportunities carefully before committing funds.} venus{Financial decisions can benefit from balance and moderation. Prioritize useful purchases and avoid spending simply for short-term comfort.} saturn{Financial discipline is especially important. Review budgets, recurring expenses and commitments before making new decisions.} other{Keep financial decisions measured and practical. The {mahadasha}–{antardasha} period favors reviewing priorities and avoiding unnecessary risk.}}'**
  String horoscopeFinance(String variant, Object mahadasha, Object antardasha);

  /// No description provided for @horoscopeRelationships.
  ///
  /// In en, this message translates to:
  /// **'{variant, select, venus{Warmth and openness can strengthen relationships today. Make time for meaningful conversation and allow appreciation to be expressed clearly.} moon{Emotional connection and a supportive home environment are important today. Gentle communication can create greater understanding with loved ones.} other{Patience and clear communication can improve relationships. Your {nakshatra} influence suggests paying attention to emotional signals rather than reacting too quickly.}}'**
  String horoscopeRelationships(String variant, Object nakshatra);

  /// No description provided for @homeVastuFocusArea.
  ///
  /// In en, this message translates to:
  /// **'Focus area'**
  String get homeVastuFocusArea;

  /// No description provided for @homeVastuTodayAction.
  ///
  /// In en, this message translates to:
  /// **'Today\'s action'**
  String get homeVastuTodayAction;

  /// No description provided for @vastuEntranceAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Entrance Analysis'**
  String get vastuEntranceAnalysis;

  /// No description provided for @vastuSelectEntrance.
  ///
  /// In en, this message translates to:
  /// **'Select entrance segment'**
  String get vastuSelectEntrance;

  /// No description provided for @vastuEntrancePada.
  ///
  /// In en, this message translates to:
  /// **'Entrance pada'**
  String get vastuEntrancePada;

  /// No description provided for @vastuAssessment.
  ///
  /// In en, this message translates to:
  /// **'Assessment'**
  String get vastuAssessment;

  /// No description provided for @vastuFavorable.
  ///
  /// In en, this message translates to:
  /// **'Favorable'**
  String get vastuFavorable;

  /// No description provided for @vastuTraditionalAssessment.
  ///
  /// In en, this message translates to:
  /// **'Traditional assessment'**
  String get vastuTraditionalAssessment;

  /// No description provided for @vastuW4.
  ///
  /// In en, this message translates to:
  /// **'W4'**
  String get vastuW4;

  /// No description provided for @vastuW5.
  ///
  /// In en, this message translates to:
  /// **'W5'**
  String get vastuW5;

  /// No description provided for @vastuPushpadanta.
  ///
  /// In en, this message translates to:
  /// **'Pushpadanta'**
  String get vastuPushpadanta;

  /// No description provided for @vastuVaruna.
  ///
  /// In en, this message translates to:
  /// **'Varuna'**
  String get vastuVaruna;

  /// No description provided for @vastuW4Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally favorable west entrance associated with prosperity, stability and positive growth.'**
  String get vastuW4Summary;

  /// No description provided for @vastuW5Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally favorable west entrance associated with stability, gains and broader opportunities.'**
  String get vastuW5Summary;

  /// No description provided for @vastuNoSupportedEntrySegments.
  ///
  /// In en, this message translates to:
  /// **'No supported entrance segments are available yet.'**
  String get vastuNoSupportedEntrySegments;

  /// No description provided for @vastuNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get vastuNeutral;

  /// No description provided for @vastuChallenging.
  ///
  /// In en, this message translates to:
  /// **'Challenging'**
  String get vastuChallenging;

  /// No description provided for @vastuEntranceDirection.
  ///
  /// In en, this message translates to:
  /// **'Entrance direction'**
  String get vastuEntranceDirection;

  /// No description provided for @vastuEntrancePosition.
  ///
  /// In en, this message translates to:
  /// **'Entrance position'**
  String get vastuEntrancePosition;

  /// No description provided for @vastuPositionStart.
  ///
  /// In en, this message translates to:
  /// **'Start of wall'**
  String get vastuPositionStart;

  /// No description provided for @vastuPositionEnd.
  ///
  /// In en, this message translates to:
  /// **'End of wall'**
  String get vastuPositionEnd;

  /// No description provided for @vastuCalculatedPada.
  ///
  /// In en, this message translates to:
  /// **'Calculated entrance pada'**
  String get vastuCalculatedPada;

  /// No description provided for @vastuAssessmentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Assessment not available yet for this entrance pada.'**
  String get vastuAssessmentUnavailable;

  /// No description provided for @vastuSelectDirection.
  ///
  /// In en, this message translates to:
  /// **'Select direction'**
  String get vastuSelectDirection;

  /// No description provided for @vastuNorth.
  ///
  /// In en, this message translates to:
  /// **'North'**
  String get vastuNorth;

  /// No description provided for @vastuEast.
  ///
  /// In en, this message translates to:
  /// **'East'**
  String get vastuEast;

  /// No description provided for @vastuSouth.
  ///
  /// In en, this message translates to:
  /// **'South'**
  String get vastuSouth;

  /// No description provided for @vastuWest.
  ///
  /// In en, this message translates to:
  /// **'West'**
  String get vastuWest;

  /// No description provided for @vastuRoga.
  ///
  /// In en, this message translates to:
  /// **'Roga'**
  String get vastuRoga;

  /// No description provided for @vastuNaga.
  ///
  /// In en, this message translates to:
  /// **'Naga'**
  String get vastuNaga;

  /// No description provided for @vastuMukhya.
  ///
  /// In en, this message translates to:
  /// **'Mukhya'**
  String get vastuMukhya;

  /// No description provided for @vastuBhallata.
  ///
  /// In en, this message translates to:
  /// **'Bhallata'**
  String get vastuBhallata;

  /// No description provided for @vastuSoma.
  ///
  /// In en, this message translates to:
  /// **'Soma'**
  String get vastuSoma;

  /// No description provided for @vastuBhujaga.
  ///
  /// In en, this message translates to:
  /// **'Bhujaga'**
  String get vastuBhujaga;

  /// No description provided for @vastuAditi.
  ///
  /// In en, this message translates to:
  /// **'Aditi'**
  String get vastuAditi;

  /// No description provided for @vastuDiti.
  ///
  /// In en, this message translates to:
  /// **'Diti'**
  String get vastuDiti;

  /// No description provided for @vastuShikhi.
  ///
  /// In en, this message translates to:
  /// **'Shikhi'**
  String get vastuShikhi;

  /// No description provided for @vastuParjanya.
  ///
  /// In en, this message translates to:
  /// **'Parjanya'**
  String get vastuParjanya;

  /// No description provided for @vastuJayanta.
  ///
  /// In en, this message translates to:
  /// **'Jayanta'**
  String get vastuJayanta;

  /// No description provided for @vastuIndra.
  ///
  /// In en, this message translates to:
  /// **'Indra'**
  String get vastuIndra;

  /// No description provided for @vastuSurya.
  ///
  /// In en, this message translates to:
  /// **'Surya'**
  String get vastuSurya;

  /// No description provided for @vastuSatya.
  ///
  /// In en, this message translates to:
  /// **'Satya'**
  String get vastuSatya;

  /// No description provided for @vastuBhrisha.
  ///
  /// In en, this message translates to:
  /// **'Bhrisha'**
  String get vastuBhrisha;

  /// No description provided for @vastuAkasha.
  ///
  /// In en, this message translates to:
  /// **'Akasha'**
  String get vastuAkasha;

  /// No description provided for @vastuAnila.
  ///
  /// In en, this message translates to:
  /// **'Anila'**
  String get vastuAnila;

  /// No description provided for @vastuPusha.
  ///
  /// In en, this message translates to:
  /// **'Pusha'**
  String get vastuPusha;

  /// No description provided for @vastuVitatha.
  ///
  /// In en, this message translates to:
  /// **'Vitatha'**
  String get vastuVitatha;

  /// No description provided for @vastuGrihakshata.
  ///
  /// In en, this message translates to:
  /// **'Grihakshata'**
  String get vastuGrihakshata;

  /// No description provided for @vastuYama.
  ///
  /// In en, this message translates to:
  /// **'Yama'**
  String get vastuYama;

  /// No description provided for @vastuGandharva.
  ///
  /// In en, this message translates to:
  /// **'Gandharva'**
  String get vastuGandharva;

  /// No description provided for @vastuBhringaraja.
  ///
  /// In en, this message translates to:
  /// **'Bhringaraja'**
  String get vastuBhringaraja;

  /// No description provided for @vastuMriga.
  ///
  /// In en, this message translates to:
  /// **'Mriga'**
  String get vastuMriga;

  /// No description provided for @vastuPitra.
  ///
  /// In en, this message translates to:
  /// **'Pitra'**
  String get vastuPitra;

  /// No description provided for @vastuDauvarika.
  ///
  /// In en, this message translates to:
  /// **'Dauvarika'**
  String get vastuDauvarika;

  /// No description provided for @vastuSugriva.
  ///
  /// In en, this message translates to:
  /// **'Sugriva'**
  String get vastuSugriva;

  /// No description provided for @vastuAsura.
  ///
  /// In en, this message translates to:
  /// **'Asura'**
  String get vastuAsura;

  /// No description provided for @vastuShosha.
  ///
  /// In en, this message translates to:
  /// **'Shosha'**
  String get vastuShosha;

  /// No description provided for @vastuPapayakshma.
  ///
  /// In en, this message translates to:
  /// **'Papayakshma'**
  String get vastuPapayakshma;

  /// No description provided for @muhuratPlannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Muhurat Planner'**
  String get muhuratPlannerTitle;

  /// No description provided for @planWithPanchang.
  ///
  /// In en, this message translates to:
  /// **'Plan with Panchang'**
  String get planWithPanchang;

  /// No description provided for @muhuratPlannerDescription.
  ///
  /// In en, this message translates to:
  /// **'Explore traditional daily timing using your location and selected date.'**
  String get muhuratPlannerDescription;

  /// No description provided for @selectedDate.
  ///
  /// In en, this message translates to:
  /// **'Selected date'**
  String get selectedDate;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocation;

  /// No description provided for @unableToDetermineLocation.
  ///
  /// In en, this message translates to:
  /// **'Unable to determine your current location.'**
  String get unableToDetermineLocation;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Location is unavailable. Enable location permission and try again.'**
  String get locationUnavailable;

  /// No description provided for @unableToCalculatePanchang.
  ///
  /// In en, this message translates to:
  /// **'Unable to calculate Panchang for this date.'**
  String get unableToCalculatePanchang;

  /// No description provided for @traditionalMuhuratDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Traditional guidance only. Abhijit Muhurat is a general daily window, not a personalized muhurat for weddings, travel, property, or other specific activities. Suitability may depend on the activity and additional Panchang factors.'**
  String get traditionalMuhuratDisclaimer;

  /// No description provided for @abhijitMuhurat.
  ///
  /// In en, this message translates to:
  /// **'Abhijit Muhurat'**
  String get abhijitMuhurat;

  /// No description provided for @traditionalGeneralPurposeWindow.
  ///
  /// In en, this message translates to:
  /// **'Traditional general-purpose time window'**
  String get traditionalGeneralPurposeWindow;

  /// No description provided for @rahuKaalDescription.
  ///
  /// In en, this message translates to:
  /// **'Traditional period commonly avoided for starting certain activities.'**
  String get rahuKaalDescription;

  /// No description provided for @moonrise.
  ///
  /// In en, this message translates to:
  /// **'Moonrise'**
  String get moonrise;

  /// No description provided for @panchangForDate.
  ///
  /// In en, this message translates to:
  /// **'Panchang for {date}'**
  String panchangForDate(Object date);

  /// No description provided for @timesLocalTo.
  ///
  /// In en, this message translates to:
  /// **'Times are local to {timezone}.'**
  String timesLocalTo(Object timezone);

  /// No description provided for @chooseMuhuratDate.
  ///
  /// In en, this message translates to:
  /// **'Choose Muhurat date'**
  String get chooseMuhuratDate;

  /// No description provided for @dailyTimingTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Timing'**
  String get dailyTimingTitle;

  /// No description provided for @planYourDayWithPanchang.
  ///
  /// In en, this message translates to:
  /// **'Plan your day with Panchang'**
  String get planYourDayWithPanchang;

  /// No description provided for @selectedLocationTiming.
  ///
  /// In en, this message translates to:
  /// **'Timings are calculated for your selected location.'**
  String get selectedLocationTiming;

  /// Displays the local timezone on the Daily Timing screen.
  ///
  /// In en, this message translates to:
  /// **'Local time · {timezone}'**
  String localTimeLabel(String timezone);

  /// No description provided for @auspiciousAndCautionaryPeriods.
  ///
  /// In en, this message translates to:
  /// **'Auspicious and cautionary periods'**
  String get auspiciousAndCautionaryPeriods;

  /// No description provided for @auspiciousMuhuratTitle.
  ///
  /// In en, this message translates to:
  /// **'Auspicious Muhurat'**
  String get auspiciousMuhuratTitle;

  /// No description provided for @auspiciousMuhuratDescription.
  ///
  /// In en, this message translates to:
  /// **'A traditional favorable period for planned activities.'**
  String get auspiciousMuhuratDescription;

  /// No description provided for @rahuKaalTitle.
  ///
  /// In en, this message translates to:
  /// **'Rahu Kaal'**
  String get rahuKaalTitle;

  /// No description provided for @sunAndMoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Sun and moon'**
  String get sunAndMoonTitle;

  /// No description provided for @traditionalPanchangGuidance.
  ///
  /// In en, this message translates to:
  /// **'Traditional Panchang guidance is a cultural planning aid; use your judgment for important decisions.'**
  String get traditionalPanchangGuidance;

  /// No description provided for @muhuratPurposeLabel.
  ///
  /// In en, this message translates to:
  /// **'What are you planning?'**
  String get muhuratPurposeLabel;

  /// No description provided for @muhuratPurposeGeneral.
  ///
  /// In en, this message translates to:
  /// **'General purpose'**
  String get muhuratPurposeGeneral;

  /// No description provided for @muhuratPurposeMarriage.
  ///
  /// In en, this message translates to:
  /// **'Marriage'**
  String get muhuratPurposeMarriage;

  /// No description provided for @muhuratPurposeGrihaPravesh.
  ///
  /// In en, this message translates to:
  /// **'Griha Pravesh'**
  String get muhuratPurposeGrihaPravesh;

  /// No description provided for @muhuratPurposeBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business opening'**
  String get muhuratPurposeBusiness;

  /// No description provided for @muhuratPurposeVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle purchase'**
  String get muhuratPurposeVehicle;

  /// No description provided for @muhuratPurposeTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get muhuratPurposeTravel;

  /// No description provided for @muhuratPurposeNote.
  ///
  /// In en, this message translates to:
  /// **'This selection helps organize your plans. The displayed times remain general Panchang guidance, not a verified event-specific Muhurat.'**
  String get muhuratPurposeNote;

  /// No description provided for @muhuratPurposeGuidance.
  ///
  /// In en, this message translates to:
  /// **'For {purpose}, review the full Panchang and activity-specific factors with a qualified astrologer. The times shown here are general guidance, not a verified event-specific Muhurat.'**
  String muhuratPurposeGuidance(Object purpose);

  /// No description provided for @muhuratCandidateHeading.
  ///
  /// In en, this message translates to:
  /// **'Preliminary candidate dates (next 30 days)'**
  String get muhuratCandidateHeading;

  /// No description provided for @muhuratCandidateDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'These dates pass initial screening only. They are not confirmed muhurats; exact Panchang boundaries and additional event-specific factors have not been verified.'**
  String get muhuratCandidateDisclaimer;

  /// No description provided for @muhuratCandidateSearching.
  ///
  /// In en, this message translates to:
  /// **'Checking upcoming dates...'**
  String get muhuratCandidateSearching;

  /// No description provided for @muhuratCandidateNoResults.
  ///
  /// In en, this message translates to:
  /// **'No dates passed these preliminary screening rules in the next 30 days.'**
  String get muhuratCandidateNoResults;

  /// No description provided for @muhuratCandidateSearchError.
  ///
  /// In en, this message translates to:
  /// **'Could not calculate candidate dates. Change the activity selection to try again.'**
  String get muhuratCandidateSearchError;

  /// No description provided for @doshaCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Dosha Check'**
  String get doshaCheckTitle;

  /// No description provided for @doshaCheckSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manglik, Kaal Sarp, Sade Sati, Pitra and Grahan from your birth chart'**
  String get doshaCheckSubtitle;

  /// No description provided for @doshaCalculating.
  ///
  /// In en, this message translates to:
  /// **'Checking your chart...'**
  String get doshaCalculating;

  /// No description provided for @doshaUnable.
  ///
  /// In en, this message translates to:
  /// **'Unable to check doshas'**
  String get doshaUnable;

  /// No description provided for @doshaIntro.
  ///
  /// In en, this message translates to:
  /// **'Doshas are challenging planetary patterns in traditional Vedic astrology. They are common, are often cancelled by other factors, and are best read as areas for awareness rather than predictions.'**
  String get doshaIntro;

  /// No description provided for @doshaStatus.
  ///
  /// In en, this message translates to:
  /// **'{status, select, none{Not present} present{Present} mild{Mild} cancelled{Cancelled} partial{Partial} active{Running now} other{{status}}}'**
  String doshaStatus(String status);

  /// No description provided for @manglikTitle.
  ///
  /// In en, this message translates to:
  /// **'Manglik Dosha'**
  String get manglikTitle;

  /// No description provided for @manglikMarsPosition.
  ///
  /// In en, this message translates to:
  /// **'Mars in {sign} · house {lagna} from Lagna, {moon} from Moon, {venus} from Venus'**
  String manglikMarsPosition(String sign, int lagna, int moon, int venus);

  /// No description provided for @manglikSummary.
  ///
  /// In en, this message translates to:
  /// **'{status, select, none{Mars is not in a Manglik house (1, 2, 4, 7, 8 or 12) from the Lagna, Moon or Venus.} present{Mars is in a Manglik house from the Lagna.} mild{Mars is in a Manglik house from the Moon or Venus only. Many traditions treat this as a mild (anshik) Manglik placement.} cancelled{Mars is in a Manglik house, but a commonly cited cancellation applies.} other{{status}}}'**
  String manglikSummary(String status);

  /// No description provided for @manglikCancellation.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, marsInOwnOrExaltedSign{Mars is in its own sign or exalted} jupiterConjunctMars{Jupiter is in the same sign as Mars} jupiterAspectsMars{Jupiter aspects Mars} moonConjunctMars{Moon is in the same sign as Mars (Chandra–Mangal yoga)} other{{reason}}}'**
  String manglikCancellation(String reason);

  /// No description provided for @manglikMatchingTip.
  ///
  /// In en, this message translates to:
  /// **'In marriage matching, a Manglik chart is traditionally paired with another Manglik chart. Use Marriage Compatibility to compare two profiles.'**
  String get manglikMatchingTip;

  /// No description provided for @kaalSarpTitle.
  ///
  /// In en, this message translates to:
  /// **'Kaal Sarp Dosha'**
  String get kaalSarpTitle;

  /// No description provided for @kaalSarpSummaryNone.
  ///
  /// In en, this message translates to:
  /// **'Planets fall on both sides of the Rahu–Ketu axis, so Kaal Sarp yoga is not formed.'**
  String get kaalSarpSummaryNone;

  /// No description provided for @kaalSarpSummaryFull.
  ///
  /// In en, this message translates to:
  /// **'All seven planets lie between Rahu (house {rahu}) and Ketu (house {ketu}).'**
  String kaalSarpSummaryFull(int rahu, int ketu);

  /// No description provided for @kaalSarpSummaryPartial.
  ///
  /// In en, this message translates to:
  /// **'All planets except {planets} lie on one side of the Rahu–Ketu axis. Some traditions call this a partial Kaal Sarp.'**
  String kaalSarpSummaryPartial(String planets);

  /// No description provided for @kaalSarpType.
  ///
  /// In en, this message translates to:
  /// **'{type, select, anant{Anant} kulik{Kulik} vasuki{Vasuki} shankhpal{Shankhpal} padma{Padma} mahapadma{Mahapadma} takshak{Takshak} karkotak{Karkotak} shankhachud{Shankhachud} ghatak{Ghatak} vishdhar{Vishdhar} sheshnag{Sheshnag} other{{type}}} Kaal Sarp'**
  String kaalSarpType(String type);

  /// No description provided for @kaalSarpAmritNote.
  ///
  /// In en, this message translates to:
  /// **'Here the planets run from Ketu to Rahu. Some traditions call this Kaal Amrit yoga and consider it milder.'**
  String get kaalSarpAmritNote;

  /// No description provided for @sadeSatiTitle.
  ///
  /// In en, this message translates to:
  /// **'Shani Sade Sati'**
  String get sadeSatiTitle;

  /// No description provided for @sadeSatiBasis.
  ///
  /// In en, this message translates to:
  /// **'Based on your Moon sign, {sign}.'**
  String sadeSatiBasis(String sign);

  /// No description provided for @sadeSatiSaturnNow.
  ///
  /// In en, this message translates to:
  /// **'Saturn is now in {sign}.'**
  String sadeSatiSaturnNow(String sign);

  /// No description provided for @sadeSatiActive.
  ///
  /// In en, this message translates to:
  /// **'Sade Sati is running — {phase} phase.'**
  String sadeSatiActive(String phase);

  /// No description provided for @sadeSatiPaused.
  ///
  /// In en, this message translates to:
  /// **'Sade Sati is running. Saturn has briefly stepped back out of these signs during retrograde and will return.'**
  String get sadeSatiPaused;

  /// No description provided for @sadeSatiNotActive.
  ///
  /// In en, this message translates to:
  /// **'Sade Sati is not running now.'**
  String get sadeSatiNotActive;

  /// No description provided for @sadeSatiPhase.
  ///
  /// In en, this message translates to:
  /// **'{phase, select, rising{Rising} peak{Peak} setting{Setting} other{{phase}}}'**
  String sadeSatiPhase(String phase);

  /// No description provided for @sadeSatiPhaseDetail.
  ///
  /// In en, this message translates to:
  /// **'{phase, select, rising{Rising — Saturn in the 12th from your Moon} peak{Peak — Saturn over your Moon sign} setting{Setting — Saturn in the 2nd from your Moon} other{{phase}}}'**
  String sadeSatiPhaseDetail(String phase);

  /// No description provided for @sadeSatiCurrentCycle.
  ///
  /// In en, this message translates to:
  /// **'Current cycle: {start} – {end}'**
  String sadeSatiCurrentCycle(String start, String end);

  /// No description provided for @sadeSatiNextCycle.
  ///
  /// In en, this message translates to:
  /// **'Next Sade Sati: {start} – {end}'**
  String sadeSatiNextCycle(String start, String end);

  /// No description provided for @sadeSatiPhaseFrom.
  ///
  /// In en, this message translates to:
  /// **'from {date}'**
  String sadeSatiPhaseFrom(String date);

  /// No description provided for @sadeSatiPastCycles.
  ///
  /// In en, this message translates to:
  /// **'Earlier cycles in your life'**
  String get sadeSatiPastCycles;

  /// No description provided for @shaniDhaiya.
  ///
  /// In en, this message translates to:
  /// **'{house, select, fourth{Shani Dhaiya is running: Saturn is in the 4th from your Moon (Kantaka Shani).} eighth{Shani Dhaiya is running: Saturn is in the 8th from your Moon (Ashtama Shani).} other{{house}}}'**
  String shaniDhaiya(String house);

  /// No description provided for @doshaRemediesTitle.
  ///
  /// In en, this message translates to:
  /// **'Traditional practices'**
  String get doshaRemediesTitle;

  /// No description provided for @doshaRemediesBody.
  ///
  /// In en, this message translates to:
  /// **'Commonly suggested practices include Hanuman Chalisa on Tuesdays for Mars, Shani mantra or charity on Saturdays for Saturn, and a Rahu–Ketu shanti puja for Kaal Sarp. Consult a qualified astrologer before wearing gemstones or arranging rituals.'**
  String get doshaRemediesBody;

  /// No description provided for @doshaDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Traditional astrology interpretation only, calculated with Lahiri ayanamsa and whole-sign houses. It is not a prediction of health, marriage or financial outcomes.'**
  String get doshaDisclaimer;

  /// No description provided for @festivalCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Festivals & Vrats'**
  String get festivalCalendarTitle;

  /// No description provided for @festivalCalendarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ekadashi, Purnima and festival dates for where you are'**
  String get festivalCalendarSubtitle;

  /// No description provided for @festivalCalculating.
  ///
  /// In en, this message translates to:
  /// **'Calculating festival dates...'**
  String get festivalCalculating;

  /// No description provided for @festivalUnable.
  ///
  /// In en, this message translates to:
  /// **'Unable to calculate festival dates.'**
  String get festivalUnable;

  /// No description provided for @festivalLocationNeeded.
  ///
  /// In en, this message translates to:
  /// **'Allow location access or create a birth profile so festival dates can be calculated for your place.'**
  String get festivalLocationNeeded;

  /// No description provided for @festivalForCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Dates are calculated for your current location.'**
  String get festivalForCurrentLocation;

  /// No description provided for @festivalForCity.
  ///
  /// In en, this message translates to:
  /// **'Dates are calculated for {city}. Allow location access to use where you are now.'**
  String festivalForCity(String city);

  /// No description provided for @festivalFilter.
  ///
  /// In en, this message translates to:
  /// **'{category, select, all{All} festival{Festivals} ekadashi{Ekadashi} fullNewMoon{Purnima & Amavasya} vrat{Vrats} regional{Regional} otherFaiths{Other faiths} other{{category}}}'**
  String festivalFilter(String category);

  /// No description provided for @festivalNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this category this month.'**
  String get festivalNone;

  /// No description provided for @festivalToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get festivalToday;

  /// No description provided for @festivalTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get festivalTomorrow;

  /// No description provided for @festivalInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In 1 day} other{In {count} days}}'**
  String festivalInDays(int count);

  /// No description provided for @festivalNextUp.
  ///
  /// In en, this message translates to:
  /// **'Next festival'**
  String get festivalNextUp;

  /// No description provided for @festivalPaksha.
  ///
  /// In en, this message translates to:
  /// **'{paksha, select, shukla{Shukla paksha} krishna{Krishna paksha} other{{paksha}}}'**
  String festivalPaksha(String paksha);

  /// No description provided for @festivalName.
  ///
  /// In en, this message translates to:
  /// **'{id, select, makarSankranti{Makar Sankranti} vasantPanchami{Vasant Panchami} mahaShivaratri{Maha Shivaratri} holi{Holi} ugadi{Ugadi / Gudi Padwa} ramNavami{Ram Navami} hanumanJayanti{Hanuman Jayanti} akshayaTritiya{Akshaya Tritiya} nirjalaEkadashi{Nirjala Ekadashi} devshayaniEkadashi{Devshayani Ekadashi} guruPurnima{Guru Purnima} rakshaBandhan{Raksha Bandhan} janmashtami{Krishna Janmashtami} ganeshChaturthi{Ganesh Chaturthi} navratri{Sharad Navratri begins} dussehra{Dussehra} karvaChauth{Karva Chauth} dhanteras{Dhanteras} diwali{Diwali (Lakshmi Puja)} devUthaniEkadashi{Dev Uthani Ekadashi} ekadashi{Ekadashi} purnima{Purnima} amavasya{Amavasya} pradosh{Pradosh Vrat} sankashti{Sankashti Chaturthi} masikShivaratri{Masik Shivaratri} lohri{Lohri} pongal{Pongal} uttarayan{Uttarayan (Kite Festival)} maghBihu{Magh Bihu} thaiPusam{Thai Pusam} luiNgaiNi{Lui-Ngai-Ni} sekrenyi{Sekrenyi} nyokum{Nyokum} phoolDei{Phool Dei} dolJatra{Dol Jatra} yaoshang{Yaoshang} gangaur{Gangaur} sarhul{Sarhul} cheiraoba{Cheiraoba (Manipuri New Year)} navreh{Navreh (Kashmiri New Year)} mopin{Mopin} baisakhi{Baisakhi} vishu{Vishu} puthandu{Puthandu (Tamil New Year)} bohagBihu{Bohag Bihu} pohelaBoishakh{Pohela Boishakh (Bengali New Year)} panaSankranti{Pana Sankranti (Odia New Year)} moatsu{Moatsu} buddhaPurnima{Buddha Purnima} jamaiSasthi{Jamai Sasthi} rajaParba{Raja Parba} rathYatra{Rath Yatra} harela{Harela} kharchiPuja{Kharchi Puja} hareli{Hareli} aadiPerukku{Aadi Perukku} hariyaliTeej{Hariyali Teej} onam{Onam (Thiruvonam)} pola{Pola} solung{Solung} hartalikaTeej{Hartalika Teej} nuakhai{Nuakhai} karmaPuja{Karma Puja} jitiya{Jitiya (Jivitputrika)} mahalaya{Mahalaya} bathukamma{Bathukamma begins} katiBihu{Kati Bihu} durgaPuja{Durga Puja (Maha Ashtami)} kojagariLakshmiPuja{Kojagari Lakshmi Puja} kaliPuja{Kali Puja} gujaratiNewYear{Gujarati New Year (Bestu Varas)} ningolChakouba{Ningol Chakouba} chhathPuja{Chhath Puja} guruNanakJayanti{Guru Nanak Jayanti} devDeepawali{Dev Deepawali} boitaBandana{Boita Bandana} karthigaiDeepam{Karthigai Deepam} hornbillFestival{Hornbill Festival begins} vaikunthaEkadashi{Vaikuntha Ekadashi} ramadanBegins{Ramadan begins} shabEBarat{Shab-e-Barat} eidUlFitr{Eid al-Fitr} eidUlAdha{Eid al-Adha (Bakrid)} islamicNewYear{Islamic New Year} ashura{Muharram (Ashura)} miladUnNabi{Milad-un-Nabi} ashWednesday{Ash Wednesday} palmSunday{Palm Sunday} goodFriday{Good Friday} easter{Easter} christmas{Christmas} guruGobindSinghJayanti{Guru Gobind Singh Jayanti} holaMohalla{Hola Mohalla} guruArjanDevMartyrdom{Guru Arjan Dev Martyrdom Day} guruTeghBahadurMartyrdom{Guru Tegh Bahadur Martyrdom Day} mahavirJayanti{Mahavir Jayanti} paryushanBegins{Paryushan begins} samvatsari{Samvatsari} jamshediNavroz{Jamshedi Navroz} parsiNewYear{Parsi New Year (Navroz)} khordadSal{Khordad Sal} other{{id}}}'**
  String festivalName(String id);

  /// No description provided for @festivalDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Dates follow standard observance rules for your location (sunrise tithi, with pradosh, midnight or moonrise timing where tradition requires). Regional and sampradaya calendars can differ by a day.'**
  String get festivalDisclaimer;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @homeExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get homeExplore;

  /// No description provided for @homeMoonPhase.
  ///
  /// In en, this message translates to:
  /// **'{paksha} · Moon {percent}% lit'**
  String homeMoonPhase(String paksha, int percent);

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @remindersIntro.
  ///
  /// In en, this message translates to:
  /// **'Reminders are calculated on your phone for where you are, and refresh each time you open the app.'**
  String get remindersIntro;

  /// No description provided for @remindersMorningTitle.
  ///
  /// In en, this message translates to:
  /// **'Morning briefing'**
  String get remindersMorningTitle;

  /// No description provided for @remindersMorningSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your horoscope, best hour, small remedy and tithi'**
  String get remindersMorningSubtitle;

  /// No description provided for @remindersMorningTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get remindersMorningTime;

  /// No description provided for @remindersFestivalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Festivals'**
  String get remindersFestivalsTitle;

  /// No description provided for @remindersFestivalsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The evening before Diwali, Navratri, Janmashtami and other major festivals'**
  String get remindersFestivalsSubtitle;

  /// No description provided for @remindersVratsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ekadashi and vrats'**
  String get remindersVratsTitle;

  /// No description provided for @remindersVratsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The evening before Ekadashi, Purnima, Amavasya, Pradosh and Sankashti'**
  String get remindersVratsSubtitle;

  /// No description provided for @remindersFootnote.
  ///
  /// In en, this message translates to:
  /// **'Reminders stay on this phone; nothing is sent to a server.'**
  String get remindersFootnote;

  /// No description provided for @remindersPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Start each day with the Panchang'**
  String get remindersPromptTitle;

  /// No description provided for @remindersPromptBody.
  ///
  /// In en, this message translates to:
  /// **'Get a short morning note with the day\'s tithi and Rahu Kaal, and a reminder the evening before festivals and Ekadashi.'**
  String get remindersPromptBody;

  /// No description provided for @remindersTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on reminders'**
  String get remindersTurnOn;

  /// No description provided for @remindersNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get remindersNotNow;

  /// No description provided for @remindersPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for this app. Turn them on in your phone\'s Settings to get reminders.'**
  String get remindersPermissionDenied;

  /// No description provided for @reminderMorningTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s tithi: {tithi}'**
  String reminderMorningTitle(String tithi);

  /// No description provided for @reminderMorningFestivalTitle.
  ///
  /// In en, this message translates to:
  /// **'Today is {festival}'**
  String reminderMorningFestivalTitle(String festival);

  /// No description provided for @reminderMorningBody.
  ///
  /// In en, this message translates to:
  /// **'{nakshatra} nakshatra. Rahu Kaal {rahuKaal}.'**
  String reminderMorningBody(String nakshatra, String rahuKaal);

  /// No description provided for @reminderEveTitle.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: {name}'**
  String reminderEveTitle(String name);

  /// No description provided for @reminderEveBody.
  ///
  /// In en, this message translates to:
  /// **'Open the app for tomorrow\'s Panchang and timings.'**
  String get reminderEveBody;

  /// No description provided for @chartD1.
  ///
  /// In en, this message translates to:
  /// **'Birth chart (D1)'**
  String get chartD1;

  /// No description provided for @chartD9.
  ///
  /// In en, this message translates to:
  /// **'Navamsa (D9)'**
  String get chartD9;

  /// No description provided for @chartD1Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Rashi chart with whole-sign houses from your Lagna.'**
  String get chartD1Subtitle;

  /// No description provided for @chartD9Subtitle.
  ///
  /// In en, this message translates to:
  /// **'The ninth-division chart, read for marriage, dharma and the inner strength of each planet.'**
  String get chartD9Subtitle;

  /// No description provided for @chartShowSouth.
  ///
  /// In en, this message translates to:
  /// **'Show South Indian style'**
  String get chartShowSouth;

  /// No description provided for @chartShowNorth.
  ///
  /// In en, this message translates to:
  /// **'Show North Indian style'**
  String get chartShowNorth;

  /// No description provided for @chartLagnaMark.
  ///
  /// In en, this message translates to:
  /// **'Lagna'**
  String get chartLagnaMark;

  /// No description provided for @chartVargottama.
  ///
  /// In en, this message translates to:
  /// **'Vargottama (same sign in D1 and D9): {planets}'**
  String chartVargottama(String planets);

  /// No description provided for @gocharTitle.
  ///
  /// In en, this message translates to:
  /// **'Transits (Gochar)'**
  String get gocharTitle;

  /// No description provided for @gocharSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where Jupiter, Saturn, Rahu and Ketu are now for you'**
  String get gocharSubtitle;

  /// No description provided for @gocharIntro.
  ///
  /// In en, this message translates to:
  /// **'Slow planets are read from your Moon sign, the classical way Gochar is judged. Jupiter supports from the 2nd, 5th, 7th, 9th and 11th; Saturn, Rahu and Ketu from the 3rd, 6th and 11th.'**
  String get gocharIntro;

  /// No description provided for @gocharPlanetIn.
  ///
  /// In en, this message translates to:
  /// **'{planet} in {sign}'**
  String gocharPlanetIn(String planet, String sign);

  /// No description provided for @gocharHouseFromMoon.
  ///
  /// In en, this message translates to:
  /// **'House {house} from your Moon'**
  String gocharHouseFromMoon(int house);

  /// No description provided for @gocharHouseFromLagna.
  ///
  /// In en, this message translates to:
  /// **'House {house} from your Lagna'**
  String gocharHouseFromLagna(int house);

  /// No description provided for @gocharHouseTheme.
  ///
  /// In en, this message translates to:
  /// **'{area, select, h1{self, health and direction} h2{family, speech and savings} h3{courage, effort and siblings} h4{home, mother and peace of mind} h5{children, learning and creativity} h6{health, debts and competition} h7{partnership and marriage} h8{sudden change and hidden matters} h9{fortune, teachers and dharma} h10{career and reputation} h11{gains, friends and wishes} h12{expenses, travel and retreat} other{{area}}}'**
  String gocharHouseTheme(String area);

  /// No description provided for @gocharTone.
  ///
  /// In en, this message translates to:
  /// **'{tone, select, favourable{Supportive} challenging{Testing} other{{tone}}}'**
  String gocharTone(String tone);

  /// No description provided for @gocharSince.
  ///
  /// In en, this message translates to:
  /// **'In this sign since {date}'**
  String gocharSince(String date);

  /// No description provided for @gocharUntil.
  ///
  /// In en, this message translates to:
  /// **'Moves into {sign} on {date}'**
  String gocharUntil(String date, String sign);

  /// No description provided for @gocharUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get gocharUpcoming;

  /// No description provided for @gocharIngress.
  ///
  /// In en, this message translates to:
  /// **'{planet} enters {sign}'**
  String gocharIngress(String planet, String sign);

  /// No description provided for @gocharDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Transit readings are traditional guidance calculated with Lahiri ayanamsa. Dasha periods and the full chart change how a transit is felt.'**
  String get gocharDisclaimer;

  /// No description provided for @kundliReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Kundli report'**
  String get kundliReportTitle;

  /// No description provided for @kundliReportDownload.
  ///
  /// In en, this message translates to:
  /// **'Download Kundli PDF'**
  String get kundliReportDownload;

  /// No description provided for @kundliReportGenerated.
  ///
  /// In en, this message translates to:
  /// **'Generated {date} by RV Astro Vastu'**
  String kundliReportGenerated(String date);

  /// No description provided for @kundliReportUnable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the PDF. Check your birth profile and try again.'**
  String get kundliReportUnable;

  /// No description provided for @kundliReportFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get kundliReportFrom;

  /// No description provided for @kundliReportTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get kundliReportTo;

  /// No description provided for @kundliReportDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Calculated with Swiss Ephemeris, Lahiri ayanamsa and whole-sign houses. This report is traditional astrological guidance, not a prediction of health, marriage or financial outcomes.'**
  String get kundliReportDisclaimer;

  /// No description provided for @vastuCompassTitle.
  ///
  /// In en, this message translates to:
  /// **'Vastu compass'**
  String get vastuCompassTitle;

  /// No description provided for @vastuCompassSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find the 16 Vastu zones of your home'**
  String get vastuCompassSubtitle;

  /// No description provided for @vastuCompassHowTo.
  ///
  /// In en, this message translates to:
  /// **'Stand at the centre of your home and hold your phone flat. Point the top of the phone at the room or object you want to check, away from metal and electronics.'**
  String get vastuCompassHowTo;

  /// No description provided for @vastuCompassNoSensor.
  ///
  /// In en, this message translates to:
  /// **'This device has no compass sensor. You can still read about every zone below.'**
  String get vastuCompassNoSensor;

  /// No description provided for @vastuCompassHold.
  ///
  /// In en, this message translates to:
  /// **'Hold reading'**
  String get vastuCompassHold;

  /// No description provided for @vastuCompassResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get vastuCompassResume;

  /// No description provided for @vastuAllZones.
  ///
  /// In en, this message translates to:
  /// **'All 16 zones'**
  String get vastuAllZones;

  /// No description provided for @vastuBestFor.
  ///
  /// In en, this message translates to:
  /// **'Best for'**
  String get vastuBestFor;

  /// No description provided for @vastuAvoid.
  ///
  /// In en, this message translates to:
  /// **'Avoid'**
  String get vastuAvoid;

  /// No description provided for @vastuCompassDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Readings use magnetic north and the widely used 16-zone Vastu grid. Consult a Vastu expert before making structural changes.'**
  String get vastuCompassDisclaimer;

  /// No description provided for @vastuZoneName.
  ///
  /// In en, this message translates to:
  /// **'{zone, select, n{North} nne{North-northeast} ne{Northeast} ene{East-northeast} e{East} ese{East-southeast} se{Southeast} sse{South-southeast} s{South} ssw{South-southwest} sw{Southwest} wsw{West-southwest} w{West} wnw{West-northwest} nw{Northwest} nnw{North-northwest} other{{zone}}}'**
  String vastuZoneName(String zone);

  /// No description provided for @vastuZoneTheme.
  ///
  /// In en, this message translates to:
  /// **'{zone, select, n{Money and new opportunities} nne{Health and immunity} ne{Clarity of mind and spiritual practice} ene{Recreation and joy} e{Social connections} ese{Churning and anxiety} se{Cash flow} sse{Strength and confidence} s{Fame and rest} ssw{Disposal and letting go} sw{Relationships and stability} wsw{Learning and savings} w{Gains and results} wnw{Release of negativity} nw{Support and help from others} nnw{Attraction and intimacy} other{{zone}}}'**
  String vastuZoneTheme(String zone);

  /// No description provided for @vastuZoneBest.
  ///
  /// In en, this message translates to:
  /// **'{zone, select, n{Entrance, living room, cash locker, home office} nne{Open space, medicine storage, light exercise} ne{Pooja room, meditation, drinking-water source} ene{Family lounge, play area} e{Entrance, windows, drawing room} ese{Laundry, washing machine, mixer and grinder} se{Kitchen, electrical equipment, inverter} sse{Kitchen, gym, focused workspace} s{Bedroom, rest area, toilet} ssw{Toilet, dustbin, storage for discarded items} sw{Master bedroom, heavy storage, locker} wsw{Study room, library} w{Dining area, children\'s room} wnw{Toilet, store room} nw{Guest room, garage, storage of finished goods} nnw{Couple\'s bedroom, lounge} other{{zone}}}'**
  String vastuZoneBest(String zone);

  /// No description provided for @vastuZoneAvoid.
  ///
  /// In en, this message translates to:
  /// **'{zone, select, n{Toilet, kitchen, heavy storage} nne{Toilet, kitchen, store room} ne{Toilet, kitchen, staircase, heavy furniture} ene{Toilet, heavy storage} e{Toilet, store room} ese{Bedroom, study} se{Water tank, bedroom, toilet} sse{Water tank, toilet} s{Water tank} ssw{Bedroom, kitchen, entrance} sw{Toilet, entrance, open space, kitchen} wsw{Toilet, kitchen} w{Kitchen, open water} wnw{Pooja room, bedroom} nw{Master bedroom, pooja room} nnw{Toilet, kitchen} other{{zone}}}'**
  String vastuZoneAvoid(String zone);

  /// No description provided for @yogasTitle.
  ///
  /// In en, this message translates to:
  /// **'Yogas in your chart'**
  String get yogasTitle;

  /// No description provided for @yogasIntro.
  ///
  /// In en, this message translates to:
  /// **'Planetary combinations from classical Parashari rules, read with whole-sign houses. Tap one to see what forms it.'**
  String get yogasIntro;

  /// No description provided for @yogasNone.
  ///
  /// In en, this message translates to:
  /// **'None of the yogas this app checks are formed in this chart.'**
  String get yogasNone;

  /// No description provided for @chartYogaCancelled.
  ///
  /// In en, this message translates to:
  /// **'cancelled'**
  String get chartYogaCancelled;

  /// No description provided for @chartYogaName.
  ///
  /// In en, this message translates to:
  /// **'{id, select, gajakesari{Gajakesari Yoga} budhaditya{Budhaditya Yoga} chandraMangal{Chandra-Mangal Yoga} ruchaka{Ruchaka Yoga} bhadra{Bhadra Yoga} hamsa{Hamsa Yoga} malavya{Malavya Yoga} shasha{Shasha Yoga} rajYoga{Raj Yoga} yogakaraka{Yogakaraka planet} dhanaYoga{Dhana Yoga} viparitaRajYoga{Viparita Raj Yoga} amala{Amala Yoga} kemadruma{Kemadruma Yoga} sunapha{Sunapha Yoga} anapha{Anapha Yoga} durudhara{Durudhara Yoga} vesi{Vesi Yoga} vasi{Vasi Yoga} ubhayachari{Ubhayachari Yoga} adhi{Adhi Yoga} vasumati{Vasumati Yoga} shakata{Shakata Yoga} lakshmi{Lakshmi Yoga} saraswati{Saraswati Yoga} chamara{Chamara Yoga} kahala{Kahala Yoga} parvata{Parvata Yoga} dharmaKarmadhipati{Dharma-Karmadhipati Yoga} neechaBhangaRaj{Neecha Bhanga Raj Yoga} parivartana{Parivartana Yoga} shubhaKartari{Shubha Kartari Yoga} chatussagara{Chatussagara Yoga} harsha{Harsha Yoga} sarala{Sarala Yoga} vimala{Vimala Yoga} guruMangal{Guru-Mangal Yoga} guruChandal{Guru-Chandal Yoga} vish{Vish Yoga} angarak{Angarak Yoga} papaKartari{Papa Kartari Yoga} daridra{Daridra Yoga} gola{Gola Yoga} yuga{Yuga Yoga} shoola{Shoola Yoga} kedara{Kedara Yoga} pasha{Pasha Yoga} dama{Dama Yoga} veena{Veena Yoga} other{{id}}}'**
  String chartYogaName(String id);

  /// No description provided for @chartYogaMeaning.
  ///
  /// In en, this message translates to:
  /// **'{id, select, gajakesari{Traditionally linked with wisdom, respect and the ability to recover from setbacks.} budhaditya{Traditionally linked with intelligence, communication skills and recognition for one\'s work.} chandraMangal{Traditionally linked with drive, enterprise and earning through one\'s own effort.} ruchaka{One of the five Mahapurusha yogas: courage, energy and leadership.} bhadra{One of the five Mahapurusha yogas: sharp intellect, eloquence and skill with trade or learning.} hamsa{One of the five Mahapurusha yogas: wisdom, ethics and a respected, generous nature.} malavya{One of the five Mahapurusha yogas: refinement, comfort and an eye for beauty and the arts.} shasha{One of the five Mahapurusha yogas: discipline, endurance and authority built over time.} rajYoga{A combination of effort and fortune, traditionally linked with rise in status and responsibility.} yogakaraka{For your Lagna this planet rules both an angle and a trine, so its periods and placement carry extra weight.} dhanaYoga{A combination of the houses of income and fortune, traditionally linked with accumulating wealth.} viparitaRajYoga{Lords of difficult houses placed in difficult houses; traditionally gives success after obstacles.} amala{Traditionally linked with a good reputation and conduct that earns lasting respect.} kemadruma{Traditionally read as a need for emotional self-reliance. It is very often cancelled by other placements.} sunapha{Traditionally linked with self-earned wealth, a good name and a sharp mind.} anapha{Traditionally linked with good health, a pleasing manner and inner contentment.} durudhara{Traditionally linked with comforts, generosity and steady support from others.} vesi{Traditionally linked with truthfulness, balance and a hard-working nature.} vasi{Traditionally linked with generosity, skill and recognition.} ubhayachari{Traditionally linked with eloquence, resources and standing among peers.} adhi{Traditionally linked with leadership, trust and a comfortable life.} vasumati{Traditionally linked with growing prosperity and financial independence.} shakata{Traditionally linked with ups and downs in fortune, like a turning wheel; steady effort smooths them.} lakshmi{Traditionally linked with wealth, grace and good fortune.} saraswati{Traditionally linked with learning, the arts and a gift with words.} chamara{Traditionally linked with honour, eloquence and the favour of people in authority.} kahala{Traditionally linked with courage, initiative and the drive to lead.} parvata{Traditionally linked with generosity, a good reputation and steady prosperity.} dharmaKarmadhipati{Traditionally linked with meaningful work, integrity and success in one\'s career.} neechaBhangaRaj{A weak planet whose weakness is cancelled; traditionally linked with rising after early struggles.} parivartana{Two planets in each other\'s signs support each other and link the houses they rule.} shubhaKartari{The Lagna is guarded by benefics on both sides; traditionally linked with support and good health.} chatussagara{Traditionally linked with a wide reputation and a stable, well-provided life.} harsha{A Viparita Raj yoga, traditionally linked with good health and overcoming rivals.} sarala{A Viparita Raj yoga, traditionally linked with resilience, long life and fearlessness.} vimala{A Viparita Raj yoga, traditionally linked with thrift, independence and good conduct.} guruMangal{Traditionally linked with energy guided by wisdom, and success with property and leadership.} guruChandal{Traditionally linked with unconventional views and tests of one\'s values; respect for teachers helps.} vish{Traditionally linked with low moods and worry; routine, rest and devotion help.} angarak{Traditionally linked with impatience and sudden anger; calm, discipline and exercise help.} papaKartari{The Lagna is hemmed by malefics on both sides; traditionally linked with pressure from circumstances.} daridra{Traditionally linked with uneven gains; careful saving and planning help.} gola{A Sankhya yoga: all planets in one sign, a narrow but intense focus in life.} yuga{A Sankhya yoga: planets in two signs, a life shaped by two main themes.} shoola{A Sankhya yoga: planets in three signs, a sharp and determined nature.} kedara{A Sankhya yoga: planets in four signs, traditionally linked with being useful to many.} pasha{A Sankhya yoga: planets in five signs, traditionally linked with many ties and responsibilities.} dama{A Sankhya yoga: planets in six signs, traditionally linked with generosity and helping others.} veena{A Sankhya yoga: planets in seven signs, traditionally linked with a love of music, art and many interests.} other{{id}}}'**
  String chartYogaMeaning(String id);

  /// No description provided for @chartYogaRule.
  ///
  /// In en, this message translates to:
  /// **'{id, select, gajakesari{Jupiter in a kendra (1st, 4th, 7th or 10th) from the Moon.} budhaditya{Sun and Mercury in the same sign.} chandraMangal{Moon and Mars in the same sign.} ruchaka{Mars in its own or exaltation sign, in a kendra from Lagna.} bhadra{Mercury in its own or exaltation sign, in a kendra from Lagna.} hamsa{Jupiter in its own or exaltation sign, in a kendra from Lagna.} malavya{Venus in its own or exaltation sign, in a kendra from Lagna.} shasha{Saturn in its own or exaltation sign, in a kendra from Lagna.} rajYoga{A kendra lord and a trikona lord in the same sign.} yogakaraka{Rules one of the 4th, 7th or 10th and one of the 5th or 9th from Lagna.} dhanaYoga{The lord of the 2nd or 11th in the same sign as the lord of the 1st, 5th or 9th (or each other).} viparitaRajYoga{The lord of the 6th, 8th or 12th placed in the 6th, 8th or 12th.} amala{Mercury, Jupiter or Venus in the 10th from Lagna or the Moon.} kemadruma{No planet other than the Sun, Rahu or Ketu in the 2nd or 12th from the Moon.} sunapha{A planet other than the Sun in the 2nd from the Moon, none in the 12th.} anapha{A planet other than the Sun in the 12th from the Moon, none in the 2nd.} durudhara{Planets other than the Sun in both the 2nd and the 12th from the Moon.} vesi{A planet other than the Moon in the 2nd from the Sun, none in the 12th.} vasi{A planet other than the Moon in the 12th from the Sun, none in the 2nd.} ubhayachari{Planets other than the Moon in both the 2nd and the 12th from the Sun.} adhi{At least two of Mercury, Jupiter and Venus in the 6th, 7th or 8th from the Moon.} vasumati{At least two of Mercury, Jupiter and Venus in the 3rd, 6th, 10th or 11th from the Moon.} shakata{The Moon in the 6th or 8th from Jupiter; cancelled when the Moon is in a kendra from Lagna.} lakshmi{The 9th lord in its own or exaltation sign in a kendra or trikona, with the Lagna lord also in a kendra or trikona.} saraswati{Mercury, Jupiter and Venus all in kendras, trikonas or the 2nd house, with Jupiter not debilitated.} chamara{The Lagna lord exalted in a kendra.} kahala{The 4th and 9th lords in kendras from each other, with the Lagna lord in a kendra or trikona.} parvata{A benefic in a kendra and no malefic in the 6th or 8th.} dharmaKarmadhipati{The 9th and 10th lords in the same sign, or in each other\'s signs.} neechaBhangaRaj{A debilitated planet whose sign lord, or the lord of its exaltation sign, is in a kendra from Lagna or the Moon.} parivartana{Two planets, each in the sign of the other.} shubhaKartari{Benefics in both the 2nd and the 12th from Lagna.} chatussagara{Planets in all four kendras (1st, 4th, 7th and 10th).} harsha{The 6th lord in the 6th, 8th or 12th.} sarala{The 8th lord in the 6th, 8th or 12th.} vimala{The 12th lord in the 6th, 8th or 12th.} guruMangal{Jupiter and Mars in the same sign.} guruChandal{Jupiter and Rahu in the same sign.} vish{The Moon and Saturn in the same sign.} angarak{Mars and Rahu in the same sign.} papaKartari{Malefics (Sun, Mars, Saturn, Rahu or Ketu) in both the 2nd and the 12th from Lagna.} daridra{The 11th lord in the 6th, 8th or 12th.} gola{All seven planets in one sign.} yuga{The seven planets in two signs.} shoola{The seven planets in three signs.} kedara{The seven planets in four signs.} pasha{The seven planets in five signs.} dama{The seven planets in six signs.} veena{The seven planets in seven different signs.} other{{id}}}'**
  String chartYogaRule(String id);

  /// No description provided for @compatTitle.
  ///
  /// In en, this message translates to:
  /// **'Marriage Compatibility'**
  String get compatTitle;

  /// No description provided for @compatHeading.
  ///
  /// In en, this message translates to:
  /// **'Ashtakoota Guna Milan'**
  String get compatHeading;

  /// No description provided for @compatIntro.
  ///
  /// In en, this message translates to:
  /// **'Compare two saved birth profiles using their Moon signs and Nakshatras.'**
  String get compatIntro;

  /// No description provided for @compatNeedTwoProfiles.
  ///
  /// In en, this message translates to:
  /// **'Please save at least two birth profiles before calculating compatibility.'**
  String get compatNeedTwoProfiles;

  /// No description provided for @compatManageProfiles.
  ///
  /// In en, this message translates to:
  /// **'Manage Birth Profiles'**
  String get compatManageProfiles;

  /// No description provided for @compatBrideProfile.
  ///
  /// In en, this message translates to:
  /// **'Bride profile'**
  String get compatBrideProfile;

  /// No description provided for @compatGroomProfile.
  ///
  /// In en, this message translates to:
  /// **'Groom profile'**
  String get compatGroomProfile;

  /// No description provided for @compatCalculating.
  ///
  /// In en, this message translates to:
  /// **'Calculating charts…'**
  String get compatCalculating;

  /// No description provided for @compatCalculate.
  ///
  /// In en, this message translates to:
  /// **'Calculate Compatibility'**
  String get compatCalculate;

  /// No description provided for @compatSelectDifferent.
  ///
  /// In en, this message translates to:
  /// **'Please select two different profiles.'**
  String get compatSelectDifferent;

  /// No description provided for @compatProfileUnavailable.
  ///
  /// In en, this message translates to:
  /// **'A selected profile is no longer available. Please select both profiles again.'**
  String get compatProfileUnavailable;

  /// No description provided for @compatPerson.
  ///
  /// In en, this message translates to:
  /// **'{person, select, bride{Bride} groom{Groom} other{{person}}}'**
  String compatPerson(String person);

  /// No description provided for @compatInvalidTime.
  ///
  /// In en, this message translates to:
  /// **'{person} profile has an invalid birth time. Edit the saved profile and enter time as HH:mm (24-hour).'**
  String compatInvalidTime(String person);

  /// No description provided for @compatInvalidLocation.
  ///
  /// In en, this message translates to:
  /// **'{person} profile has incomplete or invalid birth-location details. Edit the saved profile and verify its city, coordinates, and timezone.'**
  String compatInvalidLocation(String person);

  /// No description provided for @compatFutureDate.
  ///
  /// In en, this message translates to:
  /// **'{person} profile has a birth date in the future. Please correct the saved profile.'**
  String compatFutureDate(String person);

  /// No description provided for @compatUnable.
  ///
  /// In en, this message translates to:
  /// **'Unable to calculate compatibility: {error}'**
  String compatUnable(String error);

  /// No description provided for @compatExportSelect.
  ///
  /// In en, this message translates to:
  /// **'Please select two available, different profiles before exporting.'**
  String get compatExportSelect;

  /// No description provided for @compatPdfUnable.
  ///
  /// In en, this message translates to:
  /// **'Unable to create the compatibility PDF. Please try again.'**
  String get compatPdfUnable;

  /// No description provided for @compatPdfLanguage.
  ///
  /// In en, this message translates to:
  /// **'PDF language'**
  String get compatPdfLanguage;

  /// No description provided for @compatExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF (Print or Save)'**
  String get compatExportPdf;

  /// No description provided for @compatDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Traditional astrology interpretation only. This score is not a scientifically validated prediction of relationship quality or success. Consult a qualified practitioner for tradition-specific interpretations and exceptions.'**
  String get compatDisclaimer;

  /// No description provided for @compatScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Ashtakoota score'**
  String get compatScoreLabel;

  /// No description provided for @compatMeetsThreshold.
  ///
  /// In en, this message translates to:
  /// **'Meets the traditional 18-point threshold'**
  String get compatMeetsThreshold;

  /// No description provided for @compatBelowThreshold.
  ///
  /// In en, this message translates to:
  /// **'Below the traditional 18-point threshold'**
  String get compatBelowThreshold;

  /// No description provided for @compatEightKootas.
  ///
  /// In en, this message translates to:
  /// **'Eight Kootas'**
  String get compatEightKootas;

  /// No description provided for @compatInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Relative score insights'**
  String get compatInsightsTitle;

  /// No description provided for @compatInsightsBody.
  ///
  /// In en, this message translates to:
  /// **'These compare points earned within each Koota. They are descriptive summaries, not relationship predictions.'**
  String get compatInsightsBody;

  /// No description provided for @compatHighest.
  ///
  /// In en, this message translates to:
  /// **'Highest relative score'**
  String get compatHighest;

  /// No description provided for @compatHighestName.
  ///
  /// In en, this message translates to:
  /// **'Best relative percentage'**
  String get compatHighestName;

  /// No description provided for @compatLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest relative score'**
  String get compatLowest;

  /// No description provided for @compatLowestName.
  ///
  /// In en, this message translates to:
  /// **'Lowest relative percentage'**
  String get compatLowestName;

  /// No description provided for @compatFlagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Traditional flags to review'**
  String get compatFlagsTitle;

  /// No description provided for @compatFlagsNote.
  ///
  /// In en, this message translates to:
  /// **'Flags are not a final verdict. Interpretations, exceptions, and remedies vary by tradition.'**
  String get compatFlagsNote;

  /// No description provided for @compatFlag.
  ///
  /// In en, this message translates to:
  /// **'{flag, select, nadi{Traditional Nadi dosha flag: both nakshatras share a Nadi.} bhakoot{Traditional Bhakoot dosha flag: the Moon signs have a 2/12, 5/9 or 6/8 relationship.} other{{flag}}}'**
  String compatFlag(String flag);

  /// No description provided for @compatManglikTitle.
  ///
  /// In en, this message translates to:
  /// **'Manglik check'**
  String get compatManglikTitle;

  /// No description provided for @compatManglikNeither.
  ///
  /// In en, this message translates to:
  /// **'Neither chart has an active Manglik dosha.'**
  String get compatManglikNeither;

  /// No description provided for @compatManglikBoth.
  ///
  /// In en, this message translates to:
  /// **'Both charts are Manglik, which is traditionally considered to balance out.'**
  String get compatManglikBoth;

  /// No description provided for @compatManglikOnlyOne.
  ///
  /// In en, this message translates to:
  /// **'Only one chart is Manglik. Traditional matching reviews this further, together with cancellations and the full charts.'**
  String get compatManglikOnlyOne;

  /// No description provided for @compatManglikStatus.
  ///
  /// In en, this message translates to:
  /// **'{status, select, none{Not Manglik} mild{Mild Manglik (from Moon/Venus)} present{Manglik} cancelled{Manglik placement, cancelled} other{{status}}}'**
  String compatManglikStatus(String status);

  /// No description provided for @compatManglikPerson.
  ///
  /// In en, this message translates to:
  /// **'{person}: {status}'**
  String compatManglikPerson(String person, String status);

  /// No description provided for @kootaName.
  ///
  /// In en, this message translates to:
  /// **'{koota, select, varna{Varna} vashya{Vashya} tara{Tara} yoni{Yoni} grahaMaitri{Graha Maitri} gana{Gana} bhakoot{Bhakoot} nadi{Nadi} other{{koota}}}'**
  String kootaName(String koota);

  /// No description provided for @kootaExplanation.
  ///
  /// In en, this message translates to:
  /// **'{koota, select, varna{Points from traditional Varna matching.} vashya{Points from traditional Vashya matching.} tara{Points from the distance between the two nakshatras.} yoni{Points from traditional Yoni matching.} grahaMaitri{Points from the friendship between the Moon-sign lords.} gana{Points from traditional Deva, Manushya and Rakshasa matching.} bhakoot{Points from the 2/12, 5/9 and 6/8 sign-distance rule.} nadi{Points from traditional Nadi matching of the two nakshatras.} other{{koota}}}'**
  String kootaExplanation(String koota);

  /// No description provided for @numerologyTitle.
  ///
  /// In en, this message translates to:
  /// **'Numerology'**
  String get numerologyTitle;

  /// No description provided for @numerologySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Mulank, Bhagyank and your name number'**
  String get numerologySubtitle;

  /// No description provided for @numerologyIntro.
  ///
  /// In en, this message translates to:
  /// **'Calculated with the Chaldean system used in Indian numerology, from the active profile\'s date of birth and name.'**
  String get numerologyIntro;

  /// No description provided for @numerologyMulank.
  ///
  /// In en, this message translates to:
  /// **'Mulank (root number)'**
  String get numerologyMulank;

  /// No description provided for @numerologyMulankHint.
  ///
  /// In en, this message translates to:
  /// **'From your day of birth'**
  String get numerologyMulankHint;

  /// No description provided for @numerologyBhagyank.
  ///
  /// In en, this message translates to:
  /// **'Bhagyank (destiny number)'**
  String get numerologyBhagyank;

  /// No description provided for @numerologyBhagyankHint.
  ///
  /// In en, this message translates to:
  /// **'From your full date of birth'**
  String get numerologyBhagyankHint;

  /// No description provided for @numerologyRuledBy.
  ///
  /// In en, this message translates to:
  /// **'Ruled by {planet}'**
  String numerologyRuledBy(String planet);

  /// No description provided for @numerologyNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Name number'**
  String get numerologyNameTitle;

  /// No description provided for @numerologyNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get numerologyNameLabel;

  /// No description provided for @numerologyNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Try other spellings to see how the number changes.'**
  String get numerologyNameHelper;

  /// No description provided for @numerologyNameNumber.
  ///
  /// In en, this message translates to:
  /// **'Name number'**
  String get numerologyNameNumber;

  /// No description provided for @numerologyCompound.
  ///
  /// In en, this message translates to:
  /// **'Compound number {total}'**
  String numerologyCompound(int total);

  /// No description provided for @numerologyNameNone.
  ///
  /// In en, this message translates to:
  /// **'Enter the name in English letters to calculate its number.'**
  String get numerologyNameNone;

  /// No description provided for @numerologyNameInHarmony.
  ///
  /// In en, this message translates to:
  /// **'This name number matches your Mulank or Bhagyank, which numerologists consider harmonious.'**
  String get numerologyNameInHarmony;

  /// No description provided for @numerologyNameDifferent.
  ///
  /// In en, this message translates to:
  /// **'This name number differs from your Mulank and Bhagyank. Numerologists sometimes suggest a spelling that matches one of them.'**
  String get numerologyNameDifferent;

  /// No description provided for @numerologyPersonalYear.
  ///
  /// In en, this message translates to:
  /// **'Personal year {year}: {number}'**
  String numerologyPersonalYear(String year, int number);

  /// No description provided for @numerologyYearTheme.
  ///
  /// In en, this message translates to:
  /// **'{number, select, n1{A year for new beginnings and taking the lead.} n2{A year for patience, partnerships and cooperation.} n3{A year for learning, expression and growth.} n4{A year for building foundations through steady work.} n5{A year of change, travel and new experiences.} n6{A year centred on home, family and responsibilities.} n7{A year for reflection, study and inner work.} n8{A year for ambition, finances and long-term results.} n9{A year of completion — finish old matters and let go.} other{{number}}}'**
  String numerologyYearTheme(String number);

  /// No description provided for @numerologyTraits.
  ///
  /// In en, this message translates to:
  /// **'{number, select, n1{Number 1 (Sun): independent, ambitious and a natural leader; happiest when starting things and setting direction.} n2{Number 2 (Moon): sensitive, imaginative and diplomatic; strong in partnership, care and creative work.} n3{Number 3 (Jupiter): wise, optimistic and disciplined; drawn to teaching, guidance and growth.} n4{Number 4 (Rahu): original and hard-working, with unconventional ideas; life often brings sudden turns.} n5{Number 5 (Mercury): quick, communicative and adaptable; good at business, travel and learning new things.} n6{Number 6 (Venus): warm, artistic and family-minded; values harmony, comfort and beauty.} n7{Number 7 (Ketu): reflective and intuitive; drawn to research, spirituality and solitude.} n8{Number 8 (Saturn): patient, disciplined and serious; success tends to come steadily through effort.} n9{Number 9 (Mars): energetic, courageous and determined; thrives on action and challenges.} other{{number}}}'**
  String numerologyTraits(String number);

  /// No description provided for @numerologyLuckyDay.
  ///
  /// In en, this message translates to:
  /// **'{number, select, n1{Sunday} n2{Monday} n3{Thursday} n4{Saturday} n5{Wednesday} n6{Friday} n7{Monday} n8{Saturday} n9{Tuesday} other{{number}}}'**
  String numerologyLuckyDay(String number);

  /// No description provided for @numerologyLuckyColour.
  ///
  /// In en, this message translates to:
  /// **'{number, select, n1{gold and orange} n2{white and cream} n3{yellow} n4{grey and electric blue} n5{green} n6{white and light pink} n7{light green and grey} n8{dark blue and black} n9{red} other{{number}}}'**
  String numerologyLuckyColour(String number);

  /// No description provided for @numerologyLucky.
  ///
  /// In en, this message translates to:
  /// **'Favourable day: {day}. Colours: {colour}.'**
  String numerologyLucky(String day, String colour);

  /// No description provided for @numerologyDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Numerology is a traditional practice for reflection, not a prediction.'**
  String get numerologyDisclaimer;

  /// No description provided for @homePanchangFallback.
  ///
  /// In en, this message translates to:
  /// **'Showing the Panchang for {city} because your current location isn\'t available.'**
  String homePanchangFallback(String city);

  /// No description provided for @remediesTitle.
  ///
  /// In en, this message translates to:
  /// **'Remedies & gemstones'**
  String get remediesTitle;

  /// No description provided for @remediesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Gemstones, mantras and charity from your chart'**
  String get remediesSubtitle;

  /// No description provided for @remediesIntro.
  ///
  /// In en, this message translates to:
  /// **'Traditional practices chosen from your Lagna, current Dasha and doshas.'**
  String get remediesIntro;

  /// No description provided for @remediesGemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your gemstones'**
  String get remediesGemsTitle;

  /// No description provided for @remediesGemsIntro.
  ///
  /// In en, this message translates to:
  /// **'The common Lagna-based method: stones of the planets ruling your 1st, 5th and 9th houses.'**
  String get remediesGemsIntro;

  /// No description provided for @remediesGemRole.
  ///
  /// In en, this message translates to:
  /// **'{role, select, life{Life stone · Lagna lord} lucky{Lucky stone · 5th lord} fortune{Fortune stone · 9th lord} other{{role}}}'**
  String remediesGemRole(String role);

  /// No description provided for @remediesGemName.
  ///
  /// In en, this message translates to:
  /// **'{planet, select, sun{Ruby (Manik)} moon{Pearl (Moti)} mars{Red Coral (Moonga)} mercury{Emerald (Panna)} jupiter{Yellow Sapphire (Pukhraj)} venus{Diamond (Heera)} saturn{Blue Sapphire (Neelam)} rahu{Hessonite (Gomed)} ketu{Cat\'s Eye (Lahsuniya)} other{{planet}}}'**
  String remediesGemName(String planet);

  /// No description provided for @remediesGemSubstitute.
  ///
  /// In en, this message translates to:
  /// **'{planet, select, sun{red garnet} moon{moonstone} mars{carnelian} mercury{peridot} jupiter{yellow topaz or citrine} venus{white sapphire or opal} saturn{amethyst} rahu{orange zircon} ketu{tiger\'s eye} other{{planet}}}'**
  String remediesGemSubstitute(String planet);

  /// No description provided for @remediesGemWear.
  ///
  /// In en, this message translates to:
  /// **'{planet, select, sun{Ring finger, in gold or copper, on a Sunday morning} moon{Little finger, in silver, on a Monday morning} mars{Ring finger, in gold or copper, on a Tuesday morning} mercury{Little finger, in gold, on a Wednesday morning} jupiter{Index finger, in gold, on a Thursday morning} venus{Middle finger, in silver or platinum, on a Friday morning} saturn{Middle finger, in silver or panchdhatu, on a Saturday evening} rahu{Middle finger, in silver, on a Saturday} ketu{Little finger, in silver, on a Tuesday or Thursday} other{{planet}}}'**
  String remediesGemWear(String planet);

  /// No description provided for @remediesSubstituteLabel.
  ///
  /// In en, this message translates to:
  /// **'Affordable substitute: {stone}'**
  String remediesSubstituteLabel(String stone);

  /// No description provided for @remediesGemCaution.
  ///
  /// In en, this message translates to:
  /// **'{planet} also rules a difficult house in your chart. Consult an astrologer before wearing this stone.'**
  String remediesGemCaution(String planet);

  /// No description provided for @remediesGemAdvice.
  ///
  /// In en, this message translates to:
  /// **'Wear a natural, untreated stone after a trial period, and stop if you feel unwell or uneasy. Never combine stones without advice.'**
  String get remediesGemAdvice;

  /// No description provided for @remediesPeriodsTitle.
  ///
  /// In en, this message translates to:
  /// **'For your current periods'**
  String get remediesPeriodsTitle;

  /// No description provided for @remediesPeriodRole.
  ///
  /// In en, this message translates to:
  /// **'{role, select, mahadasha{Mahadasha} antardasha{Antardasha} other{{role}}}'**
  String remediesPeriodRole(String role);

  /// No description provided for @remediesMantra.
  ///
  /// In en, this message translates to:
  /// **'{planet, select, sun{ॐ ह्रां ह्रीं ह्रौं सः सूर्याय नमः} moon{ॐ श्रां श्रीं श्रौं सः चन्द्राय नमः} mars{ॐ क्रां क्रीं क्रौं सः भौमाय नमः} mercury{ॐ ब्रां ब्रीं ब्रौं सः बुधाय नमः} jupiter{ॐ ग्रां ग्रीं ग्रौं सः गुरवे नमः} venus{ॐ द्रां द्रीं द्रौं सः शुक्राय नमः} saturn{ॐ प्रां प्रीं प्रौं सः शनैश्चराय नमः} rahu{ॐ भ्रां भ्रीं भ्रौं सः राहवे नमः} ketu{ॐ स्रां स्रीं स्रौं सः केतवे नमः} other{{planet}}}'**
  String remediesMantra(String planet);

  /// No description provided for @remediesMantraLatin.
  ///
  /// In en, this message translates to:
  /// **'{planet, select, sun{Om Hraam Hreem Hraum Sah Suryaya Namah} moon{Om Shraam Shreem Shraum Sah Chandraya Namah} mars{Om Kraam Kreem Kraum Sah Bhaumaya Namah} mercury{Om Braam Breem Braum Sah Budhaya Namah} jupiter{Om Graam Greem Graum Sah Gurave Namah} venus{Om Draam Dreem Draum Sah Shukraya Namah} saturn{Om Praam Preem Praum Sah Shanaischaraya Namah} rahu{Om Bhraam Bhreem Bhraum Sah Rahave Namah} ketu{Om Sraam Sreem Sraum Sah Ketave Namah} other{{planet}}}'**
  String remediesMantraLatin(String planet);

  /// No description provided for @remediesMantraHow.
  ///
  /// In en, this message translates to:
  /// **'Chant 108 times, ideally on {day}.'**
  String remediesMantraHow(String day);

  /// No description provided for @remediesDay.
  ///
  /// In en, this message translates to:
  /// **'{planet, select, sun{Sunday} moon{Monday} mars{Tuesday} mercury{Wednesday} jupiter{Thursday} venus{Friday} saturn{Saturday} rahu{Saturday} ketu{Tuesday} other{{planet}}}'**
  String remediesDay(String planet);

  /// No description provided for @remediesCharity.
  ///
  /// In en, this message translates to:
  /// **'Charity: {items} on {day}.'**
  String remediesCharity(String items, String day);

  /// No description provided for @remediesCharityItems.
  ///
  /// In en, this message translates to:
  /// **'{planet, select, sun{wheat, jaggery or copper} moon{rice, milk or white cloth} mars{red lentils (masoor) or red cloth} mercury{green moong or green cloth} jupiter{chana dal, turmeric or yellow cloth} venus{rice, sugar or white clothes} saturn{black sesame, mustard oil or black cloth} rahu{black sesame, a blanket or a coconut} ketu{a blanket, or food for street dogs} other{{planet}}}'**
  String remediesCharityItems(String planet);

  /// No description provided for @remediesDeity.
  ///
  /// In en, this message translates to:
  /// **'Worship: {deity}'**
  String remediesDeity(String deity);

  /// No description provided for @remediesDeityName.
  ///
  /// In en, this message translates to:
  /// **'{planet, select, sun{Surya — Aditya Hridayam} moon{Shiva — Shiva Chalisa or Om Namah Shivaya} mars{Hanuman — Hanuman Chalisa} mercury{Vishnu — Vishnu Sahasranama} jupiter{Vishnu or Brihaspati — Guru stotra} venus{Lakshmi — Shri Suktam} saturn{Hanuman or Shani Dev — Shani Chalisa} rahu{Durga — Durga Saptashati} ketu{Ganesha — Ganesh Atharvashirsha} other{{planet}}}'**
  String remediesDeityName(String planet);

  /// Heading for traditional Lal Kitab home remedies.
  ///
  /// In en, this message translates to:
  /// **'Lal Kitab remedies (easy, at home)'**
  String get remediesLalKitabTitle;

  /// Three Lal Kitab home remedies for a planet, one per line.
  ///
  /// In en, this message translates to:
  /// **'{planet, select, sun{• Offer water to the rising Sun from a copper pot.\n• Float a little jaggery (gur) in flowing water on Sundays.\n• Respect and serve your father; touch his feet.} moon{• Drink water or milk from a silver glass.\n• Keep a pot of water by your bed at night and pour it on a plant in the morning.\n• Take your mother\'s blessings daily.} mars{• Float revdi or batashe in flowing water on Tuesdays.\n• Offer sindoor and jaggery with roasted chana to Hanuman ji.\n• Keep good relations with your brothers.} mercury{• Feed green grass or spinach to a cow on Wednesdays.\n• Give green bangles or sweets to young girls; respect sisters, daughters and aunts.\n• Don\'t keep dry or dead plants in the house.} jupiter{• Put a tilak of saffron or turmeric on your forehead daily.\n• Offer water to a peepal tree on Thursdays.\n• Respect your father, teachers and elders.} venus{• Give the first roti of the day to a cow.\n• Keep yourself and the home clean; wear fresh clothes and a little perfume.\n• Respect your spouse and the women of the house.} saturn{• Feed crows and give food to labourers on Saturdays.\n• Chhaya daan: see your face in a bowl of mustard oil and donate it on Saturday.\n• Avoid alcohol, meat and lying.} rahu{• Keep a small solid square of silver in your wallet.\n• Float a handful of barley (jau) or a coconut in flowing water.\n• Keep the threshold clean and don\'t sit on it.} ketu{• Feed a roti to a dog, ideally a black-and-white one.\n• Donate a two-coloured blanket at a temple.\n• Keep good relations with your son, nephews and maternal uncle.} other{{planet}}}'**
  String remediesLalKitab(String planet);

  /// How to do Lal Kitab remedies.
  ///
  /// In en, this message translates to:
  /// **'Do one remedy at a time, in daylight, for 43 days without a break.'**
  String get remediesLalKitabNote;

  /// No description provided for @remediesDoshasTitle.
  ///
  /// In en, this message translates to:
  /// **'For your doshas'**
  String get remediesDoshasTitle;

  /// No description provided for @remediesNoDoshas.
  ///
  /// In en, this message translates to:
  /// **'No active Manglik, Kaal Sarp or Sade Sati in your chart right now.'**
  String get remediesNoDoshas;

  /// No description provided for @remediesManglik.
  ///
  /// In en, this message translates to:
  /// **'Manglik: recite Hanuman Chalisa on Tuesdays, offer red flowers and donate red lentils. Traditionally, Kumbh Vivah or marriage to another Manglik is advised.'**
  String get remediesManglik;

  /// No description provided for @remediesSadeSati.
  ///
  /// In en, this message translates to:
  /// **'Sade Sati or Dhaiya: light a mustard-oil lamp under a peepal tree on Saturdays, recite Hanuman Chalisa, and give to workers and the elderly.'**
  String get remediesSadeSati;

  /// No description provided for @remediesKaalSarp.
  ///
  /// In en, this message translates to:
  /// **'Kaal Sarp: a Kaal Sarp shanti puja (often at Trimbakeshwar), and Om Namah Shivaya or the Maha Mrityunjaya mantra daily.'**
  String get remediesKaalSarp;

  /// No description provided for @remediesDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'These are traditional practices, not medical, financial or legal advice. Gemstones in particular should be chosen with a qualified astrologer.'**
  String get remediesDisclaimer;

  /// No description provided for @choghadiyaTitle.
  ///
  /// In en, this message translates to:
  /// **'Choghadiya'**
  String get choghadiyaTitle;

  /// No description provided for @choghadiyaIntro.
  ///
  /// In en, this message translates to:
  /// **'The day and the night are each split into eight parts. Amrit, Shubh and Labh are favourable, Chal is neutral, and Udveg, Rog and Kaal are best avoided for new work.'**
  String get choghadiyaIntro;

  /// No description provided for @choghadiyaName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, amrit{Amrit} shubh{Shubh} labh{Labh} chal{Chal} udveg{Udveg} rog{Rog} kaal{Kaal} other{{name}}}'**
  String choghadiyaName(String name);

  /// No description provided for @choghadiyaQuality.
  ///
  /// In en, this message translates to:
  /// **'{quality, select, good{Good} neutral{Neutral} bad{Avoid} other{{quality}}}'**
  String choghadiyaQuality(String quality);

  /// No description provided for @horaTitle.
  ///
  /// In en, this message translates to:
  /// **'Hora · planetary hours'**
  String get horaTitle;

  /// No description provided for @horaIntro.
  ///
  /// In en, this message translates to:
  /// **'Each hour is ruled by a planet, starting with the weekday\'s lord at sunrise. Choose the hora of a planet that suits the task.'**
  String get horaIntro;

  /// No description provided for @dayDivisionDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get dayDivisionDay;

  /// No description provided for @dayDivisionNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get dayDivisionNight;

  /// No description provided for @dayDivisionNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get dayDivisionNow;

  /// No description provided for @yamagandaTitle.
  ///
  /// In en, this message translates to:
  /// **'Yamaganda'**
  String get yamagandaTitle;

  /// No description provided for @yamagandaDescription.
  ///
  /// In en, this message translates to:
  /// **'Traditionally avoided for travel and new beginnings.'**
  String get yamagandaDescription;

  /// No description provided for @gulikaTitle.
  ///
  /// In en, this message translates to:
  /// **'Gulika Kaal'**
  String get gulikaTitle;

  /// No description provided for @gulikaDescription.
  ///
  /// In en, this message translates to:
  /// **'Work begun now is said to repeat, so it is avoided for anything you would not want again.'**
  String get gulikaDescription;

  /// No description provided for @dayDivisionsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The Sun does not rise or set here today, so these periods can\'t be calculated.'**
  String get dayDivisionsUnavailable;

  /// No description provided for @dayDivisionsBeforeSunrise.
  ///
  /// In en, this message translates to:
  /// **'Before sunrise the timings belong to the previous day\'s night.'**
  String get dayDivisionsBeforeSunrise;

  /// No description provided for @shareAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareAction;

  /// No description provided for @panchangShareHeading.
  ///
  /// In en, this message translates to:
  /// **'Panchang · {date}'**
  String panchangShareHeading(String date);

  /// No description provided for @panchangShareGoodChoghadiya.
  ///
  /// In en, this message translates to:
  /// **'Good Choghadiya today'**
  String get panchangShareGoodChoghadiya;

  /// No description provided for @panchangShareFooter.
  ///
  /// In en, this message translates to:
  /// **'Shared from RV Astro Vastu'**
  String get panchangShareFooter;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open sharing on this device.'**
  String get shareFailed;

  /// No description provided for @yourDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Your day'**
  String get yourDayTitle;

  /// No description provided for @yourDayVerdict.
  ///
  /// In en, this message translates to:
  /// **'{verdict, select, good{A favourable day for you} mixed{A mixed day — pick your timing} caution{Go gently today} other{{verdict}}}'**
  String yourDayVerdict(String verdict);

  /// No description provided for @yourDayVerdictHint.
  ///
  /// In en, this message translates to:
  /// **'{verdict, select, good{Your Tara Bala and Chandra Bala both support new work today.} mixed{One of your two daily strengths is weak. Use a good Choghadiya for anything important.} caution{The Moon is in a testing position for you. If you can, keep important beginnings for a better day.} other{{verdict}}}'**
  String yourDayVerdictHint(String verdict);

  /// No description provided for @yourDayTaraTitle.
  ///
  /// In en, this message translates to:
  /// **'Tara Bala'**
  String get yourDayTaraTitle;

  /// No description provided for @yourDayTaraName.
  ///
  /// In en, this message translates to:
  /// **'{tara, select, janma{Janma} sampat{Sampat} vipat{Vipat} kshema{Kshema} pratyari{Pratyari} sadhaka{Sadhaka} vadha{Vadha} mitra{Mitra} paramaMitra{Parama Mitra} other{{tara}}}'**
  String yourDayTaraName(String tara);

  /// No description provided for @yourDayTaraLine.
  ///
  /// In en, this message translates to:
  /// **'{tara} Tara · Moon in {nakshatra}'**
  String yourDayTaraLine(String tara, String nakshatra);

  /// No description provided for @yourDayChandraTitle.
  ///
  /// In en, this message translates to:
  /// **'Chandra Bala'**
  String get yourDayChandraTitle;

  /// No description provided for @yourDayChandraLine.
  ///
  /// In en, this message translates to:
  /// **'Moon in house {house} from your Moon sign, {sign}'**
  String yourDayChandraLine(String house, String sign);

  /// No description provided for @yourDayChandrashtama.
  ///
  /// In en, this message translates to:
  /// **'Chandrashtama: the Moon is in the 8th from your Moon sign'**
  String get yourDayChandrashtama;

  /// No description provided for @yourDayStrength.
  ///
  /// In en, this message translates to:
  /// **'{strength, select, good{Strong} weak{Weak} bad{Avoid} other{{strength}}}'**
  String yourDayStrength(String strength);

  /// No description provided for @yourDayUntil.
  ///
  /// In en, this message translates to:
  /// **'until {time}'**
  String yourDayUntil(String time);

  /// No description provided for @yourDayTimings.
  ///
  /// In en, this message translates to:
  /// **'See today\'s timings'**
  String get yourDayTimings;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumTitle;

  /// No description provided for @premiumHeadline.
  ///
  /// In en, this message translates to:
  /// **'RV Astro Vastu Premium'**
  String get premiumHeadline;

  /// No description provided for @premiumSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your complete chart, every report and no limits.'**
  String get premiumSubtitle;

  /// No description provided for @premiumFeatureLocked.
  ///
  /// In en, this message translates to:
  /// **'{feature} is part of Premium'**
  String premiumFeatureLocked(String feature);

  /// No description provided for @premiumFeatureName.
  ///
  /// In en, this message translates to:
  /// **'{feature, select, navamsa{Navamsa (D9) chart} yogas{Yogas in your chart} doshaDetails{Full dosha report} transits{Personal transits} dashaTimeline{Full Dasha timeline} remedies{Remedies & gemstones} muhuratPlanner{Muhurat planner} compatibilityDetails{Detailed marriage matching} nameNumerology{Name numerology} unlimitedProfiles{Unlimited profiles} kundliPdf{Detailed Kundali analysis PDF report} compatibilityPdf{Detailed Compatibility analysis PDF report} vastuRemedies{Vastu remedies and grid} pujaVidhi{Complete puja vidhi} vargaCharts{All divisional charts} aiAstrologer{AI astrologer, unlimited} transitAlerts{All transit alerts} strength{Ashtakavarga & Shadbala} varshphal{Varshphal year report} kp{KP system & Prashna} other{{feature}}}'**
  String premiumFeatureName(String feature);

  /// No description provided for @premiumFeatureDescription.
  ///
  /// In en, this message translates to:
  /// **'{feature, select, navamsa{The D9 chart for marriage, dharma and planetary strength, with the yogas in your chart.} yogas{Raj, Dhana, Mahapurusha and other yogas, with how each one forms.} doshaDetails{Kaal Sarp type, Manglik cancellations and your full Sade Sati timeline.} transits{Where Jupiter, Saturn, Rahu and Ketu fall for you, and when they move.} dashaTimeline{Every Mahadasha, Antardasha and Pratyantardasha across your life.} remedies{Gemstones, mantras and charity chosen from your own chart.} muhuratPlanner{Find good dates for marriage, griha pravesh, travel and more.} compatibilityDetails{All eight kootas, dosha flags and the Manglik comparison.} nameNumerology{Check your name number and compare spellings.} unlimitedProfiles{Save charts for the whole family. Free accounts keep 2.} kundliPdf{Download a full Kundli report as a PDF for any profile.} compatibilityPdf{Export marriage-matching reports as PDF.} vastuRemedies{Dosh nivaran, remedies and upay for every dosha in your home plan, with the full 16-zone Vastu grid.} pujaVidhi{Step-by-step puja vidhi, mantras with meanings, the vrat katha and the best puja time at your place for every festival and vrat.} vargaCharts{Dashamsha for career, Saptamsha for children, Hora for wealth and every other Shodashvarga chart from D2 to D60, in North or South Indian style.} aiAstrologer{Ask the AI astrologer as many questions as you like about your own chart, dasha and transits, in your language.} transitAlerts{Be told when Jupiter, Saturn, Rahu or Ketu change sign, with what each move means for your Moon sign.} strength{Points for every house and the strength of each planet} varshphal{Year chart, Muntha lord and every planet\'s house for your year ahead, with a PDF} kp{KP cusps with star and sub lords, ruling planets and horary answers} other{{feature}}}'**
  String premiumFeatureDescription(String feature);

  /// No description provided for @premiumPlanName.
  ///
  /// In en, this message translates to:
  /// **'{period, select, monthly{Monthly} yearly{Yearly} other{{period}}}'**
  String premiumPlanName(String period);

  /// No description provided for @premiumPerPeriod.
  ///
  /// In en, this message translates to:
  /// **'{period, select, monthly{per month} yearly{per year} other{{period}}}'**
  String premiumPerPeriod(String period);

  /// No description provided for @premiumSave.
  ///
  /// In en, this message translates to:
  /// **'Save {percent}%'**
  String premiumSave(String percent);

  /// No description provided for @premiumTrial.
  ///
  /// In en, this message translates to:
  /// **'{days}-day free trial'**
  String premiumTrial(String days);

  /// No description provided for @premiumStartTrial.
  ///
  /// In en, this message translates to:
  /// **'Start {days}-day free trial'**
  String premiumStartTrial(String days);

  /// No description provided for @premiumContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get premiumContinue;

  /// No description provided for @premiumRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get premiumRestore;

  /// No description provided for @premiumRestored.
  ///
  /// In en, this message translates to:
  /// **'Your purchases have been restored.'**
  String get premiumRestored;

  /// No description provided for @premiumNothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'No earlier purchases were found for this store account.'**
  String get premiumNothingToRestore;

  /// No description provided for @premiumWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Premium!'**
  String get premiumWelcome;

  /// No description provided for @premiumPending.
  ///
  /// In en, this message translates to:
  /// **'Your payment is pending. Premium unlocks as soon as it is approved.'**
  String get premiumPending;

  /// No description provided for @premiumFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase didn\'t go through. You haven\'t been charged.'**
  String get premiumFailed;

  /// No description provided for @premiumUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Purchases aren\'t available in this version of the app yet.'**
  String get premiumUnavailable;

  /// No description provided for @premiumActive.
  ///
  /// In en, this message translates to:
  /// **'You\'re a Premium member'**
  String get premiumActive;

  /// No description provided for @premiumRenewsOn.
  ///
  /// In en, this message translates to:
  /// **'Renews on {date}'**
  String premiumRenewsOn(String date);

  /// No description provided for @premiumEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends on {date}'**
  String premiumEndsOn(String date);

  /// No description provided for @premiumManage.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get premiumManage;

  /// No description provided for @premiumAddOnsTitle.
  ///
  /// In en, this message translates to:
  /// **'Just need a report?'**
  String get premiumAddOnsTitle;

  /// No description provided for @premiumAddOnsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buy once and keep it. No subscription.'**
  String get premiumAddOnsSubtitle;

  /// No description provided for @premiumAddOnDescription.
  ///
  /// In en, this message translates to:
  /// **'{addOn, select, kundliPdf{Unlimited Kundli PDFs for every saved profile. Pay once, keep forever.} compatibilityPdf{Unlimited marriage-matching PDFs. Pay once, keep forever.} varshphalPdf{Your Varshphal year chart and PDF report every year. Pay once, keep forever.} other{{addOn}}}'**
  String premiumAddOnDescription(String addOn);

  /// No description provided for @premiumOwned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get premiumOwned;

  /// No description provided for @premiumLegal.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically at the price shown until you cancel in your App Store or Google Play account settings at least 24 hours before the period (or free trial) ends. Payment is charged to your store account.'**
  String get premiumLegal;

  /// No description provided for @premiumLegalWeb.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically at the price shown until you cancel. You can cancel any time from your account before the period (or free trial) ends. Payments are processed securely by Stripe.'**
  String get premiumLegalWeb;

  /// No description provided for @premiumTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get premiumTerms;

  /// No description provided for @premiumPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get premiumPrivacy;

  /// No description provided for @premiumUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Premium'**
  String get premiumUnlock;

  /// No description provided for @premiumBadge.
  ///
  /// In en, this message translates to:
  /// **'PREMIUM'**
  String get premiumBadge;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @accountSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep Premium on every phone'**
  String get accountSignInTitle;

  /// No description provided for @accountSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Use your email to keep Premium and your purchases on any phone you use. We\'ll send you a 6-digit code, no password needed.'**
  String get accountSignInBody;

  /// No description provided for @accountEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get accountEmailLabel;

  /// No description provided for @accountSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get accountSendCode;

  /// No description provided for @accountCodeSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {email}.'**
  String accountCodeSent(String email);

  /// No description provided for @accountCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get accountCodeLabel;

  /// No description provided for @accountVerify.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountVerify;

  /// No description provided for @accountChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get accountChangeEmail;

  /// No description provided for @accountInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get accountInvalidEmail;

  /// No description provided for @accountInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That code didn\'t work. Check it and try again.'**
  String get accountInvalidCode;

  /// No description provided for @accountSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the code. Check the email address and your connection.'**
  String get accountSendFailed;

  /// No description provided for @accountErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get accountErrorGeneric;

  /// No description provided for @accountSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String accountSignedInAs(String email);

  /// No description provided for @accountSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// No description provided for @accountSignedIn.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed in.'**
  String get accountSignedIn;

  /// No description provided for @accountUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Sign-in isn\'t set up in this version of the app.'**
  String get accountUnavailable;

  /// No description provided for @accountMembershipTitle.
  ///
  /// In en, this message translates to:
  /// **'Membership'**
  String get accountMembershipTitle;

  /// No description provided for @accountFreePlan.
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get accountFreePlan;

  /// No description provided for @accountPremiumPlan.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get accountPremiumPlan;

  /// No description provided for @accountSeePremium.
  ///
  /// In en, this message translates to:
  /// **'See Premium'**
  String get accountSeePremium;

  /// No description provided for @accountOwnedAddOns.
  ///
  /// In en, this message translates to:
  /// **'Your add-ons'**
  String get accountOwnedAddOns;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get authHaveAccount;

  /// No description provided for @premiumUnlockDetails.
  ///
  /// In en, this message translates to:
  /// **'The full details are part of Premium.'**
  String get premiumUnlockDetails;

  /// No description provided for @premiumUnlockShort.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get premiumUnlockShort;

  /// No description provided for @accountDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDeleteButton;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and every birth profile saved on this device and in the cloud. It can\'t be undone.'**
  String get accountDeleteBody;

  /// No description provided for @accountDeleteSubscriptionWarning.
  ///
  /// In en, this message translates to:
  /// **'Your Premium subscription is billed by the App Store or Google Play and won\'t stop by itself. Cancel it there first with Manage subscription.'**
  String get accountDeleteSubscriptionWarning;

  /// No description provided for @accountDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get accountDeleteConfirm;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account and data have been deleted.'**
  String get accountDeleted;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete your account. Check your connection and try again.'**
  String get accountDeleteFailed;

  /// No description provided for @reportKundaliTitle.
  ///
  /// In en, this message translates to:
  /// **'Detailed Kundali analysis report'**
  String get reportKundaliTitle;

  /// No description provided for @reportIntro.
  ///
  /// In en, this message translates to:
  /// **'This report reads your birth chart in order: your nature, the planets and the houses they occupy, yogas, planetary periods, doshas, remedies and numerology.'**
  String get reportIntro;

  /// No description provided for @reportNatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Your nature'**
  String get reportNatureTitle;

  /// No description provided for @reportLagnaHeading.
  ///
  /// In en, this message translates to:
  /// **'Ascendant (Lagna) in {sign}'**
  String reportLagnaHeading(String sign);

  /// No description provided for @reportMoonHeading.
  ///
  /// In en, this message translates to:
  /// **'Moon in {sign}'**
  String reportMoonHeading(String sign);

  /// No description provided for @reportLagnaTraits.
  ///
  /// In en, this message translates to:
  /// **'{sign, select, Aries{Energetic, direct and quick to act. You lead from the front, enjoy challenges and do best when you can start things your own way.} Taurus{Steady, patient and practical. You value comfort, loyalty and security, and build slowly but lastingly.} Gemini{Curious, talkative and adaptable. You learn fast, enjoy variety and do well in work that uses words, ideas and contacts.} Cancer{Caring, sensitive and protective. Home and family matter deeply to you, and you read people\'s moods well.} Leo{Confident, warm and generous. You like to be seen, take responsibility naturally and inspire loyalty in others.} Virgo{Careful, analytical and helpful. You notice details, like order and improve whatever you work on.} Libra{Balanced, polite and sociable. You seek harmony and fairness and work best in partnership.} Scorpio{Intense, private and determined. You feel deeply, research thoroughly and do not give up easily.} Sagittarius{Optimistic, honest and freedom-loving. You are drawn to learning, travel, faith and big ideas.} Capricorn{Disciplined, ambitious and responsible. You work patiently towards long-term goals and gain with age.} Aquarius{Independent, thoughtful and humanitarian. You think differently, value friendship and work for larger causes.} Pisces{Gentle, imaginative and intuitive. You are compassionate, spiritual and drawn to art, service or healing.} other{{sign}}}'**
  String reportLagnaTraits(String sign);

  /// No description provided for @reportMoonTraits.
  ///
  /// In en, this message translates to:
  /// **'{sign, select, Aries{Your mind is quick and restless. You react fast, feel strongly in the moment and recover just as fast.} Taurus{Your mind is calm and your moods are stable. Comfort, nature and secure routines keep you content.} Gemini{Your mind is lively and curious. Conversation, reading and variety feed your emotional well-being.} Cancer{Your feelings run deep and you are nurturing by nature. You need a secure home and close bonds to feel settled.} Leo{You need warmth, respect and appreciation. You are generous with your feelings and proud of those you love.} Virgo{Your mind is practical and analytical. You feel best when life is organised, but should avoid over-worrying.} Libra{You seek emotional balance and harmony. Relationships, beauty and fair dealing keep your mind at ease.} Scorpio{Your emotions are strong and private. You are loyal and perceptive, and need trust before you open up.} Sagittarius{Your mind is hopeful and philosophical. Freedom, learning and a sense of purpose lift your mood.} Capricorn{You are emotionally reserved and practical. Reaching goals and being dependable gives you peace of mind.} Aquarius{Your mind is detached and inventive. You value friends and ideas, and need space to be yourself.} Pisces{You are deeply sensitive and empathetic. Quiet time, music, prayer or creative work restore your mind.} other{{sign}}}'**
  String reportMoonTraits(String sign);

  /// No description provided for @reportPlanetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Planets in your houses'**
  String get reportPlanetsTitle;

  /// No description provided for @reportPlanetHouse.
  ///
  /// In en, this message translates to:
  /// **'{planet} in house {house}'**
  String reportPlanetHouse(String planet, int house);

  /// No description provided for @reportPlanetEffect.
  ///
  /// In en, this message translates to:
  /// **'Brings {qualities} into {area}.'**
  String reportPlanetEffect(String qualities, String area);

  /// No description provided for @reportPlanetQualities.
  ///
  /// In en, this message translates to:
  /// **'{planet, select, sun{confidence, authority and vitality} moon{emotions, care and public connection} mars{energy, courage and drive} mercury{intellect, communication and skill} jupiter{wisdom, growth and good fortune} venus{love, comfort and creativity} saturn{discipline, patience and hard lessons} rahu{ambition, unusual paths and restlessness} ketu{detachment, insight and spiritual focus} other{{planet}}}'**
  String reportPlanetQualities(String planet);

  /// No description provided for @reportDignity.
  ///
  /// In en, this message translates to:
  /// **'{dignity, select, exalted{Exalted: at its strongest} debilitated{Debilitated: weaker, needs support} own{In its own sign: strong and steady} other{{dignity}}}'**
  String reportDignity(String dignity);

  /// No description provided for @reportDashaTheme.
  ///
  /// In en, this message translates to:
  /// **'{planet, select, sun{A period of recognition, responsibility and self-assertion. Authority figures, government and father matter more. Avoid ego clashes.} moon{A period of feelings, family and public contact. Home, mother and travel come forward. Keep routines steady to stay balanced.} mars{A period of action, courage and competition. Good for property, sport and bold moves. Avoid haste, anger and accidents.} mercury{A period of learning, trade and communication. Good for study, business, writing and networking. Avoid scattering your energy.} jupiter{A period of growth, wisdom and blessings. Good for education, children, marriage and spiritual life. Avoid overconfidence.} venus{A period of comfort, relationships and creativity. Good for marriage, art, vehicles and home. Avoid overindulgence.} saturn{A period of hard work, patience and lasting results. Rewards come slowly but surely. Avoid shortcuts and keep discipline.} rahu{A period of ambition, change and unusual opportunities, often abroad or through technology. Avoid confusion and risky shortcuts.} ketu{A period of detachment, research and spiritual growth. Material matters may feel uncertain. Good for meditation and inner work.} other{{planet}}}'**
  String reportDashaTheme(String planet);

  /// No description provided for @reportAntardashaTitle.
  ///
  /// In en, this message translates to:
  /// **'Sub-periods of the current Mahadasha'**
  String get reportAntardashaTitle;

  /// No description provided for @reportCompatTitle.
  ///
  /// In en, this message translates to:
  /// **'Detailed Compatibility analysis report'**
  String get reportCompatTitle;

  /// No description provided for @reportCompatIntro.
  ///
  /// In en, this message translates to:
  /// **'This report compares {bride} and {groom} through traditional Ashtakoota Guna Milan, the Manglik check and each person\'s Moon chart.'**
  String reportCompatIntro(String bride, String groom);

  /// No description provided for @reportCompatCharts.
  ///
  /// In en, this message translates to:
  /// **'The two charts'**
  String get reportCompatCharts;

  /// No description provided for @reportCompatBand.
  ///
  /// In en, this message translates to:
  /// **'{band, select, excellent{Excellent match. Scores of 28 and above are traditionally considered very favourable.} good{Good match. Scores from 24 to 27.5 are traditionally considered favourable.} average{Acceptable match. Scores from 18 to 23.5 meet the traditional minimum; review the weaker Kootas below.} low{Below the traditional minimum of 18. Many families consult an astrologer and study the full charts before deciding.} other{{band}}}'**
  String reportCompatBand(String band);

  /// No description provided for @reportKootaArea.
  ///
  /// In en, this message translates to:
  /// **'{koota, select, varna{Work temperament and spiritual outlook} vashya{Mutual attraction and influence} tara{Health and fortune after marriage} yoni{Physical and intimate harmony} grahaMaitri{Mental wavelength and friendship} gana{Temperament and behaviour} bhakoot{Family welfare, finances and growth} nadi{Health and children} other{{koota}}}'**
  String reportKootaArea(String koota);

  /// No description provided for @reportKootaLevel.
  ///
  /// In en, this message translates to:
  /// **'{level, select, full{Full points} partial{Partial} none{No points} other{{level}}}'**
  String reportKootaLevel(String level);

  /// No description provided for @reportColKoota.
  ///
  /// In en, this message translates to:
  /// **'Koota'**
  String get reportColKoota;

  /// No description provided for @reportColPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get reportColPoints;

  /// No description provided for @reportColArea.
  ///
  /// In en, this message translates to:
  /// **'What it shows'**
  String get reportColArea;

  /// No description provided for @reportColResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get reportColResult;

  /// No description provided for @reportCompatStrengths.
  ///
  /// In en, this message translates to:
  /// **'Strengths'**
  String get reportCompatStrengths;

  /// No description provided for @reportCompatWatch.
  ///
  /// In en, this message translates to:
  /// **'Areas to work on'**
  String get reportCompatWatch;

  /// No description provided for @reportCompatRemediesTitle.
  ///
  /// In en, this message translates to:
  /// **'Traditional remedies'**
  String get reportCompatRemediesTitle;

  /// No description provided for @reportCompatRemedy.
  ///
  /// In en, this message translates to:
  /// **'{flag, select, nadi{Nadi dosha: traditionally addressed with Mahamrityunjaya mantra japa, a Nadi dosha nivaran puja, or charity of grain and gold. Some traditions cancel it when the Moon signs or Nakshatra padas differ.} bhakoot{Bhakoot dosha: traditionally eased when the lords of both Moon signs are the same or friends, and through worship of Shiva and Parvati or Lakshmi and Narayan.} other{{flag}}}'**
  String reportCompatRemedy(String flag);

  /// No description provided for @vastuPlansCta.
  ///
  /// In en, this message translates to:
  /// **'Analyse my home plan'**
  String get vastuPlansCta;

  /// No description provided for @vastuPlansTitle.
  ///
  /// In en, this message translates to:
  /// **'Home Vastu analysis'**
  String get vastuPlansTitle;

  /// No description provided for @vastuPlansSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload your house plan for a Vastu score, doshas, remedies and a detailed report.'**
  String get vastuPlansSubtitle;

  /// No description provided for @vastuPlansEmpty.
  ///
  /// In en, this message translates to:
  /// **'No properties yet. Add your home, office or shop to begin.'**
  String get vastuPlansEmpty;

  /// No description provided for @vastuPlansAdd.
  ///
  /// In en, this message translates to:
  /// **'Add property'**
  String get vastuPlansAdd;

  /// No description provided for @vastuPlanNew.
  ///
  /// In en, this message translates to:
  /// **'New property'**
  String get vastuPlanNew;

  /// No description provided for @vastuPlanEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get vastuPlanEdit;

  /// No description provided for @vastuPlanName.
  ///
  /// In en, this message translates to:
  /// **'Property name'**
  String get vastuPlanName;

  /// No description provided for @vastuPlanNameHint.
  ///
  /// In en, this message translates to:
  /// **'Home, office, shop…'**
  String get vastuPlanNameHint;

  /// No description provided for @vastuPlanImageTitle.
  ///
  /// In en, this message translates to:
  /// **'House plan'**
  String get vastuPlanImageTitle;

  /// No description provided for @vastuPlanImageHint.
  ///
  /// In en, this message translates to:
  /// **'Add a photo or screenshot of the floor plan. You can also continue without one and mark rooms on a blank square.'**
  String get vastuPlanImageHint;

  /// No description provided for @vastuPlanChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get vastuPlanChoosePhoto;

  /// No description provided for @vastuPlanReplacePhoto.
  ///
  /// In en, this message translates to:
  /// **'Replace photo'**
  String get vastuPlanReplacePhoto;

  /// No description provided for @vastuPlanTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get vastuPlanTakePhoto;

  /// No description provided for @vastuPlanStepEntrance.
  ///
  /// In en, this message translates to:
  /// **'Entrance'**
  String get vastuPlanStepEntrance;

  /// No description provided for @vastuPlanStepRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get vastuPlanStepRooms;

  /// No description provided for @vastuPlanStepOutline.
  ///
  /// In en, this message translates to:
  /// **'Outline'**
  String get vastuPlanStepOutline;

  /// No description provided for @vastuPlanTapEntrance.
  ///
  /// In en, this message translates to:
  /// **'Tap the exact spot of the main door on the plan.'**
  String get vastuPlanTapEntrance;

  /// No description provided for @vastuPlanTapRooms.
  ///
  /// In en, this message translates to:
  /// **'Pick a room, then tap where it is on the plan. Tap a marker again to remove it.'**
  String get vastuPlanTapRooms;

  /// No description provided for @vastuPlanOutlineHelp.
  ///
  /// In en, this message translates to:
  /// **'Move the sliders until the box matches the outer walls of the house.'**
  String get vastuPlanOutlineHelp;

  /// No description provided for @vastuPlanOutlineWidth.
  ///
  /// In en, this message translates to:
  /// **'Left and right walls'**
  String get vastuPlanOutlineWidth;

  /// No description provided for @vastuPlanOutlineHeight.
  ///
  /// In en, this message translates to:
  /// **'Top and bottom walls'**
  String get vastuPlanOutlineHeight;

  /// No description provided for @vastuPlanCutCorners.
  ///
  /// In en, this message translates to:
  /// **'Missing or cut corners'**
  String get vastuPlanCutCorners;

  /// No description provided for @vastuPlanDoorSide.
  ///
  /// In en, this message translates to:
  /// **'The main door is on this side of the plan'**
  String get vastuPlanDoorSide;

  /// No description provided for @vastuPlanFacing.
  ///
  /// In en, this message translates to:
  /// **'Main door faces {degrees}° · {direction}'**
  String vastuPlanFacing(String degrees, String direction);

  /// No description provided for @vastuPlanFacingHelp.
  ///
  /// In en, this message translates to:
  /// **'Stand in the doorway looking out and read the compass, or enter the degree from your property papers.'**
  String get vastuPlanFacingHelp;

  /// No description provided for @vastuPlanUseCompass.
  ///
  /// In en, this message translates to:
  /// **'Use compass'**
  String get vastuPlanUseCompass;

  /// No description provided for @vastuPlanCompassUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This device has no compass. Enter the degree instead.'**
  String get vastuPlanCompassUnavailable;

  /// No description provided for @vastuPlanSave.
  ///
  /// In en, this message translates to:
  /// **'Save and analyse'**
  String get vastuPlanSave;

  /// No description provided for @vastuPlanDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete property'**
  String get vastuPlanDelete;

  /// No description provided for @vastuPlanDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {name} and its analysis?'**
  String vastuPlanDeleteConfirm(String name);

  /// No description provided for @vastuBrahmasthan.
  ///
  /// In en, this message translates to:
  /// **'Brahmasthan (centre)'**
  String get vastuBrahmasthan;

  /// No description provided for @vastuScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Vastu score'**
  String get vastuScoreTitle;

  /// No description provided for @vastuEntranceResult.
  ///
  /// In en, this message translates to:
  /// **'Main entrance {pada}'**
  String vastuEntranceResult(String pada);

  /// No description provided for @vastuDoshaCounts.
  ///
  /// In en, this message translates to:
  /// **'Major doshas: {major} · Minor: {minor}'**
  String vastuDoshaCounts(int major, int minor);

  /// No description provided for @vastuDoshasTitle.
  ///
  /// In en, this message translates to:
  /// **'Doshas found'**
  String get vastuDoshasTitle;

  /// No description provided for @vastuDoshasNone.
  ///
  /// In en, this message translates to:
  /// **'No doshas found in what you marked.'**
  String get vastuDoshasNone;

  /// No description provided for @vastuDoshaEntrance.
  ///
  /// In en, this message translates to:
  /// **'Main entrance in {pada}, a traditionally inauspicious pada'**
  String vastuDoshaEntrance(String pada);

  /// No description provided for @vastuDoshaRoom.
  ///
  /// In en, this message translates to:
  /// **'{room} in {zone}'**
  String vastuDoshaRoom(String room, String zone);

  /// No description provided for @vastuDoshaCorner.
  ///
  /// In en, this message translates to:
  /// **'{corner} corner is cut or missing'**
  String vastuDoshaCorner(String corner);

  /// No description provided for @vastuDoshaZoneTheme.
  ///
  /// In en, this message translates to:
  /// **'This zone governs: {theme}.'**
  String vastuDoshaZoneTheme(String theme);

  /// No description provided for @vastuDoshaCentre.
  ///
  /// In en, this message translates to:
  /// **'The Brahmasthan should stay open, light and free of heavy construction.'**
  String get vastuDoshaCentre;

  /// No description provided for @vastuPlacementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Room placements'**
  String get vastuPlacementsTitle;

  /// No description provided for @vastuGridTitle.
  ///
  /// In en, this message translates to:
  /// **'Vastu grid (16 zones)'**
  String get vastuGridTitle;

  /// No description provided for @vastuGridHelp.
  ///
  /// In en, this message translates to:
  /// **'Tap any zone on the plan to see what it governs.'**
  String get vastuGridHelp;

  /// No description provided for @vastuRemediesTitle.
  ///
  /// In en, this message translates to:
  /// **'Dosh nivaran: remedies and upay'**
  String get vastuRemediesTitle;

  /// No description provided for @vastuRemediesIntro.
  ///
  /// In en, this message translates to:
  /// **'Remedies for each dosha are shown with it above.'**
  String get vastuRemediesIntro;

  /// No description provided for @vastuRemedyLabel.
  ///
  /// In en, this message translates to:
  /// **'Remedy (upay)'**
  String get vastuRemedyLabel;

  /// No description provided for @vastuMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Better zones: {zones}'**
  String vastuMoveTo(String zones);

  /// No description provided for @vastuGeneralUpayTitle.
  ///
  /// In en, this message translates to:
  /// **'General upay for every home'**
  String get vastuGeneralUpayTitle;

  /// No description provided for @vastuGeneralUpay.
  ///
  /// In en, this message translates to:
  /// **'Keep the northeast clean and light, and the Brahmasthan open and uncluttered. Light a diya in the evening, let in fresh air and morning sunlight, and repair leaks and broken items quickly. Mop with a little sea salt in the water once a week. A tulsi plant near the entrance or in the northeast is traditional.'**
  String get vastuGeneralUpay;

  /// No description provided for @vastuReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Detailed Vastu report'**
  String get vastuReportTitle;

  /// No description provided for @vastuReportPitch.
  ///
  /// In en, this message translates to:
  /// **'A complete PDF for this property: your plan with the 16-zone grid, every zone, all doshas with remedies, and placement suggestions.'**
  String get vastuReportPitch;

  /// No description provided for @vastuReportOnePerProperty.
  ///
  /// In en, this message translates to:
  /// **'One purchase covers this property. Each property needs its own report.'**
  String get vastuReportOnePerProperty;

  /// No description provided for @vastuReportBuy.
  ///
  /// In en, this message translates to:
  /// **'Get report · {price}'**
  String vastuReportBuy(String price);

  /// No description provided for @vastuReportUseCredit.
  ///
  /// In en, this message translates to:
  /// **'Use your unused report'**
  String get vastuReportUseCredit;

  /// No description provided for @vastuReportDownload.
  ///
  /// In en, this message translates to:
  /// **'Download report'**
  String get vastuReportDownload;

  /// No description provided for @vastuReportUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Reports can\'t be bought right now. Please try again later.'**
  String get vastuReportUnavailable;

  /// No description provided for @vastuReportUnable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the report. Please try again.'**
  String get vastuReportUnable;

  /// No description provided for @vastuReportZonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Zone by zone'**
  String get vastuReportZonesTitle;

  /// No description provided for @vastuReportZoneColumn.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get vastuReportZoneColumn;

  /// No description provided for @vastuReportThemeColumn.
  ///
  /// In en, this message translates to:
  /// **'Governs'**
  String get vastuReportThemeColumn;

  /// No description provided for @vastuReportDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Vastu is a traditional practice. This analysis is guidance based on what you marked; it is not structural, legal or financial advice.'**
  String get vastuReportDisclaimer;

  /// No description provided for @vastuCornerName.
  ///
  /// In en, this message translates to:
  /// **'{corner, select, ne{Northeast} se{Southeast} sw{Southwest} nw{Northwest} other{{corner}}}'**
  String vastuCornerName(String corner);

  /// No description provided for @vastuFit.
  ///
  /// In en, this message translates to:
  /// **'{fit, select, ideal{Ideal} acceptable{Acceptable} avoid{Avoid} other{{fit}}}'**
  String vastuFit(String fit);

  /// No description provided for @vastuPlanSide.
  ///
  /// In en, this message translates to:
  /// **'{side, select, top{Top} right{Right} bottom{Bottom} left{Left} other{{side}}}'**
  String vastuPlanSide(String side);

  /// No description provided for @vastuSeverity.
  ///
  /// In en, this message translates to:
  /// **'{severity, select, major{Major} minor{Minor} other{{severity}}}'**
  String vastuSeverity(String severity);

  /// No description provided for @vastuScoreBand.
  ///
  /// In en, this message translates to:
  /// **'{band, select, excellent{Excellent. The plan follows Vastu closely.} good{Good. A few placements could be improved.} average{Average. Some important doshas need attention.} attention{Needs attention. Several major doshas; remedies are strongly suggested.} other{{band}}}'**
  String vastuScoreBand(String band);

  /// No description provided for @vastuRoomName.
  ///
  /// In en, this message translates to:
  /// **'{room, select, kitchen{Kitchen} masterBedroom{Master bedroom} bedroom{Bedroom} childrenRoom{Children\'s room} guestRoom{Guest room} living{Living room} dining{Dining} pooja{Pooja room} study{Study} office{Office} toilet{Toilet} bathroom{Bathroom} store{Store room} staircase{Staircase} undergroundWater{Underground water tank} overheadTank{Overhead water tank} septicTank{Septic tank} parking{Parking} cashLocker{Cash locker} openSpace{Open space} other{{room}}}'**
  String vastuRoomName(String room);

  /// No description provided for @vastuRemedyEntrance.
  ///
  /// In en, this message translates to:
  /// **'{side, select, n{North door: keep it bright and clutter-free, fix a brass or green threshold strip, place a Swastik or Om above the door and hang a toran of fresh mango leaves. Some traditions add a Vastu pyramid on the inner side.} e{East door: keep the threshold clean and lit at sunrise, fix a copper strip on the threshold and hang a Surya symbol or toran above the door.} s{South door: fix a brass or lead strip on the threshold, place a Panchmukhi Hanuman image above the door facing out, and keep the door solid and well kept. Red or maroon tones help.} w{West door: fix a brass threshold strip, place a Varun yantra or a metal wind chime near the door, and keep the entrance well lit with no broken fittings.} other{{side}}}'**
  String vastuRemedyEntrance(String side);

  /// No description provided for @vastuRemedyCorner.
  ///
  /// In en, this message translates to:
  /// **'{corner, select, ne{Keep this area clean and light. Place a Vastu or Shri yantra and a crystal or brass pyramid along the cut, or a mirror on the adjoining wall to visually extend it. Light a lamp here daily.} se{Place a red lamp or bulb in the corner and keep it lit in the evening. A copper pyramid or Agni yantra is commonly used.} sw{Strengthen the corner with heavy furniture or storage nearby, and place a brass or lead helix or pyramid. Avoid water and open space here.} nw{Hang a metal wind chime and place a brass pyramid or Chandra yantra in the corner. Keep the area clean and airy.} other{{corner}}}'**
  String vastuRemedyCorner(String corner);

  /// No description provided for @vastuRemedyRoom.
  ///
  /// In en, this message translates to:
  /// **'{room, select, kitchen{Cook facing east if you can and keep the stove in the southeast part of the kitchen. Don\'t place the stove and sink side by side. Use red, orange or pink tones; a copper pyramid or Agni yantra is traditional.} masterBedroom{Sleep with your head to the south and keep the bed in the southwest part of the room. Use earthy colours, keep heavy furniture along the south and west walls, and avoid mirrors facing the bed.} bedroom{Keep the bed against the south or west wall with your head to the south or east. Avoid sleeping under a beam and use calm, light colours.} childrenRoom{Place the study table so the child faces east or north. Keep the room tidy and well lit, in light green, blue or cream.} guestRoom{Keep the room simple and uncluttered, with the bed in its southwest part. A bowl of rock salt helps keep the energy fresh.} living{Keep the north and east sides light and open, place heavy sofas along the south and west walls, and add fresh flowers and good lighting.} dining{Place the dining table in the west part of the room and eat facing east or north. Keep a bowl of fresh fruit on the table.} pooja{Place idols so you pray facing east or north, keep the space spotless, and never put it under a staircase or against a toilet wall. Light a lamp daily. A small altar in the northeast of the room also helps.} study{Sit facing east or north with a solid wall behind you. Keep the desk uncluttered and well lit; a crystal globe or Saraswati image is traditional.} office{Sit facing north or east with a solid wall behind you. Keep important files and cash in the southwest and avoid sitting under a beam.} toilet{Keep the door closed and the lid down, place a bowl of sea salt or camphor inside and change it weekly, and keep it dry and well ventilated. Many consultants also use a Vastu strip or brass helix. If there is another toilet, prefer that one.} bathroom{Keep it dry and well ventilated, fix dripping taps, keep a little sea salt in a corner and keep the door closed when not in use.} store{Keep heavy storage along the south and west walls, clear out broken or unused items, and keep the room dry.} staircase{A staircase should turn clockwise as you go up. If it is in the northeast or centre, keep the area under it empty and clean and place a brass pyramid at its base.} undergroundWater{Keep the tank covered, clean and leak-free, and the walls around it dry. A Varun yantra nearby is traditional. Plan to move it to the north or northeast when you renovate.} overheadTank{Raise the tank on a platform at least two feet above the roof, keep it in light colours and fix leaks quickly.} septicTank{Keep it sealed, leak-free and clear of the compound wall. A copper strip or Vastu pyramid nearby is traditionally used.} parking{Keep the parking well lit with vehicles facing north or east. Avoid heavy vehicles in the northeast.} cashLocker{Place the locker against the south wall so it opens to the north. Keep a Shri or Kuber yantra inside and keep it clean and organised.} openSpace{Keep this space clean and clutter-free and add tulsi or flowering plants. Avoid heavy items here; open space suits the north, east and northeast best.} other{{room}}}'**
  String vastuRemedyRoom(String room);

  /// No description provided for @vastuCompassManual.
  ///
  /// In en, this message translates to:
  /// **'Drag the slider to turn the dial and explore each direction.'**
  String get vastuCompassManual;

  /// No description provided for @festivalTapForGuide.
  ///
  /// In en, this message translates to:
  /// **'Tap a festival or vrat for its puja vidhi, aarti, and do\'s and don\'ts.'**
  String get festivalTapForGuide;

  /// No description provided for @pujaGuideTab.
  ///
  /// In en, this message translates to:
  /// **'{tab, select, about{About} vidhi{Puja vidhi} aarti{Aarti} other{{tab}}}'**
  String pujaGuideTab(String tab);

  /// No description provided for @pujaGuideSection.
  ///
  /// In en, this message translates to:
  /// **'{section, select, about{What it is and why it matters} story{Vrat katha} benefits{Benefits} dos{Do\'s} donts{Don\'ts} fasting{Fasting} samagri{Puja samagri} steps{Step-by-step puja vidhi} mantras{Mantras} timing{Best time for puja} other{{section}}}'**
  String pujaGuideSection(String section);

  /// No description provided for @pujaGuideDeity.
  ///
  /// In en, this message translates to:
  /// **'Deity: {deity}'**
  String pujaGuideDeity(String deity);

  /// No description provided for @pujaGuideSamagriProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} ready'**
  String pujaGuideSamagriProgress(int done, int total);

  /// No description provided for @pujaGuideStepsPreview.
  ///
  /// In en, this message translates to:
  /// **'{count} steps in all, with mantras and their meanings, the vrat katha and the best puja time at your place.'**
  String pujaGuideStepsPreview(int count);

  /// No description provided for @pujaGuideTimingAt.
  ///
  /// In en, this message translates to:
  /// **'For {date} in {place}'**
  String pujaGuideTimingAt(String date, String place);

  /// No description provided for @pujaGuideYourLocation.
  ///
  /// In en, this message translates to:
  /// **'your location'**
  String get pujaGuideYourLocation;

  /// No description provided for @pujaGuideWindow.
  ///
  /// In en, this message translates to:
  /// **'{rule, select, morning{Morning (pratah kaal)} midday{Midday (madhyahna)} pradosh{Evening (pradosh kaal)} nishita{Midnight (nishita kaal)} moonrise{After moonrise} other{{rule}}}'**
  String pujaGuideWindow(String rule);

  /// No description provided for @pujaGuideMoonrise.
  ///
  /// In en, this message translates to:
  /// **'Moonrise at {time}. Offer arghya to the Moon and break the fast after it.'**
  String pujaGuideMoonrise(String time);

  /// No description provided for @pujaGuideMoonriseUnknown.
  ///
  /// In en, this message translates to:
  /// **'The moonrise time isn\'t available for this place.'**
  String get pujaGuideMoonriseUnknown;

  /// No description provided for @pujaGuideAvoid.
  ///
  /// In en, this message translates to:
  /// **'Avoid starting the puja in these periods'**
  String get pujaGuideAvoid;

  /// No description provided for @pujaGuidePeriod.
  ///
  /// In en, this message translates to:
  /// **'{period, select, rahuKaal{Rahu Kaal} yamaganda{Yamaganda} gulika{Gulika Kaal} other{{period}}}'**
  String pujaGuidePeriod(String period);

  /// No description provided for @pujaGuideClash.
  ///
  /// In en, this message translates to:
  /// **'Part of this window falls in {period}; begin the puja outside it.'**
  String pujaGuideClash(String period);

  /// No description provided for @pujaGuideScript.
  ///
  /// In en, this message translates to:
  /// **'{script, select, devanagari{Devanagari} latin{English letters} other{{script}}}'**
  String pujaGuideScript(String script);

  /// No description provided for @pujaGuideTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get pujaGuideTextSize;

  /// No description provided for @pujaGuideNoAarti.
  ///
  /// In en, this message translates to:
  /// **'No aarti is traditionally sung for this observance. Spend the time in quiet prayer and remembrance.'**
  String get pujaGuideNoAarti;

  /// No description provided for @pujaGuideDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Customs differ between regions and families. Where they differ, follow your family tradition and your purohit.'**
  String get pujaGuideDisclaimer;

  /// No description provided for @pujaGuideUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The puja guide couldn\'t be loaded.'**
  String get pujaGuideUnavailable;

  /// No description provided for @pujaGuideLanguageNote.
  ///
  /// In en, this message translates to:
  /// **'This guide is shown in English for now.'**
  String get pujaGuideLanguageNote;

  /// No description provided for @planetShort.
  ///
  /// In en, this message translates to:
  /// **'{planet, select, Sun{Su} Moon{Mo} Mars{Ma} Mercury{Me} Jupiter{Ju} Venus{Ve} Saturn{Sa} Rahu{Ra} Ketu{Ke} other{{planet}}}'**
  String planetShort(String planet);

  /// No description provided for @chartRetroShort.
  ///
  /// In en, this message translates to:
  /// **'R'**
  String get chartRetroShort;

  /// No description provided for @chartHouseTitle.
  ///
  /// In en, this message translates to:
  /// **'House {house} · {sign}'**
  String chartHouseTitle(int house, String sign);

  /// No description provided for @chartHouseEmpty.
  ///
  /// In en, this message translates to:
  /// **'No planets in this house.'**
  String get chartHouseEmpty;

  /// No description provided for @chartTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a house to see its planets, degrees and nakshatras.'**
  String get chartTapHint;

  /// No description provided for @chartVargaChip.
  ///
  /// In en, this message translates to:
  /// **'{varga, select, d1{D1} moon{Moon} d9{D9} d10{D10} d7{D7} d2{D2} d3{D3} d4{D4} d12{D12} d16{D16} d20{D20} d24{D24} d27{D27} d30{D30} d40{D40} d45{D45} d60{D60} other{{varga}}}'**
  String chartVargaChip(String varga);

  /// No description provided for @chartVargaName.
  ///
  /// In en, this message translates to:
  /// **'{varga, select, d1{Rashi chart (D1)} moon{Chandra chart (Moon as Lagna)} d9{Navamsa (D9)} d10{Dashamsha (D10)} d7{Saptamsha (D7)} d2{Hora (D2)} d3{Drekkana (D3)} d4{Chaturthamsha (D4)} d12{Dwadashamsha (D12)} d16{Shodashamsha (D16)} d20{Vimshamsha (D20)} d24{Chaturvimshamsha (D24)} d27{Bhamsha (D27)} d30{Trimshamsha (D30)} d40{Khavedamsha (D40)} d45{Akshavedamsha (D45)} d60{Shashtiamsha (D60)} other{{varga}}}'**
  String chartVargaName(String varga);

  /// No description provided for @chartVargaAbout.
  ///
  /// In en, this message translates to:
  /// **'{varga, select, d1{Your birth chart: the planets in their signs, with whole-sign houses from your Lagna.} moon{Your birth chart read from the Moon\'s sign. Used for the mind and emotions, and for Gochar and Sade Sati.} d9{Marriage, the spouse, dharma and the inner strength of each planet.} d10{Career, profession, status and achievements.} d7{Children, progeny and creative legacy.} d2{Wealth, savings and the resources you build. Planets fall in Leo (the Sun\'s hora) or Cancer (the Moon\'s hora).} d3{Siblings, courage, initiative and self-effort.} d4{Home, property, vehicles and fortune in settled life.} d12{Parents, ancestry and what you inherit.} d16{Vehicles, comforts and everyday happiness.} d20{Spiritual practice, worship and devotion.} d24{Education, learning and knowledge.} d27{Strengths and weaknesses, and overall stamina.} d30{Misfortunes, illness and hidden challenges to guard against.} d40{Auspicious and inauspicious effects from the mother\'s line.} d45{Character and conduct, and effects from the father\'s line.} d60{Past-life karma, used to fine-tune the whole chart.} other{{varga}}}'**
  String chartVargaAbout(String varga);

  /// No description provided for @chartVargaPrecision.
  ///
  /// In en, this message translates to:
  /// **'This chart changes every few minutes of birth time, so trust it only with an exact birth time.'**
  String get chartVargaPrecision;

  /// No description provided for @rashifalTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Horoscope'**
  String get rashifalTitle;

  /// No description provided for @rashifalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Horoscope for all 12 Moon signs, from today to the whole year'**
  String get rashifalSubtitle;

  /// No description provided for @rashifalPeriod.
  ///
  /// In en, this message translates to:
  /// **'{period, select, daily{Today} weekly{Week} monthly{Month} yearly{Year} other{{period}}}'**
  String rashifalPeriod(String period);

  /// No description provided for @rashifalOverall.
  ///
  /// In en, this message translates to:
  /// **'{level, select, great{An excellent stretch: plans move smoothly and support comes easily.} good{A good stretch: steady progress, with help when you ask.} mixed{A mixed stretch: some things flow, others need patience.} careful{A careful stretch: go slowly, double-check, and avoid big risks.} other{{level}}}'**
  String rashifalOverall(String level);

  /// No description provided for @rashifalArea.
  ///
  /// In en, this message translates to:
  /// **'{area, select, love{Love} career{Career} money{Money} health{Health} other{{area}}}'**
  String rashifalArea(String area);

  /// No description provided for @rashifalAreaLine.
  ///
  /// In en, this message translates to:
  /// **'{key, select, love_good{Warmth and understanding come easily; a good time to reach out.} love_mixed{Relationships ask for patience; listen more than you speak.} love_careful{Keep expectations gentle; avoid arguments over small things.} career_good{Work moves forward and effort is noticed.} career_mixed{Steady work pays; don\'t expect quick wins.} career_careful{Expect delays or pressure; finish what\'s pending before starting new.} money_good{Gains and good money decisions are favoured.} money_mixed{Keep spending balanced; review before you commit.} money_careful{Avoid lending, speculation and big purchases for now.} health_good{Energy is good; keep up healthy routines.} health_mixed{Rest well and don\'t overdo it.} health_careful{Take extra care of sleep, diet and stress.} other{{key}}}'**
  String rashifalAreaLine(String key);

  /// No description provided for @rashifalMoonFocus.
  ///
  /// In en, this message translates to:
  /// **'Today the Moon puts the focus on {theme}.'**
  String rashifalMoonFocus(String theme);

  /// No description provided for @rashifalLucky.
  ///
  /// In en, this message translates to:
  /// **'Lucky colour: {colour} · Lucky number: {number}'**
  String rashifalLucky(String colour, int number);

  /// No description provided for @rashifalColour.
  ///
  /// In en, this message translates to:
  /// **'{colour, select, orange{orange} white{white} red{red} green{green} yellow{yellow} pink{pink} blue{blue} other{{colour}}}'**
  String rashifalColour(String colour);

  /// No description provided for @rashifalGoodDays.
  ///
  /// In en, this message translates to:
  /// **'Best days: {days}'**
  String rashifalGoodDays(String days);

  /// No description provided for @rashifalKeyTransits.
  ///
  /// In en, this message translates to:
  /// **'Planets shaping this period'**
  String get rashifalKeyTransits;

  /// No description provided for @rashifalShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get rashifalShare;

  /// No description provided for @rashifalDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Rashifal is read from the Moon sign (Chandra rashi) by classical Gochar. It is general guidance; your full chart and dasha matter more.'**
  String get rashifalDisclaimer;

  /// No description provided for @todayWidgetRahuLabel.
  ///
  /// In en, this message translates to:
  /// **'Rahu Kaal'**
  String get todayWidgetRahuLabel;

  /// No description provided for @todayWidgetOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Open RV Astro Vastu to load today\'s Panchang.'**
  String get todayWidgetOpenApp;

  /// No description provided for @reminderMorningRashifalBody.
  ///
  /// In en, this message translates to:
  /// **'{sign} {stars} — {line} Rahu Kaal {rahuKaal}.'**
  String reminderMorningRashifalBody(
    String sign,
    String stars,
    String line,
    String rahuKaal,
  );

  /// No description provided for @shareButton.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareButton;

  /// No description provided for @shareFooter.
  ///
  /// In en, this message translates to:
  /// **'Made with RV Astro Vastu'**
  String get shareFooter;

  /// No description provided for @shareInvite.
  ///
  /// In en, this message translates to:
  /// **'Get your Rashifal, Kundali and Kundali matching free on RV Astro Vastu: {link}'**
  String shareInvite(String link);

  /// No description provided for @compatInviteFriend.
  ///
  /// In en, this message translates to:
  /// **'Invite a friend'**
  String get compatInviteFriend;

  /// No description provided for @aiTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask the AI astrologer'**
  String get aiTitle;

  /// No description provided for @aiIntro.
  ///
  /// In en, this message translates to:
  /// **'Ask anything about your chart: career, marriage, money, health or timing. Answers are based on your own Kundali, dasha and current transits.'**
  String get aiIntro;

  /// No description provided for @aiSuggestion.
  ///
  /// In en, this message translates to:
  /// **'{key, select, s1{What does my current dasha mean for my career?} s2{When is a good period for marriage?} s3{How is this year for money and savings?} s4{What is my biggest strength in my chart?} s5{Which remedy suits me right now?} other{{key}}}'**
  String aiSuggestion(String key);

  /// No description provided for @aiInputHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about your chart…'**
  String get aiInputHint;

  /// No description provided for @aiRemaining.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {limit} free questions left this month'**
  String aiRemaining(int remaining, int limit);

  /// No description provided for @aiPremiumUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Premium: unlimited questions'**
  String get aiPremiumUnlimited;

  /// No description provided for @aiThinking.
  ///
  /// In en, this message translates to:
  /// **'Reading your chart…'**
  String get aiThinking;

  /// No description provided for @aiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The AI astrologer is busy right now. Please try again in a minute.'**
  String get aiUnavailable;

  /// No description provided for @aiDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached today\'s fair-use limit. Ask again tomorrow.'**
  String get aiDailyLimit;

  /// No description provided for @aiDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'AI answers are guidance from your chart, not certainties. For health, legal or money decisions, also consult a professional.'**
  String get aiDisclaimer;

  /// No description provided for @aiNeedProfile.
  ///
  /// In en, this message translates to:
  /// **'Create your birth profile so the AI can read your chart.'**
  String get aiNeedProfile;

  /// No description provided for @remindersTransitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Planet changes for you'**
  String get remindersTransitsTitle;

  /// No description provided for @remindersTransitsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Saturn sign changes and Sade Sati for everyone; Jupiter, Rahu and Ketu with Premium'**
  String get remindersTransitsSubtitle;

  /// No description provided for @transitAlertBody.
  ///
  /// In en, this message translates to:
  /// **'House {house} from your Moon: {theme}. {tone} for you.'**
  String transitAlertBody(int house, String theme, String tone);

  /// No description provided for @transitSadeSatiStart.
  ///
  /// In en, this message translates to:
  /// **'Sade Sati begins: Saturn enters {sign}'**
  String transitSadeSatiStart(String sign);

  /// No description provided for @transitSadeSatiEnd.
  ///
  /// In en, this message translates to:
  /// **'Sade Sati ends: Saturn enters {sign}'**
  String transitSadeSatiEnd(String sign);

  /// No description provided for @babyNamesTitle.
  ///
  /// In en, this message translates to:
  /// **'Baby names by nakshatra'**
  String get babyNamesTitle;

  /// No description provided for @babyNamesIntro.
  ///
  /// In en, this message translates to:
  /// **'Traditionally a child\'s name begins with the syllable of the Moon\'s nakshatra pada at birth. Pick the nakshatra and pada to see its syllables and names.'**
  String get babyNamesIntro;

  /// No description provided for @babyNamesNakshatra.
  ///
  /// In en, this message translates to:
  /// **'Birth nakshatra'**
  String get babyNamesNakshatra;

  /// No description provided for @babyNamesPada.
  ///
  /// In en, this message translates to:
  /// **'Pada {pada}'**
  String babyNamesPada(int pada);

  /// No description provided for @babyNamesSyllables.
  ///
  /// In en, this message translates to:
  /// **'Naming syllables'**
  String get babyNamesSyllables;

  /// No description provided for @babyNamesGender.
  ///
  /// In en, this message translates to:
  /// **'{gender, select, all{All} m{Boy} f{Girl} other{{gender}}}'**
  String babyNamesGender(String gender);

  /// No description provided for @babyNamesNone.
  ///
  /// In en, this message translates to:
  /// **'No names in our list begin with this sound. Families often choose another syllable of the same nakshatra.'**
  String get babyNamesNone;

  /// No description provided for @babyNamesUseMine.
  ///
  /// In en, this message translates to:
  /// **'Use my nakshatra'**
  String get babyNamesUseMine;

  /// No description provided for @calendarView.
  ///
  /// In en, this message translates to:
  /// **'{view, select, list{List} month{Month} other{{view}}}'**
  String calendarView(String view);

  /// No description provided for @hinduMonthSystem.
  ///
  /// In en, this message translates to:
  /// **'{system, select, amanta{Amanta} purnimanta{Purnimanta} other{{system}}}'**
  String hinduMonthSystem(String system);

  /// No description provided for @hinduMonthName.
  ///
  /// In en, this message translates to:
  /// **'{month, select, chaitra{Chaitra} vaishakha{Vaishakha} jyeshtha{Jyeshtha} ashadha{Ashadha} shravana{Shravana} bhadrapada{Bhadrapada} ashvin{Ashvin} kartika{Kartika} margashirsha{Margashirsha} pausha{Pausha} magha{Magha} phalguna{Phalguna} other{{month}}}'**
  String hinduMonthName(String month);

  /// No description provided for @hinduMonthAdhik.
  ///
  /// In en, this message translates to:
  /// **'Adhik {month}'**
  String hinduMonthAdhik(String month);

  /// No description provided for @strengthTitle.
  ///
  /// In en, this message translates to:
  /// **'Ashtakavarga & Strength'**
  String get strengthTitle;

  /// No description provided for @strengthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where your chart is strong, house by house'**
  String get strengthSubtitle;

  /// No description provided for @strengthTab.
  ///
  /// In en, this message translates to:
  /// **'{tab, select, ashtakavarga{Ashtakavarga} shadbala{Planet strength} other{{tab}}}'**
  String strengthTab(String tab);

  /// No description provided for @savTitle.
  ///
  /// In en, this message translates to:
  /// **'Sarvashtakavarga'**
  String get savTitle;

  /// No description provided for @savIntro.
  ///
  /// In en, this message translates to:
  /// **'Points each house gets from all planets. 28 is average; 30 or more supports that house\'s matters, below 25 needs care.'**
  String get savIntro;

  /// No description provided for @savHouse.
  ///
  /// In en, this message translates to:
  /// **'H{house}'**
  String savHouse(int house);

  /// No description provided for @bavTitle.
  ///
  /// In en, this message translates to:
  /// **'Planet by planet (Bhinnashtakavarga)'**
  String get bavTitle;

  /// No description provided for @bavTotal.
  ///
  /// In en, this message translates to:
  /// **'Total {total} points'**
  String bavTotal(int total);

  /// No description provided for @strengthNote.
  ///
  /// In en, this message translates to:
  /// **'A simplified Shadbala: exaltation, sign dignity, direction, natural, lunar-phase and motion strength. Use it to compare your planets with each other.'**
  String get strengthNote;

  /// No description provided for @strengthRupas.
  ///
  /// In en, this message translates to:
  /// **'{value} rupas'**
  String strengthRupas(String value);

  /// No description provided for @strengthComponent.
  ///
  /// In en, this message translates to:
  /// **'{component, select, uchcha{Exaltation} dignity{Sign dignity} dig{Directional} naisargika{Natural} paksha{Lunar phase} chesta{Motion} other{{component}}}'**
  String strengthComponent(String component);

  /// No description provided for @varshphalTitle.
  ///
  /// In en, this message translates to:
  /// **'Varshphal'**
  String get varshphalTitle;

  /// No description provided for @varshphalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your year ahead from your birthday chart'**
  String get varshphalSubtitle;

  /// No description provided for @varshphalNeedProfile.
  ///
  /// In en, this message translates to:
  /// **'Create your birth profile to see your year ahead.'**
  String get varshphalNeedProfile;

  /// No description provided for @varshphalYear.
  ///
  /// In en, this message translates to:
  /// **'{which, select, current{This year} next{Next year} other{{which}}}'**
  String varshphalYear(String which);

  /// No description provided for @varshphalAge.
  ///
  /// In en, this message translates to:
  /// **'Year {age} of your life'**
  String varshphalAge(int age);

  /// No description provided for @varshphalPravesh.
  ///
  /// In en, this message translates to:
  /// **'Begins {date}, when the Sun returns to its birth position'**
  String varshphalPravesh(String date);

  /// No description provided for @varshphalMuntha.
  ///
  /// In en, this message translates to:
  /// **'Muntha'**
  String get varshphalMuntha;

  /// No description provided for @varshphalMunthaLine.
  ///
  /// In en, this message translates to:
  /// **'Muntha in {sign}, house {house} of the year chart'**
  String varshphalMunthaLine(String sign, int house);

  /// No description provided for @varshphalTheme.
  ///
  /// In en, this message translates to:
  /// **'Year theme: {theme}'**
  String varshphalTheme(String theme);

  /// No description provided for @varshphalTone.
  ///
  /// In en, this message translates to:
  /// **'{tone, select, excellent{A strong, rewarding year for this area.} good{A supportive year for this area.} care{Go steady; this area needs care this year.} other{{tone}}}'**
  String varshphalTone(String tone);

  /// No description provided for @varshphalChart.
  ///
  /// In en, this message translates to:
  /// **'Year chart'**
  String get varshphalChart;

  /// No description provided for @varshphalLagna.
  ///
  /// In en, this message translates to:
  /// **'Year Lagna {sign}, ruled by {lord}'**
  String varshphalLagna(String sign, String lord);

  /// No description provided for @varshphalMunthaLord.
  ///
  /// In en, this message translates to:
  /// **'Muntha lord: {lord}'**
  String varshphalMunthaLord(String lord);

  /// No description provided for @varshphalPlanets.
  ///
  /// In en, this message translates to:
  /// **'Planets this year'**
  String get varshphalPlanets;

  /// No description provided for @varshphalPlanetLine.
  ///
  /// In en, this message translates to:
  /// **'House {house}: {theme}'**
  String varshphalPlanetLine(int house, String theme);

  /// No description provided for @varshphalPdf.
  ///
  /// In en, this message translates to:
  /// **'Download year report (PDF)'**
  String get varshphalPdf;

  /// No description provided for @varshphalPdfUnable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t make the PDF. Please try again.'**
  String get varshphalPdfUnable;

  /// No description provided for @varshphalNote.
  ///
  /// In en, this message translates to:
  /// **'Tajik Varshphal: the chart for the moment the Sun returns to its sidereal birth position, cast for your birth place.'**
  String get varshphalNote;

  /// No description provided for @kpTitle.
  ///
  /// In en, this message translates to:
  /// **'KP & Prashna'**
  String get kpTitle;

  /// No description provided for @kpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'KP cusps, star and sub lords, and horary answers'**
  String get kpSubtitle;

  /// No description provided for @kpTab.
  ///
  /// In en, this message translates to:
  /// **'{tab, select, birth{Birth chart} prashna{Prashna} other{{tab}}}'**
  String kpTab(String tab);

  /// No description provided for @kpCusps.
  ///
  /// In en, this message translates to:
  /// **'Cusps (Placidus)'**
  String get kpCusps;

  /// No description provided for @kpPlanets.
  ///
  /// In en, this message translates to:
  /// **'Planets'**
  String get kpPlanets;

  /// No description provided for @kpColumn.
  ///
  /// In en, this message translates to:
  /// **'{column, select, house{House} position{Position} sign{Sign} star{Star} sub{Sub} other{{column}}}'**
  String kpColumn(String column);

  /// No description provided for @kpRuling.
  ///
  /// In en, this message translates to:
  /// **'Ruling planets'**
  String get kpRuling;

  /// No description provided for @kpRulingRole.
  ///
  /// In en, this message translates to:
  /// **'{role, select, ascStar{Lagna star} ascSign{Lagna sign} moonStar{Moon star} moonSign{Moon sign} day{Day} other{{role}}}'**
  String kpRulingRole(String role);

  /// No description provided for @kpPrashnaIntro.
  ///
  /// In en, this message translates to:
  /// **'Hold one clear question in mind, pick its topic, then cast the chart for this moment and place.'**
  String get kpPrashnaIntro;

  /// No description provided for @kpQuestionLabel.
  ///
  /// In en, this message translates to:
  /// **'Question about'**
  String get kpQuestionLabel;

  /// No description provided for @kpQuestion.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, marriage{Marriage} career{Job and career} money{Money and gains} property{Buying property} education{Education} children{Children} travel{Travel abroad} health{Recovery from illness} dispute{Court case or dispute} other{{topic}}}'**
  String kpQuestion(String topic);

  /// No description provided for @kpCast.
  ///
  /// In en, this message translates to:
  /// **'Cast chart now'**
  String get kpCast;

  /// No description provided for @kpCastAt.
  ///
  /// In en, this message translates to:
  /// **'Cast {time}'**
  String kpCastAt(String time);

  /// No description provided for @kpVerdictLine.
  ///
  /// In en, this message translates to:
  /// **'Sub lord of house {house} is {planet}, which signifies houses {houses}.'**
  String kpVerdictLine(int house, String planet, String houses);

  /// No description provided for @kpVerdict.
  ///
  /// In en, this message translates to:
  /// **'{verdict, select, promising{The chart supports this matter.} notPromised{The chart doesn\'t promise this matter right now.} other{{verdict}}}'**
  String kpVerdict(String verdict);

  /// No description provided for @kpNote.
  ///
  /// In en, this message translates to:
  /// **'KP uses the Krishnamurti ayanamsa and Placidus cusps, so signs can differ slightly from your Lahiri chart. Prashna answers are guidance, not certainties.'**
  String get kpNote;

  /// No description provided for @kpNoPlace.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find where you are. Allow location and try again.'**
  String get kpNoPlace;

  /// No description provided for @kpNeedProfile.
  ///
  /// In en, this message translates to:
  /// **'Create your birth profile to see your KP chart.'**
  String get kpNeedProfile;

  /// No description provided for @aiPackTitle.
  ///
  /// In en, this message translates to:
  /// **'Need more answers?'**
  String get aiPackTitle;

  /// No description provided for @aiPackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buy a pack of questions. Pack questions never expire.'**
  String get aiPackSubtitle;

  /// No description provided for @aiPackBuy.
  ///
  /// In en, this message translates to:
  /// **'Get {count} questions · {price}'**
  String aiPackBuy(int count, String price);

  /// No description provided for @aiPackRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} pack questions left'**
  String aiPackRemaining(int count);

  /// No description provided for @aiPackAdded.
  ///
  /// In en, this message translates to:
  /// **'Questions added. Ask away!'**
  String get aiPackAdded;

  /// No description provided for @aiPackPending.
  ///
  /// In en, this message translates to:
  /// **'Purchase received. Your questions will appear in a minute.'**
  String get aiPackPending;

  /// No description provided for @aiPackFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase didn\'t go through. Please try again.'**
  String get aiPackFailed;

  /// No description provided for @varshphalMonths.
  ///
  /// In en, this message translates to:
  /// **'Month by month'**
  String get varshphalMonths;

  /// No description provided for @onbSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onbSkip;

  /// No description provided for @onbNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onbNext;

  /// No description provided for @onbBegin.
  ///
  /// In en, this message translates to:
  /// **'Let\'s begin'**
  String get onbBegin;

  /// No description provided for @onbKundliTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Kundli, explained'**
  String get onbKundliTitle;

  /// No description provided for @onbKundliBody.
  ///
  /// In en, this message translates to:
  /// **'An accurate birth chart with your planets, dashas, yogas and doshas, explained in plain words.'**
  String get onbKundliBody;

  /// No description provided for @onbDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Rashifal and Panchang, every morning'**
  String get onbDailyTitle;

  /// No description provided for @onbDailyBody.
  ///
  /// In en, this message translates to:
  /// **'Today\'s tithi, nakshatra, Rahu Kaal and good timings, with a reading made for your Moon sign.'**
  String get onbDailyBody;

  /// No description provided for @onbVastuTitle.
  ///
  /// In en, this message translates to:
  /// **'Vastu for your home'**
  String get onbVastuTitle;

  /// No description provided for @onbVastuBody.
  ///
  /// In en, this message translates to:
  /// **'Check your entrance with the compass, or upload your house plan for a room-by-room Vastu analysis.'**
  String get onbVastuBody;

  /// No description provided for @onbFestivalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Festivals and puja guides'**
  String get onbFestivalsTitle;

  /// No description provided for @onbFestivalsBody.
  ///
  /// In en, this message translates to:
  /// **'Every vrat and festival with exact timings, and step-by-step puja with samagri, mantras and aartis.'**
  String get onbFestivalsBody;

  /// No description provided for @onbAiTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask the AI astrologer'**
  String get onbAiTitle;

  /// No description provided for @onbAiBody.
  ///
  /// In en, this message translates to:
  /// **'Ask about career, marriage or health and get answers drawn from your own chart.'**
  String get onbAiBody;

  /// No description provided for @authTagline.
  ///
  /// In en, this message translates to:
  /// **'Vedic astrology and Vastu, made personal'**
  String get authTagline;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authContinueGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get authContinueGuest;

  /// No description provided for @authGuestNote.
  ///
  /// In en, this message translates to:
  /// **'No password needed: we email you a 6-digit code. You can also create an account later from the menu.'**
  String get authGuestNote;

  /// No description provided for @accountCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get accountCreateTitle;

  /// No description provided for @menuOpen.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menuOpen;

  /// No description provided for @menuSectionDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get menuSectionDaily;

  /// No description provided for @menuSectionCharts.
  ///
  /// In en, this message translates to:
  /// **'Charts and reports'**
  String get menuSectionCharts;

  /// No description provided for @menuSectionVastu.
  ///
  /// In en, this message translates to:
  /// **'Home and Vastu'**
  String get menuSectionVastu;

  /// No description provided for @menuSectionYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get menuSectionYou;

  /// No description provided for @menuSectionHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get menuSectionHelp;

  /// No description provided for @menuGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re using a guest account'**
  String get menuGuestTitle;

  /// No description provided for @menuGuestAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create account'**
  String get menuGuestAction;

  /// No description provided for @menuSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get menuSupport;

  /// No description provided for @menuShareApp.
  ///
  /// In en, this message translates to:
  /// **'Share the app'**
  String get menuShareApp;

  /// No description provided for @menuShareText.
  ///
  /// In en, this message translates to:
  /// **'I use RV Astro Vastu for my daily Panchang, Kundli and Vastu. Give it a try!'**
  String get menuShareText;

  /// No description provided for @placeSearchMore.
  ///
  /// In en, this message translates to:
  /// **'Not listed? Search all places for “{query}”'**
  String placeSearchMore(String query);

  /// No description provided for @placeSearchNone.
  ///
  /// In en, this message translates to:
  /// **'No place found. Check the spelling, or try the nearest town.'**
  String get placeSearchNone;

  /// No description provided for @horoscopeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From today\'s Moon, your birth star and your dasha'**
  String get horoscopeSubtitle;

  /// No description provided for @horoscopeHeadline.
  ///
  /// In en, this message translates to:
  /// **'{key, select, janma{Your birth star returns: go easy and look after yourself.} sampat{A day for wealth: act on money and new chances.} vipat{Obstacles ahead: double-check plans, take no new risks.} kshema{A day of well-being: steady progress, calm mind.} pratyari{Friction in the air: skip arguments and hard bargains.} sadhaka{A day to achieve: finish your most important task.} vadha{Low-energy day: delay big decisions and long travel.} mitra{Friends are on your side: ask for help today.} paramaMitra{A highly supportive day: begin what matters most.} chandrashtama{Chandrashtama: go slow, avoid big decisions and disputes.} other{{key}}}'**
  String horoscopeHeadline(String key);

  /// No description provided for @horoscopeCareerLine.
  ///
  /// In en, this message translates to:
  /// **'{house, select, h1{Steady day: stick to your routine.} h2{Plan and prepare; launch another day.} h3{Bold moves pay off: pitch your idea.} h4{Mind may wander: one task at a time.} h5{Plans may stall: keep a backup ready.} h6{You win today: tackle the toughest task first.} h7{Meetings and partnerships go well.} h8{Lie low at work; avoid confrontations.} h9{Delays likely: don\'t force outcomes.} h10{Recognition at work: take the lead.} h11{Goals come within reach: follow up now.} h12{Work quietly behind the scenes.} other{{house}}}'**
  String horoscopeCareerLine(String house);

  /// No description provided for @horoscopeMoneyLine.
  ///
  /// In en, this message translates to:
  /// **'{house, select, h1{Spend on essentials only.} h2{Expenses creep up: guard your wallet.} h3{Effort brings small gains.} h4{Hold off on property or vehicle deals.} h5{No speculation or quick-profit tips.} h6{A good day to clear dues and debts.} h7{Joint deals look favourable.} h8{No loans, investments or big buys today.} h9{Hold back on risky spending.} h10{Work brings income: ask for what\'s due.} h11{Gains likely: a good day for income.} h12{Skip impulse buys; costs run high.} other{{house}}}'**
  String horoscopeMoneyLine(String house);

  /// No description provided for @horoscopeLoveLine.
  ///
  /// In en, this message translates to:
  /// **'{house, select, h1{Good mood at home: share a meal together.} h2{Mind your words with family.} h3{Siblings and friends bring good news.} h4{Give home matters extra patience.} h5{Be patient with children and loved ones.} h6{Old tensions ease: make the first move.} h7{Romance and partnership shine.} h8{Stay calm: small things can sting.} h9{Listen to elders\' advice today.} h10{Busy day: make time for family.} h11{Friends lift your mood: go out and meet.} h12{Some quiet me-time will do you good.} other{{house}}}'**
  String horoscopeLoveLine(String house);

  /// No description provided for @horoscopeOutlook.
  ///
  /// In en, this message translates to:
  /// **'{outlook, select, good{Favourable} steady{Steady} careful{Careful} other{{outlook}}}'**
  String horoscopeOutlook(String outlook);

  /// No description provided for @horoscopeTaraChip.
  ///
  /// In en, this message translates to:
  /// **'{tara} Tara'**
  String horoscopeTaraChip(String tara);

  /// No description provided for @horoscopeChandraChip.
  ///
  /// In en, this message translates to:
  /// **'Moon in house {house}'**
  String horoscopeChandraChip(String house);

  /// No description provided for @horoscopeDashaChip.
  ///
  /// In en, this message translates to:
  /// **'{maha}–{antar} dasha'**
  String horoscopeDashaChip(String maha, String antar);

  /// No description provided for @homeAllFeatures.
  ///
  /// In en, this message translates to:
  /// **'All features'**
  String get homeAllFeatures;

  /// No description provided for @choghadiyaNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {name} at {time}'**
  String choghadiyaNext(String name, String time);

  /// No description provided for @horaLabel.
  ///
  /// In en, this message translates to:
  /// **'Hora'**
  String get horaLabel;

  /// No description provided for @promiseTitle.
  ///
  /// In en, this message translates to:
  /// **'Your family\'s honest astrologer'**
  String get promiseTitle;

  /// No description provided for @promiseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Personal guidance for every day. No fear, no meter.'**
  String get promiseSubtitle;

  /// No description provided for @promisePersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal: every reading comes from your own chart, for each person in your family.'**
  String get promisePersonal;

  /// No description provided for @promiseHonest.
  ///
  /// In en, this message translates to:
  /// **'Honest: no fear, no per-minute charges, and free remedies first.'**
  String get promiseHonest;

  /// No description provided for @promiseWholeLife.
  ///
  /// In en, this message translates to:
  /// **'Whole life: Kundli, Panchang, festivals and Vastu in one place.'**
  String get promiseWholeLife;

  /// No description provided for @reminderMorningPersonalLine.
  ///
  /// In en, this message translates to:
  /// **'{name}: {reading}'**
  String reminderMorningPersonalLine(String name, String reading);

  /// No description provided for @reminderMorningPersonalBody.
  ///
  /// In en, this message translates to:
  /// **'{reading} Rahu Kaal {rahuKaal}.'**
  String reminderMorningPersonalBody(String reading, String rahuKaal);

  /// No description provided for @reminderCheckInBody.
  ///
  /// In en, this message translates to:
  /// **'One tap. Over time you\'ll see how well your readings fit you.'**
  String get reminderCheckInBody;

  /// No description provided for @remindersCheckInTitle.
  ///
  /// In en, this message translates to:
  /// **'Night check-in'**
  String get remindersCheckInTitle;

  /// No description provided for @remindersCheckInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'At 9 PM: did today match your reading?'**
  String get remindersCheckInSubtitle;

  /// No description provided for @muhuratForYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Best hours for you today'**
  String get muhuratForYouTitle;

  /// No description provided for @muhuratForYouSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Good Choghadiya and Hora, checked against your birth star'**
  String get muhuratForYouSubtitle;

  /// No description provided for @muhuratPurpose.
  ///
  /// In en, this message translates to:
  /// **'{purpose, select, start{Start something} money{Money & buying} travel{Travel} people{Meet people} other{{purpose}}}'**
  String muhuratPurpose(String purpose);

  /// No description provided for @muhuratForYouWindow.
  ///
  /// In en, this message translates to:
  /// **'{choghadiya} · {planet} hora · {tara} Tara'**
  String muhuratForYouWindow(String choghadiya, String planet, String tara);

  /// No description provided for @muhuratForYouBest.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get muhuratForYouBest;

  /// No description provided for @muhuratForYouNone.
  ///
  /// In en, this message translates to:
  /// **'No strong window left today. Check again tomorrow morning.'**
  String get muhuratForYouNone;

  /// No description provided for @dailyRemedyTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s small remedy'**
  String get dailyRemedyTitle;

  /// No description provided for @dailyRemedyForDasha.
  ///
  /// In en, this message translates to:
  /// **'For your {planet} period'**
  String dailyRemedyForDasha(String planet);

  /// No description provided for @dailyRemedyForWeekday.
  ///
  /// In en, this message translates to:
  /// **'For {planet}, today\'s planet'**
  String dailyRemedyForWeekday(String planet);

  /// No description provided for @dailyRemedyMantraHow.
  ///
  /// In en, this message translates to:
  /// **'Chant it 11 times today, calmly.'**
  String get dailyRemedyMantraHow;

  /// No description provided for @dailyRemedyCharity.
  ///
  /// In en, this message translates to:
  /// **'Give a little {items} to someone in need today.'**
  String dailyRemedyCharity(String items);

  /// No description provided for @dailyRemedyWorship.
  ///
  /// In en, this message translates to:
  /// **'Spend a few quiet minutes with {deity}.'**
  String dailyRemedyWorship(String deity);

  /// No description provided for @dailyRemedyFree.
  ///
  /// In en, this message translates to:
  /// **'Free: nothing to buy'**
  String get dailyRemedyFree;

  /// No description provided for @dailyRemedyMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get dailyRemedyMarkDone;

  /// No description provided for @dailyRemedyDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Done for today'**
  String get dailyRemedyDoneToday;

  /// No description provided for @dailyRemedyStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No streak yet} =1{1 day} other{{count} days}}'**
  String dailyRemedyStreak(int count);

  /// No description provided for @checkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Did today match your reading?'**
  String get checkInTitle;

  /// No description provided for @checkInAnswer.
  ///
  /// In en, this message translates to:
  /// **'{answer, select, yes{Yes} partly{Partly} no{No} other{{answer}}}'**
  String checkInAnswer(String answer);

  /// No description provided for @checkInThanks.
  ///
  /// In en, this message translates to:
  /// **'Saved. Thank you.'**
  String get checkInThanks;

  /// No description provided for @checkInWhy.
  ///
  /// In en, this message translates to:
  /// **'Answer each evening to see how well your readings fit you.'**
  String get checkInWhy;

  /// No description provided for @checkInRate.
  ///
  /// In en, this message translates to:
  /// **'Your readings matched {percent}% over {days} days'**
  String checkInRate(int percent, int days);

  /// No description provided for @familyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your family today'**
  String get familyTitle;

  /// No description provided for @familySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everyone\'s day from their own birth star'**
  String get familySubtitle;

  /// No description provided for @familyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add your parents, spouse or children to see their day too.'**
  String get familyEmpty;

  /// No description provided for @familyAdd.
  ///
  /// In en, this message translates to:
  /// **'Add family'**
  String get familyAdd;

  /// No description provided for @familyShare.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get familyShare;

  /// No description provided for @familyShareHeader.
  ///
  /// In en, this message translates to:
  /// **'Today for our family ({date}):'**
  String familyShareHeader(String date);

  /// No description provided for @familyShareLine.
  ///
  /// In en, this message translates to:
  /// **'• {name}: {reading}'**
  String familyShareLine(String name, String reading);

  /// No description provided for @familyShareInvite.
  ///
  /// In en, this message translates to:
  /// **'See your own day free in RV Astro Vastu: {url}'**
  String familyShareInvite(String url);

  /// No description provided for @vastuHubChakraTitle.
  ///
  /// In en, this message translates to:
  /// **'Your home\'s 16 zones'**
  String get vastuHubChakraTitle;

  /// No description provided for @vastuHubChakraHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a direction to see what it governs and what belongs there.'**
  String get vastuHubChakraHint;

  /// No description provided for @vastuElement.
  ///
  /// In en, this message translates to:
  /// **'{element, select, water{Water} fire{Fire} earth{Earth} air{Air} space{Space} other{{element}}}'**
  String vastuElement(String element);

  /// No description provided for @vastuHubEntranceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check your main door\'s pada'**
  String get vastuHubEntranceSubtitle;

  /// No description provided for @vastuHubPropertiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your properties'**
  String get vastuHubPropertiesTitle;

  /// No description provided for @vastuAllProperties.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get vastuAllProperties;

  /// No description provided for @vastuRoomGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Where should each room go?'**
  String get vastuRoomGuideTitle;

  /// No description provided for @vastuRoomGuideHint.
  ///
  /// In en, this message translates to:
  /// **'Green zones suit it best; red ones are better avoided.'**
  String get vastuRoomGuideHint;

  /// No description provided for @reminderMorningBest.
  ///
  /// In en, this message translates to:
  /// **'Best hour: {range} ({choghadiya}, {planet} hora)'**
  String reminderMorningBest(String range, String choghadiya, String planet);

  /// No description provided for @reminderMorningRemedy.
  ///
  /// In en, this message translates to:
  /// **'Remedy: {remedy}'**
  String reminderMorningRemedy(String remedy);

  /// No description provided for @reminderMorningRahu.
  ///
  /// In en, this message translates to:
  /// **'Rahu Kaal: {rahuKaal}'**
  String reminderMorningRahu(String rahuKaal);

  /// No description provided for @dailyRemedyMantraShort.
  ///
  /// In en, this message translates to:
  /// **'Chant {mantra} 11 times.'**
  String dailyRemedyMantraShort(String mantra);

  /// No description provided for @todayForYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Today for you'**
  String get todayForYouTitle;

  /// No description provided for @todayRemedyStep.
  ///
  /// In en, this message translates to:
  /// **'Remedy'**
  String get todayRemedyStep;

  /// No description provided for @todayCheckInStep.
  ///
  /// In en, this message translates to:
  /// **'Evening check-in'**
  String get todayCheckInStep;

  /// No description provided for @horoscopeWhy.
  ///
  /// In en, this message translates to:
  /// **'Why this reading?'**
  String get horoscopeWhy;

  /// No description provided for @timingsForYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get timingsForYou;

  /// No description provided for @timingsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get timingsToday;

  /// No description provided for @consultTitle.
  ///
  /// In en, this message translates to:
  /// **'Book a consultation'**
  String get consultTitle;

  /// No description provided for @consultShort.
  ///
  /// In en, this message translates to:
  /// **'Consult'**
  String get consultShort;

  /// No description provided for @consultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Talk to an astrologer one to one. Fixed price, no per-minute meter.'**
  String get consultSubtitle;

  /// No description provided for @consultStep1.
  ///
  /// In en, this message translates to:
  /// **'Pick a topic, length and time.'**
  String get consultStep1;

  /// No description provided for @consultStep2.
  ///
  /// In en, this message translates to:
  /// **'We confirm your slot within 24 hours.'**
  String get consultStep2;

  /// No description provided for @consultStep3.
  ///
  /// In en, this message translates to:
  /// **'Pay securely in the app, then talk at your time.'**
  String get consultStep3;

  /// No description provided for @consultTopicTitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to discuss?'**
  String get consultTopicTitle;

  /// No description provided for @consultTopic.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, kundli{Kundli reading} marriage{Marriage & compatibility} career{Career & finance} vastu{Vastu for your home} other{{topic}}}'**
  String consultTopic(String topic);

  /// No description provided for @consultTopicHint.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, kundli{Your chart, dashas and the year ahead} marriage{Matching, timing and relationships} career{Job, business and money decisions} vastu{Your plan, doshas and remedies} other{{topic}}}'**
  String consultTopicHint(String topic);

  /// No description provided for @consultLengthTitle.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get consultLengthTitle;

  /// No description provided for @consultMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String consultMinutes(int minutes);

  /// No description provided for @consultDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get consultDateTitle;

  /// No description provided for @consultTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a time'**
  String get consultTimeTitle;

  /// No description provided for @consultTimeNote.
  ///
  /// In en, this message translates to:
  /// **'Times in your time zone ({zone})'**
  String consultTimeNote(String zone);

  /// No description provided for @consultNoSlots.
  ///
  /// In en, this message translates to:
  /// **'No free times right now. Please check again later.'**
  String get consultNoSlots;

  /// No description provided for @consultModeTitle.
  ///
  /// In en, this message translates to:
  /// **'How should we talk?'**
  String get consultModeTitle;

  /// No description provided for @consultMode.
  ///
  /// In en, this message translates to:
  /// **'{mode, select, phone{Phone} whatsapp{WhatsApp} video{Video} other{{mode}}}'**
  String consultMode(String mode);

  /// No description provided for @consultDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get consultDetailsTitle;

  /// No description provided for @consultName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get consultName;

  /// No description provided for @consultPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone / WhatsApp number (with country code)'**
  String get consultPhone;

  /// No description provided for @consultEmail.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get consultEmail;

  /// No description provided for @consultQuestion.
  ///
  /// In en, this message translates to:
  /// **'What would you like to ask? (optional)'**
  String get consultQuestion;

  /// No description provided for @consultShareChart.
  ///
  /// In en, this message translates to:
  /// **'Share {name}\'s birth details with the astrologer'**
  String consultShareChart(String name);

  /// No description provided for @consultRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get consultRequired;

  /// No description provided for @consultPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number with country code'**
  String get consultPhoneInvalid;

  /// No description provided for @consultSubmitTotal.
  ///
  /// In en, this message translates to:
  /// **'Request booking · {price}'**
  String consultSubmitTotal(String price);

  /// No description provided for @consultPayLater.
  ///
  /// In en, this message translates to:
  /// **'Pay securely now to lock your slot. Confirmed as soon as payment goes through.'**
  String get consultPayLater;

  /// No description provided for @consultSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get consultSentTitle;

  /// No description provided for @consultSentBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll confirm your slot within 24 hours. You\'ll then see a Pay button here in My bookings. Nothing is charged until then.'**
  String get consultSentBody;

  /// No description provided for @consultMyBookings.
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get consultMyBookings;

  /// No description provided for @consultNoBookings.
  ///
  /// In en, this message translates to:
  /// **'No bookings yet.'**
  String get consultNoBookings;

  /// No description provided for @consultStatus.
  ///
  /// In en, this message translates to:
  /// **'{status, select, requested{Awaiting payment} confirmed{Confirmed · pay now} paid{Paid} completed{Completed} cancelled{Cancelled} other{{status}}}'**
  String consultStatus(String status);

  /// No description provided for @consultCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get consultCancel;

  /// No description provided for @consultCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking request?'**
  String get consultCancelConfirm;

  /// No description provided for @consultFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the request. Check your connection and try again.'**
  String get consultFailed;

  /// No description provided for @consultEmailInstead.
  ///
  /// In en, this message translates to:
  /// **'Email instead'**
  String get consultEmailInstead;

  /// No description provided for @consultEmailSubject.
  ///
  /// In en, this message translates to:
  /// **'Consultation request: {topic}'**
  String consultEmailSubject(String topic);

  /// No description provided for @consultSlotTaken.
  ///
  /// In en, this message translates to:
  /// **'Someone just booked that time. Please pick another.'**
  String get consultSlotTaken;

  /// No description provided for @consultVastuCta.
  ///
  /// In en, this message translates to:
  /// **'Talk to a Vastu expert'**
  String get consultVastuCta;

  /// No description provided for @consultVastuCtaBody.
  ///
  /// In en, this message translates to:
  /// **'Get your home or plan reviewed in a one-to-one session.'**
  String get consultVastuCtaBody;

  /// No description provided for @consultPickTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a time first.'**
  String get consultPickTime;

  /// No description provided for @consultNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Booking isn\'t switched on yet. Please try again later, or send your request by email.'**
  String get consultNotSetUp;

  /// No description provided for @consultSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to book'**
  String get consultSignInTitle;

  /// No description provided for @consultSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your email so we can keep your booking and payment safe.'**
  String get consultSignInBody;

  /// No description provided for @consultPay.
  ///
  /// In en, this message translates to:
  /// **'Pay {price}'**
  String consultPay(String price);

  /// No description provided for @consultPayFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the payment page. Please try again.'**
  String get consultPayFailed;

  /// No description provided for @consultConfirmedNote.
  ///
  /// In en, this message translates to:
  /// **'Confirmed. Pay to lock your slot.'**
  String get consultConfirmedNote;

  /// No description provided for @consultPaidNote.
  ///
  /// In en, this message translates to:
  /// **'Paid. We\'ll call you at the booked time.'**
  String get consultPaidNote;

  /// No description provided for @remindersDashaTitle.
  ///
  /// In en, this message translates to:
  /// **'Dasha changes for you'**
  String get remindersDashaTitle;

  /// No description provided for @remindersDashaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A reminder on the morning a Mahadasha or Antardasha begins'**
  String get remindersDashaSubtitle;

  /// No description provided for @reminderDashaMahaTitle.
  ///
  /// In en, this message translates to:
  /// **'{planet} Mahadasha begins today'**
  String reminderDashaMahaTitle(String planet);

  /// No description provided for @reminderDashaAntarTitle.
  ///
  /// In en, this message translates to:
  /// **'{planet} Antardasha begins today'**
  String reminderDashaAntarTitle(String planet);

  /// No description provided for @reminderDashaBody.
  ///
  /// In en, this message translates to:
  /// **'Your personal planetary period changes today. Open Dasha to see what it means for you.'**
  String get reminderDashaBody;

  /// No description provided for @flashHighlightTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s highlight'**
  String get flashHighlightTitle;

  /// No description provided for @flashFestivalLine.
  ///
  /// In en, this message translates to:
  /// **'{name} is observed today. Take a quiet moment for prayer, reflection and gratitude.'**
  String flashFestivalLine(String name);

  /// No description provided for @flashSolarEclipse.
  ///
  /// In en, this message translates to:
  /// **'Solar eclipse'**
  String get flashSolarEclipse;

  /// No description provided for @flashLunarEclipse.
  ///
  /// In en, this message translates to:
  /// **'Lunar eclipse'**
  String get flashLunarEclipse;

  /// No description provided for @flashSolarEclipseLine.
  ///
  /// In en, this message translates to:
  /// **'A solar eclipse falls today, a good day to pause and reflect rather than start big things.'**
  String get flashSolarEclipseLine;

  /// No description provided for @flashLunarEclipseLine.
  ///
  /// In en, this message translates to:
  /// **'A lunar eclipse falls today, and a calm, reflective day suits you best.'**
  String get flashLunarEclipseLine;

  /// No description provided for @flashForYouGood.
  ///
  /// In en, this message translates to:
  /// **'For you: the day supports you, so go ahead with what matters most.'**
  String get flashForYouGood;

  /// No description provided for @flashForYouMixed.
  ///
  /// In en, this message translates to:
  /// **'For you: keep plans steady and take one step at a time.'**
  String get flashForYouMixed;

  /// No description provided for @flashForYouCaution.
  ///
  /// In en, this message translates to:
  /// **'For you: avoid rushing decisions and review before you commit.'**
  String get flashForYouCaution;

  /// No description provided for @flashToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get flashToday;

  /// No description provided for @flashFestivalMeaning.
  ///
  /// In en, this message translates to:
  /// **'A day for prayer, reflection and gratitude.'**
  String get flashFestivalMeaning;

  /// No description provided for @flashBenefitGood.
  ///
  /// In en, this message translates to:
  /// **'Momentum is with you: begin what matters most.'**
  String get flashBenefitGood;

  /// No description provided for @flashBenefitMixed.
  ///
  /// In en, this message translates to:
  /// **'Steady steps today bring real progress for you.'**
  String get flashBenefitMixed;

  /// No description provided for @flashBenefitCaution.
  ///
  /// In en, this message translates to:
  /// **'Protect your energy: pause before big commitments.'**
  String get flashBenefitCaution;

  /// No description provided for @flashThemeDevotion.
  ///
  /// In en, this message translates to:
  /// **'A day when prayer and devotion carry extra weight.'**
  String get flashThemeDevotion;

  /// No description provided for @flashThemeProsperity.
  ///
  /// In en, this message translates to:
  /// **'A day that invites abundance and wise use of money.'**
  String get flashThemeProsperity;

  /// No description provided for @flashThemeNewStart.
  ///
  /// In en, this message translates to:
  /// **'A favourable day for new beginnings and fresh plans.'**
  String get flashThemeNewStart;

  /// No description provided for @flashThemeFamily.
  ///
  /// In en, this message translates to:
  /// **'A day to honour family and the bonds you share.'**
  String get flashThemeFamily;

  /// No description provided for @flashThemeReflection.
  ///
  /// In en, this message translates to:
  /// **'A day for stillness, reflection and letting go.'**
  String get flashThemeReflection;

  /// No description provided for @flashThemeCompletion.
  ///
  /// In en, this message translates to:
  /// **'A day to finish what you have begun and give thanks.'**
  String get flashThemeCompletion;

  /// No description provided for @flashYourArea.
  ///
  /// In en, this message translates to:
  /// **'Your {area}: {outlook}'**
  String flashYourArea(String area, String outlook);

  /// No description provided for @flashNoEvent.
  ///
  /// In en, this message translates to:
  /// **'No festival today'**
  String get flashNoEvent;

  /// No description provided for @flashDoDevotion.
  ///
  /// In en, this message translates to:
  /// **'Offer a prayer or light a lamp.'**
  String get flashDoDevotion;

  /// No description provided for @flashDoProsperity.
  ///
  /// In en, this message translates to:
  /// **'Review your savings and give to someone in need.'**
  String get flashDoProsperity;

  /// No description provided for @flashDoNewStart.
  ///
  /// In en, this message translates to:
  /// **'Begin the plan you have been putting off.'**
  String get flashDoNewStart;

  /// No description provided for @flashDoFamily.
  ///
  /// In en, this message translates to:
  /// **'Spend time with family or call someone you love.'**
  String get flashDoFamily;

  /// No description provided for @flashDoReflection.
  ///
  /// In en, this message translates to:
  /// **'Sit quietly and avoid starting new commitments.'**
  String get flashDoReflection;

  /// No description provided for @flashDoCompletion.
  ///
  /// In en, this message translates to:
  /// **'Finish one open task and thank those who helped you.'**
  String get flashDoCompletion;

  /// No description provided for @flashAdviceGood.
  ///
  /// In en, this message translates to:
  /// **'a good time to move it forward'**
  String get flashAdviceGood;

  /// No description provided for @flashAdviceSteady.
  ///
  /// In en, this message translates to:
  /// **'steady progress is possible'**
  String get flashAdviceSteady;

  /// No description provided for @flashAdviceCareful.
  ///
  /// In en, this message translates to:
  /// **'pause and review before you decide'**
  String get flashAdviceCareful;

  /// No description provided for @flashBenefitLine.
  ///
  /// In en, this message translates to:
  /// **'Your {area}: {outlook}, {advice}'**
  String flashBenefitLine(String area, String outlook, String advice);

  /// No description provided for @flashSunEnters.
  ///
  /// In en, this message translates to:
  /// **'The Sun enters {sign}'**
  String flashSunEnters(String sign);

  /// No description provided for @timelineRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get timelineRequested;

  /// No description provided for @timelineConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get timelineConfirmed;

  /// No description provided for @timelinePaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get timelinePaid;

  /// No description provided for @timelineCalled.
  ///
  /// In en, this message translates to:
  /// **'Called'**
  String get timelineCalled;

  /// No description provided for @timelineHintRequested.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the astrologer to confirm your time.'**
  String get timelineHintRequested;

  /// No description provided for @timelineHintConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Pay to lock in your slot.'**
  String get timelineHintConfirmed;

  /// No description provided for @timelineHintPaid.
  ///
  /// In en, this message translates to:
  /// **'You\'ll get a WhatsApp confirmation. The astrologer will call you at this time.'**
  String get timelineHintPaid;

  /// No description provided for @vastuN1Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally challenging North entrance (pada 1). Keep the threshold clean and well lit, and consult a Vastu practitioner for remedies.'**
  String get vastuN1Summary;

  /// No description provided for @vastuN2Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally challenging North entrance (pada 2). Keep the threshold clean and well lit, and consult a Vastu practitioner for remedies.'**
  String get vastuN2Summary;

  /// No description provided for @vastuN3Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally favorable North entrance (pada 3), associated with prosperity, stability and steady growth.'**
  String get vastuN3Summary;

  /// No description provided for @vastuN4Summary.
  ///
  /// In en, this message translates to:
  /// **'A neutral North entrance (pada 4). Good light, cleanliness and a clear threshold keep it supportive.'**
  String get vastuN4Summary;

  /// No description provided for @vastuN5Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally favorable North entrance (pada 5), associated with prosperity, stability and steady growth.'**
  String get vastuN5Summary;

  /// No description provided for @vastuN6Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally challenging North entrance (pada 6). Keep the threshold clean and well lit, and consult a Vastu practitioner for remedies.'**
  String get vastuN6Summary;

  /// No description provided for @vastuN7Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally favorable North entrance (pada 7), associated with prosperity, stability and steady growth.'**
  String get vastuN7Summary;

  /// No description provided for @vastuN8Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally challenging North entrance (pada 8). Keep the threshold clean and well lit, and consult a Vastu practitioner for remedies.'**
  String get vastuN8Summary;

  /// No description provided for @vastuE1Summary.
  ///
  /// In en, this message translates to:
  /// **'A neutral East entrance (pada 1). Good light, cleanliness and a clear threshold keep it supportive.'**
  String get vastuE1Summary;

  /// No description provided for @vastuE2Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally favorable East entrance (pada 2), associated with prosperity, stability and steady growth.'**
  String get vastuE2Summary;

  /// No description provided for @vastuE3Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally favorable East entrance (pada 3), associated with prosperity, stability and steady growth.'**
  String get vastuE3Summary;

  /// No description provided for @vastuE4Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally favorable East entrance (pada 4), associated with prosperity, stability and steady growth.'**
  String get vastuE4Summary;

  /// No description provided for @vastuE5Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally favorable East entrance (pada 5), associated with prosperity, stability and steady growth.'**
  String get vastuE5Summary;

  /// No description provided for @vastuE6Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally favorable East entrance (pada 6), associated with prosperity, stability and steady growth.'**
  String get vastuE6Summary;

  /// No description provided for @vastuE7Summary.
  ///
  /// In en, this message translates to:
  /// **'A neutral East entrance (pada 7). Good light, cleanliness and a clear threshold keep it supportive.'**
  String get vastuE7Summary;

  /// No description provided for @vastuE8Summary.
  ///
  /// In en, this message translates to:
  /// **'A neutral East entrance (pada 8). Good light, cleanliness and a clear threshold keep it supportive.'**
  String get vastuE8Summary;

  /// No description provided for @vastuS1Summary.
  ///
  /// In en, this message translates to:
  /// **'A neutral South entrance (pada 1). Good light, cleanliness and a clear threshold keep it supportive.'**
  String get vastuS1Summary;

  /// No description provided for @vastuS2Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally favorable South entrance (pada 2), associated with prosperity, stability and steady growth.'**
  String get vastuS2Summary;

  /// No description provided for @vastuS3Summary.
  ///
  /// In en, this message translates to:
  /// **'A neutral South entrance (pada 3). Good light, cleanliness and a clear threshold keep it supportive.'**
  String get vastuS3Summary;

  /// No description provided for @vastuS4Summary.
  ///
  /// In en, this message translates to:
  /// **'A neutral South entrance (pada 4). Good light, cleanliness and a clear threshold keep it supportive.'**
  String get vastuS4Summary;

  /// No description provided for @vastuS5Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally challenging South entrance (pada 5). Keep the threshold clean and well lit, and consult a Vastu practitioner for remedies.'**
  String get vastuS5Summary;

  /// No description provided for @vastuS6Summary.
  ///
  /// In en, this message translates to:
  /// **'A neutral South entrance (pada 6). Good light, cleanliness and a clear threshold keep it supportive.'**
  String get vastuS6Summary;

  /// No description provided for @vastuS7Summary.
  ///
  /// In en, this message translates to:
  /// **'A neutral South entrance (pada 7). Good light, cleanliness and a clear threshold keep it supportive.'**
  String get vastuS7Summary;

  /// No description provided for @vastuS8Summary.
  ///
  /// In en, this message translates to:
  /// **'A neutral South entrance (pada 8). Good light, cleanliness and a clear threshold keep it supportive.'**
  String get vastuS8Summary;

  /// No description provided for @vastuW1Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally favorable West entrance (pada 1), associated with prosperity, stability and steady growth.'**
  String get vastuW1Summary;

  /// No description provided for @vastuW2Summary.
  ///
  /// In en, this message translates to:
  /// **'A neutral West entrance (pada 2). Good light, cleanliness and a clear threshold keep it supportive.'**
  String get vastuW2Summary;

  /// No description provided for @vastuW3Summary.
  ///
  /// In en, this message translates to:
  /// **'A neutral West entrance (pada 3). Good light, cleanliness and a clear threshold keep it supportive.'**
  String get vastuW3Summary;

  /// No description provided for @vastuW6Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally challenging West entrance (pada 6). Keep the threshold clean and well lit, and consult a Vastu practitioner for remedies.'**
  String get vastuW6Summary;

  /// No description provided for @vastuW7Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally challenging West entrance (pada 7). Keep the threshold clean and well lit, and consult a Vastu practitioner for remedies.'**
  String get vastuW7Summary;

  /// No description provided for @vastuW8Summary.
  ///
  /// In en, this message translates to:
  /// **'A traditionally challenging West entrance (pada 8). Keep the threshold clean and well lit, and consult a Vastu practitioner for remedies.'**
  String get vastuW8Summary;

  /// No description provided for @planAheadTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan ahead'**
  String get planAheadTitle;

  /// No description provided for @planAheadForYou.
  ///
  /// In en, this message translates to:
  /// **'Your best times for each of the next 7 days'**
  String get planAheadForYou;

  /// No description provided for @planAheadToday.
  ///
  /// In en, this message translates to:
  /// **'Panchang timings for each of the next 7 days'**
  String get planAheadToday;

  /// No description provided for @planNext7Days.
  ///
  /// In en, this message translates to:
  /// **'Next 7 Days'**
  String get planNext7Days;

  /// No description provided for @planLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the next 7 days. Please try again.'**
  String get planLoadError;

  /// No description provided for @planNeedBirth.
  ///
  /// In en, this message translates to:
  /// **'Add your birth details and location to see your best times.'**
  String get planNeedBirth;

  /// No description provided for @planNeedLocation.
  ///
  /// In en, this message translates to:
  /// **'Set your location to see the timings for each day.'**
  String get planNeedLocation;

  /// No description provided for @planTodayTag.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get planTodayTag;

  /// No description provided for @weekAheadCardSub.
  ///
  /// In en, this message translates to:
  /// **'Career, money and relationships for each day'**
  String get weekAheadCardSub;

  /// No description provided for @weekAheadLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your week ahead. Please try again.'**
  String get weekAheadLoadError;

  /// No description provided for @weekAheadNeedBirth.
  ///
  /// In en, this message translates to:
  /// **'Add your birth details to see your week ahead.'**
  String get weekAheadNeedBirth;

  /// No description provided for @adviceCareerGood.
  ///
  /// In en, this message translates to:
  /// **'Good day to start, pitch or finish important work.'**
  String get adviceCareerGood;

  /// No description provided for @adviceCareerSteady.
  ///
  /// In en, this message translates to:
  /// **'Stick to your plan; steady progress counts.'**
  String get adviceCareerSteady;

  /// No description provided for @adviceCareerCareful.
  ///
  /// In en, this message translates to:
  /// **'Avoid big decisions at work; review before you send.'**
  String get adviceCareerCareful;

  /// No description provided for @adviceMoneyGood.
  ///
  /// In en, this message translates to:
  /// **'Good time for planned purchases or clearing dues.'**
  String get adviceMoneyGood;

  /// No description provided for @adviceMoneySteady.
  ///
  /// In en, this message translates to:
  /// **'Keep to your budget; no surprises expected.'**
  String get adviceMoneySteady;

  /// No description provided for @adviceMoneyCareful.
  ///
  /// In en, this message translates to:
  /// **'Hold off on new investments, loans or big spends.'**
  String get adviceMoneyCareful;

  /// No description provided for @adviceLoveGood.
  ///
  /// In en, this message translates to:
  /// **'Good time for a heart-to-heart or a date.'**
  String get adviceLoveGood;

  /// No description provided for @adviceLoveSteady.
  ///
  /// In en, this message translates to:
  /// **'Keep conversations warm and routine.'**
  String get adviceLoveSteady;

  /// No description provided for @adviceLoveCareful.
  ///
  /// In en, this message translates to:
  /// **'Pick your words carefully and avoid arguments.'**
  String get adviceLoveCareful;

  /// No description provided for @authWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'The email or password is wrong. If you never set a password, tap Forgot password to create one.'**
  String get authWrongCredentials;

  /// No description provided for @authEmailExists.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Sign in instead.'**
  String get authEmailExists;

  /// No description provided for @authConfirmEmailFirst.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email first, then sign in.'**
  String get authConfirmEmailFirst;

  /// No description provided for @authPasswordRule.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters, with letters and numbers.'**
  String get authPasswordRule;

  /// No description provided for @authTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes and try again.'**
  String get authTooManyAttempts;

  /// No description provided for @authSignupClosed.
  ///
  /// In en, this message translates to:
  /// **'New accounts are not open right now.'**
  String get authSignupClosed;

  /// No description provided for @authCheckEmailToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Check your email to confirm your account, then sign in.'**
  String get authCheckEmailToConfirm;

  /// No description provided for @authResetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for this email, a reset link is on its way.'**
  String get authResetLinkSent;

  /// No description provided for @authPasswordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get authPasswordsDontMatch;

  /// No description provided for @authPasswordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated.'**
  String get authPasswordUpdated;

  /// No description provided for @authPasswordUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the password. Request a new reset link.'**
  String get authPasswordUpdateFailed;

  /// No description provided for @authNewPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authNewPasswordTitle;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authSavePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get authSavePassword;

  /// No description provided for @authUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get authUsername;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @profilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved profiles'**
  String get profilesTitle;

  /// No description provided for @profilesHeading.
  ///
  /// In en, this message translates to:
  /// **'Your birth profiles'**
  String get profilesHeading;

  /// No description provided for @profilesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select a profile to personalize your astrology insights.'**
  String get profilesSubtitle;

  /// No description provided for @profilesActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get profilesActive;

  /// No description provided for @profilesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get profilesEdit;

  /// No description provided for @profilesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get profilesDelete;

  /// No description provided for @profilesDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete profile?'**
  String get profilesDeleteTitle;

  /// Confirm deleting a birth profile.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}? This can\'t be undone.'**
  String profilesDeleteBody(String name);

  /// No description provided for @profilesAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add new profile'**
  String get profilesAddNew;

  /// No description provided for @profilesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No saved profiles'**
  String get profilesEmptyTitle;

  /// No description provided for @profilesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Create your first birth profile to get personal astrology insights.'**
  String get profilesEmptyBody;

  /// No description provided for @profilesCreate.
  ///
  /// In en, this message translates to:
  /// **'Create profile'**
  String get profilesCreate;

  /// No description provided for @consultPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'With country code, e.g. +91 98765 43210'**
  String get consultPhoneHint;

  /// No description provided for @birthTimeUnknown.
  ///
  /// In en, this message translates to:
  /// **'I don\'t know the exact birth time'**
  String get birthTimeUnknown;

  /// No description provided for @birthTimeUnknownNote.
  ///
  /// In en, this message translates to:
  /// **'Pick the part of the day if you know it. Moon sign, nakshatra and dasha stay close; lagna and houses will be approximate.'**
  String get birthTimeUnknownNote;

  /// No description provided for @roughEarlyMorning.
  ///
  /// In en, this message translates to:
  /// **'Early morning (12–6 am)'**
  String get roughEarlyMorning;

  /// No description provided for @roughMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning (6 am–12 pm)'**
  String get roughMorning;

  /// No description provided for @roughAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon (12–5 pm)'**
  String get roughAfternoon;

  /// No description provided for @roughEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening (5–9 pm)'**
  String get roughEvening;

  /// No description provided for @roughNight.
  ///
  /// In en, this message translates to:
  /// **'Night (9 pm–12 am)'**
  String get roughNight;

  /// No description provided for @roughNoIdea.
  ///
  /// In en, this message translates to:
  /// **'No idea'**
  String get roughNoIdea;

  /// No description provided for @kundaliTimeUnknownBanner.
  ///
  /// In en, this message translates to:
  /// **'Birth time not known: lagna, houses and divisional charts are approximate. Moon sign, nakshatra and dasha are close.'**
  String get kundaliTimeUnknownBanner;

  /// A family member's next mahadasha and its start date.
  ///
  /// In en, this message translates to:
  /// **'{planet} mahadasha begins {date}'**
  String familyNextMahadasha(String planet, String date);

  /// A family member's next antardasha and its start date.
  ///
  /// In en, this message translates to:
  /// **'{planet} antardasha begins {date}'**
  String familyNextAntardasha(String planet, String date);

  /// No description provided for @consultRefundTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancellations & refunds'**
  String get consultRefundTitle;

  /// No description provided for @consultRefundShort.
  ///
  /// In en, this message translates to:
  /// **'Full refund if you cancel 24 hours or more before your slot.'**
  String get consultRefundShort;

  /// No description provided for @consultRefundCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel 24 hours or more before your slot: full refund. Later than that: no refund, but you can move to a new time once, free.'**
  String get consultRefundCancel;

  /// No description provided for @consultRefundOurSide.
  ///
  /// In en, this message translates to:
  /// **'If we miss or cancel the session, you choose: a full refund or a new time at no cost.'**
  String get consultRefundOurSide;

  /// No description provided for @consultRefundNoShow.
  ///
  /// In en, this message translates to:
  /// **'If you don\'t join, the astrologer waits 10 minutes and tries you on WhatsApp. After that the session counts as used.'**
  String get consultRefundNoShow;

  /// No description provided for @consultRefundHow.
  ///
  /// In en, this message translates to:
  /// **'To cancel or move a paid session, tap Change or cancel on your booking. Refunds go back to your original payment method in 5–10 business days.'**
  String get consultRefundHow;

  /// No description provided for @consultRefundTerms.
  ///
  /// In en, this message translates to:
  /// **'Full terms'**
  String get consultRefundTerms;

  /// No description provided for @consultChange.
  ///
  /// In en, this message translates to:
  /// **'Change or cancel'**
  String get consultChange;

  /// No description provided for @consultChangeSubject.
  ///
  /// In en, this message translates to:
  /// **'Change or cancel my consultation'**
  String get consultChangeSubject;

  /// No description provided for @todayTimingsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a timing to see the whole day'**
  String get todayTimingsHint;

  /// No description provided for @forYouTimingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Best times for you'**
  String get forYouTimingsTitle;

  /// No description provided for @forYouAskPurpose.
  ///
  /// In en, this message translates to:
  /// **'What do you want to do today?'**
  String get forYouAskPurpose;

  /// No description provided for @muhuratPurposeHint.
  ///
  /// In en, this message translates to:
  /// **'{purpose, select, start{New work, project or puja} money{Buying, investing, signing} travel{Trips and moving house} people{Meetings, interviews, proposals} other{{purpose}}}'**
  String muhuratPurposeHint(String purpose);

  /// No description provided for @muhuratForYouReason.
  ///
  /// In en, this message translates to:
  /// **'{choghadiya} Choghadiya · {planet} hour'**
  String muhuratForYouReason(String choghadiya, String planet);

  /// No description provided for @muhuratForYouStar.
  ///
  /// In en, this message translates to:
  /// **'{strength, select, good{Good for your birth star} weak{Mixed for your birth star} bad{Weak for your birth star, take care} other{{strength}}}'**
  String muhuratForYouStar(String strength);

  /// No description provided for @forYouBestTimesFor.
  ///
  /// In en, this message translates to:
  /// **'{purpose}: best times left today'**
  String forYouBestTimesFor(String purpose);

  /// No description provided for @pitraTitle.
  ///
  /// In en, this message translates to:
  /// **'Pitra Dosha'**
  String get pitraTitle;

  /// No description provided for @pitraSummaryNone.
  ///
  /// In en, this message translates to:
  /// **'No placements in your chart are read as Pitra dosha.'**
  String get pitraSummaryNone;

  /// No description provided for @pitraSummaryPresent.
  ///
  /// In en, this message translates to:
  /// **'Your chart has placements commonly read as Pitra dosha (ancestral karma). Traditional remedies include Shraddha, tarpan on Amavasya and caring for elders.'**
  String get pitraSummaryPresent;

  /// No description provided for @pitraFactor.
  ///
  /// In en, this message translates to:
  /// **'{factor, select, sunWithRahu{The Sun is with Rahu.} sunWithKetu{The Sun is with Ketu.} sunWithSaturn{The Sun is with Saturn.} rahuInNinth{Rahu is in the 9th house (father and ancestors).} ketuInNinth{Ketu is in the 9th house (father and ancestors).} ninthLordWithNode{The 9th lord, {lord}, is with Rahu or Ketu.} other{{factor}}}'**
  String pitraFactor(String factor, String lord);

  /// No description provided for @grahanTitle.
  ///
  /// In en, this message translates to:
  /// **'Grahan Dosha'**
  String get grahanTitle;

  /// No description provided for @grahanSummaryNone.
  ///
  /// In en, this message translates to:
  /// **'Neither the Sun nor the Moon is with Rahu or Ketu.'**
  String get grahanSummaryNone;

  /// No description provided for @grahanSummaryPresent.
  ///
  /// In en, this message translates to:
  /// **'A luminary sits with a node, which is read as Grahan (eclipse) dosha. Traditional remedies include mantra japa and charity, especially on eclipse days.'**
  String get grahanSummaryPresent;

  /// No description provided for @grahanFactor.
  ///
  /// In en, this message translates to:
  /// **'{factor, select, sunWithRahu{Surya Grahan: the Sun is with Rahu.} sunWithKetu{Surya Grahan: the Sun is with Ketu.} moonWithRahu{Chandra Grahan: the Moon is with Rahu.} moonWithKetu{Chandra Grahan: the Moon is with Ketu.} other{{factor}}}'**
  String grahanFactor(String factor);

  /// No description provided for @pastDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'Past days'**
  String get pastDaysTitle;

  /// No description provided for @pastDaysLinkSub.
  ///
  /// In en, this message translates to:
  /// **'Look back at your recent daily guidance'**
  String get pastDaysLinkSub;

  /// No description provided for @pastDaysPremiumNote.
  ///
  /// In en, this message translates to:
  /// **'Premium shows the last {days} days.'**
  String pastDaysPremiumNote(int days);

  /// No description provided for @muhuratWizardTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a muhurat'**
  String get muhuratWizardTitle;

  /// No description provided for @muhuratWizardStepPurpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get muhuratWizardStepPurpose;

  /// No description provided for @muhuratWizardStepWhen.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get muhuratWizardStepWhen;

  /// No description provided for @muhuratWizardStepResults.
  ///
  /// In en, this message translates to:
  /// **'Best days'**
  String get muhuratWizardStepResults;

  /// No description provided for @muhuratWizardPurposeQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is the muhurat for?'**
  String get muhuratWizardPurposeQuestion;

  /// No description provided for @muhuratWizardWhenQuestion.
  ///
  /// In en, this message translates to:
  /// **'From when should we look for {purpose}?'**
  String muhuratWizardWhenQuestion(String purpose);

  /// No description provided for @muhuratWizardStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Start looking from'**
  String get muhuratWizardStartLabel;

  /// No description provided for @muhuratWizardChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get muhuratWizardChange;

  /// No description provided for @muhuratWizardRangeNote.
  ///
  /// In en, this message translates to:
  /// **'We check {days} days from this date for your current location.'**
  String muhuratWizardRangeNote(int days);

  /// No description provided for @muhuratWizardForMe.
  ///
  /// In en, this message translates to:
  /// **'Match my birth star'**
  String get muhuratWizardForMe;

  /// No description provided for @muhuratWizardForMeNote.
  ///
  /// In en, this message translates to:
  /// **'Puts the days that suit your birth nakshatra (Tara Bala) first.'**
  String get muhuratWizardForMeNote;

  /// No description provided for @muhuratWizardFind.
  ///
  /// In en, this message translates to:
  /// **'Find the best days'**
  String get muhuratWizardFind;

  /// No description provided for @muhuratWizardResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Best days for {purpose}'**
  String muhuratWizardResultsTitle(String purpose);

  /// No description provided for @muhuratWizardNone.
  ///
  /// In en, this message translates to:
  /// **'No suitable days in this range. Try a later start date.'**
  String get muhuratWizardNone;

  /// No description provided for @muhuratWizardGoodForYou.
  ///
  /// In en, this message translates to:
  /// **'Good for you · {tara}'**
  String muhuratWizardGoodForYou(String tara);

  /// No description provided for @muhuratWizardWeakForYou.
  ///
  /// In en, this message translates to:
  /// **'Weak for you · {tara}'**
  String muhuratWizardWeakForYou(String tara);

  /// No description provided for @muhuratWizardChangeDates.
  ///
  /// In en, this message translates to:
  /// **'Change dates'**
  String get muhuratWizardChangeDates;

  /// No description provided for @muhuratWizardStartOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get muhuratWizardStartOver;

  /// No description provided for @privacyPromise.
  ///
  /// In en, this message translates to:
  /// **'Your birth details stay private: we never sell them or use them for ads.'**
  String get privacyPromise;

  /// Name of an Indian state or union territory.
  ///
  /// In en, this message translates to:
  /// **'{region, select, andhraPradesh{Andhra Pradesh} arunachalPradesh{Arunachal Pradesh} assam{Assam} bihar{Bihar} chhattisgarh{Chhattisgarh} goa{Goa} gujarat{Gujarat} haryana{Haryana} himachalPradesh{Himachal Pradesh} jharkhand{Jharkhand} karnataka{Karnataka} kerala{Kerala} madhyaPradesh{Madhya Pradesh} maharashtra{Maharashtra} manipur{Manipur} meghalaya{Meghalaya} mizoram{Mizoram} nagaland{Nagaland} odisha{Odisha} punjab{Punjab} rajasthan{Rajasthan} sikkim{Sikkim} tamilNadu{Tamil Nadu} telangana{Telangana} tripura{Tripura} uttarPradesh{Uttar Pradesh} uttarakhand{Uttarakhand} westBengal{West Bengal} andamanNicobar{Andaman and Nicobar Islands} chandigarh{Chandigarh} dadraNagarHaveliDamanDiu{Dadra and Nagar Haveli and Daman and Diu} delhi{Delhi} jammuKashmir{Jammu and Kashmir} ladakh{Ladakh} lakshadweep{Lakshadweep} puducherry{Puducherry} other{{region}}}'**
  String indianRegion(String region);

  /// One-line description of a regional festival.
  ///
  /// In en, this message translates to:
  /// **'{id, select, lohri{Bonfire festival on the eve of Makar Sankranti, with sesame, jaggery and folk songs.} pongal{Tamil harvest festival: fresh rice is boiled with milk and jaggery and offered to the Sun.} uttarayan{Gujarat\'s kite festival, marking the Sun\'s northward journey.} maghBihu{Assam\'s harvest festival of feasts, Meji bonfires and games.} thaiPusam{Festival of Lord Murugan in the Tamil month of Thai, with kavadi offerings.} luiNgaiNi{Seed-sowing festival of the Naga tribes of Manipur and Nagaland.} sekrenyi{Purification festival of the Angami Nagas that begins their new year.} nyokum{Festival of the Nyishi people, praying for a good harvest and prosperity.} phoolDei{Spring festival: children place fresh flowers at every doorstep.} dolJatra{Festival of colours with Radha and Krishna on a swing, on Phalguna Purnima.} yaoshang{Manipur\'s five-day Holi festival, known for the Thabal Chongba dance.} gangaur{Women worship Gauri (Parvati) for a happy married life.} sarhul{Tribal spring festival worshipping the sal tree and nature.} cheiraoba{Meitei New Year: homes are cleaned, a feast is shared and hills are climbed.} navreh{Kashmiri Pandit New Year, begun by looking at a thali of auspicious items.} mopin{Galo festival of prosperity, with rice-flour blessings and the Popir dance.} baisakhi{Harvest festival and the day the Khalsa was founded.} vishu{Malayalam New Year: the day begins with the sight of the Vishukkani.} puthandu{Tamil New Year, the first day of the month of Chithirai.} bohagBihu{Assamese New Year and spring festival, with Bihu songs and dances.} pohelaBoishakh{Bengali New Year, when traders open new account books (Haal Khata).} panaSankranti{Odia New Year: a sweet bel pana drink is offered and shared.} moatsu{Ao Naga festival celebrated after the sowing is done.} buddhaPurnima{The birth, enlightenment and passing of Gautama Buddha.} jamaiSasthi{Bengali festival on which mothers-in-law honour their sons-in-law.} rajaParba{Odisha\'s festival celebrating Mother Earth and womanhood.} rathYatra{Lord Jagannath\'s chariot festival, celebrated grandly in Puri.} harela{Uttarakhand\'s festival of greenery at the start of Shravan.} kharchiPuja{Worship of the fourteen deities at the Chaturdasha Devata temple near Agartala.} hareli{Chhattisgarh\'s festival of greenery, honouring farm tools and cattle.} aadiPerukku{Thanksgiving to rivers and water on the 18th day of the Tamil month Aadi.} hariyaliTeej{Monsoon festival of swings, green clothes and worship of Parvati.} onam{Kerala\'s harvest festival welcoming King Mahabali, with pookalam and sadya.} pola{Farmers decorate and worship their bullocks.} solung{Adi festival for a good harvest and healthy livestock.} hartalikaTeej{Women fast and worship Shiva and Parvati.} nuakhai{Western Odisha\'s festival of eating the season\'s new rice.} karmaPuja{Tribal festival worshipping the Karam tree for prosperity.} jitiya{Mothers keep a waterless fast for their children\'s long life.} mahalaya{Last day of Pitru Paksha, when Bengal invokes Goddess Durga.} bathukamma{Telangana\'s nine-day flower festival for Goddess Gauri begins.} katiBihu{Quiet Bihu of Assam: lamps are lit for the growing paddy.} durgaPuja{Maha Ashtami of Durga Puja, with Kumari Puja and Sandhi Puja.} kojagariLakshmiPuja{Night-long worship of Goddess Lakshmi on Sharad Purnima.} kaliPuja{Worship of Goddess Kali on the new-moon night of Diwali.} gujaratiNewYear{Gujarati New Year, after Diwali, when new account books are opened.} ningolChakouba{Manipur\'s festival when married women are invited home for a feast.} chhathPuja{Offerings to the setting and rising Sun, made while standing in water.} guruNanakJayanti{Birth anniversary of Guru Nanak Dev Ji, the first Sikh Guru.} devDeepawali{Varanasi\'s ghats glow with lamps for the gods on Kartik Purnima.} boitaBandana{Odisha floats small boats to remember its seafaring traders.} karthigaiDeepam{Festival of lamps; the great flame is lit on Tiruvannamalai hill.} hornbillFestival{Nagaland\'s ten-day festival of tribal culture begins.} vaikunthaEkadashi{The gate to Vaikuntha opens in Vishnu temples.} ramadanBegins{The month of fasting from dawn to sunset begins.} shabEBarat{Night of forgiveness and prayer in the month of Sha\'ban.} eidUlFitr{Festival marking the end of Ramadan, with Eid prayers, sevaiyan and charity.} eidUlAdha{Festival of sacrifice, remembering Prophet Ibrahim\'s devotion.} islamicNewYear{First day of Muharram, the start of the Hijri year.} ashura{Tenth of Muharram, remembering the martyrdom of Imam Hussain at Karbala.} miladUnNabi{Birth anniversary of Prophet Muhammad.} ashWednesday{Start of Lent, forty days of prayer and fasting before Easter.} palmSunday{Remembers Jesus\' entry into Jerusalem; the start of Holy Week.} goodFriday{Remembers the crucifixion of Jesus Christ.} easter{Celebrates the resurrection of Jesus Christ.} christmas{Celebrates the birth of Jesus Christ.} guruGobindSinghJayanti{Birth anniversary of Guru Gobind Singh Ji, the tenth Sikh Guru.} holaMohalla{Sikh festival of martial skills and processions, the day after Holi, at Anandpur Sahib.} guruArjanDevMartyrdom{Remembers the martyrdom of Guru Arjan Dev Ji, the fifth Sikh Guru.} guruTeghBahadurMartyrdom{Remembers the martyrdom of Guru Tegh Bahadur Ji, the ninth Sikh Guru.} mahavirJayanti{Birth anniversary of Bhagwan Mahavir, the 24th Tirthankara.} paryushanBegins{Eight days of Jain fasting, prayer and reflection begin.} samvatsari{Day of forgiveness that ends Paryushan: Micchami Dukkadam.} jamshediNavroz{Parsi spring New Year at the equinox, named after King Jamshed.} parsiNewYear{New Year in the Shahenshahi calendar, with fire-temple prayers and feasts.} khordadSal{Birth anniversary of Prophet Zarathustra.} other{{id}}}'**
  String regionalFestivalAbout(String id);

  /// No description provided for @festivalRegionTitle.
  ///
  /// In en, this message translates to:
  /// **'Your state'**
  String get festivalRegionTitle;

  /// No description provided for @festivalRegionAll.
  ///
  /// In en, this message translates to:
  /// **'All states'**
  String get festivalRegionAll;

  /// No description provided for @festivalRegionHint.
  ///
  /// In en, this message translates to:
  /// **'Pick your state to see its festivals on Home and get reminders for them. With All states, the calendar lists every state\'s festivals.'**
  String get festivalRegionHint;

  /// No description provided for @festivalCelebratedIn.
  ///
  /// In en, this message translates to:
  /// **'Celebrated in'**
  String get festivalCelebratedIn;

  /// No description provided for @festivalMoreStates.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String festivalMoreStates(int count);

  /// No description provided for @regionalFestivalNote.
  ///
  /// In en, this message translates to:
  /// **'Regional festivals follow each state\'s own tradition. Local almanacs can differ by a day, so check with your family or temple.'**
  String get regionalFestivalNote;

  /// Name of a religion.
  ///
  /// In en, this message translates to:
  /// **'{faith, select, islam{Islam} christianity{Christianity} sikhism{Sikhism} jainism{Jainism} buddhism{Buddhism} zoroastrianism{Zoroastrianism} other{{faith}}}'**
  String festivalFaith(String faith);

  /// No description provided for @festivalFaithTitle.
  ///
  /// In en, this message translates to:
  /// **'Faith'**
  String get festivalFaithTitle;

  /// No description provided for @faithFestivalNote.
  ///
  /// In en, this message translates to:
  /// **'These dates follow each faith\'s own calendar. Check with your community for local practice.'**
  String get faithFestivalNote;

  /// No description provided for @islamicFestivalNote.
  ///
  /// In en, this message translates to:
  /// **'Islamic dates depend on the local sighting of the crescent moon and can move by a day.'**
  String get islamicFestivalNote;

  /// No description provided for @installAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Install app'**
  String get installAppTitle;

  /// No description provided for @installAppMenuSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open it from your home screen'**
  String get installAppMenuSubtitle;

  /// No description provided for @installAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Put RV Astro Vastu on your home screen and open it in one tap, like any other app. No download from a store needed.'**
  String get installAppSubtitle;

  /// No description provided for @installAppStepsIos.
  ///
  /// In en, this message translates to:
  /// **'On iPhone or iPad, in Safari: tap the Share button, then Add to Home Screen, then Add.'**
  String get installAppStepsIos;

  /// No description provided for @installAppStepsAndroid.
  ///
  /// In en, this message translates to:
  /// **'In Chrome: tap the menu (⋮) at the top right, then Add to Home screen or Install app.'**
  String get installAppStepsAndroid;

  /// No description provided for @installAppStepsDesktop.
  ///
  /// In en, this message translates to:
  /// **'In Chrome or Edge: click the install icon at the right end of the address bar, or open the browser menu and choose Install RV Astro Vastu.'**
  String get installAppStepsDesktop;

  /// No description provided for @installAppPlayHint.
  ///
  /// In en, this message translates to:
  /// **'On Android you can also get the app from Google Play, with daily reminders and a home-screen widget.'**
  String get installAppPlayHint;

  /// No description provided for @installAppGooglePlay.
  ///
  /// In en, this message translates to:
  /// **'Get it on Google Play'**
  String get installAppGooglePlay;

  /// No description provided for @installAppDone.
  ///
  /// In en, this message translates to:
  /// **'RV Astro Vastu is installed. Open it from your home screen.'**
  String get installAppDone;

  /// No description provided for @panditBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Book a Pandit'**
  String get panditBookTitle;

  /// No description provided for @panditFindTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a pandit'**
  String get panditFindTitle;

  /// No description provided for @panditFindIntro.
  ///
  /// In en, this message translates to:
  /// **'Verified pandits near you for any pooja or a consultation. Choose a pandit and a free time; your card is only charged when the pandit accepts.'**
  String get panditFindIntro;

  /// No description provided for @panditMyBookings.
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get panditMyBookings;

  /// No description provided for @panditZipLabel.
  ///
  /// In en, this message translates to:
  /// **'ZIP code'**
  String get panditZipLabel;

  /// No description provided for @panditZipInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a 5-digit US ZIP code'**
  String get panditZipInvalid;

  /// No description provided for @panditPoojaLabel.
  ///
  /// In en, this message translates to:
  /// **'Pooja or service'**
  String get panditPoojaLabel;

  /// No description provided for @panditLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get panditLanguageLabel;

  /// No description provided for @panditAnyLanguage.
  ///
  /// In en, this message translates to:
  /// **'Any language'**
  String get panditAnyLanguage;

  /// No description provided for @panditSearch.
  ///
  /// In en, this message translates to:
  /// **'Find pandits'**
  String get panditSearch;

  /// No description provided for @panditFoundCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pandit serves {place}} other{{count} pandits serve {place}}}'**
  String panditFoundCount(int count, String place);

  /// No description provided for @panditNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No pandit offers {pooja} near {place} yet. Try another pooja or a nearby ZIP code.'**
  String panditNoneFound(String pooja, String place);

  /// No description provided for @panditChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a pandit'**
  String get panditChoose;

  /// No description provided for @panditMilesAway.
  ///
  /// In en, this message translates to:
  /// **'{miles} mi away'**
  String panditMilesAway(int miles);

  /// No description provided for @panditYears.
  ///
  /// In en, this message translates to:
  /// **'{years} yrs experience'**
  String panditYears(int years);

  /// No description provided for @panditDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String panditDurationMinutes(int minutes);

  /// No description provided for @panditNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get panditNew;

  /// No description provided for @panditJoinAsPartner.
  ///
  /// In en, this message translates to:
  /// **'Are you a pandit? Join as a partner'**
  String get panditJoinAsPartner;

  /// No description provided for @panditHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get panditHowTitle;

  /// No description provided for @panditHow1.
  ///
  /// In en, this message translates to:
  /// **'Enter your ZIP code and pick the pooja. You see verified pandits near you with prices and free times.'**
  String get panditHow1;

  /// No description provided for @panditHow2.
  ///
  /// In en, this message translates to:
  /// **'Send a request. Your card is only held; you are charged when the pandit accepts.'**
  String get panditHow2;

  /// No description provided for @panditHow3.
  ///
  /// In en, this message translates to:
  /// **'The pandit is notified at once and accepts within hours. You get updates by email, text or WhatsApp.'**
  String get panditHow3;

  /// No description provided for @panditHow4.
  ///
  /// In en, this message translates to:
  /// **'Get the samagri checklist and follow the vidhi live, step by step, during the pooja.'**
  String get panditHow4;

  /// No description provided for @panditNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Pandit booking isn\'t available yet. Please try again later.'**
  String get panditNotSetUp;

  /// No description provided for @panditLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load. Check your connection and try again.'**
  String get panditLoadFailed;

  /// No description provided for @panditRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get panditRetry;

  /// No description provided for @panditUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This pandit is no longer available for this pooja.'**
  String get panditUnavailable;

  /// No description provided for @panditFindAnother.
  ///
  /// In en, this message translates to:
  /// **'Find another pandit'**
  String get panditFindAnother;

  /// No description provided for @panditReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get panditReviews;

  /// No description provided for @panditChooseDay.
  ///
  /// In en, this message translates to:
  /// **'Choose a day and time'**
  String get panditChooseDay;

  /// No description provided for @panditTimesIn.
  ///
  /// In en, this message translates to:
  /// **'Times are in the pandit\'s time zone ({zone})'**
  String panditTimesIn(String zone);

  /// No description provided for @panditNoTimes.
  ///
  /// In en, this message translates to:
  /// **'No free times in the coming weeks. Please choose another pandit.'**
  String get panditNoTimes;

  /// No description provided for @panditCheckMuhurat.
  ///
  /// In en, this message translates to:
  /// **'Check auspicious times (muhurat)'**
  String get panditCheckMuhurat;

  /// No description provided for @panditYourDetails.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get panditYourDetails;

  /// No description provided for @panditName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get panditName;

  /// No description provided for @panditPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get panditPhone;

  /// No description provided for @panditPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number with area code'**
  String get panditPhoneInvalid;

  /// No description provided for @panditEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get panditEmail;

  /// No description provided for @panditEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get panditEmailInvalid;

  /// No description provided for @panditAddress.
  ///
  /// In en, this message translates to:
  /// **'Address where the pooja will be held'**
  String get panditAddress;

  /// No description provided for @panditRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get panditRequired;

  /// No description provided for @panditNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes for the pandit (optional)'**
  String get panditNotes;

  /// No description provided for @panditNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Occasion, family tradition, gotra, number of people…'**
  String get panditNotesHint;

  /// No description provided for @panditUpdatesBy.
  ///
  /// In en, this message translates to:
  /// **'Send me updates by'**
  String get panditUpdatesBy;

  /// No description provided for @panditByEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get panditByEmail;

  /// No description provided for @panditByText.
  ///
  /// In en, this message translates to:
  /// **'Text (SMS)'**
  String get panditByText;

  /// No description provided for @panditByWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get panditByWhatsApp;

  /// No description provided for @panditRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get panditRepeat;

  /// No description provided for @panditRepeatNone.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get panditRepeatNone;

  /// No description provided for @panditRepeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get panditRepeatMonthly;

  /// No description provided for @panditRepeatYearly.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get panditRepeatYearly;

  /// No description provided for @panditRepeatNote.
  ///
  /// In en, this message translates to:
  /// **'We\'ll book the same pandit and time for the next date and remind you to confirm it.'**
  String get panditRepeatNote;

  /// No description provided for @panditHoldNote.
  ///
  /// In en, this message translates to:
  /// **'Your card is only held now. You\'re charged when the pandit accepts (within {hours} hours); otherwise the hold is released.'**
  String panditHoldNote(int hours);

  /// No description provided for @panditCancelRule.
  ///
  /// In en, this message translates to:
  /// **'Free cancellation up to {hours} hours before. Full refund if the pandit cancels.'**
  String panditCancelRule(int hours);

  /// No description provided for @panditRequestButton.
  ///
  /// In en, this message translates to:
  /// **'Request · {price}'**
  String panditRequestButton(String price);

  /// No description provided for @panditPickTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a time first'**
  String get panditPickTime;

  /// No description provided for @panditPickContact.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one way to get updates'**
  String get panditPickContact;

  /// No description provided for @panditSlotTaken.
  ///
  /// In en, this message translates to:
  /// **'That time was just taken. Please choose another.'**
  String get panditSlotTaken;

  /// No description provided for @panditSignInToBook.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to book.'**
  String get panditSignInToBook;

  /// No description provided for @panditBookFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the request. Please try again.'**
  String get panditBookFailed;

  /// No description provided for @panditNoBookings.
  ///
  /// In en, this message translates to:
  /// **'No pandit bookings yet.'**
  String get panditNoBookings;

  /// No description provided for @panditStatusDue.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get panditStatusDue;

  /// No description provided for @panditStatusPendingPayment.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get panditStatusPendingPayment;

  /// No description provided for @panditStatusRequested.
  ///
  /// In en, this message translates to:
  /// **'Waiting for pandit'**
  String get panditStatusRequested;

  /// No description provided for @panditStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get panditStatusAccepted;

  /// No description provided for @panditStatusOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get panditStatusOnTheWay;

  /// No description provided for @panditStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get panditStatusInProgress;

  /// No description provided for @panditStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get panditStatusCompleted;

  /// No description provided for @panditStatusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get panditStatusDeclined;

  /// No description provided for @panditStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get panditStatusExpired;

  /// No description provided for @panditStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get panditStatusCancelled;

  /// No description provided for @panditDueNote.
  ///
  /// In en, this message translates to:
  /// **'Your next date is ready. Confirm and pay to send the request.'**
  String get panditDueNote;

  /// No description provided for @panditPendingNote.
  ///
  /// In en, this message translates to:
  /// **'Payment wasn\'t completed, so the request wasn\'t sent.'**
  String get panditPendingNote;

  /// No description provided for @panditRequestedNote.
  ///
  /// In en, this message translates to:
  /// **'Your card is held. The pandit answers by {time}.'**
  String panditRequestedNote(String time);

  /// No description provided for @panditAcceptedNote.
  ///
  /// In en, this message translates to:
  /// **'Confirmed. Get the samagri ready with the checklist.'**
  String get panditAcceptedNote;

  /// No description provided for @panditOnTheWayNote.
  ///
  /// In en, this message translates to:
  /// **'Your pandit is on the way.'**
  String get panditOnTheWayNote;

  /// No description provided for @panditReleasedNote.
  ///
  /// In en, this message translates to:
  /// **'The hold on your card was released. You weren\'t charged.'**
  String get panditReleasedNote;

  /// No description provided for @panditRefundedNote.
  ///
  /// In en, this message translates to:
  /// **'{amount} refunded.'**
  String panditRefundedNote(String amount);

  /// No description provided for @panditIssueOpen.
  ///
  /// In en, this message translates to:
  /// **'Problem reported. We\'ll contact you.'**
  String get panditIssueOpen;

  /// No description provided for @panditIssueResolved.
  ///
  /// In en, this message translates to:
  /// **'Problem resolved.'**
  String get panditIssueResolved;

  /// No description provided for @panditPayToSend.
  ///
  /// In en, this message translates to:
  /// **'Pay {price} and send'**
  String panditPayToSend(String price);

  /// No description provided for @panditCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get panditCall;

  /// No description provided for @panditSamagriAndVidhi.
  ///
  /// In en, this message translates to:
  /// **'Samagri and vidhi'**
  String get panditSamagriAndVidhi;

  /// No description provided for @panditRate.
  ///
  /// In en, this message translates to:
  /// **'Rate the pandit'**
  String get panditRate;

  /// No description provided for @panditBookAgain.
  ///
  /// In en, this message translates to:
  /// **'Book again'**
  String get panditBookAgain;

  /// No description provided for @panditCancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get panditCancelBooking;

  /// No description provided for @panditReport.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get panditReport;

  /// No description provided for @panditCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking?'**
  String get panditCancelTitle;

  /// No description provided for @panditCancelRefund.
  ///
  /// In en, this message translates to:
  /// **'You\'ll get your money back in full (or the hold is released).'**
  String get panditCancelRefund;

  /// No description provided for @panditCancelNoRefund.
  ///
  /// In en, this message translates to:
  /// **'It\'s less than {hours} hours before the pooja, so there\'s no refund.'**
  String panditCancelNoRefund(int hours);

  /// No description provided for @panditKeep.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get panditKeep;

  /// No description provided for @panditRateTitle.
  ///
  /// In en, this message translates to:
  /// **'How was {name}?'**
  String panditRateTitle(String name);

  /// No description provided for @panditRateHint.
  ///
  /// In en, this message translates to:
  /// **'Tell other families about your pooja (optional)'**
  String get panditRateHint;

  /// No description provided for @panditLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get panditLater;

  /// No description provided for @panditSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get panditSend;

  /// No description provided for @panditReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get panditReportTitle;

  /// No description provided for @panditReportHint.
  ///
  /// In en, this message translates to:
  /// **'What went wrong?'**
  String get panditReportHint;

  /// No description provided for @panditReportSent.
  ///
  /// In en, this message translates to:
  /// **'Thank you. We\'ll look into it and contact you.'**
  String get panditReportSent;

  /// No description provided for @panditActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get panditActionFailed;

  /// No description provided for @panditTooEarly.
  ///
  /// In en, this message translates to:
  /// **'That\'s only possible closer to the pooja time.'**
  String get panditTooEarly;

  /// No description provided for @panditPaymentExpired.
  ///
  /// In en, this message translates to:
  /// **'The card hold expired, so the booking couldn\'t be confirmed.'**
  String get panditPaymentExpired;

  /// No description provided for @panditWrongStatus.
  ///
  /// In en, this message translates to:
  /// **'This booking has already changed. Pull down to refresh.'**
  String get panditWrongStatus;

  /// No description provided for @poojaSatyanarayan.
  ///
  /// In en, this message translates to:
  /// **'Satyanarayan Puja'**
  String get poojaSatyanarayan;

  /// No description provided for @poojaGrihaPravesh.
  ///
  /// In en, this message translates to:
  /// **'Griha Pravesh'**
  String get poojaGrihaPravesh;

  /// No description provided for @poojaGanesh.
  ///
  /// In en, this message translates to:
  /// **'Ganesh Puja'**
  String get poojaGanesh;

  /// No description provided for @poojaLakshmi.
  ///
  /// In en, this message translates to:
  /// **'Lakshmi Puja'**
  String get poojaLakshmi;

  /// No description provided for @poojaRudrabhishek.
  ///
  /// In en, this message translates to:
  /// **'Rudrabhishek'**
  String get poojaRudrabhishek;

  /// No description provided for @poojaNavgraha.
  ///
  /// In en, this message translates to:
  /// **'Navgraha Shanti'**
  String get poojaNavgraha;

  /// No description provided for @poojaHavan.
  ///
  /// In en, this message translates to:
  /// **'Havan'**
  String get poojaHavan;

  /// No description provided for @poojaVastuShanti.
  ///
  /// In en, this message translates to:
  /// **'Vastu Shanti'**
  String get poojaVastuShanti;

  /// No description provided for @poojaSundarkand.
  ///
  /// In en, this message translates to:
  /// **'Sundarkand Path'**
  String get poojaSundarkand;

  /// No description provided for @poojaMahamrityunjaya.
  ///
  /// In en, this message translates to:
  /// **'Mahamrityunjaya Jaap'**
  String get poojaMahamrityunjaya;

  /// No description provided for @poojaNamkaran.
  ///
  /// In en, this message translates to:
  /// **'Namkaran (naming)'**
  String get poojaNamkaran;

  /// No description provided for @poojaMundan.
  ///
  /// In en, this message translates to:
  /// **'Mundan'**
  String get poojaMundan;

  /// No description provided for @poojaAnnaprashan.
  ///
  /// In en, this message translates to:
  /// **'Annaprashan (first food)'**
  String get poojaAnnaprashan;

  /// No description provided for @poojaUpanayana.
  ///
  /// In en, this message translates to:
  /// **'Upanayana (sacred thread)'**
  String get poojaUpanayana;

  /// No description provided for @poojaVivah.
  ///
  /// In en, this message translates to:
  /// **'Vivah (wedding)'**
  String get poojaVivah;

  /// No description provided for @poojaShraddh.
  ///
  /// In en, this message translates to:
  /// **'Shraddh'**
  String get poojaShraddh;

  /// No description provided for @poojaKaalSarp.
  ///
  /// In en, this message translates to:
  /// **'Kaal Sarp Dosh Puja'**
  String get poojaKaalSarp;

  /// No description provided for @poojaConsultation.
  ///
  /// In en, this message translates to:
  /// **'Consultation'**
  String get poojaConsultation;

  /// No description provided for @vidhiLiveNow.
  ///
  /// In en, this message translates to:
  /// **'Live now: follow along as the pandit moves through each step.'**
  String get vidhiLiveNow;

  /// No description provided for @vidhiBeforeDay.
  ///
  /// In en, this message translates to:
  /// **'Get the samagri ready before the day. During the pooja, the current step lights up here.'**
  String get vidhiBeforeDay;

  /// No description provided for @vidhiSamagri.
  ///
  /// In en, this message translates to:
  /// **'Samagri checklist'**
  String get vidhiSamagri;

  /// No description provided for @vidhiSamagriCount.
  ///
  /// In en, this message translates to:
  /// **'{have} of {total} ready'**
  String vidhiSamagriCount(int have, int total);

  /// No description provided for @vidhiSteps.
  ///
  /// In en, this message translates to:
  /// **'Vidhi, step by step'**
  String get vidhiSteps;

  /// No description provided for @vidhiNextStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String vidhiNextStep(int step, int total);

  /// No description provided for @vidhiFullGuide.
  ///
  /// In en, this message translates to:
  /// **'Full puja guide, katha and aarti'**
  String get vidhiFullGuide;

  /// No description provided for @partnerMenu.
  ///
  /// In en, this message translates to:
  /// **'Pandit partner login'**
  String get partnerMenu;

  /// No description provided for @partnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Pandit partner'**
  String get partnerTitle;

  /// No description provided for @partnerJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join as a pandit'**
  String get partnerJoinTitle;

  /// No description provided for @partnerSignInPrompt.
  ///
  /// In en, this message translates to:
  /// **'Pandits sign in with their own account to receive bookings, manage their calendar and get paid.'**
  String get partnerSignInPrompt;

  /// No description provided for @partnerSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create account'**
  String get partnerSignIn;

  /// No description provided for @partnerSignInNeeded.
  ///
  /// In en, this message translates to:
  /// **'Please sign in with an email account first.'**
  String get partnerSignInNeeded;

  /// No description provided for @partnerWhy1.
  ///
  /// In en, this message translates to:
  /// **'Families near you find you by ZIP code, pooja and language.'**
  String get partnerWhy1;

  /// No description provided for @partnerWhy2.
  ///
  /// In en, this message translates to:
  /// **'You set your poojas, prices and hours. Accept only what suits you.'**
  String get partnerWhy2;

  /// No description provided for @partnerWhy3.
  ///
  /// In en, this message translates to:
  /// **'Paid straight to your bank. You keep {keep}% of your price.'**
  String partnerWhy3(int keep);

  /// No description provided for @partnerWhy4.
  ///
  /// In en, this message translates to:
  /// **'Live vidhi on screen helps the family follow every step.'**
  String get partnerWhy4;

  /// No description provided for @partnerDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Name shown to families'**
  String get partnerDisplayName;

  /// No description provided for @partnerBio.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get partnerBio;

  /// No description provided for @partnerBioHint.
  ///
  /// In en, this message translates to:
  /// **'Training, traditions you follow, poojas you specialise in…'**
  String get partnerBioHint;

  /// No description provided for @partnerYears.
  ///
  /// In en, this message translates to:
  /// **'Years of experience'**
  String get partnerYears;

  /// No description provided for @partnerBaseZip.
  ///
  /// In en, this message translates to:
  /// **'Your ZIP code'**
  String get partnerBaseZip;

  /// No description provided for @partnerRadius.
  ///
  /// In en, this message translates to:
  /// **'I travel up to {miles} miles'**
  String partnerRadius(int miles);

  /// No description provided for @partnerTimeZone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get partnerTimeZone;

  /// No description provided for @partnerLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages you perform in'**
  String get partnerLanguages;

  /// No description provided for @partnerNotifyBy.
  ///
  /// In en, this message translates to:
  /// **'Tell me about new requests by'**
  String get partnerNotifyBy;

  /// No description provided for @partnerAgree.
  ///
  /// In en, this message translates to:
  /// **'I confirm the details are true, I will perform poojas as booked, and I agree to the partner terms and the cancellation policy.'**
  String get partnerAgree;

  /// No description provided for @partnerAgreeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm the partner terms'**
  String get partnerAgreeRequired;

  /// No description provided for @partnerPickLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one language'**
  String get partnerPickLanguage;

  /// No description provided for @partnerApply.
  ///
  /// In en, this message translates to:
  /// **'Apply to join'**
  String get partnerApply;

  /// No description provided for @partnerSaveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get partnerSaveProfile;

  /// No description provided for @partnerReviewNote.
  ///
  /// In en, this message translates to:
  /// **'We review every pandit before they appear to families, usually within 2 days.'**
  String get partnerReviewNote;

  /// No description provided for @partnerPending.
  ///
  /// In en, this message translates to:
  /// **'Your profile is being reviewed. Meanwhile, add your poojas, hours and payouts.'**
  String get partnerPending;

  /// No description provided for @partnerSuspended.
  ///
  /// In en, this message translates to:
  /// **'Your partner account is paused. Please contact support.'**
  String get partnerSuspended;

  /// No description provided for @partnerRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get partnerRequests;

  /// No description provided for @partnerSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get partnerSchedule;

  /// No description provided for @partnerSetup.
  ///
  /// In en, this message translates to:
  /// **'Setup'**
  String get partnerSetup;

  /// No description provided for @partnerEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get partnerEarnings;

  /// No description provided for @partnerNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No new requests. You\'ll be notified the moment one arrives.'**
  String get partnerNoRequests;

  /// No description provided for @partnerNotListedYet.
  ///
  /// In en, this message translates to:
  /// **'You\'ll get requests once you\'re approved and payouts are set up.'**
  String get partnerNotListedYet;

  /// No description provided for @partnerNoUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming poojas.'**
  String get partnerNoUpcoming;

  /// No description provided for @partnerYouGet.
  ///
  /// In en, this message translates to:
  /// **'You get {net} (family pays {price})'**
  String partnerYouGet(String net, String price);

  /// No description provided for @partnerAnswerBy.
  ///
  /// In en, this message translates to:
  /// **'Answer by {time}'**
  String partnerAnswerBy(String time);

  /// No description provided for @partnerAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get partnerAccept;

  /// No description provided for @partnerDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get partnerDecline;

  /// No description provided for @partnerDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline this request?'**
  String get partnerDeclineTitle;

  /// No description provided for @partnerCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this pooja? The family gets a full refund.'**
  String get partnerCancelTitle;

  /// No description provided for @partnerReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get partnerReasonHint;

  /// No description provided for @partnerConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get partnerConfirm;

  /// No description provided for @partnerDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get partnerDone;

  /// No description provided for @partnerDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get partnerDirections;

  /// No description provided for @partnerOnMyWay.
  ///
  /// In en, this message translates to:
  /// **'On my way'**
  String get partnerOnMyWay;

  /// No description provided for @partnerStartPooja.
  ///
  /// In en, this message translates to:
  /// **'Start pooja'**
  String get partnerStartPooja;

  /// No description provided for @partnerContinuePooja.
  ///
  /// In en, this message translates to:
  /// **'Continue pooja'**
  String get partnerContinuePooja;

  /// No description provided for @partnerComplete.
  ///
  /// In en, this message translates to:
  /// **'Pooja complete'**
  String get partnerComplete;

  /// No description provided for @partnerChecklist.
  ///
  /// In en, this message translates to:
  /// **'To start receiving bookings'**
  String get partnerChecklist;

  /// No description provided for @partnerStepProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get partnerStepProfile;

  /// No description provided for @partnerStepPoojas.
  ///
  /// In en, this message translates to:
  /// **'Poojas and prices'**
  String get partnerStepPoojas;

  /// No description provided for @partnerStepHours.
  ///
  /// In en, this message translates to:
  /// **'Weekly hours'**
  String get partnerStepHours;

  /// No description provided for @partnerStepPayouts.
  ///
  /// In en, this message translates to:
  /// **'Payouts'**
  String get partnerStepPayouts;

  /// No description provided for @partnerStepApproval.
  ///
  /// In en, this message translates to:
  /// **'Approval'**
  String get partnerStepApproval;

  /// No description provided for @partnerPayouts.
  ///
  /// In en, this message translates to:
  /// **'Payouts'**
  String get partnerPayouts;

  /// No description provided for @partnerPayoutsOn.
  ///
  /// In en, this message translates to:
  /// **'Payouts are on. Your share of each pooja is sent 24 hours after it (unless the family reports a problem), then Stripe pays it to your bank.'**
  String get partnerPayoutsOn;

  /// No description provided for @partnerPayoutsOff.
  ///
  /// In en, this message translates to:
  /// **'Set up payouts with Stripe (2–5 minutes: ID and bank account). You keep {keep}% of your price; Stripe sends your tax forms.'**
  String partnerPayoutsOff(int keep);

  /// No description provided for @partnerPayoutsSetup.
  ///
  /// In en, this message translates to:
  /// **'Set up payouts'**
  String get partnerPayoutsSetup;

  /// No description provided for @partnerPayoutsContinue.
  ///
  /// In en, this message translates to:
  /// **'Finish payout setup'**
  String get partnerPayoutsContinue;

  /// No description provided for @partnerPayoutsCheck.
  ///
  /// In en, this message translates to:
  /// **'I\'ve finished, check again'**
  String get partnerPayoutsCheck;

  /// No description provided for @partnerPayoutsDashboard.
  ///
  /// In en, this message translates to:
  /// **'Payouts and tax forms'**
  String get partnerPayoutsDashboard;

  /// No description provided for @partnerPoojas.
  ///
  /// In en, this message translates to:
  /// **'Poojas and prices'**
  String get partnerPoojas;

  /// No description provided for @partnerYouReceive.
  ///
  /// In en, this message translates to:
  /// **'Families see your price; you receive {keep}% of it.'**
  String partnerYouReceive(int keep);

  /// No description provided for @partnerNet.
  ///
  /// In en, this message translates to:
  /// **'you get {amount}'**
  String partnerNet(String amount);

  /// No description provided for @partnerAddPooja.
  ///
  /// In en, this message translates to:
  /// **'Add a pooja'**
  String get partnerAddPooja;

  /// No description provided for @partnerPrice.
  ///
  /// In en, this message translates to:
  /// **'Price (dakshina)'**
  String get partnerPrice;

  /// No description provided for @partnerPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a price of at least \$10'**
  String get partnerPriceInvalid;

  /// No description provided for @partnerDuration.
  ///
  /// In en, this message translates to:
  /// **'Takes about'**
  String get partnerDuration;

  /// No description provided for @partnerOffered.
  ///
  /// In en, this message translates to:
  /// **'Offered'**
  String get partnerOffered;

  /// No description provided for @partnerRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get partnerRemove;

  /// No description provided for @partnerSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get partnerSave;

  /// No description provided for @partnerSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get partnerSaved;

  /// No description provided for @partnerHours.
  ///
  /// In en, this message translates to:
  /// **'Weekly hours'**
  String get partnerHours;

  /// No description provided for @partnerHoursNote.
  ///
  /// In en, this message translates to:
  /// **'Families can book poojas that fit inside these hours, at least a day ahead.'**
  String get partnerHoursNote;

  /// No description provided for @partnerOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get partnerOff;

  /// No description provided for @partnerDaysOff.
  ///
  /// In en, this message translates to:
  /// **'Days off'**
  String get partnerDaysOff;

  /// No description provided for @partnerAddDayOff.
  ///
  /// In en, this message translates to:
  /// **'Add a day off'**
  String get partnerAddDayOff;

  /// No description provided for @partnerProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get partnerProfile;

  /// No description provided for @partnerThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get partnerThisMonth;

  /// No description provided for @partnerUpcomingPay.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get partnerUpcomingPay;

  /// No description provided for @partnerAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get partnerAllTime;

  /// No description provided for @partnerPayoutNote.
  ///
  /// In en, this message translates to:
  /// **'Amounts after the platform commission. Each pooja\'s share is sent 24 hours after it; Stripe then pays out to your bank on its usual schedule.'**
  String get partnerPayoutNote;

  /// No description provided for @partnerHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get partnerHistory;

  /// No description provided for @adminTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminTitle;

  /// No description provided for @adminOnly.
  ///
  /// In en, this message translates to:
  /// **'Only admins can open this page.'**
  String get adminOnly;

  /// No description provided for @adminPandits.
  ///
  /// In en, this message translates to:
  /// **'Pandits'**
  String get adminPandits;

  /// No description provided for @adminIssues.
  ///
  /// In en, this message translates to:
  /// **'Problems'**
  String get adminIssues;

  /// No description provided for @adminNoPandits.
  ///
  /// In en, this message translates to:
  /// **'No pandits yet.'**
  String get adminNoPandits;

  /// No description provided for @adminNoIssues.
  ///
  /// In en, this message translates to:
  /// **'No reported problems.'**
  String get adminNoIssues;

  /// No description provided for @adminPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get adminPending;

  /// No description provided for @adminApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get adminApproved;

  /// No description provided for @adminSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get adminSuspended;

  /// No description provided for @adminApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get adminApprove;

  /// No description provided for @adminSuspend.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get adminSuspend;

  /// No description provided for @adminPayoutsReady.
  ///
  /// In en, this message translates to:
  /// **'Payouts ready'**
  String get adminPayoutsReady;

  /// No description provided for @adminPayoutsNotReady.
  ///
  /// In en, this message translates to:
  /// **'Payouts not set up'**
  String get adminPayoutsNotReady;

  /// No description provided for @adminRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get adminRefund;

  /// No description provided for @adminRefundMax.
  ///
  /// In en, this message translates to:
  /// **'Up to {amount}'**
  String adminRefundMax(String amount);

  /// No description provided for @adminRefunded.
  ///
  /// In en, this message translates to:
  /// **'{amount} refunded'**
  String adminRefunded(String amount);

  /// No description provided for @adminResolve.
  ///
  /// In en, this message translates to:
  /// **'Mark resolved'**
  String get adminResolve;

  /// No description provided for @panditDurationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} hr'**
  String panditDurationHours(String hours);

  /// No description provided for @partnerSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'RV Astro Vastu Partner'**
  String get partnerSignInTitle;

  /// No description provided for @partnerSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get partnerSignInButton;

  /// No description provided for @partnerNewHere.
  ///
  /// In en, this message translates to:
  /// **'New pandit? Registration is free and takes about 15 minutes.'**
  String get partnerNewHere;

  /// No description provided for @partnerRegister.
  ///
  /// In en, this message translates to:
  /// **'Register as a pandit'**
  String get partnerRegister;

  /// No description provided for @joinResume.
  ///
  /// In en, this message translates to:
  /// **'Continue your application (step {step} of {total})'**
  String joinResume(int step, int total);

  /// No description provided for @joinHowLong.
  ///
  /// In en, this message translates to:
  /// **'About 15 minutes. Your progress is saved after each step.'**
  String get joinHowLong;

  /// No description provided for @joinStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String joinStepOf(int step, int total);

  /// No description provided for @joinStepAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get joinStepAccount;

  /// No description provided for @joinStepAbout.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get joinStepAbout;

  /// No description provided for @joinStepTraining.
  ///
  /// In en, this message translates to:
  /// **'Training and experience'**
  String get joinStepTraining;

  /// No description provided for @joinStepWork.
  ///
  /// In en, this message translates to:
  /// **'Current work and references'**
  String get joinStepWork;

  /// No description provided for @joinStepIdentity.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity'**
  String get joinStepIdentity;

  /// No description provided for @joinStepAddress.
  ///
  /// In en, this message translates to:
  /// **'Verify your address'**
  String get joinStepAddress;

  /// No description provided for @joinStepServices.
  ///
  /// In en, this message translates to:
  /// **'Poojas, prices and hours'**
  String get joinStepServices;

  /// No description provided for @joinStepPayouts.
  ///
  /// In en, this message translates to:
  /// **'Payouts and agreements'**
  String get joinStepPayouts;

  /// No description provided for @joinContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get joinContinue;

  /// No description provided for @joinSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit application'**
  String get joinSubmit;

  /// No description provided for @joinAccountNote.
  ///
  /// In en, this message translates to:
  /// **'This is your own pandit sign-in, separate from the family app. We\'ll send booking requests to this mobile number.'**
  String get joinAccountNote;

  /// No description provided for @joinMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get joinMobile;

  /// No description provided for @joinAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a profile photo'**
  String get joinAddPhoto;

  /// No description provided for @joinLegalName.
  ///
  /// In en, this message translates to:
  /// **'Full legal name (as on your ID)'**
  String get joinLegalName;

  /// No description provided for @joinDob.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get joinDob;

  /// No description provided for @joinDobRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your date of birth'**
  String get joinDobRequired;

  /// No description provided for @joinHomeAddress.
  ///
  /// In en, this message translates to:
  /// **'Home address'**
  String get joinHomeAddress;

  /// No description provided for @joinStreet.
  ///
  /// In en, this message translates to:
  /// **'Street and apartment'**
  String get joinStreet;

  /// No description provided for @joinCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get joinCity;

  /// No description provided for @joinState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get joinState;

  /// No description provided for @joinAddressPrivate.
  ///
  /// In en, this message translates to:
  /// **'Kept private. Families only see your city and distance.'**
  String get joinAddressPrivate;

  /// No description provided for @joinTraining.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get joinTraining;

  /// No description provided for @joinTrainingGurukul.
  ///
  /// In en, this message translates to:
  /// **'Gurukul / Veda Pathshala'**
  String get joinTrainingGurukul;

  /// No description provided for @joinTrainingUniversity.
  ///
  /// In en, this message translates to:
  /// **'Sanskrit university degree'**
  String get joinTrainingUniversity;

  /// No description provided for @joinTrainingFamily.
  ///
  /// In en, this message translates to:
  /// **'Family tradition (parampara)'**
  String get joinTrainingFamily;

  /// No description provided for @joinTrainingTemple.
  ///
  /// In en, this message translates to:
  /// **'Temple training'**
  String get joinTrainingTemple;

  /// No description provided for @joinOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get joinOther;

  /// No description provided for @joinNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get joinNone;

  /// No description provided for @joinInstitution.
  ///
  /// In en, this message translates to:
  /// **'Institution and year'**
  String get joinInstitution;

  /// No description provided for @joinQualification.
  ///
  /// In en, this message translates to:
  /// **'Qualification'**
  String get joinQualification;

  /// No description provided for @joinSpecialities.
  ///
  /// In en, this message translates to:
  /// **'Poojas you specialise in'**
  String get joinSpecialities;

  /// No description provided for @joinCertificates.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Upload certificates (optional)} =1{1 certificate added · add another} other{{count} certificates added · add another}}'**
  String joinCertificates(int count);

  /// No description provided for @joinTrainingRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose your training'**
  String get joinTrainingRequired;

  /// No description provided for @joinWorkNote.
  ///
  /// In en, this message translates to:
  /// **'Tell families where you serve today. Temple priests are welcome; poojas here fit around your temple hours.'**
  String get joinWorkNote;

  /// No description provided for @joinCurrentWork.
  ///
  /// In en, this message translates to:
  /// **'Current work'**
  String get joinCurrentWork;

  /// No description provided for @joinWorkTemple.
  ///
  /// In en, this message translates to:
  /// **'Temple priest, part of my week'**
  String get joinWorkTemple;

  /// No description provided for @joinWorkIndependent.
  ///
  /// In en, this message translates to:
  /// **'Independent pandit, full time'**
  String get joinWorkIndependent;

  /// No description provided for @joinWorkOtherJob.
  ///
  /// In en, this message translates to:
  /// **'Pandit alongside another job'**
  String get joinWorkOtherJob;

  /// No description provided for @joinTemple.
  ///
  /// In en, this message translates to:
  /// **'Temple or organisation (optional)'**
  String get joinTemple;

  /// No description provided for @joinRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get joinRole;

  /// No description provided for @joinSince.
  ///
  /// In en, this message translates to:
  /// **'Since (year)'**
  String get joinSince;

  /// No description provided for @joinFreeDays.
  ///
  /// In en, this message translates to:
  /// **'Days you\'re free for home poojas'**
  String get joinFreeDays;

  /// No description provided for @joinFreeWeekends.
  ///
  /// In en, this message translates to:
  /// **'Weekends and evenings'**
  String get joinFreeWeekends;

  /// No description provided for @joinFreeAny.
  ///
  /// In en, this message translates to:
  /// **'Any day'**
  String get joinFreeAny;

  /// No description provided for @joinFreeWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get joinFreeWeekdays;

  /// No description provided for @joinReferences.
  ///
  /// In en, this message translates to:
  /// **'Two references'**
  String get joinReferences;

  /// No description provided for @joinReferencesNote.
  ///
  /// In en, this message translates to:
  /// **'A temple trustee, a family you have served, or another pandit. We call them before approval.'**
  String get joinReferencesNote;

  /// No description provided for @joinRefName.
  ///
  /// In en, this message translates to:
  /// **'Reference {number}: name'**
  String joinRefName(int number);

  /// No description provided for @joinRefRelation.
  ///
  /// In en, this message translates to:
  /// **'How they know you'**
  String get joinRefRelation;

  /// No description provided for @joinRefRelationHint.
  ///
  /// In en, this message translates to:
  /// **'Temple trustee, family served, fellow pandit…'**
  String get joinRefRelationHint;

  /// No description provided for @joinWorkRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose your current work and add two references'**
  String get joinWorkRequired;

  /// No description provided for @joinIdNote.
  ///
  /// In en, this message translates to:
  /// **'Families let you into their homes, so every pandit verifies their identity. It takes about 2 minutes with Stripe Identity; we never see or store your ID images.'**
  String get joinIdNote;

  /// No description provided for @joinIdStep1.
  ///
  /// In en, this message translates to:
  /// **'Photograph a government ID'**
  String get joinIdStep1;

  /// No description provided for @joinIdStep1Detail.
  ///
  /// In en, this message translates to:
  /// **'US driver\'s license or state ID (also checks your address), US or Indian passport'**
  String get joinIdStep1Detail;

  /// No description provided for @joinIdStep2.
  ///
  /// In en, this message translates to:
  /// **'Take a selfie'**
  String get joinIdStep2;

  /// No description provided for @joinIdStep2Detail.
  ///
  /// In en, this message translates to:
  /// **'Matched to the photo on your ID'**
  String get joinIdStep2Detail;

  /// No description provided for @joinVerifyId.
  ///
  /// In en, this message translates to:
  /// **'Verify with ID and selfie'**
  String get joinVerifyId;

  /// No description provided for @joinVerifyIdAgain.
  ///
  /// In en, this message translates to:
  /// **'Try the ID check again'**
  String get joinVerifyIdAgain;

  /// No description provided for @joinIdVerified.
  ///
  /// In en, this message translates to:
  /// **'Identity verified: {name}.'**
  String joinIdVerified(String name);

  /// No description provided for @joinIdChecking.
  ///
  /// In en, this message translates to:
  /// **'Stripe is checking your ID. This usually takes a minute; you can continue meanwhile.'**
  String get joinIdChecking;

  /// No description provided for @joinIdReview.
  ///
  /// In en, this message translates to:
  /// **'Your ID was checked, but the name or details differ from your application. Our team will review it; you can continue.'**
  String get joinIdReview;

  /// No description provided for @joinIdRetry.
  ///
  /// In en, this message translates to:
  /// **'The ID check couldn\'t be completed (for example a blurry photo). Please try again.'**
  String get joinIdRetry;

  /// No description provided for @joinIdRequired.
  ///
  /// In en, this message translates to:
  /// **'Please verify your identity to continue'**
  String get joinIdRequired;

  /// No description provided for @joinCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get joinCheckAgain;

  /// No description provided for @joinAddressMatched.
  ///
  /// In en, this message translates to:
  /// **'Address verified. Your ID shows {address}, the same as your home address. No document needed.'**
  String joinAddressMatched(String address);

  /// No description provided for @joinAddressInReview.
  ///
  /// In en, this message translates to:
  /// **'Document received. Our team checks it, usually the same day. You can continue.'**
  String get joinAddressInReview;

  /// No description provided for @joinAddressDifferent.
  ///
  /// In en, this message translates to:
  /// **'Your ID shows a different address, so we need one document with your name and current home address, dated in the last 90 days.'**
  String get joinAddressDifferent;

  /// No description provided for @joinAddressPending.
  ///
  /// In en, this message translates to:
  /// **'If the address on your driver\'s license matches your home address, it\'s verified automatically once the ID check finishes. Otherwise, upload one document with your name and current address, dated in the last 90 days.'**
  String get joinAddressPending;

  /// No description provided for @joinAddressRejected.
  ///
  /// In en, this message translates to:
  /// **'Your last document wasn\'t accepted: {reason}'**
  String joinAddressRejected(String reason);

  /// No description provided for @joinDocType.
  ///
  /// In en, this message translates to:
  /// **'Document type'**
  String get joinDocType;

  /// No description provided for @joinDocUtility.
  ///
  /// In en, this message translates to:
  /// **'Utility bill (electric, water, gas, internet)'**
  String get joinDocUtility;

  /// No description provided for @joinDocLease.
  ///
  /// In en, this message translates to:
  /// **'Lease or mortgage statement'**
  String get joinDocLease;

  /// No description provided for @joinDocBank.
  ///
  /// In en, this message translates to:
  /// **'Bank statement'**
  String get joinDocBank;

  /// No description provided for @joinDocGovernment.
  ///
  /// In en, this message translates to:
  /// **'Government letter'**
  String get joinDocGovernment;

  /// No description provided for @joinUploadDoc.
  ///
  /// In en, this message translates to:
  /// **'Upload a photo of the document'**
  String get joinUploadDoc;

  /// No description provided for @joinDocPrivate.
  ///
  /// In en, this message translates to:
  /// **'We check it against {address}. Kept private: only our review team can open it.'**
  String joinDocPrivate(String address);

  /// No description provided for @joinAddressRequired.
  ///
  /// In en, this message translates to:
  /// **'Please verify your address to continue'**
  String get joinAddressRequired;

  /// No description provided for @joinServicesRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one pooja with a price, and your weekly hours'**
  String get joinServicesRequired;

  /// No description provided for @joinPayoutsLater.
  ///
  /// In en, this message translates to:
  /// **'You can submit now and finish payouts later; you\'ll appear to families once payouts are on.'**
  String get joinPayoutsLater;

  /// No description provided for @joinAgreements.
  ///
  /// In en, this message translates to:
  /// **'Agreements'**
  String get joinAgreements;

  /// No description provided for @joinAgreeTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the partner terms and the platform commission.'**
  String get joinAgreeTerms;

  /// No description provided for @joinAgreeConduct.
  ///
  /// In en, this message translates to:
  /// **'Code of conduct: I\'ll arrive on time, perform the pooja as described, and keep families\' details private.'**
  String get joinAgreeConduct;

  /// No description provided for @joinAgreeCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancellation policy: I\'ll answer requests within 12 hours; if I cancel, the family is refunded in full.'**
  String get joinAgreeCancel;

  /// No description provided for @joinMissingAbout.
  ///
  /// In en, this message translates to:
  /// **'Please complete About you: legal name, date of birth, address and languages'**
  String get joinMissingAbout;

  /// No description provided for @joinMissingAge.
  ///
  /// In en, this message translates to:
  /// **'Pandits must be 18 or older'**
  String get joinMissingAge;

  /// No description provided for @trackTitle.
  ///
  /// In en, this message translates to:
  /// **'Your application'**
  String get trackTitle;

  /// No description provided for @trackReceived.
  ///
  /// In en, this message translates to:
  /// **'Application received'**
  String get trackReceived;

  /// No description provided for @trackReceivedNote.
  ///
  /// In en, this message translates to:
  /// **'Usually approved within 2–3 days. We\'ll text and email you.'**
  String get trackReceivedNote;

  /// No description provided for @trackIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get trackIdentity;

  /// No description provided for @trackIdentityDone.
  ///
  /// In en, this message translates to:
  /// **'ID and selfie matched by Stripe Identity'**
  String get trackIdentityDone;

  /// No description provided for @trackIdentityChecking.
  ///
  /// In en, this message translates to:
  /// **'Stripe is checking your ID'**
  String get trackIdentityChecking;

  /// No description provided for @trackIdentityReview.
  ///
  /// In en, this message translates to:
  /// **'Our team is reviewing your ID'**
  String get trackIdentityReview;

  /// No description provided for @trackIdentityRetry.
  ///
  /// In en, this message translates to:
  /// **'Please try the ID check again'**
  String get trackIdentityRetry;

  /// No description provided for @trackAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get trackAddress;

  /// No description provided for @trackAddressMatched.
  ///
  /// In en, this message translates to:
  /// **'Matched the address on your ID'**
  String get trackAddressMatched;

  /// No description provided for @trackAddressVerified.
  ///
  /// In en, this message translates to:
  /// **'Document accepted'**
  String get trackAddressVerified;

  /// No description provided for @trackAddressReview.
  ///
  /// In en, this message translates to:
  /// **'Our team is checking your document'**
  String get trackAddressReview;

  /// No description provided for @trackAddressRejected.
  ///
  /// In en, this message translates to:
  /// **'Document not accepted; please upload another'**
  String get trackAddressRejected;

  /// No description provided for @trackReferences.
  ///
  /// In en, this message translates to:
  /// **'References and a short call'**
  String get trackReferences;

  /// No description provided for @trackReferencesNote.
  ///
  /// In en, this message translates to:
  /// **'We call your references and may set up a 15-minute video call about your training'**
  String get trackReferencesNote;

  /// No description provided for @trackPayoutsDone.
  ///
  /// In en, this message translates to:
  /// **'Payouts are on'**
  String get trackPayoutsDone;

  /// No description provided for @trackPayoutsTodo.
  ///
  /// In en, this message translates to:
  /// **'Set up payouts in Setup to receive bookings'**
  String get trackPayoutsTodo;

  /// No description provided for @trackApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved and listed'**
  String get trackApproved;

  /// No description provided for @trackApprovedNote.
  ///
  /// In en, this message translates to:
  /// **'Families near you can book you'**
  String get trackApprovedNote;

  /// No description provided for @trackFix.
  ///
  /// In en, this message translates to:
  /// **'Fix this'**
  String get trackFix;

  /// No description provided for @adminSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Application submitted'**
  String get adminSubmitted;

  /// No description provided for @adminNotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Application not submitted yet'**
  String get adminNotSubmitted;

  /// No description provided for @adminIdentity.
  ///
  /// In en, this message translates to:
  /// **'ID: {status} · name on ID: {name} {note}'**
  String adminIdentity(String status, String name, String note);

  /// No description provided for @adminAcceptId.
  ///
  /// In en, this message translates to:
  /// **'Accept ID'**
  String get adminAcceptId;

  /// No description provided for @adminRejectId.
  ///
  /// In en, this message translates to:
  /// **'Ask for a new ID check'**
  String get adminRejectId;

  /// No description provided for @adminAddress.
  ///
  /// In en, this message translates to:
  /// **'Address: {status}'**
  String adminAddress(String status);

  /// No description provided for @adminViewDocument.
  ///
  /// In en, this message translates to:
  /// **'View document'**
  String get adminViewDocument;

  /// No description provided for @adminAddressOk.
  ///
  /// In en, this message translates to:
  /// **'Address OK'**
  String get adminAddressOk;

  /// No description provided for @adminAddressReject.
  ///
  /// In en, this message translates to:
  /// **'Reject document'**
  String get adminAddressReject;

  /// No description provided for @adminReferences.
  ///
  /// In en, this message translates to:
  /// **'References'**
  String get adminReferences;

  /// No description provided for @adminReferencesChecked.
  ///
  /// In en, this message translates to:
  /// **'Mark references checked'**
  String get adminReferencesChecked;

  /// No description provided for @adminCertificate.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get adminCertificate;

  /// No description provided for @adminRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get adminRejectTitle;

  /// No description provided for @adminRejectHint.
  ///
  /// In en, this message translates to:
  /// **'Shown to the pandit, e.g. older than 90 days'**
  String get adminRejectHint;

  /// No description provided for @partnerLoginTagline.
  ///
  /// In en, this message translates to:
  /// **'For pandits and purohits: your bookings, calendar and payments'**
  String get partnerLoginTagline;

  /// No description provided for @partnerSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String partnerSignedInAs(String email);

  /// No description provided for @partnerContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue to the partner portal'**
  String get partnerContinue;

  /// No description provided for @partnerUseAnotherAccount.
  ///
  /// In en, this message translates to:
  /// **'Use a different account'**
  String get partnerUseAnotherAccount;

  /// No description provided for @partnerYourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get partnerYourName;

  /// No description provided for @partnerCreateAndRegister.
  ///
  /// In en, this message translates to:
  /// **'Create account and register'**
  String get partnerCreateAndRegister;

  /// No description provided for @partnerSameAccount.
  ///
  /// In en, this message translates to:
  /// **'Already use RV Astro Vastu? Sign in with the same email; your pandit profile is added to it.'**
  String get partnerSameAccount;

  /// No description provided for @partnerFamilyApp.
  ///
  /// In en, this message translates to:
  /// **'Go to the family app'**
  String get partnerFamilyApp;

  /// No description provided for @partnerSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get partnerSignOut;

  /// No description provided for @accountTabMine.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get accountTabMine;

  /// No description provided for @accountTabPartner.
  ///
  /// In en, this message translates to:
  /// **'Pandit partner'**
  String get accountTabPartner;

  /// No description provided for @navPandit.
  ///
  /// In en, this message translates to:
  /// **'Pandit'**
  String get navPandit;

  /// No description provided for @panditAtHome.
  ///
  /// In en, this message translates to:
  /// **'At my home'**
  String get panditAtHome;

  /// No description provided for @panditOnline.
  ///
  /// In en, this message translates to:
  /// **'Online (video)'**
  String get panditOnline;

  /// No description provided for @panditOnlineShort.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get panditOnlineShort;

  /// No description provided for @panditHomeNote.
  ///
  /// In en, this message translates to:
  /// **'Verified pandits who come to your home.'**
  String get panditHomeNote;

  /// No description provided for @panditOnlineNote.
  ///
  /// In en, this message translates to:
  /// **'A pandit performs the pooja live on video, in your family\'s names and gotra. Book from anywhere.'**
  String get panditOnlineNote;

  /// No description provided for @panditNotOnline.
  ///
  /// In en, this message translates to:
  /// **'This pandit doesn\'t do this pooja online.'**
  String get panditNotOnline;

  /// No description provided for @panditAddressNeeded.
  ///
  /// In en, this message translates to:
  /// **'Please add the address.'**
  String get panditAddressNeeded;

  /// No description provided for @partnerVideoLinkNeeded.
  ///
  /// In en, this message translates to:
  /// **'Add a meeting link that starts with https://'**
  String get partnerVideoLinkNeeded;

  /// No description provided for @panditYourLocalTime.
  ///
  /// In en, this message translates to:
  /// **'Your time: {time}'**
  String panditYourLocalTime(String time);

  /// No description provided for @panditShipPrasad.
  ///
  /// In en, this message translates to:
  /// **'Send prasad by post'**
  String get panditShipPrasad;

  /// No description provided for @panditShipPrasadNote.
  ///
  /// In en, this message translates to:
  /// **'The pandit posts the prasad to your address after the pooja.'**
  String get panditShipPrasadNote;

  /// No description provided for @panditSankalp.
  ///
  /// In en, this message translates to:
  /// **'Sankalp'**
  String get panditSankalp;

  /// No description provided for @panditSankalpNote.
  ///
  /// In en, this message translates to:
  /// **'Names the pandit says in the sankalp. Your saved family profiles are listed; the gotra is saved on them for next time.'**
  String get panditSankalpNote;

  /// No description provided for @panditSankalpAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a name'**
  String get panditSankalpAdd;

  /// No description provided for @panditGotraOf.
  ///
  /// In en, this message translates to:
  /// **'{gotra} gotra'**
  String panditGotraOf(String gotra);

  /// No description provided for @profileGotra.
  ///
  /// In en, this message translates to:
  /// **'Gotra (optional)'**
  String get profileGotra;

  /// No description provided for @profileGotraHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Kashyap'**
  String get profileGotraHint;

  /// No description provided for @profileGotraHelp.
  ///
  /// In en, this message translates to:
  /// **'Said in the sankalp when you book a pandit.'**
  String get profileGotraHelp;

  /// No description provided for @panditJoinVideo.
  ///
  /// In en, this message translates to:
  /// **'Join video'**
  String get panditJoinVideo;

  /// No description provided for @partnerOpenVideo.
  ///
  /// In en, this message translates to:
  /// **'Open video'**
  String get partnerOpenVideo;

  /// No description provided for @partnerVideoLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Meeting link'**
  String get partnerVideoLinkTitle;

  /// No description provided for @partnerVideoLinkHelp.
  ///
  /// In en, this message translates to:
  /// **'Zoom, Google Meet or any https link the family can open.'**
  String get partnerVideoLinkHelp;

  /// No description provided for @partnerChangeLink.
  ///
  /// In en, this message translates to:
  /// **'Change link'**
  String get partnerChangeLink;

  /// No description provided for @partnerOnlineTitle.
  ///
  /// In en, this message translates to:
  /// **'Perform poojas online'**
  String get partnerOnlineTitle;

  /// No description provided for @partnerOnlineNote.
  ///
  /// In en, this message translates to:
  /// **'Families anywhere can book you for a pooja on video.'**
  String get partnerOnlineNote;

  /// No description provided for @partnerOnlinePriceNote.
  ///
  /// In en, this message translates to:
  /// **'Set an online price on each pooja you perform online (tap the pooja below).'**
  String get partnerOnlinePriceNote;

  /// No description provided for @partnerOnlinePrice.
  ///
  /// In en, this message translates to:
  /// **'Online price (optional)'**
  String get partnerOnlinePrice;

  /// No description provided for @partnerOnlinePriceHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave empty if you don\'t do this pooja online.'**
  String get partnerOnlinePriceHelp;

  /// No description provided for @partnerOnlinePriceShort.
  ///
  /// In en, this message translates to:
  /// **'{price} online'**
  String partnerOnlinePriceShort(String price);

  /// No description provided for @panditHubNext.
  ///
  /// In en, this message translates to:
  /// **'Your next pooja'**
  String get panditHubNext;

  /// No description provided for @panditHubInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{today} =1{tomorrow} other{in {count} days}}'**
  String panditHubInDays(int count);

  /// No description provided for @panditHubDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get panditHubDetails;

  /// No description provided for @panditHubSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search a pooja, e.g. Satyanarayan'**
  String get panditHubSearchHint;

  /// No description provided for @panditHubSetZip.
  ///
  /// In en, this message translates to:
  /// **'ZIP code'**
  String get panditHubSetZip;

  /// No description provided for @panditHubZipPrompt.
  ///
  /// In en, this message translates to:
  /// **'Add your ZIP code to see pandits and prices near you.'**
  String get panditHubZipPrompt;

  /// No description provided for @panditHubForYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get panditHubForYou;

  /// No description provided for @panditHubForYouNote.
  ///
  /// In en, this message translates to:
  /// **'From your Kundali, Calendar, Vastu plans and family'**
  String get panditHubForYouNote;

  /// No description provided for @panditSuggestionSource.
  ///
  /// In en, this message translates to:
  /// **'{source, select, kundali{FROM YOUR KUNDALI} calendar{FROM THE CALENDAR} vastu{FROM YOUR VASTU PLAN} family{FAMILY} other{FOR YOU}}'**
  String panditSuggestionSource(String source);

  /// No description provided for @panditSuggestManglik.
  ///
  /// In en, this message translates to:
  /// **'Manglik dosha in {name}\'s chart. Families often do a Navgraha Shanti puja for it.'**
  String panditSuggestManglik(String name);

  /// No description provided for @panditSuggestKaalSarp.
  ///
  /// In en, this message translates to:
  /// **'Kaal Sarp dosha in {name}\'s chart. A Kaal Sarp dosh puja is the usual remedy.'**
  String panditSuggestKaalSarp(String name);

  /// No description provided for @panditSuggestSadeSati.
  ///
  /// In en, this message translates to:
  /// **'{name} is in Sade Sati. A Navgraha Shanti puja is often done during it.'**
  String panditSuggestSadeSati(String name);

  /// No description provided for @panditSuggestPitra.
  ///
  /// In en, this message translates to:
  /// **'Pitru dosha signs in {name}\'s chart. A Shraddh or pitru puja is the usual remedy.'**
  String panditSuggestPitra(String name);

  /// No description provided for @panditSuggestFestival.
  ///
  /// In en, this message translates to:
  /// **'{festival} is on {date}. Book a pandit for the puja.'**
  String panditSuggestFestival(String festival, String date);

  /// No description provided for @panditSuggestPurnima.
  ///
  /// In en, this message translates to:
  /// **'Purnima is on {date}: the traditional day for Satyanarayan katha.'**
  String panditSuggestPurnima(String date);

  /// No description provided for @panditSuggestVastu.
  ///
  /// In en, this message translates to:
  /// **'Your plan \"{plan}\" has major Vastu issues. Vastu Shanti is the usual remedy.'**
  String panditSuggestVastu(String plan);

  /// No description provided for @panditSuggestNamkaran.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s naming ceremony is usually done in the first weeks.'**
  String panditSuggestNamkaran(String name);

  /// No description provided for @panditSuggestAnnaprashan.
  ///
  /// In en, this message translates to:
  /// **'{name} is near the usual age for Annaprashan, the first rice.'**
  String panditSuggestAnnaprashan(String name);

  /// No description provided for @panditSuggestMundan.
  ///
  /// In en, this message translates to:
  /// **'{name} is at the usual age for Mundan.'**
  String panditSuggestMundan(String name);

  /// No description provided for @panditSuggestUpanayana.
  ///
  /// In en, this message translates to:
  /// **'{name} is at the usual age for Upanayana (sacred thread).'**
  String panditSuggestUpanayana(String name);

  /// No description provided for @panditSeePandits.
  ///
  /// In en, this message translates to:
  /// **'See pandits'**
  String get panditSeePandits;

  /// No description provided for @panditHubBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse by occasion'**
  String get panditHubBrowse;

  /// No description provided for @panditCategory.
  ///
  /// In en, this message translates to:
  /// **'{category, select, popular{Popular} home{Home} family{Family} planets{Planets & dosha} festivals{Festivals} remembrance{Remembrance} talk{Talk to a pandit} other{Poojas}}'**
  String panditCategory(String category);

  /// No description provided for @panditFromPrice.
  ///
  /// In en, this message translates to:
  /// **'from {price}'**
  String panditFromPrice(String price);

  /// No description provided for @panditNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No pandits yet'**
  String get panditNoneYet;

  /// No description provided for @panditHubTopNear.
  ///
  /// In en, this message translates to:
  /// **'Top pandits near you'**
  String get panditHubTopNear;

  /// No description provided for @panditHubTopOnline.
  ///
  /// In en, this message translates to:
  /// **'Top pandits online'**
  String get panditHubTopOnline;

  /// No description provided for @panditHubTopEmpty.
  ///
  /// In en, this message translates to:
  /// **'No pandits listed near you yet. Try Online.'**
  String get panditHubTopEmpty;

  /// No description provided for @panditHubTopEmptyOnline.
  ///
  /// In en, this message translates to:
  /// **'No pandits online yet.'**
  String get panditHubTopEmptyOnline;

  /// No description provided for @panditIdVerified.
  ///
  /// In en, this message translates to:
  /// **'ID verified'**
  String get panditIdVerified;

  /// No description provided for @panditPickServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Book {name}'**
  String panditPickServiceTitle(String name);

  /// No description provided for @panditHubNoServices.
  ///
  /// In en, this message translates to:
  /// **'This pandit has no poojas listed here.'**
  String get panditHubNoServices;

  /// No description provided for @panditHubTalk.
  ///
  /// In en, this message translates to:
  /// **'Talk to a Pandit'**
  String get panditHubTalk;

  /// No description provided for @panditHubTalkAstrologer.
  ///
  /// In en, this message translates to:
  /// **'Consult our astrologer'**
  String get panditHubTalkAstrologer;

  /// No description provided for @panditHubTalkAstrologerNote.
  ///
  /// In en, this message translates to:
  /// **'Kundali, marriage, career or Vastu, by phone, WhatsApp or video.'**
  String get panditHubTalkAstrologerNote;

  /// No description provided for @panditHubTalkPandit.
  ///
  /// In en, this message translates to:
  /// **'Ask a pandit on video'**
  String get panditHubTalkPandit;

  /// No description provided for @panditHubTalkPanditNote.
  ///
  /// In en, this message translates to:
  /// **'Muhurat, which pooja to do, samagri questions: a short video consultation.'**
  String get panditHubTalkPanditNote;

  /// No description provided for @panditHubRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat and past'**
  String get panditHubRepeat;

  /// No description provided for @panditHubDue.
  ///
  /// In en, this message translates to:
  /// **'Next date {date} is ready to confirm'**
  String panditHubDue(String date);

  /// No description provided for @panditConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get panditConfirm;

  /// No description provided for @panditRateShort.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get panditRateShort;

  /// No description provided for @panditHubWhy.
  ///
  /// In en, this message translates to:
  /// **'Why families book here'**
  String get panditHubWhy;

  /// No description provided for @panditHubTrust1.
  ///
  /// In en, this message translates to:
  /// **'Every pandit is ID-verified (government ID and a live selfie) before they appear.'**
  String get panditHubTrust1;

  /// No description provided for @panditHubTrust2.
  ///
  /// In en, this message translates to:
  /// **'Your card is only held; you pay when the pandit accepts. Free cancellation up to 24 hours before.'**
  String get panditHubTrust2;

  /// No description provided for @panditHubTrust3.
  ///
  /// In en, this message translates to:
  /// **'The samagri checklist and the vidhi, step by step, follow the pandit live on your phone.'**
  String get panditHubTrust3;

  /// No description provided for @panditHubTrust4.
  ///
  /// In en, this message translates to:
  /// **'Sankalp names and gotra come from your family profiles, so you never type them twice.'**
  String get panditHubTrust4;

  /// No description provided for @panditLinkNext.
  ///
  /// In en, this message translates to:
  /// **'Your next pooja: {pooja}'**
  String panditLinkNext(String pooja);

  /// No description provided for @panditLinkBookRemedy.
  ///
  /// In en, this message translates to:
  /// **'Book a pandit for this'**
  String get panditLinkBookRemedy;

  /// No description provided for @panditLinkBookForDay.
  ///
  /// In en, this message translates to:
  /// **'Book a pandit'**
  String get panditLinkBookForDay;

  /// No description provided for @panditLinkVastuShanti.
  ///
  /// In en, this message translates to:
  /// **'Book Vastu Shanti'**
  String get panditLinkVastuShanti;

  /// No description provided for @panditLinkVastuShantiNote.
  ///
  /// In en, this message translates to:
  /// **'A pandit can do Vastu Shanti for the issues in this plan, at home or online.'**
  String get panditLinkVastuShantiNote;

  /// No description provided for @partnerPaidOut.
  ///
  /// In en, this message translates to:
  /// **'Payment sent'**
  String get partnerPaidOut;

  /// No description provided for @partnerPayoutAfter.
  ///
  /// In en, this message translates to:
  /// **'Paid 24 hours after the pooja'**
  String get partnerPayoutAfter;

  /// No description provided for @joinIdLocked.
  ///
  /// In en, this message translates to:
  /// **'Matches your verified ID, so it can\'t be changed here. Contact us if it\'s wrong.'**
  String get joinIdLocked;

  /// No description provided for @joinAddressRecheck.
  ///
  /// In en, this message translates to:
  /// **'Your address has been checked. If you change it, you\'ll need to send a new proof of address, and your profile is reviewed again before families see it.'**
  String get joinAddressRecheck;

  /// No description provided for @panditTooManyHolds.
  ///
  /// In en, this message translates to:
  /// **'You already have two bookings waiting for payment. Pay for one or wait a few minutes, then try again.'**
  String get panditTooManyHolds;

  /// No description provided for @accountDeleteBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account can\'t be deleted yet'**
  String get accountDeleteBlockedTitle;

  /// No description provided for @accountDeleteBlockedBookings.
  ///
  /// In en, this message translates to:
  /// **'You have a pooja booked that hasn\'t happened yet. Cancel it under Pandit → My bookings, or wait until it\'s done, then delete your account.'**
  String get accountDeleteBlockedBookings;

  /// No description provided for @accountDeleteBlockedPoojas.
  ///
  /// In en, this message translates to:
  /// **'As a pandit you have poojas coming up or requests waiting. Finish, decline or cancel them first.'**
  String get accountDeleteBlockedPoojas;

  /// No description provided for @accountDeleteBlockedPayouts.
  ///
  /// In en, this message translates to:
  /// **'Money for a recent pooja is still on its way to you (it\'s sent 24 hours after the pooja). Try again once it has arrived.'**
  String get accountDeleteBlockedPayouts;

  /// No description provided for @panditCountryUs.
  ///
  /// In en, this message translates to:
  /// **'USA'**
  String get panditCountryUs;

  /// No description provided for @panditCountryIndia.
  ///
  /// In en, this message translates to:
  /// **'India'**
  String get panditCountryIndia;

  /// No description provided for @panditPinLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN code'**
  String get panditPinLabel;

  /// No description provided for @panditPinOrCity.
  ///
  /// In en, this message translates to:
  /// **'PIN code or city'**
  String get panditPinOrCity;

  /// No description provided for @panditPinInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a 6-digit PIN code, or pick a city from the list.'**
  String get panditPinInvalid;

  /// No description provided for @panditPostalInvalid.
  ///
  /// In en, this message translates to:
  /// **'That ZIP or PIN code doesn\'t match this pandit\'s country.'**
  String get panditPostalInvalid;

  /// No description provided for @panditHubSetPin.
  ///
  /// In en, this message translates to:
  /// **'Set PIN or city'**
  String get panditHubSetPin;

  /// No description provided for @panditHubPinPrompt.
  ///
  /// In en, this message translates to:
  /// **'Set your PIN code or city to see pandits near you and their prices.'**
  String get panditHubPinPrompt;

  /// No description provided for @panditKmAway.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String panditKmAway(int km);

  /// No description provided for @panditPriceOnRequest.
  ///
  /// In en, this message translates to:
  /// **'Price on request'**
  String get panditPriceOnRequest;

  /// No description provided for @panditPriceToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Price to be confirmed'**
  String get panditPriceToConfirm;

  /// No description provided for @panditPayDirectShort.
  ///
  /// In en, this message translates to:
  /// **'No online payment: the pandit confirms the price, and you pay them directly (UPI or cash) after the pooja.'**
  String get panditPayDirectShort;

  /// No description provided for @panditHow2Direct.
  ///
  /// In en, this message translates to:
  /// **'Send your request: nothing to pay now. The pandit confirms the price, and you pay them directly by UPI or cash after the pooja.'**
  String get panditHow2Direct;

  /// No description provided for @panditDirectNote.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay now. The pandit answers within {hours} hours and confirms the price; you pay them directly (UPI or cash) after the pooja. You can cancel any time before.'**
  String panditDirectNote(int hours);

  /// No description provided for @panditSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get panditSendRequest;

  /// No description provided for @panditRequestSentDirect.
  ///
  /// In en, this message translates to:
  /// **'Request sent. The pandit will confirm the price; you pay them directly after the pooja.'**
  String get panditRequestSentDirect;

  /// No description provided for @panditRequestedDirectNote.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the pandit to accept and confirm the price (by {time}). Nothing to pay now.'**
  String panditRequestedDirectNote(String time);

  /// No description provided for @panditAcceptedDirectNote.
  ///
  /// In en, this message translates to:
  /// **'Confirmed for {price}. Pay the pandit directly after the pooja, by UPI or cash.'**
  String panditAcceptedDirectNote(String price);

  /// No description provided for @panditNotAvailableNote.
  ///
  /// In en, this message translates to:
  /// **'The pandit isn\'t available for this time. Please choose another pandit.'**
  String get panditNotAvailableNote;

  /// No description provided for @panditCancelDirect.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking? The pandit will be told the time is free again.'**
  String get panditCancelDirect;

  /// No description provided for @panditPayByUpi.
  ///
  /// In en, this message translates to:
  /// **'Pay {price} by UPI'**
  String panditPayByUpi(String price);

  /// No description provided for @panditUpiOfPandit.
  ///
  /// In en, this message translates to:
  /// **'Pandit\'s UPI ID: {upi}'**
  String panditUpiOfPandit(String upi);

  /// No description provided for @panditCopyUpi.
  ///
  /// In en, this message translates to:
  /// **'Copy UPI ID'**
  String get panditCopyUpi;

  /// No description provided for @panditUpiCopied.
  ///
  /// In en, this message translates to:
  /// **'UPI ID copied'**
  String get panditUpiCopied;

  /// No description provided for @partnerCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get partnerCountry;

  /// No description provided for @partnerIndiaNote.
  ///
  /// In en, this message translates to:
  /// **'In India, families pay you directly (UPI or cash) after the pooja. You pay the RV Astro Vastu commission by UPI.'**
  String get partnerIndiaNote;

  /// No description provided for @partnerBasePin.
  ///
  /// In en, this message translates to:
  /// **'Your PIN code'**
  String get partnerBasePin;

  /// No description provided for @partnerRadiusKm.
  ///
  /// In en, this message translates to:
  /// **'I travel up to {km} km'**
  String partnerRadiusKm(int km);

  /// No description provided for @partnerStepUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI ID added'**
  String get partnerStepUpi;

  /// No description provided for @partnerUpiTitle.
  ///
  /// In en, this message translates to:
  /// **'Your UPI ID'**
  String get partnerUpiTitle;

  /// No description provided for @partnerUpiNote.
  ///
  /// In en, this message translates to:
  /// **'Families pay you here after the pooja. Each completed pooja adds a {pct}% commission, which you pay to RV Astro Vastu by UPI.'**
  String partnerUpiNote(int pct);

  /// No description provided for @partnerUpiLabel.
  ///
  /// In en, this message translates to:
  /// **'UPI ID'**
  String get partnerUpiLabel;

  /// No description provided for @partnerUpiInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a UPI ID like name@okicici.'**
  String get partnerUpiInvalid;

  /// No description provided for @partnerPriceOnRequest.
  ///
  /// In en, this message translates to:
  /// **'Price on request'**
  String get partnerPriceOnRequest;

  /// No description provided for @partnerPriceOnRequestNote.
  ///
  /// In en, this message translates to:
  /// **'You quote the price for each booking when you accept it.'**
  String get partnerPriceOnRequestNote;

  /// No description provided for @partnerPriceOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a price between ₹100 and ₹5,00,000.'**
  String get partnerPriceOutOfRange;

  /// No description provided for @partnerPriceNeeded.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your price to accept.'**
  String get partnerPriceNeeded;

  /// No description provided for @partnerConfirmPriceTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your price'**
  String get partnerConfirmPriceTitle;

  /// No description provided for @partnerConfirmPriceNote.
  ///
  /// In en, this message translates to:
  /// **'The family pays you this amount directly after the pooja.'**
  String get partnerConfirmPriceNote;

  /// No description provided for @partnerCommissionOnPrice.
  ///
  /// In en, this message translates to:
  /// **'Commission {pct}%: {amount}'**
  String partnerCommissionOnPrice(int pct, String amount);

  /// No description provided for @partnerDirectPrice.
  ///
  /// In en, this message translates to:
  /// **'Your price {price}, paid to you by the family. You can change it when accepting.'**
  String partnerDirectPrice(String price);

  /// No description provided for @partnerDirectQuote.
  ///
  /// In en, this message translates to:
  /// **'Price on request: set your price when you accept.'**
  String get partnerDirectQuote;

  /// No description provided for @partnerDirectEarningsNote.
  ///
  /// In en, this message translates to:
  /// **'Families pay you directly after each pooja. The commission is shown above.'**
  String get partnerDirectEarningsNote;

  /// No description provided for @partnerPaidDirect.
  ///
  /// In en, this message translates to:
  /// **'Paid to you by the family'**
  String get partnerPaidDirect;

  /// No description provided for @partnerCommissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Commission due'**
  String get partnerCommissionTitle;

  /// No description provided for @partnerCommissionHow.
  ///
  /// In en, this message translates to:
  /// **'{pct}% of each completed pooja. Pay within {days} days, and keep it under {limit}, to stay listed.'**
  String partnerCommissionHow(int pct, String limit, int days);

  /// No description provided for @partnerCommissionNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing due. Thank you!'**
  String get partnerCommissionNothing;

  /// No description provided for @partnerCommissionPending.
  ///
  /// In en, this message translates to:
  /// **'{amount} waiting for confirmation'**
  String partnerCommissionPending(String amount);

  /// No description provided for @partnerCommissionPayBy.
  ///
  /// In en, this message translates to:
  /// **'Please pay by {date} to stay listed.'**
  String partnerCommissionPayBy(String date);

  /// No description provided for @partnerCommissionBlocked.
  ///
  /// In en, this message translates to:
  /// **'You are hidden from search until the commission is paid.'**
  String get partnerCommissionBlocked;

  /// No description provided for @partnerCommissionPayTo.
  ///
  /// In en, this message translates to:
  /// **'Pay to UPI ID {upi}'**
  String partnerCommissionPayTo(String upi);

  /// No description provided for @partnerCommissionPayNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now by UPI'**
  String get partnerCommissionPayNow;

  /// No description provided for @partnerCommissionUpiNote.
  ///
  /// In en, this message translates to:
  /// **'RV Astro Vastu commission'**
  String get partnerCommissionUpiNote;

  /// No description provided for @partnerReportPayment.
  ///
  /// In en, this message translates to:
  /// **'I\'ve paid'**
  String get partnerReportPayment;

  /// No description provided for @partnerUtrHelp.
  ///
  /// In en, this message translates to:
  /// **'After paying, enter the amount and the UPI transaction ID (UTR, 12 digits) from your UPI app.'**
  String get partnerUtrHelp;

  /// No description provided for @partnerAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get partnerAmountLabel;

  /// No description provided for @partnerAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount you paid.'**
  String get partnerAmountInvalid;

  /// No description provided for @partnerUtrLabel.
  ///
  /// In en, this message translates to:
  /// **'UPI transaction ID (UTR)'**
  String get partnerUtrLabel;

  /// No description provided for @partnerUtrInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the UTR from your UPI app (usually 12 digits).'**
  String get partnerUtrInvalid;

  /// No description provided for @partnerUtrUsed.
  ///
  /// In en, this message translates to:
  /// **'This UTR was already entered.'**
  String get partnerUtrUsed;

  /// No description provided for @partnerTooManyPending.
  ///
  /// In en, this message translates to:
  /// **'You have 3 payments waiting for confirmation. Please wait until we check them.'**
  String get partnerTooManyPending;

  /// No description provided for @partnerSendUtr.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get partnerSendUtr;

  /// No description provided for @partnerPaymentReported.
  ///
  /// In en, this message translates to:
  /// **'Thank you! We\'ll confirm your payment shortly.'**
  String get partnerPaymentReported;

  /// No description provided for @partnerPaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'{status, select, confirmed{Confirmed} rejected{Not received} other{Waiting}}'**
  String partnerPaymentStatus(String status);

  /// No description provided for @joinStepUpi.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get joinStepUpi;

  /// No description provided for @joinUpiNote.
  ///
  /// In en, this message translates to:
  /// **'Families pay you directly at this UPI ID. You can change it later in Setup.'**
  String get joinUpiNote;

  /// No description provided for @joinMissingUpi.
  ///
  /// In en, this message translates to:
  /// **'Add your UPI ID so families can pay you.'**
  String get joinMissingUpi;

  /// No description provided for @joinIdUploadNote.
  ///
  /// In en, this message translates to:
  /// **'Upload a clear photo of your Aadhaar, PAN, voter ID, passport or driving licence. We check it by hand, usually within 2 days.'**
  String get joinIdUploadNote;

  /// No description provided for @joinIdTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'ID type'**
  String get joinIdTypeLabel;

  /// No description provided for @joinIdType.
  ///
  /// In en, this message translates to:
  /// **'{type, select, aadhaar{Aadhaar card} pan{PAN card} voter{Voter ID} passport{Passport} driving{Driving licence} other{ID}}'**
  String joinIdType(String type);

  /// No description provided for @joinIdShowsAddress.
  ///
  /// In en, this message translates to:
  /// **'This ID shows my current home address'**
  String get joinIdShowsAddress;

  /// No description provided for @joinIdUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload ID photo'**
  String get joinIdUpload;

  /// No description provided for @joinIdUploadAgain.
  ///
  /// In en, this message translates to:
  /// **'Upload a different photo'**
  String get joinIdUploadAgain;

  /// No description provided for @joinIdUploaded.
  ///
  /// In en, this message translates to:
  /// **'ID received. We\'ll check it soon, usually within 2 days.'**
  String get joinIdUploaded;

  /// No description provided for @joinIdVerifiedManual.
  ///
  /// In en, this message translates to:
  /// **'ID verified.'**
  String get joinIdVerifiedManual;

  /// No description provided for @joinIdPrivate.
  ///
  /// In en, this message translates to:
  /// **'Your ID is stored privately. Only you and our verification team can see it.'**
  String get joinIdPrivate;

  /// No description provided for @joinAddressIndia.
  ///
  /// In en, this message translates to:
  /// **'Upload a proof of your home address: Aadhaar, an electricity or phone bill, a rent agreement or a bank statement.'**
  String get joinAddressIndia;

  /// No description provided for @adminCommission.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get adminCommission;

  /// No description provided for @adminCommissionNote.
  ///
  /// In en, this message translates to:
  /// **'Indian pandits pay commission by UPI and enter the UTR. Check your bank or UPI app, then confirm.'**
  String get adminCommissionNote;

  /// No description provided for @adminNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No commission payments yet.'**
  String get adminNoPayments;

  /// No description provided for @adminConfirmPayment.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get adminConfirmPayment;

  /// No description provided for @adminRejectPayment.
  ///
  /// In en, this message translates to:
  /// **'Not received'**
  String get adminRejectPayment;

  /// No description provided for @adminStillDue.
  ///
  /// In en, this message translates to:
  /// **'Still due after this: {amount}'**
  String adminStillDue(String amount);

  /// No description provided for @adminOwes.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount} in commission'**
  String adminOwes(String amount);

  /// No description provided for @adminNoUpi.
  ///
  /// In en, this message translates to:
  /// **'No UPI ID yet'**
  String get adminNoUpi;

  /// No description provided for @adminPaidDirect.
  ///
  /// In en, this message translates to:
  /// **'paid to the pandit'**
  String get adminPaidDirect;

  /// No description provided for @adminViewId.
  ///
  /// In en, this message translates to:
  /// **'View ID ({type})'**
  String adminViewId(String type);

  /// No description provided for @accountDeleteBlockedCommission.
  ///
  /// In en, this message translates to:
  /// **'You still owe commission for completed poojas. Pay it under Partner → Setup, then delete your account.'**
  String get accountDeleteBlockedCommission;

  /// No description provided for @panditTimesYours.
  ///
  /// In en, this message translates to:
  /// **'Times are in your time zone: {zone}'**
  String panditTimesYours(String zone);

  /// No description provided for @panditPanditTime.
  ///
  /// In en, this message translates to:
  /// **'Pandit\'s time: {time}'**
  String panditPanditTime(String time);

  /// No description provided for @consultWhoTitle.
  ///
  /// In en, this message translates to:
  /// **'Who would you like to talk to?'**
  String get consultWhoTitle;

  /// No description provided for @consultHouseAstrologer.
  ///
  /// In en, this message translates to:
  /// **'RV Astro Vastu astrologer'**
  String get consultHouseAstrologer;

  /// No description provided for @consultHouseAstrologerNote.
  ///
  /// In en, this message translates to:
  /// **'Kundli, marriage, career and Vastu · book below'**
  String get consultHouseAstrologerNote;

  /// No description provided for @consultOrPandit.
  ///
  /// In en, this message translates to:
  /// **'Or choose a pandit or astrologer: their own times (shown in your time zone) and prices.'**
  String get consultOrPandit;

  /// No description provided for @consultWithHouse.
  ///
  /// In en, this message translates to:
  /// **'Book with the RV Astro Vastu astrologer'**
  String get consultWithHouse;

  /// No description provided for @fabConsultAstro.
  ///
  /// In en, this message translates to:
  /// **'Consult Astro'**
  String get fabConsultAstro;

  /// No description provided for @fabConsultTooltip.
  ///
  /// In en, this message translates to:
  /// **'Book a consultation with an astrologer or pandit'**
  String get fabConsultTooltip;

  /// No description provided for @consultPickIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose an astrologer or pandit, then pick a day and time. Times are shown in your time zone.'**
  String get consultPickIntro;

  /// No description provided for @consultHouseAbout.
  ///
  /// In en, this message translates to:
  /// **'Kundli, marriage, career and Vastu · from {price}'**
  String consultHouseAbout(String price);

  /// No description provided for @consultBookButton.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get consultBookButton;

  /// No description provided for @consultFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get consultFilterAll;

  /// No description provided for @consultPanditsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pandits and astrologers'**
  String get consultPanditsTitle;

  /// No description provided for @consultNoPandits.
  ///
  /// In en, this message translates to:
  /// **'No other pandits are taking consultations right now. You can book the RV Astro Vastu astrologer above.'**
  String get consultNoPandits;

  /// No description provided for @consultPanditsError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load pandits and astrologers.'**
  String get consultPanditsError;

  /// No description provided for @reviewStars1.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get reviewStars1;

  /// No description provided for @reviewStars2.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get reviewStars2;

  /// No description provided for @reviewStars3.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get reviewStars3;

  /// No description provided for @reviewStars4.
  ///
  /// In en, this message translates to:
  /// **'Very good'**
  String get reviewStars4;

  /// No description provided for @reviewStars5.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get reviewStars5;

  /// No description provided for @reviewEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit your review'**
  String get reviewEditTitle;

  /// No description provided for @reviewRateConsultTitle.
  ///
  /// In en, this message translates to:
  /// **'How was your consultation?'**
  String get reviewRateConsultTitle;

  /// No description provided for @reviewRateConsult.
  ///
  /// In en, this message translates to:
  /// **'Rate your consultation'**
  String get reviewRateConsult;

  /// No description provided for @reviewConsultHint.
  ///
  /// In en, this message translates to:
  /// **'Tell other families about your consultation (optional)'**
  String get reviewConsultHint;

  /// No description provided for @reviewYourRating.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get reviewYourRating;

  /// No description provided for @reviewEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get reviewEdit;

  /// No description provided for @reviewThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your review!'**
  String get reviewThanks;

  /// No description provided for @reviewEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get reviewEdited;

  /// No description provided for @reviewReplyFrom.
  ///
  /// In en, this message translates to:
  /// **'Reply from {name}'**
  String reviewReplyFrom(String name);

  /// No description provided for @reviewSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all {count} reviews'**
  String reviewSeeAll(int count);

  /// No description provided for @reviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ratings and reviews'**
  String get reviewsTitle;

  /// No description provided for @reviewCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String reviewCount(int count);

  /// No description provided for @reviewHowRated.
  ///
  /// In en, this message translates to:
  /// **'Ratings come from families after a completed pooja or consultation: 1 to 5 stars, one review per booking. Reviews can be edited for 60 days.'**
  String get reviewHowRated;

  /// No description provided for @reviewClosed.
  ///
  /// In en, this message translates to:
  /// **'Reviews can only be changed for 60 days.'**
  String get reviewClosed;

  /// No description provided for @reviewNone.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet.'**
  String get reviewNone;

  /// No description provided for @partnerReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get partnerReviews;

  /// No description provided for @partnerReviewsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet. Families can rate you after a completed pooja.'**
  String get partnerReviewsEmpty;

  /// No description provided for @partnerReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get partnerReply;

  /// No description provided for @partnerEditReply.
  ///
  /// In en, this message translates to:
  /// **'Edit reply'**
  String get partnerEditReply;

  /// No description provided for @partnerReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Thank the family or answer politely. Everyone can see your reply.'**
  String get partnerReplyHint;

  /// No description provided for @partnerReviewHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden by RV Astro Vastu: not shown to families and not counted in your rating.'**
  String get partnerReviewHidden;

  /// No description provided for @adminReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get adminReviews;

  /// No description provided for @adminHideReview.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get adminHideReview;

  /// No description provided for @adminShowReview.
  ///
  /// In en, this message translates to:
  /// **'Show again'**
  String get adminShowReview;

  /// No description provided for @adminHideReason.
  ///
  /// In en, this message translates to:
  /// **'Why hide it? (abuse, personal details, not about the service)'**
  String get adminHideReason;

  /// No description provided for @adminHiddenLabel.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get adminHiddenLabel;

  /// No description provided for @adminReplyHouse.
  ///
  /// In en, this message translates to:
  /// **'Reply as RV Astro Vastu'**
  String get adminReplyHouse;

  /// Countdown pill on Today: time left until Rahu Kaal starts, such as 1h 42m.
  ///
  /// In en, this message translates to:
  /// **'Rahu Kaal in {time}'**
  String todayRahuIn(String time);

  /// Pill on Today while Rahu Kaal is on; time is when it ends.
  ///
  /// In en, this message translates to:
  /// **'Rahu Kaal now · until {time}'**
  String todayRahuNow(String time);

  /// Button on Today that shares the day's reading on WhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Send to family'**
  String get todaySendFamily;

  /// Button on Today that reads the day aloud with the phone's voice, in about 30 seconds.
  ///
  /// In en, this message translates to:
  /// **'Listen · 30 sec'**
  String get todayListen;

  /// The Listen button while it is speaking; stops the voice.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get todayListenStop;

  /// Shown when the phone has no text-to-speech voice for the chosen language.
  ///
  /// In en, this message translates to:
  /// **'This phone has no voice for this language yet. Add one in its text-to-speech settings.'**
  String get todayListenNoVoice;

  /// Chip on Today: the day out of 10, from Tara Bala and Chandra Bala.
  ///
  /// In en, this message translates to:
  /// **'Day {score}/10'**
  String todayScore(int score);

  /// Chip on Today: what the day suits, from the Moon's house counted from the natal Moon (h1 to h12).
  ///
  /// In en, this message translates to:
  /// **'{house, select, h1{Good for fresh starts} h2{Good for family time} h3{Good for calls and short trips} h4{Good for home tasks} h5{Good for study and ideas} h6{Good for clearing pending work} h7{Good for meetings} h8{Good for rest and prayer} h9{Good for prayer and learning} h10{Good for work} h11{Good for gains and friends} h12{Good for rest and charity} other{{house}}}'**
  String todayGoodFor(String house);

  /// Link on Today and title of the page that adds the home-screen widget.
  ///
  /// In en, this message translates to:
  /// **'Add widget'**
  String get todayAddWidget;

  /// What the home-screen widget shows.
  ///
  /// In en, this message translates to:
  /// **'See today\'s tithi, Rahu Kaal and Abhijit on your home screen, without opening the app.'**
  String get todayWidgetBody;

  /// Button that asks Android to place the widget on the home screen.
  ///
  /// In en, this message translates to:
  /// **'Add to home screen'**
  String get todayWidgetPin;

  /// How to add the widget by hand on Android.
  ///
  /// In en, this message translates to:
  /// **'Or by hand: touch and hold an empty spot on your home screen, tap Widgets, find RV Astro Vastu and drag the widget onto your home screen.'**
  String get todayWidgetSteps;

  /// No description provided for @joinAltPhone.
  ///
  /// In en, this message translates to:
  /// **'Alternate mobile number (optional)'**
  String get joinAltPhone;

  /// No description provided for @joinAltEmail.
  ///
  /// In en, this message translates to:
  /// **'Alternate email (optional)'**
  String get joinAltEmail;

  /// No description provided for @joinAltEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get joinAltEmailInvalid;

  /// No description provided for @joinWhere.
  ///
  /// In en, this message translates to:
  /// **'Where do you perform poojas?'**
  String get joinWhere;

  /// No description provided for @joinWhereHome.
  ///
  /// In en, this message translates to:
  /// **'At the family\'s home'**
  String get joinWhereHome;

  /// No description provided for @joinWhereOnline.
  ///
  /// In en, this message translates to:
  /// **'Online (video call)'**
  String get joinWhereOnline;

  /// No description provided for @joinWhereRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one: at home or online'**
  String get joinWhereRequired;

  /// No description provided for @joinSelfieNote.
  ///
  /// In en, this message translates to:
  /// **'Next, take a selfie so we can match your face with your ID. Face the camera in good light, without glasses or a cap.'**
  String get joinSelfieNote;

  /// No description provided for @joinSelfieTake.
  ///
  /// In en, this message translates to:
  /// **'Take a selfie'**
  String get joinSelfieTake;

  /// No description provided for @joinSelfieAgain.
  ///
  /// In en, this message translates to:
  /// **'Take the selfie again'**
  String get joinSelfieAgain;

  /// No description provided for @joinSelfieUploaded.
  ///
  /// In en, this message translates to:
  /// **'Selfie added'**
  String get joinSelfieUploaded;

  /// No description provided for @joinSelfieRequired.
  ///
  /// In en, this message translates to:
  /// **'Please add a selfie after your ID photo'**
  String get joinSelfieRequired;

  /// No description provided for @adminAltContact.
  ///
  /// In en, this message translates to:
  /// **'Also: {contact}'**
  String adminAltContact(String contact);

  /// No description provided for @adminViewSelfie.
  ///
  /// In en, this message translates to:
  /// **'View selfie'**
  String get adminViewSelfie;

  /// No description provided for @joinWhereAll.
  ///
  /// In en, this message translates to:
  /// **'All of the above'**
  String get joinWhereAll;

  /// No description provided for @adminReinstate.
  ///
  /// In en, this message translates to:
  /// **'Reinstate'**
  String get adminReinstate;

  /// No description provided for @adminSendToReview.
  ///
  /// In en, this message translates to:
  /// **'Send back for review'**
  String get adminSendToReview;

  /// No description provided for @adminNotReady.
  ///
  /// In en, this message translates to:
  /// **'Can\'t approve yet: the application must be submitted, and the ID and address verified.'**
  String get adminNotReady;

  /// No description provided for @taraTitle.
  ///
  /// In en, this message translates to:
  /// **'Tara Path'**
  String get taraTitle;

  /// No description provided for @taraCardTodo.
  ///
  /// In en, this message translates to:
  /// **'Today\'s star puzzle · about a minute'**
  String get taraCardTodo;

  /// No description provided for @taraCardDone.
  ///
  /// In en, this message translates to:
  /// **'Solved in {time} · streak {days}'**
  String taraCardDone(String time, int days);

  /// No description provided for @taraPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get taraPlay;

  /// No description provided for @taraSeeResult.
  ///
  /// In en, this message translates to:
  /// **'See today\'s result'**
  String get taraSeeResult;

  /// No description provided for @taraStreakShort.
  ///
  /// In en, this message translates to:
  /// **'Streak {days}'**
  String taraStreakShort(int days);

  /// No description provided for @taraRules.
  ///
  /// In en, this message translates to:
  /// **'Draw one line through the stars: start at 1, visit the nakshatras in order up to {count}, and fill every cell. Drag back to undo.'**
  String taraRules(int count);

  /// No description provided for @taraPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice puzzle, just for fun: it doesn\'t change your streak.'**
  String get taraPractice;

  /// No description provided for @taraUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get taraUndo;

  /// No description provided for @taraClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get taraClear;

  /// No description provided for @taraHint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get taraHint;

  /// No description provided for @taraHintNote.
  ///
  /// In en, this message translates to:
  /// **'The line is right up to its end. +10 seconds.'**
  String get taraHintNote;

  /// No description provided for @taraStartAtOne.
  ///
  /// In en, this message translates to:
  /// **'Start on nakshatra 1.'**
  String get taraStartAtOne;

  /// No description provided for @taraReachFirst.
  ///
  /// In en, this message translates to:
  /// **'Reach {number} {name} first.'**
  String taraReachFirst(int number, String name);

  /// No description provided for @taraFillFirst.
  ///
  /// In en, this message translates to:
  /// **'Fill every cell before the last nakshatra.'**
  String get taraFillFirst;

  /// No description provided for @taraSolved.
  ///
  /// In en, this message translates to:
  /// **'Path complete'**
  String get taraSolved;

  /// No description provided for @taraTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get taraTimeLabel;

  /// No description provided for @taraStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get taraStreakLabel;

  /// No description provided for @taraShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get taraShare;

  /// No description provided for @taraShareText.
  ///
  /// In en, this message translates to:
  /// **'RV Tara Path {date}: {time}, streak {days}\nPlay today\'s: {link}'**
  String taraShareText(String date, String time, int days, String link);

  /// No description provided for @taraLearn.
  ///
  /// In en, this message translates to:
  /// **'You traced {names}… Each day starts from a new nakshatra, so you\'ll meet all 27.'**
  String taraLearn(String names);

  /// No description provided for @taraPracticeAnother.
  ///
  /// In en, this message translates to:
  /// **'Practice another'**
  String get taraPracticeAnother;

  /// No description provided for @taraBoardLabel.
  ///
  /// In en, this message translates to:
  /// **'Star grid, {size} by {size}'**
  String taraBoardLabel(int size);

  /// No description provided for @anganTitle.
  ///
  /// In en, this message translates to:
  /// **"Tulsi Angan"**
  String get anganTitle;

  /// No description provided for @anganCardSetup.
  ///
  /// In en, this message translates to:
  /// **"Plant your own Tulsi and watch it grow with your daily practice."**
  String get anganCardSetup;

  /// No description provided for @anganCardTodo.
  ///
  /// In en, this message translates to:
  /// **"{done} of 3 done today · day {days} of sadhana"**
  String anganCardTodo(int done, int days);

  /// No description provided for @anganCardPurna.
  ///
  /// In en, this message translates to:
  /// **"Purna day! Day {days} of sadhana"**
  String anganCardPurna(int days);

  /// No description provided for @anganCardAway.
  ///
  /// In en, this message translates to:
  /// **"{name} rested while you were away. A gift is waiting."**
  String anganCardAway(String name);

  /// No description provided for @anganOpen.
  ///
  /// In en, this message translates to:
  /// **"Open angan"**
  String get anganOpen;

  /// No description provided for @anganStart.
  ///
  /// In en, this message translates to:
  /// **"Plant now"**
  String get anganStart;

  /// No description provided for @anganHeaderMine.
  ///
  /// In en, this message translates to:
  /// **"My Angan"**
  String get anganHeaderMine;

  /// No description provided for @anganHeaderName.
  ///
  /// In en, this message translates to:
  /// **"{name}'s Angan"**
  String anganHeaderName(String name);

  /// No description provided for @anganDayOf.
  ///
  /// In en, this message translates to:
  /// **"day {days} of sadhana"**
  String anganDayOf(int days);

  /// No description provided for @anganMorning.
  ///
  /// In en, this message translates to:
  /// **"Morning"**
  String get anganMorning;

  /// No description provided for @anganEvening.
  ///
  /// In en, this message translates to:
  /// **"Evening"**
  String get anganEvening;

  /// No description provided for @anganLucky.
  ///
  /// In en, this message translates to:
  /// **"Lucky: {colour}"**
  String anganLucky(String colour);

  /// No description provided for @anganActsTitle.
  ///
  /// In en, this message translates to:
  /// **"Today's three acts"**
  String get anganActsTitle;

  /// No description provided for @anganActRead.
  ///
  /// In en, this message translates to:
  /// **"Read today's line"**
  String get anganActRead;

  /// No description provided for @anganActReadSub.
  ///
  /// In en, this message translates to:
  /// **"Waters {name}"**
  String anganActReadSub(String name);

  /// No description provided for @anganActReadDone.
  ///
  /// In en, this message translates to:
  /// **"{name} is watered"**
  String anganActReadDone(String name);

  /// No description provided for @anganActDiya.
  ///
  /// In en, this message translates to:
  /// **"Light the diya"**
  String get anganActDiya;

  /// No description provided for @anganActDiyaSub.
  ///
  /// In en, this message translates to:
  /// **"Press and hold to light"**
  String get anganActDiyaSub;

  /// No description provided for @anganActDiyaDone.
  ///
  /// In en, this message translates to:
  /// **"Your angan is lit"**
  String get anganActDiyaDone;

  /// No description provided for @anganActPuzzle.
  ///
  /// In en, this message translates to:
  /// **"Solve Tara Path"**
  String get anganActPuzzle;

  /// No description provided for @anganActPuzzleSub.
  ///
  /// In en, this message translates to:
  /// **"Adds a blossom"**
  String get anganActPuzzleSub;

  /// No description provided for @anganActPuzzleDone.
  ///
  /// In en, this message translates to:
  /// **"A new blossom opened"**
  String get anganActPuzzleDone;

  /// No description provided for @anganRead.
  ///
  /// In en, this message translates to:
  /// **"Read"**
  String get anganRead;

  /// No description provided for @anganHold.
  ///
  /// In en, this message translates to:
  /// **"Hold"**
  String get anganHold;

  /// No description provided for @anganPlay.
  ///
  /// In en, this message translates to:
  /// **"Play"**
  String get anganPlay;

  /// No description provided for @anganDone.
  ///
  /// In en, this message translates to:
  /// **"Done"**
  String get anganDone;

  /// No description provided for @anganPurnaTodo.
  ///
  /// In en, this message translates to:
  /// **"Do all three for a Purna day and a prasad box"**
  String get anganPurnaTodo;

  /// No description provided for @anganPurnaReady.
  ///
  /// In en, this message translates to:
  /// **"Purna day! Your prasad box is ready."**
  String get anganPurnaReady;

  /// No description provided for @anganPurnaOpened.
  ///
  /// In en, this message translates to:
  /// **"Purna day! Prasad opened."**
  String get anganPurnaOpened;

  /// No description provided for @anganOpenBox.
  ///
  /// In en, this message translates to:
  /// **"Open"**
  String get anganOpenBox;

  /// No description provided for @anganTomorrow.
  ///
  /// In en, this message translates to:
  /// **"Tomorrow's sign"**
  String get anganTomorrow;

  /// No description provided for @anganSignEkadashi.
  ///
  /// In en, this message translates to:
  /// **"Ekadashi. A row of special lamps lights up your angan."**
  String get anganSignEkadashi;

  /// No description provided for @anganSignPurnima.
  ///
  /// In en, this message translates to:
  /// **"Purnima. The full moon rises over your plant."**
  String get anganSignPurnima;

  /// No description provided for @anganSignAmavasya.
  ///
  /// In en, this message translates to:
  /// **"Amavasya. A dark sky; light a diya for the ancestors."**
  String get anganSignAmavasya;

  /// No description provided for @anganSignChaturthi.
  ///
  /// In en, this message translates to:
  /// **"Chaturthi. Ganesha's day; something sweet may wait in the prasad box."**
  String get anganSignChaturthi;

  /// No description provided for @anganSignMoon.
  ///
  /// In en, this message translates to:
  /// **"Moon in {nakshatra}: {quality}."**
  String anganSignMoon(String nakshatra, String quality);

  /// No description provided for @anganJourney.
  ///
  /// In en, this message translates to:
  /// **"Sadhana journey"**
  String get anganJourney;

  /// No description provided for @anganJourneyStats.
  ///
  /// In en, this message translates to:
  /// **"{purna} Purna days · {run} in a row"**
  String anganJourneyStats(int purna, int run);

  /// No description provided for @anganNextMilestone.
  ///
  /// In en, this message translates to:
  /// **"Next: {days} days, {milestone}. {left} to go."**
  String anganNextMilestone(int days, String milestone, int left);

  /// No description provided for @anganMalaDone.
  ///
  /// In en, this message translates to:
  /// **"Mala complete. Your angan is golden."**
  String get anganMalaDone;

  /// No description provided for @anganMilestoneTitle.
  ///
  /// In en, this message translates to:
  /// **"{days} days · {milestone}"**
  String anganMilestoneTitle(int days, String milestone);

  /// No description provided for @anganSeePlant.
  ///
  /// In en, this message translates to:
  /// **"See your plant"**
  String get anganSeePlant;

  /// No description provided for @anganShareFamily.
  ///
  /// In en, this message translates to:
  /// **"Share with family"**
  String get anganShareFamily;

  /// No description provided for @anganWidgetTitle.
  ///
  /// In en, this message translates to:
  /// **"On your home screen"**
  String get anganWidgetTitle;

  /// No description provided for @anganWidgetText.
  ///
  /// In en, this message translates to:
  /// **"Keep your plant on your home screen. It shows the diya, the blossoms and how today is going."**
  String get anganWidgetText;

  /// No description provided for @anganWidgetHow.
  ///
  /// In en, this message translates to:
  /// **"Long-press your home screen, tap + or Widgets, and choose RV Astro Vastu."**
  String get anganWidgetHow;

  /// No description provided for @anganAddWidget.
  ///
  /// In en, this message translates to:
  /// **"Add to home screen"**
  String get anganAddWidget;

  /// No description provided for @anganCollection.
  ///
  /// In en, this message translates to:
  /// **"Collection"**
  String get anganCollection;

  /// No description provided for @anganCardsCount.
  ///
  /// In en, this message translates to:
  /// **"{count}/27 cards"**
  String anganCardsCount(int count);

  /// No description provided for @anganShare.
  ///
  /// In en, this message translates to:
  /// **"Share my angan"**
  String get anganShare;

  /// No description provided for @anganShareText.
  ///
  /// In en, this message translates to:
  /// **"🌿 {name} · day {days} of sadhana\n{tithi} · {nakshatra}\n{cards}/27 nakshatra cards\nGrow yours: {link}"**
  String anganShareText(String name, int days, String tithi, String nakshatra, int cards, String link);

  /// No description provided for @anganChangeHome.
  ///
  /// In en, this message translates to:
  /// **"Change home"**
  String get anganChangeHome;

  /// No description provided for @anganChangeHomeSub.
  ///
  /// In en, this message translates to:
  /// **"Your plant, progress and collection stay the same."**
  String get anganChangeHomeSub;

  /// No description provided for @anganSetupPlant.
  ///
  /// In en, this message translates to:
  /// **"Choose your plant"**
  String get anganSetupPlant;

  /// No description provided for @anganSetupPlantSub.
  ///
  /// In en, this message translates to:
  /// **"It grows a little every day you show up."**
  String get anganSetupPlantSub;

  /// No description provided for @anganSetupHome.
  ///
  /// In en, this message translates to:
  /// **"Where is your home?"**
  String get anganSetupHome;

  /// No description provided for @anganSetupHomeSub.
  ///
  /// In en, this message translates to:
  /// **"Pick the one that feels like yours."**
  String get anganSetupHomeSub;

  /// No description provided for @anganSetupFocus.
  ///
  /// In en, this message translates to:
  /// **"What matters to you right now?"**
  String get anganSetupFocus;

  /// No description provided for @anganSetupFocusSub.
  ///
  /// In en, this message translates to:
  /// **"Pick up to 3. Your morning line will be about these."**
  String get anganSetupFocusSub;

  /// No description provided for @anganSetupName.
  ///
  /// In en, this message translates to:
  /// **"Name your plant"**
  String get anganSetupName;

  /// No description provided for @anganSetupNameSub.
  ///
  /// In en, this message translates to:
  /// **"A name makes it yours. You can keep the suggested one."**
  String get anganSetupNameSub;

  /// No description provided for @anganNext.
  ///
  /// In en, this message translates to:
  /// **"Next"**
  String get anganNext;

  /// No description provided for @anganBack.
  ///
  /// In en, this message translates to:
  /// **"Back"**
  String get anganBack;

  /// No description provided for @anganPlantIt.
  ///
  /// In en, this message translates to:
  /// **"Plant my {plant}"**
  String anganPlantIt(String plant);

  /// No description provided for @anganPlanted.
  ///
  /// In en, this message translates to:
  /// **"{name} is planted. Day 1 starts now."**
  String anganPlanted(String name);

  /// No description provided for @anganWelcomeBanner.
  ///
  /// In en, this message translates to:
  /// **"{name} rested while you were away. Welcome back!"**
  String anganWelcomeBanner(String name);

  /// No description provided for @anganOpenGift.
  ///
  /// In en, this message translates to:
  /// **"Open gift"**
  String get anganOpenGift;

  /// No description provided for @anganPrasadTitle.
  ///
  /// In en, this message translates to:
  /// **"Purna day!"**
  String get anganPrasadTitle;

  /// No description provided for @anganWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **"Welcome back"**
  String get anganWelcomeTitle;

  /// No description provided for @anganTapBox.
  ///
  /// In en, this message translates to:
  /// **"Tap the prasad box"**
  String get anganTapBox;

  /// No description provided for @anganWelcomeSub.
  ///
  /// In en, this message translates to:
  /// **"{name} kept a gift for you."**
  String anganWelcomeSub(String name);

  /// No description provided for @anganCardLabel.
  ///
  /// In en, this message translates to:
  /// **"Nakshatra {number} of 27"**
  String anganCardLabel(int number);

  /// No description provided for @anganGold.
  ///
  /// In en, this message translates to:
  /// **"Gold"**
  String get anganGold;

  /// No description provided for @anganNewCard.
  ///
  /// In en, this message translates to:
  /// **"New card! {count}/27 collected."**
  String anganNewCard(int count);

  /// No description provided for @anganDupCard.
  ///
  /// In en, this message translates to:
  /// **"Already in your album; it shines brighter now."**
  String get anganDupCard;

  /// No description provided for @anganDecorAdded.
  ///
  /// In en, this message translates to:
  /// **"Added to your angan."**
  String get anganDecorAdded;

  /// No description provided for @anganVisitorTitle.
  ///
  /// In en, this message translates to:
  /// **"A rare visitor!"**
  String get anganVisitorTitle;

  /// No description provided for @anganVisitorSub.
  ///
  /// In en, this message translates to:
  /// **"It stays for today. Share it before it leaves."**
  String get anganVisitorSub;

  /// No description provided for @anganBlessingTitle.
  ///
  /// In en, this message translates to:
  /// **"A blessing for today"**
  String get anganBlessingTitle;

  /// No description provided for @anganLovely.
  ///
  /// In en, this message translates to:
  /// **"Lovely"**
  String get anganLovely;

  /// No description provided for @anganLineTitle.
  ///
  /// In en, this message translates to:
  /// **"Today's line"**
  String get anganLineTitle;

  /// No description provided for @anganLineFor.
  ///
  /// In en, this message translates to:
  /// **"For you · {focus}"**
  String anganLineFor(String focus);

  /// No description provided for @anganWater.
  ///
  /// In en, this message translates to:
  /// **"Water {name}"**
  String anganWater(String name);

  /// No description provided for @anganSignMilestone.
  ///
  /// In en, this message translates to:
  /// **"{days, plural, =1{1 day} other{{days} days}} to {milestone}. Something new is waiting."**
  String anganSignMilestone(int days, String milestone);

  /// No description provided for @anganColour.
  ///
  /// In en, this message translates to:
  /// **"{value, select, orange{Orange} white{White} red{Red} green{Green} yellow{Yellow} pink{Pink} blue{Blue} other{}}"**
  String anganColour(String value);

  /// No description provided for @anganFestival.
  ///
  /// In en, this message translates to:
  /// **"{value, select, ekadashi{Ekadashi} purnima{Purnima} amavasya{Amavasya} sankashti{Sankashti Chaturthi} vinayaka{Vinayaka Chaturthi} pradosh{Pradosh} other{}}"**
  String anganFestival(String value);

  /// No description provided for @anganSignWeekday.
  ///
  /// In en, this message translates to:
  /// **"{value, select, sunday{Ravivar. Offer water to the sun for a bonus blessing.} monday{Somvar. Shiva's day; Bilva leaves are extra lucky.} tuesday{Mangalvar. Hanuman's day; light the diya with extra care.} thursday{Guruvar. Guru's day; wear something yellow.} saturday{Shanivar. A day for steady effort; try Tara Path without hints.} other{}}"**
  String anganSignWeekday(String value);

  /// No description provided for @anganMilestoneName.
  ///
  /// In en, this message translates to:
  /// **"{value, select, m7{First leaves} m21{Brass kot} m40{First flowers} m108{Golden angan} other{}}"**
  String anganMilestoneName(String value);

  /// No description provided for @anganVisitorName.
  ///
  /// In en, this message translates to:
  /// **"{value, select, peacock{Peacock} parrot{Parrot} cow{Cow} butterfly{Butterfly} squirrel{Squirrel} koel{Koel} other{}}"**
  String anganVisitorName(String value);

  /// No description provided for @anganVisitorMsg.
  ///
  /// In en, this message translates to:
  /// **"{value, select, peacock{A peacock danced in your angan} parrot{A green parrot came to sit on the wall} cow{A gentle cow stopped by for a blessing} butterfly{A butterfly rested on your plant} squirrel{Ram's little squirrel came to help} koel{A koel sang in your angan} other{}}"**
  String anganVisitorMsg(String value);

  /// No description provided for @anganDecorName.
  ///
  /// In en, this message translates to:
  /// **"{value, select, toran{Marigold toran} bell{Brass bell} kalash{Kalash} mango{Mango-leaf garland} lotusRangoli{Lotus rangoli} diyas{Row of diyas} other{}}"**
  String anganDecorName(String value);

  /// No description provided for @anganHomeName.
  ///
  /// In en, this message translates to:
  /// **"{value, select, house{Independent house} balcony{Apartment balcony} village{Village aangan} porch{Front porch} other{}}"**
  String anganHomeName(String value);

  /// No description provided for @anganHomeSub.
  ///
  /// In en, this message translates to:
  /// **"{value, select, house{Ghar ka aangan} balcony{City flat} village{Mitti ka ghar} porch{Home abroad} other{}}"**
  String anganHomeSub(String value);

  /// No description provided for @anganPlantName.
  ///
  /// In en, this message translates to:
  /// **"{value, select, tulsi{Tulsi} bilva{Bilva} shami{Shami} peepal{Peepal} lotus{Lotus} other{}}"**
  String anganPlantName(String value);

  /// No description provided for @anganPlantMeaning.
  ///
  /// In en, this message translates to:
  /// **"{value, select, tulsi{Family and devotion} bilva{Shiva and discipline} shami{Career and steady effort} peepal{Ancestors and wisdom} lotus{Calm, study and creativity} other{}}"**
  String anganPlantMeaning(String value);

  /// No description provided for @anganFocusName.
  ///
  /// In en, this message translates to:
  /// **"{value, select, family{Family} career{Career and money} love{Love} studies{Studies and exams} devotion{Devotion} health{Health and calm} other{}}"**
  String anganFocusName(String value);

  /// No description provided for @anganBlessing.
  ///
  /// In en, this message translates to:
  /// **"{value, select, b0{May your home stay full of light and laughter.} b1{May every effort you make today bear fruit.} b2{May the people you love feel your care today.} b3{Shubh ho. The day is on your side.} b4{May your mind be calm like still water.} other{}}"**
  String anganBlessing(String value);

  /// No description provided for @anganLineFamily.
  ///
  /// In en, this message translates to:
  /// **"{value, select, n0{A soft word at breakfast sets the tone for the whole home today.} n1{Someone at home needs to be heard more than advised. Listen first.} n2{Good day to call an elder and ask for one story from their youth.} other{}}"**
  String anganLineFamily(String value);

  /// No description provided for @anganLineCareer.
  ///
  /// In en, this message translates to:
  /// **"{value, select, n0{A good window for a hard conversation: late morning, before lunch.} n1{Finish one pending task before you start anything new.} n2{Write the plan down before the meeting. Clarity wins today.} other{}}"**
  String anganLineCareer(String value);

  /// No description provided for @anganLineLove.
  ///
  /// In en, this message translates to:
  /// **"{value, select, n0{A small surprise means more than a big gesture today.} n1{Leave old topics alone tonight; talk about tomorrow instead.} n2{Say thank you for something ordinary they do every day.} other{}}"**
  String anganLineLove(String value);

  /// No description provided for @anganLineStudies.
  ///
  /// In en, this message translates to:
  /// **"{value, select, n0{Strong focus after 4 pm. Revise; don't start new chapters.} n1{Teach one topic to a friend; it will stay with you.} n2{Put your phone in another room for one hour and see the difference.} other{}}"**
  String anganLineStudies(String value);

  /// No description provided for @anganLineDevotion.
  ///
  /// In en, this message translates to:
  /// **"{value, select, n0{Offer water to the rising sun with three slow breaths.} n1{Five quiet minutes after sunrise will carry you through the day.} n2{Read one shloka and carry its meaning with you.} other{}}"**
  String anganLineDevotion(String value);

  /// No description provided for @anganLineHealth.
  ///
  /// In en, this message translates to:
  /// **"{value, select, n0{Begin with warm water and go easy on heavy food today.} n1{Ten minutes of walking after dinner will feel good tonight.} n2{When things get busy, slow your breath before you answer.} other{}}"**
  String anganLineHealth(String value);

  /// No description provided for @anganNakQuality.
  ///
  /// In en, this message translates to:
  /// **"{value, select, Ashwini{quick new starts and healing} Bharani{carrying what matters with care} Krittika{clarity that cuts through confusion} Rohini{growth, beauty and plenty} Mrigashira{curiosity and gentle searching} Ardra{storms that clear the air} Punarvasu{light returning, fresh starts} Pushya{nourishing and caring for others} Ashlesha{deep insight; keep your words close} Magha{ancestors and quiet dignity} Purva_Phalguni{rest, joy and celebration} Uttara_Phalguni{promises and loyal friendship} Hasta{skill of the hands} Chitra{making things beautiful} Swati{bending like grass in the wind, never breaking} Vishakha{one goal, full focus} Anuradha{devotion and true friendship} Jyeshtha{protecting the people you love} Mula{getting to the root of things} Purva_Ashadha{enthusiasm that cannot be beaten} Uttara_Ashadha{victories that last} Shravana{listening and learning} Dhanishtha{rhythm, music and prosperity} Shatabhisha{healing; a hundred remedies} Purva_Bhadrapada{inner fire and sincerity} Uttara_Bhadrapada{depth and calm waters} Revati{safe journeys and gentle endings} other{}}"**
  String anganNakQuality(String value);

  /// No description provided for @anganMilestoneText.
  ///
  /// In en, this message translates to:
  /// **"{milestone, select, m7{{name} has grown its first true leaves.} m21{21 days: a full sadhana. Your plant gets a brass kot.} m40{A 40-day mandala. {name} is flowering!} m108{108 days. The mala is complete and your angan turns golden.} other{}}"**
  String anganMilestoneText(String milestone, String name);

  /// In en, this message translates to:
  /// **"Water {name} 💧"**
  String reminderAnganMorningTitle(String name);

  /// In en, this message translates to:
  /// **"Your line for today is ready. Read it and your plant grows a little."**
  String get reminderAnganMorningBody;

  /// In en, this message translates to:
  /// **"Sandhya: time to light the diya 🪔"**
  String get reminderAnganEveningTitle;

  /// In en, this message translates to:
  /// **"{name} is waiting. Finish today's acts for a Purna day and a prasad box."**
  String reminderAnganEveningBody(String name);

  /// In en, this message translates to:
  /// **"Tulsi Angan"**
  String get remindersAnganTitle;

  /// In en, this message translates to:
  /// **"A morning and a sandhya nudge for your plant, only when an act is still left"**
  String get remindersAnganSubtitle;

  /// In en, this message translates to:
  /// **"Still to do today"**
  String get anganLeftToday;

  /// In en, this message translates to:
  /// **"Start the day: read your line and water {name}."**
  String anganNudgeMorning(String name);

  /// In en, this message translates to:
  /// **"It's sandhya. Light the diya for {name}."**
  String anganNudgeSandhya(String name);

  /// In en, this message translates to:
  /// **"One more: solve Tara Path to make it a Purna day."**
  String get anganNudgePuzzle;

  /// In en, this message translates to:
  /// **"Remind me daily"**
  String get anganRemindMe;

  /// In en, this message translates to:
  /// **"Reminders are on: morning and sandhya."**
  String get anganRemindOn;

  /// In en, this message translates to:
  /// **"Back to Home"**
  String get anganBackHome;

  /// In en, this message translates to:
  /// **"All three done today. See you tomorrow!"**
  String get anganAllDone;

  /// In en, this message translates to:
  /// **"3 small acts. 1 big surprise 🎁"**
  String get anganTagline;

  /// In en, this message translates to:
  /// **"Play now"**
  String get anganPlayNow;

  /// In en, this message translates to:
  /// **"How to play"**
  String get anganHowToPlay;

  /// In en, this message translates to:
  /// **"Tulsi Angan is your own little courtyard. Three short acts a day, about 2 minutes in all, help your plant grow."**
  String get anganHowIntro;

  /// In en, this message translates to:
  /// **"Water your plant"**
  String get anganHow1Title;

  /// In en, this message translates to:
  /// **"In the morning, read today's line from the stars and tap Water. Your plant grows a little."**
  String get anganHow1Body;

  /// In en, this message translates to:
  /// **"Light the diya"**
  String get anganHow2Title;

  /// In en, this message translates to:
  /// **"At sandhya, press and hold the diya button until the flame catches."**
  String get anganHow2Body;

  /// In en, this message translates to:
  /// **"Solve Tara Path"**
  String get anganHow3Title;

  /// In en, this message translates to:
  /// **"Play today's star puzzle. Any finish counts."**
  String get anganHow3Body;

  /// In en, this message translates to:
  /// **"Open your prasad"**
  String get anganHow4Title;

  /// In en, this message translates to:
  /// **"Finish all three for a Purna day and a gift box: a card, gold or a decoration for your angan."**
  String get anganHow4Body;

  /// In en, this message translates to:
  /// **"Questions"**
  String get anganFaqTitle;

  /// In en, this message translates to:
  /// **"What if I miss a day?"**
  String get anganFaq1Q;

  /// In en, this message translates to:
  /// **"Nothing is lost. Your plant waits for you, and your days of practice never go down."**
  String get anganFaq1A;

  /// In en, this message translates to:
  /// **"What are the milestones?"**
  String get anganFaq2Q;

  /// In en, this message translates to:
  /// **"Special rewards on your 7th, 21st, 40th and 108th day of practice."**
  String get anganFaq2A;

  /// In en, this message translates to:
  /// **"What's in the prasad box?"**
  String get anganFaq3Q;

  /// In en, this message translates to:
  /// **"A nakshatra card for your album, gold, or a decoration. Some days a visitor comes too."**
  String get anganFaq3A;

  /// In en, this message translates to:
  /// **"Can I change my home?"**
  String get anganFaq4Q;

  /// In en, this message translates to:
  /// **"Yes. Tap Change home at the bottom of the angan."**
  String get anganFaq4A;

  /// In en, this message translates to:
  /// **"How do reminders work?"**
  String get anganFaq5Q;

  /// In en, this message translates to:
  /// **"One nudge in the morning and one at sandhya, only when an act is still left. Turn them off in Reminder settings."**
  String get anganFaq5A;

  /// In en, this message translates to:
  /// **"Is my angan saved?"**
  String get anganFaq6Q;

  /// In en, this message translates to:
  /// **"Yes, on this device, and in your account when you're signed in, so it follows you to a new phone."**
  String get anganFaq6A;

  /// In en, this message translates to:
  /// **"Got it"**
  String get anganGotIt;

  /// In en, this message translates to:
  /// **"Your guides"**
  String get aiGuidesTitle;

  /// In en, this message translates to:
  /// **"Who would you like to ask?"**
  String get aiGuidesHeading;

  /// In en, this message translates to:
  /// **"Each guide reads your birth chart before answering. Your first question every day is free."**
  String get aiGuidesIntro;

  /// In en, this message translates to:
  /// **"Ask {name}"**
  String aiAskGuide(String name);

  /// In en, this message translates to:
  /// **"Ask your guide"**
  String get aiAskYourGuide;

  /// In en, this message translates to:
  /// **"All guides"**
  String get aiAllGuides;

  /// In en, this message translates to:
  /// **"Change guide"**
  String get aiChangeGuide;

  /// In en, this message translates to:
  /// **"Reads your chart · never per minute"**
  String get aiNoMeter;

  /// In en, this message translates to:
  /// **"1 free question today"**
  String get aiFreeToday;

  /// In en, this message translates to:
  /// **"Today's free question is used"**
  String get aiFreeUsed;

  /// In en, this message translates to:
  /// **"Free follow-ups on this answer: {count}"**
  String aiFollowUpsLeft(String count);

  /// In en, this message translates to:
  /// **"New question"**
  String get aiNewQuestion;

  /// In en, this message translates to:
  /// **"This one wasn't counted. Try asking about your chart, Vastu or timing."**
  String get aiNotCounted;

  /// In en, this message translates to:
  /// **"That's a new question"**
  String get aiOutOfFreeTitle;

  /// In en, this message translates to:
  /// **"Today's free question is used. Your next free one comes tomorrow, or keep asking now at a fixed price, never per minute."**
  String get aiOutOfFreeBody;

  /// In en, this message translates to:
  /// **"{name} is reading your chart…"**
  String aiGuideThinking(String name);

  /// In en, this message translates to:
  /// **"Disha Ji"**
  String get aiDisha;

  /// In en, this message translates to:
  /// **"Career, kundli & dasha"**
  String get aiDishaFocus;

  /// In en, this message translates to:
  /// **"Disha means direction. Clear, practical guidance on work, studies, money and timing, from your dasha."**
  String get aiDishaAbout;

  /// In en, this message translates to:
  /// **"When is a good time to change my job?"**
  String get aiDishaQ1;

  /// In en, this message translates to:
  /// **"What does my current dasha mean for my career?"**
  String get aiDishaQ2;

  /// In en, this message translates to:
  /// **"How is this year for money and savings?"**
  String get aiDishaQ3;

  /// In en, this message translates to:
  /// **"Shagun Ji"**
  String get aiShagun;

  /// In en, this message translates to:
  /// **"Marriage, love & family"**
  String get aiShagunFocus;

  /// In en, this message translates to:
  /// **"Shagun means a blessed sign. Warm guidance on marriage timing, love, matching and family harmony."**
  String get aiShagunAbout;

  /// In en, this message translates to:
  /// **"When is a good period for my marriage?"**
  String get aiShagunQ1;

  /// In en, this message translates to:
  /// **"What kind of partner suits my chart?"**
  String get aiShagunQ2;

  /// In en, this message translates to:
  /// **"How can I bring more peace to my family?"**
  String get aiShagunQ3;

  /// In en, this message translates to:
  /// **"Aashiyana Ji"**
  String get aiAashiyana;

  /// In en, this message translates to:
  /// **"Vastu & home"**
  String get aiAashiyanaFocus;

  /// In en, this message translates to:
  /// **"Aashiyana means a loving home. Practical Vastu for your home and work, starting with the free fixes."**
  String get aiAashiyanaAbout;

  /// In en, this message translates to:
  /// **"Which direction is best for my bedroom?"**
  String get aiAashiyanaQ1;

  /// In en, this message translates to:
  /// **"My main door faces south. What should I do?"**
  String get aiAashiyanaQ2;

  /// In en, this message translates to:
  /// **"Which colours bring peace to my home?"**
  String get aiAashiyanaQ3;

  /// In en, this message translates to:
  /// **"Your circles"**
  String get circYourCircles;

  /// In en, this message translates to:
  /// **"Parivaar"**
  String get circKindParivaar;

  /// In en, this message translates to:
  /// **"Mandali"**
  String get circKindMandali;

  /// In en, this message translates to:
  /// **"Circle"**
  String get circKindCircle;

  /// In en, this message translates to:
  /// **"For family"**
  String get circKindParivaarHint;

  /// In en, this message translates to:
  /// **"For friends, satsang or community"**
  String get circKindMandaliHint;

  /// In en, this message translates to:
  /// **"For office or anything else"**
  String get circKindCircleHint;

  /// In en, this message translates to:
  /// **"Grow your Tulsi together with family and friends, and see who solves Tara Path fastest."**
  String get circCardEmpty;

  /// In en, this message translates to:
  /// **"Start a circle"**
  String get circCardStart;

  /// In en, this message translates to:
  /// **"See boards"**
  String get circCardSee;

  /// In en, this message translates to:
  /// **"{name} leads this week with {points} points"**
  String circCardLeader(String name, String points);

  /// In en, this message translates to:
  /// **"A new week in {name}. Who will lead?"**
  String circCardQuiet(String name);

  /// In en, this message translates to:
  /// **"Invite"**
  String get circInvite;

  /// In en, this message translates to:
  /// **"New circle"**
  String get circNewCircle;

  /// In en, this message translates to:
  /// **"Join with a code"**
  String get circJoinWithCode;

  /// In en, this message translates to:
  /// **"Today's Tara Path"**
  String get circToday;

  /// In en, this message translates to:
  /// **"This week"**
  String get circWeek;

  /// In en, this message translates to:
  /// **"Fastest finish wins today. Each hint adds 10 seconds."**
  String get circTodayRule;

  /// In en, this message translates to:
  /// **"Monday to Sunday. Showing up every day counts most."**
  String get circWeekRule;

  /// In en, this message translates to:
  /// **"{name} (you)"**
  String circYou(String name);

  /// In en, this message translates to:
  /// **"{time} · no hints"**
  String circTimeDetail(String time);

  /// In en, this message translates to:
  /// **"{time} + {hints} hints"**
  String circTimeHints(String time, String hints);

  /// In en, this message translates to:
  /// **"time"**
  String get circTimeUnit;

  /// In en, this message translates to:
  /// **"Played {played} of 7 · {purna} Purna days"**
  String circWeekDetail(String played, String purna);

  /// In en, this message translates to:
  /// **"points"**
  String get circPointsUnit;

  /// In en, this message translates to:
  /// **"Yet to play today"**
  String get circYetToPlay;

  /// In en, this message translates to:
  /// **"Nudge"**
  String get circNudge;

  /// In en, this message translates to:
  /// **"Nudged"**
  String get circNudged;

  /// In en, this message translates to:
  /// **"No one has played today's Tara Path yet."**
  String get circNobodyYet;

  /// In en, this message translates to:
  /// **"Play today's puzzle"**
  String get circPlayNow;

  /// In en, this message translates to:
  /// **"How the board is decided"**
  String get circHowDecided;

  /// In en, this message translates to:
  /// **"TODAY'S TARA PATH"**
  String get circRulesTodayTitle;

  /// In en, this message translates to:
  /// **"Fastest finish wins. Each hint adds 10 seconds. A tie goes to whoever finished first."**
  String get circRulesTodayBody;

  /// In en, this message translates to:
  /// **"Only today's puzzle counts, and a saved time can't be changed."**
  String get circRulesTodayNote;

  /// In en, this message translates to:
  /// **"THIS WEEK · MONDAY TO SUNDAY"**
  String get circRulesWeekTitle;

  /// In en, this message translates to:
  /// **"Points for showing up, so every age can win."**
  String get circRulesWeekBody;

  /// In en, this message translates to:
  /// **"Finish the day's Tara Path"**
  String get circRuleFinish;

  /// In en, this message translates to:
  /// **"Purna day in Tulsi Angan (all 3 acts)"**
  String get circRulePurna;

  /// In en, this message translates to:
  /// **"Fastest in your circle that day (1st / 2nd / 3rd, when 3 or more play)"**
  String get circRulePodium;

  /// In en, this message translates to:
  /// **"Played all 7 days"**
  String get circRuleAllWeek;

  /// In en, this message translates to:
  /// **"Best possible day: 20 points. A tie goes to more Purna days, then the lower total time."**
  String get circRulesTie;

  /// In en, this message translates to:
  /// **"WHY SPEED IS WORTH SO LITTLE"**
  String get circRulesSpeedTitle;

  /// In en, this message translates to:
  /// **"Someone who shows up every day beats the fastest player who plays now and then. Every age can win."**
  String get circRulesSpeedBody;

  /// In en, this message translates to:
  /// **"WHAT YOUR CIRCLE SEES"**
  String get circSeesTitle;

  /// In en, this message translates to:
  /// **"Your name, your plant and streak, your times and points. Never your birth time, place or chart, unless you choose to compare charts with one person."**
  String get circSeesBody;

  /// In en, this message translates to:
  /// **"Hide me from leaderboards"**
  String get circHideMe;

  /// In en, this message translates to:
  /// **"What should it be called?"**
  String get circWhatCalled;

  /// In en, this message translates to:
  /// **"Circle name"**
  String get circNameLabel;

  /// In en, this message translates to:
  /// **"Your name in this circle"**
  String get circMyNameLabel;

  /// In en, this message translates to:
  /// **"Create and invite"**
  String get circCreate;

  /// In en, this message translates to:
  /// **"Join our {kind} \"{name}\" on RV Astro Vastu. Let's grow our Tulsi together and see who solves Tara Path fastest! Code: {code}\n{link}"**
  String circInviteMessage(String kind, String name, String code, String link);

  /// In en, this message translates to:
  /// **"Up to 50 people. You can remove anyone, any time."**
  String get circInviteNote;

  /// In en, this message translates to:
  /// **"Invite code: {code}"**
  String circCodeIs(String code);

  /// In en, this message translates to:
  /// **"Copy code"**
  String get circCopyCode;

  /// In en, this message translates to:
  /// **"Code copied"**
  String get circCodeCopied;

  /// In en, this message translates to:
  /// **"Join a circle"**
  String get circJoinTitle;

  /// In en, this message translates to:
  /// **"Invite code"**
  String get circCodeLabel;

  /// In en, this message translates to:
  /// **"Join"**
  String get circJoin;

  /// In en, this message translates to:
  /// **"Shared: your name, plant, streak, times and points. Not shared: your birth details and chart."**
  String get circJoinShared;

  /// In en, this message translates to:
  /// **"No circle has that code. Check it and try again."**
  String get circNoSuchCircle;

  /// In en, this message translates to:
  /// **"This circle is full (50 people)."**
  String get circFull;

  /// In en, this message translates to:
  /// **"You're in 20 circles already. Leave one to join another."**
  String get circTooMany;

  /// In en, this message translates to:
  /// **"That didn't work. Please try again."**
  String get circFailed;

  /// In en, this message translates to:
  /// **"Try again"**
  String get circRetry;

  /// In en, this message translates to:
  /// **"You've joined {name}"**
  String circJoined(String name);

  /// In en, this message translates to:
  /// **"Circles need a free account, so your family can find you on any phone."**
  String get circNeedAccount;

  /// In en, this message translates to:
  /// **"Sign in or create account"**
  String get circSignIn;

  /// In en, this message translates to:
  /// **"Members"**
  String get circMembers;

  /// In en, this message translates to:
  /// **"Remove"**
  String get circRemove;

  /// In en, this message translates to:
  /// **"Leave circle"**
  String get circLeave;

  /// In en, this message translates to:
  /// **"Close circle"**
  String get circClose;

  /// In en, this message translates to:
  /// **"Leave {name}?"**
  String circLeaveConfirm(String name);

  /// In en, this message translates to:
  /// **"Close {name} for everyone?"**
  String circCloseConfirm(String name);

  /// In en, this message translates to:
  /// **"Cancel"**
  String get circCancel;

  /// In en, this message translates to:
  /// **"{name}'s Tulsi Angan"**
  String circVisitAngan(String name);

  /// In en, this message translates to:
  /// **"days of sadhana"**
  String get circDaysSadhana;

  /// In en, this message translates to:
  /// **"acts today"**
  String get circActsToday;

  /// In en, this message translates to:
  /// **"your blessings"**
  String get circYourBlessings;

  /// In en, this message translates to:
  /// **"Send {name} a blessing"**
  String circBless(String name);

  /// In en, this message translates to:
  /// **"Blessed today"**
  String get circBlessed;

  /// In en, this message translates to:
  /// **"One blessing per friend per day. You can't do their acts for them."**
  String get circBlessNote;

  /// In en, this message translates to:
  /// **"Blessing sent. {name} will see it in their Tulsi Angan."**
  String circBlessSent(String name);

  /// In en, this message translates to:
  /// **"{name} hasn't planted a Tulsi yet."**
  String circNoAngan(String name);

  /// In en, this message translates to:
  /// **"{names} sent you a blessing today"**
  String circBlessedYou(String names);

  /// In en, this message translates to:
  /// **"{names} nudged you: today's Tara Path is waiting"**
  String circNudgedYou(String names);

  /// In en, this message translates to:
  /// **"Compare charts"**
  String get circCompare;

  /// In en, this message translates to:
  /// **"Ask {name} to compare charts"**
  String circCompareAsk(String name);

  /// In en, this message translates to:
  /// **"Only your Moon signs and nakshatras are shared, never birth time or place."**
  String get circCompareNote;

  /// In en, this message translates to:
  /// **"Waiting for {name} to say yes."**
  String circCompareWaiting(String name);

  /// In en, this message translates to:
  /// **"{name} wants to compare charts with you."**
  String circCompareAsked(String name);

  /// In en, this message translates to:
  /// **"Compare"**
  String get circCompareYes;

  /// In en, this message translates to:
  /// **"FRIENDSHIP MATCH"**
  String get circMatchTitle;

  /// In en, this message translates to:
  /// **"{score} / 10"**
  String circMatchScore(String score);

  /// In en, this message translates to:
  /// **"Natural friends"**
  String get circMatchHigh;

  /// In en, this message translates to:
  /// **"Steady and caring"**
  String get circMatchGood;

  /// In en, this message translates to:
  /// **"Different, and that helps"**
  String get circMatchMixed;

  /// In en, this message translates to:
  /// **"Takes patience"**
  String get circMatchLow;

  /// In en, this message translates to:
  /// **"You"**
  String get circMe;

  /// In en, this message translates to:
  /// **"{sign} Moon"**
  String circMoonSign(String sign);

  /// In en, this message translates to:
  /// **"Same Moon sign: you feel things the same way and understand each other quickly."**
  String get circSigns1;

  /// In en, this message translates to:
  /// **"Neighbouring Moon signs: you see life a little differently, which keeps things interesting."**
  String get circSigns2;

  /// In en, this message translates to:
  /// **"Moon signs 3rd and 11th apart: you encourage each other's plans."**
  String get circSigns3;

  /// In en, this message translates to:
  /// **"Moon signs 4th and 10th apart: one brings comfort, the other drive. Respect both."**
  String get circSigns4;

  /// In en, this message translates to:
  /// **"Moon signs 5th and 9th apart: a warm, easy bond that brings out your best."**
  String get circSigns5;

  /// In en, this message translates to:
  /// **"Moon signs 6th and 8th apart: the hardest pairing. Patience and clear words help a lot."**
  String get circSigns6;

  /// In en, this message translates to:
  /// **"Opposite Moon signs: you complete each other, when you meet in the middle."**
  String get circSigns7;

  /// In en, this message translates to:
  /// **"Your nakshatras support each other (Tara Bala)."**
  String get circTaraGood;

  /// In en, this message translates to:
  /// **"Your nakshatras are neutral to each other (Tara Bala)."**
  String get circTaraMixed;

  /// In en, this message translates to:
  /// **"Your nakshatras test each other at times (Tara Bala): give each other space."**
  String get circTaraTesting;

  /// In en, this message translates to:
  /// **"From your Moon signs and Tara Bala between your nakshatras."**
  String get circMatchBasis;

  /// In en, this message translates to:
  /// **"Ask Shagun Ji about us"**
  String get circAskShagun;

  /// In en, this message translates to:
  /// **"My Moon is in {mine} and my friend's Moon is in {theirs}. How do we get along, and how can we support each other?"**
  String circShagunQuestion(String mine, String theirs);

  /// In en, this message translates to:
  /// **"Thinking of marriage? Use full Kundli Milan."**
  String get circMarriageHint;

  /// In en, this message translates to:
  /// **"Stop sharing my chart"**
  String get circStopSharing;

  /// In en, this message translates to:
  /// **"Add your birth details to compare charts."**
  String get circNeedChart;

  /// In en, this message translates to:
  /// **"See your circle's times"**
  String get circSeeCircle;

  /// In en, this message translates to:
  /// **"How it works"**
  String get introHowItWorks;

  /// In en, this message translates to:
  /// **"Questions"**
  String get introQuestions;

  /// In en, this message translates to:
  /// **"Got it"**
  String get introGotIt;

  /// In en, this message translates to:
  /// **"How it works"**
  String get introHelpTooltip;

  /// In en, this message translates to:
  /// **"How Tara Path works"**
  String get taraIntroTitle;

  /// In en, this message translates to:
  /// **"Press on 1 and draw one line through every box."**
  String get taraIntro1;

  /// In en, this message translates to:
  /// **"Pass the numbered stars in order: 1, then 2, then 3. Drag back to undo."**
  String get taraIntro2;

  /// In en, this message translates to:
  /// **"Fill every box and end on the last number to solve it. A new puzzle comes every day."**
  String get taraIntro3;

  /// In en, this message translates to:
  /// **"Stuck?"**
  String get taraFaq1Q;

  /// In en, this message translates to:
  /// **"Tap Hint to fill in the next box. Each hint adds 10 seconds to your time."**
  String get taraFaq1A;

  /// In en, this message translates to:
  /// **"Does it count for Tulsi Angan?"**
  String get taraFaq2Q;

  /// In en, this message translates to:
  /// **"Yes. Solving today's puzzle is one of the three acts that grow your Tulsi."**
  String get taraFaq2A;

  /// In en, this message translates to:
  /// **"How does my streak work?"**
  String get taraFaq3Q;

  /// In en, this message translates to:
  /// **"Solve one puzzle each day to keep your streak going. Miss a day and it starts again."**
  String get taraFaq3A;

  /// In en, this message translates to:
  /// **"How Circles work"**
  String get circIntroTitle;

  /// In en, this message translates to:
  /// **"Make a Parivaar for family, a Mandali for friends or satsang, or a Circle for anything else."**
  String get circIntro1;

  /// In en, this message translates to:
  /// **"Share the invite code on WhatsApp. Everyone joins with a free account."**
  String get circIntro2;

  /// In en, this message translates to:
  /// **"Play Tara Path and tend your Tulsi each day: the weekly board rewards showing up, not just speed."**
  String get circIntro3;

  /// In en, this message translates to:
  /// **"Who can see my birth details?"**
  String get circFaq1Q;

  /// In en, this message translates to:
  /// **"No one. Your circle sees your name, plant, streak, times and points. Charts are compared only when both of you agree."**
  String get circFaq1A;

  /// In en, this message translates to:
  /// **"Can I leave or hide?"**
  String get circFaq2Q;

  /// In en, this message translates to:
  /// **"Yes. Leave any time, or hide yourself from the boards under Members."**
  String get circFaq2A;

  /// In en, this message translates to:
  /// **"How are points counted?"**
  String get circFaq3Q;

  /// In en, this message translates to:
  /// **"10 for each day you play Tara Path, 5 for each Purna day in Tulsi Angan, a small bonus for the day's fastest three, and 15 for playing all week."**
  String get circFaq3A;

  /// In en, this message translates to:
  /// **"How your AI guides work"**
  String get aiIntroTitle;

  /// In en, this message translates to:
  /// **"Pick a guide: Disha Ji for career and Kundli, Shagun Ji for marriage and family, Aashiyana Ji for Vastu and home."**
  String get aiIntro1;

  /// In en, this message translates to:
  /// **"Ask in your own words. Answers come from your own chart, so add your birth details first."**
  String get aiIntro2;

  /// In en, this message translates to:
  /// **"One question a day is free, with up to two free follow-ups within the hour."**
  String get aiIntro3;

  /// In en, this message translates to:
  /// **"Is it a real astrologer?"**
  String get aiFaq1Q;

  /// In en, this message translates to:
  /// **"No, it is AI that reads your chart. To talk to a person, book a session under Consult at a fixed price."**
  String get aiFaq1A;

  /// In en, this message translates to:
  /// **"Will it scare me with predictions?"**
  String get aiFaq2Q;

  /// In en, this message translates to:
  /// **"No. It explains tendencies and timing from your dasha and transits, and suggests free remedies first."**
  String get aiFaq2A;

  /// In en, this message translates to:
  /// **"Do I need Premium?"**
  String get aiFaq3Q;

  /// In en, this message translates to:
  /// **"No. One question a day is free, and you can add more questions in the app."**
  String get aiFaq3A;

  /// In en, this message translates to:
  /// **"How family dates work"**
  String get famIntroTitle;

  /// In en, this message translates to:
  /// **"Add a date: a shraddh, a birthday, an anniversary, a samskara or anything your family keeps."**
  String get famIntro1;

  /// In en, this message translates to:
  /// **"Choose By tithi to keep it by the Hindu calendar, or By date for a fixed day."**
  String get famIntro2;

  /// In en, this message translates to:
  /// **"We work out the right day every year and show it on Today under Coming up for your family."**
  String get famIntro3;

  /// In en, this message translates to:
  /// **"How is a tithi date worked out?"**
  String get famFaq1Q;

  /// In en, this message translates to:
  /// **"From the Hindu month, paksha and tithi, using the Panchang for your city, so it moves each year like your family calendar."**
  String get famFaq1A;

  /// In en, this message translates to:
  /// **"Is it on all my devices?"**
  String get famFaq2Q;

  /// In en, this message translates to:
  /// **"Yes. With an account your dates are saved to it, so they show on every phone and on the web."**
  String get famFaq2A;

  /// In en, this message translates to:
  /// **"Can I delete a date?"**
  String get famFaq3Q;

  /// In en, this message translates to:
  /// **"Yes. Tap See all on Today to open your family dates, then tap the bin next to a date."**
  String get famFaq3A;

  /// In en, this message translates to:
  /// **"Getting started"**
  String get gsTitle;

  /// In en, this message translates to:
  /// **"{done} of {total} done"**
  String gsProgress(String done, String total);

  /// In en, this message translates to:
  /// **"Add your birth details"**
  String get gsBirth;

  /// In en, this message translates to:
  /// **"Plant your Tulsi"**
  String get gsTulsi;

  /// In en, this message translates to:
  /// **"Solve today's Tara Path"**
  String get gsTara;

  /// In en, this message translates to:
  /// **"Add a family date"**
  String get gsFamily;

  /// In en, this message translates to:
  /// **"Start or join a Circle"**
  String get gsCircle;

  /// In en, this message translates to:
  /// **"Hide"**
  String get gsHide;

  /// In en, this message translates to:
  /// **"See every feature"**
  String get gsTour;

  /// In en, this message translates to:
  /// **"Help & features"**
  String get helpTitle;

  /// In en, this message translates to:
  /// **"Tap a feature to see how it works."**
  String get helpIntro;

  /// In en, this message translates to:
  /// **"Grow a Tulsi with three small acts a day: read the line, light the diya, solve the puzzle."**
  String get helpAnganDesc;

  /// In en, this message translates to:
  /// **"A new star puzzle every day. Keep your streak going."**
  String get helpTaraDesc;

  /// In en, this message translates to:
  /// **"Family and friends groups with a Tara Path board, visits and blessings."**
  String get helpCirclesDesc;

  /// In en, this message translates to:
  /// **"Ask Disha Ji, Shagun Ji or Aashiyana Ji. One free question a day."**
  String get helpGuidesDesc;

  /// In en, this message translates to:
  /// **"Shraddh, tithi birthdays and samskaras, on the right day every year."**
  String get helpFamilyDesc;

  /// In en, this message translates to:
  /// **"Book a pandit"**
  String get helpPanditTitle;

  /// In en, this message translates to:
  /// **"Verified pandits near you for any pooja, with a live step-by-step vidhi."**
  String get helpPanditDesc;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bn',
    'en',
    'es',
    'gu',
    'hi',
    'kn',
    'ml',
    'mr',
    'pa',
    'ta',
    'te',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
    case 'ml':
      return AppLocalizationsMl();
    case 'mr':
      return AppLocalizationsMr();
    case 'pa':
      return AppLocalizationsPa();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
