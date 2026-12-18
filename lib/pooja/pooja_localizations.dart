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
import 'l10n/pooja_tables.dart';

/// The app's translations, with the lines that name the full astrology app
/// or its charts reworded for the App Store pooja app, in every language
/// (`lib/pooja/l10n/pooja_LANG.dart`). Everything else (Pandit, Vastu,
/// Panchang, festivals, account) is the shared text.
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

mixin _PoojaWording on AppLocalizations {
  String _p(String key) =>
      poojaAppTables[localeName]?[key] ?? poojaAppTables['en']![key]!;

  @override
  String get appName => _name;
  @override
  String get welcomeTitle => _p('welcomeTitle');
  @override
  String get authTagline => _p('authTagline');
  @override
  String get promiseTitle => _p('promiseTitle');
  @override
  String get privacyPromise => _p('privacyPromise');
  @override
  String get accountDeleteBody => _p('accountDeleteBody');
  @override
  String get createBirthProfile => _p('createBirthProfile');
  @override
  String get festivalLocationNeeded => _p('festivalLocationNeeded');
  @override
  String get horaTitle => _p('horaTitle');
  @override
  String get horaIntro => _p('horaIntro');
  @override
  String get panchangShareFooter => _p('panchangShareFooter');
  @override
  String get panditHubForYouNote => _p('panditHubForYouNote');
  @override
  String get partnerSignInTitle => _p('partnerSignInTitle');
  @override
  String get partnerReviewHidden => _p('partnerReviewHidden');
  @override
  String get adminReplyHouse => _p('adminReplyHouse');
  @override
  String get partnerSameAccount => _p('partnerSameAccount');
  @override
  String get partnerCommissionUpiNote => _p('partnerCommissionUpiNote');
  @override
  String get partnerIndiaNote => _p('partnerIndiaNote');
  @override
  String get premiumHeadline => _p('premiumHeadline');
  @override
  String get premiumSubtitle => _p('premiumSubtitle');
  @override
  String get remindersMorningSubtitle => _p('remindersMorningSubtitle');
  @override
  String muhuratPurposeGuidance(Object purpose) =>
      fillPlaceholders(_p('muhuratPurposeGuidance'), {'purpose': purpose});
  @override
  String kundliReportGenerated(String date) =>
      fillPlaceholders(_p('kundliReportGenerated'), {'date': date});
  @override
  String partnerUpiNote(int pct) =>
      fillPlaceholders(_p('partnerUpiNote'), {'pct': pct});
  @override
  String premiumFeatureName(String feature) => switch (feature) {
    'unlimitedProfiles' => _p('premiumUnlimitedName'),
    _ => super.premiumFeatureName(feature),
  };
  @override
  String premiumFeatureDescription(String feature) => switch (feature) {
    'unlimitedProfiles' => _p('premiumUnlimitedDesc'),
    _ => super.premiumFeatureDescription(feature),
  };
}

class _Bn extends AppLocalizationsBn with _PoojaWording {}

class _En extends AppLocalizationsEn with _PoojaWording {}

class _Es extends AppLocalizationsEs with _PoojaWording {}

class _Gu extends AppLocalizationsGu with _PoojaWording {}

class _Hi extends AppLocalizationsHi with _PoojaWording {}

class _Kn extends AppLocalizationsKn with _PoojaWording {}

class _Ml extends AppLocalizationsMl with _PoojaWording {}

class _Mr extends AppLocalizationsMr with _PoojaWording {}

class _Pa extends AppLocalizationsPa with _PoojaWording {}

class _Ta extends AppLocalizationsTa with _PoojaWording {}

class _Te extends AppLocalizationsTe with _PoojaWording {}
