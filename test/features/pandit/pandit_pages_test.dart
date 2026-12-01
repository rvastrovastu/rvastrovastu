import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rv_astro_vastu/features/pandit/data/pandit_repository.dart';
import 'package:rv_astro_vastu/features/pandit/domain/pandit.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/book_pandit_page.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/find_pandit_page.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/live_vidhi_page.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/my_pandit_bookings_page.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/pandit_providers.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/partner/partner_portal_page.dart';
import 'package:rv_astro_vastu/features/auth/presentation/providers/auth_provider.dart';
import 'package:rv_astro_vastu/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;

const _match = PanditMatch(
  id: 'p1',
  name: 'Pt Ramesh Sharma',
  bio: 'Vedic priest',
  languages: ['hi', 'en'],
  yearsExperience: 20,
  rating: 4.8,
  ratingCount: 12,
  city: 'Irving',
  state: 'TX',
  distanceMiles: 12,
  serviceId: 's1',
  priceCents: 25100,
  minutes: 120,
);

PanditBooking _booking(
  PanditBookingStatus status, {
  String id = 'b1',
  int step = 0,
}) => PanditBooking(
  id: id,
  panditId: 'p1',
  panditName: 'Pt Ramesh Sharma',
  panditPhone: status.isConfirmed ? '2145550101' : null,
  pooja: Pooja.satyanarayan,
  poojaKey: 'satyanarayan',
  slotStart: DateTime.now().toUtc().add(const Duration(days: 3)),
  slotEnd: DateTime.now().toUtc().add(const Duration(days: 3, hours: 2)),
  status: status,
  respondBy: DateTime.now().toUtc().add(const Duration(hours: 10)),
  name: 'Family',
  address: status.isConfirmed ? '1 Main St' : null,
  phone: status.isConfirmed ? '2145559999' : null,
  zip: '75201',
  city: 'Dallas',
  priceCents: 25100,
  feeCents: 3765,
  vidhiStep: step,
);

class FakeRepo extends PanditRepository {
  FakeRepo();

  List<PanditMatch> matches = [_match];
  List<PanditBooking> bookings = [];
  List<PanditBooking> inboxRows = [];
  PanditProfile? profile;
  bool guest = false;
  final actions = <(String, String)>[];
  final steps = <int>[];
  DateTime? bookedStart;
  String? bookedService;
  Set<ContactChannel>? bookedContact;

  @override
  Future<PanditRules> rules() async => const PanditRules();

  @override
  Future<String?> place(String zip) async => 'Dallas, TX';

  @override
  Future<List<PanditMatch>> search({
    required String zip,
    required Pooja pooja,
    String? language,
  }) async => matches;

  @override
  Future<(List<WeeklyHours>, Set<DateTime>, List<(DateTime, DateTime)>)>
  availability(
    String panditId, {
    required DateTime from,
    required DateTime to,
  }) async => (
    [for (var d = 1; d <= 7; d++) WeeklyHours(d, 8 * 60, 20 * 60)],
    <DateTime>{},
    <(DateTime, DateTime)>[],
  );

  @override
  Future<List<PanditReview>> reviews(String panditId) async => [
    PanditReview(
      rating: 5,
      comment: 'Beautiful katha',
      createdAt: DateTime(2026, 11),
    ),
  ];

  @override
  Future<String> book({
    required String serviceId,
    required DateTime start,
    required String name,
    required String phone,
    String? email,
    required String address,
    required String zip,
    String? notes,
    required Set<ContactChannel> contact,
    required RepeatRule repeat,
  }) async {
    bookedService = serviceId;
    bookedStart = start;
    bookedContact = {...contact};
    return 'new1';
  }

  @override
  Future<Uri> checkout(String bookingId) async =>
      Uri.parse('https://checkout.stripe.test/$bookingId');

  @override
  Future<List<PanditBooking>> myBookings() async => bookings;

  @override
  Stream<PanditBooking?> watch(String bookingId) =>
      Stream.value(bookings.where((b) => b.id == bookingId).firstOrNull);

  @override
  Future<String?> act(
    String bookingId,
    String action, {
    String? note,
    int? amountCents,
  }) async {
    actions.add((bookingId, action));
    return action == 'start' ? 'in_progress' : null;
  }

  @override
  Future<PanditProfile?> myProfile() async {
    if (guest) throw const PanditNeedsSignIn();
    return profile;
  }

  @override
  Future<List<PanditService>> myServices(String panditId) async => const [];

  @override
  Future<(List<WeeklyHours>, Set<DateTime>)> myHours(String panditId) async =>
      (const <WeeklyHours>[], <DateTime>{});

  @override
  Future<List<PanditBooking>> inbox() async => inboxRows;

