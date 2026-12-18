import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/pandit.dart';
import '../pandit_providers.dart';
import '../widgets/pandit_widgets.dart';
import 'partner_india.dart';
import 'partner_profile_form.dart';

/// Everything a pandit sets up once: payouts (in India: their UPI ID and
/// the commission due), poojas and prices, weekly hours, days off and the
/// profile.
class PartnerSetupTab extends ConsumerWidget {
  final PanditProfile profile;

  const PartnerSetupTab({super.key, required this.profile});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = profile.id!;
    final services = ref.watch(myPanditServicesProvider(id)).value ?? const [];
    final hours = ref.watch(myPanditHoursProvider(id)).value;
    final india = profile.country == PanditCountry.india;
    final checklist = [
      (l10n.partnerStepProfile, true),
      (l10n.partnerStepPoojas, services.isNotEmpty),
      (l10n.partnerStepHours, (hours?.$1 ?? const []).isNotEmpty),
      if (india)
        (l10n.partnerStepUpi, profile.upiId != null)
      else
        (l10n.partnerStepPayouts, profile.payoutsEnabled),
      (l10n.partnerStepApproval, profile.status == PanditStatus.approved),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      children: [
        if (!profile.isListed)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.partnerChecklist,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  for (final (label, done) in checklist)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        done
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked,
                        color: done ? AppColors.success : AppColors.textMuted,
                      ),
                      title: Text(label),
                    ),
                ],
              ),
            ),
          ),
        if (india) ...[
          PartnerCommissionCard(profile: profile),
          const SizedBox(height: 12),
          PartnerUpiCard(profile: profile),
        ] else
          PartnerPayoutsCard(profile: profile),
        const SizedBox(height: 12),
        PartnerOnlineCard(profile: profile),
        const SizedBox(height: 12),
        PartnerServicesCard(
          panditId: id,
          services: services,
          online: profile.offersOnline,
          country: profile.country,
        ),
        const SizedBox(height: 12),
        if (hours != null)
          PartnerHoursCard(panditId: id, hours: hours.$1, daysOff: hours.$2),
        const SizedBox(height: 12),
        Card(
          child: ExpansionTile(
            leading: const Icon(Icons.person_outline_rounded),
            title: Text(l10n.partnerProfile),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              PartnerProfileForm(
                existing: profile,
                onSaved: () {
                  ref.invalidate(myPanditProfileProvider);
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(l10n.partnerSaved)));
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PartnerPayoutsCard extends ConsumerStatefulWidget {
  final PanditProfile profile;

  const PartnerPayoutsCard({super.key, required this.profile});

  @override
  ConsumerState<PartnerPayoutsCard> createState() => PartnerPayoutsCardState();
}

class PartnerPayoutsCardState extends ConsumerState<PartnerPayoutsCard> {
  bool _busy = false;

  Future<void> _open(String action) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final result = await ref.read(panditRepositoryProvider).connect(action);
      if (result is Uri) {
        await launchUrl(result, mode: LaunchMode.externalApplication);
      } else {
        ref.invalidate(myPanditProfileProvider);
      }
    } catch (error) {
      debugPrint('[PARTNER] payouts: $error');
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditActionFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = widget.profile;
    final rules = ref.watch(panditRulesProvider).value ?? const PanditRules();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  p.payoutsEnabled
                      ? Icons.account_balance_rounded
                      : Icons.account_balance_outlined,
                  color: p.payoutsEnabled
                      ? AppColors.success
                      : AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.partnerPayouts,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              p.payoutsEnabled
                  ? l10n.partnerPayoutsOn
                  : l10n.partnerPayoutsOff(rules.keepPct),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                if (!p.payoutsEnabled)
                  FilledButton(
                    key: const ValueKey('partnerPayoutsSetup'),
                    onPressed: _busy ? null : () => _open('onboard'),
                    child: Text(
                      p.hasStripeAccount
                          ? l10n.partnerPayoutsContinue
                          : l10n.partnerPayoutsSetup,
                    ),
                  ),
                if (p.hasStripeAccount && !p.payoutsEnabled)
                  OutlinedButton(
                    onPressed: _busy ? null : () => _open('status'),
                    child: Text(l10n.partnerPayoutsCheck),
                  ),
                if (p.payoutsEnabled)
                  OutlinedButton.icon(
                    onPressed: _busy ? null : () => _open('dashboard'),
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: Text(l10n.partnerPayoutsDashboard),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Online poojas: on or off, and the default meeting link.
class PartnerOnlineCard extends ConsumerStatefulWidget {
  final PanditProfile profile;

  const PartnerOnlineCard({super.key, required this.profile});

  @override
  ConsumerState<PartnerOnlineCard> createState() => _PartnerOnlineCardState();
}

class _PartnerOnlineCardState extends ConsumerState<PartnerOnlineCard> {
  late final _link = TextEditingController(
    text: widget.profile.videoLink ?? '',
  );
  late bool _on = widget.profile.offersOnline;
  bool _saving = false;

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final link = _link.text.trim();
    if (link.isNotEmpty && !isMeetingLink(link)) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.partnerVideoLinkNeeded)),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(panditRepositoryProvider).updateFields(
        widget.profile.id!,
        {'offers_online': _on, 'video_link': link.isEmpty ? null : link},
      );
      ref.invalidate(myPanditProfileProvider);
      messenger.showSnackBar(SnackBar(content: Text(l10n.partnerSaved)));
    } catch (error) {
      debugPrint('[PARTNER] online: $error');
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditActionFailed)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              key: const ValueKey('partnerOffersOnline'),
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.videocam_outlined),
              title: Text(l10n.partnerOnlineTitle),
              subtitle: Text(l10n.partnerOnlineNote),
              value: _on,
              onChanged: (v) => setState(() => _on = v),
            ),
            if (_on)
              TextField(
                key: const ValueKey('partnerDefaultLink'),
                controller: _link,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: l10n.partnerVideoLinkTitle,
                  hintText: 'https://zoom.us/j/…',
                  helperText: l10n.partnerVideoLinkHelp,
                ),
              ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                key: const ValueKey('partnerSaveOnline'),
                onPressed: _saving ? null : _save,
                child: Text(l10n.partnerSave),
              ),
            ),
            if (_on)
              Text(
                l10n.partnerOnlinePriceNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PartnerServicesCard extends ConsumerWidget {
  final String panditId;
  final List<PanditService> services;

  /// The pandit performs online too: each pooja gets an online price.
  final bool online;

  /// Prices in dollars (US) or rupees (India, where a price may also be
  /// given on request).
  final PanditCountry country;

  const PartnerServicesCard({
    super.key,
    required this.panditId,
    required this.services,
    this.online = false,
    this.country = PanditCountry.us,
  });

  String get _symbol => country == PanditCountry.india ? '₹ ' : '\$ ';

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref, [
    PanditService? existing,
  ]) async {
    final l10n = context.l10n;
    final taken = {for (final s in services) s.pooja};
    var pooja =
        existing?.pooja ?? Pooja.values.firstWhere((p) => !taken.contains(p));
    final price = TextEditingController(
      text: existing?.priceCents == null
          ? ''
          : (existing!.priceCents! / 100).toStringAsFixed(0),
    );
    var onRequest = existing?.priceOnRequest ?? false;
    final india = country == PanditCountry.india;
    final onlinePrice = TextEditingController(
      text: existing?.onlinePriceCents == null
          ? ''
          : (existing!.onlinePriceCents! / 100).toStringAsFixed(0),
    );
    var minutes = existing?.minutes ?? pooja.typicalMinutes;
    var active = existing?.active ?? true;
    final result = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(
            existing == null ? l10n.partnerAddPooja : poojaLabel(l10n, pooja),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (existing == null)
                DropdownButtonFormField<Pooja>(
                  initialValue: pooja,
                  isExpanded: true,
                  items: [
                    for (final p in Pooja.values)
                      if (!taken.contains(p))
                        DropdownMenuItem(
                          value: p,
                          child: Text(poojaLabel(l10n, p)),
                        ),
                  ],
                  onChanged: (p) => setLocal(() {
                    pooja = p ?? pooja;
                    minutes = pooja.typicalMinutes;
                  }),
                ),
              if (india)
                SwitchListTile(
                  key: const ValueKey('partnerPriceOnRequest'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.partnerPriceOnRequest),
                  subtitle: Text(l10n.partnerPriceOnRequestNote),
                  value: onRequest,
                  onChanged: (v) => setLocal(() => onRequest = v),
                ),
              if (!onRequest)
                TextField(
                  key: const ValueKey('partnerPrice'),
                  controller: price,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.partnerPrice,
                    prefixText: _symbol,
                  ),
                ),
              if (online && !onRequest)
                TextField(
                  key: const ValueKey('partnerOnlinePrice'),
                  controller: onlinePrice,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.partnerOnlinePrice,
                    helperText: l10n.partnerOnlinePriceHelp,
                    prefixText: _symbol,
                  ),
                ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                initialValue: minutes,
                decoration: InputDecoration(labelText: l10n.partnerDuration),
                items: [
                  for (final m in const [
                    30,
                    45,
                    60,
                    90,
                    120,
                    150,
                    180,
                    240,
                    300,
                    360,
                    480,
                  ])
                    DropdownMenuItem(
                      value: m,
                      child: Text(durationLabel(l10n, m)),
                    ),
                ],
                onChanged: (v) => setLocal(() => minutes = v ?? minutes),
              ),
              if (existing != null)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.partnerOffered),
                  value: active,
                  onChanged: (v) => setLocal(() => active = v),
                ),
            ],
          ),
          actions: [
            if (existing != null)
              TextButton(
                onPressed: () => Navigator.pop(context, 'remove'),
                child: Text(l10n.partnerRemove),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.panditKeep),
            ),
            FilledButton(
              key: const ValueKey('partnerSavePooja'),
              onPressed: () => Navigator.pop(context, 'save'),
              child: Text(l10n.partnerSave),
            ),
          ],
        ),
      ),
    );
    final dollars = double.tryParse(price.text.trim());
    final onlineText = onlinePrice.text.trim();
    final onlineDollars = double.tryParse(onlineText);
    price.dispose();
    onlinePrice.dispose();
    if (result == null || !context.mounted) return;
    final repo = ref.read(panditRepositoryProvider);
    try {
      if (result == 'remove') {
        await repo.removeService(panditId, pooja);
      } else {
        final (lo, hi) = country.priceRange;
        bool fits(double? v) => v != null && v * 100 >= lo && v * 100 <= hi;
        if (!onRequest &&
            (!fits(dollars) ||
                (onlineText.isNotEmpty && !fits(onlineDollars)))) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                india ? l10n.partnerPriceOutOfRange : l10n.partnerPriceInvalid,
              ),
            ),
          );
          return;
        }
        await repo.saveService(
          panditId,
          PanditService(
            pooja: pooja,
            priceCents: onRequest ? null : (dollars! * 100).round(),
            minutes: minutes,
            active: active,
            priceOnRequest: onRequest,
            // Kept as it was when online is off; cleared when left empty or
            // when the price is on request.
            onlinePriceCents: onRequest
                ? null
                : !online
                ? existing?.onlinePriceCents
                : onlineDollars == null
                ? null
                : (onlineDollars * 100).round(),
          ),
        );
      }
    } catch (error) {
      debugPrint('[PARTNER] service: $error');
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.panditActionFailed)));
      }
    }
    ref.invalidate(myPanditServicesProvider(panditId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final rules = ref.watch(panditRulesProvider).value ?? const PanditRules();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.partnerPoojas,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              l10n.partnerYouReceive(rules.keepPct),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
            for (final s in services)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(poojaLabel(l10n, s.pooja)),
                subtitle: Text(
                  [
                    durationLabel(l10n, s.minutes),
                    if (s.priceCents case final int cents)
                      l10n.partnerNet(
                        formatMoney(
                          (cents * (100 - rules.commissionPct) / 100).round(),
                          country.currency,
                        ),
                      ),
                  ].join(' · '),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      priceText(l10n, s.priceCents, country.currency),
                      style: TextStyle(
                        color: s.active
                            ? AppColors.primary
                            : AppColors.textMuted,
                      ),
                    ),
                    if (online && s.onlinePriceCents != null)
                      Text(
                        l10n.partnerOnlinePriceShort(
                          formatMoney(s.onlinePriceCents!, country.currency),
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.accent,
                        ),
                      ),
                  ],
                ),
                onTap: () => _edit(context, ref, s),
              ),
            if (services.length < Pooja.values.length)
              TextButton.icon(
                key: const ValueKey('partnerAddPooja'),
                onPressed: () => _edit(context, ref),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.partnerAddPooja),
              ),
          ],
        ),
      ),
    );
  }
}

