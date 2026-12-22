import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rv_astro_vastu/core/widgets/feature_intro.dart';
import 'package:rv_astro_vastu/features/help/feature_intros.dart';
import 'package:rv_astro_vastu/features/help/help_page.dart';
import 'package:rv_astro_vastu/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => home),
        for (final p in [
          '/angan',
          '/tara-path',
          '/circles',
          '/guides',
          '/family',
          '/pandit',
        ])
          GoRoute(path: p, builder: (context, state) => Text('page $p')),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: const [Locale('en')],
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Widget taraScreen() => Builder(
    builder: (context) => FeatureIntroOnce(
      id: 'tara',
      intro: taraIntro,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tara Path'),
          actions: [FeatureIntroButton(intro: taraIntro(context))],
        ),
        body: const Text('puzzle'),
      ),
    ),
  );

  group('first-time intro', () {
    setUp(() => FeatureIntroOnce.autoShow = true);
    tearDown(() => FeatureIntroOnce.autoShow = false);

    testWidgets('shows once, then only from the ? button', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await pump(tester, taraScreen());

      expect(find.byKey(const ValueKey('featureIntro-tara')), findsOneWidget);
      expect(find.text('How Tara Path works'), findsOneWidget);
      expect(
        find.text('Press on 1 and draw one line through every box.'),
        findsOneWidget,
      );

      // The questions open to their answers.
      await tester.tap(find.text('Stuck?'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tap Hint'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('featureIntroDone')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('featureIntro-tara')), findsNothing);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('intro_seen_tara'), isTrue);

      // Opening the screen again doesn't show it again.
      await pump(tester, const SizedBox());
      await pump(tester, taraScreen());
      expect(find.byKey(const ValueKey('featureIntro-tara')), findsNothing);

      // The ? brings it back.
      await tester.tap(find.byKey(const ValueKey('featureIntroButton-tara')));
      await tester.pumpAndSettle();
      expect(find.text('How Tara Path works'), findsOneWidget);
    });

    testWidgets('stays hidden for someone who has seen it', (tester) async {
      SharedPreferences.setMockInitialValues({'intro_seen_tara': true});
      await pump(tester, taraScreen());
      expect(find.byKey(const ValueKey('featureIntro-tara')), findsNothing);
      expect(find.text('puzzle'), findsOneWidget);
    });
  });

  group('help page', () {
    testWidgets('lists every feature and opens each one', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await pump(tester, const HelpPage());

      expect(find.text('Help & features'), findsOneWidget);
      // Opened straight from a link: a Home button, as there is no back.
      expect(find.byKey(const ValueKey('panditHome')), findsOneWidget);
      for (final id in ['angan', 'tara', 'circles', 'ai', 'family', 'pandit']) {
        expect(find.byKey(ValueKey('help-$id')), findsOneWidget, reason: id);
      }

      await tester.tap(find.byKey(const ValueKey('help-circles')));
      await tester.pumpAndSettle();
      expect(find.text('page /circles'), findsOneWidget);
    });

    testWidgets('the ? opens how it works', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await pump(tester, const HelpPage());

      await tester.tap(find.byKey(const ValueKey('helpHow-circles')));
      await tester.pumpAndSettle();
      expect(find.text('How Circles work'), findsOneWidget);
      expect(find.text('page /circles'), findsNothing);
    });
  });
}