  @override
  Future<void> setVidhiStep(String bookingId, int step) async =>
      steps.add(step);

  @override
  Future<bool> isAdmin() async => false;
}

void main() {
  setUpAll(tzdata.initializeTimeZones);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  late FakeRepo repo;
  setUp(() => repo = FakeRepo());

  Future<AppLocalizations> pump(
    WidgetTester tester,
    String location, {
    Size size = const Size(420, 1400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(path: '/pandit', builder: (_, _) => const FindPanditPage()),
        GoRoute(
          path: '/pandit/book/:id',
          builder: (_, state) => BookPanditPage(
            panditId: state.pathParameters['id']!,
            pooja: Pooja.satyanarayan,
            zip: '75201',
            match: _match,
          ),
        ),
        GoRoute(
          path: '/pandit/bookings',
          builder: (_, _) => const MyPanditBookingsPage(),
        ),
        GoRoute(
          path: '/pandit/vidhi/:id',
          builder: (_, s) => LiveVidhiPage(bookingId: s.pathParameters['id']!),
        ),
        GoRoute(path: '/partner', builder: (_, _) => const PartnerPortalPage()),
        GoRoute(
          path: '/partner/vidhi/:id',
          builder: (_, s) =>
              LiveVidhiPage(bookingId: s.pathParameters['id']!, asPandit: true),
        ),
        GoRoute(
          path: '/account',
          builder: (_, _) => const Text('account page'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          panditRepositoryProvider.overrideWithValue(repo),
          vidhiProvider.overrideWith(
            (ref, key) async => const Vidhi(
              ['Kumkum', 'Diya'],
              [
                VidhiStep('Prepare', 'Clean the space'),
                VidhiStep('Ganesh puja', 'Offer flowers', 'ॐ गं गणपतये नमः'),
                VidhiStep('Katha', 'Listen to the katha'),
                VidhiStep('Aarti', 'Sing the aarti'),
              ],
            ),
          ),
          authUserIdProvider.overrideWithValue('u1'),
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
    return AppLocalizations.of(tester.element(find.byType(Scaffold).first));
  }

  group('families', () {
    testWidgets(
      'search by ZIP shows nearby pandits in a dropdown and as cards',
      (tester) async {
        final l10n = await pump(tester, '/pandit');
        await tester.enterText(find.byKey(const ValueKey('panditZip')), '752');
        await tester.tap(find.byKey(const ValueKey('panditSearch')));
        await tester.pump();
        expect(find.text(l10n.panditZipInvalid), findsOneWidget);

        await tester.enterText(
          find.byKey(const ValueKey('panditZip')),
          '75201',
        );
        await tester.tap(find.byKey(const ValueKey('panditSearch')));
        await tester.pumpAndSettle();
        expect(
          find.text(l10n.panditFoundCount(1, 'Dallas, TX')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('panditChoose')), findsOneWidget);
        expect(find.byKey(const ValueKey('panditCard_p1')), findsOneWidget);
        expect(find.text('\$251'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('panditCard_p1')));
        await tester.pumpAndSettle();
        expect(find.text(_match.name), findsOneWidget);
        expect(find.text('Beautiful katha'), findsOneWidget);
      },
    );

    testWidgets('no pandits nearby says so', (tester) async {
      repo.matches = [];
      final l10n = await pump(tester, '/pandit');
      await tester.enterText(find.byKey(const ValueKey('panditZip')), '10001');
      await tester.tap(find.byKey(const ValueKey('panditSearch')));
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.panditNoneFound(l10n.poojaSatyanarayan, 'Dallas, TX')),
        findsOneWidget,
      );
    });

    testWidgets(
      'booking needs a time, then sends the server price and opens payment',
      (tester) async {
        final l10n = await pump(
          tester,
          '/pandit/book/p1',
          size: const Size(420, 4000),
        );
        await tester.ensureVisible(find.byKey(const ValueKey('panditRequest')));
        await tester.tap(find.byKey(const ValueKey('panditRequest')));
        await tester.pump();
        expect(find.text(l10n.panditPickTime), findsOneWidget);
        expect(repo.bookedStart, isNull);

        await tester.tap(find.byKey(const ValueKey('panditTime0')));
        await tester.enterText(
          find.byKey(const ValueKey('panditName')),
          'Ritesh',
        );
        await tester.enterText(
          find.byKey(const ValueKey('panditPhone')),
          '214 555 0101',
        );
        await tester.enterText(
          find.byKey(const ValueKey('panditEmail')),
          'r@example.com',
        );
        await tester.enterText(
          find.byKey(const ValueKey('panditAddress')),
          '1 Main St, Dallas',
        );
        await tester.ensureVisible(
          find.byKey(const ValueKey('panditContact_whatsapp')),
        );
        await tester.tap(find.byKey(const ValueKey('panditContact_whatsapp')));
        await tester.ensureVisible(find.byKey(const ValueKey('panditRequest')));
        await tester.tap(find.byKey(const ValueKey('panditRequest')));
        await tester.pumpAndSettle();

        expect(repo.bookedService, 's1');
        expect(repo.bookedStart, isNotNull);
        expect(repo.bookedContact, {
          ContactChannel.email,
          ContactChannel.sms,
          ContactChannel.whatsapp,
        });
        // On to My bookings (payment opens in the browser).
        expect(find.byType(MyPanditBookingsPage), findsOneWidget);
      },
    );

    testWidgets('each status offers the right next step', (tester) async {
      repo.bookings = [
        _booking(PanditBookingStatus.requested, id: 'r'),
        _booking(PanditBookingStatus.accepted, id: 'a'),
        _booking(PanditBookingStatus.due, id: 'd'),
        _booking(PanditBookingStatus.completed, id: 'c'),
      ];
      final l10n = await pump(
        tester,
        '/pandit/bookings',
        size: const Size(420, 2400),
      );
      expect(find.text(l10n.panditStatusRequested), findsOneWidget);
      expect(find.byKey(const ValueKey('panditPay_d')), findsOneWidget);
      expect(find.byKey(const ValueKey('panditVidhi_a')), findsOneWidget);
      expect(find.byKey(const ValueKey('panditVidhi_r')), findsNothing);
      expect(find.byKey(const ValueKey('panditRate_c')), findsOneWidget);
      expect(find.byKey(const ValueKey('panditCancel_c')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('panditCancel_r')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('panditConfirmCancel')));
      await tester.pumpAndSettle();
      expect(repo.actions, [('r', 'cancel')]);
    });

    testWidgets('the family sees the samagri and the pandit\'s current step', (
      tester,
    ) async {
      repo.bookings = [
        _booking(PanditBookingStatus.inProgress, id: 'live', step: 2),
      ];
      final l10n = await pump(
        tester,
        '/pandit/vidhi/live',
        size: const Size(420, 4000),
      );
      expect(find.text(l10n.vidhiLiveNow), findsOneWidget);
      expect(find.byKey(const ValueKey('samagri0')), findsOneWidget);
      expect(find.byKey(const ValueKey('vidhiStep2')), findsOneWidget);
      // Families can't move the steps.
      expect(find.byKey(const ValueKey('vidhiNext')), findsNothing);
    });
  });

  group('pandits', () {
    testWidgets('a guest is asked to sign in', (tester) async {
      repo.guest = true;
      await pump(tester, '/partner');
      await tester.tap(find.byKey(const ValueKey('partnerSignIn')));
      await tester.pumpAndSettle();
      expect(find.text('account page'), findsOneWidget);
    });

    testWidgets('a signed-in user without a profile sees the sign-up form', (
      tester,
    ) async {
      final l10n = await pump(tester, '/partner', size: const Size(420, 2400));
      expect(find.text(l10n.partnerJoinTitle), findsOneWidget);
      expect(find.byKey(const ValueKey('partnerSave')), findsOneWidget);
    });

    testWidgets('requests can be accepted, with the pandit\'s share shown', (
      tester,
    ) async {
      repo.profile = const PanditProfile(
        id: 'p1',
        name: 'Pt Ramesh Sharma',
        phone: '5551234567',
        zip: '75038',
        status: PanditStatus.approved,
        payoutsEnabled: true,
        hasStripeAccount: true,
      );
      repo.inboxRows = [_booking(PanditBookingStatus.requested, id: 'q1')];
      final l10n = await pump(tester, '/partner');
      expect(
        find.text(l10n.partnerYouGet('\$213.35', '\$251')),
        findsOneWidget,
      );
      // Address stays hidden until accepted.
      expect(find.textContaining('1 Main St'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('accept_q1')));
      await tester.pumpAndSettle();
      expect(repo.actions, [('q1', 'accept')]);
    });

    testWidgets('the pandit starts the pooja and moves the live steps', (
      tester,
    ) async {
      repo.inboxRows = [_booking(PanditBookingStatus.accepted, id: 'v1')];
      await pump(tester, '/partner/vidhi/v1');
      await tester.tap(find.byKey(const ValueKey('vidhiStart')));
      await tester.pumpAndSettle();
      expect(repo.actions, [('v1', 'start')]);
      await tester.tap(find.byKey(const ValueKey('vidhiNext')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('vidhiNext')));
      await tester.pumpAndSettle();
      expect(repo.steps, [1, 2]);
    });
  });
}
