import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/data/auth_service.dart';
import '../../birth_profile/presentation/providers/birth_profile_provider.dart';
import '../data/pandit_repository.dart';
import '../domain/pandit.dart';
import '../domain/pandit_slots.dart';
import 'pandit_providers.dart';
import 'widgets/pandit_widgets.dart';

/// Book a Pandit, step 2: the pandit's profile and reviews, a free day and
/// time, and the family's details. Sends the request after holding the
/// card on Stripe.
class BookPanditPage extends ConsumerWidget {
  final String panditId;
  final Pooja pooja;
  final String zip;
  final PanditMatch? match;

  const BookPanditPage({
    super.key,
    required this.panditId,
    required this.pooja,
    required this.zip,
    this.match,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final known = match;
    if (known != null) return _BookForm(match: known, pooja: pooja, zip: zip);
    // Opened from a link: find the pandit again.
    final async = ref.watch(
      panditSearchProvider((zip: zip, pooja: pooja, language: null)),
    );
    final found = async.value?.where((m) => m.id == panditId).firstOrNull;
    if (found != null) return _BookForm(match: found, pooja: pooja, zip: zip);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.panditFindTitle)),
      body: async.isLoading
          ? const Center(child: CircularProgressIndicator())
          : PanditMessage(
              icon: Icons.person_off_outlined,
              text: context.l10n.panditUnavailable,
              action: FilledButton(
                onPressed: () =>
                    context.go('/pandit?pooja=${pooja.name}&zip=$zip'),
                child: Text(context.l10n.panditFindAnother),
              ),
            ),
    );
  }
}

class _BookForm extends ConsumerStatefulWidget {
  final PanditMatch match;
  final Pooja pooja;
  final String zip;

  const _BookForm({
    required this.match,
    required this.pooja,
    required this.zip,
  });

  @override
  ConsumerState<_BookForm> createState() => _BookFormState();
}

