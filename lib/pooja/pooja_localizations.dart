import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';
import '../l10n/app_localizations_bn.dart';
import '../l10n/app_localizations_en.dart';
import '../l10n/app_localizations_es.dart';
import '../l10n/app_localizations_gu.dart';
import '../l10n/app_localizations_hi.dart';
import '../l10n/app_localizations_kn.dart';
import '../l10n/app_localizations_ml.dart';
import '../l10n/app_localizations_mr.dart';
import '../l10n/app_localizations_pa.dart';
import '../l10n/app_localizations_ta.dart';
import '../l10n/app_localizations_te.dart';

/// The app's translations, with the lines that name the full astrology app
/// or its charts reworded for the App Store pooja app. Everything else
/// (Pandit, Vastu, Panchang, festivals, account) is the shared text.
///
/// Hindi has its own wording; the other languages use the English lines
/// until they are translated.
class PoojaLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const PoojaLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.delegate.isSupported(locale);

  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture(lookupPoojaLocalizations(locale));

  @override
  bool shouldReload(PoojaLocalizationsDelegate old) => false;
}

AppLocalizations lookupPoojaLocalizations(Locale locale) =>
    switch (locale.languageCode) {
      'bn' => _Bn(),
      'es' => _Es(),
      'gu' => _Gu(),
      'hi' => _Hi(),
      'kn' => _Kn(),
      'ml' => _Ml(),
      'mr' => _Mr(),
      'pa' => _Pa(),
      'ta' => _Ta(),
      'te' => _Te(),
      _ => _En(),
    };

const _name = 'RV Vastu: Pandit & Pooja';
const _short = 'RV Vastu';

/// English wording for this app.
mixin _PoojaEnglish on AppLocalizations {
  @override
  String get appName => _name;
  @override
  String get welcomeTitle => 'Welcome to $_short';
  @override
  String get authTagline => 'Pandit, pooja and Vastu for your family';
  @override
  String get promiseTitle => "Your family's poojas, made easy";
  @override
  String get privacyPromise =>
      "Your family's details stay private: we never sell them or use them "
      'for ads.';
  @override
  String get accountDeleteBody =>
      'This permanently deletes your account, your family members and '
      'family dates on this device and in the cloud. It can\'t be undone.';
  @override
  String get createBirthProfile => 'Add your family';
  @override
  String get festivalLocationNeeded =>
      'Allow location access or add a family member so festival dates are '
      'worked out for your place.';
  @override
  String get horaTitle => 'Hora';
  @override
  String get horaIntro =>
      'Each hour of the day has its traditional ruler, counted from sunrise.';
  @override
  String muhuratPurposeGuidance(Object purpose) =>
      'For $purpose, confirm the date with your pandit. The times shown here '
      'are general Panchang timings for your city.';
  @override
  String get panchangShareFooter => 'Shared from $_name';
  @override
  String kundliReportGenerated(String date) => 'Made on $date with $_name';
  @override
  String get panditHubForYouNote =>
      'From your calendar, Vastu plans and family';
  @override
  String get partnerSignInTitle => '$_short Partner';
  @override
  String get partnerReviewHidden =>
      'Hidden by $_short: not shown to families and not counted in your '
      'rating.';
  @override
  String get adminReplyHouse => 'Reply as $_short';
  @override
  String get partnerSameAccount =>
      'Already use $_short? Sign in with the same email; your pandit profile '
      'is added to it.';
  @override
  String get partnerCommissionUpiNote => '$_short commission';
  @override
  String get partnerIndiaNote =>
      'In India, families pay you directly (UPI or cash) after the pooja. '
      'You pay the $_short commission by UPI.';
  @override
  String partnerUpiNote(int pct) =>
      'Families pay you here after the pooja. Each completed pooja adds a '
      '$pct% commission, which you pay to $_short by UPI.';
  @override
  String get premiumHeadline => '$_short Premium';
  @override
  String get premiumSubtitle =>
      'The full Vastu grid with remedies, every puja vidhi, the muhurat '
      'planner and your whole family.';
  @override
  String premiumFeatureName(String feature) => switch (feature) {
    'unlimitedProfiles' => 'Your whole family',
    _ => super.premiumFeatureName(feature),
  };
  @override
  String premiumFeatureDescription(String feature) => switch (feature) {
    'unlimitedProfiles' =>
      'Add every family member for the sankalp. Free accounts keep 2.',
    _ => super.premiumFeatureDescription(feature),
  };
  @override
  String get remindersMorningSubtitle =>
      "Today's tithi, nakshatra and Rahu Kaal";
}

