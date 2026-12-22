import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/features/home/presentation/widgets/today_listen.dart';

void main() {
  Map<String, String> v(String name, String locale) => {
    'name': name,
    'locale': locale,
  };

  // Roughly what desktop Chrome offers: no Indian English voice.
  final chrome = [
    v('Google US English', 'en-US'),
    v('Google UK English Female', 'en-GB'),
    v('Google हिन्दी', 'hi-IN'),
    v('Google español', 'es-ES'),
  ];

  test('takes the exact voice when the browser has it', () {
    expect(pickWebVoice(chrome, 'hi-IN')?['name'], 'Google हिन्दी');
    expect(pickWebVoice(chrome, 'es-ES')?['name'], 'Google español');
  });

  test('English without an Indian voice falls back to British', () {
    expect(pickWebVoice(chrome, 'en-IN')?['locale'], 'en-GB');
  });

  test('Indian English is preferred when there is one', () {
    final mac = [v('Samantha', 'en-US'), v('Rishi', 'en_IN')];
    expect(pickWebVoice(mac, 'en-IN')?['name'], 'Rishi');
  });

  test('a language the browser cannot speak gets no voice', () {
    expect(pickWebVoice(chrome, 'ta-IN'), isNull);
    expect(pickWebVoice(const [], 'en-IN'), isNull);
  });

  test('the safety stop leaves time to read the whole script', () {
    final script = 'a' * 400;
    expect(speechTimeout(script), greaterThan(const Duration(seconds: 50)));
  });
}
