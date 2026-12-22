import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';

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

  @override
  Future<bool> speak(String text, String language) async {
    final tts = await _ready();
    if (kIsWeb) {
      // Browsers list their own voices, often without an Indian English
      // one, and load the list a moment after the page opens: wait for it
      // and take the closest voice instead of giving up.
      final voice = pickWebVoice(await _webVoices(tts), language);
      if (voice == null) return false;
      await tts.setVoice(voice);
      // Browsers count 1 as normal speed; slightly slower for names.
      await tts.setSpeechRate(0.9);
    } else {
      try {
        final available = await tts.isLanguageAvailable(language);
        if (available == false) return false;
      } catch (_) {
        // Some platforms can't tell; try anyway.
      }
      await tts.setLanguage(language);
      // Slightly slower than normal, for names like Trayodashi and Abhijit.
      await tts.setSpeechRate(
        defaultTargetPlatform == TargetPlatform.iOS ? 0.47 : 0.45,
      );
    }
    final done = _done = Completer<void>();
    await tts.speak(text);
    // Never leave the button on Stop if the browser goes quiet without
    // saying it has finished.
    await done.future.timeout(speechTimeout(text), onTimeout: () {});
    return true;
  }

  /// The browser's voices, waiting up to two seconds for them to load.
  Future<List<Map<String, String>>> _webVoices(FlutterTts tts) async {
    for (var i = 0; i < 10; i++) {
      final raw = await tts.getVoices;
      final voices = [
        if (raw is List)
          for (final v in raw)
            if (v is Map)
              {
                'name': '${v['name'] ?? ''}',
                'locale': '${v['locale'] ?? ''}',
              },
      ];
      if (voices.isNotEmpty) return voices;
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    return const [];
  }

  @override
  Future<void> stop() async {
    await _tts?.stop();
    final done = _done;
    if (done != null && !done.isCompleted) done.complete();
  }
}

/// The closest browser voice for [language] (such as 'en-IN'): that exact
/// voice, else another of the same language (Indian English, then British,
/// then American, then any), else none.
@visibleForTesting
Map<String, String>? pickWebVoice(
  List<Map<String, String>> voices,
  String language,
) {
  String norm(String? l) => (l ?? '').replaceAll('_', '-').toLowerCase();
  final want = norm(language);
  final code = want.split('-').first;
  for (final v in voices) {
    if (norm(v['locale']) == want) return v;
  }
  final same = [
    for (final v in voices)
      if (norm(v['locale']).split('-').first == code) v,
  ];
  if (same.isEmpty) return null;
  for (final region in ['in', 'gb', 'us']) {
    for (final v in same) {
      if (norm(v['locale']) == '$code-$region') return v;
    }
  }
  return same.first;
}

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
