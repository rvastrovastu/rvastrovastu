import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import 'browser_speech.dart';

/// Reads text aloud with the phone's own voice (free, no server, works
/// offline once the voice is on the phone).
abstract class DaySpeaker {
  /// Speaks [text] in [language] (such as 'hi-IN'). Returns false when the
  /// phone has no voice for that language; completes when speech ends.
  Future<bool> speak(String text, String language);

  Future<void> stop();
}

final daySpeakerProvider = Provider<DaySpeaker>((ref) {
  final speaker = _TtsDaySpeaker();
  ref.onDispose(speaker.stop);
  return speaker;
});

class _TtsDaySpeaker implements DaySpeaker {
  FlutterTts? _tts;
  Completer<void>? _done;

  Future<FlutterTts> _ready() async {
    final existing = _tts;
    if (existing != null) return existing;
    final tts = FlutterTts();
    void finish() {
      final done = _done;
      if (done != null && !done.isCompleted) done.complete();
    }

    tts
      ..setCompletionHandler(finish)
      ..setCancelHandler(finish)
      ..setErrorHandler((_) => finish());
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      // Speak even with the ring/silent switch off, like a video would.
      await tts.setIosAudioCategory(IosTextToSpeechAudioCategory.playback, [
        IosTextToSpeechAudioCategoryOptions.duckOthers,
      ]);
    }
    return _tts = tts;
  }

  bool _stopped = false;

  @override
  Future<bool> speak(String text, String language) async {
    _stopped = false;
    if (kIsWeb) return _speakInBrowser(text, language);
    final tts = await _ready();
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // iPhones list their voices: take a calm, female one for the
      // language (the best quality installed), not just the first.
      final voice = pickVoice(await _voices(tts), language);
      if (voice == null) {
        await tts.setLanguage(language);
      } else {
        await tts.setVoice(voice);
      }
    } else {
      try {
        final available = await tts.isLanguageAvailable(language);
        if (available == false) return false;
      } catch (_) {
        // Some platforms can't tell; try anyway.
      }
      // Android's own voice for Indian English and Hindi is a woman's.
      await tts.setLanguage(language);
    }
    // Normal speed and a touch lower than default pitch: steady and
    // unhurried, never rushed or slow.
    await tts.setSpeechRate(0.5);
    await tts.setPitch(0.95);
    final done = _done = Completer<void>();
    await tts.speak(text);
    // Never leave the button on Stop if the voice goes quiet without
    // saying it has finished.
    await done.future.timeout(speechTimeout(text), onTimeout: () {});
    return true;
  }

  /// The browser's own speech: a calm, female voice for the language, one
  /// sentence at a time (browsers stumble on long speech).
  Future<bool> _speakInBrowser(String text, String language) async {
    if (!BrowserSpeech.available) return false;
    final voice = pickVoice(await BrowserSpeech.voices(), language);
    if (voice == null) return false;
    for (final sentence in spokenSentences(text)) {
      if (_stopped) break;
      await BrowserSpeech.say(
        sentence,
        voice: voice,
        language: language,
        rate: 1.0,
        pitch: 0.95,
        timeout: speechTimeout(sentence),
      );
    }
    return true;
  }

  /// The phone's voices, with every detail (gender, quality, identifier).
  Future<List<Map<String, String>>> _voices(FlutterTts tts) async {
    final raw = await tts.getVoices;
    return [
      if (raw is List)
        for (final v in raw)
          if (v is Map)
            {
              for (final e in v.entries)
                if (e.value != null) '${e.key}': '${e.value}',
            },
    ];
  }

  @override
  Future<void> stop() async {
    _stopped = true;
    if (kIsWeb) BrowserSpeech.cancel();
    await _tts?.stop();
    final done = _done;
    if (done != null && !done.isCompleted) done.complete();
  }
}

// Voices that browsers and phones name, by who speaks. Female ones first;
// a male voice is used only when there is nothing else for the language.
const _femaleVoices = {
  'female', 'neerja', 'swara', 'heera', 'kalpana', 'veena', 'lekha',
  'samantha', 'karen', 'moira', 'tessa', 'fiona', 'victoria', 'zira',
  'aria', 'jenny', 'sonia', 'libby', 'natasha', 'monica', 'paulina',
  'elvira', 'helena', 'laura', 'pallavi', 'shruti', 'sapna', 'sobhana',
  'aarohi', 'dhwani', 'tanishaa', 'vaani', 'google हिन्दी',
  'google us english', 'google español',
};
const _maleVoices = {
  'male', 'rishi', 'ravi', 'hemant', 'prabhat', 'madhur', 'daniel', 'alex',
  'fred', 'david', 'mark', 'guy', 'ryan', 'jorge', 'diego', 'juan',
  'pablo', 'alvaro', 'valluvar', 'mohan', 'gagan', 'midhun', 'manohar',
  'niranjan', 'bashkar', 'aaron', 'arthur', 'rocko', 'eddy', 'grandpa',
  'reed', 'ojas',
};

