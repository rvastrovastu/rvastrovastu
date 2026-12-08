import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/l10n_extension.dart';
import '../../core/theme/app_colors.dart';
import '../../features/birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../features/festivals/domain/entities/calendar_observance.dart';
import '../../features/festivals/guide/presentation/puja_guide_route.dart';
import '../../features/festivals/presentation/providers/festival_calendar_provider.dart';
import '../../features/panchang/domain/entities/daily_panchang_input.dart';
import '../../features/panchang/presentation/providers/daily_panchang_provider.dart';
import '../../features/panchang/presentation/providers/panchang_location_provider.dart';
import '../../features/panchang/presentation/utils/panchang_localization.dart';
import '../../features/pandit/presentation/pandit_hub_page.dart'
    show panditHubBookingsProvider;
import '../../features/pandit/presentation/pandit_providers.dart'
    show viewerTimeZoneProvider;
import '../../features/pandit/presentation/widgets/pandit_widgets.dart'
    show bookingZone, formatSlot, poojaLabel;
import '../../features/vastu/layout/domain/vastu_analysis.dart';
import '../../features/vastu/layout/presentation/vastu_layout_providers.dart';
import '../family/family_dates_providers.dart';
import '../family/family_page.dart' show FamilyDateTile;
import '../pooja_text.dart';
import '../sadhana/sadhana_providers.dart';

