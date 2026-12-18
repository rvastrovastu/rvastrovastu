import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/pandit_repository.dart';
import '../../domain/pandit.dart';
import '../pandit_providers.dart';
import '../widgets/pandit_widgets.dart';

/// India: the UPI ID families pay the pandit at after the pooja.
class PartnerUpiCard extends ConsumerStatefulWidget {
  final PanditProfile profile;

  /// Called after a successful save (the join wizard moves on).
  final VoidCallback? onSaved;

  const PartnerUpiCard({super.key, required this.profile, this.onSaved});

  @override
  ConsumerState<PartnerUpiCard> createState() => _PartnerUpiCardState();
}

class _PartnerUpiCardState extends ConsumerState<PartnerUpiCard> {
  late final _upi = TextEditingController(text: widget.profile.upiId ?? '');
  bool _saving = false;

  @override
  void dispose() {
    _upi.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final upi = _upi.text.trim();
    if (!isUpiId(upi)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.partnerUpiInvalid)));
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(panditRepositoryProvider).updateFields(
        widget.profile.id!,
        {'upi_id': upi},
      );
      ref.invalidate(myPanditProfileProvider);
      messenger.showSnackBar(SnackBar(content: Text(l10n.partnerSaved)));
      widget.onSaved?.call();
    } catch (error) {
      debugPrint('[PARTNER] upi: $error');
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditActionFailed)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final rules = ref.watch(panditRulesProvider).value ?? const PanditRules();
    final saved = widget.profile.upiId != null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.qr_code_2_rounded,
                  color: saved ? AppColors.success : AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.partnerUpiTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(l10n.partnerUpiNote(rules.commissionPct.round())),
            const SizedBox(height: 8),
            TextField(
              key: const ValueKey('partnerUpi'),
              controller: _upi,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l10n.partnerUpiLabel,
                hintText: 'name@okicici',
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                key: const ValueKey('partnerSaveUpi'),
                onPressed: _saving ? null : _save,
                child: Text(l10n.partnerSave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// India: the commission due on poojas the family paid directly, how to
/// pay it by UPI, and the payments reported so far.
class PartnerCommissionCard extends ConsumerStatefulWidget {
  final PanditProfile profile;

  const PartnerCommissionCard({super.key, required this.profile});

  @override
  ConsumerState<PartnerCommissionCard> createState() =>
      _PartnerCommissionCardState();
}

class _PartnerCommissionCardState extends ConsumerState<PartnerCommissionCard> {
  final _utr = TextEditingController();
  final _amount = TextEditingController();
  bool _sending = false;
  bool _showForm = false;

  @override
  void dispose() {
    _utr.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _payNow(PanditCommission c) async {
    final l10n = context.l10n;
    final link = c.upiLink(c.dueCents, note: l10n.partnerCommissionUpiNote);
    setState(() {
      _showForm = true;
      if (_amount.text.isEmpty) {
        _amount.text = (c.dueCents / 100).toStringAsFixed(
          c.dueCents % 100 == 0 ? 0 : 2,
        );
      }
    });
    if (link == null) return;
    final opened = await launchUrl(
      link,
      mode: LaunchMode.externalApplication,
    ).catchError((_) => false);
    if (!opened && c.payToUpi != null) {
      await Clipboard.setData(ClipboardData(text: c.payToUpi!));
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.panditUpiCopied)));
      }
    }
  }

  Future<void> _report() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final rupees = double.tryParse(_amount.text.trim().replaceAll(',', ''));
    final utr = _utr.text.replaceAll(' ', '').trim();
    if (rupees == null || rupees < 1) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.partnerAmountInvalid)),
      );
      return;
    }
    if (!isUtr(utr)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.partnerUtrInvalid)));
      return;
    }
    setState(() => _sending = true);
    try {
      await ref
          .read(panditRepositoryProvider)
          .reportCommissionPayment((rupees * 100).round(), utr);
      _utr.clear();
      _amount.clear();
      setState(() => _showForm = false);
      ref.invalidate(myCommissionProvider);
      ref.invalidate(myCommissionPaymentsProvider(widget.profile.id!));
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.partnerPaymentReported)),
      );
    } on PanditRefused catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(refusalText(l10n, e.code))),
      );
    } catch (error) {
      debugPrint('[PARTNER] commission: $error');
      messenger.showSnackBar(SnackBar(content: Text(l10n.panditActionFailed)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final c = ref.watch(myCommissionProvider).value;
    final payments =
        ref.watch(myCommissionPaymentsProvider(widget.profile.id!)).value ??
        const <CommissionPayment>[];
    if (c == null) return const SizedBox.shrink();
    final due = c.dueCents > 0;
    final payBy = c.payBy;

    return Card(
      key: const ValueKey('partnerCommission'),
      color: c.blocked ? AppColors.warning.withValues(alpha: 0.12) : null,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.receipt_long_rounded,
                  color: c.blocked
                      ? AppColors.warning
                      : due
                      ? AppColors.primary
                      : AppColors.success,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.partnerCommissionTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  formatInr(c.dueCents),
                  key: const ValueKey('partnerCommissionDue'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: due ? AppColors.primary : AppColors.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l10n.partnerCommissionHow(
                c.commissionPct.round(),
                formatInr(c.limitCents),
                c.dueDays,
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (!due && c.pendingCents == 0) ...[
              const SizedBox(height: 6),
              Text(l10n.partnerCommissionNothing),
            ],
            if (c.pendingCents > 0) ...[
              const SizedBox(height: 6),
              Text(
                l10n.partnerCommissionPending(formatInr(c.pendingCents)),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.accent,
                ),
              ),
            ],
            if (c.blocked) ...[
              const SizedBox(height: 6),
              Text(
                l10n.partnerCommissionBlocked,
                key: const ValueKey('partnerCommissionBlocked'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.warning,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ] else if (due && payBy != null) ...[
              const SizedBox(height: 6),
              Text(
                l10n.partnerCommissionPayBy(
                  DateFormat.MMMd(l10n.localeName).format(payBy),
                ),
              ),
            ],
            if (due) ...[
              const SizedBox(height: 10),
              if (c.payToUpi != null)
                Text(
                  l10n.partnerCommissionPayTo(c.payToUpi!),
                  style: theme.textTheme.bodySmall,
                ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  FilledButton.icon(
                    key: const ValueKey('partnerPayCommission'),
                    onPressed: () => _payNow(c),
                    icon: const Icon(Icons.currency_rupee_rounded),
                    label: Text(l10n.partnerCommissionPayNow),
                  ),
                  OutlinedButton(
                    key: const ValueKey('partnerReportPaid'),
                    onPressed: () => setState(() => _showForm = !_showForm),
                    child: Text(l10n.partnerReportPayment),
                  ),
                ],
              ),
            ],
            if (_showForm) ...[
              const SizedBox(height: 10),
              Text(l10n.partnerUtrHelp, style: theme.textTheme.bodySmall),
              const SizedBox(height: 6),
              TextField(
                key: const ValueKey('partnerPaidAmount'),
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.partnerAmountLabel,
                  prefixText: '₹ ',
                ),
              ),
              TextField(
                key: const ValueKey('partnerUtr'),
                controller: _utr,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(labelText: l10n.partnerUtrLabel),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  key: const ValueKey('partnerSendUtr'),
                  onPressed: _sending ? null : _report,
                  child: Text(l10n.partnerSendUtr),
                ),
              ),
            ],
            if (payments.isNotEmpty) ...[
              const Divider(height: 24),
              for (final p in payments.take(5))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${DateFormat.MMMd(l10n.localeName).format(p.createdAt.toLocal())} · '
                          '${formatInr(p.amountCents)} · ${p.utr}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      Text(
                        l10n.partnerPaymentStatus(p.status),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: switch (p.status) {
                            'confirmed' => AppColors.success,
                            'rejected' => AppColors.warning,
                            _ => AppColors.accent,
                          },
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
