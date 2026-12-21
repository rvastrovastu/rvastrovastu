import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rv_astro_vastu/features/circles/data/circles_repository.dart';
import 'package:rv_astro_vastu/features/circles/domain/circle.dart';
import 'package:rv_astro_vastu/features/circles/presentation/circles_card.dart';
import 'package:rv_astro_vastu/features/circles/presentation/circles_page.dart';
import 'package:rv_astro_vastu/features/circles/presentation/circles_providers.dart';
import 'package:rv_astro_vastu/features/daily_loop/presentation/daily_loop_providers.dart';
import 'package:rv_astro_vastu/l10n/app_localizations.dart';

class FakeCircles implements CirclesRepository {
  @override
  String? me = 'me';

  final circles = <Circle>[
    const Circle(
      id: 'c1',
      name: 'Sharma Family',
      kind: CircleKind.parivaar,
      inviteCode: 'ABC234',
      isOwner: true,
    ),
  ];
  final nudged = <String>[];
  final created = <(String, CircleKind, String)>[];

  @override
  Future<List<Circle>> myCircles() async => circles;

  @override
  Future<List<CircleMember>> members(String circleId) async => const [
    CircleMember(userId: 'me', name: 'Ritesh', hidden: false, isMe: true),
    CircleMember(userId: 'neha', name: 'Neha', hidden: false, isMe: false),
    CircleMember(userId: 'dadi', name: 'Dadi', hidden: false, isMe: false),
  ];

  @override
  Future<List<DayRow>> dayBoard(String circleId, DateTime day) async => const [
    DayRow(
      userId: 'neha',
      name: 'Neha',
      seconds: 80,
      hints: 0,
      score: 80,
      isMe: false,
    ),
    DayRow(
      userId: 'me',
      name: 'Ritesh',
      seconds: 90,
      hints: 1,
      score: 100,
      isMe: true,
    ),
  ];

  @override
  Future<List<WeekRow>> weekBoard(String circleId, DateTime weekStart) async =>
      const [
        WeekRow(
          userId: 'dadi',
          name: 'Dadi',
          playedDays: 3,
          purnaDays: 3,
          podiumPoints: 0,
          points: 45,
          isMe: false,
        ),
        WeekRow(
          userId: 'me',
          name: 'Ritesh',
          playedDays: 2,
          purnaDays: 0,
          podiumPoints: 8,
          points: 28,
          isMe: true,
        ),
      ];

  @override
  Future<Circle> create(String name, CircleKind kind, String myName) async {
    created.add((name, kind, myName));
    final c = Circle(
      id: 'c${circles.length + 1}',
      name: name,
      kind: kind,
      inviteCode: 'XYZ789',
      isOwner: true,
    );
    circles.add(c);
    return c;
  }

  @override
  Future<bool> nudge(String userId, DateTime day) async {
    nudged.add(userId);
    return true;
  }

  @override
  Future<List<CircleNote>> notesFor(DateTime day) async => const [
    CircleNote(fromUser: 'neha', fromName: 'Neha', blessing: true),
  ];

  @override
  Future<Circle> join(String code, String myName) async =>
      throw const CircleException(CircleProblem.noSuchCircle);
  @override
  Future<void> leave(String circleId) async {}
  @override
  Future<void> remove(String circleId, String userId) async {}
  @override
  Future<void> setHidden(bool hidden) async {}
  @override
  Future<Map<String, dynamic>?> friendAngan(String userId) async => null;
  @override
  Future<bool> bless(String userId, DateTime day) async => true;
  @override
  Future<({int total, bool today})> myBlessingsTo(
    String userId,
    DateTime day,
  ) async => (total: 0, today: false);
  @override
  Future<void> shareChart(String userId, int rashi, int nakshatra) async {}
  @override
  Future<void> unshareChart(String userId) async {}
  @override
  Future<List<MoonShare>> chartShares() async => const [];
}

