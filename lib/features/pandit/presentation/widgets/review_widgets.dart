import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/config/app_edition.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/pandit.dart';
import 'pandit_widgets.dart' show StarPicker, poojaLabel;

/// "Poor" … "Excellent" for 1–5 stars.
String starsLabel(AppLocalizations l10n, int stars) => switch (stars) {
  1 => l10n.reviewStars1,
  2 => l10n.reviewStars2,
  3 => l10n.reviewStars3,
  4 => l10n.reviewStars4,
  _ => l10n.reviewStars5,
};

/// Asks for 1–5 stars and an optional comment. Starts from the family's
/// earlier review when they are editing it. Null when they close it.
Future<(int, String)?> showReviewDialog(
  BuildContext context, {
  required String title,
  required String hint,
  int? rating,
  String? comment,
}) => showDialog<(int, String)>(
  context: context,
  builder: (context) =>
      _ReviewDialog(title: title, hint: hint, rating: rating, comment: comment),
);

class _ReviewDialog extends StatefulWidget {
  final String title;
  final String hint;
  final int? rating;
  final String? comment;

  const _ReviewDialog({
    required this.title,
    required this.hint,
    this.rating,
    this.comment,
  });

  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  late int _stars = widget.rating ?? 5;
  late final _text = TextEditingController(text: widget.comment ?? '');

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.rating == null ? widget.title : l10n.reviewEditTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StarPicker(
              value: _stars,
              onChanged: (v) => setState(() => _stars = v),
            ),
            Text(
              starsLabel(l10n, _stars),
              key: const ValueKey('reviewStarsLabel'),
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('reviewComment'),
              controller: _text,
              maxLines: 4,
              maxLength: 1000,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: widget.hint),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.panditLater),
        ),
        FilledButton(
          key: const ValueKey('reviewSend'),
          onPressed: () => Navigator.pop(context, (_stars, _text.text.trim())),
          child: Text(l10n.panditSend),
        ),
      ],
    );
  }
}

/// Asks for a line of text (a reply, a reason). Null when closed.
Future<String?> showTextPrompt(
  BuildContext context, {
  required String title,
  required String cancelLabel,
  required String okLabel,
  String? hint,
  String? initial,
  Key? fieldKey,
  Key? okKey,
}) => showDialog<String>(
  context: context,
  builder: (context) => _TextPrompt(
    title: title,
    cancelLabel: cancelLabel,
    okLabel: okLabel,
    hint: hint,
    initial: initial,
    fieldKey: fieldKey,
    okKey: okKey,
  ),
);

class _TextPrompt extends StatefulWidget {
  final String title;
  final String cancelLabel;
  final String okLabel;
  final String? hint;
  final String? initial;
  final Key? fieldKey;
  final Key? okKey;

  const _TextPrompt({
    required this.title,
    required this.cancelLabel,
    required this.okLabel,
    this.hint,
    this.initial,
    this.fieldKey,
    this.okKey,
  });

  @override
  State<_TextPrompt> createState() => _TextPromptState();
}

class _TextPromptState extends State<_TextPrompt> {
  late final _text = TextEditingController(text: widget.initial ?? '');

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      key: widget.fieldKey,
      controller: _text,
      maxLines: 4,
      maxLength: 1000,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(hintText: widget.hint),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(widget.cancelLabel),
      ),
      FilledButton(
        key: widget.okKey,
        onPressed: () => Navigator.pop(context, _text.text.trim()),
        child: Text(widget.okLabel),
      ),
    ],
  );
}

/// Five small stars, filled up to [rating].
class StarRow extends StatelessWidget {
  final num rating;
  final double size;

  const StarRow({super.key, required this.rating, this.size = 16});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 1; i <= 5; i++)
        Icon(
          rating >= i
              ? Icons.star_rounded
              : rating >= i - 0.5
              ? Icons.star_half_rounded
              : Icons.star_outline_rounded,
          size: size,
          color: AppColors.primary,
        ),
    ],
  );
}

/// One review: stars, who and when, the comment and any reply.
class ReviewTile extends StatelessWidget {
  final PanditReview review;

  /// Who answers: the pandit's name or "RV Astro Vastu".
  final String replierName;

