import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/features/birth_profile/data/models/birth_profile_model.dart';
import 'package:rv_astro_vastu/features/birth_profile/domain/entities/birth_location.dart';
import 'package:rv_astro_vastu/features/birth_profile/presentation/providers/birth_profile_provider.dart';
import 'package:rv_astro_vastu/features/daily_loop/presentation/daily_loop_providers.dart';
import 'package:rv_astro_vastu/features/dasha/domain/entities/dasha_period.dart';
import 'package:rv_astro_vastu/features/dasha/domain/usecases/next_dasha_change.dart';
import 'package:rv_astro_vastu/features/festivals/domain/entities/calendar_observance.dart';
import 'package:rv_astro_vastu/features/festivals/presentation/providers/festival_calendar_provider.dart';
import 'package:rv_astro_vastu/features/home/presentation/widgets/home_for_you_row.dart';
import 'package:rv_astro_vastu/features/horoscope/domain/entities/daily_horoscope.dart';
import 'package:rv_astro_vastu/features/horoscope/presentation/providers/daily_horoscope_provider.dart';
import 'package:rv_astro_vastu/features/horoscope/presentation/providers/week_ahead_provider.dart';
import 'package:rv_astro_vastu/features/horoscope/presentation/widgets/life_area_tiles.dart';
import 'package:rv_astro_vastu/features/your_day/domain/day_strength.dart';
import 'package:rv_astro_vastu/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _me = BirthProfileModel(
  id: 'p1',
  name: 'Priya',
  gender: 'f',
  relationship: 'Self',
  dateOfBirth: DateTime(1990, 5, 14),
  birthTime: '06:30',
  location: const BirthLocation(
    city: 'Dallas',
    latitude: 32.78,
    longitude: -96.8,
    timezone: 'America/Chicago',
  ),
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

class _Profile extends BirthProfileNotifier {
  @override
  BirthProfileModel? build() => _me;
}

DayStrength st(int n, int sign) => DayStrength(
  birthNakshatra: 0,
  natalMoonSign: 0,
  transitNakshatra: n,
  transitMoonSign: sign,
);
DailyHoroscope h(DateTime d, DayStrength s) => DailyHoroscope(
  date: d,
  strength: s,
  mahadasha: 'Saturn',
  antardasha: 'Mercury',
  areas: const [
    AreaReading(
      area: HoroscopeArea.career,
      outlook: Outlook.good,
      chandraHouse: 3,
    ),
    AreaReading(
      area: HoroscopeArea.money,
      outlook: Outlook.steady,
      chandraHouse: 2,
    ),
    AreaReading(
      area: HoroscopeArea.love,
      outlook: Outlook.careful,
      chandraHouse: 4,
    ),
  ],
);

/// Every For you card and both life-area cards fit a 360px phone in all
/// 11 languages, swiped through to the last card.
void main() {
  for (final lang in [
    'en',
    'hi',
    'mr',
    'gu',
    'bn',
    'ta',
    'te',
    'kn',
    'ml',
    'pa',
    'es',
  ]) {
    testWidgets('cards fit in $lang', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360 * 3, 900 * 3);
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      final today = DateTime(2026, 12, 15);
      final week = [
        for (var i = 0; i < 7; i++)
          h(today.add(Duration(days: i)), st(i, i + 2)),
      ];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            birthProfileProvider.overrideWith(_Profile.new),
            festivalTodayProvider.overrideWithValue(today),
            loopTodayProvider.overrideWithValue(today),
            upcomingAllFestivalsProvider.overrideWith(
              (ref) async => FestivalCalendar(
                place: const FestivalPlace(
                  latitude: 0,
                  longitude: 0,
                  timezone: 'UTC',
                ),
                from: today,
                to: today.add(const Duration(days: 60)),
                observances: [
                  CalendarObservance(
                    date: DateTime(2027, 1, 14),
                    id: ObservanceId.makarSankranti,
                  ),
                ],
              ),
            ),
            familyDaysProvider.overrideWith(
              (ref) async => [
                FamilyDay(
                  profile: _me,
                  strength: st(1, 10),
                  nextChange: DashaChange(
                    planet: DashaPlanet.venus,
                    date: DateTime(2026, 12, 24),
                    isMahadasha: true,
                  ),
                ),
              ],
            ),
            weekAheadProvider(7).overrideWith((ref) async => week),
            dailyHoroscopeProvider.overrideWith((ref) async => week.first),
          ],
          child: MaterialApp(
            locale: Locale(lang),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HomeForYouRow(),
                    SizedBox(height: 20),
                    LifeAreaTiles(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(ListView), const Offset(-280, 0));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'after swipe $i');
      }
    });
  }
}
