import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/features/festivals/data/repositories/swiss_ephemeris_lunar_calendar_repository.dart';
import 'package:rv_astro_vastu/features/festivals/domain/entities/calendar_observance.dart';
import 'package:rv_astro_vastu/features/festivals/domain/entities/indian_region.dart';
import 'package:rv_astro_vastu/features/festivals/domain/usecases/build_festival_calendar.dart';
import 'package:timezone/data/latest.dart' as tz;

/// Regional festival dates against published 2026 dates (state holiday
/// lists, Drik Panchang and the festivals' own organisers).
void main() {
  setUpAll(tz.initializeTimeZones);

  Future<Map<ObservanceId, DateTime>> regional(
    int year, {
    required double latitude,
    required double longitude,
  }) async {
    final from = DateTime(year);
    final to = DateTime(year, 12, 31);
    final data = await SwissEphemerisLunarCalendarRepository().calculate(
      fromDate: from,
      toDate: to,
      latitude: latitude,
      longitude: longitude,
      timezone: 'Asia/Kolkata',
    );
    final observances = const BuildFestivalCalendar()(
      data,
      fromDate: from,
      toDate: to,
    );
    final dates = <ObservanceId, DateTime>{};
    for (final o in observances) {
      if (o.id.isRegional) dates.putIfAbsent(o.id, () => o.date);
    }
    return dates;
  }

  test('every regional festival has states and a date in 2026', () async {
    final dates = await regional(2026, latitude: 28.6139, longitude: 77.209);
    for (final id in ObservanceId.values.where((id) => id.isRegional)) {
      expect(id.regions, isNotEmpty, reason: id.name);
      expect(dates, contains(id), reason: id.name);
    }
  });

  test('Delhi 2026 regional dates', () async {
    final d = await regional(2026, latitude: 28.6139, longitude: 77.209);
    expect(d[ObservanceId.lohri], DateTime(2026, 1, 13));
    expect(d[ObservanceId.uttarayan], DateTime(2026, 1, 14));
    expect(d[ObservanceId.maghBihu], DateTime(2026, 1, 14));
    expect(d[ObservanceId.dolJatra], DateTime(2026, 3, 3));
    expect(d[ObservanceId.phoolDei], DateTime(2026, 3, 15));
    expect(d[ObservanceId.gangaur], DateTime(2026, 3, 21));
    expect(d[ObservanceId.baisakhi], DateTime(2026, 4, 14));
    expect(d[ObservanceId.bohagBihu], DateTime(2026, 4, 14));
    expect(d[ObservanceId.pohelaBoishakh], DateTime(2026, 4, 15));
    expect(d[ObservanceId.buddhaPurnima], DateTime(2026, 5, 1));
    expect(d[ObservanceId.jamaiSasthi], DateTime(2026, 6, 20));
    expect(d[ObservanceId.rathYatra], DateTime(2026, 7, 16));
    expect(d[ObservanceId.kharchiPuja], DateTime(2026, 7, 21));
    expect(d[ObservanceId.hariyaliTeej], DateTime(2026, 8, 15));
    expect(d[ObservanceId.pola], DateTime(2026, 9, 11));
    expect(d[ObservanceId.hartalikaTeej], DateTime(2026, 9, 14));
    expect(d[ObservanceId.nuakhai], DateTime(2026, 9, 16));
    expect(d[ObservanceId.karmaPuja], DateTime(2026, 9, 22));
    expect(d[ObservanceId.jitiya], DateTime(2026, 10, 3));
    expect(d[ObservanceId.mahalaya], DateTime(2026, 10, 10));
    expect(d[ObservanceId.durgaPuja], DateTime(2026, 10, 19));
    expect(d[ObservanceId.kojagariLakshmiPuja], DateTime(2026, 10, 25));
    expect(d[ObservanceId.kaliPuja], DateTime(2026, 11, 8));
    expect(d[ObservanceId.gujaratiNewYear], DateTime(2026, 11, 10));
    expect(d[ObservanceId.chhathPuja], DateTime(2026, 11, 15));
    expect(d[ObservanceId.guruNanakJayanti], DateTime(2026, 11, 24));
    expect(d[ObservanceId.hornbillFestival], DateTime(2026, 12, 1));
  });

  test('Kolkata keeps Jitiya on the Ashtami day', () async {
    final d = await regional(2026, latitude: 22.5726, longitude: 88.3639);
    expect(d[ObservanceId.jitiya], DateTime(2026, 10, 3));
    expect(d[ObservanceId.pohelaBoishakh], DateTime(2026, 4, 15));
  });

  test('Chennai and Kerala 2026 solar-month festivals', () async {
    final d = await regional(2026, latitude: 13.0827, longitude: 80.2707);
    expect(d[ObservanceId.pongal], DateTime(2026, 1, 15));
    expect(d[ObservanceId.thaiPusam], DateTime(2026, 2, 1));
    expect(d[ObservanceId.puthandu], DateTime(2026, 4, 14));
    expect(d[ObservanceId.vishu], DateTime(2026, 4, 15));
    expect(d[ObservanceId.onam], DateTime(2026, 8, 26));
    expect(d[ObservanceId.karthigaiDeepam], DateTime(2026, 11, 24));
    expect(d[ObservanceId.vaikunthaEkadashi], DateTime(2026, 12, 20));
  });

  test('Onam and Pongal in other years', () async {
    final y2025 = await regional(2025, latitude: 8.5241, longitude: 76.9366);
    expect(y2025[ObservanceId.onam], DateTime(2025, 9, 5));
    expect(y2025[ObservanceId.pongal], DateTime(2025, 1, 14));
    expect(y2025[ObservanceId.vishu], DateTime(2025, 4, 14));
    expect(y2025[ObservanceId.thaiPusam], DateTime(2025, 2, 11));
    expect(y2025[ObservanceId.karthigaiDeepam], DateTime(2025, 12, 3));

    // Thiruvonam comes twice in Chingam 2024; the second is Onam.
    final y2024 = await regional(2024, latitude: 8.5241, longitude: 76.9366);
    expect(y2024[ObservanceId.onam], DateTime(2024, 9, 15));
  });

  test('states filter regional festivals only', () {
    expect(ObservanceId.diwali.shownIn(IndianRegion.kerala), isTrue);
    expect(ObservanceId.onam.shownIn(IndianRegion.kerala), isTrue);
    expect(ObservanceId.onam.shownIn(IndianRegion.punjab), isFalse);
    expect(ObservanceId.onam.shownIn(null), isTrue);
    expect(ObservanceId.onam.category, ObservanceCategory.regional);
    expect(ObservanceId.onam.isMajorFestival, isTrue);
  });
}
