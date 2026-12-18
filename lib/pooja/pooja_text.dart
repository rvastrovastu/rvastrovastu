import 'package:flutter/widgets.dart';

import 'l10n/pooja_tables.dart';

/// Text for the screens only the App Store pooja app has (Today, Family,
/// Japa, Welcome), in every app language. The wording lives in
/// `lib/pooja/l10n/pooja_LANG.dart`; English fills any gap.
///
/// Shared screens (Pandit, Vastu, Calendar, Account) use AppLocalizations,
/// with a few lines reworded for this app in pooja_localizations.dart.
class PoojaText {
  final Map<String, String> _table;

  const PoojaText._(this._table);

  static PoojaText of(BuildContext context) => PoojaText._(
    poojaTextTables[Localizations.localeOf(context).languageCode] ?? const {},
  );

  /// For places without a BuildContext, such as notifications.
  factory PoojaText.forLanguage(String code) =>
      PoojaText._(poojaTextTables[code] ?? const {});

  String _s(String key) => _table[key] ?? poojaTextTables['en']![key] ?? key;
  String _f(String key, Map<String, Object> values) =>
      fillPlaceholders(_s(key), values);

  String get tabToday => _s('tabToday');
  String get tabCalendar => _s('tabCalendar');
  String get tabPoojas => _s('tabPoojas');
  String get tabHome => _s('tabHome');
  String get tabFamily => _s('tabFamily');
  String get welcomeTitle => _s('welcomeTitle');
  String get welcomeBody => _s('welcomeBody');
  String get welcomePoint1 => _s('welcomePoint1');
  String get welcomePoint2 => _s('welcomePoint2');
  String get welcomePoint3 => _s('welcomePoint3');
  String get welcomePoint4 => _s('welcomePoint4');
  String get welcomeStart => _s('welcomeStart');
  String get account => _s('account');
  String get reminders => _s('reminders');
  String get panchangTitle => _s('panchangTitle');
  String get sunrise => _s('sunrise');
  String get rahuKaal => _s('rahuKaal');
  String get abhijit => _s('abhijit');
  String get panchangMore => _s('panchangMore');
  String get panchangNoPlace => _s('panchangNoPlace');
  String get panchangError => _s('panchangError');
  String get upNext => _s('upNext');
  String get followLive => _s('followLive');
  String get bookingDetails => _s('bookingDetails');
  String get atHome => _s('atHome');
  String get online => _s('online');
  String get noBookingTitle => _s('noBookingTitle');
  String get noBookingBody => _s('noBookingBody');
  String get findPandit => _s('findPandit');
  String get familyComingUp => _s('familyComingUp');
  String get seeAll => _s('seeAll');
  String get familyEmpty => _s('familyEmpty');
  String get addDate => _s('addDate');
  String get sadhanaTitle => _s('sadhanaTitle');
  String get streakNote => _s('streakNote');
  String get japaTitle => _s('japaTitle');
  String get japaSub => _s('japaSub');
  String get diyaTitle => _s('diyaTitle');
  String get diyaSub => _s('diyaSub');
  String get vidhiTitle => _s('vidhiTitle');
  String get vidhiSubNone => _s('vidhiSubNone');
  String get homeVastu => _s('homeVastu');
  String get vastuOpen => _s('vastuOpen');
  String get vastuEmpty => _s('vastuEmpty');
  String get vastuAdd => _s('vastuAdd');
  String get panditCardTitle => _s('panditCardTitle');
  String get panditCardBody => _s('panditCardBody');
  String get sadhanaSubtitle => _s('sadhanaSubtitle');
  String get japaShort => _s('japaShort');
  String get diyaShort => _s('diyaShort');
  String get vidhiShort => _s('vidhiShort');
  String get allDone => _s('allDone');
  String get festivals => _s('festivals');
  String get floorPlan => _s('floorPlan');
  String get myBookings => _s('myBookings');
  String get vastuScoreLabel => _s('vastuScoreLabel');
  String get familyDatesHint => _s('familyDatesHint');
  String get kindHelp => _s('kindHelp');
  String get diyaTapToLight => _s('diyaTapToLight');
  String get diyaLit => _s('diyaLit');
  String get diyaLitSub => _s('diyaLitSub');
  String get daysToGo => _s('daysToGo');
  String get daysToGoOne => _s('daysToGoOne');
  String get festivalIsToday => _s('festivalIsToday');
  String get nextFestival => _s('nextFestival');
  String get pujaVidhi => _s('pujaVidhi');
  String get nowBadge => _s('nowBadge');
  String get overBadge => _s('overBadge');
  String get nakshatra => _s('nakshatra');
  String get sunset => _s('sunset');
  String get familyAddShort => _s('familyAddShort');
  String get exploreTitle => _s('exploreTitle');
  String get vastuCardSub => _s('vastuCardSub');
  String get retry => _s('retry');
  String get bookShort => _s('bookShort');
  String get familyTitle => _s('familyTitle');
  String get members => _s('members');
  String get addMember => _s('addMember');
  String get sankalpNote => _s('sankalpNote');
  String get noMembers => _s('noMembers');
  String get dates => _s('dates');
  String get noDates => _s('noDates');
  String get dateUnknown => _s('dateUnknown');
  String get delete => _s('delete');
  String get edit => _s('edit');
  String get save => _s('save');
  String get cancel => _s('cancel');
  String get memberTitle => _s('memberTitle');
  String get name => _s('name');
  String get nameRequired => _s('nameRequired');
  String get relation => _s('relation');
  String get gender => _s('gender');
  String get male => _s('male');
  String get female => _s('female');
  String get dateOfBirth => _s('dateOfBirth');
  String get dateOfBirthHelp => _s('dateOfBirthHelp');
  String get pickDate => _s('pickDate');
  String get gotra => _s('gotra');
  String get gotraHelp => _s('gotraHelp');
  String get dateTitle => _s('dateTitle');
  String get forWhom => _s('forWhom');
  String get kind => _s('kind');
  String get byTithi => _s('byTithi');
  String get byDate => _s('byDate');
  String get month => _s('month');
  String get paksha => _s('paksha');
  String get shukla => _s('shukla');
  String get krishna => _s('krishna');
  String get tithi => _s('tithi');
  String get date => _s('date');
  String get note => _s('note');
  String get tithiHelp => _s('tithiHelp');
  String get japaPage => _s('japaPage');
  String get mantra => _s('mantra');
  String get tapToCount => _s('tapToCount');
  String get reset => _s('reset');
  String get choghadiya => _s('choghadiya');
  String get hora => _s('hora');
  String get skyTitle => _s('skyTitle');
  String get skySubtitle => _s('skySubtitle');
  String get skyRetro => _s('skyRetro');
  String get skyComingUp => _s('skyComingUp');
  String get skyNoChanges => _s('skyNoChanges');
  String get skyNote => _s('skyNote');
  String get skyNotify => _s('skyNotify');
  String get skyNotifySub => _s('skyNotifySub');
  String skyMoonLine({
    required Object nakshatra,
    required Object next,
    required Object time,
  }) => _f('skyMoonLine', {'nakshatra': nakshatra, 'next': next, 'time': time});
  String skyNextChange({
    required Object date,
    required Object planet,
    required Object sign,
  }) => _f('skyNextChange', {'date': date, 'planet': planet, 'sign': sign});
  String skyMovesOn({required Object date, required Object sign}) =>
      _f('skyMovesOn', {'date': date, 'sign': sign});
  String skyPada({required Object n}) => _f('skyPada', {'n': n});
  String skyNotifyBody({required Object time}) =>
      _f('skyNotifyBody', {'time': time});
  String skyEnters({required Object planet, required Object sign}) =>
      _f('skyEnters', {'planet': planet, 'sign': sign});

