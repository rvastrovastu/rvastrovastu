import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/app_colors.dart';
import '../data/pandit_repository.dart';
import '../domain/pandit.dart';
import 'pandit_providers.dart';
import 'widgets/pandit_widgets.dart';

/// The family's pandit bookings, with what can be done at each step:
/// pay, cancel, call the pandit, follow the live vidhi, rate, report.
class MyPanditBookingsPage extends ConsumerStatefulWidget {
  /// Booking to show first (from a notification link).
  final String? highlight;

  const MyPanditBookingsPage({super.key, this.highlight});

  @override
  ConsumerState<MyPanditBookingsPage> createState() =>
      _MyPanditBookingsPageState();
}

class _MyPanditBookingsPageState extends ConsumerState<MyPanditBookingsPage> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Back from the Stripe page: the status has changed.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(myPanditBookingsProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(myPanditBookingsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.panditMyBookings)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/pandit'),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.panditBookTitle),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(myPanditBookingsProvider.future),
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ListView(
            children: [
              PanditMessage(
                icon: Icons.cloud_off_rounded,
                text: error is PanditNotSetUp
                    ? l10n.panditNotSetUp
                    : l10n.panditLoadFailed,
              ),
            ],
          ),
          data: (bookings) {
            if (bookings.isEmpty) {
              return ListView(
                children: [
                  PanditMessage(
                    icon: Icons.event_available_outlined,
                    text: l10n.panditNoBookings,
                  ),
                ],
              );
            }
            final sorted = [...bookings]
              ..sort((a, b) {
                if (a.id == widget.highlight) return -1;
                if (b.id == widget.highlight) return 1;
                if (a.status.isOpen != b.status.isOpen) {
                  return a.status.isOpen ? -1 : 1;
                }
                return a.status.isOpen
                    ? a.slotStart.compareTo(b.slotStart)
                    : b.slotStart.compareTo(a.slotStart);
              });
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [for (final b in sorted) _BookingCard(booking: b)],
            );
          },
        ),
      ),
    );
  }
}

class _BookingCard extends ConsumerStatefulWidget {
  final PanditBooking booking;

  const _BookingCard({required this.booking});

