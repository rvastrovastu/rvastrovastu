import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/app_colors.dart';
import '../../membership/domain/membership.dart';
import '../data/ai_consent.dart';
import '../../membership/presentation/providers/membership_provider.dart';
import '../../membership/presentation/widgets/premium_gate.dart';
import 'ai_chat_provider.dart';
import 'ai_consent_strings.dart';
import '../domain/ai_guide.dart';
import 'widgets/ai_guide_widgets.dart';
import '../../../core/widgets/feature_intro.dart';
import '../../help/feature_intros.dart';
import 'package:rv_astro_vastu/core/telemetry/telemetry.dart';

/// Chat with the AI astrologer about the active profile's chart.
class AiChatPage extends ConsumerStatefulWidget {
  /// A question typed on Today, sent as soon as the page opens.
  final String? question;

  /// The guide to talk to (an [AiGuide] id); Disha when absent.
  final String? guide;

  const AiChatPage({super.key, this.question, this.guide});

  @override
  ConsumerState<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends ConsumerState<AiChatPage> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    final question = widget.question?.trim() ?? '';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.guide != null) {
        ref
            .read(aiChatProvider.notifier)
            .openGuide(AiGuide.fromId(widget.guide));
      }
      if (question.isNotEmpty) _send(question);
    });
  }

  Future<void> _changeGuide() async {
    final current = ref.read(aiChatProvider).guide;
    final picked = await showAiGuidePicker(context, current);
    if (picked != null) ref.read(aiChatProvider.notifier).openGuide(picked);
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Asks once before any chat data leaves the device for the AI providers.
  Future<bool> _confirmAiConsent() async {
    if (await hasAiConsent()) return true;
    if (!mounted) return false;
    final agreed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AiConsentStr.of(context, 'title')),
        content: Text(AiConsentStr.of(context, 'body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AiConsentStr.of(context, 'no')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AiConsentStr.of(context, 'yes')),
          ),
        ],
      ),
    );
    if (agreed != true) return false;
    await saveAiConsent();
    return true;
  }

  Future<void> _send([String? text]) async {
    final question = (text ?? _input.text).trim();
    if (question.isEmpty) return;
    if (!await _confirmAiConsent()) return;
    if (!mounted) return;
    _input.clear();
    FocusScope.of(context).unfocus();
    final done = ref.read(aiChatProvider.notifier).ask(question);
    _toBottom();
    await done;
    _toBottom();
  }

  bool _buying = false;

  Future<void> _buyPack(AiPackOffer offer) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _buying = true);
    try {
      final outcome = await ref
          .read(membershipProvider.notifier)
          .buyAiPack(offer);
      if (outcome != PurchaseOutcome.purchased) {
        if (outcome == PurchaseOutcome.failed) {
          messenger.showSnackBar(SnackBar(content: Text(l10n.aiPackFailed)));
        }
        return;
      }
      final ready = await ref
          .read(aiChatProvider.notifier)
          .refreshAfterPurchase();
      messenger.showSnackBar(
        SnackBar(content: Text(ready ? l10n.aiPackAdded : l10n.aiPackPending)),
      );
    } catch (error, stack) {
      Telemetry.recordError(error, stack, reason: 'ai_pack_purchase');
      messenger.showSnackBar(SnackBar(content: Text(l10n.aiPackFailed)));
    } finally {
      if (mounted) setState(() => _buying = false);
    }
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final chat = ref.watch(aiChatProvider);
    final chart = ref.watch(aiChartContextProvider);

    final hasChart = chart.value != null;
    final allowance = chat.allowance;
    final locked = chat.locked;
    final guide = chat.guide;
    final name = guide.label(l10n);

    return FeatureIntroOnce(
      id: 'ai',
      intro: guidesIntro,
      child: Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            AiGuideAvatar(guide: guide, size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    key: const ValueKey('aiGuideName'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    guide.focus(l10n),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          FeatureIntroButton(intro: guidesIntro(context)),
          IconButton(
            key: const ValueKey('aiChangeGuide'),
            tooltip: l10n.aiChangeGuide,
            onPressed: chat.sending ? null : _changeGuide,
            icon: const Icon(Icons.swap_horiz_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          if (allowance != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppColors.surface,
              child: Text(
                [
                  allowance.premium
                      ? l10n.aiPremiumUnlimited
                      : allowance.freeRemaining > 0
                      ? l10n.aiFreeToday
                      : l10n.aiFreeUsed,
                  if (!allowance.premium && allowance.packRemaining > 0)
                    l10n.aiPackRemaining(allowance.packRemaining),
                ].join(' · '),
                key: const ValueKey('aiAllowance'),
                style: theme.textTheme.bodySmall,
              ),
            ),
          Expanded(
            child: chart.isLoading && !chart.hasValue
                ? const Center(child: CircularProgressIndicator())
                : !hasChart
                ? _NeedProfile(onCreate: () => context.push('/birth-profile'))
                : ListView(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    children: [
                      if (chat.messages.isEmpty) ...[
                        Text(
                          guide.about(l10n),
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final suggestion in guide.suggestions(l10n))
                              ActionChip(
                                label: Text(suggestion),
                                onPressed: locked || chat.sending
                                    ? null
                                    : () => _send(suggestion),
                              ),
                          ],
                        ),
                      ],
                      for (final m in chat.messages) _Bubble(message: m),
                      if (chat.sending)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                l10n.aiGuideThinking(name),
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      if (chat.lastNotCounted)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            l10n.aiNotCounted,
                            key: const ValueKey('aiNotCounted'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      if (chat.problem == AiProblem.unavailable)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            l10n.aiUnavailable,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      if (chat.limitReached && (allowance?.premium ?? false))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(l10n.aiDailyLimit),
                        ),
                      if (locked) ...[
                        const SizedBox(height: 12),
                        Text(
                          l10n.aiOutOfFreeTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.aiOutOfFreeBody,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (ref.watch(aiPackOfferProvider).value
                            case final offer?)
                          Card(
                            key: const ValueKey('aiPack'),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.aiPackTitle,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.aiPackSubtitle,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 12),
                                  FilledButton(
                                    key: const ValueKey('aiPackBuy'),
                                    onPressed: _buying
                                        ? null
                                        : () => _buyPack(offer),
                                    child: Text(
                                      l10n.aiPackBuy(
                                        aiPackSize,
                                        offer.priceLabel,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 12),
                        const PremiumLockedCard(
                          feature: PremiumFeature.aiAstrologer,
                        ),
                      ],
                      const SizedBox(height: 12),
                      Text(
                        l10n.aiDisclaimer,
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
          ),
          if (hasChart && chat.messages.isNotEmpty && !chat.sending)
            // Follow-ups on the last answer are free; or start afresh.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: chat.canFollowUp
                        ? Text(
                            l10n.aiFollowUpsLeft('${chat.followUpsLeft}'),
                            key: const ValueKey('aiFollowUps'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  TextButton.icon(
                    key: const ValueKey('aiNewQuestion'),
                    onPressed: () =>
                        ref.read(aiChatProvider.notifier).newQuestion(),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(l10n.aiNewQuestion),
                  ),
                ],
              ),
            ),
          if (hasChart)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const ValueKey('aiInput'),
                        controller: _input,
                        enabled: !locked && !chat.sending,
                        minLines: 1,
                        maxLines: 4,
                        maxLength: 500,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(
                          hintText: l10n.aiAskGuide(name),
                          counterText: '',
                          isDense: true,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('aiSend'),
                      onPressed: locked || chat.sending ? null : _send,
                      icon: const Icon(Icons.send_rounded),
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final AiMessage message;

  const _Bubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final user = message.fromUser;
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
        ),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: user
              ? AppColors.primary.withValues(alpha: 0.18)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: user ? AppColors.primary : AppColors.outline,
            width: 0.8,
          ),
        ),
        // The astrologer's answers use light formatting (bold, bullets);
        // the user's own words are shown as typed.
        child: SelectableText.rich(
          user
              ? TextSpan(text: message.text)
              : TextSpan(children: answerSpans(message.text)),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.45),
        ),
      ),
    );
  }
}

class _NeedProfile extends StatelessWidget {
  final VoidCallback onCreate;

  const _NeedProfile({required this.onCreate});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.aiNeedProfile, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onCreate,
              child: Text(l10n.createBirthProfile),
            ),
          ],
        ),
      ),
    );
  }
}

