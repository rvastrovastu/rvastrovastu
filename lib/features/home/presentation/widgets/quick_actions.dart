import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';

/// The tools as one swipeable row of coloured tiles, as in the prototype:
/// Kundli, matching, muhurat, numbers, doshas, transits, remedies, consult,
/// and everything else in the menu.
class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final actions = <_Action>[
      _Action(
        Icons.grid_view_rounded,
        l10n.kundali,
        const Color(0xFF2A1630),
        const Color(0xFFF59AB0),
        () => context.go('/kundali'),
      ),
      _Action(
        Icons.favorite_border_rounded,
        l10n.compatTitle,
        const Color(0xFF2A1630),
        const Color(0xFFF59AB0),
        () => context.push('/compatibility'),
      ),
      _Action(
        Icons.schedule_rounded,
        l10n.muhurat,
        const Color(0xFF14302A),
        const Color(0xFF7FE0B0),
        () => context.push('/muhurat'),
      ),
      _Action(
        Icons.tag_rounded,
        l10n.numerologyTitle,
        const Color(0xFF14304A),
        const Color(0xFF8EC9FF),
        () => context.push('/numerology'),
      ),
      _Action(
        Icons.warning_amber_rounded,
        l10n.doshaCheckTitle,
        const Color(0xFF2A2410),
        const Color(0xFFF4B04F),
        () => context.push('/dosha'),
      ),
      _Action(
        Icons.public_rounded,
        l10n.transits,
        const Color(0xFF1C2150),
        const Color(0xFFB8B0FF),
        () => context.push('/gochar'),
      ),
      _Action(
        Icons.diamond_outlined,
        l10n.remediesTitle,
        const Color(0xFF22183F),
        const Color(0xFFD9B8FF),
        () => context.push('/remedies'),
      ),
      _Action(
        Icons.support_agent_rounded,
        l10n.consultShort,
        const Color(0xFF14302A),
        const Color(0xFF7FE0B0),
        () => context.go('/consult'),
      ),
      _Action(
        Icons.apps_rounded,
        l10n.homeAllFeatures,
        AppColors.primary,
        const Color(0xFF1A1300),
        () => Scaffold.maybeOf(context)?.openDrawer(),
      ),
    ];

    // Edge to edge, like the For you row.
    return LayoutBuilder(
      builder: (context, box) => SizedBox(
        height: 92,
        child: OverflowBox(
          maxWidth: box.maxWidth + 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: actions.length,
            separatorBuilder: (context, index) => const SizedBox(width: 4),
            itemBuilder: (context, index) =>
                _ActionTile(action: actions[index]),
          ),
        ),
      ),
    );
  }
}

class _Action {
  final IconData icon;
  final String title;
  final Color background;
  final Color accent;
  final VoidCallback onTap;

  const _Action(
    this.icon,
    this.title,
    this.background,
    this.accent,
    this.onTap,
  );
}

class _ActionTile extends StatelessWidget {
  final _Action action;

  const _ActionTile({required this.action});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600, height: 1.15);

    return SizedBox(
      width: 72,
      child: InkWell(
        onTap: action.onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: action.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: action.accent.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(action.icon, size: 22, color: action.accent),
              ),
              const SizedBox(height: 6),
              // At most two lines, split at the first space; a long word
              // shrinks to fit rather than breaking or being cut off.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  action.title.replaceFirst(' ', '\n'),
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: style,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
