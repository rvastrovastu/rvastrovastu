import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../../pandit/data/partner_signup_flag.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/language_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/celestial_background.dart';
import '../../../birth_profile/presentation/providers/birth_profile_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/config/app_initialization.dart';
import '../../../auth/data/auth_service.dart';
import '../../../../app/onboarding_status.dart';
import '../../../../app/startup_route_resolver.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  /// How long the logo shows at least. The web page already shows its own
  /// splash while the app downloads, so the web skips this one.
  static const _minimumShow = kIsWeb
      ? Duration.zero
      : Duration(milliseconds: 900);

  final _shownLongEnough = Completer<void>();
  Timer? _minimumTimer;

  AppLocalizations get l10n => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    _minimumTimer = Timer(_minimumShow, _shownLongEnough.complete);
    WidgetsBinding.instance.addPostFrameCallback((_) => _navigateNext());
  }

  @override
  void dispose() {
    _minimumTimer?.cancel();
    super.dispose();
  }

  Future<void> _navigateNext() async {
    final route = await _decideRoute();
    await _shownLongEnough.future;
    if (!mounted) return;
    context.go(route);
  }

  Future<String> _decideRoute() async {
    final hasLanguage = await ref
        .read(languageProvider.notifier)
        .hasSavedLanguage();
    if (!hasLanguage) return '/language';

    await ref.read(birthProfileProvider.notifier).loadProfile();
    final profile = ref.read(birthProfileProvider);
    final onboardingDone = await OnboardingStatus.isDone();

    return StartupRouteResolver.routeAfterSplash(
      hasSavedLanguage: true,
      hasProfile: profile != null,
      supabaseConfigured: AppInitialization.supabaseAvailable,
      authenticated: AuthService().isAuthenticated,
      onboardingDone: onboardingDone,
      partnerSignupPending:
          AuthService().isSignedInAccount && await PartnerSignupFlag.isSet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: CelestialBackground(
        starCoverage: 1,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, t, child) => Opacity(
                  opacity: t,
                  child: Transform.scale(scale: 0.85 + 0.15 * t, child: child),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const AppLogo(size: 168, glow: true),
                    const SizedBox(height: 32),
                    Text(
                      l10n.appName,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryLight,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.promiseTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.promiseSubtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 40),
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
