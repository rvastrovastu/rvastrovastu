import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rv_astro_vastu/core/location/device_time_zone.dart';
import 'package:rv_astro_vastu/features/pandit/data/pandit_repository.dart';
import 'package:rv_astro_vastu/features/pandit/domain/pandit.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/book_pandit_page.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/find_pandit_page.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/live_vidhi_page.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/my_pandit_bookings_page.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/pandit_hub_page.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/pandit_providers.dart';
import 'package:rv_astro_vastu/features/pandit/domain/pandit_suggestions.dart';
import 'package:rv_astro_vastu/features/birth_profile/data/models/birth_profile_model.dart';
import 'package:rv_astro_vastu/features/birth_profile/domain/entities/birth_location.dart';
import 'package:rv_astro_vastu/features/birth_profile/presentation/providers/birth_profile_provider.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/partner/partner_join_page.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/partner/partner_portal_page.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/partner/partner_reviews.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/partner/partner_widgets.dart';
import 'package:rv_astro_vastu/features/auth/data/auth_service.dart';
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
  PanditMode mode = PanditMode.home,
  String? videoLink,
  List<SankalpName> sankalp = const [],
}) => PanditBooking(
  mode: mode,
  videoLink: videoLink,
  sankalp: sankalp,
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
  PanditMode? searchedMode;
  PanditCountry? searchedCountry;
  String? bookedZone;
  String? searchedZip;
  int? acceptedPrice;
  bool sendsDirect = false;
  PanditMatch? bookMatch;
  PanditCommission commission = const PanditCommission();
  List<CommissionPayment> commissionPayments = [];
  (int, String)? reportedPayment;
  final savedFields = <Map<String, Object?>>[];

  @override
  Future<PanditCommission> myCommission() async => commission;

  @override
  Future<List<CommissionPayment>> myCommissionPayments(String panditId) async =>
      commissionPayments;

  @override
  Future<void> reportCommissionPayment(int amountCents, String utr) async =>
      reportedPayment = (amountCents, utr);
  PanditMode? bookedMode;
  String? bookedAddress;
  bool? bookedPrasad;
  List<SankalpName>? bookedSankalp;
  String? acceptedLink;
  Map<Pooja, PoojaPrice> prices = {
    Pooja.satyanarayan: const PoojaPrice(Pooja.satyanarayan, 15100, 3),
  };
  List<TopPandit> top = [
    const TopPandit(
      id: 'p1',
      name: 'Pt. Ramesh Sharma',
      rating: 4.9,
      ratingCount: 37,
      city: 'Irving',
      state: 'TX',
      distanceMiles: 10,
      fromPriceCents: 15100,
    ),
  ];

  @override
  Future<PanditRules> rules() async => const PanditRules();

  @override
  Future<String?> place(String zip) async => 'Dallas, TX';

  @override
  Future<List<PanditMatch>> search({
    required String zip,
    required Pooja pooja,
    String? language,
    PanditMode mode = PanditMode.home,
    PanditCountry? country = PanditCountry.us,
  }) async {
    searchedMode = mode;
    searchedCountry = country;
    searchedZip = zip;
    return matches;
  }

  @override
  Future<Map<Pooja, PoojaPrice>> poojaPrices({
    required String zip,
    required PanditMode mode,
    PanditCountry country = PanditCountry.us,
  }) async => prices;

  @override
  Future<List<TopPandit>> topPandits({
    required String zip,
    required PanditMode mode,
    PanditCountry country = PanditCountry.us,
  }) async => top;

  @override
  Future<List<IndiaPlace>> indiaPlaces(String query) async => [
    if ('pune'.startsWith(query.toLowerCase()))
      const IndiaPlace(
        pin: '411001',
        area: 'Pune',
        district: 'Pune',
        state: 'MH',
      ),
  ];

  @override
  Future<List<PanditService>> panditServices(String panditId) async => const [
    PanditService(
      id: 's1',
      pooja: Pooja.satyanarayan,
      priceCents: 25100,
      minutes: 120,
      onlinePriceCents: 15100,
    ),
  ];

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
  Future<List<PanditReview>> reviews(String panditId, {int limit = 50}) async =>
      [
        PanditReview(
          rating: 5,
          comment: 'Beautiful katha',
          createdAt: DateTime(2026, 11),
          reviewerName: 'Meera S.',
          pooja: 'satyanarayan',
          reply: 'Thank you, Meera ji',
        ),
      ];

  List<MyReview> mine = [];
  final savedReviews = <(ReviewKind, String, int, String?)>[];
  List<PanditReview> partnerReviewRows = [];
  final replies = <(String, String)>[];

  @override
  Future<List<MyReview>> myReviews() async => mine;

  @override
  Future<void> saveReview(
    ReviewKind kind,
    String id, {
    required int rating,
    String? comment,
  }) async {
    savedReviews.add((kind, id, rating, comment));
    mine = [
      for (final r in mine)
        if (r.id != id) r,
      MyReview(kind: kind, id: id, rating: rating, comment: comment),
    ];
  }

  @override
  Future<List<PanditReview>> partnerReviews() async => partnerReviewRows;

  @override
  Future<void> replyToReview(String bookingId, String reply) async =>
      replies.add((bookingId, reply));

  @override
  Future<String> book({
    required String serviceId,
    required DateTime start,
    required String name,
    required String phone,
    String? email,
    String? address,
    String? zip,
    String? notes,
    required Set<ContactChannel> contact,
    required RepeatRule repeat,
    PanditMode mode = PanditMode.home,
    List<SankalpName> sankalp = const [],
    bool shipPrasad = false,
    String? familyZone,
  }) async {
    bookedMode = mode;
    bookedZone = familyZone;
    bookedAddress = address;
    bookedPrasad = shipPrasad;
    bookedSankalp = sankalp;
    bookedService = serviceId;
    bookedStart = start;
    bookedContact = {...contact};
    return 'new1';
  }

  @override
  Future<Uri?> checkout(String bookingId) async =>
      sendsDirect ? null : Uri.parse('https://checkout.stripe.test/$bookingId');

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
    String? videoLink,
    int? priceCents,
  }) async {
    if (action == 'accept') {
      acceptedLink = videoLink;
      acceptedPrice = priceCents;
    }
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

  // Registration
  final fieldWrites = <Map<String, Object?>>[];
  PanditProfile? registered;
  bool submitted = false;
  String? submitError;

  @override
  Future<void> register(PanditProfile profile) async {
    registered = profile;
    this.profile = PanditProfile(
      id: 'p9',
      name: profile.name,
      phone: profile.phone,
      zip: profile.zip,
      languages: profile.languages,
    );
  }

  @override
  Future<void> updateProfile(PanditProfile profile) async {}

  @override
  Future<void> updateFields(
    String panditId,
    Map<String, Object?> fields,
  ) async => fieldWrites.add(fields);

  @override
  Future<void> submitApplication() async {
    if (submitError != null) throw PanditRefused(submitError!);
    submitted = true;
  }

  @override
  Future<Uri?> identity(String action) async => null;

  @override
  String? photoUrl(String? path) => null;
}

