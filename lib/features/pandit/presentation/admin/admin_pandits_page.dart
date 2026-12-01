import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/pandit_repository.dart';
import '../../domain/pandit.dart';
import '../pandit_providers.dart';
import '../widgets/pandit_widgets.dart';

final _adminPanditsProvider = FutureProvider.autoDispose<List<PanditProfile>>(
  (ref) => ref.watch(panditRepositoryProvider).adminPandits(),
  retry: panditRetry,
);

final _adminIssuesProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>(
      (ref) => ref.watch(panditRepositoryProvider).adminIssues(),
      retry: panditRetry,
    );

/// For the app owner (listed in `app_admins`): approve or suspend pandits
/// and settle reported problems with a refund.
class AdminPanditsPage extends ConsumerWidget {
  const AdminPanditsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isAdmin = ref.watch(isAppAdminProvider);
    if (isAdmin.value != true) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.adminTitle)),
        body: isAdmin.isLoading
            ? const Center(child: CircularProgressIndicator())
            : PanditMessage(
                icon: Icons.lock_outline_rounded,
                text: l10n.adminOnly,
              ),
      );
    }
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.adminTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.adminPandits),
              Tab(text: l10n.adminIssues),
            ],
          ),
        ),
        body: const TabBarView(children: [_PanditsTab(), _IssuesTab()]),
      ),
    );
  }
}

class _PanditsTab extends ConsumerWidget {
  const _PanditsTab();

