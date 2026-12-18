import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/pandit.dart';
import '../pandit_providers.dart';
import '../widgets/pandit_widgets.dart';
import '../widgets/review_widgets.dart';

final adminReviewsProvider = FutureProvider.autoDispose<List<AdminReview>>(
  (ref) => ref.watch(panditRepositoryProvider).adminReviews(),
  retry: panditRetry,
);

/// Every review, newest first. The admin can hide one (abuse, personal
/// details, not about the service; it stops counting toward the rating)
/// or show it again, and answer consultation reviews as RV Astro Vastu.
class AdminReviewsTab extends ConsumerWidget {
  const AdminReviewsTab({super.key});

  Future<String?> _ask(
    BuildContext context, {
    required String title,
    String? hint,
    String? initial,
  }) => showTextPrompt(
    context,
    title: title,
    cancelLabel: context.l10n.panditKeep,
    okLabel: context.l10n.partnerConfirm,
    hint: hint,
    initial: initial,
    fieldKey: const ValueKey('adminReviewText'),
    okKey: const ValueKey('adminReviewOk'),
  );

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() body,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await body();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditActionFailed)));
    }
    ref.invalidate(adminReviewsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final repo = ref.read(panditRepositoryProvider);
    final async = ref.watch(adminReviewsProvider);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(adminReviewsProvider.future),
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
        data: (reviews) => ListView(
          key: const ValueKey('adminReviews'),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            if (reviews.isEmpty) Text(l10n.reviewNone),
            for (final r in reviews)
              Card(
                key: ValueKey('adminReview_${r.id}'),
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 8, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StarRow(rating: r.rating),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              [
                                r.subject ?? '—',
                                ?r.reviewerName,
                                DateFormat.yMMMd(
                                  l10n.localeName,
                                ).format(r.createdAt.toLocal()),
                              ].join(' · '),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (r.comment != null && r.comment!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(r.comment!),
                        ),
                      if (r.reply != null && r.reply!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '↳ ${r.reply!}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      if (r.hidden)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            [l10n.adminHiddenLabel, ?r.hiddenReason].join(': '),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      Wrap(
                        alignment: WrapAlignment.end,
                        children: [
                          if (r.kind == ReviewKind.consultation)
                            TextButton(
                              onPressed: () async {
                                final reply = await _ask(
                                  context,
                                  title: l10n.adminReplyHouse,
                                  initial: r.reply,
                                );
                                if (reply == null || !context.mounted) return;
                                await _run(
                                  context,
                                  ref,
                                  () => repo.adminReplyHouseReview(r.id, reply),
                                );
                              },
                              child: Text(l10n.adminReplyHouse),
                            ),
                          TextButton(
                            key: ValueKey('adminHide_${r.id}'),
                            onPressed: () async {
                              String? reason;
                              if (!r.hidden) {
                                reason = await _ask(
                                  context,
                                  title: l10n.adminHideReview,
                                  hint: l10n.adminHideReason,
                                );
                                if (reason == null) return;
                              }
                              if (!context.mounted) return;
                              await _run(
                                context,
                                ref,
                                () => repo.adminHideReview(
                                  r,
                                  hidden: !r.hidden,
                                  reason: reason,
                                ),
                              );
                            },
                            child: Text(
                              r.hidden
                                  ? l10n.adminShowReview
                                  : l10n.adminHideReview,
                            ),
                          ),
                        ],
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
