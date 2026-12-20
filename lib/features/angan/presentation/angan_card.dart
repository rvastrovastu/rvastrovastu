import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/svg_lite/svg_lite.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../daily_loop/presentation/daily_loop_providers.dart';
import '../../daily_loop/presentation/widgets/loop_card.dart';
import '../data/angan_widget_sync.dart';
import '../domain/angan.dart';
import 'angan_help.dart';
import 'angan_providers.dart';
import 'scene/angan_scene.dart';
import 'scene/angan_scene_input.dart';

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
      picture = SvgLiteView(svg: plantThumbSvg('tulsi'), animate: false);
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
      picture = SvgLiteView(
        svg: cropScene(svg, anganWidgetViewBox),
        animate: false,
      );
    }

    final left = !angan.setup || angan.purnaOn(today)
        ? const <(IconData, String)>[]
        : [
            if (!angan.did(today, AnganAct.read))
              (Icons.water_drop_rounded, l10n.anganActRead),
            if (!angan.did(today, AnganAct.diya))
              (Icons.local_fire_department_rounded, l10n.anganActDiya),
            if (!angan.did(today, AnganAct.puzzle))
              (Icons.auto_awesome_rounded, l10n.anganActPuzzle),
          ];

    return LoopCard(
      key: const ValueKey('anganCard'),
      icon: Icons.local_florist_rounded,
      title: l10n.anganTitle,
      subtitle: subtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              l10n.anganTagline,
              key: const ValueKey('anganTagline'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(width: 92, height: 92, child: picture),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                key: const ValueKey('anganCardOpen'),
                onPressed: () => context.push('/angan'),
                icon: Icon(
                  angan.setup
                      ? Icons.arrow_forward_rounded
                      : Icons.spa_rounded,
                  size: 20,
                ),
                label: Text(
                  !angan.setup
                      ? l10n.anganStart
                      : angan.purnaOn(today)
                      ? l10n.anganOpen
                      : l10n.anganPlayNow,
                ),
              ),
            ),
          ),
        ],
      ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const ValueKey('anganCardHow'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                visualDensity: VisualDensity.compact,
              ),
              onPressed: () => showAnganHowToPlay(context),
              icon: const Icon(Icons.help_outline_rounded, size: 18),
              label: Text(l10n.anganHowToPlay),
            ),
          ),
          if (left.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              l10n.anganLeftToday,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final (icon, label) in left)
                  ActionChip(
                    avatar: Icon(icon, size: 16, color: AppColors.primary),
                    label: Text(label),
                    onPressed: () => context.push('/angan'),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