  Future<void> _set(
    BuildContext context,
    WidgetRef ref,
    PanditProfile p,
    PanditStatus s,
  ) async {
    String? note;
    if (s == PanditStatus.suspended) {
      final controller = TextEditingController();
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.l10n.adminSuspend),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: context.l10n.partnerReasonHint,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.panditKeep),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.partnerConfirm),
            ),
          ],
        ),
      );
      note = controller.text.trim();
      controller.dispose();
      if (ok != true) return;
    }
    try {
      await ref
          .read(panditRepositoryProvider)
          .setPanditStatus(p.id!, s, note: note);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.panditActionFailed)),
        );
      }
    }
    ref.invalidate(_adminPanditsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final async = ref.watch(_adminPanditsProvider);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(_adminPanditsProvider.future),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ListView(
          children: [
            PanditMessage(
              icon: Icons.cloud_off_rounded,
              text: error is PanditNotSetUp
                  ? l10n.panditNotSetUp
                  : l10n.panditLoadFailed,
            ),
          ],
        ),
        data: (pandits) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
          children: [
            if (pandits.isEmpty)
              PanditMessage(
                icon: Icons.people_outline,
                text: l10n.adminNoPandits,
              ),
            for (final p in pandits)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              p.name,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          Text(
                            switch (p.status) {
                              PanditStatus.pending => l10n.adminPending,
                              PanditStatus.approved => l10n.adminApproved,
                              PanditStatus.suspended => l10n.adminSuspended,
                            },
                            style: TextStyle(
                              color: switch (p.status) {
                                PanditStatus.pending => AppColors.warning,
                                PanditStatus.approved => AppColors.success,
                                PanditStatus.suspended => AppColors.error,
                              },
                            ),
                          ),
                        ],
                      ),
                      Text('${p.phone} · ${p.email ?? ''}'),
                      Text(
                        [
                          'ZIP ${p.zip} (${p.radiusMiles} mi)',
                          if (p.yearsExperience != null)
                            l10n.panditYears(p.yearsExperience!),
                          p.languages
                              .map((c) => panditLanguages[c] ?? c)
                              .join(', '),
                        ].join(' · '),
                        style: theme.textTheme.bodySmall,
                      ),
                      if (p.bio != null)
                        Text(p.bio!, style: theme.textTheme.bodySmall),
                      Text(
                        p.payoutsEnabled
                            ? l10n.adminPayoutsReady
                            : l10n.adminPayoutsNotReady,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: p.payoutsEnabled
                              ? AppColors.success
                              : AppColors.textMuted,
                        ),
                      ),
                      RatingLabel(rating: p.rating, count: p.ratingCount),
                      _Verification(profile: p),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (p.status != PanditStatus.approved)
                            FilledButton(
                              key: ValueKey('approve_${p.id}'),
                              onPressed: p.isSubmitted && p.isVerified
                                  ? () => _set(
                                      context,
                                      ref,
                                      p,
                                      PanditStatus.approved,
                                    )
                                  : null,
                              child: Text(l10n.adminApprove),
                            ),
                          if (p.status != PanditStatus.suspended)
                            OutlinedButton(
                              onPressed: () =>
                                  _set(context, ref, p, PanditStatus.suspended),
                              child: Text(l10n.adminSuspend),
                            ),
                          IconButton(
                            tooltip: l10n.panditCall,
                            onPressed: () =>
                                launchUrl(Uri(scheme: 'tel', path: p.phone)),
                            icon: const Icon(Icons.call_rounded),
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

class _IssuesTab extends ConsumerWidget {
  const _IssuesTab();

  Future<void> _refund(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> row,
  ) async {
    final l10n = context.l10n;
    final left =
        (row['price_cents'] as num).toInt() -
        (row['refunded_cents'] as num).toInt();
    final amount = TextEditingController(text: (left / 100).toStringAsFixed(2));
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.adminRefund),
        content: TextField(
          controller: amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            prefixText: '\$ ',
            helperText: l10n.adminRefundMax(formatUsd(left)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.panditKeep),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.adminRefund),
          ),
        ],
      ),
    );
    final cents = ((double.tryParse(amount.text.trim()) ?? 0) * 100).round();
    amount.dispose();
    if (ok != true || cents <= 0) return;
    try {
      await ref
          .read(panditRepositoryProvider)
          .act(row['id'] as String, 'refund', amountCents: cents);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.panditActionFailed)));
      }
    }
    ref.invalidate(_adminIssuesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final async = ref.watch(_adminIssuesProvider);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(_adminIssuesProvider.future),
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ListView(
          children: [
            PanditMessage(
              icon: Icons.cloud_off_rounded,
              text: l10n.panditLoadFailed,
            ),
          ],
        ),
        data: (rows) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
          children: [
            if (rows.isEmpty)
              PanditMessage(
                icon: Icons.verified_outlined,
                text: l10n.adminNoIssues,
              ),
            for (final row in rows)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${poojaLabel(l10n, Pooja.byName(row['pooja'] as String?))} · ${row['pandit_name']}',
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        '${row['name']} · ${row['phone']} · ${row['email'] ?? ''}',
                        style: theme.textTheme.bodySmall,
                      ),
                      Text(
                        '${row['status']} · ${formatUsd((row['price_cents'] as num).toInt())}'
                        '${(row['refunded_cents'] as num) > 0 ? ' · ${l10n.adminRefunded(formatUsd((row['refunded_cents'] as num).toInt()))}' : ''}',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      Text('“${row['issue']}”'),
                      const SizedBox(height: 8),
                      if (row['issue_status'] == 'open')
                        Wrap(
                          spacing: 8,
                          children: [
                            if (row['captured'] == true)
                              FilledButton(
                                onPressed: () => _refund(context, ref, row),
                                child: Text(l10n.adminRefund),
                              ),
                            OutlinedButton(
                              onPressed: () async {
                                await ref
                                    .read(panditRepositoryProvider)
                                    .act(row['id'] as String, 'resolve');
                                ref.invalidate(_adminIssuesProvider);
                              },
                              child: Text(l10n.adminResolve),
                            ),
                          ],
                        )
                      else
                        Text(
                          l10n.panditIssueResolved,
                          style: const TextStyle(color: AppColors.success),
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

/// What the admin checks before approving: the application, the ID,
/// the address and the references.
class _Verification extends ConsumerWidget {
  final PanditProfile profile;

  const _Verification({required this.profile});

  Future<void> _review(
    BuildContext context,
    WidgetRef ref, {
    AddressStatus? address,
    bool? referees,
    IdStatus? identity,
    bool askNote = false,
  }) async {
    final l10n = context.l10n;
    String? note;
    if (askNote) {
      final controller = TextEditingController();
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.adminRejectTitle),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(hintText: l10n.adminRejectHint),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.panditKeep),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.partnerConfirm),
            ),
          ],
        ),
      );
      note = controller.text.trim();
      controller.dispose();
      if (ok != true) return;
    }
    try {
      await ref
          .read(panditRepositoryProvider)
          .adminReview(
            profile.id!,
            address: address,
            refereesChecked: referees,
            identity: identity,
            note: note,
          );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.panditActionFailed)));
      }
    }
    ref.invalidate(_adminPanditsProvider);
  }

  Future<void> _open(WidgetRef ref, String path) async {
    final url = await ref.read(panditRepositoryProvider).documentLink(path);
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final small = Theme.of(context).textTheme.bodySmall;
    final p = profile;
    Widget row(bool? ok, String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            ok == true
                ? Icons.check_circle_rounded
                : ok == false
                ? Icons.cancel_rounded
                : Icons.schedule_rounded,
            size: 18,
            color: ok == true
                ? AppColors.success
                : ok == false
                ? AppColors.error
                : AppColors.warning,
          ),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: small)),
        ],
      ),
    );
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row(
            p.isSubmitted ? true : null,
            p.isSubmitted ? l10n.adminSubmitted : l10n.adminNotSubmitted,
          ),
          if (p.legalName != null)
            Text(
              [
                p.legalName!,
                if (p.dateOfBirth != null)
                  DateFormat.yMMMd(l10n.localeName).format(p.dateOfBirth!),
                [p.street, p.city, p.state].whereType<String>().join(', '),
              ].join(' · '),
              style: small,
            ),
          if (p.training != null || p.currentWork != null)
            Text(
              [
                ?p.training,
                ?p.institution,
                ?p.qualification,
                ?p.currentWork,
                ?p.templeName,
                if (p.templeSince != null) '${p.templeSince}',
              ].join(' · '),
              style: small,
            ),
          const Divider(height: 16),
          row(
            p.idStatus == IdStatus.verified
                ? true
                : p.idStatus == IdStatus.requiresInput
                ? false
                : null,
            l10n.adminIdentity(
              p.idStatus.db,
              p.idVerifiedName ?? '—',
              p.idNote ?? '',
            ),
          ),
          if (p.idStatus == IdStatus.review)
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () =>
                      _review(context, ref, identity: IdStatus.verified),
                  child: Text(l10n.adminAcceptId),
                ),
                TextButton(
                  onPressed: () => _review(
                    context,
                    ref,
                    identity: IdStatus.requiresInput,
                    askNote: true,
                  ),
                  child: Text(l10n.adminRejectId),
                ),
              ],
            ),
          row(
            p.addressStatus.isVerified
                ? true
                : p.addressStatus == AddressStatus.rejected
                ? false
                : null,
            l10n.adminAddress(p.addressStatus.db),
          ),
          if (p.addressDocPath != null)
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: () => _open(ref, p.addressDocPath!),
                  icon: const Icon(Icons.description_outlined, size: 18),
                  label: Text(l10n.adminViewDocument),
                ),
                if (p.addressStatus == AddressStatus.submitted) ...[
                  OutlinedButton(
                    key: ValueKey('addressOk_${p.id}'),
                    onPressed: () =>
                        _review(context, ref, address: AddressStatus.verified),
                    child: Text(l10n.adminAddressOk),
                  ),
                  TextButton(
                    onPressed: () => _review(
                      context,
                      ref,
                      address: AddressStatus.rejected,
                      askNote: true,
                    ),
                    child: Text(l10n.adminAddressReject),
                  ),
                ],
              ],
            ),
          row(p.refereesChecked ? true : null, l10n.adminReferences),
          for (final r in p.referees)
            Padding(
              padding: const EdgeInsets.only(left: 24),
              child: InkWell(
                onTap: () => launchUrl(Uri(scheme: 'tel', path: r.phone)),
                child: Text(
                  [
                    r.name,
                    r.phone,
                    if (r.relation.isNotEmpty) r.relation,
                  ].join(' · '),
                  style: small?.copyWith(color: AppColors.primary),
                ),
              ),
            ),
          if (!p.refereesChecked && p.referees.isNotEmpty)
            TextButton(
              onPressed: () => _review(context, ref, referees: true),
              child: Text(l10n.adminReferencesChecked),
            ),
          for (final cert in p.certificatePaths)
            TextButton.icon(
              onPressed: () => _open(ref, cert),
              icon: const Icon(Icons.workspace_premium_outlined, size: 18),
              label: Text(l10n.adminCertificate),
            ),
        ],
      ),
    );
  }
}
