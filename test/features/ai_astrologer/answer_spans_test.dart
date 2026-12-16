import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/features/ai_astrologer/presentation/ai_chat_page.dart';

String plain(List<TextSpan> spans) => spans.map((s) => s.text).join();
List<String> bold(List<TextSpan> spans) => [
  for (final s in spans)
    if (s.style?.fontWeight == FontWeight.w700) s.text!,
];

void main() {
  test('bold marks become bold text without the stars', () {
    final spans = answerSpans('Your **ascendant (lagna) is Leo** today.');
    expect(plain(spans), 'Your ascendant (lagna) is Leo today.');
    expect(bold(spans), ['ascendant (lagna) is Leo']);
  });

  test('list lines get bullets and headings lose their hashes', () {
    final spans = answerSpans(
      '## What helps\n- Chant on Thursday\n* Give yellow lentils',
    );
    expect(
      plain(spans),
      'What helps\n•  Chant on Thursday\n•  Give yellow lentils',
    );
    expect(bold(spans), ['What helps']);
  });

  test('a lone pair of stars is left as written', () {
    expect(
      plain(answerSpans('5 ** 2 is not astrology')),
      '5 ** 2 is not astrology',
    );
  });
}