class PartnerHoursCard extends ConsumerStatefulWidget {
  final String panditId;
  final List<WeeklyHours> hours;
  final Set<DateTime> daysOff;

  const PartnerHoursCard({
    super.key,
    required this.panditId,
    required this.hours,
    required this.daysOff,
  });

  @override
  ConsumerState<PartnerHoursCard> createState() => PartnerHoursCardState();
}

class PartnerHoursCardState extends ConsumerState<PartnerHoursCard> {
  /// One window per weekday; null = not working.
  late final Map<int, (int, int)?> _week = {
    for (var d = 1; d <= 7; d++)
      d: switch (widget.hours.where((h) => h.weekday == d).firstOrNull) {
        final h? => (h.startMinute, h.endMinute),
        null => null,
      },
  };
  bool _dirty = false;
  bool _saving = false;

  String _time(int minutes) => DateFormat.jm(
    context.l10n.localeName,
  ).format(DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60));

  Future<void> _pick(int day, bool start) async {
    final (from, to) = _week[day] ?? (8 * 60, 20 * 60);
    final current = start ? from : to;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60 % 24, minute: current % 60),
    );
    if (picked == null) return;
    final m = picked.hour * 60 + picked.minute;
    setState(() {
      _week[day] = start
          ? (m, to > m ? to : m + 60)
          : (from, m > from ? m : from + 60);
      _dirty = true;
    });
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    setState(() => _saving = true);
    try {
      await ref.read(panditRepositoryProvider).saveHours(widget.panditId, [
        for (final MapEntry(:key, :value) in _week.entries)
          if (value != null)
            WeeklyHours(key, value.$1, value.$2.clamp(1, 1440)),
      ]);
      ref.invalidate(myPanditHoursProvider(widget.panditId));
      setState(() => _dirty = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.partnerSaved)));
      }
    } catch (error) {
      debugPrint('[PARTNER] hours: $error');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.panditActionFailed)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addDayOff() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (day == null) return;
    await ref
        .read(panditRepositoryProvider)
        .setDayOff(widget.panditId, day, true);
    ref.invalidate(myPanditHoursProvider(widget.panditId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final names = [
      for (var d = 1; d <= 7; d++)
        DateFormat.E(locale).format(DateTime(2024, 1, d)),
    ]; // 2024-01-01 was a Monday.
    final today = DateTime.now();
    final upcomingOff =
        widget.daysOff
            .where(
              (d) => !d.isBefore(DateTime(today.year, today.month, today.day)),
            )
            .toList()
          ..sort();

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.partnerHours,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              l10n.partnerHoursNote,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
            for (var d = 1; d <= 7; d++)
              Row(
                children: [
                  SizedBox(width: 48, child: Text(names[d - 1])),
                  Switch(
                    key: ValueKey('partnerDay$d'),
                    value: _week[d] != null,
                    onChanged: (on) => setState(() {
                      _week[d] = on ? (8 * 60, 20 * 60) : null;
                      _dirty = true;
                    }),
                  ),
                  if (_week[d] case (final from, final to)) ...[
                    TextButton(
                      onPressed: () => _pick(d, true),
                      child: Text(_time(from)),
                    ),
                    const Text('–'),
                    TextButton(
                      onPressed: () => _pick(d, false),
                      child: Text(_time(to)),
                    ),
                  ] else
                    Text(
                      l10n.partnerOff,
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                ],
              ),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                key: const ValueKey('partnerSaveHours'),
                onPressed: _dirty && !_saving ? _save : null,
                child: Text(l10n.partnerSave),
              ),
            ),
            const Divider(),
            Text(
              l10n.partnerDaysOff,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Wrap(
              spacing: 6,
              children: [
                for (final d in upcomingOff)
                  InputChip(
                    label: Text(DateFormat.MMMEd(locale).format(d)),
                    onDeleted: () async {
                      await ref
                          .read(panditRepositoryProvider)
                          .setDayOff(widget.panditId, d, false);
                      ref.invalidate(myPanditHoursProvider(widget.panditId));
                    },
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l10n.partnerAddDayOff),
                  onPressed: _addDayOff,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
