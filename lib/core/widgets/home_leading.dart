import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/l10n_extension.dart';

/// A Home button for pages opened straight from a link or after a page
/// refresh on the web (nothing to go back to); null otherwise, so the
/// normal back arrow shows.
Widget? homeLeading(BuildContext context) {
  if (GoRouter.maybeOf(context)?.canPop() ?? Navigator.canPop(context)) {
    return null;
  }
  return IconButton(
    key: const ValueKey('panditHome'),
    tooltip: context.l10n.home,
    onPressed: () => context.go('/home'),
    icon: const Icon(Icons.home_rounded),
  );
}