  String sadhanaDone(int done, int total) =>
      _f('sadhanaDone', {'done': done, 'total': total});
  String streak(int days) => switch (days) {
    0 => _s('streak0'),
    1 => _s('streak1'),
    _ => _f('streakN', {'n': days}),
  };
  String vidhiSub(String festival) => _f('vidhiSub', {'festival': festival});
  String vastuScore(int score) => _f('vastuScore', {'score': score});
  String inDays(int days) => switch (days) {
    0 => _s('inDays0'),
    1 => _s('inDays1'),
    _ => _f('inDaysN', {'n': days}),
  };
  String nextOn(String date) => _f('nextOn', {'date': date});
  String deleteQuestion(String name) => _f('deleteQuestion', {'name': name});
  String relationName(String key) => switch (key) {
    'Self' ||
    'Spouse' ||
    'Child' ||
    'Parent' ||
    'Grandparent' ||
    'Sibling' => _s('relation$key'),
    _ => _s('relationOther'),
  };
  String kindName(String key) => switch (key) {
    'shraddh' || 'birthday' || 'anniversary' || 'samskara' => _s('kind_$key'),
    _ => _s('kind_other'),
  };
  String malaDone(int malas) =>
      malas == 1 ? _s('malaDone1') : _f('malaDoneN', {'n': malas});
}
