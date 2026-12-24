import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/location/current_location_provider.dart';
import '../../../../core/share/share_card.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/moon_phase_disc.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../pooja/pooja_text.dart';
import '../../../../pooja/sadhana/sadhana_providers.dart';
import '../../../../pooja/today/today_sky.dart';
import '../../../astrology/presentation/utils/astrology_localization.dart';
import '../../../birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../../daily_loop/presentation/daily_loop_providers.dart';
import '../../../daily_loop/presentation/widgets/family_day_card.dart';
import '../../../daily_loop/presentation/widgets/ritual_tiles.dart';
import '../../../horoscope/domain/entities/daily_horoscope.dart';
import '../../../horoscope/presentation/providers/daily_horoscope_provider.dart';
import '../../../horoscope/presentation/providers/week_ahead_provider.dart';
import '../../../numerology/domain/numerology.dart';
import '../../../numerology/domain/numerology_forecast.dart';
import '../../../numerology/presentation/widgets/numerology_strings.dart';
import '../../../numerology/presentation/widgets/numerology_today_section.dart';
import '../../../panchang/domain/entities/daily_panchang.dart';
import '../../../panchang/domain/entities/daily_panchang_input.dart';
import '../../../panchang/presentation/providers/daily_panchang_provider.dart';
import '../../../panchang/presentation/providers/panchang_location_provider.dart';
import '../../../panchang/presentation/utils/panchang_localization.dart';
import '../../../your_day/domain/day_strength.dart';
import 'today_listen.dart';
import 'today_ticker.dart';

/// The top of Today, as in the prototype: the scrolling strip across the
/// whole width, the logo row (streak and the ⋯ menu), then one sky card.
/// The card follows the real sun and holds the greeting with a profile
/// switch, a Rahu Kaal countdown, the sun's path with today's tithi, the
/// day's line for Today or Tomorrow (Next 7 days and the month open their
/// pages), chips for the day, the lucky number and colour and the best
/// window, and Send to family.
class TodayHero extends ConsumerStatefulWidget {
  final DateTime now;

  /// Opens the menu (language, Premium, settings, help).
  final VoidCallback onMenu;

  const TodayHero({super.key, required this.now, required this.onMenu});

  @override
  ConsumerState<TodayHero> createState() => _TodayHeroState();
}