void main() {
  group('friendship match', () {
    test('5th and 9th apart is the warmest pairing', () {
      // Aries and Leo, nakshatras with good Tara both ways.
      final m = friendshipMatch(
        (rashi: 0, nakshatra: 0),
        (rashi: 4, nakshatra: 1),
      );
      expect(m.signsApart, 5);
      expect(m.score, greaterThanOrEqualTo(9));
    });

    test('6th and 8th is the hardest, and is the same both ways', () {
      final a = (rashi: 0, nakshatra: 0);
      final b = (rashi: 5, nakshatra: 13);
      expect(friendshipMatch(a, b).signsApart, 6);
      expect(friendshipMatch(b, a).signsApart, 6);
      expect(friendshipMatch(a, b).score, friendshipMatch(b, a).score);
      expect(friendshipMatch(a, b).score, lessThanOrEqualTo(6));
    });

    test('opposite signs are 7 apart and the score stays in 1..10', () {
      for (var r = 0; r < 12; r++) {
        for (var n = 0; n < 27; n++) {
          final m = friendshipMatch(
            (rashi: 3, nakshatra: 7),
            (rashi: r, nakshatra: n),
          );
          expect(m.signsApart, inInclusiveRange(1, 7));
          expect(m.score, inInclusiveRange(1, 10));
        }
      }
      expect(
        friendshipMatch((rashi: 0, nakshatra: 0), (rashi: 6, nakshatra: 0))
            .signsApart,
        7,
      );
    });
  });

  test('weeks start on Monday', () {
    expect(weekStartOf(DateTime(2026, 12, 21)), DateTime(2026, 12, 21));
    expect(weekStartOf(DateTime(2026, 12, 27, 23)), DateTime(2026, 12, 21));
    expect(weekStartOf(DateTime(2026, 12, 28)), DateTime(2026, 12, 28));
  });

  test('Moon place from longitude', () {
    expect(moonPlace(0), (rashi: 0, nakshatra: 0));
    expect(moonPlace(125.0), (rashi: 4, nakshatra: 9)); // Leo, Magha
    expect(moonPlace(359.9), (rashi: 11, nakshatra: 26));
  });

  test('invite link and code format', () {
    expect(
      circleInviteLink('ABC234'),
      'https://www.rvastrovastu.com/app/#/join/ABC234',
    );
    expect(sqlDate(DateTime(2026, 1, 5)), '2026-01-05');
  });

  group('screens', () {
    final day = DateTime(2026, 12, 23);

    Future<FakeCircles> pump(
      WidgetTester tester,
      Widget home, {
      String? me = 'me',
    }) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final fake = FakeCircles()..me = me;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            loopTodayProvider.overrideWithValue(day),
            circlesRepositoryProvider.overrideWithValue(fake),
            circlesMeProvider.overrideWithValue(me),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: const [Locale('en')],
            home: home,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump();
      return fake;
    }

    testWidgets('a guest is asked to sign in', (tester) async {
      await pump(tester, const CirclesPage(), me: null);
      expect(
        find.text(
          'Circles need a free account, so your family can find you on any '
          'phone.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('circBoardSwitch')), findsNothing);
    });

    testWidgets('today and week boards, notes and nudge', (tester) async {
      final fake = await pump(tester, const CirclesPage());

      expect(find.text('Sharma Family · Parivaar'), findsOneWidget);
      expect(find.byKey(const ValueKey('circNotes')), findsOneWidget);
      expect(find.text('Neha sent you a blessing today'), findsOneWidget);

      // Today: Neha's 1:20 beats my 1:30 plus a hint.
      expect(find.text('1:20 · no hints'), findsOneWidget);
      expect(find.text('1:30 + 1 hints'), findsOneWidget);
      final neha = tester.getTopLeft(find.byKey(const ValueKey('circDay-neha')));
      final mine = tester.getTopLeft(find.byKey(const ValueKey('circDay-me')));
      expect(neha.dy, lessThan(mine.dy));

      // Dadi hasn't played: she can be nudged.
      final nudge = find.byKey(const ValueKey('circNudge-dadi'));
      await tester.ensureVisible(nudge);
      await tester.tap(nudge);
      await tester.pump();
      await tester.pump();
      expect(fake.nudged, ['dadi']);

      // This week.
      await tester.tap(find.text('This week'));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('circWeek-dadi')), findsOneWidget);
      expect(find.text('45'), findsOneWidget);
      expect(find.text('Played 3 of 7 · 3 Purna days'), findsOneWidget);
    });

    testWidgets('a new circle lets the maker pick what to call it', (
      tester,
    ) async {
      final fake = await pump(tester, const CirclesPage());
      final newCircle = find.byKey(const ValueKey('circNew'));
      await tester.ensureVisible(newCircle);
      await tester.tap(newCircle);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('circKind-parivaar')), findsOneWidget);
      expect(find.byKey(const ValueKey('circKind-mandali')), findsOneWidget);
      expect(find.byKey(const ValueKey('circKind-circle')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('circKind-mandali')));
      await tester.enterText(
        find.byKey(const ValueKey('circNameField')),
        'Satsang',
      );
      await tester.enterText(
        find.byKey(const ValueKey('circMyNameField')),
        'Ritesh',
      );
      final create = find.byKey(const ValueKey('circCreate'));
      await tester.ensureVisible(create);
      await tester.tap(create);
      await tester.pump();
      await tester.pump();
      expect(fake.created, [('Satsang', CircleKind.mandali, 'Ritesh')]);
    });

    testWidgets('Today card shows who leads the week', (tester) async {
      await pump(
        tester,
        const Scaffold(body: SingleChildScrollView(child: CirclesCard())),
      );
      expect(find.text('Sharma Family'), findsOneWidget);
      expect(find.text('Dadi leads this week with 45 points'), findsOneWidget);
    });

    testWidgets('Today card invites a guest to start a circle', (tester) async {
      await pump(
        tester,
        const Scaffold(body: SingleChildScrollView(child: CirclesCard())),
        me: null,
      );
      expect(find.text('Start a circle'), findsOneWidget);
    });
  });
}
