import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../daily_loop_providers.dart';
import 'family_day_card.dart';

/// The family at a glance: one avatar per person, ringed in their day's
/// colour, with their day out of 10, with "+" to add someone and WhatsApp to send everyone's day.
/// A tap on the row opens the full family card. Hidden until someone has
/// a chart.
class FamilyAvatarRow extends ConsumerWidget {
  const FamilyAvatarRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final family = ref.watch(familyDaysProvider).value;
    if (family == null || family.isEmpty) return const SizedBox.shrink();

    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.outline),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          backgroundColor: AppColors.background,
          builder: (_) => const SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: FamilyDayCard(),
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.familyTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Builder(
                    builder: (buttonContext) => TextButton.icon(
                      onPressed: () => FamilyDayCard.shareFamilyDay(
                        buttonContext,
                        familyShareText(l10n, family, DateTime.now()),
                      ),
                      icon: const Icon(Icons.share_rounded, size: 16),
                      label: Text(l10n.familyShare),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 82,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final member in family)
                      _Avatar(
                        name: member.profile.name,
                        score: member.strength.score,
                        color: familyVerdictColor(member.strength.verdict),
                        tooltip: l10n.horoscopeHeadline(member.headlineKey),
                      ),
                    _AddButton(
                      label: l10n.familyAdd,
                      onTap: () => context.push('/saved-profiles'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String name;

  /// The person's day out of 10.
  final int score;
  final Color color;
  final String tooltip;

  const _Avatar({
    required this.name,
    required this.score,
    required this.color,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trimmed = name.trim();
    final first = trimmed.isEmpty ? '?' : trimmed.split(' ').first;

    return Tooltip(
      message: '$first: $tooltip',
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: SizedBox(
          width: 52,
          child: Column(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.18),
                  border: Border.all(color: color, width: 2),
                ),
                child: Text(
                  first.characters.first.toUpperCase(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                first,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall,
              ),
              Text(
                '$score/10',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _AddButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: InkResponse(
      onTap: onTap,
      radius: 26,
      child: SizedBox(
        width: 52,
        child: Column(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.outline, width: 1.5),
              ),
              child: const Icon(Icons.add_rounded, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    ),
  );
}
