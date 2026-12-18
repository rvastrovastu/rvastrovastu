import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/onboarding_status.dart';
import '../../app/startup_route_resolver.dart';
import '../../core/config/app_initialization.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/celestial_background.dart';
import '../pooja_text.dart';

/// First-run screen of the App Store pooja app: what the app does, then
/// sign-in (or straight to Today without a backend).
class PoojaWelcomePage extends StatelessWidget {
  const PoojaWelcomePage({super.key});

  Future<void> _start(BuildContext context) async {
    await OnboardingStatus.markDone();
    if (!context.mounted) return;
    context.go(
      StartupRouteResolver.routeAfterOnboarding(
        supabaseConfigured: AppInitialization.supabaseAvailable,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = PoojaText.of(context);
    final theme = Theme.of(context);
    final points = [
      (Icons.verified_user_outlined, t.welcomePoint1),
      (Icons.groups_2_outlined, t.welcomePoint2),
      (Icons.event_repeat_outlined, t.welcomePoint3),
      (Icons.home_work_outlined, t.welcomePoint4),
    ];

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: CelestialBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            children: [
              const Center(child: AppLogo(size: 120, glow: true)),
              const SizedBox(height: 24),
              Text(
                t.welcomeTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                t.welcomeBody,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              for (final (icon, text) in points)
                ListTile(
                  leading: Icon(icon, color: AppColors.primary),
                  title: Text(text),
                ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => _start(context),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: Text(t.welcomeStart),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
