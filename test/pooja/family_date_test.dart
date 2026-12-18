import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/features/festivals/domain/usecases/build_festival_calendar.dart'
    show LunarMonth;
import 'package:rv_astro_vastu/features/festivals/month/hindu_month.dart';
import 'package:rv_astro_vastu/pooja/family/family_date.dart';
import 'package:rv_astro_vastu/pooja/sadhana/sadhana_providers.dart';

/// Consecutive days from [start], each with the given sunrise tithi, in
/// [month].
List<HinduDay> days(
  DateTime start,
  List<int> tithis, {
  LunarMonth month = LunarMonth.pausha,
  bool adhik = false,
}) => [
  for (final (i, t) in tithis.indexed)
    HinduDay(
      date: DateTime(start.year, start.month, start.day + i),
      tithi: t,
      month: month,
      adhik: adhik,
    ),
];

FamilyDate tithiDate(LunarMonth month, int tithi) => FamilyDate(
  id: 'x',
  person: 'Dadaji',
  kind: FamilyDateKind.shraddh,
  month: month,
  tithi: tithi,
  updatedAt: DateTime(2026),
);

void main() {
  final today = DateTime(2026, 12, 8);

  group('nextFamilyDate by tithi', () {
    test('finds the day the tithi holds at sunrise', () {
      final cal = days(today, [8, 9, 10, 11, 12]);
      expect(
        nextFamilyDate(tithiDate(LunarMonth.pausha, 11), today, cal),
        DateTime(2026, 12, 11),
      );
    });

    test('ignores other months and adhik months', () {
      final cal = [
        ...days(today, [11], month: LunarMonth.margashirsha),
        ...days(DateTime(2026, 12, 9), [11], adhik: true),
        ...days(DateTime(2026, 12, 10), [11]),
      ];
      expect(
        nextFamilyDate(tithiDate(LunarMonth.pausha, 11), today, cal),
        DateTime(2026, 12, 10),
      );
    });

    test('a kshaya tithi falls on the day it runs in', () {
      // Sunrise tithis 9, 10, 12: tithi 11 never holds a sunrise.
      final cal = days(today, [9, 10, 12, 13]);
      expect(
        nextFamilyDate(tithiDate(LunarMonth.pausha, 11), today, cal),
        DateTime(2026, 12, 9),
      );
    });

    test('null when the calendar does not reach it', () {
      final cal = days(today, [1, 2, 3]);
      expect(
        nextFamilyDate(tithiDate(LunarMonth.pausha, 20), today, cal),
        isNull,
      );
    });
  });

  group('nextFamilyDate by date', () {
    test('repeats every year', () {
      final d = FamilyDate(
        id: 'a',
        person: 'Rahul',
        kind: FamilyDateKind.anniversary,
        date: DateTime(2015, 2, 3),
        updatedAt: DateTime(2026),
      );
      expect(nextFamilyDate(d, today, const []), DateTime(2027, 2, 3));
    });

    test('a past samskara has no next date', () {
      final d = FamilyDate(
        id: 'b',
        person: 'Aarav',
        kind: FamilyDateKind.samskara,
        date: DateTime(2025, 5, 1),
        updatedAt: DateTime(2026),
      );
      expect(nextFamilyDate(d, today, const []), isNull);
    });
  });

  test('json round trip', () {
    final d = tithiDate(LunarMonth.ashvin, 29);
    final back = FamilyDate.fromJson(d.toJson())!;
    expect(back.month, LunarMonth.ashvin);
    expect(back.tithi, 29);
    expect(back.kind, FamilyDateKind.shraddh);
  });

  group('sadhana streak', () {
    SadhanaLog log(List<int> daysAgo) => SadhanaLog({
      for (final n in daysAgo)
        SadhanaLog.keyOf(today.subtract(Duration(days: n))): {SadhanaItem.diya},
    });

    test('counts days in a row', () {
      expect(log([0, 1, 2, 3]).streak(today), 4);
    });

    test('today not done yet still shows yesterday\'s streak', () {
      expect(log([1, 2]).streak(today), 2);
    });

    test('one missed day a week is forgiven', () {
      expect(log([0, 1, 3, 4]).streak(today), 4);
    });

    test('two missed days within a week end the streak', () {
      expect(log([0, 2, 4, 5]).streak(today), 2);
    });
  });
}
