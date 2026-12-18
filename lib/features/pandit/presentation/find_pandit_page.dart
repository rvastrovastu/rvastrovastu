import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/app_colors.dart';
import '../data/pandit_repository.dart';
import '../domain/pandit.dart';
import 'pandit_providers.dart';
import 'widgets/pandit_widgets.dart';

/// Book a Pandit, step 1: USA or India, at home or online, ZIP code (or
/// PIN / city in India), pooja and language, then the pandits on offer, in
/// a dropdown and as cards.
class FindPanditPage extends ConsumerStatefulWidget {
  final String? initialZip;
  final Pooja? initialPooja;
  final PanditMode? initialMode;

  const FindPanditPage({
    super.key,
    this.initialZip,
    this.initialPooja,
    this.initialMode,
  });

  @override
  ConsumerState<FindPanditPage> createState() => _FindPanditPageState();
}

class _FindPanditPageState extends ConsumerState<FindPanditPage> {
  final _zip = TextEditingController();
  late Pooja _pooja = widget.initialPooja ?? Pooja.satyanarayan;
  late PanditMode _mode = widget.initialMode ?? ref.read(panditModeProvider);
  late PanditCountry _country =
      PanditCountry.ofPostalCode(widget.initialZip ?? '') ??
      ref.read(panditCountryProvider).value ??
      PanditCountry.us;
  String? _language;
  PanditQuery? _query;

  @override
  void initState() {
    super.initState();
    final zip = widget.initialZip;
    final online = _mode == PanditMode.online;
    if (zip != null && _country.isPostalCode(zip)) {
      _zip.text = zip;
    }
    if (online || _country.isPostalCode(_zip.text)) {
      if (widget.initialPooja != null || widget.initialZip != null) {
        _query = (
          zip: _zip.text,
          pooja: _pooja,
          language: null,
          mode: _mode,
          country: _country,
        );
      }
    }
    if (_zip.text.isEmpty) _loadSaved();
  }

  /// The ZIP or PIN saved for the chosen country.
  void _loadSaved() {
    ref.read(savedPanditZipProvider.future).then((saved) {
      if (mounted &&
          saved != null &&
          _zip.text.isEmpty &&
          _country.isPostalCode(saved)) {
        setState(() => _zip.text = saved);
      }
    });
  }

  Future<void> _setCountry(PanditCountry country) async {
    setState(() {
      _country = country;
      _zip.clear();
      _query = null;
    });
    await ref.read(panditCountryProvider.notifier).set(country);
    _loadSaved();
  }

  @override
  void dispose() {
    _zip.dispose();
    super.dispose();
  }

  void _search() {
    final zip = _zip.text.trim();
    final online = _mode == PanditMode.online;
    final valid = _country.isPostalCode(zip);
    if (!online && !valid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _country == PanditCountry.india
                ? context.l10n.panditPinInvalid
                : context.l10n.panditZipInvalid,
          ),
        ),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    if (valid) ref.read(savedPanditZipProvider.notifier).set(zip);
    setState(
      () => _query = (
        zip: valid ? zip : '',
        pooja: _pooja,
        language: _language,
        mode: _mode,
        country: _country,
      ),
    );
  }

  void _open(PanditMatch match) {
    final q = _query!;
    context.push(
      bookPanditPath(match.id, q.pooja, zip: q.zip, mode: q.mode),
      extra: match,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final query = _query;

    return Scaffold(
      appBar: AppBar(
        leading: homeLeading(context),
        title: Text(l10n.panditFindTitle),
        actions: [
          TextButton.icon(
            key: const ValueKey('panditMyBookings'),
            onPressed: () => context.push('/pandit/bookings'),
            icon: const Icon(Icons.event_note_rounded),
            label: Text(l10n.panditMyBookings),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(l10n.panditFindIntro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          PanditCountrySwitch(country: _country, onChanged: _setCountry),
          const SizedBox(height: 10),
          PanditModeSwitch(
            mode: _mode,
            onChanged: (m) => setState(() {
              _mode = m;
              _query = null;
            }),
          ),
          const SizedBox(height: 6),
          Text(
            _mode == PanditMode.online
                ? l10n.panditOnlineNote
                : l10n.panditHomeNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          if (_country.paysDirect)
            Text(
              l10n.panditPayDirectShort,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.accent,
              ),
            ),
          const SizedBox(height: 12),
          if (_mode == PanditMode.home && _country == PanditCountry.india)
            IndiaPlaceField(
              controller: _zip,
              onSubmitted: (_) => _search(),
              onPicked: (_) => _search(),
            )
          else if (_mode == PanditMode.home)
            TextField(
              key: const ValueKey('panditZip'),
              controller: _zip,
              keyboardType: TextInputType.number,
              maxLength: 5,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                labelText: l10n.panditZipLabel,
                prefixIcon: const Icon(Icons.location_on_outlined),
                counterText: '',
              ),
            ),
          const SizedBox(height: 12),
          DropdownButtonFormField<Pooja>(
            key: const ValueKey('panditPooja'),
            initialValue: _pooja,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.panditPoojaLabel,
              prefixIcon: const Icon(Icons.local_fire_department_outlined),
            ),
            items: [
              for (final p in Pooja.offered)
                DropdownMenuItem(value: p, child: Text(poojaLabel(l10n, p))),
            ],
            onChanged: (p) => setState(() => _pooja = p ?? _pooja),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            key: const ValueKey('panditLanguage'),
            initialValue: _language,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.panditLanguageLabel,
              prefixIcon: const Icon(Icons.translate_rounded),
            ),
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(l10n.panditAnyLanguage),
              ),
              for (final MapEntry(:key, :value) in panditLanguages.entries)
                DropdownMenuItem(value: key, child: Text(value)),
            ],
            onChanged: (v) => setState(() => _language = v),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const ValueKey('panditSearch'),
            onPressed: _search,
            icon: const Icon(Icons.search_rounded),
            label: Text(l10n.panditSearch),
          ),
          const SizedBox(height: 20),
          if (query != null) _Results(query: query, onOpen: _open),
          const SizedBox(height: 24),
          _HowItWorks(country: _country),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              key: const ValueKey('panditJoin'),
              onPressed: () => context.push('/partner'),
              icon: const Icon(Icons.handshake_outlined),
              label: Text(l10n.panditJoinAsPartner),
            ),
          ),
        ],
      ),
    );
  }
}

