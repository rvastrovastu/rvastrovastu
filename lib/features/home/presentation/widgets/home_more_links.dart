import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../pooja/pooja_text.dart';
import '../../../membership/domain/membership.dart';
import '../../../today_widget/add_widget_page.dart';
import '../../../membership/presentation/providers/membership_provider.dart';

/// The end of Today: one quiet Premium line (Start for free users; status
/// and Manage subscription for members, where they can change plan or
/// cancel in the store that bills them), then small links to the pages that used to sit on Today in full (the whole
/// horoscope, the year ahead, timings and the calendar).
class HomeMoreLinks extends ConsumerWidget {
  const HomeMoreLinks({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final membership =
        ref.watch(membershipProvider).value ?? MembershipState.free;
    final premium = membership.premium;

    // Calendar is a tab, so it is switched to rather than pushed.
    // The next 7 days and Varshphal are in the For you row above.
    final t = PoojaText.of(context);
    final links = <(String, String)>[
      (t.panchangMore, '/muhurat'),
      ('${t.choghadiya} & ${t.hora}', '/muhurat?section=choghadiya'),
      (l10n.rashifalTitle, '/rashifal'),
      (l10n.festivalCalendarTitle, '/festivals'),
      if (todayWidgetAvailable) (l10n.todayAddWidget, '/add-widget'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (premium) ...[
          _MemberCard(membership: membership),
          const SizedBox(height: 14),
        ] else ...[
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

/// Premium status for members: renews or ends on, and Manage subscription.
class _MemberCard extends StatelessWidget {
  final MembershipState membership;

  const _MemberCard({required this.membership});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final until = membership.premiumUntil;
    final date = until == null
        ? null
        : DateFormat.yMMMd(l10n.localeName).format(until.toLocal());
    final url = membership.managementUrl;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          const Icon(Icons.workspace_premium_rounded, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.premiumActive,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (date != null)
                  Text(
                    membership.willRenew
                        ? l10n.premiumRenewsOn(date)
                        : l10n.premiumEndsOn(date),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: url == null
                ? () => context.push('/account')
                : () => launchUrl(
                    Uri.parse(url),
                    mode: LaunchMode.externalApplication,
                  ),
            child: Text(l10n.premiumManage),
          ),
        ],
      ),
    );
  }
}