/// Today in the App Store pooja app: the city's Panchang, the next booked
/// pooja, the family's coming dates, three small daily practices, the
/// home's Vastu and booking a pandit. Nothing here is a reading or a
/// prediction.
class PoojaTodayPage extends ConsumerWidget {
  const PoojaTodayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = PoojaText.of(context);
    final theme = Theme.of(context);
    final name = ref.watch(birthProfileProvider)?.name.split(' ').first;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.greeting(name)),
        actions: [
          IconButton(
            tooltip: t.reminders,
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => context.push('/reminders'),
          ),
          IconButton(
            tooltip: t.account,
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.push('/account'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dailyPanchangProvider);
          ref.invalidate(panditHubBookingsProvider);
          ref.invalidate(familyDatesProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            const _PanchangCard(),
            const SizedBox(height: 14),
            const _UpNextCard(),
            const SizedBox(height: 14),
            const _FamilyWeekCard(),
            const SizedBox(height: 14),
            const _SadhanaCard(),
            const SizedBox(height: 14),
            const _VastuCard(),
            const SizedBox(height: 14),
            _Section(
              title: t.panditCardTitle,
              color: const Color(0xFF2A2410),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.panditCardBody, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => context.go('/pandit'),
                    icon: const Icon(Icons.temple_hindu_outlined),
                    label: Text(t.findPandit),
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

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;
  final Color? color;

  const _Section({
    required this.title,
    required this.child,
    this.trailing,
    this.color,
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    color: color,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    ),
  );
}

class _PanchangCard extends ConsumerWidget {
  const _PanchangCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = PoojaText.of(context);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final place = ref.watch(panchangPlaceProvider).value;
    final now = DateTime.now();

    Widget body;
    if (place == null) {
      body = Text(t.panchangNoPlace, style: theme.textTheme.bodyMedium);
    } else {
      final loc = place.location;
      final panchang = ref.watch(
        dailyPanchangProvider(
          DailyPanchangInput(
            date: DateTime(now.year, now.month, now.day),
            latitude: loc.latitude,
            longitude: loc.longitude,
            timezone: loc.timezone,
          ),
        ),
      );
      body = panchang.when(
        loading: () => const LinearProgressIndicator(),
        error: (_, _) => Text(t.panchangError),
        data: (p) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              localizedTithi(l10n, p.tithi),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (loc.city case final city? when city.isNotEmpty)
              Text(city, style: theme.textTheme.bodySmall),
            const SizedBox(height: 10),
            Row(
              children: [
                _Tile(label: t.sunrise, value: p.sunrise),
                const SizedBox(width: 8),
                _Tile(
                  label: t.rahuKaal,
                  value: p.rahuKaal,
                  color: const Color(0xFF2A1630),
                ),
                const SizedBox(width: 8),
                _Tile(
                  label: t.abhijit,
                  value: p.muhurat,
                  color: const Color(0xFF14302A),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return _Section(
      title: t.panchangTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          body,
          const SizedBox(height: 4),
          TextButton(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => context.push('/muhurat'),
            child: Text(t.panchangMore),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _Tile({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color ?? AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}

class _UpNextCard extends ConsumerWidget {
  const _UpNextCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = PoojaText.of(context);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bookings = ref.watch(panditHubBookingsProvider).value ?? const [];
    final soon = DateTime.now().subtract(const Duration(hours: 6));
    final next =
        (bookings
                .where((b) => b.status.isOpen && b.slotStart.isAfter(soon))
                .toList()
              ..sort((a, b) => a.slotStart.compareTo(b.slotStart)))
            .firstOrNull;

    if (next == null) {
      return _Section(
        title: t.noBookingTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.noBookingBody, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => context.go('/pandit'),
              child: Text(t.findPandit),
            ),
          ],
        ),
      );
    }

    final when = formatSlot(
      context,
      next.slotStart,
      bookingZone(next, ref.watch(viewerTimeZoneProvider)),
    );
    return _Section(
      title: t.upNext,
      color: const Color(0xFF14302A),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            poojaLabel(l10n, next.pooja),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            [
              when,
              next.isOnline ? t.online : t.atHome,
              ?next.panditName,
            ].join(' · '),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (next.status.isConfirmed) ...[
                Expanded(
                  child: FilledButton(
                    onPressed: () => context.push('/pandit/vidhi/${next.id}'),
                    child: Text(t.followLive),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      context.push('/pandit/bookings?id=${next.id}'),
                  child: Text(t.bookingDetails),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FamilyWeekCard extends ConsumerWidget {
  const _FamilyWeekCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = PoojaText.of(context);
    final upcoming = ref.watch(upcomingFamilyDatesProvider).value ?? const [];
    final limit = DateTime.now().add(const Duration(days: 45));
    final soon = [
      for (final u in upcoming)
        if (u.next != null && u.next!.isBefore(limit)) u,
    ].take(3).toList();

    return _Section(
      title: t.familyComingUp,
      trailing: TextButton(
        onPressed: () => context.go('/family'),
        child: Text(t.seeAll),
      ),
      child: soon.isEmpty
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.familyEmpty),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => context.push('/family/date'),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(t.addDate),
                ),
              ],
            )
          : Column(
              children: [
                for (final u in soon) FamilyDateTile(item: u, compact: true),
              ],
            ),
    );
  }
}

class _SadhanaCard extends ConsumerWidget {
  const _SadhanaCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = PoojaText.of(context);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final log = ref.watch(sadhanaProvider).value;
    final today = DateTime.now();
    final done = log?.on(today) ?? const {};
    final streak = log?.streak(today) ?? 0;
    final notifier = ref.read(sadhanaProvider.notifier);

    final festivals =
        ref.watch(upcomingFestivalsProvider).value?.observances ?? const [];
    final start = DateTime(today.year, today.month, today.day);
    final nextFestival = festivals
        .where((o) => o.id.isMajorFestival && !o.date.isBefore(start))
        .firstOrNull;

    Widget item(
      SadhanaItem key,
      IconData icon,
      String title,
      String sub,
      VoidCallback? open,
    ) {
      final isDone = done.contains(key);
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Checkbox(
          value: isDone,
          onChanged: (v) => notifier.set(key, v ?? false),
        ),
        title: Text(title),
        subtitle: Text(sub),
        trailing: open == null
            ? Icon(icon, color: AppColors.textMuted)
            : IconButton(
                icon: Icon(icon, color: AppColors.primary),
                onPressed: open,
              ),
        onTap: open ?? () => notifier.set(key, !isDone),
      );
    }

    return _Section(
      title: t.sadhanaTitle,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_fire_department_rounded,
            color: AppColors.primary,
            size: 20,
          ),
          const SizedBox(width: 4),
          Text(
            t.streak(streak),
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppColors.primary,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.sadhanaDone(done.length, SadhanaItem.values.length)),
          item(
            SadhanaItem.japa,
            Icons.radio_button_checked_rounded,
            t.japaTitle,
            t.japaSub,
            () => context.push('/japa'),
          ),
          item(
            SadhanaItem.diya,
            Icons.light_mode_outlined,
            t.diyaTitle,
            t.diyaSub,
            null,
          ),
          item(
            SadhanaItem.vidhi,
            Icons.menu_book_outlined,
            t.vidhiTitle,
            nextFestival == null
                ? t.vidhiSubNone
                : t.vidhiSub(l10n.festivalName(nextFestival.id.name)),
            () {
              notifier.set(SadhanaItem.vidhi, true);
              context.push(
                nextFestival == null
                    ? '/festivals'
                    : pujaGuidePath(nextFestival.id, nextFestival.date),
              );
            },
          ),
          Text(t.streakNote, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _VastuCard extends ConsumerWidget {
  const _VastuCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = PoojaText.of(context);
    final theme = Theme.of(context);
    final plans = ref.watch(vastuLayoutsProvider).value ?? const [];
    final plan = plans.firstOrNull;
    int? score;
    if (plan != null) {
      try {
        score = VastuAnalysis.of(plan).score;
      } catch (_) {}
    }

    return _Section(
      title: t.homeVastu,
      color: const Color(0xFF14304A),
      child: Row(
        children: [
          if (score != null) ...[
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF8EC9FF), width: 5),
              ),
              child: Text(
                '$score',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan == null ? t.vastuEmpty : plan.name,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => context.push(
                    plan == null
                        ? '/vastu/plans/new'
                        : '/vastu/plans/${plan.id}',
                  ),
                  child: Text(plan == null ? t.vastuAdd : t.vastuOpen),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
