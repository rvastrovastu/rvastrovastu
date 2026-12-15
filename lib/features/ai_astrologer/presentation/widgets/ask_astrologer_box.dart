import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';

/// "Ask the AI astrologer" right on Today: a question box with a send
/// button, and a row of suggested questions. Sending, or tapping a
/// suggestion, opens the chat with that question already asked.
class AskAstrologerBox extends StatefulWidget {
  const AskAstrologerBox({super.key});

  @override
  State<AskAstrologerBox> createState() => _AskAstrologerBoxState();
}

class _AskAstrologerBoxState extends State<AskAstrologerBox> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _ask([String? text]) {
    final question = (text ?? _input.text).trim();
    FocusScope.of(context).unfocus();
    if (question.isEmpty) {
      context.push('/ask');
      return;
    }
    _input.clear();
    context.push(
      Uri(path: '/ask', queryParameters: {'q': question}).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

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
              const Icon(
                Icons.auto_awesome_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.aiTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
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
                      hintText: l10n.aiInputHint,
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
          // Suggested questions, one tap to ask.
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _suggestions.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final text = l10n.aiSuggestion(_suggestions[index]);
                return Material(
                  color: const Color(0xFF1C2150),
                  shape: const StadiumBorder(
                    side: BorderSide(color: Color(0xFF2E356F)),
                  ),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => _ask(text),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Center(
                        child: Text(
                          text,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: const Color(0xFFEEF0FA),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static const _suggestions = ['s2', 's1', 's3', 's5', 's4'];
}
