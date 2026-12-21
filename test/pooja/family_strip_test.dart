import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rv_astro_vastu/features/festivals/domain/usecases/build_festival_calendar.dart'
    show LunarMonth;
import 'package:rv_astro_vastu/l10n/app_localizations.dart';
import 'package:rv_astro_vastu/pooja/family/family_date.dart';
import 'package:rv_astro_vastu/pooja/family/family_dates_providers.dart';
import 'package:rv_astro_vastu/pooja/family/family_page.dart';
import 'package:rv_astro_vastu/pooja/family/family_strip.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    List<UpcomingFamilyDate> upcoming,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(
            body: SingleChildScrollView(
              child: FamilyComingUpStrip(push: true),
            ),
          ),
        ),
        GoRoute(
          path: '/family',
          builder: (context, state) => const FamilyPage(showMembers: false),
        ),
        GoRoute(
          path: '/family/date',
          builder: (context, state) => const Text('add date page'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          upcomingFamilyDatesProvider.overrideWith((ref) async => upcoming),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: const [Locale('en')],
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('with no dates it invites the family to add one', (
    tester,
  ) async {
    await pump(tester, const []);
    expect(find.text('Coming up for your family'), findsOneWidget);
    await tester.tap(find.text('Add a date'));
    await tester.pumpAndSettle();
    expect(find.text('add date page'), findsOneWidget);
  });

  testWidgets('shows the next shraddh and opens the family dates', (
    tester,
  ) async {
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 3);
    await pump(tester, [
      (
        entry: FamilyDate(
          id: 'fd_1',
          person: 'Dadaji',
          kind: FamilyDateKind.shraddh,
          month: LunarMonth.ashvin,
          tithi: 15,
          updatedAt: DateTime(2026, 12, 1),
        ),
        next: next,
      ),
    ]);
    expect(find.text('Dadaji'), findsOneWidget);
    expect(find.text('In 3 days'), findsOneWidget);

    await tester.tap(find.text('Dadaji'));
    await tester.pumpAndSettle();
    // The dates-only Family page, with a way back to Today.
    expect(find.byType(FamilyPage), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.text('Members'), findsNothing);
  });
}
