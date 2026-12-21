import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/ai_guide.dart';

/// A guide's round avatar: its colour with its symbol.
class AiGuideAvatar extends StatelessWidget {
  final AiGuide guide;
  final double size;

  /// Draws a ring in the background colour, for overlapping avatars.
  final Color? ring;

  const AiGuideAvatar({
    super.key,
    required this.guide,
    this.size = 44,
    this.ring,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: guide.color,
        border: ring == null ? null : Border.all(color: ring!, width: 2),
      ),
      child: Icon(guide.icon, color: guide.ink, size: size * 0.5),
    );
  }
}

/// One guide to choose: name, focus, what the name means, and "Ask".
class AiGuideCard extends StatelessWidget {
  final AiGuide guide;
  final VoidCallback onAsk;
  final bool selected;

  const AiGuideCard({
    super.key,
    required this.guide,
    required this.onAsk,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final name = guide.label(l10n);
    return Container(
      key: ValueKey('aiGuide-${guide.id}'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: selected ? guide.color : AppColors.outline,
          width: selected ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AiGuideAvatar(guide: guide, size: 54),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      guide.focus(l10n),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: guide.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            guide.about(l10n),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 46,
            child: FilledButton(
              key: ValueKey('aiAsk-${guide.id}'),
              style: FilledButton.styleFrom(
                backgroundColor: guide.color,
                foregroundColor: guide.ink,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: onAsk,
              child: Text(
                l10n.aiAskGuide(name),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Picks a guide in a bottom sheet; returns the one chosen, if any.
Future<AiGuide?> showAiGuidePicker(BuildContext context, AiGuide current) {
  return showModalBottomSheet<AiGuide>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheet) => ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        for (final guide in AiGuide.values) ...[
          AiGuideCard(
            guide: guide,
            selected: guide == current,
            onAsk: () => Navigator.of(sheet).pop(guide),
          ),
          const SizedBox(height: 12),
        ],
      ],
    ),
  );
}
