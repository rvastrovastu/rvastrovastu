import 'package:timezone/timezone.dart' as tz;

import 'pandit.dart';

/// Start times a family can book with a pandit, grouped by the pandit's
/// local date, in order. A start is offered when the whole pooja
/// ([minutes] long) fits inside one of that weekday's [hours], the day is
/// not a day off, it doesn't overlap a [busy] booking, and it is at least
/// [notice] from [now]. Times are plain UTC [DateTime]s.
///
/// The server checks the same rules when the booking is created, so a
/// stale screen can't book a time that is no longer free.
List<(DateTime day, List<DateTime> starts)> panditSlots({
  required DateTime now,
  required tz.Location zone,
  required List<WeeklyHours> hours,
  required int minutes,
  Set<DateTime> daysOff = const {},
  List<(DateTime, DateTime)> busy = const [],
  Duration notice = const Duration(hours: 24),
  int days = 30,
  int stepMinutes = 30,
}) {
  final earliest = now.toUtc().add(notice);
  final localNow = tz.TZDateTime.from(now.toUtc(), zone);
  final off = {for (final d in daysOff) DateTime(d.year, d.month, d.day)};
  final byDay = <int, List<WeeklyHours>>{};
  for (final h in hours) {
    byDay.putIfAbsent(h.weekday, () => []).add(h);
  }

  bool clashes(DateTime start, DateTime end) {
    for (final (from, to) in busy) {
      if (start.isBefore(to.toUtc()) && end.isAfter(from.toUtc())) return true;
    }
    return false;
  }

  final result = <(DateTime, List<DateTime>)>[];
  for (var i = 0; i <= days; i++) {
    final date = DateTime(localNow.year, localNow.month, localNow.day + i);
    if (off.contains(date)) continue;
    final windows = byDay[date.weekday];
    if (windows == null) continue;
    final starts = <DateTime>{};
    for (final w in windows) {
      for (
        var m = w.startMinute;
        m + minutes <= w.endMinute;
        m += stepMinutes
      ) {
        final start = DateTime.fromMicrosecondsSinceEpoch(
          tz.TZDateTime(
            zone,
            date.year,
            date.month,
            date.day,
            m ~/ 60,
            m % 60,
          ).microsecondsSinceEpoch,
          isUtc: true,
        );
        final end = start.add(Duration(minutes: minutes));
        if (start.isBefore(earliest) || clashes(start, end)) continue;
        starts.add(start);
      }
    }
    if (starts.isNotEmpty) result.add((date, starts.toList()..sort()));
  }
  return result;
}
