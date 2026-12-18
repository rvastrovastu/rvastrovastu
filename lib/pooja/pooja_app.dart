import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/app_edition.dart';
import '../core/config/supabase_config.dart';
import '../core/layout/app_frame.dart';
import '../core/localization/app_language.dart';
import '../core/localization/language_provider.dart';
import '../core/theme/app_theme.dart';
import '../core/time/app_clock_provider.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/birth_profile/presentation/providers/birth_profile_provider.dart';
import '../features/reminders/presentation/providers/reminder_providers.dart';
import 'family/family_dates_providers.dart';
import 'pooja_localizations.dart';
import 'pooja_router.dart';

/// The App Store app "RV Vastu: Pandit & Pooja". Same theme, sign-in,
/// languages and backend as the full app; its own routes and screens.
class PoojaApp extends ConsumerStatefulWidget {
  const PoojaApp({super.key});

  @override
  ConsumerState<PoojaApp> createState() => _PoojaAppState();
}

class _PoojaAppState extends ConsumerState<PoojaApp>
    with WidgetsBindingObserver {
  Timer? _reminderSyncTimer;
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _authSub = ref.read(authServiceProvider).authStateChanges.listen((state) {
      if (state.event == AuthChangeEvent.passwordRecovery) {
        PoojaRouter.router.go('/account/new-password');
      }
      // Signed in or a saved session restored: bring in the family from
      // other devices.
      final user = state.session?.user;
      if (user != null &&
          !user.isAnonymous &&
          (state.event == AuthChangeEvent.signedIn ||
              state.event == AuthChangeEvent.initialSession)) {
        unawaited(ref.read(accountProfileSyncProvider)());
        ref.invalidate(familyDatesProvider);
      }
    });
    // Festival, vrat and morning Panchang reminders, once the first screens
    // have loaded.
    _reminderSyncTimer = Timer(const Duration(seconds: 8), () {
      if (mounted) ref.read(reminderSchedulerProvider).sync();
    });
  }

  @override
  void dispose() {
    _reminderSyncTimer?.cancel();
    _authSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(appClockProvider.notifier).refresh();
      if (ref.read(authServiceProvider).isSignedInAccount) {
        unawaited(ref.read(accountProfileSyncProvider)());
      }
      ref.read(reminderSchedulerProvider).sync();
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(languageProvider);

    return MaterialApp.router(
      title: AppEdition.displayName,
      debugShowCheckedModeBanner: false,
      locale: Locale(language.code),
      supportedLocales: AppLanguage.values
          .map((language) => Locale(language.code))
          .toList(),
      localizationsDelegates: const [
        PoojaLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.dark(language.code),
      routerConfig: PoojaRouter.router,
      builder: (context, child) {
        final framed = AppFrame(child: child ?? const SizedBox.shrink());
        if (!SupabaseConfig.isStaging) return framed;
        return Banner(
          message: 'STAGING',
          location: BannerLocation.topEnd,
          child: framed,
        );
      },
    );
  }
}
