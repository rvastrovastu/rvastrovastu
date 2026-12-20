import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/svg_lite/svg_lite.dart';
import '../../../l10n/app_localizations.dart';
import '../../daily_loop/presentation/daily_loop_providers.dart';
import '../../daily_loop/presentation/widgets/loop_card.dart';
import '../data/angan_widget_sync.dart';
import '../domain/angan.dart';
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

    return LoopCard(
      key: const ValueKey('anganCard'),
      icon: Icons.local_florist_rounded,
      title: l10n.anganTitle,
      subtitle: subtitle,
      child: Row(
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
                label: Text(angan.setup ? l10n.anganOpen : l10n.anganStart),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
