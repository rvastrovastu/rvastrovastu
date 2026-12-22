import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Reads aloud with the browser's speech, written for phone browsers:
///
/// * Phones only speak when speech starts inside a tap, so [unlock] plays a
///   silent word right in the tap; after that the real words may follow
///   once the voices are ready.
/// * Each sentence gets its own utterance: Safari won't say one twice.
/// * Each carries its language as well as its voice: Android's Chrome goes
///   by the language.
/// * Utterances are held until they finish: Chrome can drop one that
///   nothing holds, and then never says it has ended.
class BrowserSpeech {
  static final _held = <web.SpeechSynthesisUtterance>[];

  static web.SpeechSynthesis? get _synth {
    try {
      return web.window.speechSynthesis;
    } catch (_) {
      return null;
    }
  }

  static bool get available => _synth != null;

  /// Call straight from the tap, before anything waits.
  static void unlock() {
    final synth = _synth;
    if (synth == null) return;
    try {
      final silent = web.SpeechSynthesisUtterance(' ')..volume = 0;
      _held.add(silent);
      silent.onend = ((web.Event _) => _held.remove(silent)).toJS;
      synth.speak(silent);
    } catch (_) {}
  }

  /// The browser's voices, waiting up to two seconds for them to load.
  static Future<List<Map<String, String>>> voices() async {
    final synth = _synth;
    if (synth == null) return const [];
    for (var i = 0; i < 10; i++) {
      final list = synth.getVoices().toDart;
      if (list.isNotEmpty) {
        return [
          for (final v in list) {'name': v.name, 'locale': v.lang},
        ];
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    return const [];
  }

  static Future<void> say(
    String text, {
    Map<String, String>? voice,
    required String language,
    required double rate,
    required double pitch,
    required Duration timeout,
  }) async {
    final synth = _synth;
    if (synth == null) return;
    final utterance = web.SpeechSynthesisUtterance(text)
      ..lang = voice?['locale'] ?? language
      ..rate = rate
      ..pitch = pitch;
    if (voice != null) {
      for (final v in synth.getVoices().toDart) {
        if (v.name == voice['name'] && v.lang == voice['locale']) {
          utterance.voice = v;
          break;
        }
      }
    }
    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    utterance
      ..onend = ((web.Event _) => finish()).toJS
      ..onerror = ((web.Event _) => finish()).toJS;
    _held.add(utterance);
    synth.speak(utterance);
    // Some phone browsers leave speech paused after a page sleeps.
    if (synth.paused) synth.resume();
    await done.future.timeout(timeout, onTimeout: () {});
    _held.remove(utterance);
  }

  static void cancel() {
    _synth?.cancel();
    _held.clear();
  }
}
