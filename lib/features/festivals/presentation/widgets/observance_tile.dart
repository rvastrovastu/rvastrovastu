import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../pandit/domain/pandit_suggestions.dart';
import '../../../pandit/presentation/widgets/pandit_links.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/calendar_observance.dart';
import '../../domain/entities/indian_region.dart';
import '../../guide/presentation/puja_guide_route.dart';

IconData observanceIcon(ObservanceId id) {
  switch (id.category) {
    case ObservanceCategory.festival:
      return Icons.celebration_outlined;
    case ObservanceCategory.ekadashi:
      return Icons.spa_outlined;
    case ObservanceCategory.fullNewMoon:
      return id == ObservanceId.purnima
          ? Icons.brightness_1_outlined
          : Icons.brightness_2_outlined;
    case ObservanceCategory.vrat:
      return Icons.local_florist_outlined;
    case ObservanceCategory.regional:
      return Icons.temple_hindu_outlined;
    case ObservanceCategory.otherFaiths:
      return switch (id.faith!) {
        Faith.islam => Icons.mosque_outlined,
        Faith.christianity => Icons.church_outlined,
        Faith.buddhism => Icons.temple_buddhist_outlined,
        Faith.zoroastrianism => Icons.local_fire_department_outlined,
        Faith.sikhism || Faith.jainism => Icons.self_improvement,
      };
  }
}

/// The states a regional festival is celebrated in, shortest first:
/// "Kerala", or "Odisha, West Bengal +2 more".
String regionsLabel(AppLocalizations l10n, Set<IndianRegion> regions) {
  final names = [for (final r in regions) l10n.indianRegion(r.name)];
  if (names.length <= 2) return names.join(', ');
  return '${names.take(2).join(', ')} '
      '${l10n.festivalMoreStates(names.length - 2)}';
}

/// Days from [today] to [date], both date-only.
int daysUntil(DateTime today, DateTime date) => DateTime.utc(
  date.year,
  date.month,
  date.day,
).difference(DateTime.utc(today.year, today.month, today.day)).inDays;

String relativeDayLabel(AppLocalizations l10n, DateTime today, DateTime date) {
  final days = daysUntil(today, date);
  if (days == 0) return l10n.festivalToday;
  if (days == 1) return l10n.festivalTomorrow;
  return l10n.festivalInDays(days);
}

class ObservanceTile extends StatelessWidget {
  final CalendarObservance observance;
  final DateTime today;

  const ObservanceTile({
    super.key,
    required this.observance,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final isMajor = observance.id.isMajorFestival;
    final isPast = observance.date.isBefore(today);
    final days = daysUntil(today, observance.date);

    final weekday = DateFormat.E(l10n.localeName).format(observance.date);
    final subtitle = <String>[
      weekday,
      if (observance.id.isRegional)
        regionsLabel(l10n, observance.id.regions)
      else if (observance.id.faith != null)
        l10n.festivalFaith(observance.id.faith!.name)
      else if (observance.isShukla != null)
        l10n.festivalPaksha(observance.isShukla! ? 'shukla' : 'krishna'),
    ].join(' · ');

    return Opacity(
      opacity: isPast ? 0.55 : 1,
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          onTap: () =>
              context.push(pujaGuidePath(observance.id, observance.date)),
          leading: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isMajor
                  ? colors.primary.withValues(alpha: 0.18)
                  : colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${observance.date.day}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isMajor ? colors.primary : null,
                  ),
                ),
                Icon(
                  observanceIcon(observance.id),
                  size: 14,
                  color: isMajor ? colors.primary : colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
          title: Text(
            l10n.festivalName(observance.id.name),
            style: TextStyle(
              fontWeight: isMajor ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          subtitle: Text(subtitle),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (days >= 0 && days <= 7)
                Chip(
                  label: Text(relativeDayLabel(l10n, today, observance.date)),
                  visualDensity: VisualDensity.compact,
                ),
              if (days >= 0 && poojaForObservance(observance.id) != null)
                Consumer(
                  builder: (context, ref, _) => IconButton(
                    key: ValueKey(
                      'observanceBook_${observance.id.name}_${observance.date.day}',
                    ),
                    tooltip: l10n.panditLinkBookForDay,
                    onPressed: () => openPanditsFor(
                      context,
                      ref,
                      poojaForObservance(observance.id)!,
                    ),
                    icon: const Icon(Icons.temple_hindu_outlined, size: 20),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Highlight card for the next festival day, used on the calendar page and
/// on Today. When several festivals fall on that day, each gets its own
/// row; tapping one opens its page.
class NextFestivalCard extends StatelessWidget {
  /// Festivals on the same date, most prominent first. Not empty.
  final List<CalendarObservance> observances;
  final DateTime today;
  final ValueChanged<CalendarObservance>? onTap;

  const NextFestivalCard({
    super.key,
    required this.observances,
    required this.today,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final first = observances.first;
    final date = DateFormat.MMMEd(l10n.localeName).format(first.date);
    final single = observances.length == 1;

    String? tag(CalendarObservance o) {
      if (o.id.isRegional) return regionsLabel(l10n, o.id.regions);
      if (o.id.faith != null) return l10n.festivalFaith(o.id.faith!.name);
      return null;
    }

    final header = Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.festivalNextUp, style: theme.textTheme.labelMedium),
              Text(date, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        Text(
          relativeDayLabel(l10n, today, first.date),
          style: theme.textTheme.titleSmall?.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );

    Widget row(CalendarObservance o) {
      final subtitle = tag(o);
      return InkWell(
        key: ValueKey('nextFestival_${o.id.name}'),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap == null ? null : () => onTap!(o),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Icon(
                observanceIcon(o.id),
                size: single ? 36 : 26,
                color: colors.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.festivalName(o.id.name),
                      style:
                          (single
                                  ? theme.textTheme.titleLarge
                                  : theme.textTheme.titleMedium)
                              ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (subtitle != null)
                      Text(subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.chevron_right,
                  color: colors.onSurface.withValues(alpha: 0.5),
                ),
            ],
          ),
        ),
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 12, 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colors.primary.withValues(alpha: 0.22),
              colors.secondary.withValues(alpha: 0.12),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            const SizedBox(height: 6),
            for (final o in observances) row(o),
          ],
        ),
      ),
    );
  }
}
