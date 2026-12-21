import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/core/svg_lite/svg_lite.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rv_astro_vastu/features/angan/data/angan_repository.dart';
import 'package:rv_astro_vastu/features/angan/domain/angan.dart';
import 'package:rv_astro_vastu/features/angan/presentation/angan_card.dart';
import 'package:rv_astro_vastu/features/angan/presentation/angan_page.dart';
import 'package:rv_astro_vastu/features/angan/presentation/angan_providers.dart';
import 'package:rv_astro_vastu/features/daily_loop/presentation/daily_loop_providers.dart';
import 'package:rv_astro_vastu/features/games/presentation/tara_path_providers.dart';
import 'package:rv_astro_vastu/l10n/app_localizations.dart';
import 'package:rv_astro_vastu/pooja/sadhana/sadhana_providers.dart';

class _MemoryRepository extends AnganRepository {
  AnganState saved;
  _MemoryRepository([this.saved = const AnganState()]);

  @override
  Future<AnganState> load() async => saved;

  @override
  Future<void> save(AnganState state) async => saved = state;
}

void main() {
  final day = DateTime(2026, 12, 21);

  Future<(ProviderContainer, _MemoryRepository)> pump(
    WidgetTester tester, [
    AnganState start = const AnganState(),
  ]) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = _MemoryRepository(start);
    final container = ProviderContainer(
      overrides: [
        loopTodayProvider.overrideWithValue(day),
        anganRepositoryProvider.overrideWithValue(repo),
        anganSkyProvider.overrideWith((ref, d) async => const AnganSky(5, 3)),
        anganMorningProvider.overrideWithValue(false),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: [Locale('en')],
          home: AnganPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    return (container, repo);
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
  }

  testWidgets('planting: plant, home, focus and name', (tester) async {
    final (container, repo) = await pump(tester);
    expect(find.text('Choose your plant'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('anganPlant-bilva')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('anganSetupNext')));
    await settle(tester);

    expect(find.text('Where is your home?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('anganHome-balcony')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('anganSetupNext')));
    await tester.tap(find.byKey(const ValueKey('anganSetupNext')));
    await settle(tester);

    // Nothing picked yet: can't go on.
    final next = tester.widget<FilledButton>(
      find.byKey(const ValueKey('anganSetupNext')),
    );
    expect(next.onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('anganFocus-career')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('anganSetupNext')));
    await settle(tester);

    await tester.enterText(find.byKey(const ValueKey('anganName')), 'Shiv');
    await tester.tap(find.byKey(const ValueKey('anganSetupNext')));
    await settle(tester);

    final s = container.read(anganProvider).value!;
    expect(s.setup, isTrue);
    expect(s.plant, 'bilva');
    expect(s.home, 'balcony');
    expect(s.focus, ['career']);
    expect(s.name, 'Shiv');
    expect(repo.saved.setup, isTrue);
    // First time in: the guide opens, and closes with Got it.
    expect(find.byKey(const ValueKey('anganHowSheet')), findsOneWidget);
    expect(find.text('What if I miss a day?'), findsOneWidget);
    await tester.tap(find.text('What if I miss a day?'));
    await settle(tester);
    expect(find.textContaining('Nothing is lost.'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('anganHowDone')));
    await tester.tap(find.byKey(const ValueKey('anganHowDone')));
    await settle(tester);
    expect(find.byKey(const ValueKey('anganHowSheet')), findsNothing);
    expect(find.text("Today's three acts"), findsOneWidget);

    // And it is always one tap away.
    await tester.tap(find.byKey(const ValueKey('anganHelp')));
    await settle(tester);
    expect(find.byKey(const ValueKey('anganHowSheet')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the three acts make a Purna day and open the prasad box', (
    tester,
  ) async {
    final (container, repo) = await pump(
      tester,
      const AnganState(setup: true, plant: 'tulsi', focus: ['family']),
    );
    AnganState state() => container.read(anganProvider).value!;

    // 1. Read today's line and water the plant.
    await tester.tap(find.byKey(const ValueKey('anganActRead')));
    await settle(tester);
    expect(find.byKey(const ValueKey('anganLineText')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('anganWater')));
    await settle(tester);
    expect(state().did(day, AnganAct.read), isTrue);
    expect(state().sadhana, 1);
    // The act shows on the scene itself, which stays in view.
    expect(find.byKey(const ValueKey('anganSceneCaption')), findsOneWidget);
    expect(find.byKey(const ValueKey('anganScene')), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));

    // 2. Press and hold to light the diya; the ritual tile's diya is lit too.
    ScaffoldMessenger.of(
      tester.element(find.byType(AnganPage)),
    ).removeCurrentSnackBar();
    await tester.pump();
    final hold = find.byKey(const ValueKey('anganHoldDiya'));
    await tester.ensureVisible(hold);
    final gesture = await tester.startGesture(tester.getCenter(hold));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 700));
    await gesture.up();
    await settle(tester);
    expect(state().did(day, AnganAct.diya), isTrue);
    expect(
      container.read(sadhanaProvider).value!.on(day),
      contains(SadhanaItem.diya),
    );

    // 3. Tara Path solved elsewhere counts too.
    await container.read(taraPlaysProvider.future);
    await container.read(taraPlaysProvider.notifier).record(42, 0);
    await settle(tester);
    expect(state().purnaOn(day), isTrue);
    expect(state().purna, 1);

    // The prasad box opens once.
    final open = find.byKey(const ValueKey('anganOpenPrasad'));
    await tester.ensureVisible(open);
    await tester.tap(open);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('anganPrasadBox')));
    await settle(tester);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const ValueKey('anganLovely')), findsOneWidget);
    expect(state().did(day, AnganAct.prasad), isTrue);
    expect(repo.saved.did(day, AnganAct.prasad), isTrue);
    // The day's acts are done: the box offers a way straight home.
    expect(find.byKey(const ValueKey('anganPrasadHome')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('anganLovely')));
    await settle(tester);
    expect(find.byKey(const ValueKey('anganOpenPrasad')), findsNothing);
    expect(find.text('All three done today. See you tomorrow!'), findsOneWidget);
    expect(find.byKey(const ValueKey('anganBackHome')), findsOneWidget);
    // Let the watering and the scene's message finish.
    await tester.pump(const Duration(seconds: 6));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the scene stays pinned while the page scrolls', (tester) async {
    await pump(
      tester,
      const AnganState(setup: true, plant: 'tulsi', focus: ['family']),
    );
    final scene = find.byKey(const ValueKey('anganScene'));
    final before = tester.getRect(find.byType(SvgLiteView).first);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await settle(tester);
    expect(scene, findsOneWidget);
    final after = tester.getRect(find.byType(SvgLiteView).first);
    // Still on screen (cropped from the top), never scrolled away.
    expect(after.bottom, greaterThan(150));
    expect(after.bottom, lessThanOrEqualTo(before.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('back after time away: the plant rested and a gift waits', (
    tester,
  ) async {
    final (container, _) = await pump(
      tester,
      AnganState(
        setup: true,
        days: {anganDayKey(DateTime(2026, 12, 15)): AnganAct.allThree},
      ),
    );
    expect(find.textContaining('rested while you were away'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('anganWelcomeGift')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('anganPrasadBox')));
    await settle(tester);
    await tester.pump(const Duration(milliseconds: 600));
    final s = container.read(anganProvider).value!;
    expect(s.welcomeDay, anganDayKey(day));
    expect(s.decor.length + s.visitors.length, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Today card: tagline, act beads and Play now', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final key = anganDayKey(day);
    final repo = _MemoryRepository(
      AnganState(
        setup: true,
        plant: 'tulsi',
        home: 'house',
        days: {key: AnganAct.read},
      ),
    );
    final container = ProviderContainer(
      overrides: [
        loopTodayProvider.overrideWithValue(day),
        anganRepositoryProvider.overrideWithValue(repo),
        anganSkyProvider.overrideWith((ref, d) async => const AnganSky(5, 3)),
        anganMorningProvider.overrideWithValue(true),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: [Locale('en')],
          home: Scaffold(body: SingleChildScrollView(child: AnganCard())),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('3 small acts. 1 big surprise 🎁'), findsOneWidget);
    expect(find.text('Play now'), findsOneWidget);
    // The read act is done (green tick); the other two wait.
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);
    expect(find.byIcon(Icons.auto_awesome_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