  @override
  ConsumerState<_BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends ConsumerState<_BookingCard> {
  bool _busy = false;

  PanditRepository get _repo => ref.read(panditRepositoryProvider);

  Future<void> _guard(Future<void> Function() body) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await body();
    } on PanditRefused catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(refusalText(l10n, e.code))),
      );
    } on PanditNotSetUp {
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditNotSetUp)));
    } catch (error) {
      debugPrint('[PANDIT] $error');
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditActionFailed)));
    } finally {
      ref.invalidate(myPanditBookingsProvider);
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pay() => _guard(() async {
    final url = await _repo.checkout(widget.booking.id);
    await launchUrl(url, mode: LaunchMode.externalApplication);
  });

  Future<void> _cancel() async {
    final l10n = context.l10n;
    final b = widget.booking;
    final rules = ref.read(panditRulesProvider).value ?? const PanditRules();
    final hoursLeft = b.slotStart.difference(DateTime.now().toUtc()).inHours;
    final refundable =
        b.status != PanditBookingStatus.accepted ||
        hoursLeft >= rules.freeCancelHours;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.panditCancelTitle),
        content: Text(
          refundable
              ? l10n.panditCancelRefund
              : l10n.panditCancelNoRefund(rules.freeCancelHours),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.panditKeep),
          ),
          FilledButton(
            key: const ValueKey('panditConfirmCancel'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.panditCancelBooking),
          ),
        ],
      ),
    );
    if (ok == true) await _guard(() => _repo.act(b.id, 'cancel'));
  }

  Future<void> _rate() async {
    final l10n = context.l10n;
    var stars = 5;
    final comment = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(l10n.panditRateTitle(widget.booking.panditName ?? '')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StarPicker(
                value: stars,
                onChanged: (v) => setLocal(() => stars = v),
              ),
              TextField(
                controller: comment,
                maxLines: 3,
                maxLength: 1000,
                decoration: InputDecoration(hintText: l10n.panditRateHint),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.panditLater),
            ),
            FilledButton(
              key: const ValueKey('panditSendRating'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.panditSend),
            ),
          ],
        ),
      ),
    );
    final text = comment.text;
    comment.dispose();
    if (ok == true) {
      await _guard(
        () => _repo.review(widget.booking, rating: stars, comment: text),
      );
    }
  }

  Future<void> _report() async {
    final l10n = context.l10n;
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.panditReportTitle),
        content: TextField(
          controller: note,
          maxLines: 4,
          maxLength: 1000,
          decoration: InputDecoration(hintText: l10n.panditReportHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.panditKeep),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.panditSend),
          ),
        ],
      ),
    );
    final text = note.text.trim();
    note.dispose();
    if (ok == true && text.length >= 5) {
      await _guard(() => _repo.act(widget.booking.id, 'report', note: text));
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.panditReportSent)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final b = widget.booking;
    final s = b.status;
    final String note = switch (s) {
      PanditBookingStatus.due => l10n.panditDueNote,
      PanditBookingStatus.pendingPayment => l10n.panditPendingNote,
      PanditBookingStatus.requested => l10n.panditRequestedNote(
        b.respondBy == null
            ? ''
            : formatSlot(context, b.respondBy!, b.panditTimeZone),
      ),
      PanditBookingStatus.accepted => l10n.panditAcceptedNote,
      PanditBookingStatus.onTheWay => l10n.panditOnTheWayNote,
      PanditBookingStatus.declined ||
      PanditBookingStatus.expired => l10n.panditReleasedNote,
      PanditBookingStatus.cancelled when b.refundedCents > 0 =>
        l10n.panditRefundedNote(formatUsd(b.refundedCents)),
      _ => '',
    };
    final buttons = <Widget>[
      if (s == PanditBookingStatus.due ||
          s == PanditBookingStatus.pendingPayment)
        FilledButton.icon(
          key: ValueKey('panditPay_${b.id}'),
          onPressed: _busy ? null : _pay,
          icon: const Icon(Icons.credit_card_rounded),
          label: Text(l10n.panditPayToSend(formatUsd(b.priceCents))),
        ),
      if (b.isOnline &&
          s.isConfirmed &&
          s != PanditBookingStatus.completed &&
          b.videoLink != null)
        FilledButton.icon(
          key: ValueKey('panditJoinVideo_${b.id}'),
          onPressed: () => launchUrl(
            Uri.parse(b.videoLink!),
            mode: LaunchMode.externalApplication,
          ),
          icon: const Icon(Icons.videocam_rounded),
          label: Text(l10n.panditJoinVideo),
        ),
      if (s.isConfirmed &&
          s != PanditBookingStatus.completed &&
          b.panditPhone != null)
        OutlinedButton.icon(
          onPressed: () => launchUrl(Uri(scheme: 'tel', path: b.panditPhone)),
          icon: const Icon(Icons.call_rounded),
          label: Text(l10n.panditCall),
        ),
      if (s.isConfirmed)
        OutlinedButton.icon(
          key: ValueKey('panditVidhi_${b.id}'),
          onPressed: () => context.push('/pandit/vidhi/${b.id}'),
          icon: const Icon(Icons.auto_stories_outlined),
          label: Text(l10n.panditSamagriAndVidhi),
        ),
      if (s == PanditBookingStatus.completed && !b.reviewed)
        FilledButton.icon(
          key: ValueKey('panditRate_${b.id}'),
          onPressed: _busy ? null : _rate,
          icon: const Icon(Icons.star_rounded),
          label: Text(l10n.panditRate),
        ),
      if (s == PanditBookingStatus.declined ||
          s == PanditBookingStatus.expired ||
          (s == PanditBookingStatus.cancelled && b.cancelledBy == 'pandit'))
        FilledButton(
          onPressed: () => context.go(
            findPanditPath(pooja: b.pooja, zip: b.zip, mode: b.mode),
          ),
          child: Text(l10n.panditFindAnother),
        ),
      if (s == PanditBookingStatus.completed)
        OutlinedButton(
          onPressed: () => context.go(
            findPanditPath(pooja: b.pooja, zip: b.zip, mode: b.mode),
          ),
          child: Text(l10n.panditBookAgain),
        ),
      if (const {
        PanditBookingStatus.due,
        PanditBookingStatus.pendingPayment,
        PanditBookingStatus.requested,
        PanditBookingStatus.accepted,
      }.contains(s))
        TextButton(
          key: ValueKey('panditCancel_${b.id}'),
          onPressed: _busy ? null : _cancel,
          child: Text(l10n.panditCancelBooking),
        ),
      if ((s.isConfirmed || s == PanditBookingStatus.cancelled) &&
          b.issueStatus == null)
        TextButton(
          onPressed: _busy ? null : _report,
          child: Text(l10n.panditReport),
        ),
    ];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    poojaLabel(l10n, b.pooja),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                StatusChip(s),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [
                if (b.panditName != null) b.panditName!,
                formatUsd(b.priceCents),
              ].join(' · '),
              style: theme.textTheme.bodyMedium,
            ),
            Text(
              formatSlot(context, b.slotStart, b.panditTimeZone),
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (b.repeat != RepeatRule.none)
              Text(
                b.repeat == RepeatRule.monthly
                    ? l10n.panditRepeatMonthly
                    : l10n.panditRepeatYearly,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.accent,
                ),
              ),
            if (note.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(note, style: theme.textTheme.bodySmall),
            ],
            if (b.issueStatus != null)
              Text(
                b.issueStatus == 'open'
                    ? l10n.panditIssueOpen
                    : l10n.panditIssueResolved,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.warning,
                ),
              ),
            if (buttons.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 4, children: buttons),
            ],
          ],
        ),
      ),
    );
  }
}
