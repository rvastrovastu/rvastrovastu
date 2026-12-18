import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rv_astro_vastu/features/birth_profile/data/models/birth_profile_model.dart';
import 'package:rv_astro_vastu/features/birth_profile/domain/entities/birth_location.dart';
import 'package:rv_astro_vastu/features/birth_profile/presentation/providers/birth_profile_provider.dart';
import 'package:rv_astro_vastu/features/horoscope/presentation/providers/week_ahead_provider.dart';
import 'package:rv_astro_vastu/features/daily_loop/presentation/daily_loop_providers.dart';
import 'package:rv_astro_vastu/features/daily_loop/presentation/widgets/ritual_tiles.dart';
import 'package:rv_astro_vastu/features/festivals/presentation/providers/festival_calendar_provider.dart';
import 'package:rv_astro_vastu/features/home/presentation/widgets/home_for_you_row.dart';
import 'package:rv_astro_vastu/features/home/presentation/widgets/today_hero.dart';
import 'package:rv_astro_vastu/features/home/presentation/widgets/today_listen.dart';
import 'package:rv_astro_vastu/features/home/presentation/widgets/today_ticker.dart';
import 'package:rv_astro_vastu/features/your_day/domain/day_strength.dart';
import 'package:rv_astro_vastu/l10n/app_localizations.dart';
import 'package:rv_astro_vastu/l10n/app_localizations_en.dart';
import 'package:rv_astro_vastu/pooja/sadhana/sadhana_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _today = DateTime(2026, 12, 15);

class _NoProfile extends BirthProfileNotifier {
  @override
  BirthProfileModel? build() => null;
}

class _Profile extends BirthProfileNotifier {
  @override
  BirthProfileModel? build() => BirthProfileModel(
    id: 'p1',
    name: 'Priya',
    gender: 'female',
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
}

/// Records what it was asked to say; finishes when [finish] is called.
class _FakeSpeaker implements DaySpeaker {
  final bool hasVoice;
  final said = <(String, String)>[];
  Completer<void>? _done;
  var stopped = 0;

  _FakeSpeaker({this.hasVoice = true});

  @override
  Future<bool> speak(String text, String language) async {
    if (!hasVoice) return false;
    said.add((text, language));
    await (_done = Completer<void>()).future;
    return true;
  }

  @override
  Future<void> stop() async {
    stopped++;
    finish();
  }