/// A pandit part-way through registration (steps 1–4 done).
PanditProfile _applicant({
  IdStatus id = IdStatus.notStarted,
  AddressStatus address = AddressStatus.notStarted,
  bool submitted = false,
}) => PanditProfile(
  id: 'p9',
  name: 'Pt. Ramesh Sharma',
  phone: '2145550101',
  zip: '75062',
  languages: const ['hi'],
  legalName: 'Ramesh Kumar Sharma',
  dateOfBirth: DateTime(1979, 3, 14),
  street: '1820 W Northgate Dr',
  city: 'Irving',
  state: 'TX',
  training: 'gurukul',
  currentWork: 'temple',
  referees: const [
    Referee(name: 'A', phone: '9725550177'),
    Referee(name: 'B', phone: '4695550120'),
  ],
  idStatus: id,
  addressStatus: address,
  submittedAt: submitted ? DateTime(2026, 12, 1) : null,
);

class FakeAuth extends AuthService {
  String? signedInEmail;
  void Function(bool signedIn)? onChange;

  @override
  bool get isAvailable => true;

  @override
  bool get isAnonymous => signedInEmail == null;

  @override
  bool get isSignedInAccount => signedInEmail != null;

  @override
  String? get email => signedInEmail;

  @override
  Future<void> signInWithPassword(String email, String password) async {
    if (password != 'correct-pass') {
      throw StateError('Invalid login credentials');
    }
    signedInEmail = email;
    onChange?.call(true);
  }

  @override
  Future<void> signUpWithPassword(
    String email,
    String password,
    String username,
  ) async {
    signedInEmail = email;
    onChange?.call(true);
  }

  @override
  Future<void> signOutToGuest() async {
    signedInEmail = null;
    onChange?.call(false);
  }
}

class _Profiles extends BirthProfilesNotifier {
  final List<BirthProfileModel> value;
  _Profiles(this.value);

  @override
  List<BirthProfileModel> build() => value;

  @override
  Future<void> updateProfile(BirthProfileModel profile) async {
    gotraSaved[profile.id] = profile.gotra;
  }
}

class _ActiveProfile extends BirthProfileNotifier {
  final BirthProfileModel? value;
  _ActiveProfile(this.value);

  @override
  BirthProfileModel? build() => value;
}

final gotraSaved = <String, String?>{};

