import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:rv_astro_vastu/features/angan/domain/angan.dart';

void main() {
  final today = DateTime(2026, 12, 21);
  DateTime day(int offset) =>
      DateTime(today.year, today.month, today.day + offset);
  const now = 1000;

  AnganState withDays(Map<int, int> offsets) => AnganState(
    setup: true,
    days: {for (final e in offsets.entries) anganDayKey(day(e.key)): e.value},
  );

  group('acts', () {
    test('any act is a day of sadhana; all three make a Purna day', () {
      var s = const AnganState(setup: true);
      var r = applyAct(s, today, AnganAct.read, nowMs: now);
      expect(r.state.sadhana, 1);
      expect(r.purnaNow, isFalse);
      r = applyAct(r.state, today, AnganAct.diya, nowMs: now);
      expect(r.state.sadhana, 1);
      r = applyAct(r.state, today, AnganAct.puzzle, nowMs: now);
      expect(r.purnaNow, isTrue);
      expect(r.state.purna, 1);
      expect(r.state.actsDoneOn(today), 3);
      s = r.state;
      // Doing it again changes nothing.
      final again = applyAct(s, today, AnganAct.read, nowMs: now);
      expect(identical(again.state, s), isTrue);
    });

    test('the first act on the 7th day reaches a milestone', () {
      final s = withDays({for (var i = -6; i < 0; i++) i: AnganAct.read});
      expect(s.sadhana, 6);
      final r = applyAct(s, today, AnganAct.diya, nowMs: now);
      expect(r.milestone, 7);
      final second = applyAct(r.state, today, AnganAct.read, nowMs: now);
      expect(second.milestone, isNull);
      expect(milestoneLevel(7), 1);
      expect(milestoneLevel(108), 4);
      expect(nextMilestone(21), 40);
      expect(nextMilestone(108), isNull);
    });

    test('days in a row count up to yesterday while today is open', () {
      final s = withDays({-3: 1, -2: 1, -1: 2});
      expect(s.run(today), 3);
      expect(withDays({-1: 1, 0: 4}).run(today), 2);
      expect(withDays({-2: 1}).run(today), 0);
    });
  });

  group('time away', () {
    test('after two days away the plant rests until the first act', () {
      final s = withDays({-3: 7});
      expect(s.awayOn(today), isTrue);
      expect(withDays({-1: 1}).awayOn(today), isFalse);
      expect(withDays({-3: 7, 0: 1}).awayOn(today), isFalse);
      // First visit ever: nothing to come back to.
      expect(const AnganState(setup: true).awayOn(today), isFalse);
    });

    test('the welcome gift opens once', () {
      final s = withDays({-5: 7});
      expect(prasadReady(s, today, PrasadKind.welcome), isTrue);
      final reward = rollReward(s, today, 3, PrasadKind.welcome);
      expect(reward, anyOf(isA<DecorReward>(), isA<VisitorReward>()));
      final after = applyReward(s, today, reward, PrasadKind.welcome, nowMs: 2);
      expect(after.awayOn(today), isFalse);
      expect(prasadReady(after, today, PrasadKind.welcome), isFalse);
    });
  });

  group('prasad', () {
    test('a Purna day opens one box, fixed for the day', () {
      final s = withDays({0: AnganAct.allThree});
      expect(prasadReady(s, today, PrasadKind.purna), isTrue);
      final a = rollReward(s, today, 5, PrasadKind.purna);
      final b = rollReward(s, today, 5, PrasadKind.purna);
      expect(a.runtimeType, b.runtimeType);
      final after = applyReward(s, today, a, PrasadKind.purna, nowMs: 2);
      expect(prasadReady(after, today, PrasadKind.purna), isFalse);
      // Still a Purna day once the box is open.
      expect(after.purnaOn(today), isTrue);
      expect(after.purna, 1);
    });

    test('rewards land in the collection', () {
      const s = AnganState(setup: true);
      var next = applyReward(
        s,
        today,
        const CardReward(4, gold: true),
        PrasadKind.purna,
        nowMs: 1,
      );
      expect(next.cards[4], 1);
      expect(next.gold, {4});
      next = applyReward(next, today, const DecorReward('toran'), PrasadKind.purna, nowMs: 1);
      expect(next.decor, ['toran']);
      next = applyReward(next, today, const VisitorReward('cow'), PrasadKind.purna, nowMs: 1);
      expect(next.visitorOn(today), 'cow');
      expect(next.visitorOn(day(1)), isNull);
      expect(next.visitors, ['cow']);
    });

    test('over many days every kind of reward turns up', () {
      final kinds = <Type>{};
      for (var i = 0; i < 120; i++) {
        kinds.add(
          rollReward(
            const AnganState(setup: true),
            day(i),
            i % 27,
            PrasadKind.purna,
          ).runtimeType,
        );
      }
      expect(kinds, {CardReward, DecorReward, VisitorReward, BlessingReward});
    });
  });

  group('sky', () {
    test('festivals by tithi', () {
      expect(festivalOf(10), AnganFestival.ekadashi);
      expect(festivalOf(25), AnganFestival.ekadashi);
      expect(festivalOf(14), AnganFestival.purnima);
      expect(festivalOf(29), AnganFestival.amavasya);
      expect(festivalOf(18), AnganFestival.sankashti);
      expect(festivalOf(5), isNull);
    });

    test('the estimate stays in range and follows the moon', () {
      for (var i = 0; i < 60; i++) {
        final s = approximateSky(day(i));
        expect(s.tithiIndex, inInclusiveRange(0, 29));
        expect(s.nakshatra, inInclusiveRange(0, 26));
      }
      // Full moon of 4 Dec 2025 (Krishna side starts the next day).
      expect(approximateSky(DateTime(2025, 12, 4)).tithiIndex, inInclusiveRange(13, 15));
    });

    test('lucky colours follow the weekday', () {
      expect(luckyColourOf(DateTime(2026, 12, 20)), LuckyColour.orange); // Sunday
      expect(luckyColourOf(DateTime(2026, 12, 21)), LuckyColour.white); // Monday
      expect(luckyColourOf(DateTime(2026, 12, 26)), LuckyColour.blue); // Saturday
    });

    test("tomorrow's sign: milestone first, then festival, weekday, moon", () {
      final tue = DateTime(2026, 12, 22);
      expect(
        tomorrowSign(sadhana: 20, tomorrow: tue, sky: const AnganSky(10, 3)).kind,
        AnganSignKind.milestone,
      );
      expect(
        tomorrowSign(sadhana: 3, tomorrow: tue, sky: const AnganSky(10, 3)).kind,
        AnganSignKind.ekadashi,
      );
      expect(
        tomorrowSign(sadhana: 3, tomorrow: tue, sky: const AnganSky(5, 3)).kind,
        AnganSignKind.weekday,
      );
      final wed = DateTime(2026, 12, 23);
      expect(
        tomorrowSign(sadhana: 3, tomorrow: wed, sky: const AnganSky(5, 3)).kind,
        AnganSignKind.moon,
      );
    });
  });

  test('the morning line follows the chosen areas in turn', () {
    final a = pickLine(['career', 'love'], today, 4);
    final b = pickLine(['career', 'love'], day(1), 4);
    expect({a.focus, b.focus}, {'career', 'love'});
    expect(a.index, inInclusiveRange(0, anganLinesPerFocus - 1));
    expect(pickLine(const [], today, 0).focus, 'family');
  });

  group('saving', () {
    test('round-trips through JSON and drops anything unknown', () {
      final s = AnganState(
        setup: true,
        plant: 'lotus',
        home: 'porch',
        name: 'Kamal',
        focus: const ['studies'],
        days: {anganDayKey(today): 7},
        cards: const {3: 2},
        gold: const {3},
        decor: const ['bell'],
        visitors: const ['koel'],
        visitorDay: anganDayKey(today),
        visitor: 'koel',
        updatedAt: 99,
      );
      final back = AnganState.fromJson(
        jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>,
      );
      expect(jsonEncode(back.toJson()), jsonEncode(s.toJson()));

      final odd = AnganState.fromJson({
        'plant': 'cactus',
        'home': 'castle',
        'focus': ['love', 'gaming'],
        'days': {'not-a-day': 1, '2026-12-21': 99},
        'cards': {'40': 1, '2': 1},
        'decor': ['toran', 'statue'],
      });
      expect(odd.plant, 'tulsi');
      expect(odd.home, 'house');
      expect(odd.focus, ['love']);
      expect(odd.days, {'2026-12-21': 99 & 15});
      expect(odd.cards, {2: 1});
      expect(odd.decor, ['toran']);
    });

    test('two phones merge: every act and find is kept', () {
      final phone = AnganState(
        setup: true,
        plant: 'tulsi',
        days: {anganDayKey(day(-1)): 1, anganDayKey(today): 2},
        cards: const {1: 1},
        decor: const ['toran'],
        updatedAt: 10,
      );
      final cloud = AnganState(
        setup: true,
        plant: 'bilva',
        days: {anganDayKey(day(-2)): 7, anganDayKey(today): 4},
        cards: const {1: 3, 5: 1},
        decor: const ['bell'],
        updatedAt: 20,
      );
      final m = mergeAngan(phone, cloud);
      expect(m.plant, 'bilva'); // newer copy decides the plant
      expect(m.days[anganDayKey(today)], 6);
      expect(m.sadhana, 3);
      expect(m.cards, {1: 3, 5: 1});
      expect(m.decor.toSet(), {'toran', 'bell'});
      expect(m.updatedAt, 20);
    });
  });
}
