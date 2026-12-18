import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../data/pandit_repository.dart';
import '../../domain/pandit.dart';
import '../pandit_providers.dart';
import '../widgets/pandit_widgets.dart';
import 'partner_india.dart';
import 'partner_reviews.dart';
import 'partner_setup_tab.dart';
import 'partner_widgets.dart';

/// The pandit's own side of the app (like a driver app): sign up, accept
/// or decline requests, see the schedule, start the live vidhi, set prices
/// and hours, and get paid. Needs a real account, not a guest session.
class PartnerPortalPage extends ConsumerStatefulWidget {
  /// From a notification: the booking to show.
  final String? booking;

  /// Back from Stripe's payout sign-up.
  final bool payoutsReturn;

  const PartnerPortalPage({
    super.key,
    this.booking,
    this.payoutsReturn = false,
  });

  @override
  ConsumerState<PartnerPortalPage> createState() => _PartnerPortalPageState();
}

class _PartnerPortalPageState extends ConsumerState<PartnerPortalPage> {
  Timer? _poll;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    if (widget.payoutsReturn) {
      // Stripe may take a moment; ask once now.
      ref
          .read(panditRepositoryProvider)
          .connect('status')
          .then(
            (_) => ref.invalidate(myPanditProfileProvider),
            onError: (_) {},
          );
    }
    // New requests appear without pulling down.
    _poll = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) ref.invalidate(panditInboxProvider);
    });
    _lifecycle = AppLifecycleListener(
      onResume: () {
        ref.invalidate(panditInboxProvider);
        ref.invalidate(myPanditProfileProvider);
      },
    );
  }

  @override
  void dispose() {
    _poll?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(myPanditProfileProvider);
    final isAdmin = ref.watch(isAppAdminProvider).value ?? false;

    final adminAction = isAdmin
        ? IconButton(
            tooltip: l10n.adminTitle,
            onPressed: () => context.push('/admin/pandits'),
            icon: const Icon(Icons.admin_panel_settings_outlined),
          )
        : null;

    final account = ref.watch(authServiceProvider);
    final menu = account.isSignedInAccount
        ? PopupMenuButton<String>(
            key: const ValueKey('partnerMenu'),
            onSelected: (value) async {
              if (value == 'family') {
                context.go('/home');
                return;
              }
              await ref.read(authServiceProvider).signOutToGuest();
              ref
                ..invalidate(birthProfilesProvider)
                ..invalidate(birthProfileProvider)
                ..invalidate(myPanditProfileProvider);
            },
            itemBuilder: (context) => [
              PopupMenuItem(enabled: false, child: Text(account.email ?? '')),
              PopupMenuItem(
                value: 'family',
                child: Text(l10n.partnerFamilyApp),
              ),
              PopupMenuItem(
                key: const ValueKey('partnerSignOut'),
                value: 'signout',
                child: Text(l10n.partnerSignOut),
              ),
            ],
          )
        : null;

    // Not signed in with an account: the partner sign-in, straight away.
    if (account.isAvailable && !account.isSignedInAccount) {
      return Scaffold(
        appBar: AppBar(leading: homeLeading(context)),
        body: const PartnerSignIn(),
      );
    }

    return async.when(
      loading: () => Scaffold(
        appBar: AppBar(
          leading: homeLeading(context),
          title: Text(l10n.partnerTitle),
        ),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(
          leading: homeLeading(context),
          title: Text(l10n.partnerTitle),
          actions: [?adminAction, ?menu],
        ),
        body: error is PanditNeedsSignIn
            ? const PartnerSignIn()
            : PanditMessage(
                icon: Icons.cloud_off_rounded,
                text: error is PanditNotSetUp
                    ? l10n.panditNotSetUp
                    : l10n.panditLoadFailed,
                action: OutlinedButton(
                  onPressed: () => ref.invalidate(myPanditProfileProvider),
                  child: Text(l10n.panditRetry),
                ),
              ),
      ),
      data: (profile) {
        if (profile == null || !profile.isSubmitted) {
          final step = profile?.nextStep ?? 1;
          return Scaffold(
            appBar: AppBar(
              leading: homeLeading(context),
              title: Text(l10n.partnerJoinTitle),
              actions: [?adminAction, ?menu],
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
              children: [
                const _WhyJoin(),
                const SizedBox(height: 16),
                FilledButton(
                  key: const ValueKey('partnerStartJoin'),
                  onPressed: () => context.push('/partner/join'),
                  child: Text(
                    profile == null
                        ? l10n.partnerRegister
                        : l10n.joinResume(step.clamp(1, 8), 8),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.joinHowLong,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          );
        }
        if (profile.status == PanditStatus.suspended) {
          return Scaffold(
            appBar: AppBar(
              leading: homeLeading(context),
              title: Text(l10n.partnerTitle),
            ),
            body: PanditMessage(
              icon: Icons.block_rounded,
              text: [l10n.partnerSuspended, ?profile.adminNote].join('\n\n'),
            ),
          );
        }
        return DefaultTabController(
          length: 5,
          initialIndex: 0,
          child: Scaffold(
            appBar: AppBar(
              leading: homeLeading(context),
              title: Text(profile.name),
              actions: [?adminAction, ?menu],
              bottom: TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: l10n.partnerRequests),
                  Tab(text: l10n.partnerSchedule),
                  Tab(text: l10n.partnerSetup),
                  Tab(text: l10n.partnerEarnings),
                  Tab(text: l10n.partnerReviews),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _RequestsTab(profile: profile, highlight: widget.booking),
                _ScheduleTab(profile: profile),
                PartnerSetupTab(profile: profile),
                _EarningsTab(profile: profile),
                PartnerReviewsTab(profile: profile),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WhyJoin extends ConsumerWidget {
  const _WhyJoin();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final rules = ref.watch(panditRulesProvider).value ?? const PanditRules();
    final points = [
      (Icons.people_alt_outlined, l10n.partnerWhy1),
      (Icons.event_available_outlined, l10n.partnerWhy2),
      (Icons.payments_outlined, l10n.partnerWhy3(rules.keepPct)),
      (Icons.auto_stories_outlined, l10n.partnerWhy4),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            for (final (icon, text) in points)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(icon, color: AppColors.primary),
                title: Text(text),
              ),
          ],
        ),
      ),
    );
  }
}

/// Runs a booking action with feedback, then refreshes the inbox.
Future<void> _act(
  BuildContext context,
  WidgetRef ref,
  String id,
  String action, {
  String? note,
  String? videoLink,
  int? priceCents,
}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  try {
    await ref
        .read(panditRepositoryProvider)
        .act(
          id,
          action,
          note: note,
          videoLink: videoLink,
          priceCents: priceCents,
        );
    messenger.showSnackBar(SnackBar(content: Text(l10n.partnerDone)));
  } on PanditRefused catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(refusalText(l10n, e.code))));
  } catch (error) {
    debugPrint('[PARTNER] $action: $error');
    messenger.showSnackBar(SnackBar(content: Text(l10n.panditActionFailed)));
  }
  ref.invalidate(panditInboxProvider);
}

/// India: the pandit confirms their price for this booking (in paise);
/// [initial] is the listed price, if any. Null when they back out.
Future<int?> _askPrice(BuildContext context, int? initial, double pct) =>
    showDialog<int>(
      context: context,
      builder: (context) => _PriceDialog(initial: initial, commissionPct: pct),
    );

class _PriceDialog extends StatefulWidget {
  final int? initial;

  /// Percent, e.g. 15.
  final double commissionPct;

  const _PriceDialog({this.initial, required this.commissionPct});

  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  late final _controller = TextEditingController(
    text: widget.initial == null
        ? ''
        : (widget.initial! / 100).toStringAsFixed(0),
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rupees = double.tryParse(_controller.text.trim());
    // In paise, like the server: price × commission %.
    final commission = rupees == null
        ? null
        : (rupees * widget.commissionPct).round();
    return AlertDialog(
      title: Text(l10n.partnerConfirmPriceTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.partnerConfirmPriceNote),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('partnerConfirmPrice'),
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              labelText: l10n.partnerPrice,
              prefixText: '₹ ',
              errorText: _error,
              helperText: commission == null
                  ? null
                  : l10n.partnerCommissionOnPrice(
                      widget.commissionPct.round(),
                      formatInr(commission),
                    ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.panditKeep),
        ),
        FilledButton(
          key: const ValueKey('partnerConfirmPriceSave'),
          onPressed: () {
            final v = double.tryParse(_controller.text.trim());
            final (lo, hi) = PanditCountry.india.priceRange;
            if (v == null || v * 100 < lo || v * 100 > hi) {
              setState(() => _error = l10n.partnerPriceOutOfRange);
              return;
            }
            Navigator.pop(context, (v * 100).round());
          },
          child: Text(l10n.partnerAccept),
        ),
      ],
    );
  }
}

