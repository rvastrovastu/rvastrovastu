import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/features/festivals/data/repositories/swiss_ephemeris_lunar_calendar_repository.dart';
import 'package:rv_astro_vastu/features/festivals/domain/entities/calendar_observance.dart';
import 'package:rv_astro_vastu/features/festivals/domain/usecases/build_festival_calendar.dart';
import 'package:timezone/data/latest.dart' as tz;

/// Other faiths' festivals against the dates observed in India.
void main() {
  setUpAll(tz.initializeTimeZones);

  Future<Map<ObservanceId, List<DateTime>>> faiths(int year) async {
    final from = DateTime(year);
    final to = DateTime(year, 12, 31);
    final data = await SwissEphemerisLunarCalendarRepository().calculate(
      fromDate: from,
      toDate: to,
      latitude: 28.6139,
      longitude: 77.209,
      timezone: 'Asia/Kolkata',
    );
    final dates = <ObservanceId, List<DateTime>>{};
    for (final o in const BuildFestivalCalendar()(
      data,
      fromDate: from,
      toDate: to,
    )) {
      if (o.id.faith != null) (dates[o.id] ??= []).add(o.date);
    }
    return dates;
  }

  test('Delhi 2026', () async {
    final d = await faiths(2026);
    DateTime? first(ObservanceId id) => d[id]?.first;

    // Islamic dates as announced in India after moon sighting.
    expect(first(ObservanceId.ramadanBegins), DateTime(2026, 2, 19));
    expect(first(ObservanceId.eidUlFitr), DateTime(2026, 3, 21));
    expect(first(ObservanceId.eidUlAdha), DateTime(2026, 5, 28));
    expect(first(ObservanceId.islamicNewYear), DateTime(2026, 6, 17));
    expect(first(ObservanceId.ashura), DateTime(2026, 6, 26));

    expect(first(ObservanceId.ashWednesday), DateTime(2026, 2, 18));
    expect(first(ObservanceId.goodFriday), DateTime(2026, 4, 3));
    expect(first(ObservanceId.easter), DateTime(2026, 4, 5));
    expect(first(ObservanceId.christmas), DateTime(2026, 12, 25));

    expect(first(ObservanceId.mahavirJayanti), DateTime(2026, 3, 31));
    expect(first(ObservanceId.paryushanBegins), DateTime(2026, 9, 8));
    expect(first(ObservanceId.samvatsari), DateTime(2026, 9, 15));

    expect(first(ObservanceId.buddhaPurnima), DateTime(2026, 5, 1));
    expect(first(ObservanceId.guruNanakJayanti), DateTime(2026, 11, 24));
    expect(first(ObservanceId.jamshediNavroz), DateTime(2026, 3, 21));
    expect(first(ObservanceId.parsiNewYear), DateTime(2026, 8, 15));
    expect(first(ObservanceId.khordadSal), DateTime(2026, 8, 20));
  });

  test('Delhi 2025', () async {
    final d = await faiths(2025);
    DateTime? first(ObservanceId id) => d[id]?.first;
    expect(first(ObservanceId.ramadanBegins), DateTime(2025, 3, 2));
    expect(first(ObservanceId.eidUlFitr), DateTime(2025, 3, 31));
    expect(first(ObservanceId.eidUlAdha), DateTime(2025, 6, 7));
    expect(first(ObservanceId.ashura), DateTime(2025, 7, 6));
    expect(first(ObservanceId.miladUnNabi), DateTime(2025, 9, 5));
    expect(first(ObservanceId.easter), DateTime(2025, 4, 20));
    expect(first(ObservanceId.mahavirJayanti), DateTime(2025, 4, 10));
    expect(first(ObservanceId.samvatsari), DateTime(2025, 8, 27));
    expect(
      first(ObservanceId.guruTeghBahadurMartyrdom),
      DateTime(2025, 11, 25),
    );
    expect(d[ObservanceId.guruGobindSinghJayanti], [
      DateTime(2025, 1, 6),
      DateTime(2025, 12, 27),
    ]);
  });

  test('Easter and Parsi New Year rules', () {
    expect(easterSunday(2024), DateTime(2024, 3, 31));
    expect(easterSunday(2027), DateTime(2027, 3, 28));
    expect(parsiNewYear(2023), DateTime(2023, 8, 16));
    expect(parsiNewYear(2028), DateTime(2028, 8, 14));
  });

  test('other faiths are listed but not on Home or reminders', () {
    expect(ObservanceId.eidUlFitr.category, ObservanceCategory.otherFaiths);
    expect(ObservanceId.eidUlFitr.isMajorFestival, isFalse);
    expect(ObservanceId.christmas.hasPujaGuide, isFalse);
    expect(ObservanceId.diwali.hasPujaGuide, isTrue);
  });
}
