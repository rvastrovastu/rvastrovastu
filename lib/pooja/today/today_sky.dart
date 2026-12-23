import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/l10n/l10n_extension.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/moon_phase_disc.dart';
import '../../features/astrology/presentation/utils/astrology_localization.dart';
import '../../features/birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../features/panchang/domain/entities/daily_panchang.dart';
import '../../features/panchang/domain/entities/daily_panchang_input.dart';
import '../../features/panchang/domain/entities/day_divisions.dart';
import '../../features/panchang/presentation/providers/daily_panchang_provider.dart';
import '../../features/panchang/presentation/providers/day_divisions_provider.dart';
import '../../features/panchang/presentation/providers/panchang_location_provider.dart';
import '../../features/panchang/presentation/utils/panchang_localization.dart';
import '../../features/panchang/presentation/widgets/share_panchang_button.dart';
import '../../l10n/app_localizations.dart';
import '../pooja_text.dart';

/// The top of Today: a sky that follows the real day where the user is.
/// Dawn, day, dusk and night each have their own colours, and the sun (or
/// the moon, at night) sits on an arc from sunrise to sunset. Today's tithi
/// is set in the middle, with Rahu Kaal and Abhijit below it.
///
/// The App Store pooja app shows it as is. The full app passes its own
/// [brand], a menu button ([onMenu]), only the first row of timings
/// ([compactTimings]) and its own lines under them ([footer]).
class TodaySky extends ConsumerWidget {
  final DateTime now;

  /// The name next to the logo.
  final String brand;

  /// When set, a menu button sits before the logo.
  final VoidCallback? onMenu;

  /// Rahu Kaal and Abhijit only, without the Choghadiya and Hora row.
  final bool compactTimings;

  /// Shown under the timings, inside the sky.
  final Widget? footer;

  /// Shown right under the logo row, such as a scrolling strip.
  final Widget? header;

  /// Stars that slowly twinkle instead of standing still. Off when the
  /// system asks for less motion.
  final bool twinkle;

