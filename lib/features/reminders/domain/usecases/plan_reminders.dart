import '../../../festivals/domain/entities/calendar_observance.dart';
import '../../../panchang/domain/entities/daily_panchang.dart';
import '../entities/reminder_settings.dart';

enum ReminderKind {
  morning,
  festivalEve,
  vratEve,
  transit,
  checkIn,
  dasha,
  angan,
}

/// A Mahadasha or Antardasha beginning, from the user's birth Moon.
class DashaChange {
  /// English planet name, as used by the l10n planetName helper.
  final String planet;

  /// True for an Antardasha, false for a Mahadasha.
  final bool antardasha;

  /// Local calendar date the period begins.
  final DateTime date;

  const DashaChange({
    required this.planet,
    required this.antardasha,
    required this.date,
  });
}

/// A slow planet changing sign, read from the user's Moon sign.
class TransitAlert {
  final String planet;
  final int signIndex;
  final int houseFromMoon;
  final bool favourable;

  /// Local date of the sign change.
  final DateTime date;

  /// 'start' or 'end' when this Saturn move begins or ends Sade Sati.
  final String? sadeSati;

  /// The moment of the sign change, for the facts-only alerts of the App
  /// Store pooja app (no house or tone there).
  final DateTime? exact;

  const TransitAlert({
    required this.planet,
    required this.signIndex,
    required this.houseFromMoon,
    required this.favourable,
    required this.date,
    this.sadeSati,
    this.exact,
  });
}

class PlannedReminder {
  /// Stable notification id: 1000+ morning, 2000+ festival, 3000+ vrat,
  /// 4000+ transit, 5000+ night check-in.
  final int id;
  final ReminderKind kind;

  /// Local wall-clock time at the calendar's place.
  final DateTime at;

  /// Morning reminders: that day's Panchang.
  final DailyPanchang? panchang;

  /// Morning reminders: observances on that day, major festivals first.
  /// Eve reminders: the single observance falling the next day.
  final List<ObservanceId> observances;

  /// Transit alerts: the sign change.
  final TransitAlert? transit;

  /// Dasha alerts: the period that begins.
  final DashaChange? dasha;

  /// Tulsi Angan: 0 the morning nudge (water the plant), 1 sandhya (diya).
  final int anganSlot;

  const PlannedReminder({
    required this.id,
    required this.kind,
    required this.at,
    this.panchang,
    this.observances = const [],
    this.transit,
    this.dasha,
    this.anganSlot = 0,
  });
}

/// Chooses which notifications to schedule. Pure, so it can be tested
/// without the notification plugin.
///
/// iOS keeps at most 64 pending local notifications, so the plan is capped
/// at [maxReminders], keeping the soonest.
class PlanReminders {
  static const int maxReminders = 60;
  static const int eveHour = 18;
  static const Duration eveHorizon = Duration(days: 60);
  static const int transitHour = 9;
  static const Duration transitHorizon = Duration(days: 400);
  static const int checkInDays = 14;

  /// Tulsi Angan nudges: this many days ahead, the morning one half an
  /// hour after the morning reminder time, the sandhya one at 6:45 pm.
  static const int anganDays = 3;
  static const Duration anganMorningDelay = Duration(minutes: 30);
  static const int anganEveHour = 18;
  static const int anganEveMinute = 45;

  /// A stable id for a day's angan nudge, so a finished act can cancel it
  /// straight away: 7000+ morning, 7100+ sandhya.
  static int anganId(DateTime day, int slot) =>
      7000 +
      slot * 100 +
      DateTime.utc(day.year, day.month, day.day)
              .difference(DateTime.utc(2020))
              .inDays %
          100;

  static const Set<ObservanceId> _vratIds = {
    ObservanceId.ekadashi,
    ObservanceId.purnima,
    ObservanceId.amavasya,
    ObservanceId.pradosh,
    ObservanceId.sankashti,
    ObservanceId.masikShivaratri,
  };

  const PlanReminders();

