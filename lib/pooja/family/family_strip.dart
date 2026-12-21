import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/l10n_extension.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../pooja_text.dart';
import 'family_date.dart';
import 'family_dates_providers.dart';

/// "Coming up for your family": the next shraddh, tithi birthdays,
/// anniversaries and samskaras as a row of cards, or an invitation to add
/// the first one. On Today in both apps.
class FamilyComingUpStrip extends ConsumerWidget {
  /// Push the family screens instead of switching to the Family tab (the
  /// main app has no Family tab).
  final bool push;

  const FamilyComingUpStrip({super.key, this.push = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = PoojaText.of(context);
    final l10n = context.l10n;
    final upcoming = ref.watch(upcomingFamilyDatesProvider).value ?? const [];
    final soon = [
      for (final u in upcoming)
        if (u.next != null) u,
    ].take(8).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Heading(
          t.familyComingUp,
          action: soon.isEmpty ? null : t.seeAll,
          onAction: () => push ? context.push('/family') : context.go('/family'),
        ),
        if (soon.isEmpty)
          _FamilyInvite(t: t)
        else
          SizedBox(
            height: 168,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: soon.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) => i == soon.length
                  ? _AddDateCard(t: t)
                  : _FamilyCard(
                      entry: soon[i].entry,
                      next: soon[i].next!,
                      t: t,
                      l10n: l10n,
                      push: push,
                    ),
            ),
          ),
      ],
    );
  }
}

(Color, IconData) _kindStyle(FamilyDateKind kind) => switch (kind) {
  FamilyDateKind.shraddh => (AppColors.accent, Icons.spa_rounded),
  FamilyDateKind.birthday => (AppColors.primary, Icons.cake_rounded),
  FamilyDateKind.anniversary => (
    const Color(0xFFF28DAA),
    Icons.favorite_rounded,
  ),
  FamilyDateKind.samskara => (AppColors.success, Icons.child_care_rounded),
  FamilyDateKind.other => (const Color(0xFF8EC9FF), Icons.event_rounded),
};

class _FamilyCard extends StatelessWidget {
  final FamilyDate entry;
  final DateTime next;
  final PoojaText t;
  final AppLocalizations l10n;
  final bool push;

  const _FamilyCard({
    required this.entry,
    required this.next,
    required this.t,
    required this.l10n,
    required this.push,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (color, icon) = _kindStyle(entry.kind);
    final days = _daysUntil(next);
    final soon = days <= 7;
    final initial = entry.person.trim().isEmpty
        ? '?'
        : entry.person.trim().characters.first.toUpperCase();

    return SizedBox(
      width: 148,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => push ? context.push('/family') : context.go('/family'),
          borderRadius: BorderRadius.circular(22),
          child: Ink(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(AppColors.surfaceLight, color, 0.16)!,
                  AppColors.surface,
                ],
              ),
              border: Border.all(
                color: color.withValues(alpha: soon ? 0.8 : 0.35),
                width: soon ? 1.2 : 0.8,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: color.withValues(alpha: 0.22),
                      child: Text(
                        initial,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                          border: Border.all(
                            color: AppColors.surface,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          icon,
                          size: 11,
                          color: AppColors.background,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  entry.person,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  t.kindName(entry.kind.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                // Long words ("In 3 days" in Malayalam) shrink to fit the
                // card instead of spilling over.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: soon
                              ? color
                              : Colors.white.withValues(alpha: 0.08),
                        ),
                        child: Text(
                          t.inDays(days),
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: soon
                                ? AppColors.background
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        DateFormat.MMMd(l10n.localeName).format(next),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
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

class _AddDateCard extends StatelessWidget {
  final PoojaText t;

  const _AddDateCard({required this.t});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 110,
    child: Material(
      color: Colors.white.withValues(alpha: 0.03),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.45)),
      ),
      child: InkWell(
        onTap: () => context.push('/family/date'),
        borderRadius: BorderRadius.circular(22),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.16),
              ),
              child: const Icon(Icons.add_rounded, color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            Text(
              t.familyAddShort,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.primaryLight,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _FamilyInvite extends StatelessWidget {
  final PoojaText t;

  const _FamilyInvite({required this.t});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: AppColors.surface,
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          for (final (i, kind) in const [
            FamilyDateKind.shraddh,
            FamilyDateKind.birthday,
            FamilyDateKind.samskara,
          ].indexed)
            Transform.translate(
              offset: Offset(-10.0 * i, 0),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.surface,
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: _kindStyle(kind).$1.withValues(alpha: 0.25),
                  child: Icon(
                    _kindStyle(kind).$2,
                    size: 16,
                    color: _kindStyle(kind).$1,
                  ),
                ),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.familyEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: () => context.push('/family/date'),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(t.addDate),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const _Heading(this.title, {this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 10),
    child: Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
            child: Text(action!),
          ),
      ],
    ),
  );
}

int _daysUntil(DateTime date) {
  final now = DateTime.now();
  return DateTime(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime(now.year, now.month, now.day)).inDays;
}
