import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../pooja/pooja_text.dart';
import '../../../birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../../daily_loop/presentation/daily_loop_providers.dart';
import '../../../daily_loop/presentation/widgets/family_day_card.dart';
import '../../../festivals/guide/presentation/puja_guide_route.dart';
import '../../../festivals/presentation/providers/festival_calendar_provider.dart';
import '../../../festivals/presentation/widgets/observance_tile.dart';
import '../../../horoscope/presentation/providers/week_ahead_provider.dart';
import '../../../your_day/domain/day_strength.dart';

/// "Today for you": one swipeable row of rich cards, each with its own
/// colours and a small picture that says what it is at a glance:
/// - the next festival, with a countdown badge;
/// - the user's next dasha change, with a countdown badge;
/// - Varshphal, with a ring showing how far into their birthday year they
///   are;
/// - the next 7 days, as seven bars coloured by each day's score;
/// - Vastu, with a compass pointing north-east.
class HomeForYouRow extends ConsumerWidget {
  const HomeForYouRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final t = PoojaText.of(context);
    final theme = Theme.of(context);
    final today = ref.watch(festivalTodayProvider);
    final cards = <Widget>[];

    final calendar = ref.watch(upcomingAllFestivalsProvider).value;
    if (calendar != null) {
      final region = ref.watch(festivalRegionProvider).value;
      final next = calendar.nextFestivals(today, region);
      if (next.isNotEmpty) {
        final first = next.first;
        cards.add(
          _RichCard(
            look: _Look.festival,
            tag: l10n.festivalNextUp,
            title: l10n.festivalName(first.id.name),
            line: DateFormat.MMMEd(l10n.localeName).format(first.date),
            cta: relativeDayLabel(l10n, today, first.date),
            art: _Countdown(
              days: _daysBetween(today, first.date),
              icon: observanceIcon(first.id),
              look: _Look.festival,
            ),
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
            _RichCard(
              look: _Look.dasha,
              tag: l10n.dasha,
              title: dashaChangeLine(l10n, change),
              cta: l10n.homeViewDasha,
              art: _Countdown(
                days: _daysBetween(today, change.date),
                icon: Icons.timelapse_rounded,
                look: _Look.dasha,
              ),
              onTap: () => context.go('/kundali'),
            ),
          );
        }
      }

      // Varshphal: the birthday year running now.
      final birth = profile.dateOfBirth;
      var start = DateTime(today.year, birth.month, birth.day);
      if (start.isAfter(today)) {
        start = DateTime(today.year - 1, birth.month, birth.day);
      }
      final end = DateTime(start.year + 1, birth.month, birth.day);
      final progress =
          today.difference(start).inDays / end.difference(start).inDays;
      cards.add(
        _RichCard(
          look: _Look.year,
          tag: l10n.varshphalTitle,
          big: '${start.year}–${(start.year + 1) % 100}',
          title: l10n.varshphalSubtitle,
          art: _YearRing(progress: progress.clamp(0.0, 1.0)),
          onTap: () => context.push('/varshphal'),
        ),
      );
    }

    // The next 7 days as bars, once the readings are in.
    final week = profile == null ? null : ref.watch(weekAheadProvider(7)).value;
    cards.add(
      _RichCard(
        look: _Look.week,
        tag: l10n.planNext7Days,
        title: l10n.weekAheadCardSub,
        below: week == null || week.isEmpty
            ? null
            : _WeekBars(
                days: [
                  for (final d in week)
                    (date: d.date, score: d.strength.score, verdict: d.verdict),
                ],
                locale: l10n.localeName,
              ),
        art: week == null || week.isEmpty
            ? const _IconArt(icon: Icons.date_range_rounded, look: _Look.week)
            : null,
        onTap: () => context.push('/week-ahead'),
      ),
    );

    cards.add(
      _RichCard(
        look: _Look.vastu,
        tag: t.homeVastu,
        title: t.vastuCardSub,
        art: const _Compass(),
        onTap: () => context.go('/vastu'),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.todayForYouTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            // A hint that the row slides.
            const Icon(
              Icons.swipe_left_rounded,
              size: 16,
              color: AppColors.textMuted,
            ),
            const SizedBox(width: 4),
            Text(
              '${cards.length}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Edge to edge: the cards slide out under the screen's sides.
        LayoutBuilder(
          builder: (context, box) => SizedBox(
            height: _RichCard.height,
            child: OverflowBox(
              maxWidth: box.maxWidth + 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: cards.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) => cards[index],
              ),
            ),
          ),
        ),
      ],
    );
  }

  static int _daysBetween(DateTime from, DateTime to) => DateTime(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime(from.year, from.month, from.day)).inDays;
}

