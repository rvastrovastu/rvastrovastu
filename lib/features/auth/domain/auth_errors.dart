import 'package:flutter/foundation.dart';

import '../../../l10n/app_localizations.dart';

/// A plausible email address.
final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Turns a sign-in error into a plain reason, or [failure] when unknown.
/// Debug builds also show the raw error so problems can be traced.
String explainAuthError(AppLocalizations l10n, Object error, String failure) {
  final text = error.toString();
  final lower = text.toLowerCase();
  final String reason;
  if (lower.contains('invalid login credentials')) {
    reason = l10n.authWrongCredentials;
  } else if (lower.contains('already registered') ||
      lower.contains('already exists')) {
    reason = l10n.authEmailExists;
  } else if (lower.contains('email not confirmed')) {
    reason = l10n.authConfirmEmailFirst;
  } else if (lower.contains('password should be')) {
    reason = l10n.authPasswordRule;
  } else if (lower.contains('rate limit') || lower.contains('too many')) {
    reason = l10n.authTooManyAttempts;
  } else if (lower.contains('signup') && lower.contains('disabled')) {
    reason = l10n.authSignupClosed;
  } else {
    reason = failure;
  }
  return kDebugMode ? '$reason\n[debug] $text' : reason;
}
