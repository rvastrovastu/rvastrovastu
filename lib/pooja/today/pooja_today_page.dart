import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/l10n_extension.dart';
import '../../core/theme/app_colors.dart';
import '../../core/time/app_clock_provider.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/celestial_background.dart';
import '../../features/birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../features/festivals/domain/entities/calendar_observance.dart';
import '../../features/festivals/guide/presentation/puja_guide_route.dart';
import '../../features/festivals/presentation/providers/festival_calendar_provider.dart';
import '../../features/home/presentation/widgets/home_festival_card.dart';
import '../../features/home/presentation/widgets/panchang_section.dart';
import '../../features/panchang/presentation/providers/daily_panchang_provider.dart';
import '../../features/pandit/presentation/pandit_hub_page.dart'
    show panditHubBookingsProvider;
import '../../features/pandit/presentation/widgets/pandit_links.dart'
    show PanditTodayCard;
import '../../features/reminders/presentation/widgets/reminder_prompt_card.dart';
import '../../features/vastu/layout/domain/vastu_analysis.dart';
import '../../features/vastu/layout/presentation/vastu_layout_providers.dart';
import '../../l10n/app_localizations.dart';
import '../family/family_date.dart';
import '../family/family_dates_providers.dart';
import '../pooja_text.dart';
import '../sadhana/sadhana_providers.dart';

