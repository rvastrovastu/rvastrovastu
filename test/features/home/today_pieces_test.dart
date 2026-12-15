import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rv_astro_vastu/features/daily_loop/presentation/daily_loop_providers.dart';
import 'package:rv_astro_vastu/features/daily_loop/presentation/widgets/ritual_tiles.dart';
import 'package:rv_astro_vastu/features/festivals/presentation/providers/festival_calendar_provider.dart';
import 'package:rv_astro_vastu/features/home/presentation/widgets/home_for_you_row.dart';
import 'package:rv_astro_vastu/features/home/presentation/widgets/today_hero.dart';
import 'package:rv_astro_vastu/features/home/presentation/widgets/today_ticker.dart';
import 'package:rv_astro_vastu/l10n/app_localizations.dart';
import 'package:rv_astro_vastu/l10n/app_localizations_en.dart';
import 'package:rv_astro_vastu/pooja/sadhana/sadhana_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _today = DateTime(2026, 12, 15);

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

  testWidgets('For you always offers the year, the week and Vastu', (
    tester,
  ) async {
    await _pump(
      tester,
      const HomeForYouRow(),
      overrides: [
        upcomingAllFestivalsProvider.overrideWith((ref) async => null),
      ],
    );

    expect(find.text('VARSHPHAL'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect(find.textContaining('VASTU'), findsOneWidget);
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
}
