import '../entities/calendar_observance.dart';
import '../entities/lunar_calendar_data.dart';

/// Amanta lunar months, indexed so that a new moon with the Sun in sidereal
/// sign `s` begins month `(s + 1) % 12` (Sun in Pisces → Chaitra).
enum LunarMonth {
  chaitra,
  vaishakha,
  jyeshtha,
  ashadha,
  shravana,
  bhadrapada,
  ashvin,
  kartika,
  margashirsha,
  pausha,
  magha,
  phalguna,
}

/// The moment of the day at which a festival's tithi is checked.
enum ObservanceTime {
  /// Udaya tithi — the tithi prevailing at sunrise.
  sunrise,

  /// Midday, halfway between sunrise and sunset.
  madhyahna,

  /// Afternoon, 60% of the way from sunrise to sunset.
  aparahna,

  /// Early evening, ~72 minutes after sunset.
  pradosh,

  /// Midnight, halfway between sunset and the next sunrise.
  nishita,

  /// Moonrise.
  moonrise,
}

class _FestivalRule {
  final ObservanceId id;
  final LunarMonth month;
  final int tithi;
  final ObservanceTime time;

  const _FestivalRule(this.id, this.month, this.tithi, this.time);
}

/// How a regional solar month's first day follows its sankranti (the Sun
/// entering a sign).
enum SolarMonthStart {
  /// The sankranti's own date (Punjab, Odisha, Gujarat, Uttarakhand, and
  /// the first day of Magh and Bohag Bihu in Assam).
  sankrantiDay,

  /// The evening before (Lohri, the eve of Makar Sankranti).
  dayBefore,

  /// Tamil rule as Tamil Nadu observes it: the same day if the sankranti
  /// is before midday, else the next day. (The traditional Vakya
  /// panchang puts sankrantis a few hours later than Drik reckoning; this
  /// matches the state's published Pongal and Puthandu dates.)
  tamil,

  /// The first sunrise in the new sign (Vishu): the same day if the
  /// sankranti is before sunrise, else the next day.
  firstSunrise,

  /// Kerala rule: the same day if the sankranti is before aparahna (3/5 of
  /// the daytime), else the next day.
  kerala,

  /// Bengal rule: the day after the sankranti.
  nextDay,
}

class _SolarRule {
  final ObservanceId id;
  final int signIndex;
  final SolarMonthStart start;

  /// Days after the month's first day (Aadi Perukku is the 18th of Aadi).
  final int offset;

  const _SolarRule(this.id, this.signIndex, this.start, [this.offset = 0]);
}

/// Which of the qualifying days in a solar month is the festival.
enum _NakshatraPick {
  /// The first one.
  first,

  /// The one whose sunrise tithi is closest to Purnima (Thai Pusam).
  nearestPurnima,

  /// The first one at least nine days into the month, so that Atham, the
  /// first of the ten days of Onam, is in the month too.
  afterAtham,
}

class _NakshatraRule {
  final ObservanceId id;

  /// The sign the Sun is in during the solar month (Tamil or Kerala rule).
  final int sunSign;
  final SolarMonthStart start;

  /// Ashwini = 0.
  final int nakshatra;

  /// Checked ~72 minutes after sunset rather than at sunrise.
  final bool evening;
  final _NakshatraPick pick;

  const _NakshatraRule(
    this.id,
    this.sunSign,
    this.start,
    this.nakshatra, {
    this.evening = false,
    this.pick = _NakshatraPick.first,
  });
}

/// Festivals on the same Gregorian date every year.
class _FixedRule {
  final ObservanceId id;
  final int month;
  final int day;

  const _FixedRule(this.id, this.month, this.day);
}

class _RecurringRule {
  final ObservanceId id;
  final Set<int> tithis;
  final ObservanceTime time;

  const _RecurringRule(this.id, this.tithis, this.time);
}

