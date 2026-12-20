import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/providers/auth_provider.dart';
import '../../daily_loop/presentation/daily_loop_providers.dart';
import '../data/game_plays_repository.dart';
import '../domain/tara_path.dart';

final gamePlaysRepositoryProvider = Provider<GamePlaysRepository>(
  (ref) => const GamePlaysRepository(),
);

/// Today's Tara Path puzzle; changes at local midnight.
final taraTodayPuzzleProvider = Provider<TaraPuzzle>(
  (ref) => TaraPuzzle.forDay(ref.watch(loopTodayProvider)),
);

/// Every finished Tara Path, by day ('yyyy-mm-dd'). Reloads when the
/// account changes, so signing in brings back the streak.
final taraPlaysProvider =
    AsyncNotifierProvider<TaraPlaysNotifier, Map<String, GamePlay>>(
      TaraPlaysNotifier.new,
    );

class TaraPlaysNotifier extends AsyncNotifier<Map<String, GamePlay>> {
  @override
  Future<Map<String, GamePlay>> build() {
    ref.watch(authUserIdProvider);
    return ref.read(gamePlaysRepositoryProvider).load();
  }

  /// Saves today's result (once per day; practice puzzles aren't saved).
  Future<void> record(int seconds, int hints) async {
    final today = ref.read(loopTodayProvider);
    final play = GamePlay(day: today, seconds: seconds, hints: hints);
    final current = state.value ?? {};
    if (current.containsKey(play.key)) return;
    state = AsyncData({...current, play.key: play});
    await ref.read(gamePlaysRepositoryProvider).record(play);
  }
}

/// Today's result, if played.
final taraTodayPlayProvider = Provider<GamePlay?>((ref) {
  final today = ref.watch(loopTodayProvider);
  return ref.watch(taraPlaysProvider).value?[GamePlay.dayKey(today)];
});

/// Days in a row.
final taraStreakProvider = Provider<int>((ref) {
  final today = ref.watch(loopTodayProvider);
  final plays = ref.watch(taraPlaysProvider).value ?? {};
  return taraStreak({for (final p in plays.values) p.day}, today);
});
