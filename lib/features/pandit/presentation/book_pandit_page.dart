import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/data/auth_service.dart';
import '../../birth_profile/data/models/birth_profile_model.dart';
import '../../birth_profile/presentation/providers/birth_profile_provider.dart';
import '../data/pandit_repository.dart';
import '../domain/pandit.dart';
import '../domain/pandit_slots.dart';
import 'pandit_providers.dart';
import 'widgets/pandit_widgets.dart';
import 'widgets/review_widgets.dart';

/// Book a Pandit, step 2: the pandit's profile and reviews, a free day and
/// time, and the family's details. Sends the request after holding the
/// card on Stripe.
class BookPanditPage extends ConsumerWidget {
  final String panditId;
  final Pooja pooja;
  final String zip;
  final PanditMode mode;
  final PanditMatch? match;

  const BookPanditPage({
    super.key,
    required this.panditId,
    required this.pooja,
    required this.zip,
    this.mode = PanditMode.home,
    this.match,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final known = match;
    if (known != null) {
      return _BookForm(match: known, pooja: pooja, zip: zip, mode: mode);
    }
    // Opened from a link: find the pandit again.
    final async = ref.watch(
      panditSearchProvider((
        zip: zip,
        pooja: pooja,
        language: null,
        mode: mode,
        country: PanditCountry.ofPostalCode(zip) ?? currentPanditCountry(ref),
      )),
    );
    final found = async.value?.where((m) => m.id == panditId).firstOrNull;
    if (found != null) {
      return _BookForm(match: found, pooja: pooja, zip: zip, mode: mode);
    }
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.panditFindTitle)),
      body: async.isLoading
          ? const Center(child: CircularProgressIndicator())
          : PanditMessage(
              icon: Icons.person_off_outlined,
              text: context.l10n.panditUnavailable,
              action: FilledButton(
                onPressed: () => context.go(
                  findPanditPath(pooja: pooja, zip: zip, mode: mode),
                ),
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
  final PanditMode mode;

  const _BookForm({
    required this.match,
    required this.pooja,
    required this.zip,
    required this.mode,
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
  bool _shipPrasad = false;

  // Sankalp: saved family profiles to name, the family gotra, extra names.
  final _gotra = TextEditingController();
  final _extra = TextEditingController();
  final Set<String> _picked = {};
  final List<String> _extraNames = [];
  bool _sankalpReady = false;

  bool get _online => widget.mode == PanditMode.online;

  /// India: no card; the family pays the pandit after the pooja.
  bool get _direct => widget.match.country.paysDirect;

  /// Picks every saved family member (up to 12) and their gotra, once the
  /// profiles have loaded.
  void _initSankalp(List<BirthProfileModel> profiles) {
    if (_sankalpReady || profiles.isEmpty) return;
    _sankalpReady = true;
    final active = ref.read(birthProfileProvider);
    _picked.addAll(profiles.take(12).map((p) => p.id));
    final gotra =
        active?.gotraOrNull ??
        profiles.map((p) => p.gotraOrNull).nonNulls.firstOrNull;
    if (gotra != null && _gotra.text.isEmpty) _gotra.text = gotra;
  }

  List<SankalpName> _sankalp(List<BirthProfileModel> profiles) {
    final family = _gotra.text.trim();
    return [
      for (final p in profiles)
        if (_picked.contains(p.id))
          SankalpName(
            name: p.name,
            gotra: p.gotraOrNull ?? (family.isEmpty ? null : family),
            relation: p.relationship,
          ),
      for (final n in _extraNames)
        SankalpName(name: n, gotra: family.isEmpty ? null : family),
    ].take(12).toList();
  }

  /// Saves the family gotra on the picked profiles that don't have one, so
  /// it is never typed again.
  Future<void> _rememberGotra(List<BirthProfileModel> profiles) async {
    final family = _gotra.text.trim();
    if (family.isEmpty) return;
    final notifier = ref.read(birthProfilesProvider.notifier);
    for (final p in profiles) {
      if (_picked.contains(p.id) && p.gotraOrNull == null) {
        await notifier.updateProfile(
          p.copyWith(gotra: family, updatedAt: DateTime.now()),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _name.text = ref.read(birthProfileProvider)?.name ?? '';
    _email.text = AuthService().email ?? '';
    _zip.text = widget.zip;
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _phone,
      _email,
      _address,
      _zip,
      _notes,
      _gotra,
      _extra,
    ]) {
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
    final profiles = ref.read(birthProfilesProvider);
    final needsAddress = !_online || _shipPrasad;
    try {
      final id = await repo.book(
        serviceId: widget.match.serviceId,
        start: _slot!,
        name: _name.text,
        phone: _phone.text,
        email: _email.text,
        address: needsAddress ? _address.text : null,
        zip: needsAddress || widget.match.country.isPostalCode(_zip.text)
            ? _zip.text
            : null,
        notes: _notes.text,
        contact: _contact,
        repeat: _repeat,
        mode: widget.mode,
        sankalp: _sankalp(profiles),
        shipPrasad: _online && _shipPrasad,
        familyZone: ref.read(viewerTimeZoneProvider),
      );
      await _rememberGotra(profiles);
      final url = await repo.checkout(id);
      ref.invalidate(myPanditBookingsProvider);
      if (!mounted) return;
      context.go('/pandit/bookings?id=$id');
      if (url == null) {
        // Paid to the pandit directly: the request is already sent.
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.panditRequestSentDirect)),
        );
        return;
      }
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } on PanditSlotTaken {
      ref.invalidate(panditAvailabilityProvider(widget.match.id));
      setState(() => _slot = null);
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditSlotTaken)));
    } on PanditNotSetUp {
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditNotSetUp)));
    } on PanditNeedsSignIn {
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditSignInToBook)));
    } on PanditRefused catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(refusalText(l10n, e.code))),
      );
    } catch (error) {
      debugPrint('[PANDIT] booking failed: $error');
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditBookFailed)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _addExtra() {
    final name = _extra.text.trim();
    if (name.isEmpty || _picked.length + _extraNames.length >= 12) return;
    setState(() {
      _extraNames.add(name);
      _extra.clear();
    });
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
    final profiles = ref.watch(birthProfilesProvider);
    _initSankalp(profiles);
    final needsAddress = !_online || _shipPrasad;
    // Online: times in the family's own zone (IST in India, their US zone
    // in the US). At a place: the pandit's zone, where the pooja happens.
    final viewerZone = ref.watch(viewerTimeZoneProvider);
    final display = _online ? zoneOf(viewerZone) : _zone;
    final otherZone = _online ? _zone : zoneOf(viewerZone);
    final zonesDiffer =
        tz.TZDateTime.now(display).timeZoneOffset !=
        tz.TZDateTime.now(otherZone).timeZoneOffset;

    final pandit = switch (availability.value) {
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
    // Grouped by the calendar day in the zone shown.
    final byDay = <DateTime, List<DateTime>>{};
    for (final (_, slots) in pandit) {
      for (final s in slots) {
        final local = tz.TZDateTime.from(s, display);
        byDay
            .putIfAbsent(DateTime(local.year, local.month, local.day), () => [])
            .add(s);
      }
    }
    final days = [for (final d in byDay.keys.toList()..sort()) (d, byDay[d]!)];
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
                        if (_online) l10n.panditOnlineShort,
                        if (m.place.isNotEmpty) m.place,
                        if (!_online && m.distanceMiles != null)
                          distanceText(l10n, m.distanceMiles!, m.country),
                        if (m.yearsExperience != null)
                          l10n.panditYears(m.yearsExperience!),
                      ].join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (_direct) ...[
                      const SizedBox(height: 4),
                      Text(
                        l10n.panditPayDirectShort,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.accent,
                        ),
                      ),
                    ],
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
                        Flexible(
                          child: Text(
                            priceText(l10n, m.priceCents, m.currency),
                            key: const ValueKey('panditBookPrice'),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: AppColors.primary,
                            ),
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.panditReviews,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (m.rating != null && m.ratingCount > 0)
                    RatingLabel(rating: m.rating, count: m.ratingCount),
                ],
              ),
              for (final r in reviews.take(3))
                ReviewTile(review: r, replierName: m.name, short: true),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: const ValueKey('panditAllReviews'),
                  onPressed: () => showAllReviews(
                    context,
                    summary: RatingSummary(
                      average: m.rating,
                      count: m.ratingCount > 0 ? m.ratingCount : reviews.length,
                    ),
                    reviews: reviews,
                    replierName: m.name,
                  ),
                  child: Text(
                    l10n.reviewSeeAll(
                      m.ratingCount > 0 ? m.ratingCount : reviews.length,
                    ),
                  ),
                ),
              ),
            ],

            // ---- When
            const SizedBox(height: 16),
            Text(l10n.panditChooseDay, style: theme.textTheme.titleMedium),
            Text(
              _online
                  ? l10n.panditTimesYours(zoneLabel(display.name))
                  : l10n.panditTimesIn(zoneLabel(_zone.name)),
              key: const ValueKey('panditTimesZone'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            if (zonesDiffer && _slot != null)
              Text(
                () {
                  final other = tz.TZDateTime.from(_slot!, otherZone);
                  final text =
                      '${DateFormat.MMMEd(locale).add_jm().format(other)} '
                      '${other.timeZoneName}';
                  return _online
                      ? l10n.panditPanditTime(text)
                      : l10n.panditYourLocalTime(text);
                }(),
                key: const ValueKey('panditLocalTime'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.accent,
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
                        ).format(tz.TZDateTime.from(t, display)),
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
            if (_online) ...[
              const SizedBox(height: 4),
              SwitchListTile(
                key: const ValueKey('panditShipPrasad'),
                contentPadding: EdgeInsets.zero,
                value: _shipPrasad,
                onChanged: (v) => setState(() => _shipPrasad = v),
                title: Text(l10n.panditShipPrasad),
                subtitle: Text(l10n.panditShipPrasadNote),
              ),
            ],
            if (needsAddress) ...[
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
                maxLength: m.country == PanditCountry.india ? 6 : 5,
                decoration: InputDecoration(
                  labelText: postalLabel(l10n, m.country),
                  counterText: '',
                ),
                validator: (v) => m.country.isPostalCode(v ?? '')
                    ? null
                    : (m.country == PanditCountry.india
                          ? l10n.panditPinInvalid
                          : l10n.panditZipInvalid),
              ),
            ],

            // ---- Sankalp
            const SizedBox(height: 12),
            Text(l10n.panditSankalp, style: theme.textTheme.titleMedium),
            Text(
              l10n.panditSankalpNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: const ValueKey('panditGotra'),
              controller: _gotra,
              maxLength: 60,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.profileGotra,
                hintText: l10n.profileGotraHint,
                counterText: '',
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final p in profiles)
                  FilterChip(
                    key: ValueKey('sankalp_${p.id}'),
                    selected: _picked.contains(p.id),
                    onSelected: (on) => setState(
                      () => on ? _picked.add(p.id) : _picked.remove(p.id),
                    ),
                    label: Text(p.name),
                  ),
                for (final (i, n) in _extraNames.indexed)
                  InputChip(
                    key: ValueKey('sankalpExtra$i'),
                    label: Text(n),
                    onDeleted: () => setState(() => _extraNames.removeAt(i)),
                  ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('sankalpAddName'),
                    controller: _extra,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: l10n.panditSankalpAdd,
                    ),
                    onSubmitted: (_) => _addExtra(),
                  ),
                ),
                IconButton(
                  tooltip: l10n.panditSankalpAdd,
                  onPressed: _addExtra,
                  icon: const Icon(Icons.person_add_alt_1_outlined),
                ),
              ],
            ),
            const SizedBox(height: 8),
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
                        formatSlot(context, _slot!, display.name),
                        style: theme.textTheme.titleSmall,
                      ),
                    const SizedBox(height: 4),
                    if (_direct)
                      Text(
                        l10n.panditDirectNote(rules.respondHours),
                        key: const ValueKey('panditDirectNote'),
                      )
                    else ...[
                      Text(l10n.panditHoldNote(rules.respondHours)),
                      const SizedBox(height: 4),
                      Text(
                        l10n.panditCancelRule(rules.freeCancelHours),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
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
              label: Text(
                _direct || m.priceCents == null
                    ? l10n.panditSendRequest
                    : l10n.panditRequestButton(
                        formatMoney(m.priceCents!, m.currency),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
