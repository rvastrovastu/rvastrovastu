import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/pandit.dart';

/// The pandits' own sign-in: an existing account, or a new one that goes
/// straight on to registration.
class PartnerSignIn extends StatelessWidget {
  const PartnerSignIn({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
      children: [
        const CircleAvatar(
          radius: 34,
          backgroundColor: AppColors.surfaceLight,
          child: Icon(
            Icons.temple_hindu_outlined,
            size: 34,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.partnerSignInTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          l10n.partnerSignInPrompt,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 28),
        FilledButton(
          key: const ValueKey('partnerSignIn'),
          onPressed: () => context.push('/account?next=/partner'),
          child: Text(l10n.partnerSignInButton),
        ),
        const SizedBox(height: 28),
        const Divider(),
        const SizedBox(height: 12),
        Text(
          l10n.partnerNewHere,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          key: const ValueKey('partnerRegister'),
          onPressed: () =>
              context.push('/account?mode=create&next=/partner/join'),
          child: Text(l10n.partnerRegister),
        ),
      ],
    );
  }
}

/// Where an application stands, step by step.
class ApplicationTracker extends StatelessWidget {
  final PanditProfile profile;

  const ApplicationTracker({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = profile;
    final steps = <(bool?, String, String)>[
      (true, l10n.trackReceived, l10n.trackReceivedNote),
      switch (p.idStatus) {
        IdStatus.verified => (true, l10n.trackIdentity, l10n.trackIdentityDone),
        IdStatus.review => (null, l10n.trackIdentity, l10n.trackIdentityReview),
        IdStatus.requiresInput => (
          false,
          l10n.trackIdentity,
          l10n.trackIdentityRetry,
        ),
        _ => (null, l10n.trackIdentity, l10n.trackIdentityChecking),
      },
      switch (p.addressStatus) {
        AddressStatus.idMatch => (
          true,
          l10n.trackAddress,
          l10n.trackAddressMatched,
        ),
        AddressStatus.verified => (
          true,
          l10n.trackAddress,
          l10n.trackAddressVerified,
        ),
        AddressStatus.rejected => (
          false,
          l10n.trackAddress,
          l10n.trackAddressRejected,
        ),
        _ => (null, l10n.trackAddress, l10n.trackAddressReview),
      },
      (
        p.refereesChecked ? true : null,
        l10n.trackReferences,
        l10n.trackReferencesNote,
      ),
      (
        p.payoutsEnabled ? true : false,
        l10n.partnerStepPayouts,
        p.payoutsEnabled ? l10n.trackPayoutsDone : l10n.trackPayoutsTodo,
      ),
      (
        p.status == PanditStatus.approved ? true : null,
        l10n.trackApproved,
        l10n.trackApprovedNote,
      ),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.trackTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final (done, title, note) in steps)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      done == true
                          ? Icons.check_circle_rounded
                          : done == false
                          ? Icons.error_outline_rounded
                          : Icons.schedule_rounded,
                      size: 22,
                      color: done == true
                          ? AppColors.success
                          : done == false
                          ? AppColors.warning
                          : AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: theme.textTheme.titleSmall),
                          Text(
                            note,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            if (p.idStatus == IdStatus.requiresInput ||
                p.addressStatus == AddressStatus.rejected)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => context.push('/partner/join'),
                  child: Text(l10n.trackFix),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
