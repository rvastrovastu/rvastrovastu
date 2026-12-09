import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/l10n_extension.dart';
import '../../core/theme/app_colors.dart';
import '../../features/astrology/presentation/utils/astrology_localization.dart';
import '../../features/panchang/presentation/utils/panchang_localization.dart';
import '../../features/reminders/presentation/providers/reminder_providers.dart';
import '../../l10n/app_localizations.dart';
import '../pooja_text.dart';
import 'sky_facts.dart';
import 'sky_providers.dart';

Color skyPlanetColor(SkyPlanet p) => switch (p) {
  SkyPlanet.sun => const Color(0xFFF7B733),
  SkyPlanet.moon => const Color(0xFFE8E6F5),
  SkyPlanet.mars => const Color(0xFFE0605A),
  SkyPlanet.mercury => const Color(0xFF6FC79A),
  SkyPlanet.jupiter => const Color(0xFFF7CF78),
  SkyPlanet.venus => const Color(0xFFF2A7C3),
  SkyPlanet.saturn => const Color(0xFF8EA6E8),
  SkyPlanet.rahu => const Color(0xFFA99BD1),
  SkyPlanet.ketu => const Color(0xFFC9A27E),
};

String _initial(String name) =>
    name.trim().isEmpty ? '?' : name.trim().characters.first;

/// Today: the Moon's nakshatra, every graha's rashi and the next sign
/// change. Opens the full list.
class SkyTodayCard extends ConsumerWidget {
  const SkyTodayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = PoojaText.of(context);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final facts = ref.watch(skyFactsProvider).value;
    if (facts == null) return const SizedBox.shrink();

    final moon = facts.planet(SkyPlanet.moon);
    final next = facts.upcoming.firstOrNull;
    final time = DateFormat.jm(l10n.localeName);
    final date = DateFormat.MMMd(l10n.localeName);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push('/sky'),
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1C2160), AppColors.surface],
            ),
            border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.public_rounded,
                    color: AppColors.accent,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.skyTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          t.skySubtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.nightlight_round,
                      size: 16,
                      color: AppColors.primaryLight,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        t.skyMoonLine(
                          nakshatra: localizedNakshatra(
                            l10n,
                            moon.nakshatraName,
                          ),
                          time: facts.moonNakshatraEnds == null
                              ? '—'
                              : time.format(facts.moonNakshatraEnds!.toLocal()),
                          next: localizedNakshatra(
                            l10n,
                            skyNakshatraNames[facts.moonNextNakshatra],
                          ),
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 92,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: facts.planets.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (context, i) =>
                      _PlanetChip(place: facts.planets[i], l10n: l10n, t: t),
                ),
              ),
              if (next != null) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.swap_horiz_rounded,
                        size: 16,
                        color: AppColors.accent,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          t.skyNextChange(
                            planet: l10n.planetName(next.planet.key),
                            sign: l10n.rashiName(skySignNames[next.to]),
                            date: date.format(next.at.toLocal()),
                          ),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanetChip extends StatelessWidget {
  final PlanetNow place;
  final AppLocalizations l10n;
  final PoojaText t;

  const _PlanetChip({required this.place, required this.l10n, required this.t});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = skyPlanetColor(place.planet);
    final name = l10n.planetName(place.planet.key);
    return SizedBox(
      width: 74,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              _PlanetDot(color: color, label: _initial(name)),
              if (place.retrograde)
                Positioned(
                  right: -4,
                  top: -2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF9C8A),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'R',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        color: AppColors.background,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            l10n.rashiName(place.signName),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanetDot extends StatelessWidget {
  final Color color;
  final String label;
  final double size;

  const _PlanetDot({required this.color, required this.label, this.size = 40});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        center: const Alignment(-0.3, -0.4),
        colors: [Color.lerp(color, Colors.white, 0.35)!, color],
      ),
      boxShadow: [
        BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 10),
      ],
    ),
    child: Text(
      label,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: AppColors.background,
        fontWeight: FontWeight.w900,
      ),
    ),
  );
}

/// Every graha's rashi, nakshatra and next sign change, the sign changes
/// coming up, and the notification switch.
class SkyPage extends ConsumerWidget {
  const SkyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = PoojaText.of(context);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final async = ref.watch(skyFactsProvider);
    final settings = ref.watch(reminderSettingsProvider).value;
    final date = DateFormat.MMMd(l10n.localeName);
    final dateTime = DateFormat.MMMd(l10n.localeName).add_jm();

    return Scaffold(
      appBar: AppBar(title: Text(t.skyTitle)),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(skyFactsProvider),
            child: Text(t.retry),
          ),
        ),
        data: (facts) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(skyFactsProvider),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                t.skyNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Column(
                  children: [
                    for (final p in facts.planets)
                      ListTile(
                        leading: _PlanetDot(
                          color: skyPlanetColor(p.planet),
                          label: _initial(l10n.planetName(p.planet.key)),
                          size: 36,
                        ),
                        title: Row(
                          children: [
                            Flexible(
                              child: Text(
                                '${l10n.planetName(p.planet.key)} · '
                                '${l10n.rashiName(p.signName)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (p.retrograde) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: const Color(
                                    0xFFFF9C8A,
                                  ).withValues(alpha: 0.2),
                                ),
                                child: Text(
                                  t.skyRetro,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: const Color(0xFFFF9C8A),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        subtitle: Text(
                          [
                            '${localizedNakshatra(l10n, p.nakshatraName)} '
                                '${t.skyPada(n: p.pada)}',
                            if (p.nextSignAt != null && p.nextSign != null)
                              t.skyMovesOn(
                                sign: l10n.rashiName(skySignNames[p.nextSign!]),
                                date: p.planet == SkyPlanet.moon
                                    ? dateTime.format(p.nextSignAt!.toLocal())
                                    : date.format(p.nextSignAt!.toLocal()),
                              ),
                          ].join('\n'),
                        ),
                        isThreeLine: p.nextSignAt != null,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                t.skyComingUp,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              if (facts.upcoming.isEmpty)
                Text(t.skyNoChanges)
              else
                Card(
                  child: Column(
                    children: [
                      for (final c in facts.upcoming)
                        ListTile(
                          dense: true,
                          leading: _PlanetDot(
                            color: skyPlanetColor(c.planet),
                            label: _initial(l10n.planetName(c.planet.key)),
                            size: 30,
                          ),
                          title: Text(
                            t.skyEnters(
                              planet: l10n.planetName(c.planet.key),
                              sign: l10n.rashiName(skySignNames[c.to]),
                            ),
                          ),
                          trailing: Text(
                            dateTime.format(c.at.toLocal()),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              if (settings != null)
                Card(
                  child: SwitchListTile(
                    secondary: const Icon(Icons.notifications_active_outlined),
                    title: Text(t.skyNotify),
                    subtitle: Text(t.skyNotifySub),
                    value: settings.transitsEnabled,
                    onChanged: (value) async {
                      final messenger = ScaffoldMessenger.of(context);
                      final granted = await ref
                          .read(reminderSettingsProvider.notifier)
                          .save(
                            settings.copyWith(
                              transitsEnabled: value,
                              configured: true,
                            ),
                          );
                      if (!granted) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(l10n.remindersPermissionDenied),
                          ),
                        );
                      }
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
