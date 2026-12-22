import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/feature_intro.dart';
import '../../l10n/app_localizations.dart';
import '../../pooja/pooja_text.dart';
import '../angan/presentation/angan_help.dart';
import '../../core/widgets/home_leading.dart';
import 'feature_intros.dart';

/// Every newer feature in one place: tap to open it, or the "?" to see how
/// it works.
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final items = <_HelpItem>[
      _HelpItem(
        id: 'angan',
        icon: Icons.spa_rounded,
        color: const Color(0xFF6FC79A),
        title: l10n.anganTitle,
        body: l10n.helpAnganDesc,
        route: '/angan',
        howTo: showAnganHowToPlay,
      ),
      _HelpItem(
        id: 'tara',
        icon: Icons.auto_awesome_rounded,
        color: const Color(0xFFFFE29A),
        title: l10n.taraTitle,
        body: l10n.helpTaraDesc,
        route: '/tara-path',
        howTo: (c) => showFeatureIntro(c, taraIntro(c)),
      ),
      _HelpItem(
        id: 'circles',
        icon: Icons.groups_rounded,
        color: const Color(0xFF6FC79A),
        title: l10n.circYourCircles,
        body: l10n.helpCirclesDesc,
        route: '/circles',
        howTo: (c) => showFeatureIntro(c, circlesIntro(c)),
      ),
      _HelpItem(
        id: 'ai',
        icon: Icons.forum_rounded,
        color: const Color(0xFFF0B43C),
        title: l10n.aiGuidesTitle,
        body: l10n.helpGuidesDesc,
        route: '/guides',
        howTo: (c) => showFeatureIntro(c, guidesIntro(c)),
      ),
      _HelpItem(
        id: 'family',
        icon: Icons.event_note_rounded,
        color: const Color(0xFFE08AA6),
        title: PoojaText.of(context).familyComingUp,
        body: l10n.helpFamilyDesc,
        route: '/family',
        howTo: (c) => showFeatureIntro(c, familyIntro(c)),
      ),
      _HelpItem(
        id: 'pandit',
        icon: Icons.temple_hindu_rounded,
        color: const Color(0xFFF0B43C),
        title: l10n.helpPanditTitle,
        body: l10n.helpPanditDesc,
        route: '/pandit',
        tab: true,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        leading: homeLeading(context),
        title: Text(l10n.helpTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(
            l10n.helpIntro,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  key: ValueKey('help-${item.id}'),
                  borderRadius: BorderRadius.circular(16),
                  // A bottom tab is gone to, not pushed, as elsewhere.
                  onTap: () => item.tab
                      ? context.go(item.route)
                      : context.push(item.route),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: item.color.withValues(alpha: .18),
                          child: Icon(item.icon, color: item.color),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(item.body, style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                        if (item.howTo != null)
                          IconButton(
                            key: ValueKey('helpHow-${item.id}'),
                            tooltip: l10n.introHelpTooltip,
                            icon: const Icon(Icons.help_outline_rounded),
                            onPressed: () => item.howTo!(context),
                          )
                        else
                          const Padding(
                            padding: EdgeInsets.all(12),
                            child: Icon(Icons.chevron_right_rounded),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HelpItem {
  final String id;
  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final String route;
  final Future<void> Function(BuildContext context)? howTo;
  final bool tab;

  const _HelpItem({
    required this.id,
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    required this.route,
    this.howTo,
    this.tab = false,
  });
}
