import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rv_astro_vastu/core/location/device_time_zone.dart';
import 'package:rv_astro_vastu/features/birth_profile/data/models/birth_profile_model.dart';
import 'package:rv_astro_vastu/features/birth_profile/presentation/providers/birth_profile_provider.dart';
import 'package:rv_astro_vastu/features/ai_astrologer/presentation/widgets/ask_ai_astrologer_fab.dart';
import 'package:rv_astro_vastu/features/consultation/presentation/book_consultation_page.dart';
import 'package:rv_astro_vastu/features/consultation/presentation/consultation_page.dart';
import 'package:rv_astro_vastu/features/consultation/presentation/consultation_providers.dart';
import 'package:rv_astro_vastu/features/pandit/domain/pandit.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/pandit_providers.dart';
import 'package:rv_astro_vastu/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;

class _NoProfile extends BirthProfileNotifier {
  @override
  BirthProfileModel? build() => null;
}

const _miller = PanditMatch(
  id: 'p9',
  name: 'Pt. Raghav Miller',
  rating: 4.7,
  ratingCount: 12,
  timeZone: 'America/Chicago',
  serviceId: 's9',
  priceCents: 4500,
  minutes: 45,
);

const _joshi = PanditMatch(
  id: 'p7',
  name: 'Pt. Vinayak Joshi',
  rating: 4.9,
  ratingCount: 41,
  timeZone: 'Asia/Kolkata',
  serviceId: 's7',
  priceCents: 110000,
  minutes: 30,
  currency: 'inr',
  country: PanditCountry.india,
);

void main() {
  setUpAll(tzdata.initializeTimeZones);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<(AppLocalizations, GoRouter)> pump(
    WidgetTester tester, {
    required String zone,
    List<PanditMatch> pandits = const [_joshi],
    String initial = '/consult',
    Widget? home,
  }) async {
    tester.view.physicalSize = const Size(420, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: initial,
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, _) => Scaffold(floatingActionButton: home),
        ),
        GoRoute(
          path: '/consult',
          builder: (_, _) => const BookConsultationPage(),
          routes: [
            GoRoute(path: 'house', builder: (_, _) => const ConsultationPage()),
          ],
        ),
        GoRoute(
          path: '/pandit/book/:id',
          builder: (_, s) => Text('book ${s.pathParameters['id']}'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deviceTimeZoneProvider.overrideWith((ref) async => zone),
          consultPanditsProvider.overrideWith((ref) async => pandits),
          consultationPricesProvider.overrideWith((ref) async => false),
          consultationSlotsProvider.overrideWith(
            (ref) async => ConsultationAvailability(
              now: DateTime.utc(2026, 12, 8, 12),
              taken: const {},
            ),
          ),
          birthProfileProvider.overrideWith(_NoProfile.new),
        ],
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
    final context = tester.element(find.byType(Scaffold).first);
    return (AppLocalizations.of(context), router);
  }

  testWidgets('Consult Astro opens Book a consultation', (tester) async {
    final (l10n, router) = await pump(
      tester,
      zone: 'America/Chicago',
      initial: '/home',
      home: const AskAiAstrologerFab(),
    );
    expect(find.text(l10n.fabConsultAstro), findsOneWidget);
    expect(find.text('Ask AI'), findsNothing);
    await tester.tap(find.byType(AskAiAstrologerFab));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/consult');
    expect(find.byType(BookConsultationPage), findsOneWidget);
  });

  testWidgets('every astrologer and pandit is listed with a Book button', (
    tester,
  ) async {
    final (l10n, _) = await pump(
      tester,
      zone: 'America/Chicago',
      pandits: const [_joshi, _miller],
    );
    expect(find.byKey(const ValueKey('consultHouse')), findsOneWidget);
    expect(find.byKey(const ValueKey('consultPandit_p7')), findsOneWidget);
    expect(find.byKey(const ValueKey('consultPandit_p9')), findsOneWidget);
    expect(find.text(l10n.consultBookButton), findsNWidgets(3));
    expect(find.textContaining('₹1,100'), findsOneWidget);
    expect(find.textContaining(r'$45'), findsOneWidget);

    // Both countries: filter to India.
    await tester.tap(find.byKey(const ValueKey('consultFilter_india')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('consultPandit_p9')), findsNothing);
    expect(find.byKey(const ValueKey('consultPandit_p7')), findsOneWidget);
  });

  testWidgets('booking a pandit opens their consultation booking', (
    tester,
  ) async {
    final (_, router) = await pump(tester, zone: 'America/Chicago');
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('consultPandit_p7')),
        matching: find.byType(FilledButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('book p7'), findsOneWidget);
    expect(router.state.uri.queryParameters['mode'], 'online');
    expect(router.state.uri.queryParameters['pooja'], 'consultation');
  });

  testWidgets('booking the house astrologer opens the house form', (
    tester,
  ) async {
    final (_, router) = await pump(tester, zone: 'America/Chicago');
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('consultHouse')),
        matching: find.byType(FilledButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/consult/house');
    expect(find.byType(ConsultationPage), findsOneWidget);
  });

  testWidgets('no pandits: the house astrologer and a note', (tester) async {
    await pump(tester, zone: 'America/Chicago', pandits: []);
    expect(find.byKey(const ValueKey('consultHouse')), findsOneWidget);
    expect(find.byKey(const ValueKey('consultNoPandits')), findsOneWidget);
  });

  testWidgets('the list shows IST in India', (tester) async {
    await pump(tester, zone: 'Asia/Kolkata');
    expect(find.text('IST · Kolkata'), findsOneWidget);
  });

  testWidgets('house form times show in IST in India', (tester) async {
    await pump(tester, zone: 'Asia/Kolkata', initial: '/consult/house');
    expect(find.textContaining('IST · Kolkata'), findsOneWidget);
  });

  testWidgets('house form times show in US time in the US', (tester) async {
    await pump(tester, zone: 'America/New_York', initial: '/consult/house');
    expect(find.textContaining('New York'), findsOneWidget);
  });
}