BirthProfileModel _person(
  String id,
  String name,
  String relationship, {
  String? gotra,
}) => BirthProfileModel(
  id: id,
  name: name,
  gender: 'Male',
  relationship: relationship,
  dateOfBirth: DateTime(1988, 4, 12),
  birthTime: '06:30',
  location: const BirthLocation(
    city: 'Dallas',
    latitude: 32.77,
    longitude: -96.79,
    timezone: 'America/Chicago',
  ),
  gotra: gotra,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  setUpAll(tzdata.initializeTimeZones);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  late FakeRepo repo;
  late FakeAuth auth;
  late List<PanditSuggestion> suggestions;
  late List<BirthProfileModel> family;
  // The phone's time zone ('Asia/Kolkata' picks India by default).
  String? deviceZone;
  setUp(() {
    gotraSaved.clear();
    suggestions = const [];
    family = const [];
    repo = FakeRepo();
    deviceZone = null;
    // Signed in with an account unless a test makes it a guest.
    auth = FakeAuth()
      ..signedInEmail = 'ramesh@example.com'
      ..onChange = (signedIn) => repo.guest = !signedIn;
  });

  Future<AppLocalizations> pump(
    WidgetTester tester,
    String location, {
    Size size = const Size(420, 1400),
    Locale? locale,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(path: '/pandit', builder: (_, _) => const PanditHubPage()),
        GoRoute(
          path: '/pandit/find',
          builder: (_, state) {
            final q = state.uri.queryParameters;
            return FindPanditPage(
              initialZip: q['zip'],
              initialPooja: Pooja.byName(q['pooja']),
              initialMode: q['mode'] == null
                  ? null
                  : PanditMode.parse(q['mode']),
            );
          },
        ),
        GoRoute(
          path: '/pandit/book/:id',
          builder: (_, state) => BookPanditPage(
            panditId: state.pathParameters['id']!,
            pooja: Pooja.satyanarayan,
            zip: state.uri.queryParameters['zip'] ?? '75201',
            mode: PanditMode.parse(state.uri.queryParameters['mode']),
            match: repo.bookMatch ?? _match,
          ),
        ),
        GoRoute(
          path: '/consult',
          builder: (_, _) => const Text('consult page'),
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
          path: '/partner/join',
          builder: (_, _) => const PartnerJoinPage(),
        ),
        GoRoute(
          path: '/partner/login',
          builder: (_, state) => PartnerLoginPage(
            create: state.uri.queryParameters['mode'] == 'create',
          ),
        ),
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
          deviceTimeZoneProvider.overrideWith((ref) async => deviceZone),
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
          authServiceProvider.overrideWithValue(auth),
          panditSuggestionsProvider.overrideWith((ref) async => suggestions),
          panditHubBookingsProvider.overrideWith((ref) async => repo.bookings),
          birthProfilesProvider.overrideWith(() => _Profiles(family)),
          birthProfileProvider.overrideWith(
            () => _ActiveProfile(family.firstOrNull),
          ),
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
          locale: locale,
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
        final l10n = await pump(tester, '/pandit/find');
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
      final l10n = await pump(tester, '/pandit/find');
      await tester.enterText(find.byKey(const ValueKey('panditZip')), '10001');
      await tester.tap(find.byKey(const ValueKey('panditSearch')));
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.panditNoneFound(l10n.poojaSatyanarayan, 'Dallas, TX')),
        findsOneWidget,
      );
    });

    testWidgets(
      'the Pandit tab shows For you, real "from" prices and top pandits',
      (tester) async {
        SharedPreferences.setMockInitialValues({'pandit_zip': '75201'});
        suggestions = const [
          PanditSuggestion(
            source: SuggestionSource.kundali,
            reason: SuggestionReason.manglik,
            pooja: Pooja.navgraha,
            subject: 'Ritesh',
          ),
        ];
        final l10n = await pump(tester, '/pandit', size: const Size(420, 2600));
        expect(find.byKey(const ValueKey('panditMode')), findsOneWidget);
        expect(find.text('75201'), findsOneWidget);
        expect(find.byKey(const ValueKey('hubForYou_manglik')), findsOneWidget);
        expect(find.text(l10n.panditSuggestManglik('Ritesh')), findsOneWidget);
        // Satyanarayan has pandits from $151; the others none yet.
        expect(find.text(l10n.panditFromPrice('\$151')), findsOneWidget);
        expect(find.text(l10n.panditNoneYet), findsNWidgets(5));
        expect(find.byKey(const ValueKey('hubTop_p1')), findsOneWidget);

        // Talk to a Pandit replaces the Consult tab.
        await tester.ensureVisible(
          find.byKey(const ValueKey('hubTalkAstrologer')),
        );
        await tester.tap(find.byKey(const ValueKey('hubTalkAstrologer')));
        await tester.pumpAndSettle();
        expect(find.text('consult page'), findsOneWidget);
      },
    );

    testWidgets('a pooja tile opens its pandits near the saved ZIP code', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'pandit_zip': '75201'});
      await pump(tester, '/pandit', size: const Size(420, 2600));
      await tester.tap(find.byKey(const ValueKey('hubPooja_satyanarayan')));
      await tester.pumpAndSettle();
      expect(find.byType(FindPanditPage), findsOneWidget);
      expect(find.byKey(const ValueKey('panditCard_p1')), findsOneWidget);
      expect(repo.searchedMode, PanditMode.home);
    });

    testWidgets('online search needs no ZIP code', (tester) async {
      await pump(tester, '/pandit/find?mode=online');
      expect(find.byKey(const ValueKey('panditZip')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('panditSearch')));
      await tester.pumpAndSettle();
      expect(repo.searchedMode, PanditMode.online);
      expect(find.byKey(const ValueKey('panditCard_p1')), findsOneWidget);
    });

    testWidgets(
      'online booking: no address unless prasad is posted; sankalp names '
      'come from the family and the gotra is saved for next time',
      (tester) async {
        // The family is in India, the pandit in Dallas: times show in IST.
        deviceZone = 'Asia/Kolkata';
        family = [
          _person('a', 'Ritesh', 'Self'),
          _person('b', 'Priya', 'Spouse'),
          _person('c', 'Dada', 'Parent', gotra: 'Bharadwaj'),
        ];
        await pump(
          tester,
          '/pandit/book/p1?mode=online',
          size: const Size(420, 5000),
        );
        expect(find.byKey(const ValueKey('panditAddress')), findsNothing);
        await tester.tap(find.byKey(const ValueKey('panditShipPrasad')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('panditAddress')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('panditShipPrasad')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('panditAddress')), findsNothing);

        // Everyone saved is picked; Priya is left out, a name is added.
        await tester.enterText(
          find.byKey(const ValueKey('panditGotra')),
          'Kashyap',
        );
        await tester.tap(find.byKey(const ValueKey('sankalp_b')));
        await tester.enterText(
          find.byKey(const ValueKey('sankalpAddName')),
          'Aarav',
        );
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('sankalpExtra0')), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('panditTime0')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('panditLocalTime')), findsOneWidget);
        expect(
          find.textContaining('IST · Kolkata'),
          findsOneWidget,
          reason: 'online times are in the family\'s zone',
        );
        expect(
          tester
              .widget<Text>(find.byKey(const ValueKey('panditLocalTime')))
              .data,
          matches(RegExp('C[SD]T')),
        );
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
        await tester.ensureVisible(find.byKey(const ValueKey('panditRequest')));
        await tester.tap(find.byKey(const ValueKey('panditRequest')));
        await tester.pumpAndSettle();

        expect(repo.bookedMode, PanditMode.online);
        expect(repo.bookedAddress, isNull);
        expect(repo.bookedPrasad, isFalse);
        expect(
          [for (final n in repo.bookedSankalp!) (n.name, n.gotra)],
          [('Ritesh', 'Kashyap'), ('Dada', 'Bharadwaj'), ('Aarav', 'Kashyap')],
        );
        // Saved on Ritesh's profile, not on Dada's (has one) or Priya's.
        expect(gotraSaved, {'a': 'Kashyap'});
      },
    );

    testWidgets('an accepted online pooja has a Join video button', (
      tester,
    ) async {
      repo.bookings = [
        _booking(
          PanditBookingStatus.accepted,
          mode: PanditMode.online,
          videoLink: 'https://zoom.example.com/j/1',
        ),
      ];
      await pump(tester, '/pandit/bookings');
      expect(find.byKey(const ValueKey('panditJoinVideo_b1')), findsOneWidget);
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

    testWidgets('a completed pooja can be rated, then the rating edited', (
      tester,
    ) async {
      repo.bookings = [_booking(PanditBookingStatus.completed, id: 'c')];
      final l10n = await pump(
        tester,
        '/pandit/bookings',
        size: const Size(420, 2400),
      );
      await tester.tap(find.byKey(const ValueKey('panditRate_c')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.reviewStars5), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('star4')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.reviewStars4), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('reviewComment')),
        'On time and patient',
      );
      await tester.tap(find.byKey(const ValueKey('reviewSend')));
      await tester.pumpAndSettle();
      expect(repo.savedReviews, [
        (ReviewKind.pandit, 'c', 4, 'On time and patient'),
      ]);
      // Now the card shows the rating with Edit, not Rate.
      expect(find.byKey(const ValueKey('panditRate_c')), findsNothing);
      expect(find.textContaining(l10n.reviewYourRating), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('reviewEdit_c')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.reviewEditTitle), findsOneWidget);
      expect(find.text('On time and patient'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('star2')));
      await tester.tap(find.byKey(const ValueKey('reviewSend')));
      await tester.pumpAndSettle();
      expect(repo.savedReviews.last.$3, 2);
    });

    testWidgets('a pandit\'s profile shows named reviews with replies', (
      tester,
    ) async {
      repo.bookMatch = _match;
      final l10n = await pump(
        tester,
        '/pandit/book/p1?zip=75201',
        size: const Size(420, 3000),
      );
      expect(find.textContaining('Meera S.'), findsOneWidget);
      expect(find.text('Thank you, Meera ji'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('panditAllReviews')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('allReviews')), findsOneWidget);
      expect(find.text(l10n.reviewHowRated), findsOneWidget);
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
    testWidgets(
      'a guest gets the partner sign-in, not the family account page',
      (tester) async {
        repo.guest = true;
        auth.signedInEmail = null;
        final l10n = await pump(
          tester,
          '/partner',
          size: const Size(420, 1400),
        );
        expect(find.text(l10n.partnerSignInTitle), findsOneWidget);
        expect(find.byKey(const ValueKey('partnerLoginEmail')), findsOneWidget);
        expect(find.text('account page'), findsNothing);
        // Nothing about membership here.
        expect(find.text(l10n.accountSeePremium), findsNothing);

        await tester.enterText(
          find.byKey(const ValueKey('partnerLoginEmail')),
          'not-an-email',
        );
        await tester.enterText(
          find.byKey(const ValueKey('partnerLoginPassword')),
          'x',
        );
        await tester.tap(find.byKey(const ValueKey('partnerLoginSubmit')));
        await tester.pump();
        expect(find.text(l10n.accountInvalidEmail), findsOneWidget);

        // Register mode asks for a name and says it leads to registration.
        await tester.tap(find.text(l10n.partnerRegister).first);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('partnerLoginName')), findsOneWidget);
        expect(find.text(l10n.partnerCreateAndRegister), findsOneWidget);

        // A new account goes straight on to registration.
        await tester.enterText(
          find.byKey(const ValueKey('partnerLoginName')),
          'Ramesh',
        );
        await tester.enterText(
          find.byKey(const ValueKey('partnerLoginEmail')),
          'ramesh@example.com',
        );
        await tester.enterText(
          find.byKey(const ValueKey('partnerLoginPassword')),
          'Strong-pass-123',
        );
        await tester.tap(find.byKey(const ValueKey('partnerLoginSubmit')));
        await tester.pumpAndSettle();
        expect(auth.signedInEmail, 'ramesh@example.com');
        expect(find.text(l10n.joinStepOf(1, 8)), findsOneWidget);
      },
    );

    testWidgets('signing in with the same account opens the partner portal', (
      tester,
    ) async {
      repo.guest = true;
      auth.signedInEmail = null;
      final l10n = await pump(
        tester,
        '/partner/login',
        size: const Size(420, 1400),
      );
      await tester.enterText(
        find.byKey(const ValueKey('partnerLoginEmail')),
        'ramesh@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('partnerLoginPassword')),
        'wrong',
      );
      await tester.tap(find.byKey(const ValueKey('partnerLoginSubmit')));
      await tester.pumpAndSettle();
      expect(find.textContaining(l10n.authWrongCredentials), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('partnerLoginPassword')),
        'correct-pass',
      );
      await tester.tap(find.byKey(const ValueKey('partnerLoginSubmit')));
      await tester.pumpAndSettle();
      expect(find.byType(PartnerPortalPage), findsOneWidget);
      expect(find.byKey(const ValueKey('partnerStartJoin')), findsOneWidget);
    });

    testWidgets('a signed-in pandit can sign out from the portal', (
      tester,
    ) async {
      auth.signedInEmail = 'ramesh@example.com';
      final l10n = await pump(tester, '/partner', size: const Size(420, 1400));
      await tester.tap(find.byKey(const ValueKey('partnerMenu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('partnerSignOut')));
      await tester.pumpAndSettle();
      expect(auth.signedInEmail, isNull);
      expect(find.text(l10n.partnerSignOut), findsNothing);
    });

    testWidgets('the partner login page opens in register mode from a link', (
      tester,
    ) async {
      repo.guest = true;
      auth.signedInEmail = null;
      final l10n = await pump(
        tester,
        '/partner/login?mode=create',
        size: const Size(420, 1400),
      );
      expect(find.text(l10n.partnerCreateAndRegister), findsOneWidget);
    });

    testWidgets('a signed-in user without a profile is invited to register', (
      tester,
    ) async {
      final l10n = await pump(tester, '/partner', size: const Size(420, 1600));
      expect(find.text(l10n.partnerJoinTitle), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('partnerStartJoin')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.joinStepOf(1, 8)), findsOneWidget);
    });

    testWidgets('an unfinished application resumes at the next step', (
      tester,
    ) async {
      repo.profile = _applicant();
      final l10n = await pump(tester, '/partner');
      expect(find.text(l10n.joinResume(5, 8)), findsOneWidget);
    });

    testWidgets('registration saves about you, then checks each step', (
      tester,
    ) async {
      final l10n = await pump(
        tester,
        '/partner/join',
        size: const Size(700, 2400),
      );
      // Step 1: mobile number.
      await tester.enterText(
        find.byKey(const ValueKey('joinPhone')),
        '214 555 0101',
      );
      await tester.tap(find.byKey(const ValueKey('joinContinue')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.joinStepOf(2, 8)), findsOneWidget);

      // Step 2 needs the date of birth and a language.
      await tester.enterText(
        find.byKey(const ValueKey('joinLegal')),
        'Ramesh Kumar Sharma',
      );
      await tester.enterText(
        find.byKey(const ValueKey('joinDisplay')),
        'Pt. Ramesh Sharma',
      );
      await tester.enterText(
        find.byKey(const ValueKey('joinStreet')),
        '1820 W Northgate Dr',
      );
      await tester.enterText(find.byKey(const ValueKey('joinCity')), 'Irving');
      await tester.enterText(find.byKey(const ValueKey('joinZip')), '75062');
      await tester.tap(find.byKey(const ValueKey('joinState')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('TX').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('joinContinue')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.joinDobRequired), findsOneWidget);
      expect(repo.registered, isNull);

      await tester.tap(find.byKey(const ValueKey('joinDob')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('joinLang_hi')));
      await tester.tap(find.byKey(const ValueKey('joinContinue')));
      await tester.pumpAndSettle();

      expect(repo.registered?.name, 'Pt. Ramesh Sharma');
      expect(repo.registered?.phone, '214 555 0101');
      expect(repo.fieldWrites.single['legal_name'], 'Ramesh Kumar Sharma');
      expect(repo.fieldWrites.single['state'], 'TX');
      expect(repo.fieldWrites.single['date_of_birth'], isA<String>());
      expect(find.text(l10n.joinStepOf(3, 8)), findsOneWidget);
    });

    testWidgets('identity: continue only once the ID check has started', (
      tester,
    ) async {
      repo.profile = _applicant();
      final l10n = await pump(tester, '/partner/join');
      expect(find.text(l10n.joinStepOf(5, 8)), findsOneWidget);
      expect(find.byKey(const ValueKey('joinVerifyId')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('joinContinue')));
      await tester.pump();
      expect(find.text(l10n.joinIdRequired), findsOneWidget);
    });

    testWidgets('address: matched from the ID needs no document', (
      tester,
    ) async {
      repo.profile = _applicant(
        id: IdStatus.verified,
        address: AddressStatus.idMatch,
      );
      final l10n = await pump(tester, '/partner/join');
      expect(find.text(l10n.joinStepOf(7, 8)), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.textContaining('1820 W Northgate Dr'), findsOneWidget);
      expect(find.byKey(const ValueKey('joinUploadDoc')), findsNothing);
    });

    testWidgets('a verified ID locks the legal name and date of birth', (
      tester,
    ) async {
      repo.profile = _applicant(
        id: IdStatus.verified,
        address: AddressStatus.idMatch,
      );
      final l10n = await pump(
        tester,
        '/partner/join',
        size: const Size(700, 2400),
      );
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.byTooltip('Back')); // 7 → 2
        await tester.pumpAndSettle();
      }
      expect(find.text(l10n.joinStepOf(2, 8)), findsOneWidget);
      final legal = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('joinLegal')),
          matching: find.byType(TextField),
        ),
      );
      expect(legal.readOnly, isTrue);
      expect(find.text(l10n.joinIdLocked), findsOneWidget);
      final dob = tester.widget<OutlinedButton>(
        find.byKey(const ValueKey('joinDob')),
      );
      expect(dob.onPressed, isNull);
      expect(find.byKey(const ValueKey('joinAddressRecheck')), findsOneWidget);
    });

    testWidgets('poojas and hours are required before payouts', (tester) async {
      repo.profile = _applicant(
        id: IdStatus.verified,
        address: AddressStatus.idMatch,
      );
      final l10n = await pump(
        tester,
        '/partner/join',
        size: const Size(420, 2400),
      );
      await tester.tap(find.byTooltip('Back')); // to 6
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('joinContinue'))); // 6 → 7
      await tester.pumpAndSettle();
      expect(find.text(l10n.joinStepOf(7, 8)), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('joinContinue')));
      await tester.pump();
      expect(find.text(l10n.joinServicesRequired), findsOneWidget);
    });

    testWidgets('a submitted application shows the tracker', (tester) async {
      repo.profile = _applicant(
        id: IdStatus.verified,
        address: AddressStatus.submitted,
        submitted: true,
      );
      final l10n = await pump(tester, '/partner');
      expect(find.text(l10n.trackTitle), findsOneWidget);
      expect(find.text(l10n.trackIdentityDone), findsOneWidget);
      expect(find.text(l10n.trackAddressReview), findsOneWidget);
    });

    testWidgets('requests can be accepted, with the pandit\'s share shown', (
      tester,
    ) async {
      repo.profile = PanditProfile(
        id: 'p1',
        name: 'Pt Ramesh Sharma',
        phone: '5551234567',
        zip: '75038',
        status: PanditStatus.approved,
        payoutsEnabled: true,
        hasStripeAccount: true,
        submittedAt: DateTime(2026, 11, 1),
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

    testWidgets('the pandit sees reviews, hidden ones marked, and replies', (
      tester,
    ) async {
      repo.profile = PanditProfile(
        id: 'p1',
        name: 'Pt Ramesh Sharma',
        phone: '5551234567',
        zip: '75038',
        status: PanditStatus.approved,
        payoutsEnabled: true,
        hasStripeAccount: true,
        submittedAt: DateTime(2026, 11, 1),
      );
      repo.partnerReviewRows = [
        PanditReview(
          id: 'b1',
          rating: 4,
          comment: 'Very good',
          createdAt: DateTime(2026, 11, 20),
          reviewerName: 'Asha K.',
        ),
        PanditReview(
          id: 'b2',
          rating: 1,
          comment: 'rude words',
          createdAt: DateTime(2026, 11, 10),
          hidden: true,
        ),
      ];
      final l10n = await pump(tester, '/partner', size: const Size(420, 1800));
      final tab = find.widgetWithText(Tab, l10n.partnerReviews);
      await tester.ensureVisible(tab);
      await tester.pumpAndSettle();
      await tester.tap(tab);
      await tester.pumpAndSettle();
      expect(find.byType(PartnerReviewsTab), findsOneWidget);
      expect(find.text(l10n.partnerReviewHidden), findsOneWidget);
      // Only the shown review counts: 4.0 from 1 review.
      expect(find.text('4.0'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('partnerReply_b1')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('partnerReplyText')),
        'Thank you, Asha ji',
      );
      await tester.tap(find.byKey(const ValueKey('partnerReplySend')));
      await tester.pumpAndSettle();
      expect(repo.replies, [('b1', 'Thank you, Asha ji')]);
    });

    testWidgets('accepting an online pooja asks for the meeting link', (
      tester,
    ) async {
      repo.profile = PanditProfile(
        id: 'p1',
        name: 'Pt Ramesh Sharma',
        phone: '5551234567',
        zip: '75038',
        status: PanditStatus.approved,
        payoutsEnabled: true,
        hasStripeAccount: true,
        submittedAt: DateTime(2026, 11, 1),
        offersOnline: true,
      );
      repo.inboxRows = [
        _booking(
          PanditBookingStatus.requested,
          id: 'q2',
          mode: PanditMode.online,
          sankalp: const [SankalpName(name: 'Ritesh', gotra: 'Kashyap')],
        ),
      ];
      final l10n = await pump(tester, '/partner');
      expect(find.textContaining('Ritesh (Kashyap'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('accept_q2')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('partnerVideoLinkField')),
        'zoom',
      );
      await tester.tap(find.byKey(const ValueKey('partnerVideoLinkSave')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.partnerVideoLinkNeeded), findsOneWidget);
      expect(repo.actions, isEmpty);
      await tester.enterText(
        find.byKey(const ValueKey('partnerVideoLinkField')),
        'https://zoom.us/j/123',
      );
      await tester.tap(find.byKey(const ValueKey('partnerVideoLinkSave')));
      await tester.pumpAndSettle();
      expect(repo.actions, [('q2', 'accept')]);
      expect(repo.acceptedLink, 'https://zoom.us/j/123');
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

  group('India', () {
    const indiaMatch = PanditMatch(
      id: 'p7',
      name: 'Pt. Vinayak Joshi',
      languages: ['hi', 'mr'],
      rating: 4.9,
      ratingCount: 8,
      timeZone: 'Asia/Kolkata',
      city: 'Pune',
      state: 'MH',
      distanceMiles: 5,
      serviceId: 's7',
      priceCents: null,
      priceOnRequest: true,
      minutes: 120,
      currency: 'inr',
      country: PanditCountry.india,
    );

    PanditProfile indianPandit() => PanditProfile(
      id: 'p7',
      name: 'Pt. Vinayak Joshi',
      phone: '+919800000001',
      zip: '',
      pin: '411038',
      country: PanditCountry.india,
      upiId: 'vjoshi@okaxis',
      timeZone: 'Asia/Kolkata',
      status: PanditStatus.approved,
      submittedAt: DateTime(2026, 12, 1),
    );

    PanditBooking directBooking(
      PanditBookingStatus status, {
      bool priced = true,
    }) => PanditBooking(
      id: 'd1',
      panditId: 'p7',
      panditName: 'Pt. Vinayak Joshi',
      panditTimeZone: 'Asia/Kolkata',
      panditUpiId: status.isConfirmed ? 'vjoshi@okaxis' : null,
      pooja: Pooja.satyanarayan,
      poojaKey: 'satyanarayan',
      slotStart: DateTime.now().toUtc().add(const Duration(days: 3)),
      slotEnd: DateTime.now().toUtc().add(const Duration(days: 3, hours: 2)),
      status: status,
      respondBy: DateTime.now().toUtc().add(const Duration(hours: 10)),
      name: 'Kulkarni',
      zip: '411004',
      city: 'Pune',
      priceCents: priced ? 210000 : 0,
      feeCents: priced ? 31500 : 0,
      priceKnown: priced,
      currency: 'inr',
      payDirect: true,
    );

    testWidgets('devices on Indian time start with India, and a city finds '
        'its PIN', (tester) async {
      deviceZone = 'Asia/Kolkata';
      repo.prices = {
        Pooja.satyanarayan: const PoojaPrice(
          Pooja.satyanarayan,
          null,
          2,
          'inr',
        ),
        Pooja.ganesh: const PoojaPrice(Pooja.ganesh, 110000, 1, 'inr'),
      };
      final l10n = await pump(tester, '/pandit', size: const Size(420, 2600));
      expect(find.byKey(const ValueKey('panditCountry')), findsOneWidget);
      expect(find.byKey(const ValueKey('hubPayDirect')), findsOneWidget);
      expect(find.text(l10n.panditHubSetPin), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('hubZip')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('panditPinField')),
        'pun',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('indiaPlace0')));
      await tester.pumpAndSettle();
      expect(find.text('411001'), findsOneWidget);
      expect(
        (await SharedPreferences.getInstance()).getString('pandit_pin'),
        '411001',
      );
      // Rupee prices, and "Price on request" where every pandit quotes.
      expect(find.text(l10n.panditFromPrice('₹1,100')), findsOneWidget);
      expect(find.text(l10n.panditPriceOnRequest), findsWidgets);
    });

    testWidgets('search by PIN shows rupees, km and price on request', (
      tester,
    ) async {
      repo.matches = [indiaMatch];
      final l10n = await pump(tester, '/pandit/find?zip=411001');
      await tester.tap(find.byKey(const ValueKey('panditSearch')));
      await tester.pumpAndSettle();
      expect(repo.searchedCountry, PanditCountry.india);
      expect(repo.searchedZip, '411001');
      expect(find.text(l10n.panditPriceOnRequest), findsWidgets);
      expect(find.textContaining(l10n.panditKmAway(8)), findsOneWidget);
      expect(find.text(l10n.panditHow2Direct), findsOneWidget);
    });

    testWidgets('booking an Indian pandit sends the request with no payment', (
      tester,
    ) async {
      repo.bookMatch = indiaMatch;
      repo.sendsDirect = true;
      final l10n = await pump(
        tester,
        '/pandit/book/p7?zip=411004',
        size: const Size(420, 3000),
      );
      expect(find.byKey(const ValueKey('panditDirectNote')), findsOneWidget);
      expect(find.text(l10n.panditSendRequest), findsOneWidget);
      expect(find.byKey(const ValueKey('panditBookPrice')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('panditDay0')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('panditTime0')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('panditName')),
        'Kulkarni',
      );
      await tester.enterText(
        find.byKey(const ValueKey('panditPhone')),
        '+91 98000 00002',
      );
      await tester.enterText(
        find.byKey(const ValueKey('panditEmail')),
        'k@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('panditAddress')),
        '5 FC Road, Pune',
      );
      // A US ZIP isn't a PIN.
      await tester.enterText(
        find.byKey(const ValueKey('panditBookZip')),
        '75201',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('panditRequest')));
      await tester.tap(find.byKey(const ValueKey('panditRequest')));
      await tester.pumpAndSettle();
      expect(repo.bookedService, isNull);
      expect(find.text(l10n.panditPinInvalid), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('panditBookZip')),
        '411004',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('panditRequest')));
      await tester.tap(find.byKey(const ValueKey('panditRequest')));
      await tester.pumpAndSettle();
      expect(repo.bookedService, 's7');
      expect(repo.bookedZone, isNotNull);
      expect(find.text(l10n.panditRequestSentDirect), findsOneWidget);
    });

    testWidgets('once accepted, the family pays the pandit by UPI', (
      tester,
    ) async {
      repo.bookings = [directBooking(PanditBookingStatus.accepted)];
      final l10n = await pump(tester, '/pandit/bookings');
      expect(
        find.text(l10n.panditAcceptedDirectNote('₹2,100')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('panditPayUpi_d1')), findsOneWidget);
      expect(
        find.text(l10n.panditUpiOfPandit('vjoshi@okaxis')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('panditPay_d1')), findsNothing);
    });

    testWidgets('a waiting request shows no price and nothing to pay', (
      tester,
    ) async {
      repo.bookings = [
        directBooking(PanditBookingStatus.requested, priced: false),
      ];
      final l10n = await pump(tester, '/pandit/bookings');
      expect(find.textContaining(l10n.panditPriceToConfirm), findsOneWidget);
      expect(find.byKey(const ValueKey('panditPayUpi_d1')), findsNothing);
    });

    testWidgets('the pandit confirms a price when accepting', (tester) async {
      repo.profile = indianPandit();
      repo.inboxRows = [
        directBooking(PanditBookingStatus.requested, priced: false),
      ];
      final l10n = await pump(tester, '/partner');
      expect(find.text(l10n.partnerDirectQuote), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('accept_d1')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.partnerConfirmPriceTitle), findsOneWidget);
      // ₹50 is under the minimum.
      await tester.enterText(
        find.byKey(const ValueKey('partnerConfirmPrice')),
        '50',
      );
      await tester.tap(find.byKey(const ValueKey('partnerConfirmPriceSave')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.partnerPriceOutOfRange), findsOneWidget);
      expect(repo.actions, isEmpty);

      await tester.enterText(
        find.byKey(const ValueKey('partnerConfirmPrice')),
        '2100',
      );
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.partnerCommissionOnPrice(15, '₹315')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('partnerConfirmPriceSave')));
      await tester.pumpAndSettle();
      expect(repo.actions, [('d1', 'accept')]);
      expect(repo.acceptedPrice, 210000);
    });

    testWidgets('commission due: hidden from search until paid, UTR reported', (
      tester,
    ) async {
      repo.profile = indianPandit();
      repo.commission = PanditCommission(
        owedCents: 31500,
        dueCents: 31500,
        oldestUnpaid: DateTime.now().subtract(const Duration(days: 20)),
        blocked: true,
        payToUpi: 'rvastrovastu@okicici',
      );
      final l10n = await pump(tester, '/partner', size: const Size(420, 2400));
      await tester.tap(find.text(l10n.partnerSetup));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('partnerCommission')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('partnerCommissionBlocked')),
        findsOneWidget,
      );
      expect(find.text('₹315'), findsOneWidget);
      // India: a UPI ID instead of Stripe payouts.
      expect(find.byKey(const ValueKey('partnerUpi')), findsOneWidget);
      expect(find.byKey(const ValueKey('partnerPayoutsSetup')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('partnerReportPaid')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('partnerPaidAmount')),
        '315',
      );
      await tester.enterText(find.byKey(const ValueKey('partnerUtr')), '12');
      await tester.tap(find.byKey(const ValueKey('partnerSendUtr')));
      await tester.pumpAndSettle();
      expect(repo.reportedPayment, isNull);
      expect(find.text(l10n.partnerUtrInvalid), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('partnerUtr')),
        '4123 4567 8901',
      );
      await tester.tap(find.byKey(const ValueKey('partnerSendUtr')));
      await tester.pumpAndSettle();
      expect(repo.reportedPayment, (31500, '412345678901'));
    });
  });

  // The longest-running scripts on a small phone: any text that doesn't
  // fit fails the test with an overflow.
  group('pandit pages fit in every language', () {
    const phone = Size(360, 1600);
    for (final code in ['ta', 'ml', 'te', 'kn', 'mr', 'es']) {
      final locale = Locale(code);

      testWidgets('$code: create-account page', (tester) async {
        repo.guest = true;
        auth.signedInEmail = null;
        final l10n = await pump(
          tester,
          '/partner/login?mode=create',
          size: phone,
          locale: locale,
        );
        expect(l10n.localeName, code);
        expect(find.text(l10n.partnerCreateAndRegister), findsOneWidget);
      });

      testWidgets('$code: invitation and first registration step', (
        tester,
      ) async {
        final l10n = await pump(tester, '/partner', size: phone, locale: locale);
        expect(find.text(l10n.partnerJoinTitle), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('partnerStartJoin')));
        await tester.pumpAndSettle();
        expect(find.text(l10n.joinStepOf(1, 8)), findsOneWidget);
      });

      testWidgets('$code: every portal tab', (tester) async {
        repo.profile = PanditProfile(
          id: 'p1',
          name: 'Pt Ramesh Sharma',
          phone: '5551234567',
          zip: '75038',
          status: PanditStatus.approved,
          payoutsEnabled: true,
          hasStripeAccount: true,
          submittedAt: DateTime(2026, 11, 1),
        );
        repo.inboxRows = [_booking(PanditBookingStatus.requested, id: 'q1')];
        final l10n = await pump(tester, '/partner', size: phone, locale: locale);
        expect(find.byKey(const ValueKey('accept_q1')), findsOneWidget);
        for (final tab in [
          l10n.partnerSchedule,
          l10n.partnerSetup,
          l10n.partnerEarnings,
          l10n.partnerReviews,
        ]) {
          await tester.tap(find.text(tab));
          await tester.pumpAndSettle();
        }
      });
    }
  });
    }
  });
}