/// Builds festival and vrat dates from [LunarCalendarData].
///
/// Months are amanta (new moon to new moon), so Krishna-paksha festivals
/// use the month that *ends* with the following Amavasya — e.g. Janmashtami
/// is Shravana Krishna Ashtami here (Bhadrapada in the purnimanta system).
///
/// For each tithi, the observance falls on the first day whose check time
/// (see [ObservanceTime]) lies inside the tithi. If none does, it falls back
/// to the sunrise rule, then to the day on which the tithi begins (a kshaya
/// tithi that never touches a sunrise). Festivals are skipped in an Adhik
/// (leap) month, matching standard practice.
///
/// Verified against published 2026 dates for Delhi and Dallas (Diwali 8 Nov,
/// Dussehra 20 Oct, Janmashtami 4 Sep in India / 3 Sep in the US, etc.).
class BuildFestivalCalendar {
  static const Duration _pradoshOffset = Duration(minutes: 72);

  static const List<_FestivalRule> _festivals = [
    _FestivalRule(
      ObservanceId.vasantPanchami,
      LunarMonth.magha,
      4,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.mahaShivaratri,
      LunarMonth.magha,
      28,
      ObservanceTime.nishita,
    ),
    _FestivalRule(
      ObservanceId.holi,
      LunarMonth.phalguna,
      15,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.ugadi,
      LunarMonth.chaitra,
      0,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.ramNavami,
      LunarMonth.chaitra,
      8,
      ObservanceTime.madhyahna,
    ),
    _FestivalRule(
      ObservanceId.hanumanJayanti,
      LunarMonth.chaitra,
      14,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.akshayaTritiya,
      LunarMonth.vaishakha,
      2,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.nirjalaEkadashi,
      LunarMonth.jyeshtha,
      10,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.devshayaniEkadashi,
      LunarMonth.ashadha,
      10,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.guruPurnima,
      LunarMonth.ashadha,
      14,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.rakshaBandhan,
      LunarMonth.shravana,
      14,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.janmashtami,
      LunarMonth.shravana,
      22,
      ObservanceTime.nishita,
    ),
    _FestivalRule(
      ObservanceId.ganeshChaturthi,
      LunarMonth.bhadrapada,
      3,
      ObservanceTime.madhyahna,
    ),
    _FestivalRule(
      ObservanceId.navratri,
      LunarMonth.ashvin,
      0,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.dussehra,
      LunarMonth.ashvin,
      9,
      ObservanceTime.aparahna,
    ),
    _FestivalRule(
      ObservanceId.karvaChauth,
      LunarMonth.ashvin,
      18,
      ObservanceTime.moonrise,
    ),
    _FestivalRule(
      ObservanceId.dhanteras,
      LunarMonth.ashvin,
      27,
      ObservanceTime.pradosh,
    ),
    _FestivalRule(
      ObservanceId.diwali,
      LunarMonth.ashvin,
      29,
      ObservanceTime.pradosh,
    ),
    _FestivalRule(
      ObservanceId.devUthaniEkadashi,
      LunarMonth.kartika,
      10,
      ObservanceTime.sunrise,
    ),
    // Regional festivals.
    _FestivalRule(
      ObservanceId.dolJatra,
      LunarMonth.phalguna,
      14,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.yaoshang,
      LunarMonth.phalguna,
      14,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.gangaur,
      LunarMonth.chaitra,
      2,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.sarhul,
      LunarMonth.chaitra,
      2,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.cheiraoba,
      LunarMonth.chaitra,
      0,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.navreh,
      LunarMonth.chaitra,
      0,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.buddhaPurnima,
      LunarMonth.vaishakha,
      14,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.jamaiSasthi,
      LunarMonth.jyeshtha,
      5,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.rathYatra,
      LunarMonth.ashadha,
      1,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.kharchiPuja,
      LunarMonth.ashadha,
      7,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.hareli,
      LunarMonth.ashadha,
      29,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.hariyaliTeej,
      LunarMonth.shravana,
      2,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.pola,
      LunarMonth.shravana,
      29,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.hartalikaTeej,
      LunarMonth.bhadrapada,
      2,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.nuakhai,
      LunarMonth.bhadrapada,
      4,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.karmaPuja,
      LunarMonth.bhadrapada,
      10,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.jitiya,
      LunarMonth.bhadrapada,
      22,
      ObservanceTime.aparahna,
    ),
    _FestivalRule(
      ObservanceId.mahalaya,
      LunarMonth.bhadrapada,
      29,
      ObservanceTime.aparahna,
    ),
    _FestivalRule(
      ObservanceId.bathukamma,
      LunarMonth.bhadrapada,
      29,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.durgaPuja,
      LunarMonth.ashvin,
      7,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.kojagariLakshmiPuja,
      LunarMonth.ashvin,
      14,
      ObservanceTime.nishita,
    ),
    _FestivalRule(
      ObservanceId.kaliPuja,
      LunarMonth.ashvin,
      29,
      ObservanceTime.nishita,
    ),
    _FestivalRule(
      ObservanceId.gujaratiNewYear,
      LunarMonth.kartika,
      0,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.ningolChakouba,
      LunarMonth.kartika,
      1,
      ObservanceTime.aparahna,
    ),
    _FestivalRule(
      ObservanceId.chhathPuja,
      LunarMonth.kartika,
      5,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.guruNanakJayanti,
      LunarMonth.kartika,
      14,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.devDeepawali,
      LunarMonth.kartika,
      14,
      ObservanceTime.pradosh,
    ),
    _FestivalRule(
      ObservanceId.boitaBandana,
      LunarMonth.kartika,
      14,
      ObservanceTime.sunrise,
    ),
    // Jain and Sikh festivals that follow the lunar calendar.
    _FestivalRule(
      ObservanceId.mahavirJayanti,
      LunarMonth.chaitra,
      12,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.samvatsari,
      LunarMonth.bhadrapada,
      3,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.guruGobindSinghJayanti,
      LunarMonth.pausha,
      6,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.guruArjanDevMartyrdom,
      LunarMonth.jyeshtha,
      3,
      ObservanceTime.sunrise,
    ),
    _FestivalRule(
      ObservanceId.guruTeghBahadurMartyrdom,
      LunarMonth.margashirsha,
      4,
      ObservanceTime.sunrise,
    ),
  ];

