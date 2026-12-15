import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../membership/presentation/providers/membership_provider.dart';

/// The end of Today: one quiet Premium line for free users, then small
/// links to the pages that used to sit on Today in full (the whole
/// horoscope, the year ahead, timings and the calendar).
class HomeMoreLinks extends ConsumerWidget {
  const HomeMoreLinks({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final premium = ref.watch(membershipProvider).value?.premium ?? false;

    // Calendar is a tab, so it is switched to rather than pushed.
    final links = <(String, String)>[
      (l10n.rashifalTitle, '/rashifal'),
      (l10n.planNext7Days, '/week-ahead'),
      (l10n.varshphalTitle, '/varshphal'),
      (l10n.muhuratPlannerTitle, '/muhurat'),
      (l10n.festivalCalendarTitle, '/festivals'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!premium) ...[
          Material(
            color: AppColors.surfaceLight,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: AppColors.accent.withValues(alpha: 0.35)),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => context.push('/premium'),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.workspace_premium_rounded,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.premiumHeadline,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            l10n.premiumSubtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final (label, route) in links)
              ActionChip(
                label: Text(label),
                onPressed: () => route == '/festivals'
                    ? context.go(route)
                    : context.push(route),
                backgroundColor: AppColors.surface,
                side: const BorderSide(color: AppColors.outline),
                labelStyle: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
                shape: const StadiumBorder(),
              ),
          ],
        ),
      ],
    );
  }
}
