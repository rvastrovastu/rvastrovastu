import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/time/app_clock_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../pooja/pooja_text.dart';
import '../../../astrology/presentation/utils/astrology_localization.dart';
import '../../../birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../../daily_loop/presentation/daily_loop_providers.dart';
import '../../../festivals/presentation/providers/festival_calendar_provider.dart';
import '../../../numerology/domain/numerology.dart';
import '../../../numerology/domain/numerology_forecast.dart';
import '../../../numerology/presentation/widgets/numerology_strings.dart';
import '../../../panchang/domain/entities/daily_panchang_input.dart';
import '../../../panchang/presentation/providers/daily_panchang_provider.dart';
import '../../../panchang/presentation/providers/panchang_location_provider.dart';
import '../../../panchang/presentation/utils/panchang_localization.dart';

/// One item on the strip: a coloured label and its value.
typedef TickerItem = ({String label, String value, Color color});

/// Today at a glance, a band scrolling slowly across the top of the
/// screen: tithi and nakshatra, Rahu Kaal, Abhijit, sunrise and sunset,
/// the user's best window, lucky numbers and the next festival. A finger on it stops it; it stands still
/// when the system asks for less motion (it can still be swiped). Renders
/// nothing until there are at least two things to show.
class TodayTicker extends ConsumerWidget {
  const TodayTicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = _items(context, ref);
    // One item alone would just repeat itself across the strip (and the
    // chips below already show it), so the strip waits for at least two.
    if (items.length < 2) return const SizedBox.shrink();
    return TickerStrip(items: items);
  }

  List<TickerItem> _items(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = PoojaText.of(context);
    final now = ref.watch(appClockProvider);
    final items = <TickerItem>[];

    final location = ref.watch(panchangPlaceProvider).value?.location;
    if (location != null) {
      var local = now;
      try {
        local = tz.TZDateTime.from(
          now.toUtc(),
          tz.getLocation(location.timezone),
        );
      } catch (_) {}
      final panchang = ref
          .watch(
            dailyPanchangProvider(
              DailyPanchangInput(
                date: DateTime(local.year, local.month, local.day),
                latitude: location.latitude,
                longitude: location.longitude,
                timezone: location.timezone,
              ),
            ),
          )
          .value;
      if (panchang != null) {
        items.addAll([
          (
            label: l10n.today,
            value:
                '${localizedTithi(l10n, panchang.tithi)}'
                ' · ${localizedNakshatra(l10n, panchang.nakshatra)}',
            color: AppColors.primary,
          ),
          (
            label: t.rahuKaal,
            value: panchang.rahuKaal,
            color: const Color(0xFFFF9C8A),
          ),
          (label: t.abhijit, value: panchang.muhurat, color: AppColors.success),
          (
            label: t.sunrise,
            value: '${panchang.sunrise} · ${panchang.sunset}',
            color: AppColors.primaryLight,
          ),
        ]);
      }
    }

    // The user's best window left today, from their own chart.
    final muhurat = ref.watch(personalMuhuratProvider).value;
    if (muhurat != null && muhurat.windows.isNotEmpty) {
      final w = muhurat.windows.first;
      try {
        final zone = tz.getLocation(muhurat.timezone);
        final format = MaterialLocalizations.of(context);
        String time(DateTime utc) => format.formatTimeOfDay(
          TimeOfDay.fromDateTime(tz.TZDateTime.from(utc, zone)),
        );
        items.add((
          label: l10n.forYouTimingsTitle,
          value:
              '${time(w.start)} – ${time(w.end)} · '
              '${l10n.planetName(w.hora)}',
          color: const Color(0xFFB8B0FF),
        ));
      } catch (_) {}
    }

    final profile = ref.watch(birthProfileProvider);
    if (profile != null) {
      final report = const Numerology()(
        dateOfBirth: profile.dateOfBirth,
        name: '',
        year: now.year,
      );
      final month = NumerologyForecast.personalMonth(
        report.personalYear,
        now.month,
      );
      final day = NumerologyForecast.personalDay(month, now.day);
      items.add((
        label: NumStr.of(context, 'luckyNumbers'),
        // The same lucky number as the chip on Today (the personal day).
        value: '$day',
        color: const Color(0xFF8EC9FF),
      ));
    }

    final calendar = ref.watch(upcomingAllFestivalsProvider).value;
    if (calendar != null) {
      final today = ref.watch(festivalTodayProvider);
      final region = ref.watch(festivalRegionProvider).value;
      final next = calendar.nextFestivals(today, region);
      if (next.isNotEmpty) {
        items.add((
          label: l10n.festivalNextUp,
          value: l10n.festivalName(next.first.id.name),
          color: const Color(0xFFF29AB8),
        ));
      }
    }
    return items;
  }
}

/// The moving strip itself: [items] repeat end to end, scrolling left.
class TickerStrip extends StatefulWidget {
  final List<TickerItem> items;

  /// Pixels per second.
  final double speed;

  const TickerStrip({super.key, required this.items, this.speed = 28});

  @override
  State<TickerStrip> createState() => _TickerStripState();
}

class _TickerStripState extends State<TickerStrip>
    with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  bool _held = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still && _ticker.isActive) {
      _ticker.stop();
    } else if (!still && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final step = elapsed - _last;
    _last = elapsed;
    if (_held || !_scroll.hasClients) return;
    _scroll.jumpTo(_scroll.offset + widget.speed * step.inMicroseconds / 1e6);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = widget.items;

    return Semantics(
      container: true,
      label: [for (final i in items) '${i.label}: ${i.value}'].join('. '),
      child: ExcludeSemantics(
        child: Listener(
          onPointerDown: (_) => _held = true,
          onPointerUp: (_) => _held = false,
          onPointerCancel: (_) => _held = false,
          child: SizedBox(
            height: 36,
            child: ClipRect(
              child: ListView.builder(
                controller: _scroll,
                scrollDirection: Axis.horizontal,
                // Endless: the items repeat as it scrolls.
                itemBuilder: (context, index) {
                  final item = items[index % items.length];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: item.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          item.label,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: item.color,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          item.value,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
