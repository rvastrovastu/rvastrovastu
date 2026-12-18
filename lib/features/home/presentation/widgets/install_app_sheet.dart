import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/web/install_app.dart';

/// Menu > Install app (web only). Shows the browser's own install dialog
/// where there is one (Chrome, Edge, Samsung Internet), otherwise the
/// Add to Home Screen steps for this device, plus the Google Play app.
Future<void> openInstallApp(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final done = context.l10n.installAppDone;
  if (canPromptInstall) {
    if (await promptInstall()) {
      messenger.showSnackBar(SnackBar(content: Text(done)));
    }
    return;
  }
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => InstallAppSheet(platform: installPlatform),
  );
}

class InstallAppSheet extends StatelessWidget {
  final InstallPlatform platform;

  const InstallAppSheet({super.key, required this.platform});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final steps = switch (platform) {
      InstallPlatform.iOS => l10n.installAppStepsIos,
      InstallPlatform.android => l10n.installAppStepsAndroid,
      InstallPlatform.desktop => l10n.installAppStepsDesktop,
    };

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.install_mobile_rounded,
                  color: AppColors.primary,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.installAppTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(l10n.installAppSubtitle, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(steps, style: theme.textTheme.bodyMedium),
              ),
            ),
            // The phone app has notifications and the home-screen widget,
            // which a browser can't offer. No iPhone app is listed yet.
            if (platform != InstallPlatform.iOS) ...[
              const SizedBox(height: 16),
              Text(l10n.installAppPlayHint, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              FilledButton.icon(
                key: const ValueKey('installGooglePlay'),
                icon: const Icon(Icons.shop_rounded),
                label: Text(l10n.installAppGooglePlay),
                onPressed: () => launchUrl(
                  Uri.parse(googlePlayUrl),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