  static const List<_SolarRule> _solar = [
    _SolarRule(ObservanceId.lohri, 9, SolarMonthStart.dayBefore),
    _SolarRule(ObservanceId.pongal, 9, SolarMonthStart.tamil),
    _SolarRule(ObservanceId.uttarayan, 9, SolarMonthStart.sankrantiDay),
    _SolarRule(ObservanceId.maghBihu, 9, SolarMonthStart.sankrantiDay),
    _SolarRule(ObservanceId.phoolDei, 11, SolarMonthStart.sankrantiDay),
    _SolarRule(ObservanceId.baisakhi, 0, SolarMonthStart.sankrantiDay),
    _SolarRule(ObservanceId.vishu, 0, SolarMonthStart.firstSunrise),
    _SolarRule(ObservanceId.puthandu, 0, SolarMonthStart.tamil),
    _SolarRule(ObservanceId.bohagBihu, 0, SolarMonthStart.sankrantiDay),
    _SolarRule(ObservanceId.pohelaBoishakh, 0, SolarMonthStart.nextDay),
    _SolarRule(ObservanceId.panaSankranti, 0, SolarMonthStart.sankrantiDay),
    _SolarRule(ObservanceId.rajaParba, 2, SolarMonthStart.sankrantiDay),
    _SolarRule(ObservanceId.harela, 3, SolarMonthStart.sankrantiDay),
    _SolarRule(ObservanceId.aadiPerukku, 3, SolarMonthStart.tamil, 17),
    _SolarRule(ObservanceId.katiBihu, 6, SolarMonthStart.nextDay),
  ];