  const TodaySky({
    super.key,
    required this.now,
    this.brand = 'RV VASTU',
    this.onMenu,
    this.compactTimings = false,
    this.footer,
    this.header,
    this.twinkle = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final t = PoojaText.of(context);
    final l10n = context.l10n;
    final top = MediaQuery.paddingOf(context).top;

    final place = ref.watch(panchangPlaceProvider);
    final location = place.value?.location;

    DateTime localNow = now;
    DailyPanchangInput? input;
    AsyncValue<DailyPanchang>? panchangAsync;
    tz.Location? zone;
    if (location != null) {
      try {
        zone = tz.getLocation(location.timezone);
        localNow = tz.TZDateTime.from(now.toUtc(), zone);
      } catch (_) {}
      input = DailyPanchangInput(
        date: DateTime(localNow.year, localNow.month, localNow.day),
        latitude: location.latitude,
        longitude: location.longitude,
        timezone: location.timezone,
      );
      panchangAsync = ref.watch(dailyPanchangProvider(input));
    }
    final panchang = panchangAsync?.value;
    final day = DateTime(localNow.year, localNow.month, localNow.day);
    final clock = DateTime(
      day.year,
      day.month,
      day.day,
      localNow.hour,
      localNow.minute,
    );
    final rise =
        parseClock(panchang?.sunrise, day) ?? day.add(const Duration(hours: 7));
    final set =
        parseClock(panchang?.sunset, day) ?? day.add(const Duration(hours: 18));
    final phase = SkyPhase.of(clock, rise, set);
    final tithiIndex = panchang == null
        ? null
        : tithiIndexFromName(panchang.tithi);

    final name = ref.watch(birthProfileProvider)?.name.trim().split(' ').first;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(34)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: phase.colors,
          ),
          border: Border(
            bottom: BorderSide(
              color: AppColors.primary.withValues(alpha: 0.5),
              width: 1,
            ),
          ),
        ),
        child: SkyStars(
          opacity: phase.starOpacity,
          twinkle: twinkle,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, top + 8, 12, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (onMenu case final openMenu?) ...[
                      _GlassIcon(
                        icon: Icons.menu_rounded,
                        tooltip: l10n.menuOpen,
                        onTap: openMenu,
                        leading: true,
                      ),
                      const SizedBox(width: 8),
                    ],
                    const AppLogo(size: 30),
                    const SizedBox(width: 9),
                    // Shrinks rather than overflows on narrow phones.
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            brand,
                            maxLines: 1,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                              color: AppColors.primaryLight,
                            ),
                          ),
                        ),
                      ),
                    ),
                    _GlassIcon(
                      icon: Icons.translate_rounded,
                      tooltip: l10n.homeLanguage,
                      onTap: () => context.push('/language?edit=true'),
                    ),
                    // With a menu, reminders live in the menu instead.
                    if (onMenu == null)
                      _GlassIcon(
                        icon: Icons.notifications_none_rounded,
                        tooltip: t.reminders,
                        onTap: () => context.push('/reminders'),
                      ),
                    _GlassIcon(
                      icon: Icons.person_outline_rounded,
                      tooltip: t.account,
                      onTap: () => context.push('/account?next=/home'),
                    ),
                  ],
                ),
                if (header case final strip?) ...[
                  const SizedBox(height: 10),
                  strip,
                ],
                const SizedBox(height: 18),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: skyGreeting(l10n, localNow.hour)),
                      if (name != null && name.isNotEmpty) ...[
                        const TextSpan(text: ', '),
                        TextSpan(
                          text: name,
                          style: const TextStyle(color: AppColors.primaryLight),
                        ),
                      ],
                    ],
                  ),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat.MMMMEEEEd(l10n.localeName).format(localNow),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: SkySunArc(
                    phase: phase,
                    progress: phase.progress(clock, rise, set),
                    tithiIndex: tithiIndex,
                    riseLabel: panchang?.sunrise,
                    setLabel: panchang?.sunset,
                    center: SkyTithiLabel(
                      panchang: panchang,
                      tithiIndex: tithiIndex,
                      loading:
                          place.isLoading ||
                          (panchangAsync?.isLoading ?? false),
                      failed:
                          (panchangAsync?.hasError ?? false) ||
                          (!place.isLoading && location == null),
                      onRetry: () => ref.invalidate(dailyPanchangProvider),
                    ),
                  ),
                ),
                if (panchang != null) ...[
                  const SizedBox(height: 10),
                  _Timings(
                    panchang: panchang,
                    input: input,
                    day: day,
                    clock: clock,
                    now: now,
                    zone: zone,
                    compact: compactTimings,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.place_outlined,
                        size: 15,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          location?.city ??
                              location?.timezone
                                  .split('/')
                                  .last
                                  .replaceAll('_', ' ') ??
                              '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => context.push('/muhurat'),
                        icon: const Icon(Icons.schedule_rounded, size: 16),
                        label: Text(t.panchangMore),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primaryLight,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                      if (input != null)
                        SharePanchangButton(
                          panchang: panchang,
                          input: input,
                          place: location?.city,
                          iconOnly: true,
                        ),
                    ],
                  ),
                ],
                if (footer case final extra?) ...[
                  const SizedBox(height: 10),
                  extra,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// "Now" while a time window is on, "Over" once it has passed.
  static String? status(
    String range,
    DateTime day,
    DateTime clock,
    PoojaText t,
  ) {
    final parts = range.split('–');
    if (parts.length != 2) return null;
    final start = parseClock(parts[0].trim(), day);
    final end = parseClock(parts[1].trim(), day);
    if (start == null || end == null) return null;
    if (!clock.isBefore(start) && clock.isBefore(end)) return t.nowBadge;
    if (!clock.isBefore(end)) return t.overBadge;
    return null;
  }
}