  void finish() {
    final done = _done;
    if (done != null && !done.isCompleted) done.complete();
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  List<Override> overrides = const [],
}) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [loopTodayProvider.overrideWithValue(_today), ...overrides],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en')],
        home: Scaffold(
          body: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the Rahu Kaal pill counts down, then shows when it ends', () {
    final l10n = AppLocalizationsEn();
    final day = DateTime(2026, 12, 15);
    DateTime at(int h, int m) => DateTime(2026, 12, 15, h, m);
    const range = '02:30 PM – 04:00 PM';

    expect(rahuPill(l10n, range, day, at(12, 48)), 'Rahu Kaal in 1h 42m');
    expect(rahuPill(l10n, range, day, at(14, 10)), 'Rahu Kaal in 20m');
    expect(
      rahuPill(l10n, range, day, at(15, 0)),
      'Rahu Kaal now · until 04:00 PM',
    );
    expect(rahuPill(l10n, range, day, at(16, 30)), isNull);
    expect(rahuPill(l10n, '—', day, at(9, 0)), isNull);
  });

  group('ritualStreak', () {
    test('counts remedy days and practice days together', () {
      final log = SadhanaLog({
        SadhanaLog.keyOf(_today): {SadhanaItem.diya},
        SadhanaLog.keyOf(_today.subtract(const Duration(days: 2))): {
          SadhanaItem.japa,
        },
      });
      final remedy = {
        SadhanaLog.keyOf(_today.subtract(const Duration(days: 1))),
      };

      expect(ritualStreak(log, remedy, _today), 3);
      expect(ritualStreak(log, const {}, _today), 2); // one gap allowed
      expect(ritualStreak(const SadhanaLog({}), const {}, _today), 0);
    });
  });

  testWidgets('tapping the diya tile marks it lit for today', (tester) async {
    await _pump(tester, const RitualTiles());

    expect(find.text('Diya'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsNothing);

    await tester.tap(find.text('Diya'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('sadhana_log_v1'), contains('diya'));
  });

  testWidgets('For you always offers the week and Vastu', (tester) async {
    await _pump(
      tester,
      const HomeForYouRow(),
      overrides: [
        birthProfileProvider.overrideWith(_NoProfile.new),
        upcomingAllFestivalsProvider.overrideWith((ref) async => null),
      ],
    );

    expect(find.text('NEXT 7 DAYS'), findsOneWidget);
    expect(find.text('VARSHPHAL'), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect(find.textContaining('VASTU'), findsOneWidget);
  });

  testWidgets('Varshphal shows the birthday year running now', (tester) async {
    await _pump(
      tester,
      const HomeForYouRow(),
      overrides: [
        birthProfileProvider.overrideWith(_Profile.new),
        festivalTodayProvider.overrideWithValue(_today),
        upcomingAllFestivalsProvider.overrideWith((ref) async => null),
        familyDaysProvider.overrideWith((ref) async => const []),
        weekAheadProvider(7).overrideWith((ref) async => const []),
      ],
    );

    expect(find.text('VARSHPHAL'), findsOneWidget);
    // Born on 14 May: on 15 Dec 2026 the year is May 2026 to May 2027.
    expect(find.text('2026–27'), findsOneWidget);
  });

  testWidgets('the strip shows its items and holds still on reduce motion', (
    tester,
  ) async {
    await _pump(
      tester,
      const TickerStrip(
        items: [
          (label: 'Tithi', value: 'Shukla Panchami', color: Colors.amber),
          (label: 'Rahu Kaal', value: '1:30 – 3:00', color: Colors.red),
        ],
      ),
    );

    expect(find.textContaining('Shukla Panchami'), findsWidgets);
    final before = tester.getTopLeft(
      find.textContaining('Shukla Panchami').first,
    );
    await tester.pump(const Duration(seconds: 2));
    expect(
      tester.getTopLeft(find.textContaining('Shukla Panchami').first),
      before,
    );
  });

  test('times are read without leading zeros', () {
    expect(spokenRange('02:30 PM – 04:00 PM'), '2:30 PM - 4:00 PM');
    expect(spokenRange('11:59 AM – 12:42 PM'), '11:59 AM - 12:42 PM');
  });

  test('each app language gets its own voice', () {
    expect(speechLanguageFor('hi'), 'hi-IN');
    expect(speechLanguageFor('ta'), 'ta-IN');
    expect(speechLanguageFor('en'), 'en-IN');
    expect(speechLanguageFor('es'), 'es-ES');
  });

  testWidgets('Listen reads the day aloud, and Stop stops it', (tester) async {
    final speaker = _FakeSpeaker();
    await _pump(
      tester,
      ListenButton(script: () => 'Good Morning, Priya. Krishna Trayodashi'),
      overrides: [daySpeakerProvider.overrideWithValue(speaker)],
    );

    expect(find.text('Listen · 30 sec'), findsOneWidget);
    await tester.tap(find.text('Listen · 30 sec'));
    await tester.pump();

    expect(speaker.said, [
      ('Good Morning, Priya. Krishna Trayodashi', 'en-IN'),
    ]);
    expect(find.text('Stop'), findsOneWidget);

    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    expect(speaker.stopped, 1);
    expect(find.text('Listen · 30 sec'), findsOneWidget);
  });

  testWidgets('Listen says so when the phone has no voice for the language', (
    tester,
  ) async {
    await _pump(
      tester,
      ListenButton(script: () => 'Hello'),
      overrides: [
        daySpeakerProvider.overrideWithValue(_FakeSpeaker(hasVoice: false)),
      ],
    );

    await tester.tap(find.text('Listen · 30 sec'));
    await tester.pumpAndSettle();

    expect(find.textContaining('no voice for this language'), findsOneWidget);
    expect(find.text('Listen · 30 sec'), findsOneWidget);
  });

  group('day score', () {
    DayStrength day(int taraIndex, int house) => DayStrength(
      birthNakshatra: 0,
      natalMoonSign: 0,
      transitNakshatra: taraIndex,
      transitMoonSign: house - 1,
    );

    test('always 1 to 10 and in step with the verdict', () {
      for (var tara = 0; tara < 9; tara++) {
        for (var house = 1; house <= 12; house++) {
          final d = day(tara, house);
          final range = switch (d.verdict) {
            DayVerdict.good => (7, 10),
            DayVerdict.mixed => (4, 7),
            DayVerdict.caution => (1, 5),
          };
          expect(
            d.score,
            inInclusiveRange(range.$1, range.$2),
            reason: '${d.tara} in house $house',
          );
        }
      }
    });

    test('the best and worst days', () {
      // Parama Mitra Tara with the Moon in the 11th: the best there is.
      expect(day(8, 11).score, 10);
      // Vadha Tara on Chandrashtama: the hardest.
      expect(day(6, 8).score, 1);
    });

    test('what the day is good for follows the Moon house', () {
      final l10n = AppLocalizationsEn();
      expect(
        l10n.todayGoodFor(day(1, 3).goodForKey),
        'Good for calls and short trips',
      );
      expect(l10n.todayGoodFor(day(1, 10).goodForKey), 'Good for work');
      expect(l10n.todayScore(7), 'Day 7/10');
    });
  });
}
