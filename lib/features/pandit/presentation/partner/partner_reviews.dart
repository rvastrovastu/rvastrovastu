import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/pandit_repository.dart';
import '../../domain/pandit.dart';
import '../pandit_providers.dart';
import '../widgets/pandit_widgets.dart';
import '../widgets/review_widgets.dart';

/// The pandit's rating and every review, with a public reply to each.
/// Reviews an admin hid are marked; they don't count toward the rating.
class PartnerReviewsTab extends ConsumerWidget {
  final PanditProfile profile;

  const PartnerReviewsTab({super.key, required this.profile});

  Future<void> _reply(
    BuildContext context,
    WidgetRef ref,
    PanditReview review,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final reply = await showTextPrompt(
      context,
      title: review.reply == null ? l10n.partnerReply : l10n.partnerEditReply,
      cancelLabel: l10n.panditLater,
      okLabel: l10n.panditSend,
      hint: l10n.partnerReplyHint,
      initial: review.reply,
      fieldKey: const ValueKey('partnerReplyText'),
      okKey: const ValueKey('partnerReplySend'),
    );
    if (reply == null || review.id == null) return;
    try {
      await ref.read(panditRepositoryProvider).replyToReview(review.id!, reply);
    } on PanditRefused catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(refusalText(l10n, e.code))),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditActionFailed)));
    }
    ref.invalidate(partnerReviewsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final async = ref.watch(partnerReviewsProvider);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(partnerReviewsProvider.future),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ListView(
          children: [
            PanditMessage(
              icon: Icons.cloud_off_rounded,
              text: l10n.panditActionFailed,
            ),
          ],
        ),
        data: (reviews) {
          final shown = [
            for (final r in reviews)
              if (!r.hidden) r,
          ];
          return ListView(
            key: const ValueKey('partnerReviews'),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              RatingSummaryHeader(
                summary: RatingSummary(
                  average: shown.isEmpty
                      ? null
                      : shown.fold<int>(0, (a, r) => a + r.rating) /
                            shown.length,
                  count: shown.length,
                ),
                reviews: shown,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.reviewHowRated,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const Divider(height: 24),
              if (reviews.isEmpty) Text(l10n.partnerReviewsEmpty),
              for (final r in reviews) ...[
                Opacity(
                  opacity: r.hidden ? 0.55 : 1,
                  child: ReviewTile(review: r, replierName: profile.name),
                ),
                if (r.hidden)
                  Text(
                    l10n.partnerReviewHidden,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.accent,
                    ),
                  ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    key: ValueKey('partnerReply_${r.id}'),
                    onPressed: () => _reply(context, ref, r),
                    icon: const Icon(Icons.reply_rounded, size: 18),
                    label: Text(
                      r.reply == null
                          ? l10n.partnerReply
                          : l10n.partnerEditReply,
                    ),
                  ),
                ),
                const Divider(height: 1),
              ],
            ],
          );
        },
      ),
    );
  }
}