/// Good morning / afternoon / evening / night in the chosen language.
String skyGreeting(AppLocalizations l10n, int hour) => hour >= 4 && hour < 12
    ? l10n.homeGreetingMorning
    : hour >= 12 && hour < 17
    ? l10n.homeGreetingAfternoon
    : hour >= 17 && hour < 21
    ? l10n.homeGreetingEvening
    : l10n.homeGreetingNight;

/// Reads "07:17 AM" on [day]; null for "—" or anything else.
DateTime? parseClock(String? text, DateTime day) {
  if (text == null) return null;
  final match = RegExp(
    r'^(\d{1,2}):(\d{2})\s*([AP]M)$',
  ).firstMatch(text.trim());
  if (match == null) return null;
  var hour = int.parse(match.group(1)!) % 12;
  if (match.group(3) == 'PM') hour += 12;
  return DateTime(
    day.year,
    day.month,
    day.day,
    hour,
    int.parse(match.group(2)!),
  );
}

enum SkyPhase {
  dawn,
  day,
  dusk,
  night;

  static SkyPhase of(DateTime now, DateTime rise, DateTime set) {
    if (now.isAfter(rise.subtract(const Duration(minutes: 50))) &&
        now.isBefore(rise.add(const Duration(minutes: 70)))) {
      return dawn;
    }
    if (now.isAfter(set.subtract(const Duration(minutes: 70))) &&
        now.isBefore(set.add(const Duration(minutes: 50)))) {
      return dusk;
    }
    if (now.isAfter(rise) && now.isBefore(set)) return day;
    return night;
  }

  bool get sunUp => this == day || this == dawn || this == dusk;

  List<Color> get colors => switch (this) {
    dawn => const [Color(0xFF17194A), Color(0xFF4A3577), Color(0xFFD9825C)],
    day => const [Color(0xFF13245F), Color(0xFF25438C), Color(0xFF4867B0)],
    dusk => const [Color(0xFF141040), Color(0xFF4E2560), Color(0xFFBE5E40)],
    night => const [Color(0xFF060822), Color(0xFF0E1238), Color(0xFF1E2466)],
  };

  double get starOpacity => switch (this) {
    night => 1,
    dawn || dusk => 0.45,
    day => 0.12,
  };

  /// Where the sun (or, at night, the moon) is along the arc, 0 to 1.
  double progress(DateTime now, DateTime rise, DateTime set) {
    double frac(DateTime a, DateTime b) {
      final total = b.difference(a).inMinutes;
      if (total <= 0) return 0.5;
      return (now.difference(a).inMinutes / total).clamp(0.0, 1.0);
    }

    if (!now.isBefore(rise) && now.isBefore(set)) return frac(rise, set);
    if (!now.isBefore(set)) {
      return frac(set, rise.add(const Duration(days: 1)));
    }
    return frac(set.subtract(const Duration(days: 1)), rise);
  }
}

/// Rahu Kaal, Abhijit, the Choghadiya and the Hora running now. Each one
/// opens its own part of the Muhurat page.
class _Timings extends ConsumerWidget {
  final DailyPanchang panchang;
  final DailyPanchangInput? input;
  final DateTime day;
  final DateTime clock;
  final DateTime now;
  final tz.Location? zone;

  /// Only the Rahu Kaal and Abhijit row.
  final bool compact;

