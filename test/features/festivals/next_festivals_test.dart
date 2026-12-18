import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/features/festivals/domain/entities/calendar_observance.dart';
import 'package:rv_astro_vastu/features/festivals/domain/entities/indian_region.dart';
import 'package:rv_astro_vastu/features/festivals/presentation/providers/festival_calendar_provider.dart';

void main() {
  CalendarObservance on(int month, int day, ObservanceId id) =>
      CalendarObservance(date: DateTime(2027, month, day), id: id);

  final calendar = FestivalCalendar(
    place: const FestivalPlace(
      latitude: 28.6,
      longitude: 77.2,
      timezone: 'Asia/Kolkata',
    ),
    from: DateTime(2027, 1, 1),
    to: DateTime(2027, 3, 1),
    observances: [
      on(1, 10, ObservanceId.ekadashi),
      on(1, 13, ObservanceId.lohri),
      on(1, 14, ObservanceId.pongal),
      on(1, 14, ObservanceId.uttarayan),
      on(1, 14, ObservanceId.makarSankranti),
      on(1, 20, ObservanceId.vasantPanchami),
    ],
  );

  test('skips vrats and shows the nearest festival day', () {
    final next = calendar.nextFestivals(DateTime(2027, 1, 1), null);
    expect(next.map((o) => o.id), [ObservanceId.lohri]);
  });

  test('lists every festival on the same day, all-India first', () {
    final next = calendar.nextFestivals(DateTime(2027, 1, 14), null);
    expect(next.first.id, ObservanceId.makarSankranti);
    expect(next.map((o) => o.id).toSet(), {
      ObservanceId.makarSankranti,
      ObservanceId.pongal,
      ObservanceId.uttarayan,
    });
  });

  test('a chosen state hides other states festivals', () {
    final punjab = calendar.nextFestivals(
      DateTime(2027, 1, 1),
      IndianRegion.punjab,
    );
    expect(punjab.map((o) => o.id), [ObservanceId.lohri]);

    final tamilNadu = calendar.nextFestivals(
      DateTime(2027, 1, 1),
      IndianRegion.tamilNadu,
    );
    expect(tamilNadu.map((o) => o.id), [
      ObservanceId.makarSankranti,
      ObservanceId.pongal,
    ]);
  });
}