  /// Clamp long comments (lists); the full list shows everything.
  final bool short;

  const ReviewTile({
    super.key,
    required this.review,
    required this.replierName,
    this.short = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = l10n.localeName;
    final pooja = Pooja.values.asNameMap()[review.pooja];
    // The App Store pooja app names only the poojas it offers, never a
    // consultation topic (a review from a consultation shows no label).
    final about = AppEdition.pooja
        ? (pooja != null && Pooja.offered.contains(pooja)
              ? poojaLabel(l10n, pooja)
              : null)
        : review.pooja != null
        ? poojaLabel(l10n, pooja)
        : review.topic != null
        ? l10n.consultTopic(review.topic!)
        : null;
    final meta = [
      ?review.reviewerName,
      ?about,
      DateFormat.yMMMd(locale).format(review.createdAt.toLocal()),
      if (review.updatedAt != null) l10n.reviewEdited,
    ].join(' · ');
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: AppColors.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StarRow(rating: review.rating),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  meta,
                  style: muted,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (review.comment != null && review.comment!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              review.comment!,
              maxLines: short ? 4 : null,
              overflow: short ? TextOverflow.ellipsis : null,
            ),
          ],
          if (review.reply != null && review.reply!.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 8, left: 12),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(10),
                border: const Border(
                  left: BorderSide(color: AppColors.primary, width: 3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.reviewReplyFrom(replierName),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    review.reply!,
                    maxLines: short ? 3 : null,
                    overflow: short ? TextOverflow.ellipsis : null,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The big number, stars and count, with a bar per star level when every
/// review is loaded.
class RatingSummaryHeader extends StatelessWidget {
  final RatingSummary summary;
  final List<PanditReview> reviews;

  const RatingSummaryHeader({
    super.key,
    required this.summary,
    required this.reviews,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final avg = summary.average;
    final complete = reviews.length == summary.count && summary.count > 0;
    final counts = List.filled(6, 0);
    for (final r in reviews) {
      counts[r.rating.clamp(1, 5)]++;
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Text(
              avg == null ? '–' : avg.toStringAsFixed(1),
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            StarRow(rating: avg ?? 0),
            const SizedBox(height: 2),
            Text(
              l10n.reviewCount(summary.count),
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        if (complete) ...[
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              children: [
                for (var s = 5; s >= 1; s--)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 14,
                          child: Text('$s', style: theme.textTheme.bodySmall),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: counts[s] / summary.count,
                              minHeight: 6,
                              color: AppColors.primary,
                              backgroundColor: AppColors.surfaceLight,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Every review, newest first, with the rating at the top and a line on
/// how ratings work.
Future<void> showAllReviews(
  BuildContext context, {
  required RatingSummary summary,
  required List<PanditReview> reviews,
  required String replierName,
}) {
  final l10n = context.l10n;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        key: const ValueKey('allReviews'),
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(
            l10n.reviewsTitle,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          RatingSummaryHeader(summary: summary, reviews: reviews),
          const SizedBox(height: 8),
          Text(
            l10n.reviewHowRated,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
          const Divider(height: 24),
          if (reviews.isEmpty) Text(l10n.reviewNone),
          for (final r in reviews) ...[
            ReviewTile(review: r, replierName: replierName),
            const Divider(height: 1),
          ],
        ],
      ),
    ),
  );
}

/// "Your rating ★★★★☆" with the family's comment and an Edit button while
/// the review can still be changed.
class YourReviewLine extends StatelessWidget {
  final MyReview review;
  final VoidCallback? onEdit;

  const YourReviewLine({super.key, required this.review, this.onEdit});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${l10n.reviewYourRating} ',
                      style: theme.textTheme.bodySmall,
                    ),
                    StarRow(rating: review.rating, size: 14),
                  ],
                ),
                if (review.comment != null && review.comment!.isNotEmpty)
                  Text(
                    '“${review.comment!}”',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
          if (review.editable && onEdit != null)
            TextButton(
              key: ValueKey('reviewEdit_${review.id}'),
              onPressed: onEdit,
              child: Text(l10n.reviewEdit),
            ),
        ],
      ),
    );
  }
}