  static const List<_NakshatraRule> _nakshatra = [
    // Thai Pusam: Pushya in Thai, the one nearest the full moon.
    _NakshatraRule(
      ObservanceId.thaiPusam,
      9,
      SolarMonthStart.tamil,
      7,
      pick: _NakshatraPick.nearestPurnima,
    ),
    // Onam: Thiruvonam (Shravana) in Chingam.
    _NakshatraRule(
      ObservanceId.onam,
      4,
      SolarMonthStart.kerala,
      21,
      pick: _NakshatraPick.afterAtham,
    ),
    // Karthigai Deepam: Krittika in the evening, in Karthigai.
    _NakshatraRule(
      ObservanceId.karthigaiDeepam,
      7,
      SolarMonthStart.tamil,
      2,
      evening: true,
    ),
  ];

  static const List<_FixedRule> _fixed = [
    _FixedRule(ObservanceId.luiNgaiNi, 2, 15),
    _FixedRule(ObservanceId.sekrenyi, 2, 25),
    _FixedRule(ObservanceId.nyokum, 2, 26),
    _FixedRule(ObservanceId.mopin, 4, 5),
    _FixedRule(ObservanceId.moatsu, 5, 1),
    _FixedRule(ObservanceId.solung, 9, 1),
    _FixedRule(ObservanceId.hornbillFestival, 12, 1),
    _FixedRule(ObservanceId.jamshediNavroz, 3, 21),
    _FixedRule(ObservanceId.christmas, 12, 25),
  ];

  /// Islamic festivals as (Hijri month, day).
  static const Map<ObservanceId, (int, int)> _islamic = {
    ObservanceId.islamicNewYear: (1, 1),
    ObservanceId.ashura: (1, 10),
    ObservanceId.miladUnNabi: (3, 12),
    ObservanceId.shabEBarat: (8, 14),
    ObservanceId.ramadanBegins: (9, 1),
    ObservanceId.eidUlFitr: (10, 1),
    ObservanceId.eidUlAdha: (12, 10),
  };

  /// The conjunction before 1 Ramadan 1447, which anchors the numbering of
  /// Hijri months.
  static final DateTime _ramadan1447Conjunction = DateTime.utc(
    2026,
    2,
    17,
    12,
    1,
  );
  static const double _synodicDays = 29.530588;

  /// The crescent counts as seen once the Moon is this far from the Sun at
  /// sunset. 12° reproduces the dates India announced for 2024–2026.
  static const double _crescentElongation = 12;

  static const List<_RecurringRule> _recurring = [
    _RecurringRule(ObservanceId.ekadashi, {10, 25}, ObservanceTime.sunrise),
    _RecurringRule(ObservanceId.purnima, {14}, ObservanceTime.sunrise),
    _RecurringRule(ObservanceId.amavasya, {29}, ObservanceTime.sunrise),
    _RecurringRule(ObservanceId.pradosh, {12, 27}, ObservanceTime.pradosh),
    _RecurringRule(ObservanceId.sankashti, {18}, ObservanceTime.moonrise),
    _RecurringRule(ObservanceId.masikShivaratri, {28}, ObservanceTime.nishita),
  ];

  /// Named Ekadashis replace the generic Ekadashi entry on the same day.
  static const Set<ObservanceId> _namedEkadashis = {
    ObservanceId.nirjalaEkadashi,
    ObservanceId.devshayaniEkadashi,
    ObservanceId.devUthaniEkadashi,
  };

  const BuildFestivalCalendar();

