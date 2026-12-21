import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/ai_guide.dart';
import '../ai_chat_provider.dart';
import 'ai_guide_widgets.dart';

/// "Ask your guide" on Today: the three guides, today's free question, a
/// question box and one starter question per guide. Sending, or tapping a
/// starter, opens that guide's chat with the question already asked.
class AskAstrologerBox extends ConsumerStatefulWidget {
  const AskAstrologerBox({super.key});

  @override
  ConsumerState<AskAstrologerBox> createState() => _AskAstrologerBoxState();
}

class _AskAstrologerBoxState extends ConsumerState<AskAstrologerBox> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _ask([String? text, AiGuide? guide]) {
    final question = (text ?? _input.text).trim();
    FocusScope.of(context).unfocus();
    if (question.isEmpty) {
      context.push('/guides');
      return;
    }
    _input.clear();
    context.push(
      Uri(
        path: '/ask',
        queryParameters: {'q': question, 'guide': ?guide?.id},
      ).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final allowance = ref.watch(aiChatProvider.select((c) => c.allowance));
    final free = allowance == null || allowance.premium
        ? null
        : allowance.freeRemaining > 0
        ? l10n.aiFreeToday
        : l10n.aiFreeUsed;
    // One starter question from each guide.
    final starters = [
      for (final guide in AiGuide.values)
        (guide: guide, text: guide.suggestions(l10n).first),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF161A44),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2E356F)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // The three guides, overlapping.
              SizedBox(
                width: 36 + 2 * 26,
                height: 36,
                child: Stack(
                  children: [
                    for (final (i, guide) in AiGuide.values.indexed)
                      Positioned(
                        left: i * 26.0,
                        child: AiGuideAvatar(
                          guide: guide,
                          size: 36,
                          ring: const Color(0xFF161A44),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.aiAskYourGuide,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (free != null)
                      Text(
                        free,
                        key: const ValueKey('askFreeToday'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 4, 4),
            decoration: BoxDecoration(
              color: const Color(0xFF0D1033),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF4A5296)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _ask(),
                    style: theme.textTheme.bodyLarge,
                    decoration: InputDecoration(
                      hintText: l10n.aiAskGuide(AiGuide.disha.label(l10n)),
                      hintStyle: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMuted,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
                Tooltip(
                  message: l10n.aiTitle,
                  child: Material(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: _ask,
                      child: const SizedBox.square(
                        dimension: 40,
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          color: Color(0xFF1A1300),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // One starter per guide, one tap to ask that guide.
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: starters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final starter = starters[index];
                return Material(
                  color: const Color(0xFF1C2150),
                  shape: StadiumBorder(
                    side: BorderSide(
                      color: starter.guide.color.withValues(alpha: 0.6),
                    ),
                  ),
                  child: InkWell(
                    key: ValueKey('askStarter-${starter.guide.id}'),
                    customBorder: const StadiumBorder(),
                    onTap: () => _ask(starter.text, starter.guide),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            starter.guide.icon,
                            size: 14,
                            color: starter.guide.color,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            starter.text,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: const Color(0xFFEEF0FA),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                size: 14,
                color: AppColors.success,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.aiNoMeter,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              TextButton(
                key: const ValueKey('askAllGuides'),
                onPressed: () => context.push('/guides'),
                child: Text(l10n.aiAllGuides),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