  const _Timings({
    required this.panchang,
    required this.input,
    required this.day,
    required this.clock,
    required this.now,
    required this.zone,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = PoojaText.of(context);
    final l10n = context.l10n;
    void open(String section) => context.push('/muhurat?section=$section');

    final input = this.input;
    final divisions = input == null
        ? null
        : ref.watch(dayDivisionsProvider(input)).value?.at(now)?.day;
    TimedPeriod<Choghadiya>? choghadiya;
    TimedPeriod<String>? hora;
    if (divisions != null) {
      for (final p in [
        ...divisions.dayChoghadiya,
        ...divisions.nightChoghadiya,
      ]) {
        if (p.contains(now)) choghadiya = p;
      }
      for (final p in [...divisions.dayHoras, ...divisions.nightHoras]) {
        if (p.contains(now)) hora = p;
      }
    }
    String range(TimedPeriod<Object?> p) {
      final f = DateFormat.jm(l10n.localeName);
      DateTime local(DateTime d) =>
          zone == null ? d.toLocal() : tz.TZDateTime.from(d, zone!);
      return '${f.format(local(p.start))} – ${f.format(local(p.end))}';
    }

    final quality = choghadiya?.value.quality;
    final choghadiyaColor = switch (quality) {
      ChoghadiyaQuality.good => AppColors.success,
      ChoghadiyaQuality.bad => const Color(0xFFFF9C8A),
      _ => AppColors.accent,
    };

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _TimeChip(
                icon: Icons.do_not_disturb_on_outlined,
                label: t.rahuKaal,
                value: panchang.rahuKaal,
                status: TodaySky.status(panchang.rahuKaal, day, clock, t),
                warn: true,
                onTap: () => open('rahuKaal'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _TimeChip(
                icon: Icons.auto_awesome_rounded,
                label: t.abhijit,
                value: panchang.muhurat,
                status: TodaySky.status(panchang.muhurat, day, clock, t),
                onTap: () => open('abhijit'),
              ),
            ),
          ],
        ),
        if (!compact) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _TimeChip(
                  icon: Icons.donut_large_rounded,
                  label: t.choghadiya,
                  value: choghadiya == null ? '—' : range(choghadiya),
                  status: choghadiya == null
                      ? null
                      : l10n.choghadiyaName(choghadiya.value.name),
                  accentColor: choghadiyaColor,
                  onTap: () => open('choghadiya'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _TimeChip(
                  icon: Icons.hourglass_bottom_rounded,
                  label: t.hora,
                  value: hora == null ? '—' : range(hora),
                  status: hora == null ? null : l10n.planetName(hora.value),
                  accentColor: AppColors.primaryLight,
                  onTap: () => open('hora'),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _GlassIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  /// Before the logo rather than after the name: no gap on the left.
  final bool leading;

  const _GlassIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.leading = false,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: leading ? 0 : 6),
    child: Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.10),
        shape: CircleBorder(
          side: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: 38,
            child: Icon(icon, size: 19, color: Colors.white),
          ),
        ),
      ),
    ),
  );
}

class SkyTithiLabel extends StatelessWidget {
  /// One smaller line for the tithi, for a shorter arc.
  final bool compact;
  final DailyPanchang? panchang;
  final int? tithiIndex;
  final bool loading;
  final bool failed;

  /// There is no place to work out the Panchang for: ask for the location
  /// instead of saying something went wrong.
  final bool noPlace;
  final VoidCallback onRetry;

  const SkyTithiLabel({
    super.key,
    this.compact = false,
    required this.panchang,
    required this.tithiIndex,
    required this.loading,
    required this.failed,
    this.noPlace = false,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = PoojaText.of(context);
    final l10n = context.l10n;
    final p = panchang;
    if (p == null) {
      if (failed && !loading) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              noPlace ? t.panchangNoPlace : t.panchangError,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
            TextButton(onPressed: onRetry, child: Text(t.retry)),
          ],
        );
      }
      return const SizedBox(
        width: 26,
        height: 26,
        child: CircularProgressIndicator(
          strokeWidth: 2.4,
          color: AppColors.primaryLight,
        ),
      );
    }
    final index = tithiIndex;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (compact)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              localizedTithi(l10n, p.tithi),
              maxLines: 1,
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          )
        else
          Text(
            localizedTithi(l10n, p.tithi),
            textAlign: TextAlign.center,
            maxLines: 2,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
        if (index != null) ...[
          const SizedBox(height: 3),
          Text(
            '${l10n.festivalPaksha(index < 15 ? 'shukla' : 'krishna')}'
            ' · ${localizedNakshatra(l10n, p.nakshatra)}',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.primaryLight,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ],
    );
  }
}

