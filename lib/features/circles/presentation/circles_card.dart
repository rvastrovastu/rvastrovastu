import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/circle.dart';
import 'circles_providers.dart';

/// Circles on Today: who leads this week, or an invitation to start one.
class CirclesCard extends ConsumerWidget {
  const CirclesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final circle = ref.watch(selectedCircleProvider);
    final week = circle == null
        ? null
        : ref.watch(circleWeekBoardProvider(circle.id)).value;
    final notes = ref.watch(circleNotesProvider).value ?? const [];
    final leader = week == null || week.isEmpty ? null : week.first;

    final String line;
    if (circle == null) {
      line = l10n.circCardEmpty;
    } else if (leader == null || leader.points == 0) {
      line = l10n.circCardQuiet(circle.name);
    } else {
      line = l10n.circCardLeader(leader.name, '${leader.points}');
    }

    return Padding(
      key: const ValueKey('circlesCard'),
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.outline),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => context.push('/circles'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      circle?.kind.icon ?? Icons.groups_rounded,
                      color: circle?.kind.color ?? AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        circle?.name ?? l10n.circYourCircles,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (notes.isNotEmpty)
                      const Icon(
                        Icons.volunteer_activism_rounded,
                        color: AppColors.success,
                        size: 20,
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  line,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.tonalIcon(
                    key: const ValueKey('circlesCardOpen'),
                    onPressed: () => context.push('/circles'),
                    icon: Icon(
                      circle == null
                          ? Icons.add_rounded
                          : Icons.leaderboard_rounded,
                    ),
                    label: Text(
                      circle == null ? l10n.circCardStart : l10n.circCardSee,
                    ),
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
