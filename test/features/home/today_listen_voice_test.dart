import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/features/home/presentation/widgets/today_listen.dart';

void main() {
  Map<String, String> v(
    String name,
    String locale, {
    String? gender,
    String? quality,
  }) => {
    'name': name,
    'locale': locale,
    'gender': ?gender,
    'quality': ?quality,
  };

  // Roughly what desktop Chrome offers: no Indian English voice.
  final chrome = [
    v('Google US English', 'en-US'),
    v('Google UK English Male', 'en-GB'),
    v('Google UK English Female', 'en-GB'),
    v('Google हिन्दी', 'hi-IN'),
    v('Google español', 'es-ES'),
  ];

  test('Chrome: a woman\'s voice for each language', () {
    expect(pickVoice(chrome, 'en-IN')?['name'], 'Google UK English Female');
    expect(pickVoice(chrome, 'hi-IN')?['name'], 'Google हिन्दी');
    expect(pickVoice(chrome, 'es-ES')?['name'], 'Google español');
  });

  test('Edge: the natural Indian woman\'s voice over the man\'s', () {
    final edge = [
      v('Microsoft Prabhat Online (Natural) - English (India)', 'en-IN'),
      v('Microsoft Neerja Online (Natural) - English (India)', 'en-IN'),
      v('Microsoft Heera - English (India)', 'en-IN'),
      v('Microsoft Madhur Online (Natural) - Hindi (India)', 'hi-IN'),
      v('Microsoft Swara Online (Natural) - Hindi (India)', 'hi-IN'),
      v('Microsoft Pallavi Online (Natural) - Tamil (India)', 'ta-IN'),
    ];
    expect(pickVoice(edge, 'en-IN')?['name'], contains('Neerja'));
    expect(pickVoice(edge, 'hi-IN')?['name'], contains('Swara'));
    expect(pickVoice(edge, 'ta-IN')?['name'], contains('Pallavi'));
  });

  test('Mac: a woman\'s voice even when the Indian one is a man\'s', () {
    final mac = [v('Rishi', 'en_IN'), v('Samantha', 'en-US')];
    expect(pickVoice(mac, 'en-IN')?['name'], 'Samantha');
    // A man's voice only when there is nothing else for the language.
    expect(pickVoice([v('Rishi', 'en-IN')], 'en-IN')?['name'], 'Rishi');
  });

  test('iPhone: female and the best quality installed', () {
    final iphone = [
      v('Rishi', 'en-IN', gender: 'male', quality: 'enhanced'),
      v('Veena', 'en-IN', gender: 'female', quality: 'default'),
      v('Veena', 'en-IN', gender: 'female', quality: 'enhanced'),
      v('Lekha', 'hi-IN', gender: 'female', quality: 'default'),
    ];
    final en = pickVoice(iphone, 'en-IN');
    expect(en?['name'], 'Veena');
    expect(en?['quality'], 'enhanced');
    expect(pickVoice(iphone, 'hi-IN')?['name'], 'Lekha');
  });

  test('a language with no voice gets none', () {
    expect(pickVoice(chrome, 'ta-IN'), isNull);
    expect(pickVoice(const [], 'en-IN'), isNull);
  });

  test('the day is read one sentence at a time', () {
    expect(
      spokenSentences('Good morning, Ritesh. Tuesday, December 22. Rahu '
          'Kaal: 3:05 to 4:24 PM.'),
      ['Good morning, Ritesh.', 'Tuesday, December 22.',
        'Rahu Kaal: 3:05 to 4:24 PM.'],
    );
    expect(spokenSentences('शुभ प्रभात। आज मंगलवार है।'), [
      'शुभ प्रभात।',
      'आज मंगलवार है।',
    ]);
  });

  test('the safety stop leaves time to read the whole script', () {
    expect(
      speechTimeout('a' * 400),
      greaterThan(const Duration(seconds: 50)),
    );
  });
}