  /// Observances on local dates [fromDate]..[toDate] (inclusive), sorted.
  List<CalendarObservance> call(
    LunarCalendarData data, {
    required DateTime fromDate,
    required DateTime toDate,
  }) {
    final from = _dateOnly(fromDate);
    final to = _dateOnly(toDate);
    final newMoons = [...data.newMoons]
      ..sort((a, b) => a.time.compareTo(b.time));

    final results = <CalendarObservance>{};

    for (final segment in data.tithis) {
      final month = _monthAt(newMoons, segment.start);
      if (month == null) continue;

      if (!month.isAdhik) {
        for (final rule in _festivals) {
          if (rule.month == month.month && rule.tithi == segment.index) {
            final date = _observe(data.days, segment, rule.time);
            if (date != null) {
              results.add(
                CalendarObservance(
                  date: date,
                  id: rule.id,
                  tithiIndex: segment.index,
                ),
              );
            }
          }
        }
      }

      for (final rule in _recurring) {
        if (rule.tithis.contains(segment.index)) {
          final date = _observe(data.days, segment, rule.time);
          if (date != null) {
            results.add(
              CalendarObservance(
                date: date,
                id: rule.id,
                tithiIndex: segment.index,
              ),
            );
          }
        }
      }
    }

    for (final sankranti in data.sankrantis) {
      if (sankranti.signIndex == 9) {
        results.add(
          CalendarObservance(
            date: _dateOnly(sankranti.localDate),
            id: ObservanceId.makarSankranti,
          ),
        );
      }
      for (final rule in _solar) {
        if (rule.signIndex != sankranti.signIndex) continue;
        final start = _monthStart(data.days, sankranti, rule.start);
        results.add(
          CalendarObservance(
            date: DateTime(start.year, start.month, start.day + rule.offset),
            id: rule.id,
          ),
        );
      }
    }

    for (final rule in _nakshatra) {
      results.addAll(_nakshatraFestivals(data, rule));
    }
    results.addAll(_vaikunthaEkadashi(data));
    results.addAll(_islamicFestivals(data));
    results.addAll(_derivedFaithFestivals(results.toList()));

    for (var year = from.year; year <= to.year; year++) {
      final easter = easterSunday(year);
      DateTime fromEaster(int days) =>
          DateTime(easter.year, easter.month, easter.day + days);
      results
        ..add(
          CalendarObservance(
            date: fromEaster(-46),
            id: ObservanceId.ashWednesday,
          ),
        )
        ..add(
          CalendarObservance(date: fromEaster(-7), id: ObservanceId.palmSunday),
        )
        ..add(
          CalendarObservance(date: fromEaster(-2), id: ObservanceId.goodFriday),
        )
        ..add(CalendarObservance(date: easter, id: ObservanceId.easter));

      final navroz = parsiNewYear(year);
      results
        ..add(CalendarObservance(date: navroz, id: ObservanceId.parsiNewYear))
        ..add(
          CalendarObservance(
            date: DateTime(navroz.year, navroz.month, navroz.day + 5),
            id: ObservanceId.khordadSal,
          ),
        );

      for (final rule in _fixed) {
        results.add(
          CalendarObservance(
            date: DateTime(year, rule.month, rule.day),
            id: rule.id,
          ),
        );
      }
    }

    // Drop generic entries that duplicate a named one on the same day.
    final namedEkadashiDays = {
      for (final o in results)
        if (_namedEkadashis.contains(o.id) ||
            o.id == ObservanceId.vaikunthaEkadashi)
          o.date,
    };
    final mahaShivaratriDays = {
      for (final o in results)
        if (o.id == ObservanceId.mahaShivaratri) o.date,
    };
    results.removeWhere(
      (o) =>
          (o.id == ObservanceId.ekadashi &&
              namedEkadashiDays.contains(o.date)) ||
          (o.id == ObservanceId.masikShivaratri &&
              mahaShivaratriDays.contains(o.date)),
    );

    final list =
        results
            .where((o) => !o.date.isBefore(from) && !o.date.isAfter(to))
            .toList()
          ..sort((a, b) {
            final byDate = a.date.compareTo(b.date);
            if (byDate != 0) return byDate;
            return a.id.index.compareTo(b.id.index);
          });

    return list;
  }

