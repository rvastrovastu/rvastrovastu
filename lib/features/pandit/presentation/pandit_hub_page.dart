import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/config/app_edition.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_service.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../dosha/presentation/providers/dosha_provider.dart';
import '../../festivals/presentation/providers/festival_calendar_provider.dart';
import '../../vastu/layout/domain/vastu_analysis.dart';
import '../../vastu/layout/domain/vastu_layout.dart';
import '../../vastu/layout/presentation/vastu_layout_providers.dart';
import '../data/pandit_repository.dart';
import '../domain/pandit.dart';
import '../domain/pandit_suggestions.dart';
import 'pandit_providers.dart';
import 'widgets/pandit_widgets.dart';

/// The family's bookings for the Pandit tab; empty without a session (the
/// tab never starts a guest session just to look).
final panditHubBookingsProvider =
    FutureProvider.autoDispose<List<PanditBooking>>((ref) async {
      ref.watch(authUserIdProvider);
      if (AuthService().currentUser == null) return const [];
      try {
        return await ref.watch(panditRepositoryProvider).myBookings();
      } catch (_) {
        return const [];
      }
    });

/// "For you": suggestions from the chart, the calendar, Vastu plans and
/// the family. Each source is optional; one failing leaves the others.
final panditSuggestionsProvider =
    FutureProvider.autoDispose<List<PanditSuggestion>>((ref) async {
      final profile = ref.watch(birthProfileProvider);
      final family = ref.watch(birthProfilesProvider);
      final now = DateTime.now();
      // No dosha suggestions in the App Store pooja app (it has no charts)
      // or in a new user's first week.
      final showChart =
          !AppEdition.pooja &&
          profile != null &&
          chartSuggestionsReady(profile.createdAt, now);
      final doshaFuture = !showChart
          ? null
          : ref.watch(doshaReportProvider.future);
      final calendarFuture = ref.watch(upcomingAllFestivalsProvider.future);
      final plansFuture = ref.watch(vastuLayoutsProvider.future);

      Future<T?> safe<T>(Future<T> f) async {
        try {
          return await f.timeout(const Duration(seconds: 20));
        } catch (_) {
          return null;
        }
      }

      final dosha = doshaFuture == null ? null : await safe(doshaFuture);
      final calendar = await safe(calendarFuture);
      final plans = await safe(plansFuture);
      return panditSuggestions(
        today: now,
        chart: dosha == null || profile == null
            ? null
            : (
                name: profile.name,
                manglik: dosha.manglik.isEffectivelyManglik,
                kaalSarp: dosha.kaalSarp.isPresent,
                sadeSati: dosha.sadeSati.isActive,
                pitra: dosha.pitra.isPresent,
              ),
        upcoming: calendar?.observances ?? const [],
        plans: [
          for (final layout in plans ?? const [])
            (name: layout.name, majorIssues: _majorIssues(layout)),
        ],
        family: family,
      );
    });

int _majorIssues(VastuLayout layout) {
  try {
    return VastuAnalysis.of(layout).majorCount;
  } catch (_) {
    return 0;
  }
}

/// Occasions on the Pandit tab and their poojas.
enum PoojaCategory {
  popular([
    Pooja.satyanarayan,
    Pooja.grihaPravesh,
    Pooja.ganesh,
    Pooja.lakshmi,
    Pooja.rudrabhishek,
    Pooja.havan,
  ]),
  home([
    Pooja.grihaPravesh,
    Pooja.vastuShanti,
    Pooja.havan,
    Pooja.satyanarayan,
  ]),
  family([
    Pooja.namkaran,
    Pooja.annaprashan,
    Pooja.mundan,
    Pooja.upanayana,
    Pooja.vivah,
  ]),
  planets([
    Pooja.navgraha,
    Pooja.kaalSarp,
    Pooja.mahamrityunjaya,
    Pooja.rudrabhishek,
  ]),
  festivals([
    Pooja.lakshmi,
    Pooja.ganesh,
    Pooja.rudrabhishek,
    Pooja.sundarkand,
    Pooja.satyanarayan,
  ]),
  remembrance([Pooja.shraddh, Pooja.havan]),
  talk([Pooja.consultation]);

