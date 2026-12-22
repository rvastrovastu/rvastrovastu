import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/ai_guide.dart';
import '../../../core/widgets/feature_intro.dart';
import '../../help/feature_intros.dart';
import '../../../core/widgets/home_leading.dart';
import 'widgets/ai_guide_widgets.dart';

/// The three AI guides, to choose who to ask.
class AiGuidesPage extends StatelessWidget {
  const AiGuidesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return FeatureIntroOnce(
      id: 'ai',
      intro: guidesIntro,
      child: Scaffold(
      appBar: AppBar(
        leading: homeLeading(context),
        title: Text(l10n.aiGuidesTitle),
        actions: [FeatureIntroButton(intro: guidesIntro(context))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            l10n.aiGuidesHeading,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.aiGuidesIntro,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          for (final guide in AiGuide.values) ...[
            AiGuideCard(
              guide: guide,
              onAsk: () => context.push(
                Uri(path: '/ask', queryParameters: {'guide': guide.id})
                    .toString(),
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
          Text(
            l10n.aiDisclaimer,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
    );
  }
}