  /// The first day of the solar month that begins at [sankranti].
  DateTime _monthStart(
    List<SolarDay> days,
    Sankranti sankranti,
    SolarMonthStart rule,
  ) {
    final date = _dateOnly(sankranti.localDate);
    DateTime plus(int n) => DateTime(date.year, date.month, date.day + n);
    switch (rule) {
      case SolarMonthStart.sankrantiDay:
        return date;
      case SolarMonthStart.dayBefore:
        return plus(-1);
      case SolarMonthStart.nextDay:
        return plus(1);
      case SolarMonthStart.tamil:
      case SolarMonthStart.kerala:
      case SolarMonthStart.firstSunrise:
        final day = _dayOn(days, date);
        final sunrise = day?.sunrise;
        final sunset = day?.sunset;
        if (sunrise == null || sunset == null) return date;
        final cutoff = switch (rule) {
          SolarMonthStart.tamil => _between(sunrise, sunset, 0.5),
          SolarMonthStart.kerala => _between(sunrise, sunset, 0.6),
          _ => sunrise,
        };
        return sankranti.time.isBefore(cutoff) ? date : plus(1);
    }
  }

  /// Solar months (first day, day after the last) with the Sun in [sign].
  List<(DateTime, DateTime)> _solarMonths(
    LunarCalendarData data,
    int sign,
    SolarMonthStart rule,
  ) {
    final sankrantis = [...data.sankrantis]
      ..sort((a, b) => a.time.compareTo(b.time));
    final months = <(DateTime, DateTime)>[];
    for (var i = 0; i < sankrantis.length; i++) {
      if (sankrantis[i].signIndex != sign) continue;
      final start = _monthStart(data.days, sankrantis[i], rule);
      final end = i + 1 < sankrantis.length
          ? _monthStart(data.days, sankrantis[i + 1], rule)
          : DateTime(start.year, start.month, start.day + 32);
      months.add((start, end));
    }
    return months;
  }

  List<CalendarObservance> _nakshatraFestivals(
    LunarCalendarData data,
    _NakshatraRule rule,
  ) {
    final found = <CalendarObservance>[];
    for (final (start, end) in _solarMonths(data, rule.sunSign, rule.start)) {
      final earliest = rule.pick == _NakshatraPick.afterAtham
          ? DateTime(start.year, start.month, start.day + 9)
          : start;
      final candidates = [
        for (final day in data.days)
          if (!day.date.isBefore(earliest) &&
              day.date.isBefore(end) &&
              (rule.evening
                      ? day.nakshatraAtEvening
                      : day.nakshatraAtSunrise) ==
                  rule.nakshatra)
            day,
      ];
      if (candidates.isEmpty) continue;

      var chosen = candidates.first;
      if (rule.pick == _NakshatraPick.nearestPurnima) {
        int distance(SolarDay day) {
          final tithi = _tithiAt(data.tithis, day.sunrise);
          if (tithi == null) return 99;
          final d = (tithi - 14).abs();
          return d > 15 ? 30 - d : d;
        }

        for (final day in candidates) {
          if (distance(day) < distance(chosen)) chosen = day;
        }
      }

      found.add(
        CalendarObservance(
          date: _dateOnly(chosen.date),
          id: rule.id,
          tithiIndex: _tithiAt(data.tithis, chosen.sunrise),
        ),
      );
    }
    return found;
  }

  /// Vaikuntha Ekadashi: the Shukla Ekadashi in Margazhi (Sun in
  /// Sagittarius, Tamil rule).
  List<CalendarObservance> _vaikunthaEkadashi(LunarCalendarData data) {
    final found = <CalendarObservance>[];
    final months = _solarMonths(data, 8, SolarMonthStart.tamil);
    for (final (start, end) in months) {
      for (final segment in data.tithis) {
        if (segment.index != 10) continue;
        final date = _observe(data.days, segment, ObservanceTime.sunrise);
        if (date == null || date.isBefore(start) || !date.isBefore(end)) {
          continue;
        }
        found.add(
          CalendarObservance(
            date: date,
            id: ObservanceId.vaikunthaEkadashi,
            tithiIndex: 10,
          ),
        );
        break;
      }
    }
    return found;
  }

