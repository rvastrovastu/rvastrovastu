import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/l10n_extension.dart';
import '../../core/theme/app_colors.dart';
import '../../core/time/app_clock_provider.dart';
import '../../core/widgets/celestial_background.dart';
import '../../features/festivals/domain/entities/calendar_observance.dart';
import '../../features/festivals/guide/presentation/puja_guide_route.dart';
import '../../features/festivals/presentation/providers/festival_calendar_provider.dart';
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
import '../sky/sky_providers.dart';
import '../sky/sky_widgets.dart';
import 'today_diya.dart';
import 'today_sky.dart';

/// Today in the App Store pooja app. A living sky at the top (the real
/// sunrise, sunset and tithi where the user is), a diya to light, the
/// countdown to the next festival, the family's dates, booking a pandit,
/// the home's Vastu and shortcuts. Nothing here is a reading or a
/// prediction.
class PoojaTodayPage extends ConsumerWidget {
  const PoojaTodayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(appClockProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: CelestialBackground(
        starCoverage: 0.2,
        child: RefreshIndicator(
          edgeOffset: MediaQuery.paddingOf(context).top,
          onRefresh: () async {
            ref.invalidate(dailyPanchangProvider);
            ref.invalidate(panditHubBookingsProvider);
            ref.invalidate(familyDatesProvider);
            ref.invalidate(skyFactsProvider);
          },
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(child: TodaySky(now: now)),
              const SliverPadding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate.fixed([
                    // A pooja booked for this week (nothing otherwise).
                    PanditTodayCard(),
                    TodayDiyaCard(),
                    SizedBox(height: 16),
                    _FestivalCountdown(),
                    SizedBox(height: 16),
                    SkyTodayCard(),
                    SizedBox(height: 22),
                    _FamilyStrip(),
                    SizedBox(height: 22),
                    _PanditBanner(),
                    SizedBox(height: 14),
                    _VastuCard(),
                    SizedBox(height: 14),
                    ReminderPromptCard(),
                    SizedBox(height: 22),
                    _Explore(),
                    SizedBox(height: 32),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- shared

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

// ---------------------------------------------------------------- festival

/// The next big festival as a festive card: a marigold toran across the
/// top, the days left set large, and the two things to do about it.
class _FestivalCountdown extends ConsumerWidget {
  const _FestivalCountdown();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = PoojaText.of(context);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final festivals =
        ref.watch(upcomingFestivalsProvider).value?.observances ?? const [];
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final next = festivals
        .where((o) => o.id.isMajorFestival && !o.date.isBefore(start))
        .firstOrNull;
    if (next == null) return const SizedBox.shrink();

    final days = _daysUntil(next.date);
    final name = l10n.festivalName(next.id.name);

    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4A1838), Color(0xFF7C2A35), Color(0xFFB4502E)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              bottom: -30,
              child: Icon(
                Icons.brightness_7_rounded,
                size: 170,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 34,
              child: CustomPaint(painter: _ToranPainter()),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 40, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 88,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: Colors.black.withValues(alpha: 0.22),
                          border: Border.all(
                            color: AppColors.primaryLight.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              days == 0 ? t.festivalIsToday : '$days',
                              style:
                                  (days == 0
                                          ? theme.textTheme.titleLarge
                                          : theme.textTheme.displaySmall)
                                      ?.copyWith(
                                        color: AppColors.primaryLight,
                                        fontWeight: FontWeight.w900,
                                        height: 1,
                                      ),
                            ),
                            if (days > 0) ...[
                              const SizedBox(height: 4),
                              Text(
                                days == 1 ? t.daysToGoOne : t.daysToGo,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.nextFestival.toUpperCase(),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.primaryLight,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.4,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat.MMMEd(
                                l10n.localeName,
                              ).format(next.date),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.75),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () =>
                              context.push(pujaGuidePath(next.id, next.date)),
                          icon: const Icon(Icons.menu_book_rounded, size: 18),
                          label: Text(t.pujaVidhi),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.onPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => context.go('/pandit/find'),
                          icon: const Icon(
                            Icons.temple_hindu_rounded,
                            size: 18,
                          ),
                          label: Text(
                            t.bookShort,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      ),
                    ],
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

/// A string of marigolds with mango leaves, hung in scallops.
class _ToranPainter extends CustomPainter {
  const _ToranPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const loops = 6;
    final seg = size.width / loops;
    final sag = size.height * 0.55;
    final string = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = const Color(0xFFFFD27A).withValues(alpha: 0.6);
    final path = Path()..moveTo(0, 4);
    for (var i = 0; i < loops; i++) {
      path.quadraticBezierTo(seg * i + seg / 2, 4 + sag * 2, seg * (i + 1), 4);
    }
    canvas.drawPath(path, string);

    final leaf = Paint()..color = const Color(0xFF5FA66A);
    final orange = Paint()..color = const Color(0xFFF28C28);
    final yellow = Paint()..color = const Color(0xFFFFC23D);
    final centre = Paint()..color = const Color(0xFFB4501E);
    for (var i = 0; i < loops; i++) {
      // A leaf hanging at the bottom of each scallop.
      final bottom = Offset(seg * i + seg / 2, 4 + sag);
      canvas.save();
      canvas.translate(bottom.dx, bottom.dy + 7);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 7, height: 15),
        leaf,
      );
      canvas.restore();
      // Marigolds along the string.
      for (final f in [0.25, 0.5, 0.75]) {
        final x = seg * i + seg * f;
        final tt = f;
        final y = 4 + sag * 2 * 2 * tt * (1 - tt);
        final p = f == 0.5 ? orange : yellow;
        canvas.drawCircle(Offset(x, y), 5.2, p);
        canvas.drawCircle(Offset(x, y), 2, centre);
      }
    }
    // Bigger flowers where the scallops meet.
    for (var i = 0; i <= loops; i++) {
      canvas.drawCircle(Offset(seg * i, 4), 6.5, orange);
      canvas.drawCircle(Offset(seg * i, 4), 2.5, centre);
    }
  }

  @override
  bool shouldRepaint(_ToranPainter old) => false;
}

// ---------------------------------------------------------------- family

class _FamilyStrip extends ConsumerWidget {
  const _FamilyStrip();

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
          onAction: () => context.go('/family'),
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

  const _FamilyCard({
    required this.entry,
    required this.next,
    required this.t,
    required this.l10n,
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
          onTap: () => context.go('/family'),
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
                Row(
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
                    const Spacer(),
                    Text(
                      DateFormat.MMMd(l10n.localeName).format(next),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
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

// ---------------------------------------------------------------- pandit

class _PanditBanner extends StatelessWidget {
  const _PanditBanner();

  @override
  Widget build(BuildContext context) {
    final t = PoojaText.of(context);
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.go('/pandit'),
        borderRadius: BorderRadius.circular(26),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFBD98C), AppColors.primary, Color(0xFFD9892A)],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.25),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: -18,
                bottom: -22,
                child: Icon(
                  Icons.temple_hindu_rounded,
                  size: 150,
                  color: AppColors.onPrimary.withValues(alpha: 0.10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.onPrimary.withValues(alpha: 0.12),
                          ),
                          child: const Icon(
                            Icons.temple_hindu_rounded,
                            color: AppColors.onPrimary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            t.panditCardTitle,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.onPrimary,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.only(right: 70),
                      child: Text(
                        t.panditCardBody,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.onPrimary.withValues(alpha: 0.85),
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        color: AppColors.onPrimary,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            t.findPandit,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: AppColors.primaryLight,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: AppColors.primaryLight,
                          ),
                        ],
                      ),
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

// ---------------------------------------------------------------- vastu

class _VastuCard extends ConsumerWidget {
  const _VastuCard();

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

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(
          plan == null ? '/vastu/plans/new' : '/vastu/plans/${plan.id}',
        ),
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(AppColors.surfaceLight, blue, 0.14)!,
                AppColors.surface,
              ],
            ),
            border: Border.all(color: blue.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 64,
                child: score == null
                    ? const CustomPaint(
                        painter: _CompassPainter(blue),
                        child: Center(
                          child: Icon(Icons.home_rounded, color: blue),
                        ),
                      )
                    : CustomPaint(
                        painter: _ScorePainter(score / 100, blue),
                        child: Center(
                          child: Text(
                            '$score',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan == null ? t.homeVastu : t.vastuScoreLabel,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      plan == null ? t.vastuCardSub : plan.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      plan == null ? t.vastuAdd : t.vastuOpen,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: blue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: blue),
            ],
          ),
        ),
      ),
    );
  }
}

/// Eight direction ticks around the house icon, like a Vastu compass.
class _CompassPainter extends CustomPainter {
  final Color color;

  const _CompassPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 3;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = color.withValues(alpha: 0.5),
    );
    canvas.drawCircle(c, r - 8, Paint()..color = color.withValues(alpha: 0.12));
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 - math.pi / 2;
      final long = i.isEven;
      final p1 = c + Offset(math.cos(a), math.sin(a)) * r;
      final p2 = c + Offset(math.cos(a), math.sin(a)) * (r - (long ? 7 : 4));
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..strokeWidth = long ? 2 : 1.2
          ..strokeCap = StrokeCap.round
          ..color = i == 0 ? AppColors.primary : color,
      );
    }
  }

  @override
  bool shouldRepaint(_CompassPainter old) => old.color != color;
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

