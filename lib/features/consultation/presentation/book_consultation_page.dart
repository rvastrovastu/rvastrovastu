import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n_extension.dart';
import '../../../core/location/device_time_zone.dart';
import '../../../core/theme/app_colors.dart';
import '../../pandit/data/pandit_repository.dart' show PanditRepository;
import '../../pandit/domain/pandit.dart'
    show PanditCountry, PanditMatch, PanditMode, Pooja;
import '../../pandit/presentation/pandit_providers.dart'
    show
        consultPanditsProvider,
        houseRatingProvider,
        houseReviewsProvider,
        viewerTimeZoneProvider;
import '../../pandit/presentation/widgets/pandit_widgets.dart'
    show bookPanditPath, durationLabel, initialOf, priceText, zoneLabel;
import '../../pandit/presentation/widgets/review_widgets.dart'
    show showAllReviews;
import '../domain/consultation.dart';
import 'consultation_providers.dart';

/// Where the house astrologer's form lives.
const houseConsultPath = '/consult/house';

/// Book a consultation: every astrologer and pandit who takes
/// consultations, each with a Book button. The RV Astro Vastu astrologer
/// opens the house form; a pandit opens Book a Pandit for a consultation
/// online, with their own times (in the family's time zone) and price.
class BookConsultationPage extends ConsumerStatefulWidget {
  const BookConsultationPage({super.key});

  @override
  ConsumerState<BookConsultationPage> createState() =>
      _BookConsultationPageState();
}

class _BookConsultationPageState extends ConsumerState<BookConsultationPage> {
  /// Null shows pandits from every country.
  PanditCountry? _country;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final deviceZone = ref.watch(deviceTimeZoneProvider).value;
    // Redraws once the server's prices arrive.
    ref.watch(consultationPricesProvider);
    final viewerZone = ref.watch(viewerTimeZoneProvider);
    final panditsAsync = ref.watch(consultPanditsProvider);
    final house = ref.watch(houseRatingProvider).value;
    final houseReviews = ref.watch(houseReviewsProvider).value;
    final all = panditsAsync.value ?? const <PanditMatch>[];
    final countries = {for (final m in all) m.country};
    final shown = _country == null
        ? all
        : [
            for (final m in all)
              if (m.country == _country) m,
          ];

    return Scaffold(
      appBar: AppBar(
        leading: GoRouter.of(context).canPop()
            ? null
            : IconButton(
                key: const ValueKey('consultBackHome'),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => context.go('/home'),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
        title: Text(l10n.consultTitle),
        actions: [
          IconButton(
            tooltip: l10n.consultMyBookings,
            onPressed: () => context.go('/consult/bookings'),
            icon: const Icon(Icons.event_note_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(consultPanditsProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                l10n.consultPickIntro,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                zoneLabel(viewerZone),
                key: const ValueKey('consultViewerZone'),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              _ConsultantCard(
                key: const ValueKey('consultHouse'),
                highlight: true,
                avatar: const CircleAvatar(
                  backgroundColor: AppColors.surfaceLight,
                  child: Icon(
                    Icons.support_agent_rounded,
                    color: AppColors.primary,
                  ),
                ),
                name: l10n.consultHouseAstrologer,
                lines: [
                  l10n.consultHouseAbout(
                    ConsultationConfig.priceLabel(
                      ConsultationConfig.lengths.first,
                      deviceZone: deviceZone,
                    ),
                  ),
                  ConsultationConfig.lengths
                      .map((m) => durationLabel(l10n, m))
                      .join(' · '),
                  if (house != null && house.count > 0)
                    '★ ${house.average!.toStringAsFixed(1)} '
                        '(${house.count})',
                ],
                onBook: () => context.push(houseConsultPath),
              ),
              if (house != null && house.count > 0)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    key: const ValueKey('houseReviews'),
                    onPressed: houseReviews == null
                        ? null
                        : () => showAllReviews(
                            context,
                            summary: house,
                            reviews: houseReviews,
                            replierName: 'RV Astro Vastu',
                          ),
                    child: Text(l10n.reviewSeeAll(house.count)),
                  ),
                ),
              const SizedBox(height: 22),
              Text(
                l10n.consultPanditsTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              if (countries.length > 1) ...[
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      key: const ValueKey('consultFilterAll'),
                      label: Text(l10n.consultFilterAll),
                      selected: _country == null,
                      onSelected: (_) => setState(() => _country = null),
                    ),
                    for (final c in PanditCountry.values)
                      if (countries.contains(c))
                        ChoiceChip(
                          key: ValueKey('consultFilter_${c.name}'),
                          label: Text(
                            c == PanditCountry.india
                                ? l10n.panditCountryIndia
                                : l10n.panditCountryUs,
                          ),
                          selected: _country == c,
                          onSelected: (_) => setState(() => _country = c),
                        ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              if (panditsAsync.isLoading && all.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (panditsAsync.hasError && all.isEmpty)
                Column(
                  children: [
                    Text(l10n.consultPanditsError),
                    TextButton(
                      onPressed: () => ref.invalidate(consultPanditsProvider),
                      child: Text(l10n.retry),
                    ),
                  ],
                )
              else if (shown.isEmpty)
                Text(
                  l10n.consultNoPandits,
                  key: const ValueKey('consultNoPandits'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                )
              else
                for (final m in shown)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ConsultantCard(
                      key: ValueKey('consultPandit_${m.id}'),
                      avatar: CircleAvatar(
                        backgroundColor: AppColors.surfaceLight,
                        foregroundImage: switch (const PanditRepository()
                            .photoUrl(m.photoPath)) {
                          final String url => NetworkImage(url),
                          null => null,
                        },
                        child: Text(
                          initialOf(m.name),
                          style: const TextStyle(color: AppColors.primary),
                        ),
                      ),
                      name: m.name,
                      lines: [
                        [
                          if (m.rating != null && m.ratingCount > 0)
                            '★ ${m.rating!.toStringAsFixed(1)} '
                                '(${m.ratingCount})',
                          if (m.yearsExperience != null)
                            l10n.panditYears(m.yearsExperience!),
                        ].join(' · '),
                        [
                          m.country == PanditCountry.india
                              ? l10n.panditCountryIndia
                              : l10n.panditCountryUs,
                          if (m.languages.isNotEmpty)
                            m.languages.take(3).join(', '),
                        ].join(' · '),
                        '${priceText(l10n, m.priceCents, m.currency)} · '
                            '${durationLabel(l10n, m.minutes)}',
                      ],
                      onBook: () => context.push(
                        bookPanditPath(
                          m.id,
                          Pooja.consultation,
                          mode: PanditMode.online,
                        ),
                        extra: m,
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsultantCard extends StatelessWidget {
  final Widget avatar;
  final String name;
  final List<String> lines;
  final VoidCallback onBook;
  final bool highlight;

  const _ConsultantCard({
    super.key,
    required this.avatar,
    required this.name,
    required this.lines,
    required this.onBook,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: highlight
            ? const BorderSide(color: AppColors.primary, width: 1.5)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onBook,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Row(
            children: [
              avatar,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    for (final line in lines)
                      if (line.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            line,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: onBook,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  visualDensity: VisualDensity.compact,
                ),
                child: Text(context.l10n.consultBookButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