  /// Festivals dated from others: Hola Mohalla is the day after Holi and
  /// Paryushan begins seven days before Samvatsari.
  static List<CalendarObservance> _derivedFaithFestivals(
    List<CalendarObservance> found,
  ) => [
    for (final o in found)
      if (o.id == ObservanceId.holi)
        CalendarObservance(
          date: DateTime(o.date.year, o.date.month, o.date.day + 1),
          id: ObservanceId.holaMohalla,
        )
      else if (o.id == ObservanceId.samvatsari)
        CalendarObservance(
          date: DateTime(o.date.year, o.date.month, o.date.day - 7),
          id: ObservanceId.paryushanBegins,
        ),
  ];

  /// Islamic festivals. Each Hijri month begins the day after the first
  /// evening on which the new crescent could be seen from this place;
  /// local committees announce the actual date after sighting it.
  List<CalendarObservance> _islamicFestivals(LunarCalendarData data) {
    final found = <CalendarObservance>[];
    for (final newMoon in data.newMoons) {
      final conjunction = newMoon.time.toUtc();
      final lunations =
          conjunction.difference(_ramadan1447Conjunction).inMinutes /
          (_synodicDays * 24 * 60);
      final month = (8 + lunations.round()) % 12 + 1;

      DateTime? firstDay;
      for (var offset = -1; offset <= 3 && firstDay == null; offset++) {
        final date = DateTime(
          conjunction.year,
          conjunction.month,
          conjunction.day + offset,
        );
        final sunset = _sunsetOn(data.days, date);
        if (sunset == null || !sunset.isAfter(conjunction)) continue;
        final elongation = _elongationAt(data.tithis, sunset);
        if (elongation != null && elongation >= _crescentElongation) {
          firstDay = DateTime(date.year, date.month, date.day + 1);
        }
      }
      if (firstDay == null) continue;

      for (final MapEntry(key: id, value: (m, d)) in _islamic.entries) {
        if (m != month) continue;
        found.add(
          CalendarObservance(
            date: DateTime(firstDay.year, firstDay.month, firstDay.day + d - 1),
            id: id,
          ),
        );
      }
    }
    return found;
  }

  /// Moon's distance ahead of the Sun in degrees, from the tithi segments
  /// (each tithi is 12°).
  static double? _elongationAt(List<TithiSegment> tithis, DateTime instant) {
    for (final segment in tithis) {
      if (!segment.contains(instant)) continue;
      final span = segment.end.difference(segment.start).inSeconds;
      if (span <= 0) return segment.index * 12.0;
      final done = instant.difference(segment.start).inSeconds / span;
      return (segment.index + done) * 12;
    }
    return null;
  }

  /// Sunset on [date]. Before the first computed day (the lead-in) the
  /// nearest known sunset is moved by whole days; sunset changes by only a
  /// minute or two a day.
  static DateTime? _sunsetOn(List<SolarDay> days, DateTime date) {
    final exact = _dayOn(days, date)?.sunset;
    if (exact != null) return exact;
    SolarDay? nearest;
    var best = 1 << 30;
    for (final day in days) {
      if (day.sunset == null) continue;
      final gap = (day.date.difference(date).inHours / 24).round().abs();
      if (gap < best) {
        best = gap;
        nearest = day;
      }
    }
    if (nearest == null || best > 60) return null;
    final shift = (date.difference(_dateOnly(nearest.date)).inHours / 24)
        .round();
    return nearest.sunset!.add(Duration(days: shift));
  }

  static SolarDay? _dayOn(List<SolarDay> days, DateTime date) {
    for (final day in days) {
      if (_dateOnly(day.date) == date) return day;
    }
    return null;
  }

  static int? _tithiAt(List<TithiSegment> tithis, DateTime? instant) {
    if (instant == null) return null;
    for (final segment in tithis) {
      if (segment.contains(instant)) return segment.index;
    }
    return null;
  }

