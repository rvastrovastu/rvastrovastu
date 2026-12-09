import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/pooja/l10n/pooja_tables.dart';

Set<String> _placeholders(String s) =>
    RegExp(r'\{(\w+)\}').allMatches(s).map((m) => m.group(1)!).toSet();

void main() {
  const languages = [
    'en', 'hi', 'bn', 'es', 'gu', 'kn', 'ml', 'mr', 'pa', 'ta', 'te', //
  ];

  for (final (name, tables) in [
    ('PoojaText', poojaTextTables),
    ('app wording', poojaAppTables),
  ]) {
    group(name, () {
      final en = tables['en']!;

      test('every app language has a table', () {
        expect(tables.keys.toSet(), languages.toSet());
      });

      for (final lang in languages) {
        test('$lang: every line translated, placeholders kept', () {
          final table = tables[lang]!;
          expect(table.keys.toSet(), en.keys.toSet());
          for (final key in en.keys) {
            expect(
              _placeholders(table[key]!),
              _placeholders(en[key]!),
              reason: '$lang.$key',
            );
            expect(table[key]!.trim(), isNotEmpty, reason: '$lang.$key');
          }
        });
      }
    });
  }

  test('fillPlaceholders fills every value', () {
    expect(
      fillPlaceholders('{done} of {total} today', {'done': 2, 'total': 3}),
      '2 of 3 today',
    );
  });
}