/// Today in the App Store pooja app, in the same "celestial" look as the
/// full app's Today: night-sky background, marigold accents, the same
/// Panchang card with the moon. Then the family's next pooja, daily
/// sadhana, the next festival, family dates, the home's Vastu, booking a
/// pandit and shortcuts. Nothing here is a reading or a prediction.
class PoojaTodayPage extends ConsumerWidget {
  const PoojaTodayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(appClockProvider);
    final t = PoojaText.of(context);
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: CelestialBackground(
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(dailyPanchangProvider);
              ref.invalidate(panditHubBookingsProvider);
              ref.invalidate(familyDatesProvider);
            },
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(child: _Header(now: now)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                  sliver: SliverList.list(
                    children: [
                      // A pooja booked for this week (renders nothing
                      // otherwise).
                      const PanditTodayCard(),
                      PanchangSection(now: now),
                      const SizedBox(height: 14),
                      const _SadhanaCard(),
                      const SizedBox(height: 14),
                      const HomeFestivalCard(),
                      const SizedBox(height: 14),
                      const _FamilyCard(),
                      const SizedBox(height: 14),
                      const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _VastuTile()),
                          SizedBox(width: 12),
                          Expanded(child: _PanditTile()),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const ReminderPromptCard(),
                      const SizedBox(height: 18),
                      Text(l10n.homeExplore, style: theme.textTheme.titleLarge),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
                SliverToBoxAdapter(
                  child: _Shortcuts(t: t, l10n: l10n),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 28)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- header

class _Header extends ConsumerWidget {
  final DateTime now;

  const _Header({required this.now});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final t = PoojaText.of(context);
    final name = ref.watch(birthProfileProvider)?.name.trim().split(' ').first;
    final hour = now.hour;
    final greeting = hour < 12
        ? l10n.homeGreetingMorning
        : hour < 17
        ? l10n.homeGreetingAfternoon
        : hour < 21
        ? l10n.homeGreetingEvening
        : l10n.homeGreetingNight;

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 14, 14, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const AppLogo(size: 32),
                    const SizedBox(width: 10),
                    Text(
                      'RV VASTU',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.8,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  name == null || name.isEmpty ? greeting : '$greeting,',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                if (name != null && name.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 5),
                Text(
                  DateFormat.yMMMMEEEEd(l10n.localeName).format(now),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton.filledTonal(
                tooltip: l10n.homeLanguage,
                onPressed: () => context.push('/language?edit=true'),
                icon: const Icon(Icons.language),
              ),
              const SizedBox(height: 4),
              IconButton(
                tooltip: t.reminders,
                onPressed: () => context.push('/reminders'),
                icon: const Icon(Icons.notifications_none_rounded),
              ),
              IconButton(
                tooltip: t.account,
                onPressed: () => context.push('/account?next=/home'),
                icon: const Icon(Icons.account_circle_outlined),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- shared

/// The full app's hero gradient: raised indigo with a marigold hairline.
BoxDecoration _heroDecoration({Color? glow}) => BoxDecoration(
  borderRadius: BorderRadius.circular(20),
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color.lerp(AppColors.surfaceLight, glow ?? AppColors.primary, 0.10)!,
      AppColors.surface,
    ],
  ),
  border: Border.all(
    color: (glow ?? AppColors.primary).withValues(alpha: 0.45),
    width: 0.8,
  ),
);

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Color color;

  const _SectionTitle({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.16),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

// ---------------------------------------------------------------- sadhana

class _SadhanaCard extends ConsumerWidget {
  const _SadhanaCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = PoojaText.of(context);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final log = ref.watch(sadhanaProvider).value;
    final today = DateTime.now();
    final done = log?.on(today) ?? const <SadhanaItem>{};
    final streak = log?.streak(today) ?? 0;
    final notifier = ref.read(sadhanaProvider.notifier);
    final total = SadhanaItem.values.length;

    final festivals =
        ref.watch(upcomingFestivalsProvider).value?.observances ?? const [];
    final start = DateTime(today.year, today.month, today.day);
    final nextFestival = festivals
        .where((o) => o.id.isMajorFestival && !o.date.isBefore(start))
        .firstOrNull;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: _heroDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _ProgressRing(done: done.length, total: total),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.sadhanaTitle,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      done.length == total ? t.allDone : t.sadhanaSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _StreakChip(text: t.streak(streak), lit: streak > 0),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _RitualTile(
                  icon: Icons.radio_button_checked_rounded,
                  label: t.japaShort,
                  done: done.contains(SadhanaItem.japa),
                  onTap: () => context.push('/japa'),
                  onLongPress: () => notifier.set(
                    SadhanaItem.japa,
                    !done.contains(SadhanaItem.japa),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _RitualTile(
                  icon: Icons.local_fire_department_rounded,
                  label: t.diyaShort,
                  done: done.contains(SadhanaItem.diya),
                  onTap: () => notifier.set(
                    SadhanaItem.diya,
                    !done.contains(SadhanaItem.diya),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _RitualTile(
                  icon: Icons.menu_book_rounded,
                  label: nextFestival == null
                      ? t.vidhiShort
                      : l10n.festivalName(nextFestival.id.name),
                  done: done.contains(SadhanaItem.vidhi),
                  onTap: () {
                    notifier.set(SadhanaItem.vidhi, true);
                    context.push(
                      nextFestival == null
                          ? '/festivals'
                          : pujaGuidePath(nextFestival.id, nextFestival.date),
                    );
                  },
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
    );
  }
}

class _ProgressRing extends StatelessWidget {
  final int done;
  final int total;

  const _ProgressRing({required this.done, required this.total});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 66,
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: total == 0 ? 0 : done / total),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => CustomPaint(
        painter: _RingPainter(value),
        child: Center(
          child: Text(
            '$done/$total',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.primaryLight,
            ),
          ),
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  final double progress;

  _RingPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final inner = rect.deflate(5);
    canvas.drawArc(
      inner,
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..color = AppColors.outline,
    );
    if (progress <= 0) return;
    canvas.drawArc(
      inner,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 7
        ..shader = const SweepGradient(
          colors: [AppColors.primaryLight, AppColors.primary],
        ).createShader(inner),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

class _StreakChip extends StatelessWidget {
  final String text;
  final bool lit;

  const _StreakChip({required this.text, required this.lit});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      color: lit
          ? AppColors.primary.withValues(alpha: 0.16)
          : AppColors.surfaceLight,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.local_fire_department_rounded,
          size: 16,
          color: lit ? AppColors.primary : AppColors.textMuted,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: lit ? AppColors.primaryLight : AppColors.textSecondary,
          ),
        ),
      ],
    ),
  );
}

class _RitualTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool done;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _RitualTile({
    required this.icon,
    required this.label,
    required this.done,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      checked: done,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: done
                  ? AppColors.success.withValues(alpha: 0.14)
                  : AppColors.background.withValues(alpha: 0.45),
              border: Border.all(
                color: done
                    ? AppColors.success.withValues(alpha: 0.6)
                    : AppColors.outline,
                width: 0.8,
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: done
                        ? null
                        : const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.surfaceLight, AppColors.surface],
                          ),
                    color: done ? AppColors.success : null,
                    border: done
                        ? null
                        : Border.all(
                            color: AppColors.primary.withValues(alpha: 0.5),
                            width: 0.8,
                          ),
                  ),
                  child: Icon(
                    done ? Icons.check_rounded : icon,
                    size: 22,
                    color: done ? AppColors.background : AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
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

// ---------------------------------------------------------------- family

class _FamilyCard extends ConsumerWidget {
  const _FamilyCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = PoojaText.of(context);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final upcoming = ref.watch(upcomingFamilyDatesProvider).value ?? const [];
    final limit = DateTime.now().add(const Duration(days: 60));
    final soon = [
      for (final u in upcoming)
        if (u.next != null && u.next!.isBefore(limit)) u,
    ].take(3).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 10, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle(
              icon: Icons.diversity_3_rounded,
              title: t.familyComingUp,
              subtitle: t.familyDatesHint,
              color: AppColors.accent,
              trailing: TextButton(
                onPressed: () => context.go('/family'),
                child: Text(t.seeAll),
              ),
            ),
            const SizedBox(height: 10),
            if (soon.isEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(
                  t.familyEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => context.push('/family/date'),
                icon: const Icon(Icons.add_rounded),
                label: Text(t.addDate),
              ),
            ] else
              for (final u in soon)
                _FamilyDateRow(entry: u.entry, next: u.next!, t: t, l10n: l10n),
          ],
        ),
      ),
    );
  }
}

class _FamilyDateRow extends StatelessWidget {
  final FamilyDate entry;
  final DateTime next;
  final PoojaText t;
  final AppLocalizations l10n;

  const _FamilyDateRow({
    required this.entry,
    required this.next,
    required this.t,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = DateTime.now();
    final days = DateTime(
      next.year,
      next.month,
      next.day,
    ).difference(DateTime(today.year, today.month, today.day)).inDays;
    final soon = days <= 7;

    return InkWell(
      onTap: () => context.go('/family'),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 50,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: soon
                    ? AppColors.primary.withValues(alpha: 0.16)
                    : AppColors.surfaceLight,
                border: Border.all(
                  color: soon
                      ? AppColors.primary.withValues(alpha: 0.5)
                      : AppColors.outline,
                  width: 0.8,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    DateFormat.MMM(l10n.localeName).format(next).toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: soon ? AppColors.primary : AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${next.day}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.person,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${t.kindName(entry.kind.name)} · ${t.inDays(days)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- tiles

class _VastuTile extends ConsumerWidget {
  const _VastuTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = PoojaText.of(context);
    final theme = Theme.of(context);
    final plan =
        (ref.watch(vastuLayoutsProvider).value ?? const []).firstOrNull;
    int? score;
    if (plan != null) {
      try {
        score = VastuAnalysis.of(plan).score;
      } catch (_) {}
    }
    const blue = Color(0xFF8EC9FF);

    return _Tile(
      glow: blue,
      onTap: () => context.push(
        plan == null ? '/vastu/plans/new' : '/vastu/plans/${plan.id}',
      ),
      children: [
        SizedBox.square(
          dimension: 54,
          child: score == null
              ? Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: blue.withValues(alpha: 0.14),
                  ),
                  child: const Icon(Icons.home_work_rounded, color: blue),
                )
              : CustomPaint(
                  painter: _ScorePainter(score / 100, blue),
                  child: Center(
                    child: Text(
                      '$score',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 10),
        Text(
          score == null ? t.homeVastu : t.vastuScoreLabel,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          plan == null ? t.vastuEmpty : plan.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          plan == null ? t.vastuAdd : t.vastuOpen,
          style: theme.textTheme.labelLarge?.copyWith(color: blue),
        ),
      ],
    );
  }
}

class _PanditTile extends StatelessWidget {
  const _PanditTile();

  @override
  Widget build(BuildContext context) {
    final t = PoojaText.of(context);
    final theme = Theme.of(context);
    return _Tile(
      glow: AppColors.primary,
      onTap: () => context.go('/pandit'),
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryLight, AppColors.primary],
            ),
          ),
          child: const Icon(
            Icons.temple_hindu_rounded,
            color: AppColors.onPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          t.panditCardTitle,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          t.welcomePoint1,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          t.findPandit,
          style: theme.textTheme.labelLarge?.copyWith(color: AppColors.primary),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  final Color glow;
  final VoidCallback onTap;
  final List<Widget> children;

  const _Tile({
    required this.glow,
    required this.onTap,
    required this.children,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        height: 172,
        padding: const EdgeInsets.all(14),
        decoration: _heroDecoration(glow: glow),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    ),
  );
}

class _ScorePainter extends CustomPainter {
  final double progress;
  final Color color;

  _ScorePainter(this.progress, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final inner = (Offset.zero & size).deflate(4);
    canvas.drawArc(
      inner,
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = AppColors.outline,
    );
    canvas.drawArc(
      inner,
      -math.pi / 2,
      2 * math.pi * progress.clamp(0, 1),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 6
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_ScorePainter old) =>
      old.progress != progress || old.color != color;
}

// ---------------------------------------------------------------- shortcuts

class _Shortcuts extends StatelessWidget {
  final PoojaText t;
  final AppLocalizations l10n;

  const _Shortcuts({required this.t, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String, VoidCallback, bool)>[
      (
        Icons.temple_hindu_rounded,
        t.findPandit,
        () => context.go('/pandit'),
        true,
      ),
      (
        Icons.event_available_rounded,
        t.myBookings,
        () => context.push('/pandit/bookings'),
        false,
      ),
      (
        Icons.celebration_outlined,
        t.festivals,
        () => context.go('/festivals'),
        false,
      ),
      (
        Icons.calendar_month,
        l10n.muhuratPlannerTitle,
        () => context.push('/muhurat'),
        false,
      ),
      (
        Icons.explore_outlined,
        l10n.vastuCompassTitle,
        () => context.push('/vastu/compass'),
        false,
      ),
      (
        Icons.architecture_rounded,
        t.floorPlan,
        () => context.push('/vastu/plans'),
        false,
      ),
      (
        Icons.radio_button_checked_rounded,
        t.japaPage,
        () => context.push('/japa'),
        false,
      ),
      (
        Icons.diversity_3_rounded,
        t.tabFamily,
        () => context.go('/family'),
        false,
      ),
    ];

    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, i) {
          final (icon, label, onTap, highlight) = items[i];
          return SizedBox(
            width: 80,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: highlight
                              ? const [
                                  AppColors.primaryLight,
                                  AppColors.primary,
                                ]
                              : const [
                                  AppColors.surfaceLight,
                                  AppColors.surface,
                                ],
                        ),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.5),
                          width: 0.8,
                        ),
                      ),
                      child: Icon(
                        icon,
                        size: 24,
                        color: highlight
                            ? AppColors.onPrimary
                            : AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
