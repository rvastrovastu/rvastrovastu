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

    final allDone = doneCount == 3;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2B2160), AppColors.surface],
        ),
        border: Border.all(
          color: (allDone ? AppColors.success : AppColors.primary).withValues(
            alpha: 0.4,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.1),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // A warm saffron glow in the corner, like lamplight.
          Positioned(
            top: -70,
            right: -50,
            child: IgnorePointer(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.22),
                      AppColors.primary.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.5),
                      AppColors.primary.withValues(alpha: 0.1),
                    ],
                  ),
                ),
                child: const Icon(
                  Icons.self_improvement_rounded,
                  color: AppColors.primaryLight,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            t.sadhanaTitle,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // How many of the three are done today.
                        Text(
                          '$doneCount/3',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: allDone
                                ? AppColors.success
                                : AppColors.primaryLight,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Three segments that fill as the rituals are done.
                    Row(
                      children: [
                        for (var i = 0; i < 3; i++) ...[
                          if (i > 0) const SizedBox(width: 4),
                          Expanded(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 400),
                              height: 5,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(3),
                                color: i < doneCount
                                    ? (allDone
                                          ? AppColors.success
                                          : AppColors.primary)
                                    : AppColors.outline,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (streak > 0) ...[
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: AppColors.primary.withValues(alpha: 0.16),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        l10n.dailyRemedyStreak(streak),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppColors.primaryLight,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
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
          const SizedBox(height: 10),
          Text(
            t.streakNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ],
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
        type: MaterialType.transparency,
        child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: done
                ? [
                    AppColors.success.withValues(alpha: 0.2),
                    AppColors.success.withValues(alpha: 0.06),
                  ]
                : [AppColors.surfaceLight, const Color(0xFF1B1F50)],
          ),
          border: Border.all(color: tint.withValues(alpha: done ? 0.65 : 0.3)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 12, 6, 10),
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    // A soft halo behind the kalash, mala or diya.
                    Container(
                      width: RitualTiles._art + 18,
                      height: RitualTiles._art + 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            tint.withValues(alpha: done ? 0.32 : 0.24),
                            tint.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                    art,
                    if (done)
                      // Bottom corner, so the tick never covers the art.
                      const PositionedDirectional(
                        bottom: 4,
                        end: 4,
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
      ),
    );
  }
}
