import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rv_astro_vastu/app/onboarding_status.dart';
import 'package:rv_astro_vastu/features/onboarding/presentation/pages/language_preference_page.dart';
import 'package:rv_astro_vastu/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Continue saves the preselected language', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/language',
      routes: [
        GoRoute(
          path: '/language',
          builder: (context, state) => const LanguagePreferencePage(),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const Scaffold(body: Text('Tour')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(LanguagePreferencePage)),
    );
    await tester.tap(find.text(l10n.continueButton));
    await tester.pumpAndSettle();

    expect(find.text('Tour'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('app_language'), 'en');
  });

  test('the tour and web-visitor flags are remembered', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await OnboardingStatus.isDone(), isFalse);
    await OnboardingStatus.markDone();
    expect(await OnboardingStatus.isDone(), isTrue);

    await OnboardingStatus.markWebReturning();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(OnboardingStatus.webReturningKey), isTrue);
  });
}