  List<PlannedReminder> call({
    required ReminderSettings settings,
    required DateTime now,
    required List<DailyPanchang> panchangDays,
    required List<CalendarObservance> observances,
    List<TransitAlert> transitAlerts = const [],
    List<DashaChange> dashaChanges = const [],
    bool anganActive = false,
    int anganTodayFlags = 0,
  }) {
    final planned = <PlannedReminder>[];

    if (settings.morningEnabled) {
      for (var i = 0; i < panchangDays.length; i++) {
        final day = panchangDays[i];
        final at = DateTime(
          day.date.year,
          day.date.month,
          day.date.day,
          settings.morningHour,
          settings.morningMinute,
        );
        if (!at.isAfter(now)) continue;

        final todays =
            observances.where((o) => _sameDay(o.date, day.date)).toList()
              ..sort((a, b) {
                final major =
                    (b.id.isMajorFestival ? 1 : 0) -
                    (a.id.isMajorFestival ? 1 : 0);
                return major != 0 ? major : a.id.index - b.id.index;
              });

        planned.add(
          PlannedReminder(
            id: 1000 + i,
            kind: ReminderKind.morning,
            at: at,
            panchang: day,
            observances: [for (final o in todays) o.id],
          ),
        );
      }
    }

    final horizon = now.add(eveHorizon);
    final festivalDays = <DateTime>{};

    if (settings.festivalsEnabled) {
      var index = 0;
      for (final o in observances) {
        if (!o.id.isMajorFestival) continue;
        final at = _eveOf(o.date);
        if (!at.isAfter(now) || at.isAfter(horizon)) continue;
        festivalDays.add(_dateOnly(o.date));
        planned.add(
          PlannedReminder(
            id: 2000 + index++,
            kind: ReminderKind.festivalEve,
            at: at,
            observances: [o.id],
          ),
        );
      }
    }

    if (settings.vratsEnabled) {
      var index = 0;
      final vratDays = <DateTime>{};
      for (final o in observances) {
        if (!_vratIds.contains(o.id)) continue;
        final day = _dateOnly(o.date);
        // One evening reminder per day; a festival reminder wins.
        if (festivalDays.contains(day) || !vratDays.add(day)) continue;
        final at = _eveOf(o.date);
        if (!at.isAfter(now) || at.isAfter(horizon)) continue;
        planned.add(
          PlannedReminder(
            id: 3000 + index++,
            kind: ReminderKind.vratEve,
            at: at,
            observances: [o.id],
          ),
        );
      }
    }

    if (settings.transitsEnabled) {
      final transitLimit = now.add(transitHorizon);
      var index = 0;
      for (final alert in transitAlerts) {
        final at = DateTime(
          alert.date.year,
          alert.date.month,
          alert.date.day,
          transitHour,
        );
        if (!at.isAfter(now) || at.isAfter(transitLimit)) continue;
        planned.add(
          PlannedReminder(
            id: 4000 + index++,
            kind: ReminderKind.transit,
            at: at,
            transit: alert,
          ),
        );
      }
    }

    if (settings.dashaEnabled) {
      // Morning of the day the period begins, at the morning reminder time.
      final dashaLimit = now.add(transitHorizon);
      var index = 0;
      for (final change in dashaChanges) {
        final at = DateTime(
          change.date.year,
          change.date.month,
          change.date.day,
          settings.morningHour,
          settings.morningMinute,
        );
        if (!at.isAfter(now) || at.isAfter(dashaLimit)) continue;
        planned.add(
          PlannedReminder(
            id: 6000 + index++,
            kind: ReminderKind.dasha,
            at: at,
            dasha: change,
          ),
        );
      }
    }

    if (settings.checkInEnabled) {
      for (var i = 0; i < checkInDays; i++) {
        final at = DateTime(
          now.year,
          now.month,
          now.day + i,
          ReminderSettings.checkInHour,
        );
        if (!at.isAfter(now)) continue;
        planned.add(
          PlannedReminder(id: 5000 + i, kind: ReminderKind.checkIn, at: at),
        );
      }
    }

    if (settings.anganEnabled && anganActive) {
      for (var i = 0; i < anganDays; i++) {
        final day = DateTime(now.year, now.month, now.day + i);
        // Today's acts already done (1 read, 2 diya, 4 Tara Path).
        final flags = i == 0 ? anganTodayFlags : 0;
        final morningAt = DateTime(
          day.year,
          day.month,
          day.day,
          settings.morningHour,
          settings.morningMinute,
        ).add(anganMorningDelay);
        if (flags & 1 == 0 && morningAt.isAfter(now)) {
          planned.add(
            PlannedReminder(
              id: anganId(day, 0),
              kind: ReminderKind.angan,
              at: morningAt,
            ),
          );
        }
        final eveAt = DateTime(
          day.year,
          day.month,
          day.day,
          anganEveHour,
          anganEveMinute,
        );
        if (flags & 7 != 7 && eveAt.isAfter(now)) {
          planned.add(
            PlannedReminder(
              id: anganId(day, 1),
              kind: ReminderKind.angan,
              at: eveAt,
              anganSlot: 1,
            ),
          );
        }
      }
    }

    planned.sort((a, b) => a.at.compareTo(b.at));
    return planned.length > maxReminders
        ? planned.sublist(0, maxReminders)
        : planned;
  }

  static DateTime _eveOf(DateTime date) =>
      DateTime(date.year, date.month, date.day - 1, eveHour);

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
