import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rv_astro_vastu/core/location/device_time_zone.dart';
import 'package:rv_astro_vastu/features/consultation/domain/consultation.dart';
import 'package:rv_astro_vastu/features/consultation/presentation/book_consultation_page.dart';
import 'package:rv_astro_vastu/features/consultation/presentation/consultation_providers.dart';
import 'package:rv_astro_vastu/features/consultation/presentation/my_consultations_page.dart';
import 'package:rv_astro_vastu/features/pandit/data/pandit_repository.dart';
import 'package:rv_astro_vastu/features/pandit/domain/pandit.dart';
import 'package:rv_astro_vastu/features/pandit/presentation/pandit_providers.dart';
import 'package:rv_astro_vastu/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;

class _Repo extends PanditRepository {
  List<MyReview> mine = [];
  final saved = <(ReviewKind, String, int, String?)>[];

  @override
  Future<List<MyReview>> myReviews() async => mine;

  @override
  Future<void> saveReview(
    ReviewKind kind,
    String id, {
    required int rating,
    String? comment,
  }) async {
    saved.add((kind, id, rating, comment));
    mine = [MyReview(kind: kind, id: id, rating: rating, comment: comment)];
  }
}

final _done = ConsultationRequest(
  id: 'c1',
  topic: ConsultationTopic.career,
  minutes: 30,
  slotStart: DateTime.utc(2026, 12, 1, 15),
  mode: ConsultationMode.video,
  name: 'Ritesh',
  phone: '+1 214 555 0100',
  language: 'en',
  priceLabel: r'$19',
  status: ConsultationStatus.completed,
);

void main() {
  setUpAll(tzdata.initializeTimeZones);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppLocalizations> pump(
    WidgetTester tester,
    String location,
    _Repo repo, {
    List<Override> extra = const [],
  }) async {
    tester.view.physicalSize = const Size(420, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: '/consult',
          builder: (_, _) => const BookConsultationPage(),
        ),
        GoRoute(
          path: '/consult/bookings',
          builder: (_, _) => const MyConsultationsPage(),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          panditRepositoryProvider.overrideWithValue(repo),
          deviceTimeZoneProvider.overrideWith((ref) async => 'America/Chicago'),
          consultPanditsProvider.overrideWith((ref) async => const []),
          consultationPricesProvider.overrideWith((ref) async => false),
          myConsultationsProvider.overrideWith((ref) async => [_done]),
          ...extra,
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

  testWidgets('a finished consultation can be rated and the rating edited', (
    tester,
  ) async {
    final repo = _Repo();
    final l10n = await pump(tester, '/consult/bookings', repo);
    await tester.tap(find.byKey(const ValueKey('consultRate_c1')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.reviewRateConsultTitle), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('star3')));
    await tester.enterText(
      find.byKey(const ValueKey('reviewComment')),
      'Helpful',
    );
    await tester.tap(find.byKey(const ValueKey('reviewSend')));
    await tester.pumpAndSettle();
    expect(repo.saved, [(ReviewKind.consultation, 'c1', 3, 'Helpful')]);
    expect(find.byKey(const ValueKey('consultRate_c1')), findsNothing);
    expect(find.byKey(const ValueKey('reviewEdit_c1')), findsOneWidget);
  });

  testWidgets('the house astrologer shows a rating and all reviews', (
    tester,
  ) async {
    final l10n = await pump(
      tester,
      '/consult',
      _Repo(),
      extra: [
        houseRatingProvider.overrideWith(
          (ref) async => const RatingSummary(average: 4.5, count: 2),
        ),
        houseReviewsProvider.overrideWith(
          (ref) async => [
            PanditReview(
              rating: 5,
              comment: 'Clear advice',
              createdAt: DateTime(2026, 12, 2),
              reviewerName: 'Asha K.',
              topic: 'career',
              reply: 'Thank you!',
            ),
            PanditReview(
              rating: 4,
              createdAt: DateTime(2026, 11, 20),
              reviewerName: 'Vijay',
              topic: 'vastu',
            ),
          ],
        ),
      ],
    );
    expect(find.textContaining('★ 4.5 (2)'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('houseReviews')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('allReviews')), findsOneWidget);
    expect(find.text('Clear advice'), findsOneWidget);
    expect(find.text(l10n.reviewReplyFrom('RV Astro Vastu')), findsOneWidget);
    expect(find.text(l10n.reviewCount(2)), findsOneWidget);
  });
}
