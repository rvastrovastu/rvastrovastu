import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';

/// How to play Tulsi Angan: the four steps of a day, then common questions.
Future<void> showAnganHowToPlay(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const AnganHowToPlay(),
  );
}

class AnganHowToPlay extends StatelessWidget {
  const AnganHowToPlay({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final steps = [
      (Icons.water_drop_rounded, l10n.anganHow1Title, l10n.anganHow1Body),
      (Icons.local_fire_department_rounded, l10n.anganHow2Title, l10n.anganHow2Body),
      (Icons.auto_awesome_rounded, l10n.anganHow3Title, l10n.anganHow3Body),
      (Icons.card_giftcard_rounded, l10n.anganHow4Title, l10n.anganHow4Body),
    ];
    final faqs = [
      (l10n.anganFaq1Q, l10n.anganFaq1A),
      (l10n.anganFaq2Q, l10n.anganFaq2A),
      (l10n.anganFaq3Q, l10n.anganFaq3A),
      (l10n.anganFaq4Q, l10n.anganFaq4A),
      (l10n.anganFaq5Q, l10n.anganFaq5A),
      (l10n.anganFaq6Q, l10n.anganFaq6A),
    ];

    return DraggableScrollableSheet(
      key: const ValueKey('anganHowSheet'),
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(
            l10n.anganHowToPlay,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.anganTagline,
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(l10n.anganHowIntro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                    child: Icon(steps[i].$1, color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${i + 1}. ${steps[i].$2}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          steps[i].$3,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          Text(
            l10n.anganFaqTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          for (final (q, a) in faqs)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 12),
              expandedAlignment: AlignmentDirectional.centerStart,
              title: Text(
                q,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              children: [
                Text(
                  a,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey('anganHowDone'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.anganGotIt),
          ),
        ],
      ),
    );
  }
}
