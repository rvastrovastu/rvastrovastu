import 'package:flutter_test/flutter_test.dart';

import 'package:rv_astro_vastu/features/vastu/data/repositories/local_vastu_tip_repository.dart';
import 'package:rv_astro_vastu/features/vastu/domain/entities/vastu_category.dart';

void main() {
  const repository = LocalVastuTipRepository();

  test('returns a deterministic Vastu tip for the same date', () {
    final date = DateTime(2026, 9, 4);

    final first = repository.getTipForDate(date);
    final second = repository.getTipForDate(date);

    expect(first.title, equals(second.title));
    expect(first.description, equals(second.description));
    expect(first.direction, equals(second.direction));
    expect(first.action, equals(second.action));
    expect(first.category, equals(second.category));
  });

  test('returns a populated Vastu tip', () {
    final tip = repository.getTipForDate(DateTime(2026, 9, 4));

    expect(tip.title, isNotEmpty);
    expect(tip.description, isNotEmpty);
    expect(tip.direction, isNotEmpty);
    expect(tip.action, isNotEmpty);
    expect(tip.category, isA<VastuCategory>());
  });

  test('repository assigns the expected category to September 4 2026', () {
    // Day 246 of the cycle of four tips.
    final tip = repository.getTipForDate(DateTime(2026, 9, 4));

    expect(tip.category, equals(VastuCategory.centre));
    expect(tip.direction, equals('Centre'));
  });

  test('a daylight-saving change does not repeat or skip a tip', () {
    // US clocks went forward on March 8 2026 and back on November 1 2026.
    for (final (before, after) in [
      (DateTime(2026, 3, 7), DateTime(2026, 3, 8)),
      (DateTime(2026, 3, 8), DateTime(2026, 3, 9)),
      (DateTime(2026, 10, 31), DateTime(2026, 11, 1)),
      (DateTime(2026, 11, 1), DateTime(2026, 11, 2)),
    ]) {
      expect(
        repository.getTipForDate(after).category,
        isNot(repository.getTipForDate(before).category),
        reason: '$before → $after',
      );
    }
  });
}