int _who(Map<String, String> v) {
  final gender = (v['gender'] ?? '').toLowerCase();
  if (gender == 'female') return 1;
  if (gender == 'male') return -1;
  final name = (v['name'] ?? '').toLowerCase();
  final words = name.split(RegExp(r'[^a-z]+')).toSet();
  if (words.contains('female')) return 1;
  if (words.contains('male')) return -1;
  for (final f in _femaleVoices) {
    if (f.contains(' ') ? name.startsWith(f) : words.contains(f)) return 1;
  }
  for (final m in _maleVoices) {
    if (words.contains(m)) return -1;
  }
  return 0;
}

/// The best voice for [language] (such as 'en-IN') from [voices]: of that
/// language, a woman's voice before any other, natural-sounding and
/// high-quality voices first, then the language's own region (Indian
/// English, then British, then American). Null when none speaks it.
@visibleForTesting
Map<String, String>? pickVoice(
  List<Map<String, String>> voices,
  String language,
) {
  String norm(String? l) => (l ?? '').replaceAll('_', '-').toLowerCase();
  final want = norm(language);
  final code = want.split('-').first;
  int score(Map<String, String> v) {
    final locale = norm(v['locale']);
    final name = (v['name'] ?? '').toLowerCase();
    final quality = (v['quality'] ?? '').toLowerCase();
    var s = 0;
    s += switch (_who(v)) { 1 => 1000, -1 => -1000, _ => 0 };
    if (name.contains('natural') || name.contains('neural')) s += 300;
    if (quality == 'premium' || quality == 'enhanced') s += 300;
    if (name.contains('online') || name.startsWith('google')) s += 100;
    if (locale == want) s += 60;
    s += switch (locale.split('-').skip(1).firstOrNull) {
      'in' => 30,
      'gb' => 20,
      'us' => 10,
      _ => 0,
    };
    return s;
  }

  final same = [
    for (final v in voices)
      if (norm(v['locale']).split('-').first == code) v,
  ];
  if (same.isEmpty) return null;
  same.sort((a, b) => score(b).compareTo(score(a)));
  return same.first;
}

/// [text] as sentences, each read on its own.
@visibleForTesting
List<String> spokenSentences(String text) => [
  for (final s in text.split(RegExp(r'(?<=[.।!?])\s+')))
    if (s.trim().isNotEmpty) s.trim(),
];

/// How long [text] can take to read aloud, with room to spare.
@visibleForTesting
Duration speechTimeout(String text) =>
    Duration(seconds: 15 + (text.length / 8).ceil());

/// The voice for the app language: Indian voices for the Indian languages
/// (and for English, which says Sanskrit names more naturally), Spanish
/// from Spain.
String speechLanguageFor(String languageCode) => switch (languageCode) {
  'es' => 'es-ES',
  final code => '$code-IN',
};

/// "▶ Listen · 30 sec": reads [script] aloud; "■ Stop" while it speaks.
/// Speech stops when the page closes.
class ListenButton extends ConsumerStatefulWidget {
  /// Built on tap, so it reads what is on screen at that moment.
  final String Function() script;

  const ListenButton({super.key, required this.script});

  @override
  ConsumerState<ListenButton> createState() => _ListenButtonState();
}

class _ListenButtonState extends ConsumerState<ListenButton> {
  bool _speaking = false;
  late final DaySpeaker _speaker = ref.read(daySpeakerProvider);

  Future<void> _toggle() async {
    if (_speaking) {
      await _speaker.stop();
      return;
    }
    // Phone browsers only speak when speech starts inside the tap itself.
    if (kIsWeb) BrowserSpeech.unlock();
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    setState(() => _speaking = true);
    var spoke = true;
    try {
      spoke = await _speaker.speak(
        widget.script(),
        speechLanguageFor(l10n.localeName.split('_').first),
      );
    } catch (_) {
      spoke = false;
    }
    if (!mounted) return;
    setState(() => _speaking = false);
    if (!spoke) {
      messenger?.showSnackBar(SnackBar(content: Text(l10n.todayListenNoVoice)));
    }
  }

  @override
  void dispose() {
    if (_speaking) _speaker.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return FilledButton.icon(
      onPressed: _toggle,
      icon: Icon(
        _speaking ? Icons.stop_rounded : Icons.play_arrow_rounded,
        size: 20,
      ),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          _speaking ? l10n.todayListenStop : l10n.todayListen,
          maxLines: 1,
        ),
      ),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: const Color(0xFF1A1300),
        minimumSize: const Size.fromHeight(46),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        textStyle: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
