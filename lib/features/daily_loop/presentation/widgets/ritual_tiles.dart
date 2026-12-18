import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../pooja/pooja_text.dart';
import '../../../../pooja/sadhana/japa_page.dart';
import '../../../../pooja/sadhana/sadhana_providers.dart';
import '../../../../pooja/today/today_diya.dart';
import '../../domain/daily_loop.dart';
import '../daily_loop_providers.dart';
import 'daily_remedy_card.dart';
import 'ritual_art.dart';

/// Today's three small rituals as three big tap targets, each drawn as the
/// thing itself: a kalash for the free remedy for the user's dasha, a
/// rudraksha mala for japa 108 (opens the counter), and a brass diya that
/// lights with a tap. Each glows and turns green when done; the streak counts any day with at least one, and
/// one missed day a week keeps it going.
class RitualTiles extends ConsumerWidget {
  const RitualTiles({super.key});

  static const _art = 58.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final t = PoojaText.of(context);
    final theme = Theme.of(context);
    final today = ref.watch(loopTodayProvider);
    final record = ref.watch(dailyLoopProvider).value;
    final log = ref.watch(sadhanaProvider).value ?? const SadhanaLog({});
    final practices = log.on(today);

    final remedyDone = record?.remedyDays.contains(dayKey(today)) ?? false;
    final japaDone = practices.contains(SadhanaItem.japa);
    final diyaDone = practices.contains(SadhanaItem.diya);
    final doneCount = [remedyDone, japaDone, diyaDone].where((d) => d).length;
    final streak = ritualStreak(log, record?.remedyDays ?? const {}, today);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                t.sadhanaTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              // How many of the three are done today.
              Text(
                '$doneCount/3',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: doneCount == 3
                      ? AppColors.success
                      : AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (streak > 0) ...[
                const Icon(
                  Icons.local_fire_department_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 3),
                Text(
                  l10n.dailyRemedyStreak(streak),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _Tile(
                  art: RemedyKalash(done: remedyDone, size: _art),
                  label: l10n.todayRemedyStep,
                  done: remedyDone,
                  onTap: () => _openRemedy(context),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Tile(
                  art: JapaMala(done: japaDone, size: _art),
                  label: t.japaShort,
                  done: japaDone,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const JapaPage()),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Tile(
                  // Tapping lights it: the flame grows in and flickers.
                  art: LitDiya(lit: diyaDone, size: _art),
                  label: t.diyaShort,
                  done: diyaDone,
                  onTap: () => ref
                      .read(sadhanaProvider.notifier)
                      .set(SadhanaItem.diya, !diyaDone, on: today),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            t.streakNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  /// Today's remedy, with its "done" button, in a sheet.
  static void _openRemedy(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.background,
      builder: (_) => const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: DailyRemedyCard(),
        ),
      ),
    );
  }
}

/// Days in a row with the remedy or any practice done, with one missed day
/// a week allowed (the same rule as the pooja app's sadhana streak).
int ritualStreak(SadhanaLog log, Set<String> remedyDays, DateTime today) {
  final days = <String, Set<SadhanaItem>>{
    for (final e in log.days.entries) e.key: {...e.value},
  };
  // A remedy day counts as a practice day.
  for (final day in remedyDays) {
    days.putIfAbsent(day, () => <SadhanaItem>{}).add(SadhanaItem.vidhi);
  }
  return SadhanaLog(days).streak(today);
}

class _Tile extends StatelessWidget {
  final Widget art;
  final String label;
  final bool done;
  final VoidCallback onTap;

  const _Tile({
    required this.art,
    required this.label,
    required this.done,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = done ? AppColors.success : AppColors.primary;

    return Semantics(
      button: true,
      checked: done,
      child: Material(
        color: done
            ? AppColors.success.withValues(alpha: 0.12)
            : AppColors.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: tint.withValues(alpha: done ? 0.6 : 0.35)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 10, 6, 10),
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    art,
                    if (done)
                      // Bottom corner, so the tick never covers the art.
                      const PositionedDirectional(
                        bottom: -2,
                        end: -6,
                        child: CircleAvatar(
                          radius: 9,
                          backgroundColor: AppColors.success,
                          child: Icon(
                            Icons.check_rounded,
                            size: 13,
                            color: AppColors.background,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                // "Done" once finished; the same height either way.
                Text(
                  done ? context.l10n.done : ' ',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