/// Asks for the meeting link of an online pooja; [initial] is the
/// pandit's saved default.
Future<String?> _askVideoLink(BuildContext context, String? initial) =>
    showDialog<String>(
      context: context,
      builder: (context) => _VideoLinkDialog(initial: initial),
    );

class _VideoLinkDialog extends StatefulWidget {
  final String? initial;

  const _VideoLinkDialog({this.initial});

  @override
  State<_VideoLinkDialog> createState() => _VideoLinkDialogState();
}

class _VideoLinkDialogState extends State<_VideoLinkDialog> {
  late final _controller = TextEditingController(text: widget.initial ?? '');
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.partnerVideoLinkTitle),
      content: TextField(
        key: const ValueKey('partnerVideoLinkField'),
        controller: _controller,
        keyboardType: TextInputType.url,
        decoration: InputDecoration(
          hintText: 'https://zoom.us/j/…',
          helperText: l10n.partnerVideoLinkHelp,
          helperMaxLines: 2,
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.panditKeep),
        ),
        FilledButton(
          key: const ValueKey('partnerVideoLinkSave'),
          onPressed: () {
            final v = _controller.text.trim();
            if (!isMeetingLink(v)) {
              setState(() => _error = l10n.partnerVideoLinkNeeded);
              return;
            }
            Navigator.pop(context, v);
          },
          child: Text(l10n.panditSend),
        ),
      ],
    );
  }
}

