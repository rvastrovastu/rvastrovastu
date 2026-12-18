import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/time/app_clock_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../domain/numerology.dart';
import '../../domain/numerology_forecast.dart';
import 'numerology_strings.dart';
import 'numerology_today_section.dart';

/// Today's lucky numbers and colour on one line, for the top of Today.
/// White on the sky; a tap opens the full numerology page. Hidden without
/// a birth profile.
class TodayLuckyRow extends ConsumerWidget {
  const TodayLuckyRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(birthProfileProvider);
    if (profile == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final now = ref.watch(appClockProvider);
    final report = const Numerology()(
      dateOfBirth: profile.dateOfBirth,
      name: '',
      year: now.year,
    );
    final mulank = report.mulank;
    final month = NumerologyForecast.personalMonth(
      report.personalYear,
      now.month,
    );
    final day = NumerologyForecast.personalDay(month, now.day);
    final lucky = ({day, mulank}.toList()..sort()).join(' · ');

    return Row(
      children: [
        Expanded(
          child: _GlassChip(
            label: NumStr.of(context, 'luckyNumbers'),
            value: lucky,
            lead: Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [AppColors.primaryLight, AppColors.primary],
                ),
              ),
              child: Text(
                '$day',
                style: const TextStyle(
                  color: AppColors.onPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _GlassChip(
            label: NumStr.of(context, 'luckyColour'),
            value: l10n.numerologyLuckyColour('n$mulank'),
            lead: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: luckyColourFor(mulank),
                border: Border.all(color: Colors.white70, width: 1.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GlassChip extends StatelessWidget {
  final String label;
  final String value;
  final Widget lead;

  const _GlassChip({
    required this.label,
    required this.value,
    required this.lead,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.white.withValues(alpha: 0.10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => GoRouter.maybeOf(context)?.push('/numerology'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Row(
            children: [
              lead,
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
