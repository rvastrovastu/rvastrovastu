import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rv_astro_vastu/features/daily_loop/presentation/daily_loop_providers.dart';
import 'package:rv_astro_vastu/features/games/domain/tara_path.dart';
import 'package:rv_astro_vastu/features/games/presentation/tara_path_page.dart';
import 'package:rv_astro_vastu/features/games/presentation/tara_path_providers.dart';
import 'package:rv_astro_vastu/l10n/app_localizations.dart';

void main() {
  final day = DateTime(2026, 12, 21); // A Monday: 6 by 6.

  Future<ProviderContainer> pump(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [loopTodayProvider.overrideWithValue(day)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: [Locale('en')],
          home: TaraPathPage(),
        ),
      ),
    );
    await tester.pump();
    return container;
  }

  Offset cellCenter(WidgetTester tester, TaraPuzzle p, int cell) {
    final box = tester.getRect(find.byKey(const ValueKey('taraBoard')));
    final step = box.width / p.size;
    return box.topLeft +
        Offset((cell % p.size + 0.5) * step, (cell ~/ p.size + 0.5) * step);
  }

  testWidgets('tapping the solution solves today and saves the streak', (
    tester,
  ) async {
    final container = await pump(tester);
    final p = TaraPuzzle.forDay(day);

    // Starting anywhere but 1 says so.
    await tester.tapAt(cellCenter(tester, p, p.solution[1]));
    await tester.pump();
    expect(find.text('Start on nakshatra 1.'), findsOneWidget);

    for (final cell in p.solution) {
      await tester.tapAt(cellCenter(tester, p, cell));
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byKey(const ValueKey('taraResult')), findsOneWidget);
    expect(find.text('Path complete'), findsOneWidget);
    expect(container.read(taraTodayPlayProvider), isNotNull);
    expect(container.read(taraStreakProvider), 1);

    // Practice puzzles don't touch today's result.
    await tester.ensureVisible(find.byKey(const ValueKey('taraPractice')));
    await tester.tap(find.byKey(const ValueKey('taraPractice')));
    await tester.pump();
    expect(find.byKey(const ValueKey('taraResult')), findsNothing);
    expect(container.read(taraStreakProvider), 1);
  });

  testWidgets('a hint adds 10 seconds and draws the first step', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('taraHint')));
    await tester.pump();
    expect(
      find.text('The line is right up to its end. +10 seconds.'),
      findsOneWidget,
    );
    expect(find.textContaining('0:10'), findsOneWidget);
  });

  testWidgets('drawing on a phone-sized screen never scrolls the page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 700 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await pump(tester);
    final p = TaraPuzzle.forDay(day);
    final scroll = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    expect(scroll.pixels, 0);

    // One continuous drag through the whole path, in small steps.
    final gesture = await tester.startGesture(
      cellCenter(tester, p, p.solution.first),
    );
    for (var i = 1; i < p.solution.length; i++) {
      final from = cellCenter(tester, p, p.solution[i - 1]);
      final to = cellCenter(tester, p, p.solution[i]);
      for (var k = 1; k <= 4; k++) {
        await gesture.moveTo(Offset.lerp(from, to, k / 4)!);
        await tester.pump();
        expect(scroll.pixels, 0, reason: 'page scrolled at step $i');
      }
    }
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 100));

    expect(scroll.pixels, 0);
    expect(find.byKey(const ValueKey('taraResult')), findsOneWidget);
  });
}