class _TodayHeroState extends ConsumerState<TodayHero> {
  /// 0 for today, 1 for tomorrow.
  int _day = 0;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The strip runs edge to edge under the status bar.
        DecoratedBox(
          decoration: const BoxDecoration(
            color: Color(0xFF0A0C26),
            border: Border(bottom: BorderSide(color: Color(0xFF2E356F))),
          ),
          child: Padding(
            padding: EdgeInsets.only(top: top),
            child: const TodayTicker(),
          ),
        ),
        _Header(onMenu: widget.onMenu),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
          child: _skyCard(context),
        ),
      ],
    );
  }

  Widget _skyCard(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final place = ref.watch(panchangPlaceProvider);
    final location = place.value?.location;
    var localNow = widget.now;
    AsyncValue<DailyPanchang>? panchangAsync;
    if (location != null) {
      try {
        localNow = tz.TZDateTime.from(
          widget.now.toUtc(),
          tz.getLocation(location.timezone),
        );
      } catch (_) {}
      panchangAsync = ref.watch(
        dailyPanchangProvider(
          DailyPanchangInput(
            date: DateTime(localNow.year, localNow.month, localNow.day),
            latitude: location.latitude,
            longitude: location.longitude,
            timezone: location.timezone,
          ),
        ),
      );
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

    final profile = ref.watch(birthProfileProvider);
    final firstName = profile?.name.trim().split(' ').first ?? '';
    final city =
        location?.city ??
        location?.timezone.split('/').last.replaceAll('_', ' ') ??
        '';

    final reading = _day == 0
        ? ref.watch(dailyHoroscopeProvider).value
        : _tomorrow(ref.watch(weekAheadProvider(2)).value);
    final rahu = panchang == null
        ? null
        : rahuPill(l10n, panchang.rahuKaal, day, clock);

    final white70 = Colors.white.withValues(alpha: 0.7);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: phase.colors,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
        ),
        child: SkyStars(
          opacity: phase.starOpacity,
          twinkle: true,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting, with the name as the profile switch.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    children: [
                      Text(
                        firstName.isEmpty
                            ? skyGreeting(l10n, localNow.hour)
                            : '${skyGreeting(l10n, localNow.hour)}, ',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      if (firstName.isNotEmpty)
                        Semantics(
                          button: true,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => _switchProfile(context),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  firstName,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFFFD08A),
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_drop_down_rounded,
                                  color: Color(0xFFFFD08A),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  [
                    DateFormat.MMMEd(l10n.localeName).format(localNow),
                    if (city.isNotEmpty) city,
                  ].join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(color: white70),
                ),
                if (rahu != null) ...[
                  const SizedBox(height: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => context.push('/muhurat?section=rahuKaal'),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A1630),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFF59AB0)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            size: 14,
                            color: Color(0xFFFFD3DD),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            rahu,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: const Color(0xFFFFD3DD),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                SkySunArc(
                  height: 124,
                  phase: phase,
                  progress: phase.progress(clock, rise, set),
                  tithiIndex: tithiIndex,
                  riseLabel: panchang?.sunrise,
                  setLabel: panchang?.sunset,
                  center: SkyTithiLabel(
                    compact: true,
                    panchang: panchang,
                    tithiIndex: tithiIndex,
                    loading:
                        place.isLoading || (panchangAsync?.isLoading ?? false),
                    failed:
                        (panchangAsync?.hasError ?? false) ||
                        (!place.isLoading && location == null),
                    noPlace: !place.isLoading && location == null,
                    onRetry: () => location == null
                        ? ref.invalidate(currentLocationProvider)
                        : ref.invalidate(dailyPanchangProvider),
                  ),
                ),
                if (profile != null) ...[
                  const SizedBox(height: 10),
                  _Periods(
                    selected: _day,
                    onDay: (d) => setState(() => _day = d),
                  ),
                  if (reading != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      l10n.horoscopeHeadline(reading.headlineKey),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _Chips(
                      reading: reading,
                      date: day.add(Duration(days: _day)),
                      showBestWindow: _day == 0,
                    ),
                    const SizedBox(height: 12),
                    // As in the prototype: hear the day, or send it.
                    Row(
                      children: [
                        Expanded(
                          child: ListenButton(
                            script: () => _speech(
                              l10n,
                              PoojaText.of(context),
                              reading,
                              panchang,
                              localNow,
                              firstName,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => FamilyDayCard.shareFamilyDay(
                              context,
                              _shareText(
                                l10n,
                                PoojaText.of(context),
                                reading,
                                panchang,
                                localNow,
                              ),
                            ),
                            icon: const Icon(Icons.share_rounded, size: 18),
                            label: _Fit(l10n.todaySendFamily),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              textStyle: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              foregroundColor: const Color(0xFFFFE3B3),
                              backgroundColor: Colors.black.withValues(
                                alpha: 0.18,
                              ),
                              side: const BorderSide(color: Color(0xFFFFE3B3)),
                              minimumSize: const Size.fromHeight(46),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static DailyHoroscope? _tomorrow(List<DailyHoroscope>? days) =>
      days != null && days.length > 1 ? days[1] : null;

  String _shareText(
    AppLocalizations l10n,
    PoojaText t,
    DailyHoroscope reading,
    DailyPanchang? panchang,
    DateTime localNow,
  ) => [
    'RV Astro Vastu · '
        '${DateFormat.MMMEd(l10n.localeName).format(localNow.add(Duration(days: _day)))}',
    l10n.horoscopeHeadline(reading.headlineKey),
    if (panchang != null && _day == 0) ...[
      '${localizedTithi(l10n, panchang.tithi)}'
          ' · ${localizedNakshatra(l10n, panchang.nakshatra)}',
      '${t.rahuKaal}: ${panchang.rahuKaal}',
    ],
    '',
    l10n.familyShareInvite(appShareUrl),
  ].join('\n');

  /// About 30 seconds of speech: the greeting and date, today's tithi and
  /// star, the day's line and verdict, Rahu Kaal and Abhijit, the lucky
  /// number and colour, and the best window. For Tomorrow: the date, the
  /// line, the verdict and the lucky number.
  String _speech(
    AppLocalizations l10n,
    PoojaText t,
    DailyHoroscope reading,
    DailyPanchang? panchang,
    DateTime localNow,
    String firstName,
  ) {
    final date = localNow.add(Duration(days: _day));
    final profile = ref.read(birthProfileProvider);
    final lucky = profile == null ? null : luckyFor(profile.dateOfBirth, date);
    String? best;
    final muhurat = _day == 0 ? ref.read(personalMuhuratProvider).value : null;
    if (muhurat != null && muhurat.windows.isNotEmpty) {
      try {
        final w = muhurat.windows.first;
        final zone = tz.getLocation(muhurat.timezone);
        final format = MaterialLocalizations.of(context);
        best =
            '${l10n.forYouTimingsTitle}: '
            '${format.formatTimeOfDay(TimeOfDay.fromDateTime(tz.TZDateTime.from(w.start, zone)))}'
            ', ${l10n.planetName(w.hora)}';
      } catch (_) {}
    }

    return [
          if (_day == 0)
            firstName.isEmpty
                ? skyGreeting(l10n, localNow.hour)
                : '${skyGreeting(l10n, localNow.hour)}, $firstName',
          DateFormat.MMMMEEEEd(l10n.localeName).format(date),
          if (panchang != null && _day == 0)
            '${localizedTithi(l10n, panchang.tithi)}, '
                '${localizedNakshatra(l10n, panchang.nakshatra)}',
          l10n.horoscopeHeadline(reading.headlineKey),
          l10n.yourDayVerdict(reading.verdict.name),
          l10n.todayScore(reading.strength.score),
          l10n.todayGoodFor(reading.strength.goodForKey),
          if (panchang != null && _day == 0) ...[
            '${t.rahuKaal}: ${spokenRange(panchang.rahuKaal, l10n.localeName)}',
            '${t.abhijit}: ${spokenRange(panchang.muhurat, l10n.localeName)}',
          ],
          if (lucky != null) ...[
            '${NumStr.of(context, 'luckyNumbers')}: ${lucky.number}',
            '${NumStr.of(context, 'luckyColour')}: '
                '${l10n.numerologyLuckyColour('n${lucky.mulank}')}',
          ],
          ?best,
        ]
        // Each part once, ending in one full stop.
        .map((line) => line.trim().replaceFirst(RegExp(r'[.।!]+$'), ''))
        .where((line) => line.isNotEmpty)
        .join('. ');
  }

  /// Whose day: every saved profile, then Add to manage them.
  void _switchProfile(BuildContext context) {
    final l10n = context.l10n;
    final profiles = ref.read(birthProfilesProvider);
    final active = ref.read(birthProfileProvider)?.id;
    if (profiles.length < 2) {
      context.push('/saved-profiles');
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.background,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final p in profiles)
              ListTile(
                leading: Icon(
                  p.id == active
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: AppColors.primary,
                ),
                title: Text(p.name),
                onTap: () {
                  Navigator.of(sheet).pop();
                  if (p.id != active) {
                    ref
                        .read(birthProfilesProvider.notifier)
                        .setActiveProfile(p.id);
                  }
                },
              ),
            ListTile(
              leading: const Icon(Icons.add_rounded),
              title: Text(l10n.familyAdd),
              onTap: () {
                Navigator.of(sheet).pop();
                context.push('/saved-profiles');
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// "Rahu Kaal in 1h 42m", "Rahu Kaal now · until 4:00 PM", or null once it
/// is over or when [range] can't be read.
String? rahuPill(
  AppLocalizations l10n,
  String range,
  DateTime day,
  DateTime clock,
) {
  final parts = range.split(RegExp(r'\s*[–-]\s*'));
  if (parts.length != 2) return null;
  final start = parseClock(parts[0], day);
  final end = parseClock(parts[1], day);
  if (start == null || end == null) return null;
  if (clock.isBefore(start)) {
    final left = start.difference(clock);
    final h = left.inHours;
    final m = left.inMinutes % 60;
    return l10n.todayRahuIn(h > 0 ? '${h}h ${m}m' : '${m}m');
  }
  if (clock.isBefore(end)) return l10n.todayRahuNow(parts[1].trim());
  return null;
}

/// Logo and name, the streak, the language and the ⋯ menu.
class _Header extends ConsumerWidget {
  final VoidCallback onMenu;

  const _Header({required this.onMenu});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final today = ref.watch(loopTodayProvider);
    final log = ref.watch(sadhanaProvider).value ?? const SadhanaLog({});
    final remedy = ref.watch(dailyLoopProvider).value?.remedyDays ?? const {};
    final streak = ritualStreak(log, remedy, today);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 14, 4),
      child: Row(
        children: [
          const AppLogo(size: 36, glow: true),
          const SizedBox(width: 9),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'RV ASTRO VASTU',
                  maxLines: 1,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: const Color(0xFFF7C76A),
                  ),
                ),
              ),
            ),
          ),
          Tooltip(
            message: l10n.dailyRemedyStreak(streak),
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 11),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2410),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFF5A4A1A)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.local_fire_department_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$streak',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          _RoundButton(
            icon: Icons.translate_rounded,
            tooltip: l10n.homeLanguage,
            onTap: () => context.push('/language?edit=true'),
          ),
          const SizedBox(width: 6),
          _RoundButton(
            icon: Icons.more_horiz_rounded,
            tooltip: l10n.menuOpen,
            onTap: onMenu,
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: const Color(0xFF1C2150),
      shape: const CircleBorder(side: BorderSide(color: Color(0xFF2E356F))),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: 40,
          child: Icon(icon, size: 20, color: const Color(0xFFC9CCE3)),
        ),
      ),
    ),
  );
}

/// Today and Tomorrow change the line in the card; Next 7 days and This
/// month open their pages.
class _Periods extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onDay;

  const _Periods({required this.selected, required this.onDay});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = <(String, VoidCallback, bool)>[
      (l10n.today, () => onDay(0), selected == 0),
      (l10n.tomorrow, () => onDay(1), selected == 1),
      (l10n.planNext7Days, () => context.push('/week-ahead'), false),
      (l10n.partnerThisMonth, () => context.push('/rashifal'), false),
    ];

    return Row(
      children: [
        for (final (label, onTap, on) in tabs)
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 4),
              child: Semantics(
                selected: on,
                child: Material(
                  color: on ? Colors.white : Colors.transparent,
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: on
                                    ? const Color(0xFF17194A)
                                    : Colors.white,
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The day out of 10, the lucky number and colour, the best window, and
/// what the day is good for.
class _Chips extends ConsumerWidget {
  final DailyHoroscope reading;
  final DateTime date;
  final bool showBestWindow;

  const _Chips({
    required this.reading,
    required this.date,
    required this.showBestWindow,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final chips = <Widget>[
      // The day out of 10; the verdict in words is in Listen.
      _Chip(
        label: l10n.todayScore(reading.strength.score),
        filled: true,
        tint: switch (reading.verdict) {
          DayVerdict.good => AppColors.success,
          DayVerdict.mixed => AppColors.primary,
          DayVerdict.caution => const Color(0xFFFF9C8A),
        },
        onTap: () => context.push('/rashifal'),
      ),
    ];

    final profile = ref.watch(birthProfileProvider);
    if (profile != null) {
      final (:number, :mulank) = luckyFor(profile.dateOfBirth, date);
      void numbers() => context.push('/numerology');
      chips.addAll([
        _Chip(
          label: '${NumStr.of(context, 'luckyNumbers')} $number',
          onTap: numbers,
        ),
        _Chip(
          label: _capital(l10n.numerologyLuckyColour('n$mulank')),
          lead: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: luckyColourFor(mulank),
              border: Border.all(color: Colors.white70),
            ),
          ),
          onTap: numbers,
        ),
      ]);
    }

    final muhurat = showBestWindow
        ? ref.watch(personalMuhuratProvider).value
        : null;
    if (muhurat != null && muhurat.windows.isNotEmpty) {
      try {
        final w = muhurat.windows.first;
        final zone = tz.getLocation(muhurat.timezone);
        final format = MaterialLocalizations.of(context);
        String time(DateTime utc) => format.formatTimeOfDay(
          TimeOfDay.fromDateTime(tz.TZDateTime.from(utc, zone)),
        );
        chips.add(
          _Chip(
            label: '${time(w.start)} · ${l10n.planetName(w.hora)}',
            lead: const Icon(
              Icons.access_time_filled_rounded,
              size: 14,
              color: AppColors.success,
            ),
            onTap: () => context.push('/muhurat'),
          ),
        );
      } catch (_) {}
    }

    chips.add(
      _Chip(
        label: l10n.todayGoodFor(reading.strength.goodForKey),
        onTap: () => context.push('/rashifal'),
      ),
    );

    return Wrap(spacing: 6, runSpacing: 6, children: chips);
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Widget? lead;
  final bool filled;
  final Color tint;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.onTap,
    this.lead,
    this.filled = false,
    this.tint = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: filled ? tint : Colors.white.withValues(alpha: 0.12),
    shape: const StadiumBorder(),
    child: InkWell(
      customBorder: const StadiumBorder(),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (lead case final icon?) ...[icon, const SizedBox(width: 6)],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: filled ? const Color(0xFF1A1300) : Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

String _capital(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// A button label on one line that shrinks rather than cuts off.
class _Fit extends StatelessWidget {
  final String text;

  const _Fit(this.text);

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
}

/// The day's lucky number (the personal day number) and the birth number
/// whose colour is lucky.
({int number, int mulank}) luckyFor(DateTime dateOfBirth, DateTime date) {
  final report = const Numerology()(
    dateOfBirth: dateOfBirth,
    name: '',
    year: date.year,
  );
  final month = NumerologyForecast.personalMonth(
    report.personalYear,
    date.month,
  );
  return (
    number: NumerologyForecast.personalDay(month, date.day),
    mulank: report.mulank,
  );
}

/// "02:30 PM – 04:00 PM" as a voice should say it, in the app language's
/// own time format: "2:30 PM - 4:00 PM" in English. Unreadable parts are
/// kept as they are, without leading zeros.
String spokenRange(String range, [String locale = 'en']) {
  final day = DateTime(2000);
  final format = DateFormat.jm(locale);
  return range
      .split(RegExp(r'\s*[–-]\s*'))
      .map((part) {
        final time = parseClock(part, day);
        return time == null
            ? part.replaceAllMapped(RegExp(r'(?<!\d)0(\d:)'), (m) => m[1]!)
            // A plain space before AM/PM, not the narrow one, for voices.
            : format.format(time).replaceAll('\u202f', ' ');
      })
      .join(' - ');
}
