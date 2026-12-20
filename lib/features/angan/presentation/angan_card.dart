import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/svg_lite/svg_lite.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../daily_loop/presentation/daily_loop_providers.dart';
import '../data/angan_widget_sync.dart';
import '../domain/angan.dart';
import 'angan_help.dart';
import 'angan_providers.dart';
import 'scene/angan_scene.dart';
import 'scene/angan_scene_input.dart';

/// The wide view of the scene on the Today card (the scene is 360 x 440).
const anganCardViewBox = '0 140 360 250';

/// Tulsi Angan on Today: plant one, or how today's three acts stand.
class AnganCard extends ConsumerWidget {
  const AnganCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.watch(anganPuzzleSyncProvider);
    final angan = ref.watch(anganProvider).value;
    if (angan == null) return const SizedBox.shrink();
    final today = ref.watch(loopTodayProvider);
    final name = angan.displayName(l10n.anganPlantName(angan.plant));
    final days = angan.sadhana;

    final String subtitle;
    final Widget picture;
    if (!angan.setup) {
      subtitle = l10n.anganCardSetup;
      picture = ColoredBox(
        color: AppColors.surfaceLight,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: SvgLiteView(svg: plantThumbSvg('tulsi'), animate: false),
        ),
      );
    } else {
      final sky =
          ref.watch(anganSkyProvider(today)).value ?? approximateSky(today);
      final morning = ref.watch(anganMorningProvider);
      subtitle = angan.awayOn(today)
          ? l10n.anganCardAway(name)
          : angan.purnaOn(today)
          ? l10n.anganCardPurna(days)
          : l10n.anganCardTodo(angan.actsDoneOn(today), days);
      final svg = anganSceneSvg(
        anganSceneInput(
          state: angan,
          today: today,
          sky: sky,
          morning: morning,
          l10n: l10n,
        ),
      );
      ref.read(anganWidgetSyncProvider).sync(angan, sky, morning, l10n);
      // A wide view of the courtyard: the plant, the home and the sky.
      picture = SvgLiteView(
        svg: cropScene(svg, anganCardViewBox),
        animate: false,
      );
    }

    final acts = [
      (AnganAct.read, Icons.water_drop_rounded, l10n.anganActRead),
      (AnganAct.diya, Icons.local_fire_department_rounded, l10n.anganActDiya),
      (AnganAct.puzzle, Icons.auto_awesome_rounded, l10n.anganActPuzzle),
    ];
    final theme = Theme.of(context);
    final purna = angan.setup && angan.purnaOn(today);

    return Padding(
      key: const ValueKey('anganCard'),
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.surfaceLight, AppColors.surface],
          ),
          border: Border.all(
            color: (purna ? AppColors.success : AppColors.primary).withValues(
              alpha: 0.45,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The name and the promise, then the living courtyard.
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 6, 12),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.success.withValues(alpha: 0.45),
                          AppColors.success.withValues(alpha: 0.1),
                        ],
                      ),
                    ),
                    child: const Icon(
                      Icons.local_florist_rounded,
                      color: AppColors.success,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.anganTitle,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          l10n.anganTagline,
                          key: const ValueKey('anganTagline'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.primaryLight,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('anganCardHow'),
                    tooltip: l10n.anganHowToPlay,
                    onPressed: () => showAnganHowToPlay(context),
                    icon: const Icon(
                      Icons.help_outline_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: () => context.push('/angan'),
              child: AspectRatio(
                aspectRatio: 1.44,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    picture,
                    // Melts the scene into the card below it.
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment(0, 0.55),
                          colors: [Color(0xFF1C2052), Color(0x001C2052)],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (angan.setup) ...[
                    const SizedBox(height: 12),
                    // Today's three acts, lighting up as they're done.
                    Row(
                      children: [
                        for (var i = 0; i < acts.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(
                            child: _ActBead(
                              key: ValueKey('anganBead-${acts[i].$1}'),
                              icon: acts[i].$2,
                              label: acts[i].$3,
                              done: angan.did(today, acts[i].$1),
                              onTap: () => context.push('/angan'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 50,
                    child: FilledButton.icon(
                      key: const ValueKey('anganCardOpen'),
                      style: FilledButton.styleFrom(
                        backgroundColor: purna
                            ? AppColors.success
                            : AppColors.primary,
                        foregroundColor: AppColors.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      onPressed: () => context.push('/angan'),
                      icon: Icon(
                        !angan.setup
                            ? Icons.spa_rounded
                            : purna
                            ? Icons.arrow_forward_rounded
                            : Icons.play_arrow_rounded,
                        size: 24,
                      ),
                      label: Text(
                        !angan.setup
                            ? l10n.anganStart
                            : purna
                            ? l10n.anganOpen
                            : l10n.anganPlayNow,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One of today's acts: a glowing bead, gold while waiting, green once done.
class _ActBead extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool done;
  final VoidCallback onTap;

  const _ActBead({
    super.key,
    required this.icon,
    required this.label,
    required this.done,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tint = done ? AppColors.success : AppColors.primary;
    return Semantics(
      button: true,
      checked: done,
      child: Material(
        color: tint.withValues(alpha: done ? 0.14 : 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: tint.withValues(alpha: done ? 0.7 : 0.35)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            child: Column(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        tint.withValues(alpha: 0.45),
                        tint.withValues(alpha: 0.08),
                      ],
                    ),
                  ),
                  child: Icon(
                    done ? Icons.check_circle_rounded : icon,
                    size: 20,
                    color: done ? AppColors.success : AppColors.primaryLight,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: done ? AppColors.success : AppColors.textPrimary,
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
