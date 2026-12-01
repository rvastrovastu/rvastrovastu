/// Pure routing decisions for app startup.
///
/// Keep navigation policy separate from storage and authentication services
/// so the decision logic can be covered by unit tests.
class StartupRouteResolver {
  const StartupRouteResolver._();

  /// Where the app opens. Someone who has been through setup once (signed
  /// in, continued as a guest, saved a birth profile or finished the tour)
  /// goes straight to Today; the tour and welcome screens are first-run
  /// only. A birth profile is optional, so it is not what marks setup done.
  static String routeAfterSplash({
    required bool hasSavedLanguage,
    required bool hasProfile,
    required bool supabaseConfigured,
    required bool authenticated,
    bool onboardingDone = false,
    bool partnerSignupPending = false,
  }) {
    if (!hasSavedLanguage) return '/language';
    // A pandit who just confirmed their email goes on with registration.
    if (authenticated && partnerSignupPending) return '/partner/join';
    if (authenticated) return '/home';
    if (!hasProfile && !onboardingDone) return '/onboarding';
    if (supabaseConfigured) return '/auth';
    return '/home';
  }

  static String routeAfterOnboarding({required bool supabaseConfigured}) {
    return supabaseConfigured ? '/auth' : '/home';
  }
}
