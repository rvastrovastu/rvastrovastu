import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/app/startup_route_resolver.dart';

void main() {
  group('StartupRouteResolver.routeAfterSplash', () {
    test('first launch selects language before other decisions', () {
      expect(
        StartupRouteResolver.routeAfterSplash(
          hasSavedLanguage: false,
          hasProfile: false,
          supabaseConfigured: true,
          authenticated: false,
        ),
        '/language',
      );
    });

    test('saved language without a profile continues to onboarding', () {
      expect(
        StartupRouteResolver.routeAfterSplash(
          hasSavedLanguage: true,
          hasProfile: false,
          supabaseConfigured: true,
          authenticated: false,
        ),
        '/onboarding',
      );
    });

    test('returning user without a Supabase session goes to auth', () {
      expect(
        StartupRouteResolver.routeAfterSplash(
          hasSavedLanguage: true,
          hasProfile: true,
          supabaseConfigured: true,
          authenticated: false,
        ),
        '/auth',
      );
    });

    test('authenticated returning user goes to Home', () {
      expect(
        StartupRouteResolver.routeAfterSplash(
          hasSavedLanguage: true,
          hasProfile: true,
          supabaseConfigured: true,
          authenticated: true,
        ),
        '/home',
      );
    });

    test('local-only returning user goes to Home without authentication', () {
      expect(
        StartupRouteResolver.routeAfterSplash(
          hasSavedLanguage: true,
          hasProfile: true,
          supabaseConfigured: false,
          authenticated: false,
        ),
        '/home',
      );
    });
  });

  group('returning users skip setup', () {
    test('a guest or signed-in user without a profile opens on Today', () {
      expect(
        StartupRouteResolver.routeAfterSplash(
          hasSavedLanguage: true,
          hasProfile: false,
          supabaseConfigured: true,
          authenticated: true,
        ),
        '/home',
      );
    });

    test('finished tour without a session goes to sign-in, not the tour', () {
      expect(
        StartupRouteResolver.routeAfterSplash(
          hasSavedLanguage: true,
          hasProfile: false,
          supabaseConfigured: true,
          authenticated: false,
          onboardingDone: true,
        ),
        '/auth',
      );
    });

    test('finished tour without accounts opens on Today', () {
      expect(
        StartupRouteResolver.routeAfterSplash(
          hasSavedLanguage: true,
          hasProfile: false,
          supabaseConfigured: false,
          authenticated: false,
          onboardingDone: true,
        ),
        '/home',
      );
    });
  });

  group('StartupRouteResolver.routeAfterOnboarding', () {
    test('requires the auth step when Supabase is configured', () {
      expect(
        StartupRouteResolver.routeAfterOnboarding(supabaseConfigured: true),
        '/auth',
      );
    });

    test('preserves local-only operation', () {
      expect(
        StartupRouteResolver.routeAfterOnboarding(supabaseConfigured: false),
        '/home',
      );
    });
  });

  test('a pandit back from the confirm-email link continues registration', () {
    expect(
      StartupRouteResolver.routeAfterSplash(
        hasSavedLanguage: true,
        hasProfile: false,
        supabaseConfigured: true,
        authenticated: true,
        partnerSignupPending: true,
      ),
      '/partner/join',
    );
    expect(
      StartupRouteResolver.routeAfterSplash(
        hasSavedLanguage: true,
        hasProfile: true,
        supabaseConfigured: true,
        authenticated: true,
      ),
      '/home',
    );
  });
}