/// Sunrise on the left, sunset on the right, the sun on its path. At night
/// the moon, drawn at its real phase, travels the same arc in silver.
class SkySunArc extends StatelessWidget {
  final SkyPhase phase;
  final double progress;
  final int? tithiIndex;
  final String? riseLabel;
  final String? setLabel;
  final Widget center;

  /// Total height; the sun's path scales with it.
  final double height;

  const SkySunArc({
    super.key,
    this.height = 168,
    required this.phase,
    required this.progress,
    required this.tithiIndex,
    required this.riseLabel,
    required this.setLabel,
    required this.center,
  });

  static const _horizonFromBottom = 30.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = PoojaText.of(context);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: Colors.white.withValues(alpha: 0.7),
    );

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          final horizon = height - _horizonFromBottom;
          final rx = w / 2 - 22;
          final ry = height - _horizonFromBottom - 22;
          final sunUp = phase.sunUp;

          return TweenAnimationBuilder<double>(
            tween: Tween(begin: reduceMotion ? progress : 0, end: progress),
            duration: const Duration(milliseconds: 1400),
            curve: Curves.easeOutCubic,
            builder: (context, p, _) {
              final angle = math.pi * (1 - p);
              final bx = w / 2 + rx * math.cos(angle);
              final by = horizon - ry * math.sin(angle);
              const body = 34.0;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _ArcPainter(
                        progress: p,
                        sunUp: sunUp,
                        horizon: horizon,
                        rx: rx,
                        ry: ry,
                      ),
                    ),
                  ),
                  Positioned(
                    left: bx - body / 2,
                    top: by - body / 2,
                    child: sunUp
                        ? const _Sun(size: body)
                        : tithiIndex == null
                        ? const SizedBox.square(dimension: body)
                        : MoonPhaseDisc(
                            tithiIndex: tithiIndex!,
                            size: body + 8,
                          ),
                  ),
                  Positioned(
                    left: w * 0.2,
                    right: w * 0.2,
                    bottom: _horizonFromBottom + 8,
                    child: Center(child: center),
                  ),
                  Positioned(
                    left: 0,
                    bottom: 0,
                    child: _EndLabel(
                      icon: Icons.wb_twilight_rounded,
                      text: riseLabel ?? t.sunrise,
                      style: labelStyle,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: _EndLabel(
                      icon: Icons.nights_stay_outlined,
                      text: setLabel ?? t.sunset,
                      style: labelStyle,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _EndLabel extends StatelessWidget {
  final IconData icon;
  final String text;
  final TextStyle? style;

  const _EndLabel({required this.icon, required this.text, this.style});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 14, color: AppColors.primaryLight),
      const SizedBox(width: 4),
      Text(text, style: style),
    ],
  );
}

class _Sun extends StatelessWidget {
  final double size;

  const _Sun({required this.size});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const RadialGradient(
        colors: [Color(0xFFFFF4C9), Color(0xFFFFC94D), AppColors.primary],
        stops: [0, 0.55, 1],
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFFFFC94D).withValues(alpha: 0.65),
          blurRadius: 26,
          spreadRadius: 6,
        ),
      ],
    ),
  );
}

class _ArcPainter extends CustomPainter {
  final double progress;
  final bool sunUp;
  final double horizon;
  final double rx;
  final double ry;

