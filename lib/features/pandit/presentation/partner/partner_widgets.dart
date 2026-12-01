import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/auth_errors.dart';
import '../../../auth/domain/password_rule.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../../membership/domain/legal_links.dart';
import '../../data/partner_signup_flag.dart';
import '../../domain/pandit.dart';
import '../pandit_providers.dart';

/// The pandits' own sign-in, on the same accounts as the rest of the app:
/// sign in, or create an account that goes straight on to registration.
/// No membership or family details here.
class PartnerSignIn extends ConsumerStatefulWidget {
  /// Where to go after signing in (default: the partner portal).
  final String? next;

  /// Open on "Create account".
  final bool create;

  const PartnerSignIn({super.key, this.next, this.create = false});

  @override
  ConsumerState<PartnerSignIn> createState() => _PartnerSignInState();
}

class _PartnerSignInState extends ConsumerState<PartnerSignIn> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late bool _creating = widget.create;
  bool _busy = false;
  bool _awaitingConfirmation = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String get _after => _creating ? '/partner/join' : widget.next ?? '/partner';

  void _signedIn() {
    ref.invalidate(myPanditProfileProvider);
    unawaited(ref.read(birthProfileRepositoryProvider).syncWithAccount());
    GoRouter.maybeOf(context)?.go(_after);
  }

  Future<void> _guard(Future<void> Function() action) async {
    if (_busy) return;
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (error) {
      debugPrint('[PARTNER LOGIN] $error');
      if (mounted) {
        setState(
          () =>
              _error = explainAuthError(l10n, error, l10n.accountErrorGeneric),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final email = _email.text.trim();
    final password = _password.text;
    if (!emailPattern.hasMatch(email) || password.isEmpty) {
      setState(() => _error = l10n.accountInvalidEmail);
      return;
    }
    if (_creating && !isStrongPassword(password)) {
      setState(() => _error = l10n.authPasswordRule);
      return;
    }
    await _guard(() async {
      final auth = ref.read(authServiceProvider);
      if (_creating) {
        await PartnerSignupFlag.set();
        await auth.signUpWithPassword(email, password, _name.text);
      } else {
        await auth.signInWithPassword(email, password);
      }
      if (!mounted) return;
      _password.clear();
      if (!ref.read(authServiceProvider).isSignedInAccount) {
        // Email confirmation is on: the link signs them in.
        _awaitingConfirmation = true;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.authCheckEmailToConfirm)));
        return;
      }
      _signedIn();
    });
  }

  Future<void> _forgotPassword() async {
    final l10n = context.l10n;
    final email = _email.text.trim();
    if (!emailPattern.hasMatch(email)) {
      setState(() => _error = l10n.accountInvalidEmail);
      return;
    }
    await _guard(() async {
      await ref.read(authServiceProvider).sendPasswordReset(email);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.authResetLinkSent)));
    });
  }

  Future<void> _useAnotherAccount() => _guard(() async {
    await ref.read(authServiceProvider).signOutToGuest();
    ref
      ..invalidate(birthProfilesProvider)
      ..invalidate(birthProfileProvider)
      ..invalidate(myPanditProfileProvider);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    ref.watch(authUserIdProvider);
    ref.listen(authUserIdProvider, (_, _) {
      if (!_awaitingConfirmation) return;
      if (!ref.read(authServiceProvider).isSignedInAccount) return;
      _awaitingConfirmation = false;
      _signedIn();
    });
    final auth = ref.watch(authServiceProvider);
    final signedIn = auth.isSignedInAccount;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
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
        const SizedBox(height: 4),
        Text(
          l10n.partnerLoginTagline,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),
        if (!auth.isAvailable)
          Text(l10n.accountUnavailable, textAlign: TextAlign.center)
        else if (signedIn) ...[
          Text(
            l10n.partnerSignedInAs(auth.email ?? ''),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey('partnerContinue'),
            onPressed: () =>
                GoRouter.maybeOf(context)?.go(widget.next ?? '/partner'),
            child: Text(l10n.partnerContinue),
          ),
          TextButton(
            onPressed: _busy ? null : _useAnotherAccount,
            child: Text(l10n.partnerUseAnotherAccount),
          ),
        ] else ...[
          SegmentedButton<bool>(
            key: const ValueKey('partnerLoginMode'),
            segments: [
              ButtonSegment(value: false, label: Text(l10n.authSignIn)),
              ButtonSegment(value: true, label: Text(l10n.partnerRegister)),
            ],
            selected: {_creating},
            onSelectionChanged: (v) => setState(() {
              _creating = v.first;
              _error = null;
            }),
          ),
          const SizedBox(height: 16),
          if (_creating) ...[
            _note(l10n.partnerNewHere),
            TextField(
              key: const ValueKey('partnerLoginName'),
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l10n.partnerYourName),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            key: const ValueKey('partnerLoginEmail'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l10n.accountEmailLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('partnerLoginPassword'),
            controller: _password,
            obscureText: true,
            autofillHints: [
              _creating ? AutofillHints.newPassword : AutofillHints.password,
            ],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(labelText: l10n.authPassword),
          ),
          if (!_creating)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _busy ? null : _forgotPassword,
                child: Text(l10n.authForgotPassword),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton(
            key: const ValueKey('partnerLoginSubmit'),
            onPressed: _busy ? null : _submit,
            child: Text(
              _creating ? l10n.partnerCreateAndRegister : l10n.authSignIn,
            ),
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 10),
            Text(error, style: const TextStyle(color: AppColors.error)),
          ],
          const SizedBox(height: 12),
          _note(l10n.partnerSameAccount),
        ],
        const SizedBox(height: 16),
        const Divider(),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            TextButton(
              onPressed: () => GoRouter.maybeOf(context)?.go('/home'),
              child: Text(l10n.partnerFamilyApp),
            ),
            TextButton(
              onPressed: () => launchUrl(Uri.parse(LegalLinks.terms)),
              child: Text(l10n.premiumTerms),
            ),
            if (LegalLinks.privacy.isNotEmpty)
              TextButton(
                onPressed: () => launchUrl(Uri.parse(LegalLinks.privacy)),
                child: Text(l10n.premiumPrivacy),
              ),
          ],
        ),
      ],
    );
  }

  Widget _note(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
    ),
  );
}

/// The partner sign-in as its own page: rvastrovastu.com/partner/login.
class PartnerLoginPage extends StatelessWidget {
  final String? next;
  final bool create;

  const PartnerLoginPage({super.key, this.next, this.create = false});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(leading: _leading(context)),
    body: PartnerSignIn(next: next, create: create),
  );

  Widget? _leading(BuildContext context) {
    if (GoRouter.maybeOf(context)?.canPop() ?? Navigator.canPop(context)) {
      return null;
    }
    return IconButton(
      tooltip: context.l10n.home,
      onPressed: () => context.go('/home'),
      icon: const Icon(Icons.home_rounded),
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
