import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/location/current_location_provider.dart';
import '../../../core/time/app_clock_provider.dart';
import '../../../core/widgets/moon_phase_disc.dart' show tithiIndexFromName;
import '../../auth/presentation/providers/auth_provider.dart';
import '../../daily_loop/presentation/daily_loop_providers.dart';
import '../../games/presentation/tara_path_providers.dart';
import '../../panchang/domain/entities/daily_panchang_input.dart';
import '../../panchang/presentation/providers/daily_panchang_provider.dart';
import '../../reminders/presentation/providers/reminder_providers.dart';
import '../../../pooja/sadhana/sadhana_providers.dart';
import '../../your_day/domain/day_strength.dart' show nakshatraNames;
import '../data/angan_repository.dart';
import '../domain/angan.dart';

final anganRepositoryProvider = Provider<AnganRepository>(
  (ref) => const AnganRepository(),
);

/// The user's angan. Reloads when the account changes, so signing in
/// brings the plant back.
final anganProvider = AsyncNotifierProvider<AnganNotifier, AnganState>(
  AnganNotifier.new,
);

class AnganNotifier extends AsyncNotifier<AnganState> {
  @override
  Future<AnganState> build() {
    ref.watch(authUserIdProvider);
    return ref.read(anganRepositoryProvider).load();
  }

  int get _now => DateTime.now().millisecondsSinceEpoch;

  Future<void> plant({
    required String plant,
    required String home,
    required List<String> focus,
    required String name,
  }) async {
    final current = state.value ?? const AnganState();
    await _save(
      current.copyWith(
        setup: true,
        plant: plant,
        home: home,
        focus: focus.take(3).toList(),
        name: name.trim(),
        updatedAt: _now,
      ),
    );
    // Tara Path solved before planting still counts today.
    if (ref.read(taraTodayPlayProvider) != null) {
      await act(AnganAct.puzzle);
    }
  }

  Future<void> setHome(String home) async {
    final current = state.value;
    if (current == null || !anganHomes.contains(home)) return;
    await _save(current.copyWith(home: home, updatedAt: _now));
  }

  /// Marks one of today's acts; null if there's nothing to mark.
  Future<AnganActResult?> act(int act) async {
    final current = state.value;
    if (current == null || !current.setup) return null;
    final today = ref.read(loopTodayProvider);
    final result = applyAct(current, today, act, nowMs: _now);
    if (identical(result.state, current)) return null;
    await _save(result.state);
    if (act == AnganAct.diya) {
      // The same diya as the ritual tiles on Today.
      try {
        final log = ref.read(sadhanaProvider).value;
        if (!(log?.on(today).contains(SadhanaItem.diya) ?? false)) {
          await ref
              .read(sadhanaProvider.notifier)
              .set(SadhanaItem.diya, true, on: today);
        }
      } catch (error) {
        debugPrint('[ANGAN] ritual diya not marked: $error');
      }
    }
    return result;
  }

  /// Opens today's box (once) and keeps what's inside.
  Future<AnganReward?> openPrasad(PrasadKind kind, int nakshatra) async {
    final current = state.value;
    if (current == null) return null;
    final today = ref.read(loopTodayProvider);
    if (!prasadReady(current, today, kind)) return null;
    final reward = rollReward(current, today, nakshatra, kind);
    await _save(applyReward(current, today, reward, kind, nowMs: _now));
    return reward;
  }

  Future<void> _save(AnganState next) async {
    state = AsyncData(next);
    try {
      await ref.read(anganRepositoryProvider).save(next);
    } catch (error) {
      debugPrint('[ANGAN] save failed: $error');
    }
    // Drops the nudges for acts now done, or schedules them for a new plant.
    if (!kIsWeb) unawaited(ref.read(reminderSchedulerProvider).sync());
  }
}

/// Index of a Panchang nakshatra name (spelling variants allowed).
int? nakshatraIndexOfName(String name) {
  final value = name.trim().toLowerCase();
  if (value.isEmpty) return null;
  for (var i = 0; i < nakshatraNames.length; i++) {
    if (nakshatraNames[i].toLowerCase() == value) return i;
  }
  for (var i = 0; i < nakshatraNames.length; i++) {
    final known = nakshatraNames[i].toLowerCase();
    if (known.length >= 5 &&
        value.length >= 5 &&
        known.substring(0, 5) == value.substring(0, 5)) {
      return i;
    }
  }
  return null;
}

/// Tithi and nakshatra for a day at the user's place; a close estimate
/// when there's no place yet.
final anganSkyProvider = FutureProvider.autoDispose.family<AnganSky, DateTime>(
  (ref, day) async {
    try {
      final location = await ref.watch(currentLocationProvider.future);
      if (location != null) {
        final panchang = await ref.watch(
          dailyPanchangProvider(
            DailyPanchangInput(
              date: day,
              latitude: location.latitude,
              longitude: location.longitude,
              timezone: location.timezone,
            ),
          ).future,
        );
        final tithi = tithiIndexFromName(panchang.tithi);
        final nak = nakshatraIndexOfName(panchang.nakshatra);
        if (tithi != null && nak != null) return AnganSky(tithi, nak);
      }
    } catch (error) {
      debugPrint('[ANGAN] panchang skipped: $error');
    }
    return approximateSky(day);
  },
);

/// Morning light from 4 am to 5 pm, evening otherwise.
final anganMorningProvider = Provider<bool>((ref) {
  final now = ref.watch(appClockProvider);
  return now.hour >= 4 && now.hour < 17;
});

/// Marks today's acts done elsewhere: Tara Path solved, or the diya lit
/// in the ritual tiles on Today. Watch it from the screens that show the
/// angan.
final anganPuzzleSyncProvider = Provider<void>((ref) {
  final play = ref.watch(taraTodayPlayProvider);
  final angan = ref.watch(anganProvider).value;
  final today = ref.watch(loopTodayProvider);
  final log = ref.watch(sadhanaProvider).value;
  if (angan == null || !angan.setup) return;
  final toMark = <int>[
    if (play != null && !angan.did(today, AnganAct.puzzle)) AnganAct.puzzle,
    if ((log?.on(today).contains(SadhanaItem.diya) ?? false) &&
        !angan.did(today, AnganAct.diya))
      AnganAct.diya,
  ];
  if (toMark.isEmpty) return;
  Future.microtask(() async {
    for (final act in toMark) {
      await ref.read(anganProvider.notifier).act(act);
    }
  });
});