/// Online, prasad by post and the sankalp names, for the pandit's cards.
List<Widget> _bookingExtras(BuildContext context, PanditBooking b) {
  final l10n = context.l10n;
  final theme = Theme.of(context);
  final small = theme.textTheme.bodySmall;
  return [
    if (b.isOnline)
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            const Icon(
              Icons.videocam_outlined,
              size: 16,
              color: AppColors.accent,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                b.shipPrasad
                    ? '${l10n.panditOnline} · ${l10n.panditShipPrasad}'
                    : l10n.panditOnline,
                style: small?.copyWith(color: AppColors.accent),
              ),
            ),
          ],
        ),
      ),
    if (b.sankalp.isNotEmpty)
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          '${l10n.panditSankalp}: '
          '${b.sankalp.map((n) => n.label(l10n.panditGotraOf)).join(', ')}',
          style: small,
        ),
      ),
  ];
}

Future<String?> _askReason(BuildContext context, String title) async {
  final l10n = context.l10n;
  final controller = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        maxLength: 500,
        decoration: InputDecoration(hintText: l10n.partnerReasonHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.panditKeep),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.partnerConfirm),
        ),
      ],
    ),
  );
  final text = controller.text.trim();
  controller.dispose();
  return ok == true ? text : null;
}

class _InboxList extends ConsumerWidget {
  final bool Function(PanditBooking) filter;
  final Widget Function(PanditBooking) card;
  final String empty;

  const _InboxList({
    required this.filter,
    required this.card,
    required this.empty,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(panditInboxProvider);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(panditInboxProvider.future),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ListView(
          children: [
            PanditMessage(
              icon: Icons.cloud_off_rounded,
              text: l10n.panditLoadFailed,
            ),
          ],
        ),
        data: (all) {
          final items = all.where(filter).toList()
            ..sort((a, b) => a.slotStart.compareTo(b.slotStart));
          if (items.isEmpty) {
            return ListView(
              children: [
                PanditMessage(icon: Icons.inbox_outlined, text: empty),
              ],
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
            children: [for (final b in items) card(b)],
          );
        },
      ),
    );
  }
}

class _RequestsTab extends ConsumerWidget {
  final PanditProfile profile;
  final String? highlight;