  _ArcPainter({
    required this.progress,
    required this.sunUp,
    required this.horizon,
    required this.rx,
    required this.ry,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final oval = Rect.fromCenter(
      center: Offset(cx, horizon),
      width: rx * 2,
      height: ry * 2,
    );

    // Horizon.
    canvas.drawLine(
      Offset(4, horizon),
      Offset(size.width - 4, horizon),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.18)
        ..strokeWidth = 1,
    );

    // The whole path, dotted.
    final dots = Paint()..color = Colors.white.withValues(alpha: 0.28);
    const steps = 46;
    for (var i = 0; i <= steps; i++) {
      final a = math.pi + math.pi * i / steps;
      canvas.drawCircle(
        Offset(cx + rx * math.cos(a), horizon + ry * math.sin(a)),
        1.3,
        dots,
      );
    }

    // The part already travelled, solid.
    if (progress > 0) {
      canvas.drawArc(
        oval,
        math.pi,
        math.pi * progress,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            colors: sunUp
                ? const [Color(0x00FFC94D), Color(0xFFFFC94D)]
                : const [Color(0x00C9C6F2), Color(0xFFC9C6F2)],
          ).createShader(oval),
      );
    }

    // Sunrise and sunset points.
    final end = Paint()..color = AppColors.primaryLight;
    canvas.drawCircle(Offset(cx - rx, horizon), 3.5, end);
    canvas.drawCircle(Offset(cx + rx, horizon), 3.5, end);
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.progress != progress || old.sunUp != sunUp || old.rx != rx;
}

class _TimeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? status;
  final bool warn;
  final Color? accentColor;
  final VoidCallback? onTap;

  const _TimeChip({
    required this.icon,
    required this.label,
    required this.value,
    this.status,
    this.warn = false,
    this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final live = status != null && status != PoojaText.of(context).overBadge;
    final accent =
        accentColor ?? (warn ? const Color(0xFFFF9C8A) : AppColors.success);
    final faded = status != null && !live;

    return Opacity(
      opacity: faded ? 0.6 : 1,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: live
                ? accent.withValues(alpha: 0.18)
                : Colors.white.withValues(alpha: 0.08),
            border: Border.all(
              color: live
                  ? accent.withValues(alpha: 0.7)
                  : Colors.white.withValues(alpha: 0.14),
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: live ? accent : AppColors.primaryLight,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                        if (status != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: live
                                  ? accent
                                  : Colors.white.withValues(alpha: 0.2),
                            ),
                            child: Text(
                              status!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: live
                                    ? AppColors.background
                                    : Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        value,
                        maxLines: 1,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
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

/// The stars behind the sky. Still, or slowly twinkling when [twinkle] is
/// on and the system allows motion.
class SkyStars extends StatefulWidget {
  final double opacity;
  final bool twinkle;
  final Widget child;

  const SkyStars({
    super.key,
    required this.opacity,
    required this.twinkle,
    required this.child,
  });

  @override
  State<SkyStars> createState() => _SkyStarsState();
}

class _SkyStarsState extends State<SkyStars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(SkyStars old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final run = widget.twinkle && !still && widget.opacity > 0;
    if (run && !_clock.isAnimating) {
      _clock.repeat();
    } else if (!run && _clock.isAnimating) {
      _clock.stop();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _StarsPainter(
      widget.opacity,
      clock: widget.twinkle ? _clock : null,
    ),
    child: widget.child,
  );
}

class _StarsPainter extends CustomPainter {
  final double opacity;

  /// When set, each star brightens and dims on its own phase.
  final Animation<double>? clock;

  _StarsPainter(this.opacity, {this.clock}) : super(repaint: clock);

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0) return;
    final random = math.Random(108);
    final paint = Paint();
    final t = clock?.value;
    for (var i = 0; i < 70; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height * 0.7;
      final r = 0.4 + random.nextDouble() * 1.1;
      final base = 0.25 + random.nextDouble() * 0.6;
      // From the index, not the random stream, so the stars stay exactly
      // where the still sky puts them.
      final phase = (i * 0.618) % 1;
      final shimmer = t == null
          ? 1.0
          : 0.55 + 0.45 * math.sin(2 * math.pi * (t + phase));
      paint.color = Colors.white.withValues(alpha: base * shimmer * opacity);
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(_StarsPainter old) =>
      old.opacity != opacity || old.clock != clock;
}