class _BookFormState extends ConsumerState<_BookForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _zip = TextEditingController();
  final _notes = TextEditingController();

  int _day = 0;
  DateTime? _slot;
  final Set<ContactChannel> _contact = {
    ContactChannel.email,
    ContactChannel.sms,
  };
  late RepeatRule _repeat = widget.pooja == Pooja.shraddh
      ? RepeatRule.yearly
      : RepeatRule.none;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _name.text = ref.read(birthProfileProvider)?.name ?? '';
    _email.text = AuthService().email ?? '';
    _zip.text = widget.zip;
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _address, _zip, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  tz.Location get _zone {
    try {
      return tz.getLocation(widget.match.timeZone);
    } catch (_) {
      return tz.getLocation('America/Chicago');
    }
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (_slot == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditPickTime)));
      return;
    }
    if (!(_form.currentState?.validate() ?? false)) return;
    if (_contact.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditPickContact)));
      return;
    }
    setState(() => _sending = true);
    final repo = ref.read(panditRepositoryProvider);
    try {
      final id = await repo.book(
        serviceId: widget.match.serviceId,
        start: _slot!,
        name: _name.text,
        phone: _phone.text,
        email: _email.text,
        address: _address.text,
        zip: _zip.text,
        notes: _notes.text,
        contact: _contact,
        repeat: _repeat,
      );
      final url = await repo.checkout(id);
      ref.invalidate(myPanditBookingsProvider);
      if (!mounted) return;
      context.go('/pandit/bookings?id=$id');
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } on PanditSlotTaken {
      ref.invalidate(panditAvailabilityProvider(widget.match.id));
      setState(() => _slot = null);
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditSlotTaken)));
    } on PanditNotSetUp {
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditNotSetUp)));
    } on PanditNeedsSignIn {
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditSignInToBook)));
    } catch (error) {
      debugPrint('[PANDIT] booking failed: $error');
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditBookFailed)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final m = widget.match;
    final rules = ref.watch(panditRulesProvider).value ?? const PanditRules();
    final availability = ref.watch(panditAvailabilityProvider(m.id));
    final reviews = ref.watch(panditReviewsProvider(m.id)).value ?? const [];
    final locale = l10n.localeName;

    final days = switch (availability.value) {
      (final hours, final off, final busy) => panditSlots(
        now: DateTime.now(),
        zone: _zone,
        hours: hours,
        daysOff: off,
        busy: busy,
        minutes: m.minutes,
        notice: Duration(hours: rules.minNoticeHours),
        days: rules.bookingDays,
      ),
      null => const <(DateTime, List<DateTime>)>[],
    };
    final dayIndex = days.isEmpty ? 0 : _day.clamp(0, days.length - 1);
    final times = days.isEmpty ? const <DateTime>[] : days[dayIndex].$2;
    if (_slot != null && !times.contains(_slot)) _slot = null;

    return Scaffold(
      appBar: AppBar(title: Text(poojaLabel(l10n, widget.pooja))),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            // ---- Pandit
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            m.name,
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        RatingLabel(rating: m.rating, count: m.ratingCount),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (m.place.isNotEmpty) m.place,
                        l10n.panditMilesAway(m.distanceMiles.round()),
                        if (m.yearsExperience != null)
                          l10n.panditYears(m.yearsExperience!),
                      ].join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (m.languages.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        m.languages
                            .map((c) => panditLanguages[c] ?? c)
                            .join(', '),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                    if (m.bio != null && m.bio!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(m.bio!, style: theme.textTheme.bodyMedium),
                    ],
                    const Divider(height: 24),
                    Row(
                      children: [
                        Text(
                          formatUsd(m.priceCents),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(durationLabel(l10n, m.minutes)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (reviews.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(l10n.panditReviews, style: theme.textTheme.titleMedium),
              for (final r in reviews.take(3))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Text(
                    '★' * r.rating,
                    style: const TextStyle(color: AppColors.primary),
                  ),
                  title: Text(
                    r.comment ?? '',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(DateFormat.yMMM(locale).format(r.createdAt)),
                ),
            ],

            // ---- When
            const SizedBox(height: 16),
            Text(l10n.panditChooseDay, style: theme.textTheme.titleMedium),
            Text(
              l10n.panditTimesIn(_zone.currentTimeZone.abbreviation),
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            if (availability.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (days.isEmpty)
              Text(l10n.panditNoTimes)
            else ...[
              SizedBox(
                height: 64,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: days.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final d = days[i].$1;
                    return ChoiceChip(
                      key: ValueKey('panditDay$i'),
                      selected: i == dayIndex,
                      onSelected: (_) => setState(() => _day = i),
                      label: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(DateFormat.E(locale).format(d)),
                          Text(DateFormat.MMMd(locale).format(d)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (i, t) in times.indexed)
                    ChoiceChip(
                      key: ValueKey('panditTime$i'),
                      selected: t == _slot,
                      onSelected: (_) => setState(() => _slot = t),
                      label: Text(
                        DateFormat.jm(
                          locale,
                        ).format(tz.TZDateTime.from(t, _zone)),
                      ),
                    ),
                ],
              ),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => context.push('/muhurat'),
                icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                label: Text(l10n.panditCheckMuhurat),
              ),
            ),

            // ---- Where and who
            const SizedBox(height: 8),
            Text(l10n.panditYourDetails, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            TextFormField(
              key: const ValueKey('panditName'),
              controller: _name,
              decoration: InputDecoration(labelText: l10n.panditName),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? l10n.panditRequired : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: const ValueKey('panditPhone'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: l10n.panditPhone),
              validator: (v) =>
                  (v ?? '').replaceAll(RegExp(r'\D'), '').length < 10
                  ? l10n.panditPhoneInvalid
                  : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: const ValueKey('panditEmail'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: l10n.panditEmail),
              validator: (v) {
                final text = (v ?? '').trim();
                if (_contact.contains(ContactChannel.email) &&
                    !text.contains('@')) {
                  return l10n.panditEmailInvalid;
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: const ValueKey('panditAddress'),
              controller: _address,
              decoration: InputDecoration(labelText: l10n.panditAddress),
              validator: (v) =>
                  (v ?? '').trim().length < 5 ? l10n.panditRequired : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: const ValueKey('panditBookZip'),
              controller: _zip,
              keyboardType: TextInputType.number,
              maxLength: 5,
              decoration: InputDecoration(
                labelText: l10n.panditZipLabel,
                counterText: '',
              ),
              validator: (v) => isUsZip(v ?? '') ? null : l10n.panditZipInvalid,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              maxLength: 1000,
              decoration: InputDecoration(
                labelText: l10n.panditNotes,
                hintText: l10n.panditNotesHint,
              ),
            ),

            // ---- Updates and repeat
            Text(l10n.panditUpdatesBy, style: theme.textTheme.titleSmall),
            Wrap(
              spacing: 8,
              children: [
                for (final c in ContactChannel.values)
                  FilterChip(
                    key: ValueKey('panditContact_${c.name}'),
                    selected: _contact.contains(c),
                    onSelected: (on) => setState(
                      () => on ? _contact.add(c) : _contact.remove(c),
                    ),
                    label: Text(switch (c) {
                      ContactChannel.email => l10n.panditByEmail,
                      ContactChannel.sms => l10n.panditByText,
                      ContactChannel.whatsapp => l10n.panditByWhatsApp,
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(l10n.panditRepeat, style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            SegmentedButton<RepeatRule>(
              key: const ValueKey('panditRepeat'),
              segments: [
                ButtonSegment(
                  value: RepeatRule.none,
                  label: Text(l10n.panditRepeatNone),
                ),
                ButtonSegment(
                  value: RepeatRule.monthly,
                  label: Text(l10n.panditRepeatMonthly),
                ),
                ButtonSegment(
                  value: RepeatRule.yearly,
                  label: Text(l10n.panditRepeatYearly),
                ),
              ],
              selected: {_repeat},
              onSelectionChanged: (s) => setState(() => _repeat = s.first),
            ),
            if (_repeat != RepeatRule.none)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  l10n.panditRepeatNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),

            // ---- Pay
            const SizedBox(height: 20),
            Card(
              color: AppColors.surfaceLight,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_slot != null)
                      Text(
                        formatSlot(context, _slot!, m.timeZone),
                        style: theme.textTheme.titleSmall,
                      ),
                    const SizedBox(height: 4),
                    Text(l10n.panditHoldNote(rules.respondHours)),
                    const SizedBox(height: 4),
                    Text(
                      l10n.panditCancelRule(rules.freeCancelHours),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const ValueKey('panditRequest'),
              onPressed: _sending ? null : _submit,
              icon: _sending
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(l10n.panditRequestButton(formatUsd(m.priceCents))),
            ),
          ],
        ),
      ),
    );
  }
}
