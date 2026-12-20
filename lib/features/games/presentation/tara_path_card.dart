import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../daily_loop/presentation/widgets/loop_card.dart';
import '../domain/tara_path.dart';
import 'tara_path_providers.dart';

/// Today's Tara Path on Home: play it, or today's time and streak.
class TaraPathCard extends ConsumerWidget {
  const TaraPathCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final play = ref.watch(taraTodayPlayProvider);
    final streak = ref.watch(taraStreakProvider);
    return LoopCard(
      key: const ValueKey('taraPathCard'),
      icon: Icons.auto_awesome_rounded,
      title: l10n.taraTitle,
      subtitle: play == null
          ? l10n.taraCardTodo
          : l10n.taraCardDone(taraTime(play.seconds), streak),
      trailing: play == null && streak > 0
          ? Text(
              l10n.taraStreakShort(streak),
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: play == null
            ? FilledButton.icon(
                onPressed: () => context.push('/tara-path'),
                icon: const Icon(Icons.play_arrow_rounded, size: 20),
                label: Text(l10n.taraPlay),
              )
            : OutlinedButton(
                onPressed: () => context.push('/tara-path'),
                child: Text(l10n.taraSeeResult),
              ),
      ),
    );
  }
}
