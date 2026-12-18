import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/daily_horoscope.dart';
import '../providers/daily_horoscope_provider.dart';

/// Relationships and career today, side by side, each on its own gradient:
/// a glowing icon, today's outlook as a gauge that fills (favourable,
/// steady or careful), the day's advice, money for career, and a link
/// (marriage compatibility; the full horoscope). Hidden until the
/// horoscope is ready.
class LifeAreaTiles extends ConsumerWidget {
  const LifeAreaTiles({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final horoscope = ref.watch(dailyHoroscopeProvider).value;
    if (horoscope == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    AreaReading? find(HoroscopeArea area) {
      for (final reading in horoscope.areas) {
        if (reading.area == area) return reading;
      }
      return null;
    }

    final love = find(HoroscopeArea.love);
    final career = find(HoroscopeArea.career);
    final money = find(HoroscopeArea.money);
    if (love == null || career == null) return const SizedBox.shrink();

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Tile(
              icon: Icons.favorite_rounded,
              from: const Color(0xFF4A1638),
              to: const Color(0xFF2A1240),
              accent: const Color(0xFFF7A8C4),
              title: l10n.homeRelationships,
              outlook: love.outlook,
              line: l10n.horoscopeLoveLine('h${love.chandraHouse}'),
              cta: l10n.compatTitle,
              onTap: () => context.push('/compatibility'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _Tile(
              icon: Icons.trending_up_rounded,
              from: const Color(0xFF103A5E),
              to: const Color(0xFF15244A),
              accent: const Color(0xFF8EC9FF),
              title: l10n.homeCareer,
              outlook: career.outlook,
              line: l10n.horoscopeCareerLine('h${career.chandraHouse}'),
              note: money == null
                  ? null
                  : l10n.horoscopeMoneyLine('h${money.chandraHouse}'),
              cta: l10n.rashifalTitle,
              onTap: () => context.push('/rashifal'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final Color from;
  final Color to;
  final Color accent;
  final String title;
  final Outlook outlook;
  final String line;
  final String? note;
  final String cta;
  final VoidCallback onTap;

  const _Tile({
    required this.icon,
    required this.from,
    required this.to,
    required this.accent,
    required this.title,
    required this.outlook,
    required this.line,
    required this.cta,
    required this.onTap,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final (level, outlookColor) = switch (outlook) {
      Outlook.good => (0.9, const Color(0xFF7FE0B0)),
      Outlook.steady => (0.6, const Color(0xFFF7C76A)),
      Outlook.careful => (0.3, const Color(0xFFFF9C8A)),
    };

    return Material(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: accent.withValues(alpha: 0.35)),
      ),
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [from, to],
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // A glowing icon.
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent.withValues(alpha: 0.18),
                        boxShadow: [
                          BoxShadow(
                            color: accent.withValues(alpha: 0.4),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: Icon(icon, size: 16, color: accent),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Today's outlook as a gauge.
                Center(
                  child: SizedBox(
                    width: 112,
                    height: 62,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: level),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => CustomPaint(
                        painter: _GaugePainter(
                          value: value,
                          color: outlookColor,
                        ),
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              l10n.horoscopeOutlook(outlook.name),
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: outlookColor,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  line,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                if (note case final more?) ...[
                  const SizedBox(height: 4),
                  Text(
                    more,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ],
                const Spacer(),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 5, 6, 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      // Shrinks to fit rather than cutting off.
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            cta,
                            maxLines: 1,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: accent,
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

/// A half-circle gauge: a faint track and a coloured arc up to [value].
class _GaugePainter extends CustomPainter {
  final double value;
  final Color color;

  _GaugePainter({required this.value, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 9.0;
    final r = math.min(size.width / 2, size.height) - stroke / 2;
    final center = Offset(size.width / 2, size.height - 4);
    final rect = Rect.fromCircle(center: center, radius: r);
    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.12),
    );
    canvas.drawArc(
      rect,
      math.pi,
      math.pi * value,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [color.withValues(alpha: 0.5), color],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.value != value || old.color != color;
}
