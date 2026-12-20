import 'package:flutter_test/flutter_test.dart';

import 'package:rv_astro_vastu/features/games/domain/tara_path.dart';

void main() {
  test('every puzzle for a year is one solvable path', () {
    for (var i = 0; i < 366; i++) {
      final day = DateTime(2027, 1, 1 + i);
      final p = TaraPuzzle.forDay(day);
      expect(p.solution.toSet(), hasLength(p.cells), reason: '$day');
      for (var k = 1; k < p.solution.length; k++) {
        expect(
          p.neighbours(p.solution[k - 1]).contains(p.solution[k]),
          isTrue,
          reason: '$day step $k',
        );
      }
      expect(p.count, 8);
      expect(p.checkpoints[p.solution.first], 1);
      expect(p.checkpoints[p.solution.last], 8);
      // Following the solution solves it.
      final line = TaraLine(p);
      for (final cell in p.solution) {
        expect(line.reach(cell), TaraMove.moved);
      }
      expect(line.solved, isTrue);
    }
  });

  test('the same date gives the same puzzle; Friday to Sunday are bigger', () {
    final a = TaraPuzzle.forDay(DateTime(2026, 12, 20));
    final b = TaraPuzzle.forDay(DateTime(2026, 12, 20, 23, 59));
    expect(a.solution, b.solution);
    expect(a.checkpoints, b.checkpoints);
    expect(a.size, 7); // A Sunday.
    expect(TaraPuzzle.forDay(DateTime(2026, 12, 21)).size, 6); // Monday.
    expect(
      TaraPuzzle.forDay(DateTime(2026, 12, 21)).solution,
      isNot(TaraPuzzle.forDay(DateTime(2026, 12, 22)).solution),
    );
  });

  test('the random numbers are fixed, so phones and the web agree', () {
    final r = TaraRandom(20261220);
    final first = [for (var i = 0; i < 5; i++) r.next()];
    final again = TaraRandom(20261220);
    expect([for (var i = 0; i < 5; i++) again.next()], first);
    for (final x in first) {
      expect(x, inInclusiveRange(0, 1));
    }
  });

  test('the line follows the rules', () {
    final p = TaraPuzzle.fromSeed(7);
    final line = TaraLine(p);
    final notOne = p.solution[1];
    expect(line.reach(notOne), TaraMove.startAtOne);
    expect(line.reach(p.solution.first), TaraMove.moved);
    // A cell not next to the end of the line does nothing.
    final far = List.generate(p.cells, (i) => i).firstWhere(
      (c) => c != p.solution.first && !p.neighbours(p.solution.first).contains(c),
    );
    expect(line.reach(far), TaraMove.ignored);
    // Going back along the line shortens it.
    line
      ..reach(p.solution[1])
      ..reach(p.solution[2]);
    expect(line.cells, hasLength(3));
    line.reach(p.solution[1]);
    expect(line.cells, hasLength(2));
    line.undo();
    expect(line.cells, hasLength(1));
    line.hint();
    expect(line.cells, p.solution.take(2).toList());
  });

  test('streak counts days in a row up to today or yesterday', () {
    final today = DateTime(2026, 12, 20, 9);
    expect(taraStreak({}, today), 0);
    expect(
      taraStreak({DateTime(2026, 12, 18), DateTime(2026, 12, 19), DateTime(2026, 12, 20)}, today),
      3,
    );
    // Not played yet today: yesterday's streak still counts.
    expect(taraStreak({DateTime(2026, 12, 18), DateTime(2026, 12, 19)}, today), 2);
    // A gap ends it.
    expect(taraStreak({DateTime(2026, 12, 17), DateTime(2026, 12, 20)}, today), 1);
    // Across the clock change in March.
    expect(
      taraStreak({DateTime(2027, 3, 13), DateTime(2027, 3, 14), DateTime(2027, 3, 15)},
          DateTime(2027, 3, 15)),
      3,
    );
    expect(taraTime(42), '0:42');
    expect(taraTime(65), '1:05');
  });
}
