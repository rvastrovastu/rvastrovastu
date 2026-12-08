import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/features/festivals/domain/usecases/build_festival_calendar.dart'
    show LunarMonth;
import 'package:rv_astro_vastu/features/festivals/month/hindu_month.dart';
import 'package:rv_astro_vastu/pooja/family/family_date.dart';
import 'package:rv_astro_vastu/pooja/family/family_dates_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('saved tithi dates load with their next day', () async {
    SharedPreferences.setMockInitialValues({
      'family_dates_v1':
          '[{"id":"fd_1","person":"Dadaji","kind":"shraddh","month":"ashvin",'
          '"tithi":15,"updated_at":"2026-12-08T18:27:34.591Z"}]',
    });
    final now = DateTime.now();
    final container = ProviderContainer(
      overrides: [
        familyCalendarDaysProvider.overrideWith(
          (ref) async => [
            HinduDay(
              date: DateTime(now.year, now.month, now.day + 3),
              tithi: 15,
              month: LunarMonth.ashvin,
            ),
          ],
        ),
      ],
    );
    addTearDown(container.dispose);
    final list = await container.read(upcomingFamilyDatesProvider.future);
    expect(list, hasLength(1));
    expect(list.single.entry.person, 'Dadaji');
    expect(list.single.next, DateTime(now.year, now.month, now.day + 3));
  });

  test('a date saved before the first load is kept', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    // Saving straight away, as from Today's "Add a date".
    await container
        .read(familyDatesProvider.notifier)
        .save(
          FamilyDate(
            id: 'fd_2',
            person: 'Nani',
            kind: FamilyDateKind.birthday,
            month: LunarMonth.kartika,
            tithi: 4,
            updatedAt: DateTime(2026, 12, 8),
          ),
        );
    final dates = await container.read(familyDatesProvider.future);
    expect(dates.map((d) => d.person), ['Nani']);
  });
}
