import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/l10n_extension.dart';
import '../../core/theme/app_colors.dart';
import '../../features/festivals/domain/entities/calendar_observance.dart';
import '../../features/festivals/guide/presentation/puja_guide_route.dart';
import '../../features/festivals/presentation/providers/festival_calendar_provider.dart';
import '../pooja_text.dart';
import '../sadhana/sadhana_providers.dart';

/// Today's sadhana, built around a diya the user lights with a tap. The
/// flame flickers once it is lit and the streak grows. Japa and the
/// festival vidhi sit beside it.
class TodayDiyaCard extends ConsumerWidget {
  const TodayDiyaCard({super.key});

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
    final lit = done.contains(SadhanaItem.diya);
    final total = SadhanaItem.values.length;

    final festivals =
        ref.watch(upcomingFestivalsProvider).value?.observances ?? const [];
    final start = DateTime(today.year, today.month, today.day);
    final nextFestival = festivals
        .where((o) => o.id.isMajorFestival && !o.date.isBefore(start))
        .firstOrNull;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: lit
              ? const [Color(0xFF3A2A3E), Color(0xFF1F1E4C)]
              : const [AppColors.surfaceLight, AppColors.surface],
        ),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: lit ? 0.7 : 0.35),
          width: 1,
        ),
        boxShadow: lit
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.18),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      padding: const EdgeInsets.fromLTRB(10, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Semantics(
                button: true,
                checked: lit,
                label: lit ? t.diyaLit : t.diyaTapToLight,
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    notifier.set(SadhanaItem.diya, !lit);
                  },
                  child: LitDiya(lit: lit, size: 124),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.sadhanaTitle.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        lit ? t.diyaLit : t.diyaTapToLight,
                        key: ValueKey(lit),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lit ? t.diyaLitSub : t.diyaSub,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _Streak(text: t.streak(streak), on: streak > 0),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Row(
              children: [
                Expanded(
                  child: _Ritual(
                    icon: Icons.radio_button_checked_rounded,
                    title: t.japaShort,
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
                  child: _Ritual(
                    icon: Icons.menu_book_rounded,
                    title: nextFestival == null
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
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: done.length / total),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      builder: (context, v, _) => LinearProgressIndicator(
                        value: v,
                        minHeight: 6,
                        backgroundColor: AppColors.outline,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  done.length == total
                      ? t.allDone
                      : t.sadhanaDone(done.length, total),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Streak extends StatelessWidget {
  final String text;
  final bool on;

  const _Streak({required this.text, required this.on});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      color: on
          ? AppColors.primary.withValues(alpha: 0.18)
          : Colors.white.withValues(alpha: 0.06),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.local_fire_department_rounded,
          size: 16,
          color: on ? AppColors.primary : AppColors.textMuted,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: on ? AppColors.primaryLight : AppColors.textSecondary,
          ),
        ),
      ],
    ),
  );
}

class _Ritual extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool done;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _Ritual({
    required this.icon,
    required this.title,
    required this.done,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    checked: done,
    child: Material(
      color: done
          ? AppColors.success.withValues(alpha: 0.14)
          : AppColors.background.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: done
              ? AppColors.success.withValues(alpha: 0.6)
              : AppColors.outline,
          width: 0.8,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              Icon(
                done ? Icons.check_circle_rounded : icon,
                size: 20,
                color: done ? AppColors.success : AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A brass diya. Unlit it shows only the wick; lit, the flame grows in and
/// then flickers gently, with a warm glow around it.
class LitDiya extends StatefulWidget {
  final bool lit;
  final double size;

  const LitDiya({super.key, required this.lit, required this.size});

  @override
  State<LitDiya> createState() => _LitDiyaState();
}

class _LitDiyaState extends State<LitDiya> with SingleTickerProviderStateMixin {
  late final AnimationController _flicker = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(LitDiya old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.lit && !still) {
      if (!_flicker.isAnimating) _flicker.repeat();
    } else {
      _flicker.stop();
    }
  }

  @override
  void dispose() {
    _flicker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: widget.lit ? 1 : 0),
    duration: const Duration(milliseconds: 650),
    curve: Curves.easeOutBack,
    builder: (context, flame, _) => AnimatedBuilder(
      animation: _flicker,
      builder: (context, _) => CustomPaint(
        size: Size.square(widget.size),
        painter: _DiyaPainter(flame: flame, phase: _flicker.value),
      ),
    ),
  );
}

class _DiyaPainter extends CustomPainter {
  final double flame;
  final double phase;

  _DiyaPainter({required this.flame, required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.46;
    final rim = h * 0.66;
    final bowlW = w * 0.62;
    final tip = Offset(cx + bowlW * 0.56, rim - h * 0.07);

    final wave = math.sin(phase * 2 * math.pi);
    final wave3 = math.sin(phase * 6 * math.pi);
    final f = flame.clamp(0.0, 1.2);
    final flick = 1 + 0.06 * wave + 0.03 * wave3;

    // Glow.
    if (f > 0) {
      final r = w * 0.5 * f * (1 + 0.04 * wave);
      canvas.drawCircle(
        tip.translate(0, -h * 0.1),
        r,
        Paint()
          ..shader =
              RadialGradient(
                colors: [
                  const Color(
                    0xFFFFB347,
                  ).withValues(alpha: 0.55 * f.clamp(0, 1)),
                  const Color(0xFFFFB347).withValues(alpha: 0),
                ],
              ).createShader(
                Rect.fromCircle(center: tip.translate(0, -h * 0.1), radius: r),
              ),
      );
    }

    // Small stand under the bowl.
    final stand = Rect.fromCenter(
      center: Offset(cx, rim + h * 0.21),
      width: bowlW * 0.42,
      height: h * 0.07,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(stand, const Radius.circular(6)),
      Paint()..color = const Color(0xFF9A6A1C),
    );

    // Bowl with a spout to the right.
    final bowl = Path()
      ..moveTo(cx - bowlW / 2, rim)
      ..quadraticBezierTo(cx - bowlW * 0.42, rim + h * 0.22, cx, rim + h * 0.2)
      ..quadraticBezierTo(
        cx + bowlW * 0.38,
        rim + h * 0.19,
        tip.dx + 2,
        tip.dy + 2,
      )
      ..quadraticBezierTo(
        cx + bowlW * 0.46,
        rim - h * 0.01,
        cx + bowlW / 2,
        rim,
      )
      ..close();
    canvas.drawPath(
      bowl,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF7CF78), Color(0xFFE0A53A), Color(0xFF9A6A1C)],
        ).createShader(Rect.fromLTWH(0, rim - h * 0.05, w, h * 0.3)),
    );

    // Oil surface.
    final oil = Rect.fromCenter(
      center: Offset(cx, rim),
      width: bowlW,
      height: h * 0.09,
    );
    canvas.drawOval(oil, Paint()..color = const Color(0xFF6B420C));
    canvas.drawOval(
      oil,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFF7CF78),
    );

    // Wick.
    canvas.drawLine(
      tip.translate(-4, 3),
      tip.translate(0, -3),
      Paint()
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = f > 0 ? const Color(0xFF3A2412) : const Color(0xFF5A5470),
    );

    if (f <= 0) return;

    // Flame: a teardrop that sways a little.
    final fh = h * 0.34 * f * flick;
    final fw = w * 0.13 * f;
    final base = tip.translate(0, -2);
    final sway = 2.2 * wave3 * f;
    final top = base.translate(sway, -fh);
    final flamePath = Path()
      ..moveTo(top.dx, top.dy)
      ..cubicTo(
        base.dx + fw * 0.95,
        base.dy - fh * 0.42,
        base.dx + fw * 0.72,
        base.dy,
        base.dx,
        base.dy,
      )
      ..cubicTo(
        base.dx - fw * 0.72,
        base.dy,
        base.dx - fw * 0.95,
        base.dy - fh * 0.42,
        top.dx,
        top.dy,
      )
      ..close();
    canvas.drawPath(
      flamePath,
      Paint()
        ..shader =
            const LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Color(0xFFFF6A1A), Color(0xFFFFB627), Color(0xFFFFF1B8)],
              stops: [0, 0.45, 1],
            ).createShader(
              Rect.fromLTRB(base.dx - fw, top.dy, base.dx + fw, base.dy),
            ),
    );
    // Bright core.
    canvas.drawOval(
      Rect.fromCenter(
        center: base.translate(sway * 0.3, -fh * 0.28),
        width: fw * 0.6,
        height: fh * 0.36,
      ),
      Paint()..color = const Color(0xFFFFFBEA).withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(_DiyaPainter old) =>
      old.flame != flame || old.phase != phase;
}