/// Hindi wording for this app.
mixin _PoojaHindi on AppLocalizations {
  @override
  String get appName => _name;
  @override
  String get welcomeTitle => '$_short में आपका स्वागत है';
  @override
  String get authTagline => 'आपके परिवार के लिए पंडित, पूजा और वास्तु';
  @override
  String get promiseTitle => 'परिवार की पूजा, अब आसान';
  @override
  String get privacyPromise =>
      'आपके परिवार की जानकारी निजी रहती है: हम इसे न बेचते हैं, न विज्ञापन '
      'के लिए इस्तेमाल करते हैं।';
  @override
  String get accountDeleteBody =>
      'इससे आपका खाता, परिवार के सदस्य और परिवार की तिथियाँ इस फ़ोन और क्लाउड '
      'से हमेशा के लिए हट जाएँगी। यह वापस नहीं होगा।';
  @override
  String get createBirthProfile => 'परिवार जोड़ें';
  @override
  String get festivalLocationNeeded =>
      'लोकेशन की अनुमति दें या परिवार का सदस्य जोड़ें, ताकि आपके शहर के लिए '
      'त्योहारों की तारीखें निकाली जा सकें।';
  @override
  String get horaTitle => 'होरा';
  @override
  String get horaIntro =>
      'दिन के हर घंटे का पारंपरिक स्वामी होता है, गिनती सूर्योदय से होती है।';
  @override
  String muhuratPurposeGuidance(Object purpose) =>
      '$purpose के लिए तारीख अपने पंडित जी से पक्की करें। यहाँ दिखाए समय आपके '
      'शहर के सामान्य पंचांग समय हैं।';
  @override
  String get panchangShareFooter => '$_name से शेयर किया गया';
  @override
  String kundliReportGenerated(String date) => '$date को $_name से बनाया गया';
  @override
  String get panditHubForYouNote =>
      'आपके कैलेंडर, वास्तु नक्शे और परिवार के आधार पर';
  @override
  String get partnerSignInTitle => '$_short पार्टनर';
  @override
  String get partnerReviewHidden =>
      '$_short ने छिपाया: परिवारों को नहीं दिखता और आपकी रेटिंग में नहीं गिना जाता।';
  @override
  String get adminReplyHouse => '$_short की ओर से जवाब दें';
  @override
  String get partnerSameAccount =>
      'पहले से $_short इस्तेमाल करते हैं? उसी ईमेल से साइन इन करें; आपकी '
      'पंडित प्रोफ़ाइल उसी में जुड़ जाएगी।';
  @override
  String get partnerCommissionUpiNote => '$_short कमीशन';
  @override
  String get partnerIndiaNote =>
      'भारत में परिवार पूजा के बाद आपको सीधे (UPI या नकद) भुगतान करते हैं। आप '
      '$_short का कमीशन UPI से देते हैं।';
  @override
  String partnerUpiNote(int pct) =>
      'परिवार पूजा के बाद आपको यहीं भुगतान करते हैं। हर पूरी पूजा पर $pct% '
      'कमीशन जुड़ता है, जो आप $_short को UPI से देते हैं।';
  @override
  String get premiumHeadline => '$_short प्रीमियम';
  @override
  String get premiumSubtitle =>
      'उपायों के साथ पूरा वास्तु ग्रिड, हर पूजा विधि, मुहूर्त प्लानर और पूरा '
      'परिवार।';
  @override
  String premiumFeatureName(String feature) => switch (feature) {
    'unlimitedProfiles' => 'पूरा परिवार',
    _ => super.premiumFeatureName(feature),
  };
  @override
  String premiumFeatureDescription(String feature) => switch (feature) {
    'unlimitedProfiles' =>
      'संकल्प के लिए परिवार के हर सदस्य को जोड़ें। मुफ़्त खाते में 2 सदस्य।',
    _ => super.premiumFeatureDescription(feature),
  };
  @override
  String get remindersMorningSubtitle => 'आज की तिथि, नक्षत्र और राहु काल';
}

class _En extends AppLocalizationsEn with _PoojaEnglish {}

class _Hi extends AppLocalizationsHi with _PoojaHindi {}

class _Bn extends AppLocalizationsBn with _PoojaEnglish {}

class _Es extends AppLocalizationsEs with _PoojaEnglish {}

class _Gu extends AppLocalizationsGu with _PoojaEnglish {}

class _Kn extends AppLocalizationsKn with _PoojaEnglish {}

class _Ml extends AppLocalizationsMl with _PoojaEnglish {}

class _Mr extends AppLocalizationsMr with _PoojaEnglish {}

class _Pa extends AppLocalizationsPa with _PoojaEnglish {}

class _Ta extends AppLocalizationsTa with _PoojaEnglish {}

class _Te extends AppLocalizationsTe with _PoojaEnglish {}