class _Results extends ConsumerWidget {
  final PanditQuery query;
  final ValueChanged<PanditMatch> onOpen;

  const _Results({required this.query, required this.onOpen});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final async = ref.watch(panditSearchProvider(query));
    final online = query.mode == PanditMode.online;
    final place = online
        ? l10n.panditOnlineShort
        : ref.watch(zipPlaceProvider(query.zip)).value;

    return async.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => PanditMessage(
        icon: Icons.cloud_off_rounded,
        text: error is PanditNotSetUp
            ? l10n.panditNotSetUp
            : l10n.panditLoadFailed,
        action: OutlinedButton(
          onPressed: () => ref.invalidate(panditSearchProvider(query)),
          child: Text(l10n.panditRetry),
        ),
      ),
      data: (matches) {
        if (matches.isEmpty) {
          return PanditMessage(
            icon: Icons.person_search_rounded,
            text: l10n.panditNoneFound(
              poojaLabel(l10n, query.pooja),
              place ?? query.zip,
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.panditFoundCount(matches.length, place ?? query.zip),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<PanditMatch>(
              key: const ValueKey('panditChoose'),
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.panditChoose,
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
              items: [
                for (final m in matches)
                  DropdownMenuItem(
                    value: m,
                    child: Text(
                      '${m.name} · ${priceText(l10n, m.priceCents, m.currency)}'
                      '${m.rating != null ? ' · ★ ${m.rating!.toStringAsFixed(1)}' : ''}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (m) {
                if (m != null) onOpen(m);
              },
            ),
            const SizedBox(height: 12),
            for (final m in matches)
              _PanditCard(match: m, onTap: () => onOpen(m)),
          ],
        );
      },
    );
  }
}

class _PanditCard extends StatelessWidget {
  final PanditMatch match;
  final VoidCallback onTap;

  const _PanditCard({required this.match, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        key: ValueKey('panditCard_${match.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.surfaceLight,
                foregroundImage: switch (const PanditRepository().photoUrl(
                  match.photoPath,
                )) {
                  final String url => NetworkImage(url),
                  null => null,
                },
                child: Text(
                  initialOf(match.name),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(match.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    RatingLabel(rating: match.rating, count: match.ratingCount),
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (match.place.isNotEmpty) match.place,
                        if (match.distanceMiles case final miles?)
                          distanceText(l10n, miles, match.country),
                        if (match.yearsExperience != null)
                          l10n.panditYears(match.yearsExperience!),
                      ].join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (match.languages.isNotEmpty)
                      Text(
                        match.languages
                            .map((c) => panditLanguages[c] ?? c)
                            .join(', '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 96),
                    child: Text(
                      priceText(l10n, match.priceCents, match.currency),
                      textAlign: TextAlign.end,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  Text(
                    durationLabel(l10n, match.minutes),
                    style: theme.textTheme.bodySmall,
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

class _HowItWorks extends StatelessWidget {
  final PanditCountry country;

  const _HowItWorks({required this.country});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final steps = [
      (Icons.search_rounded, l10n.panditHow1),
      if (country.paysDirect)
        (Icons.currency_rupee_rounded, l10n.panditHow2Direct)
      else
        (Icons.credit_card_rounded, l10n.panditHow2),
      (Icons.notifications_active_outlined, l10n.panditHow3),
      (Icons.auto_stories_outlined, l10n.panditHow4),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.panditHowTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final (icon, text) in steps)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, size: 20, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(text, style: theme.textTheme.bodyMedium),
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