  const _RequestsTab({required this.profile, this.highlight});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (!profile.isListed) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        children: [
          ApplicationTracker(profile: profile),
          const SizedBox(height: 8),
          Text(
            l10n.partnerNotListedYet,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      );
    }
    return _InboxList(
      empty: l10n.partnerNoRequests,
      filter: (b) => b.status == PanditBookingStatus.requested,
      card: (b) => Card(
        key: ValueKey('request_${b.id}'),
        shape: b.id == highlight
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.primary, width: 2),
              )
            : null,
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                poojaLabel(l10n, b.pooja),
                style: theme.textTheme.titleMedium,
              ),
              Text(formatSlot(context, b.slotStart, profile.timeZone)),
              Text(
                [
                  b.name,
                  if (!b.isOnline)
                    [if (b.city != null) b.city!, b.zip].join(' '),
                ].join(' · '),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              ..._bookingExtras(context, b),
              if (b.notes != null) ...[
                const SizedBox(height: 6),
                Text('“${b.notes}”', style: theme.textTheme.bodySmall),
              ],
              if (b.repeat != RepeatRule.none)
                Text(
                  b.repeat == RepeatRule.monthly
                      ? l10n.panditRepeatMonthly
                      : l10n.panditRepeatYearly,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.accent,
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                !b.payDirect
                    ? l10n.partnerYouGet(
                        formatMoney(b.earningsCents, b.currency),
                        formatMoney(b.priceCents, b.currency),
                      )
                    : b.priceKnown
                    ? l10n.partnerDirectPrice(
                        formatMoney(b.priceCents, b.currency),
                      )
                    : l10n.partnerDirectQuote,
                key: ValueKey('requestPrice_${b.id}'),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.success,
                ),
              ),
              if (b.respondBy != null)
                Text(
                  l10n.partnerAnswerBy(
                    formatSlot(context, b.respondBy!, profile.timeZone),
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.warning,
                  ),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: ValueKey('decline_${b.id}'),
                      onPressed: () async {
                        final reason = await _askReason(
                          context,
                          l10n.partnerDeclineTitle,
                        );
                        if (reason != null && context.mounted) {
                          await _act(
                            context,
                            ref,
                            b.id,
                            'decline',
                            note: reason,
                          );
                        }
                      },
                      child: Text(l10n.partnerDecline),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      key: ValueKey('accept_${b.id}'),
                      onPressed: () async {
                        int? price;
                        if (b.payDirect) {
                          final rules =
                              ref.read(panditRulesProvider).value ??
                              const PanditRules();
                          price = await _askPrice(
                            context,
                            b.priceKnown ? b.priceCents : null,
                            rules.commissionPct,
                          );
                          if (price == null || !context.mounted) return;
                        }
                        String? link;
                        if (b.isOnline) {
                          link = await _askVideoLink(
                            context,
                            profile.videoLink,
                          );
                          if (link == null || !context.mounted) return;
                        }
                        await _act(
                          context,
                          ref,
                          b.id,
                          'accept',
                          videoLink: link,
                          priceCents: price,
                        );
                      },
                      child: Text(l10n.partnerAccept),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScheduleTab extends ConsumerWidget {
  final PanditProfile profile;

  const _ScheduleTab({required this.profile});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return _InboxList(
      empty: l10n.partnerNoUpcoming,
      filter: (b) => const {
        PanditBookingStatus.accepted,
        PanditBookingStatus.onTheWay,
        PanditBookingStatus.inProgress,
      }.contains(b.status),
      card: (b) => Card(
        key: ValueKey('upcoming_${b.id}'),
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
                  StatusChip(b.status),
                ],
              ),
              Text(formatSlot(context, b.slotStart, profile.timeZone)),
              const SizedBox(height: 4),
              Text('${b.name} · ${b.phone ?? ''}'),
              ..._bookingExtras(context, b),
              if (b.isOnline && b.videoLink != null)
                Text(
                  b.videoLink!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              if (b.address != null)
                Text(
                  [b.address!, if (b.zip.isNotEmpty) b.zip].join(', '),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              if (b.notes != null)
                Text('“${b.notes}”', style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (b.phone != null)
                    IconButton.outlined(
                      tooltip: l10n.panditCall,
                      onPressed: () =>
                          launchUrl(Uri(scheme: 'tel', path: b.phone)),
                      icon: const Icon(Icons.call_rounded),
                    ),
                  if (b.isOnline) ...[
                    if (b.videoLink != null)
                      IconButton.outlined(
                        tooltip: l10n.partnerOpenVideo,
                        onPressed: () => launchUrl(
                          Uri.parse(b.videoLink!),
                          mode: LaunchMode.externalApplication,
                        ),
                        icon: const Icon(Icons.videocam_rounded),
                      ),
                    TextButton(
                      key: ValueKey('changeLink_${b.id}'),
                      onPressed: () async {
                        final link = await _askVideoLink(context, b.videoLink);
                        if (link == null || !context.mounted) return;
                        final messenger = ScaffoldMessenger.of(context);
                        try {
                          await ref
                              .read(panditRepositoryProvider)
                              .setVideoLink(b.id, link);
                          messenger.showSnackBar(
                            SnackBar(content: Text(l10n.partnerDone)),
                          );
                        } catch (_) {
                          messenger.showSnackBar(
                            SnackBar(content: Text(l10n.panditActionFailed)),
                          );
                        }
                        ref.invalidate(panditInboxProvider);
                      },
                      child: Text(l10n.partnerChangeLink),
                    ),
                  ],
                  if (b.address != null && !b.isOnline)
                    IconButton.outlined(
                      tooltip: l10n.partnerDirections,
                      onPressed: () => launchUrl(
                        Uri.https('www.google.com', '/maps/dir/', {
                          'api': '1',
                          'destination': '${b.address}, ${b.zip}',
                        }),
                        mode: LaunchMode.externalApplication,
                      ),
                      icon: const Icon(Icons.directions_rounded),
                    ),
                  if (b.status == PanditBookingStatus.accepted && !b.isOnline)
                    OutlinedButton.icon(
                      key: ValueKey('onTheWay_${b.id}'),
                      onPressed: () => _act(context, ref, b.id, 'on_the_way'),
                      icon: const Icon(Icons.directions_car_rounded),
                      label: Text(l10n.partnerOnMyWay),
                    ),
                  FilledButton.icon(
                    key: ValueKey('liveVidhi_${b.id}'),
                    onPressed: () => context.push('/partner/vidhi/${b.id}'),
                    icon: const Icon(Icons.auto_stories_outlined),
                    label: Text(
                      b.status == PanditBookingStatus.inProgress
                          ? l10n.partnerContinuePooja
                          : l10n.partnerStartPooja,
                    ),
                  ),
                  if (b.status != PanditBookingStatus.inProgress)
                    TextButton(
                      onPressed: () async {
                        final reason = await _askReason(
                          context,
                          l10n.partnerCancelTitle,
                        );
                        if (reason != null && context.mounted) {
                          await _act(
                            context,
                            ref,
                            b.id,
                            'cancel',
                            note: reason,
                          );
                        }
                      },
                      child: Text(l10n.panditCancelBooking),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EarningsTab extends ConsumerWidget {
  final PanditProfile profile;

  const _EarningsTab({required this.profile});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final all = ref.watch(panditInboxProvider).value ?? const <PanditBooking>[];
    final now = DateTime.now();
    final earned = all
        .where((b) => b.status == PanditBookingStatus.completed)
        .toList();
    final upcoming = all.where(
      (b) => const {
        PanditBookingStatus.accepted,
        PanditBookingStatus.onTheWay,
        PanditBookingStatus.inProgress,
      }.contains(b.status),
    );
    // What the pandit keeps: their share, less any share refunded.
    int net(PanditBooking b) => b.priceCents == 0
        ? 0
        : (b.earningsCents * (b.priceCents - b.refundedCents) / b.priceCents)
              .round();
    final month = earned
        .where(
          (b) =>
              b.slotStart.toLocal().year == now.year &&
              b.slotStart.toLocal().month == now.month,
        )
        .fold(0, (sum, b) => sum + net(b));
    final total = earned.fold(0, (sum, b) => sum + net(b));
    final pending = upcoming.fold(0, (sum, b) => sum + b.earningsCents);
    final currency = profile.country.currency;
    final india = profile.country == PanditCountry.india;

    Widget stat(String label, int cents) => Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(
                formatMoney(cents, currency),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      children: [
        if (india) ...[
          PartnerCommissionCard(profile: profile),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            stat(l10n.partnerThisMonth, month),
            stat(l10n.partnerUpcomingPay, pending),
            stat(l10n.partnerAllTime, total),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            india ? l10n.partnerDirectEarningsNote : l10n.partnerPayoutNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ),
        if (profile.payoutsEnabled)
          OutlinedButton.icon(
            onPressed: () async {
              final url = await ref
                  .read(panditRepositoryProvider)
                  .connect('dashboard');
              if (url is Uri) {
                await launchUrl(url, mode: LaunchMode.externalApplication);
              }
            },
            icon: const Icon(Icons.open_in_new_rounded),
            label: Text(l10n.partnerPayoutsDashboard),
          ),
        const SizedBox(height: 12),
        Text(l10n.partnerHistory, style: theme.textTheme.titleMedium),
        for (final b in all.where((b) => !b.status.isOpen))
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('${poojaLabel(l10n, b.pooja)} · ${b.name}'),
            subtitle: Text(
              [
                formatSlot(context, b.slotStart, profile.timeZone),
                if (b.status == PanditBookingStatus.completed)
                  b.payDirect
                      ? l10n.partnerPaidDirect
                      : b.paidOutAt != null
                      ? l10n.partnerPaidOut
                      : l10n.partnerPayoutAfter,
              ].join(' · '),
            ),
            trailing: b.status == PanditBookingStatus.completed
                ? Text(
                    b.payDirect
                        ? formatMoney(b.priceCents, b.currency)
                        : formatMoney(b.payoutCents ?? net(b), b.currency),
                    style: const TextStyle(color: AppColors.success),
                  )
                : StatusChip(b.status),
          ),
      ],
    );
  }
}