  final List<Pooja> poojas;

  const PoojaCategory(this.poojas);

  /// The occasions this app shows. The App Store pooja app leaves out the
  /// planet shanti poojas and consultations.
  static List<PoojaCategory> get shown => AppEdition.pooja
      ? const [popular, home, family, festivals, remembrance]
      : values;
}

/// The Pandit tab: the next pooja, at home or online, search, "For you",
/// occasions with real "from" prices, top pandits, Talk to a Pandit,
/// repeat and past bookings, and why families book here.
class PanditHubPage extends ConsumerStatefulWidget {
  const PanditHubPage({super.key});

  @override
  ConsumerState<PanditHubPage> createState() => _PanditHubPageState();
}

class _PanditHubPageState extends ConsumerState<PanditHubPage> {
  PoojaCategory _category = PoojaCategory.popular;

  void _find(Pooja pooja) {
    final mode = ref.read(panditModeProvider);
    final zip = ref.read(savedPanditZipProvider).value;
    context.push(findPanditPath(pooja: pooja, zip: zip, mode: mode));
  }

  Future<void> _editZip() async {
    final l10n = context.l10n;
    final country = currentPanditCountry(ref);
    final india = country == PanditCountry.india;
    final zip = await showDialog<String>(
      context: context,
      builder: (context) => _PlaceDialog(
        india: india,
        initial: ref.read(savedPanditZipProvider).value ?? '',
      ),
    );
    if (zip == null || !mounted) return;
    if (!country.isPostalCode(zip)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(india ? l10n.panditPinInvalid : l10n.panditZipInvalid),
        ),
      );
      return;
    }
    await ref.read(savedPanditZipProvider.notifier).set(zip);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final mode = ref.watch(panditModeProvider);
    final country = currentPanditCountry(ref);
    final saved = ref.watch(savedPanditZipProvider).value ?? '';
    final zip = country.isPostalCode(saved) ? saved : '';
    final online = mode == PanditMode.online;
    final area = (zip: zip, mode: mode, country: country);
    final hasArea = online || zip.isNotEmpty;
    final prices = hasArea
        ? ref.watch(poojaPricesProvider(area)).value ?? const {}
        : const <Pooja, PoojaPrice>{};
    final bookings = ref.watch(panditHubBookingsProvider).value ?? const [];
    final next =
        (bookings
                .where(
                  (b) =>
                      b.status.isOpen &&
                      b.status != PanditBookingStatus.due &&
                      b.slotEnd.isAfter(DateTime.now()),
                )
                .toList()
              ..sort((a, b) => a.slotStart.compareTo(b.slotStart)))
            .firstOrNull;
    final due = bookings
        .where((b) => b.status == PanditBookingStatus.due)
        .toList();
    final toRate = bookings
        .where((b) => b.status == PanditBookingStatus.completed && !b.reviewed)
        .take(1)
        .toList();
    final lastDone = bookings
        .where((b) => b.status == PanditBookingStatus.completed)
        .take(1)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.panditBookTitle),
        actions: [
          TextButton.icon(
            key: const ValueKey('hubMyBookings'),
            onPressed: () => context.push('/pandit/bookings'),
            icon: const Icon(Icons.event_note_rounded),
            label: Text(l10n.panditMyBookings),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(panditHubBookingsProvider);
          ref.invalidate(poojaPricesProvider(area));
          ref.invalidate(topPanditsProvider(area));
        },
        child: ListView(
          key: const ValueKey('panditHub'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            if (next != null) ...[
              _NextPoojaCard(booking: next),
              const SizedBox(height: 16),
            ],

            // ---- USA or India, at home or online, search, ZIP / PIN
            PanditCountrySwitch(
              country: country,
              onChanged: (c) => ref.read(panditCountryProvider.notifier).set(c),
            ),
            const SizedBox(height: 8),
            PanditModeSwitch(
              mode: mode,
              onChanged: (m) => ref.read(panditModeProvider.notifier).set(m),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _PoojaSearch(onPick: _find)),
                if (!online) ...[
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    key: const ValueKey('hubZip'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 52),
                    ),
                    onPressed: _editZip,
                    icon: const Icon(Icons.location_on_outlined, size: 18),
                    label: Text(
                      zip.isNotEmpty
                          ? zip
                          : country == PanditCountry.india
                          ? l10n.panditHubSetPin
                          : l10n.panditHubSetZip,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Text(
              online
                  ? l10n.panditOnlineNote
                  : zip.isNotEmpty
                  ? l10n.panditHomeNote
                  : country == PanditCountry.india
                  ? l10n.panditHubPinPrompt
                  : l10n.panditHubZipPrompt,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            if (country.paysDirect)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.panditPayDirectShort,
                  key: const ValueKey('hubPayDirect'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.accent,
                  ),
                ),
              ),

            // ---- For you
            const _ForYou(),

            // ---- Browse by occasion
            const SizedBox(height: 20),
            Text(l10n.panditHubBrowse, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: PoojaCategory.shown.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final c = PoojaCategory.shown[i];
                  return ChoiceChip(
                    key: ValueKey('hubCategory_${c.name}'),
                    selected: c == _category,
                    onSelected: (_) => setState(() => _category = c),
                    label: Text(l10n.panditCategory(c.name)),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, box) {
                final columns = box.maxWidth > 560 ? 3 : 2;
                final width = (box.maxWidth - 10 * (columns - 1)) / columns;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final p in _category.poojas)
                      SizedBox(
                        width: width,
                        child: _PoojaTile(
                          pooja: p,
                          price: prices[p],
                          showPrice: hasArea,
                          onTap: () => _find(p),
                        ),
                      ),
                  ],
                );
              },
            ),

            // ---- Top pandits
            if (hasArea) _TopPandits(area: area),

            // ---- Talk to a Pandit (was the Consult tab). Not in the App
            // Store pooja app.
            if (!AppEdition.pooja) ...[
              const SizedBox(height: 20),
              Text(l10n.panditHubTalk, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      key: const ValueKey('hubTalkAstrologer'),
                      leading: const Icon(Icons.support_agent_rounded),
                      title: Text(l10n.panditHubTalkAstrologer),
                      subtitle: Text(l10n.panditHubTalkAstrologerNote),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push('/consult'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      key: const ValueKey('hubTalkPandit'),
                      leading: const Icon(Icons.videocam_outlined),
                      title: Text(l10n.panditHubTalkPandit),
                      subtitle: Text(l10n.panditHubTalkPanditNote),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push(
                        findPanditPath(
                          pooja: Pooja.consultation,
                          mode: PanditMode.online,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // ---- Repeat and past
            if (due.isNotEmpty || toRate.isNotEmpty || lastDone.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(l10n.panditHubRepeat, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final b in due)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    key: ValueKey('hubDue_${b.id}'),
                    leading: const Icon(Icons.repeat_rounded),
                    title: Text(poojaLabel(l10n, b.pooja)),
                    subtitle: Text(
                      l10n.panditHubDue(
                        formatSlot(
                          context,
                          b.slotStart,
                          bookingZone(b, ref.watch(viewerTimeZoneProvider)),
                        ),
                      ),
                    ),
                    trailing: FilledButton(
                      onPressed: () =>
                          context.push('/pandit/bookings?id=${b.id}'),
                      child: Text(l10n.panditConfirm),
                    ),
                  ),
                ),
              for (final b in {...toRate, ...lastDone})
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    key: ValueKey('hubPast_${b.id}'),
                    leading: const Icon(Icons.history_rounded),
                    title: Text(poojaLabel(l10n, b.pooja)),
                    subtitle: Text(
                      [
                        if (b.panditName != null) b.panditName!,
                        DateFormat.MMMd(l10n.localeName).format(b.slotStart),
                      ].join(' · '),
                    ),
                    trailing: Wrap(
                      spacing: 4,
                      children: [
                        if (!b.reviewed)
                          TextButton(
                            onPressed: () =>
                                context.push('/pandit/bookings?id=${b.id}'),
                            child: Text(l10n.panditRateShort),
                          ),
                        TextButton(
                          onPressed: () => context.push(
                            findPanditPath(
                              pooja: b.pooja,
                              zip: b.zip,
                              mode: b.mode,
                            ),
                          ),
                          child: Text(l10n.panditBookAgain),
                        ),
                      ],
                    ),
                  ),
                ),
            ],

            // ---- Why families book here
            const SizedBox(height: 20),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.panditHubWhy, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    for (final t in [
                      l10n.panditHubTrust1,
                      l10n.panditHubTrust2,
                      l10n.panditHubTrust3,
                      l10n.panditHubTrust4,
                    ])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: AppColors.success,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(t, style: theme.textTheme.bodySmall),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton.icon(
                key: const ValueKey('hubJoinPartner'),
                onPressed: () => context.push('/partner'),
                icon: const Icon(Icons.handshake_outlined),
                label: Text(l10n.panditJoinAsPartner),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextPoojaCard extends ConsumerWidget {
  final PanditBooking booking;

  const _NextPoojaCard({required this.booking});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final b = booking;
    final today = DateTime.now();
    final days = DateTime(
      b.slotStart.toLocal().year,
      b.slotStart.toLocal().month,
      b.slotStart.toLocal().day,
    ).difference(DateTime(today.year, today.month, today.day)).inDays;
    return Card(
      key: const ValueKey('hubNextPooja'),
      margin: EdgeInsets.zero,
      color: AppColors.success.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.success.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${l10n.panditHubNext} · ${l10n.panditHubInDays(days < 0 ? 0 : days)}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.success,
                    ),
                  ),
                ),
                StatusChip(b.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(poojaLabel(l10n, b.pooja), style: theme.textTheme.titleLarge),
            Text(
              [
                formatSlot(
                  context,
                  b.slotStart,
                  bookingZone(b, ref.watch(viewerTimeZoneProvider)),
                ),
                if (b.panditName != null) b.panditName!,
                if (b.isOnline) l10n.panditOnlineShort,
              ].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (b.status.isConfirmed)
                  FilledButton.icon(
                    onPressed: () => context.push('/pandit/vidhi/${b.id}'),
                    icon: const Icon(Icons.auto_stories_outlined),
                    label: Text(l10n.panditSamagriAndVidhi),
                  ),
                OutlinedButton(
                  onPressed: () => context.push('/pandit/bookings?id=${b.id}'),
                  child: Text(l10n.panditHubDetails),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Type a pooja's name; picking one opens the pandits for it.
class _PoojaSearch extends StatelessWidget {
  final ValueChanged<Pooja> onPick;

  const _PoojaSearch({required this.onPick});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Autocomplete<Pooja>(
      displayStringForOption: (p) => poojaLabel(l10n, p),
      optionsBuilder: (value) {
        final q = value.text.trim().toLowerCase();
        if (q.isEmpty) return const Iterable<Pooja>.empty();
        return Pooja.offered.where(
          (p) =>
              poojaLabel(l10n, p).toLowerCase().contains(q) ||
              p.name.toLowerCase().contains(q),
        );
      },
      onSelected: onPick,
      fieldViewBuilder: (context, controller, focus, submit) => TextField(
        key: const ValueKey('hubSearch'),
        controller: controller,
        focusNode: focus,
        onSubmitted: (_) => submit(),
        decoration: InputDecoration(
          hintText: l10n.panditHubSearchHint,
          prefixIcon: const Icon(Icons.search_rounded),
        ),
      ),
    );
  }
}

class _ForYou extends ConsumerWidget {
  const _ForYou();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final items = ref.watch(panditSuggestionsProvider).value ?? const [];
    if (items.isEmpty) return const SizedBox.shrink();
    final mode = ref.watch(panditModeProvider);
    final zip = ref.watch(savedPanditZipProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Text(l10n.panditHubForYou, style: theme.textTheme.titleMedium),
        Text(
          l10n.panditHubForYouNote,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 186,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final s = items[i];
              return SizedBox(
                width: 236,
                child: Card(
                  key: ValueKey('hubForYou_${s.reason.name}'),
                  margin: EdgeInsets.zero,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => context.push(
                      findPanditPath(pooja: s.pooja, zip: zip, mode: mode),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.panditSuggestionSource(s.source.name),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: _sourceColor(s.source),
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            poojaLabel(l10n, s.pooja),
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Expanded(
                            child: Text(
                              suggestionText(l10n, s),
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          Text(
                            l10n.panditSeePandits,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

Color _sourceColor(SuggestionSource s) => switch (s) {
  SuggestionSource.kundali => AppColors.accent,
  SuggestionSource.calendar => AppColors.primary,
  SuggestionSource.vastu => AppColors.success,
  SuggestionSource.family => AppColors.warning,
};

/// Why a pooja is suggested, in the person's language.
String suggestionText(AppLocalizations l10n, PanditSuggestion s) {
  final name = s.subject ?? '';
  final date = s.date == null
      ? ''
      : DateFormat.MMMEd(l10n.localeName).format(s.date!);
  return switch (s.reason) {
    SuggestionReason.manglik => l10n.panditSuggestManglik(name),
    SuggestionReason.kaalSarp => l10n.panditSuggestKaalSarp(name),
    SuggestionReason.sadeSati => l10n.panditSuggestSadeSati(name),
    SuggestionReason.pitra => l10n.panditSuggestPitra(name),
    SuggestionReason.festival => l10n.panditSuggestFestival(
      l10n.festivalName(s.observance?.name ?? ''),
      date,
    ),
    SuggestionReason.purnima => l10n.panditSuggestPurnima(date),
    SuggestionReason.vastu => l10n.panditSuggestVastu(name),
    SuggestionReason.namkaran => l10n.panditSuggestNamkaran(name),
    SuggestionReason.annaprashan => l10n.panditSuggestAnnaprashan(name),
    SuggestionReason.mundan => l10n.panditSuggestMundan(name),
    SuggestionReason.upanayana => l10n.panditSuggestUpanayana(name),
  };
}

class _PoojaTile extends StatelessWidget {
  final Pooja pooja;
  final PoojaPrice? price;
  final bool showPrice;
  final VoidCallback onTap;

  const _PoojaTile({
    required this.pooja,
    required this.price,
    required this.showPrice,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        key: ValueKey('hubPooja_${pooja.name}'),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                poojaLabel(l10n, pooja),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 2),
              Text(
                durationLabel(l10n, pooja.typicalMinutes),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (showPrice) ...[
                const SizedBox(height: 4),
                Text(
                  switch (price) {
                    null => l10n.panditNoneYet,
                    PoojaPrice(
                      minPriceCents: final int cents,
                      :final currency,
                    ) =>
                      l10n.panditFromPrice(formatMoney(cents, currency)),
                    _ => l10n.panditPriceOnRequest,
                  },
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: price == null
                        ? AppColors.textMuted
                        : AppColors.primary,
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

class _TopPandits extends ConsumerWidget {
  final PanditArea area;

  const _TopPandits({required this.area});

  Future<void> _open(BuildContext context, WidgetRef ref, TopPandit p) async {
    final l10n = context.l10n;
    final services = await ref
        .read(panditRepositoryProvider)
        .panditServices(p.id)
        .catchError((_) => <PanditService>[]);
    if (!context.mounted) return;
    final online = area.mode == PanditMode.online;
    final offered = [
      for (final s in services)
        if (!online || s.onlinePriceCents != null || s.priceOnRequest) s,
    ];
    final pooja = await showModalBottomSheet<Pooja>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(
                l10n.panditPickServiceTitle(p.name),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (offered.isEmpty)
              ListTile(title: Text(l10n.panditHubNoServices)),
            for (final s in offered)
              ListTile(
                key: ValueKey('hubService_${s.pooja.name}'),
                title: Text(poojaLabel(l10n, s.pooja)),
                subtitle: Text(durationLabel(l10n, s.minutes)),
                trailing: Text(
                  priceText(
                    l10n,
                    online ? s.onlinePriceCents : s.priceCents,
                    p.currency,
                  ),
                ),
                onTap: () => Navigator.pop(context, s.pooja),
              ),
          ],
        ),
      ),
    );
    if (pooja == null || !context.mounted) return;
    unawaited(
      context.push(bookPanditPath(p.id, pooja, zip: area.zip, mode: area.mode)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final online = area.mode == PanditMode.online;
    final async = ref.watch(topPanditsProvider(area));
    final pandits = async.value ?? const [];
    if (async.isLoading && pandits.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Text(
          online ? l10n.panditHubTopOnline : l10n.panditHubTopNear,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (pandits.isEmpty)
          Text(
            online ? l10n.panditHubTopEmptyOnline : l10n.panditHubTopEmpty,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
            ),
          )
        else
          SizedBox(
            height: 176,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: pandits.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final p = pandits[i];
                final photo = const PanditRepository().photoUrl(p.photoPath);
                return SizedBox(
                  width: 168,
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: InkWell(
                      key: ValueKey('hubTop_${p.id}'),
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _open(context, ref, p),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: AppColors.surfaceLight,
                              foregroundImage: photo == null
                                  ? null
                                  : NetworkImage(photo),
                              child: Text(
                                initialOf(p.name),
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              p.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall,
                            ),
                            RatingLabel(rating: p.rating, count: p.ratingCount),
                            Text(
                              [
                                if (p.place.isNotEmpty) p.place,
                                if (!online && p.distanceMiles != null)
                                  distanceText(
                                    l10n,
                                    p.distanceMiles!,
                                    p.country,
                                  ),
                              ].join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${l10n.panditIdVerified} · '
                              '${p.fromPriceCents == null ? l10n.panditPriceOnRequest : l10n.panditFromPrice(formatMoney(p.fromPriceCents!, p.currency))}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

/// The ZIP code (US) or PIN / city (India) the family searches near. Owns
/// its text field so it outlives the closing animation.
class _PlaceDialog extends StatefulWidget {
  final bool india;
  final String initial;

  const _PlaceDialog({required this.india, required this.initial});

  @override
  State<_PlaceDialog> createState() => _PlaceDialogState();
}

class _PlaceDialogState extends State<_PlaceDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.india ? l10n.panditPinOrCity : l10n.panditZipLabel),
      content: widget.india
          ? SizedBox(
              width: 360,
              child: SingleChildScrollView(
                child: IndiaPlaceField(
                  controller: _controller,
                  autofocus: true,
                  onSubmitted: (v) => Navigator.pop(context, v.trim()),
                  onPicked: (pin) => Navigator.pop(context, pin),
                ),
              ),
            )
          : TextField(
              key: const ValueKey('hubZipField'),
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              maxLength: 5,
              decoration: const InputDecoration(counterText: ''),
              onSubmitted: (v) => Navigator.pop(context, v.trim()),
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.panditKeep),
        ),
        FilledButton(
          key: const ValueKey('hubZipSave'),
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(l10n.partnerSave),
        ),
      ],
    );
  }
}