/// The light formatting AI answers use, as text styles: **bold** becomes
/// bold, "- " and "* " list lines get a bullet, "# " heading marks are
/// dropped (the heading is kept, in bold). Anything else stays as written.
List<TextSpan> answerSpans(String text) {
  final spans = <TextSpan>[];
  final lines = text.replaceAll('\r\n', '\n').split('\n');
  for (final (i, raw) in lines.indexed) {
    var line = raw;
    var heading = false;
    final hashes = RegExp(r'^\s{0,3}#{1,6}\s+').firstMatch(line);
    if (hashes != null) {
      line = line.substring(hashes.end);
      heading = true;
    }
    final bullet = RegExp(r'^(\s*)[-*•]\s+').firstMatch(line);
    if (bullet != null) {
      line = '${bullet.group(1)}•  ${line.substring(bullet.end)}';
    }
    // Split on ** pairs; odd pieces are bold. A lone ** stays as text.
    final parts = line.split('**');
    final paired = parts.length.isOdd;
    for (final (j, part) in parts.indexed) {
      if (part.isEmpty) continue;
      final bold = heading || (paired && j.isOdd);
      final text = !paired && j > 0 ? '**$part' : part;
      spans.add(
        TextSpan(
          text: text,
          style: bold ? const TextStyle(fontWeight: FontWeight.w700) : null,
        ),
      );
    }
    if (i < lines.length - 1) spans.add(const TextSpan(text: '\n'));
  }
  return spans;
}
