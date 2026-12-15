import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../pooja/pooja_text.dart';
import '../../../birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../../daily_loop/presentation/daily_loop_providers.dart';
import '../../../daily_loop/presentation/widgets/family_day_card.dart';
import '../../../festivals/guide/presentation/puja_guide_route.dart';
import '../../../festivals/presentation/providers/festival_calendar_provider.dart';
import '../../../festivals/presentation/widgets/observance_tile.dart';

/// "For you": one swipeable row of short cards, each opening its own page.
/// The next festival and the user's next dasha change come first when
/// there are any; the year ahead, the next 7 days and Vastu are always
/// there.
class HomeForYouRow extends ConsumerWidget {
  const HomeForYouRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final t = PoojaText.of(context);
    final cards = <_Card>[];

    final calendar = ref.watch(upcomingAllFestivalsProvider).value;
    if (calendar != null) {
      final today = ref.watch(festivalTodayProvider);
      final region = ref.watch(festivalRegionProvider).value;
      final next = calendar.nextFestivals(today, region);
      if (next.isNotEmpty) {
        final first = next.first;
        cards.add(
          _Card(
            icon: observanceIcon(first.id),
            tint: const Color(0xFFF29AB8),
            tag: l10n.festivalNextUp,
            title: l10n.festivalName(first.id.name),
            cta: relativeDayLabel(l10n, today, first.date),
            onTap: () => context.push(pujaGuidePath(first.id, first.date)),
          ),
        );
      }
    }

    final profile = ref.watch(birthProfileProvider);
    if (profile != null) {
      final family = ref.watch(familyDaysProvider).value ?? const [];
      for (final member in family) {
        final change = member.nextChange;
        if (member.profile.id == profile.id && change != null) {
          cards.add(
            _Card(
              icon: Icons.timelapse_rounded,
              tint: AppColors.accent,
              tag: l10n.dasha,
              title: dashaChangeLine(l10n, change),
              onTap: () => context.go('/kundali'),
            ),
          );
        }
      }
    }

    cards.addAll([
      _Card(
        icon: Icons.cake_outlined,
        tint: AppColors.primary,
        tag: l10n.varshphalTitle,
        title: l10n.varshphalSubtitle,
        onTap: () => context.push('/varshphal'),
      ),
      _Card(
        icon: Icons.date_range_rounded,
        tint: AppColors.success,
        tag: l10n.planNext7Days,
        title: l10n.weekAheadCardSub,
        onTap: () => context.push('/week-ahead'),
      ),
      _Card(
        icon: Icons.explore_outlined,
        tint: const Color(0xFF8EC9FF),
        tag: t.homeVastu,
        title: t.vastuCardSub,
        onTap: () => context.go('/vastu'),
      ),
    ]);

    // No heading: the card above is already "Today for you", and each card
    // here names itself.
    return SizedBox(
      height: 136,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) => cards[index],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final IconData icon;
  final Color tint;
  final String tag;
  final String title;
  final String? cta;
  final VoidCallback onTap;

  const _Card({
    required this.icon,
    required this.tint,
    required this.tag,
    required this.title,
    required this.onTap,
    this.cta,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: 220,
      child: Material(
        color: tint.withValues(alpha: 0.10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: tint.withValues(alpha: 0.4)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 16, color: tint),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        tag.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: tint,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                ),
                Row(
                  children: [
                    if (cta case final label?)
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: tint,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    Icon(Icons.arrow_forward_rounded, size: 18, color: tint),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
