import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/pandit.dart';
import '../pandit_hub_page.dart';
import '../pandit_providers.dart';
import 'pandit_widgets.dart';

/// Opens the pandits for [pooja], at home near the saved ZIP code or
/// online, as last chosen on the Pandit tab.
void openPanditsFor(BuildContext context, WidgetRef ref, Pooja pooja) {
  context.push(
    findPanditPath(
      pooja: pooja,
      zip: ref.read(savedPanditZipProvider).value,
      mode: ref.read(panditModeProvider),
    ),
  );
}

/// "Book a pandit for this" under a dosha, festival or Vastu finding.
class BookRemedyPooja extends ConsumerWidget {
  final Pooja pooja;
  final String tag;

  /// Button text; defaults to "Book a pandit for this".
  final String? label;

  const BookRemedyPooja({
    super.key,
    required this.pooja,
    required this.tag,
    this.label,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        key: ValueKey('bookPandit_$tag'),
        onPressed: () => openPanditsFor(context, ref, pooja),
        icon: const Icon(Icons.temple_hindu_outlined, size: 18),
        label: Text(
          label ?? '${l10n.panditLinkBookRemedy} · ${poojaLabel(l10n, pooja)}',
        ),
      ),
    );
  }
}

/// Today: the family's next pooja within a week, if there is one.
class PanditTodayCard extends ConsumerWidget {
  const PanditTodayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final now = DateTime.now();
    final bookings = ref.watch(panditHubBookingsProvider).value ?? const [];
    final next =
        (bookings
                .where(
                  (b) =>
                      b.status.isOpen &&
                      b.status != PanditBookingStatus.due &&
                      b.slotEnd.isAfter(now) &&
                      b.slotStart.difference(now).inDays < 7,
                )
                .toList()
              ..sort((a, b) => a.slotStart.compareTo(b.slotStart)))
            .firstOrNull;
    if (next == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        key: const ValueKey('todayPanditCard'),
        margin: EdgeInsets.zero,
        child: ListTile(
          leading: const Icon(
            Icons.temple_hindu_rounded,
            color: AppColors.primary,
          ),
          title: Text(l10n.panditLinkNext(poojaLabel(l10n, next.pooja))),
          subtitle: Text(
            [
              formatSlot(
                context,
                next.slotStart,
                bookingZone(next, ref.watch(viewerTimeZoneProvider)),
              ),
              if (next.panditName != null) next.panditName!,
              if (next.isOnline) l10n.panditOnlineShort,
            ].join(' · '),
            style: theme.textTheme.bodySmall,
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.push(
            next.status.isConfirmed
                ? '/pandit/vidhi/${next.id}'
                : '/pandit/bookings?id=${next.id}',
          ),
        ),
      ),
    );
  }
}