  DateTime? _observe(
    List<SolarDay> days,
    TithiSegment segment,
    ObservanceTime time,
  ) {
    for (final day in days) {
      final instant = _instant(day, time);
      if (instant != null && segment.contains(instant)) {
        return _dateOnly(day.date);
      }
    }

    if (time != ObservanceTime.sunrise) {
      final bySunrise = _observe(days, segment, ObservanceTime.sunrise);
      if (bySunrise != null) return bySunrise;
    }

    // Kshaya tithi: it never touches a sunrise. Use the day it begins on.
    for (final day in days) {
      final sunrise = day.sunrise;
      final nextSunrise = day.nextSunrise;
      if (sunrise == null || nextSunrise == null) continue;
      if (!segment.start.isBefore(sunrise) &&
          segment.start.isBefore(nextSunrise)) {
        return _dateOnly(day.date);
      }
    }

    return null;
  }

  DateTime? _instant(SolarDay day, ObservanceTime time) {
    final sunrise = day.sunrise;
    final sunset = day.sunset;
    if (sunrise == null || sunset == null) return null;

    switch (time) {
      case ObservanceTime.sunrise:
        return sunrise;
      case ObservanceTime.madhyahna:
        return _between(sunrise, sunset, 0.5);
      case ObservanceTime.aparahna:
        return _between(sunrise, sunset, 0.6);
      case ObservanceTime.pradosh:
        return sunset.add(_pradoshOffset);
      case ObservanceTime.nishita:
        final next = day.nextSunrise;
        return next == null ? null : _between(sunset, next, 0.5);
      case ObservanceTime.moonrise:
        return day.moonrise;
    }
  }

  DateTime _between(DateTime a, DateTime b, double fraction) {
    final span = b.difference(a).inMilliseconds;
    return a.add(Duration(milliseconds: (span * fraction).round()));
  }

  _MonthInfo? _monthAt(List<NewMoon> newMoons, DateTime instant) {
    for (var i = 0; i < newMoons.length - 1; i++) {
      final current = newMoons[i];
      final next = newMoons[i + 1];
      if (!instant.isBefore(current.time) && instant.isBefore(next.time)) {
        return _MonthInfo(
          LunarMonth.values[(current.sunSignIndex + 1) % 12],
          // No sankranti between two new moons → Adhik (leap) month.
          isAdhik: current.sunSignIndex == next.sunSignIndex,
        );
      }
    }
    return null;
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}

class _MonthInfo {
  final LunarMonth month;
  final bool isAdhik;

  const _MonthInfo(this.month, {required this.isAdhik});
}

/// Easter Sunday in the Gregorian calendar (Western churches), by the
/// anonymous Gregorian algorithm.
DateTime easterSunday(int year) {
  final a = year % 19;
  final b = year ~/ 100;
  final c = year % 100;
  final d = b ~/ 4;
  final e = b % 4;
  final f = (b + 8) ~/ 25;
  final g = (b - f + 1) ~/ 3;
  final h = (19 * a + b - d - g + 15) % 30;
  final i = c ~/ 4;
  final k = c % 4;
  final l = (32 + 2 * e + 2 * i - h - k) % 7;
  final m = (a + 11 * h + 22 * l) ~/ 451;
  final month = (h + l - 7 * m + 114) ~/ 31;
  final day = (h + l - 7 * m + 114) % 31 + 1;
  return DateTime(year, month, day);
}

/// Parsi New Year (Navroz) in the Shahenshahi calendar most Indian Parsis
/// follow. Its year is always 365 days, so the date moves a day earlier
/// every four years: 15 August from 2024 to 2027.
DateTime parsiNewYear(int year) {
  final anchor = DateTime.utc(2024, 8, 15);
  final date = anchor.add(Duration(days: 365 * (year - 2024)));
  return DateTime(date.year, date.month, date.day);
}