// ---------------------------------------------------------------- explore

class _Explore extends StatelessWidget {
  const _Explore();

  @override
  Widget build(BuildContext context) {
    final t = PoojaText.of(context);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final items = <(IconData, String, Color, VoidCallback)>[
      (
        Icons.temple_hindu_rounded,
        t.findPandit,
        AppColors.primary,
        () => context.go('/pandit'),
      ),
      (
        Icons.event_available_rounded,
        t.myBookings,
        AppColors.success,
        () => context.push('/pandit/bookings'),
      ),
      (
        Icons.celebration_rounded,
        t.festivals,
        const Color(0xFFF28C5A),
        () => context.go('/festivals'),
      ),
      (
        Icons.access_time_filled_rounded,
        l10n.muhuratPlannerTitle,
        AppColors.accent,
        () => context.push('/muhurat'),
      ),
      (
        Icons.explore_rounded,
        l10n.vastuCompassTitle,
        const Color(0xFF8EC9FF),
        () => context.push('/vastu/compass'),
      ),
      (
        Icons.architecture_rounded,
        t.floorPlan,
        const Color(0xFF8EC9FF),
        () => context.push('/vastu/plans'),
      ),
      (
        Icons.radio_button_checked_rounded,
        t.japaPage,
        AppColors.primary,
        () => context.push('/japa'),
      ),
      (
        Icons.diversity_3_rounded,
        t.tabFamily,
        const Color(0xFFF28DAA),
        () => context.go('/family'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Heading(t.exploreTitle),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          mainAxisSpacing: 10,
          crossAxisSpacing: 8,
          childAspectRatio: 0.78,
          children: [
            for (final (icon, label, color, onTap) in items)
              InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(18),
                child: Column(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            color.withValues(alpha: 0.28),
                            color.withValues(alpha: 0.08),
                          ],
                        ),
                        border: Border.all(
                          color: color.withValues(alpha: 0.4),
                          width: 0.8,
                        ),
                      ),
                      child: Icon(icon, color: color, size: 26),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      label,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