/// Each card's gradient and accent.
enum _Look {
  festival(Color(0xFF5A1E3C), Color(0xFF9A4A1E), Color(0xFFFFC56B)),
  dasha(Color(0xFF2E1A52), Color(0xFF6A2A5E), Color(0xFFF7A8C4)),
  year(Color(0xFF15123F), Color(0xFF3A2A7A), Color(0xFFF7C76A)),
  week(Color(0xFF0E2E2C), Color(0xFF16524A), Color(0xFF7FE0B0)),
  vastu(Color(0xFF0E1E46), Color(0xFF1D4A7E), Color(0xFF8EC9FF));

  final Color from;
  final Color to;
  final Color accent;

  const _Look(this.from, this.to, this.accent);
}

class _RichCard extends StatelessWidget {
  static const height = 158.0;

  final _Look look;
  final String tag;
  final String title;

  /// A large headline above the title, such as "2026–27".
  final String? big;

  /// A small line under the title, such as a date.
  final String? line;
  final String? cta;

  /// The picture on the right.
  final Widget? art;

  /// A picture across the bottom instead, such as the week's bars.
  final Widget? below;
  final VoidCallback onTap;

  const _RichCard({
    required this.look,
    required this.tag,
    required this.title,
    required this.onTap,
    this.big,
    this.line,
    this.cta,
    this.art,
    this.below,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: 268,
      child: Material(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: look.accent.withValues(alpha: 0.35)),
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [look.from, look.to],
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                // A soft glow behind the picture.
                Positioned(
                  right: -30,
                  top: -30,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          look.accent.withValues(alpha: 0.28),
                          look.accent.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tag.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: look.accent,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  if (big case final headline?)
                                    ShaderMask(
                                      shaderCallback: (r) => LinearGradient(
                                        colors: [Colors.white, look.accent],
                                      ).createShader(r),
                                      child: Text(
                                        headline,
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w800,
                                              height: 1.05,
                                            ),
                                      ),
                                    ),
                                  // Gives way rather than spilling over
                                  // in scripts with taller letters.
                                  Flexible(
                                    child: Text(
                                      title,
                                      maxLines: big == null ? 3 : 2,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          // Long titles a size smaller, so
                                          // they fit without being cut off.
                                          (big != null
                                                  ? theme.textTheme.bodySmall
                                                  : title.length > 34
                                                  ? theme.textTheme.titleSmall
                                                  : theme.textTheme.titleMedium)
                                              ?.copyWith(
                                                color: Colors.white,
                                                fontWeight: big == null
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                                height: 1.25,
                                              ),
                                    ),
                                  ),
                                  if (line case final small?) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      small,
                                      maxLines: 1,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: Colors.white.withValues(
                                              alpha: 0.75,
                                            ),
                                          ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (art case final picture?) ...[
                              const SizedBox(width: 10),
                              picture,
                            ],
                          ],
                        ),
                      ),
                      if (below case final picture?) ...[
                        const SizedBox(height: 6),
                        picture,
                      ] else
                        _Cta(label: cta, look: look),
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

/// A little pill at the bottom: the action, and an arrow.
class _Cta extends StatelessWidget {
  final String? label;
  final _Look look;

  const _Cta({required this.label, required this.look});

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(label == null ? 6 : 12, 5, 6, 5),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label case final text?) ...[
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: look.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 2),
        ],
        Icon(Icons.arrow_forward_rounded, size: 16, color: look.accent),
      ],
    ),
  );
}

/// A glowing badge with the days left, or the icon when it is today.
class _Countdown extends StatelessWidget {
  final int days;
  final IconData icon;
  final _Look look;

  const _Countdown({
    required this.days,
    required this.icon,
    required this.look,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [look.accent.withValues(alpha: 0.35), look.from],
        ),
        border: Border.all(color: look.accent, width: 2),
        boxShadow: [
          BoxShadow(color: look.accent.withValues(alpha: 0.45), blurRadius: 18),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: days <= 0 ? 30 : 16, color: look.accent),
          if (days > 0)
            Text(
              '$days',
              style: theme.textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
        ],
      ),
    );
  }
}

class _IconArt extends StatelessWidget {
  final IconData icon;
  final _Look look;

  const _IconArt({required this.icon, required this.look});

  @override
  Widget build(BuildContext context) =>
      Icon(icon, size: 52, color: look.accent.withValues(alpha: 0.9));
}

/// How far into the birthday year: a gold arc with a cake in the middle.
class _YearRing extends StatelessWidget {
  final double progress;

  const _YearRing({required this.progress});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 72,
    child: CustomPaint(
      painter: _RingPainter(progress),
      child: const Center(
        child: Icon(Icons.cake_rounded, color: Color(0xFFF7C76A), size: 26),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  final double progress;

  _RingPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2 - 5;
    final rect = Rect.fromCircle(center: center, radius: r);
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = Colors.white.withValues(alpha: 0.12),
    );
    const start = -math.pi / 2;
    final sweep = 2 * math.pi * progress;
    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..shader = const SweepGradient(
          colors: [Color(0xFFFFE3A0), Color(0xFFF4B04F), Color(0xFFFFE3A0)],
        ).createShader(rect),
    );
    // The bright dot where the year has got to.
    final at = Offset(
      center.dx + r * math.cos(start + sweep),
      center.dy + r * math.sin(start + sweep),
    );
    canvas.drawCircle(at, 5, Paint()..color = Colors.white);
    canvas.drawCircle(at, 3, Paint()..color = const Color(0xFFF4B04F));
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

/// The next seven days: one bar per day, as tall as the day's score and
/// coloured by its verdict, with the weekday's letter under it.
class _WeekBars extends StatelessWidget {
  final List<({DateTime date, int score, DayVerdict verdict})> days;
  final String locale;

  const _WeekBars({required this.days, required this.locale});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weekday = DateFormat.E(locale);

    return SizedBox(
      height: 58,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, day) in days.indexed)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // The bar takes what room is left above the label, so
                  // taller scripts never push it out of the card.
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: 0.15 + 0.85 * day.score / 10,
                        child: Container(
                          width: 16,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                _verdictColor(
                                  day.verdict,
                                ).withValues(alpha: 0.55),
                                _verdictColor(day.verdict),
                              ],
                            ),
                            border: i == 0
                                ? Border.all(color: Colors.white, width: 1.5)
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    weekday.format(day.date).characters.take(2).toString(),
                    maxLines: 1,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: i == 0
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.65),
                      fontWeight: i == 0 ? FontWeight.w800 : FontWeight.w500,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static Color _verdictColor(DayVerdict verdict) => switch (verdict) {
    DayVerdict.good => const Color(0xFF7FE0B0),
    DayVerdict.mixed => const Color(0xFFF7C76A),
    DayVerdict.caution => const Color(0xFFFF9C8A),
  };
}

/// A compass rose with its gold needle on north-east (Ishan), the corner
/// Vastu cares about most.
class _Compass extends StatelessWidget {
  const _Compass();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 74,
    child: CustomPaint(painter: _CompassPainter()),
  );
}

class _CompassPainter extends CustomPainter {
  const _CompassPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 2;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF8EC9FF).withValues(alpha: 0.25),
            const Color(0xFF0E1E46).withValues(alpha: 0.6),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFF8EC9FF),
    );
    // Ticks every 22.5°, longer at the four directions.
    final tick = Paint()
      ..strokeWidth = 1.2
      ..color = const Color(0xFF8EC9FF).withValues(alpha: 0.8);
    for (var i = 0; i < 16; i++) {
      final a = i * math.pi / 8;
      final long = i % 4 == 0;
      final inner = r - (long ? 9 : 5);
      canvas.drawLine(
        Offset(c.dx + inner * math.sin(a), c.dy - inner * math.cos(a)),
        Offset(c.dx + (r - 2) * math.sin(a), c.dy - (r - 2) * math.cos(a)),
        tick,
      );
    }
    // N at the top.
    final n = TextPainter(
      text: const TextSpan(
        text: 'N',
        style: TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    n.paint(canvas, Offset(c.dx - n.width / 2, c.dy - r + 10));

    // The needle: gold to the north-east, pale to the south-west.
    void needle(double angle, double length, Color color) {
      final tip = Offset(
        c.dx + length * math.sin(angle),
        c.dy - length * math.cos(angle),
      );
      final side = angle + math.pi / 2;
      final path = Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(c.dx + 5 * math.sin(side), c.dy - 5 * math.cos(side))
        ..lineTo(c.dx - 5 * math.sin(side), c.dy + 5 * math.cos(side))
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    needle(math.pi / 4, r - 12, const Color(0xFFF7C76A));
    needle(math.pi / 4 + math.pi, r - 16, Colors.white.withValues(alpha: 0.5));
    canvas.drawCircle(c, 4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_CompassPainter old) => false;
}
